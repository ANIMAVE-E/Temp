# Custom resources lifecycle

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-resources-lifecycle

Pari was the only platform engineer at a logistics company in Pune that ran its order tracking system on an OpenShift 4 cluster. A small backup Operator had been installed a year earlier. It gave developers a custom resource called `Backup`, and every project had a few of them pushing nightly database snapshots to object storage. The team had chosen a better backup tool, so on a Tuesday evening someone uninstalled the old Operator from the web console.

The next morning the nightly CI job that deletes and recreates the `orders-staging` project failed. The project had been stuck in *Terminating* for three hours. Twelve developers could not deploy, and `oc get project` just kept saying Terminating. Pari found 40 `Backup` objects that each carried a finalizer, and the only program that knew how to remove that finalizer had been uninstalled the night before. Worse, the snapshots those objects pointed to, about 380 GB, were still sitting in object storage and adding to the monthly bill.

Nothing was broken in OpenShift. Every object had behaved exactly as its lifecycle says it should. Pari simply had not known that lifecycle yet. This topic walks through it from creation to deletion.

![Map of this topic. A black header node, Custom resources lifecycle, points to six parts. Birth, validated and stored. Deletion, finalizers and cleanup. Living, status and reconcile. Pari's stuck project, 40 Backups stuck. CRD upgrades, storedVersions. And interview questions, what they ask.](../images/openshift-custom-resources-lifecycle/1796023207292-387574069.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Lifecycle of a Custom Resource Means

> 💡 **In one line**
> 
> The lifecycle of a custom resource is the path every object of a CRD type follows: it is admitted and validated by the API server, stored in etcd, kept in line with reality by a controller that writes status, and finally deleted only after its finalizers are cleared and its owned objects are garbage collected.

You already met the pieces in this module: the CRD that defines a type, the CR that is one instance of it, webhooks, controllers, reconciliation and finalizers. The lifecycle view puts them in order. It matters because most real trouble with custom resources happens at the edges: an object rejected at creation, a status that never turns Ready, a CRD upgrade that strands old data, or a delete that never finishes.

Two programs share the work. The **API server** owns storage, validation and the deletion rules. The **controller**, usually running inside an Operator, owns the real world work such as taking snapshots. When the controller is missing, the API server keeps following its rules anyway, which is exactly what happened to Pari.

---

## 2. Birth: What Happens When You Create a CR

Here is the CRD behind Pari's `Backup` type, trimmed to the parts that affect the lifecycle. It enables the status subresource, sets a default, and adds a CEL rule that the API server checks on every write.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: backups.data.example.com
spec:
  group: data.example.com
  scope: Namespaced
  names:
    plural: backups
    singular: backup
    kind: Backup
  versions:
    - name: v1
      served: true
      storage: true
      subresources:
        status: {}
      additionalPrinterColumns:
        - name: Ready
          type: string
          jsonPath: .status.conditions[?(@.type=="Ready")].status
        - name: Age
          type: date
          jsonPath: .metadata.creationTimestamp
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              required: ["schedule"]
              properties:
                schedule:
                  type: string
                retentionDays:
                  type: integer
                  minimum: 1
                  maximum: 90
                  default: 7
              x-kubernetes-validations:
                - rule: "self.schedule != '* * * * *'"
                  message: "backups cannot run every minute"
            status:
              type: object
              properties:
                observedGeneration:
                  type: integer
                conditions:
                  type: array
                  items:
                    type: object
                    x-kubernetes-preserve-unknown-fields: true
```

*A namespaced CRD with a status subresource, a default for retentionDays and one CEL validation rule.*

```yaml
apiVersion: data.example.com/v1
kind: Backup
metadata:
  name: orders-nightly
  namespace: orders-staging
spec:
  schedule: "0 2 * * *"
```

*The smallest valid Backup. The user does not set retentionDays at all.*

```bash
oc apply -f backup.yaml
oc get backup orders-nightly -n orders-staging -o yaml
```

On an OpenShift 4.17 cluster, a few seconds after creation, the output looks like this; your uid and resourceVersion will differ.

```plaintext
apiVersion: data.example.com/v1
kind: Backup
metadata:
  creationTimestamp: "2026-11-30T04:12:09Z"
  finalizers:
  - data.example.com/cleanup
  generation: 1
  name: orders-nightly
  namespace: orders-staging
  resourceVersion: "4812337"
  uid: 7c1e2a90-3f4b-4d7e-9a51-2b8f6c0d9e13
spec:
  retentionDays: 7
  schedule: 0 2 * * *
status:
  conditions:
  - lastTransitionTime: "2026-11-30T04:12:11Z"
    message: next run at 02:00 UTC
    reason: ScheduleActive
    status: "True"
    type: Ready
  observedGeneration: 1
```

Three things were added that Pari never wrote. `retentionDays: 7` came from the schema default. The finalizer was added by the controller on its first reconcile. The status block was written by the controller through the `/status` subresource.

![Creation path of a custom resource in two rows. Top row from left: oc apply sends a new Backup. The API server checks auth and RBAC. Mutating admission adds defaults. Bottom row from left, highlighted in yellow: validation against the schema and CEL rules, then stored in etcd with generation 1. Finally, in black, the controller reconciles and sets status Ready.](../images/openshift-custom-resources-lifecycle/1796023208075-208593450.png)

*Every CR passes the same gates. If any gate says no, nothing is stored.*

- **Authentication and RBAC:** the user needs `create` on `backups.data.example.com` in that project.
- **Mutating admission:** mutating webhooks run, and structural schema defaults are applied.
- **Validation:** the OpenAPI schema, CEL rules in `x-kubernetes-validations`, validating webhooks and ValidatingAdmissionPolicies all get a vote.
- **Persistence:** etcd stores the object, it gets a `uid`, `generation: 1` and a `resourceVersion`.

---

## 3. Living: Generation, Status and Reconcile

Once stored, the object enters a loop. The controller watches it, compares `spec` with reality, does work, and reports back in `status`. Two numbers tell you whether that loop has caught up.

- **metadata.generation:** with the status subresource enabled, the API server bumps it on every change to `spec`. Changes to metadata or status do not bump it.
- **status.observedGeneration:** the controller writes the generation it last acted on.

```bash
oc patch backup orders-nightly -n orders-staging --type=merge -p '{"spec":{"retentionDays":14}}'
oc get backup orders-nightly -n orders-staging -o jsonpath='{.metadata.generation} {.status.observedGeneration}{"\n"}'
oc wait backup/orders-nightly -n orders-staging --for=condition=Ready --timeout=120s
```

```plaintext
backup.data.example.com/orders-nightly patched
2 1
backup.data.example.com/orders-nightly condition met
```

`2 1` means the controller has not processed the latest spec yet. A moment later both numbers read 2. If they stay apart for minutes, the controller is down, crash looping, or failing to reconcile, and its pod logs are the next place to look. `oc wait` is how pipelines should check readiness instead of sleeping for a fixed time.

> **Note**
> 
> Because status is a subresource, an `oc apply` of the main object ignores any status you put in the file. Only clients with permission on `backups/status`, normally the controller's service account, can write it.

---

## 4. CRD Upgrades: Versions and storedVersions

A CR can outlive many versions of its CRD. Suppose the Operator ships `v2` of Backup. The CRD then lists both versions; each has `served` to say whether the API answers for it, and exactly one has `storage: true`. Objects are written in the storage version and converted when read in another version, either by simple field passthrough (`strategy: None`) or by a conversion webhook (`strategy: Webhook`).

```bash
oc get crd backups.data.example.com -o jsonpath='{.status.storedVersions}{"\n"}'
```

```plaintext
["v1","v2"]
```

This list records every version that might still be sitting in etcd. Old objects are not rewritten when the storage version changes; they are rewritten only when something updates them. Before an Operator drops `v1`, every stored object must be rewritten in `v2` and `v1` removed from `storedVersions`. Skip that and old objects can no longer be read through the API, which looks to users like their resources vanished.

| Field | Who sets it | What it tells you |
|---|---|---|
| spec.versions[].served | CRD author | Clients can still read and write this version |
| spec.versions[].storage | CRD author | New writes are saved in this version |
| status.storedVersions | API server | Versions that may still exist in etcd |
| spec.conversion.strategy | CRD author | None for identical schemas, Webhook when fields change |

---

## 5. Deletion: Finalizers and Garbage Collection

Deleting a CR is a request, not an instant event. The API server checks `metadata.finalizers`. If the list is empty, the object is removed from etcd straight away. If it is not empty, the API server only sets `deletionTimestamp` and waits.

![Deletion flow from top to bottom. oc delete backup is accepted. A yellow decision asks whether finalizers are present. If no, the object is removed from etcd and its children are garbage collected, shown in black. If yes, deletionTimestamp is set and the object stays in Terminating. The controller then cleans up external things such as snapshots, buckets and DNS, highlighted in yellow. The controller removes its finalizer, and the object is removed from etcd and its children are garbage collected.](../images/openshift-custom-resources-lifecycle/1796023208798-675317404.png)

*A finalizer is a promise that someone will clean up first. The delete waits for that promise.*

```bash
oc delete backup orders-nightly -n orders-staging --wait=false
oc get backup orders-nightly -n orders-staging -o jsonpath='{.metadata.deletionTimestamp} {.metadata.finalizers}{"\n"}'
```

```plaintext
backup.data.example.com "orders-nightly" deleted
2026-11-30T05:40:02Z ["data.example.com/cleanup"]
```

Once `deletionTimestamp` is set, the object is read only in an important way: finalizers can be removed but no new ones can be added. When the list becomes empty, the object disappears.

Then **garbage collection** takes over. Objects that list the Backup in their `ownerReferences`, such as a CronJob the controller created, are deleted according to the propagation policy. `oc delete` uses background deletion by default; `--cascade=foreground` deletes children first, and `--cascade=orphan` leaves them running.

Deleting the CRD itself deletes every CR of that type across the cluster, and each one still goes through its own finalizers. That is why removing a CRD is never a casual step.

---

## 6. Pari's Stuck Project, Fixed Properly

First Pari confirmed what was holding the project. OpenShift reports it in the namespace conditions.

```bash
oc get namespace orders-staging -o jsonpath='{range .status.conditions[*]}{.type}: {.message}{"\n"}{end}'
```

```plaintext
NamespaceDeletionDiscoveryFailure: All resources successfully discovered
NamespaceDeletionGroupVersionParsingFailure: All legacy kube types successfully parsed
NamespaceDeletionContentFailure: All content successfully deleted, may be waiting on finalization
NamespaceContentRemaining: Some resources are remaining: backups.data.example.com has 40 resource instances
NamespaceFinalizersRemaining: Some content in the namespace has finalizers remaining: data.example.com/cleanup in 40 resource instances
```

This small script lists every object in a namespace that is waiting on finalizers. It passed `shellcheck` cleanly.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:?usage: stuck.sh <namespace>}"
oc api-resources --verbs=list --namespaced -o name | while read -r kind; do
  oc get "$kind" -n "$ns" --ignore-not-found \
    -o jsonpath='{range .items[?(@.metadata.deletionTimestamp)]}{.kind}/{.metadata.name}{"  "}{.metadata.finalizers}{"\n"}{end}' 2>/dev/null
done
```

*stuck.sh: prints kind, name and finalizers of every terminating object in a namespace.*

The quick hack would be to patch the finalizers away. That clears the project in seconds but leaves 380 GB of snapshots that nobody will ever delete. Pari did it in the right order instead.

1. **Reinstall the old Operator** from OperatorHub with the same channel, so its controller runs again.
2. **Watch it reconcile:** the controller sees 40 objects with a `deletionTimestamp`, deletes their snapshots and removes its finalizer.
3. **Confirm:** `./stuck.sh orders-staging` prints nothing and the project finishes deleting.
4. **Delete remaining Backups** in every other project while the Operator still runs.
5. **Uninstall the Operator**, then delete the CRD once `oc get backups -A` returns nothing.
6. **Write the runbook:** operands first, Operator second, CRD last.

If an Operator can never come back, removing the finalizer by hand is the last resort, after cleaning the external resources yourself.

```bash
oc patch backup orders-nightly -n orders-staging --type=merge -p '{"metadata":{"finalizers":null}}'
```

> 💡 **Why the order matters**
> 
> Uninstalling an Operator through OLM removes its Subscription and ClusterServiceVersion, but by default leaves the CRDs and your custom resources in place. The objects survive, while the only code that can finish their lifecycle is gone. Delete the operands while the controller is alive.

---

## 7. Common Myths

**✅ Pros**

- Reality: delete only sets deletionTimestamp when finalizers exist; the object waits for them.
- Reality: the API server rejects invalid objects before etcd, so a stored CR already passed the schema.
- Reality: generation moves with spec changes; a status update does not change it.
- Reality: OLM leaves CRDs and CRs behind by default when an Operator is uninstalled.

**❌ Cons**

- Myth: oc delete removes a custom resource immediately.
- Myth: the controller is what validates a CR's fields.
- Myth: every update to a CR increases its generation.
- Myth: uninstalling an Operator cleans up everything it created.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Uninstalling the Operator before its CRs | Objects stick in Terminating forever | Delete operands first while the controller runs |
| Patching finalizers away by habit | Cloud resources and storage are orphaned | Restore the controller or clean up by hand first |
| Checking Ready without observedGeneration | Old Ready status hides an unprocessed change | Compare generation and observedGeneration |
| Dropping an old CRD version early | Objects still stored in it become unreadable | Migrate storage and trim storedVersions first |
| Deleting a CRD to clean one project | Every CR of that type in the cluster is deleted | Delete the specific CRs instead |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when you create a CR? | Auth, RBAC, mutating admission and defaults, schema and CEL validation, etcd, then reconcile |
| Why is a resource stuck in Terminating? | deletionTimestamp set, finalizers remain, controller missing or failing |
| generation vs observedGeneration? | Spec version vs the version the controller last handled |
| How do you retire a CRD version? | Change storage version, rewrite objects, update storedVersions, then stop serving |
| What does deleting a CRD do? | Deletes every CR of that type cluster wide, each through its finalizers |

#### A weak answer and a strong one

> If a custom resource is stuck deleting, I remove the finalizers with a patch and it goes away.

> A stuck CR almost always has a deletionTimestamp and a finalizer nobody is removing. I check the namespace conditions, find the owning Operator and see why its controller is not reconciling. If the controller is gone, I bring it back so it can clean up external resources. Patching finalizers is the last resort, only after I have cleaned those resources myself, because otherwise we leak storage or cloud objects.

The strong answer explains the mechanism, names the risk of the shortcut and shows an order of operations.

---

## 10. Try This Today

You can watch the whole lifecycle in about 30 minutes on a free local cluster.

- **Get a cluster:** OpenShift Local is free with a Red Hat developer account; a `kind` cluster with `kubectl` works the same way for this exercise.
- **Create the type:** apply the Backup CRD above, then the CR. Try `schedule: "* * * * *"` and read the CEL error.
- **Watch generation:** patch `retentionDays` and print `metadata.generation` before and after.
- **Simulate a finalizer:** add `finalizers: ["data.example.com/cleanup"]` to the CR yourself, delete it with `--wait=false` and see it stay with a deletionTimestamp.
- **Finish it:** patch the finalizer to null and watch the object disappear.

---

## 11. Key Takeaways

- Every CR passes authentication, RBAC, admission, schema and CEL validation before it is stored in etcd.
- generation tracks spec changes and observedGeneration shows whether the controller has caught up.
- CRD versions need care: storedVersions lists what may still be in etcd.
- Delete with finalizers only sets deletionTimestamp; the controller must clean up and remove its finalizer.
- Remove operands first, the Operator second and the CRD last.
- Next up is **OpenShift monitoring**, which shows how the built in Prometheus, Alertmanager and dashboards watch the cluster and your own apps.
