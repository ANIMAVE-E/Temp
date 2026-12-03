# ClusterServiceVersions

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-clusterserviceversions

Amaira was a platform engineer at an insurance tech company in Chennai. Its two OpenShift clusters ran in a disconnected data centre with no internet access, as the regulator required, and pulled every image from an internal mirror registry. The cert-manager operator looked after TLS certificates for 140 routes, including the claims portal that 30,000 agents used every day.

On a Friday at 6 PM Amaira approved a patch upgrade of the operator. At 6:40 PM an OLM alert, `CsvAbnormalOver30Min`, started firing. Amaira spent the next two hours staring at the Subscription and the InstallPlan, and both looked perfect: the Subscription pointed to the new version and the InstallPlan said `Complete`. The answer was one level further down, in an object Amaira had scrolled past many times without reading: the **ClusterServiceVersion**.

![Map of this topic. A black header node, ClusterServiceVersions, points to six parts: what a CSV is, the operator's manifest. Phases and upgrades, Pending to Succeeded. Inside the YAML, install, CRDs and modes. Debugging a CSV, phase, reason and message. Install modes and copied CSVs. Interview questions, what they really ask.](../images/openshift-clusterserviceversions/1796024259621-217637007.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ClusterServiceVersion Is

> 💡 **In one line**
> 
> A ClusterServiceVersion, or CSV, is the OLM custom resource that describes one exact version of an operator: its Deployment, the permissions it needs, the CRDs it owns, the install modes it supports and the version it replaces, and its status.phase tells you whether that version is running healthily.

Think of the CSV as the operator's **installation manifest plus health card**. The operator author ships it inside the bundle image. When an InstallPlan runs, it creates the CSV in your namespace. The **OLM operator** (the other OLM controller, next to the catalog operator) then reads it, creates the Deployment, service account and RBAC from it, and keeps checking that they stay healthy.

Every version gets its own CSV with a name like `cert-manager-operator.v1.17.0`. That is why an upgrade briefly shows two CSVs side by side.

---

## 2. What Lives Inside a CSV

Real CSVs run to hundreds of lines. Here is a trimmed CSV for a small in house operator, so every important part fits on one screen:

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: ClusterServiceVersion
metadata:
  name: backup-operator.v1.4.0
  namespace: backup-system
  annotations:
    capabilities: Seamless Upgrades
    alm-examples: '[{"apiVersion":"backup.example.com/v1","kind":"BackupSchedule","metadata":{"name":"nightly"},"spec":{"schedule":"0 1 * * *"}}]'
spec:
  displayName: Backup Operator
  version: 1.4.0
  replaces: backup-operator.v1.3.2
  minKubeVersion: 1.30.0
  installModes:
    - type: OwnNamespace
      supported: true
    - type: SingleNamespace
      supported: true
    - type: MultiNamespace
      supported: false
    - type: AllNamespaces
      supported: false
  customresourcedefinitions:
    owned:
      - name: backupschedules.backup.example.com
        version: v1
        kind: BackupSchedule
        displayName: Backup Schedule
        description: A schedule for database backups
  install:
    strategy: deployment
    spec:
      permissions:
        - serviceAccountName: backup-operator
          rules:
            - apiGroups:
                - backup.example.com
              resources:
                - backupschedules
                - backupschedules/status
              verbs:
                - get
                - list
                - watch
                - update
                - patch
      deployments:
        - name: backup-operator
          spec:
            replicas: 1
            selector:
              matchLabels:
                app: backup-operator
            template:
              metadata:
                labels:
                  app: backup-operator
              spec:
                serviceAccountName: backup-operator
                containers:
                  - name: manager
                    image: quay.io/example/backup-operator:v1.4.0
  relatedImages:
    - name: manager
      image: quay.io/example/backup-operator:v1.4.0
```

*A trimmed CSV. Real ones add an icon, maintainers, links, cluster permissions and more.*

| Part | What it tells OLM |
|---|---|
| metadata.name and spec.version | The exact version this CSV represents |
| spec.replaces | Which older CSV this one upgrades; it forms the upgrade graph |
| spec.installModes | Which OperatorGroup shapes the operator supports |
| spec.customresourcedefinitions.owned | CRDs this operator owns; required lists CRDs it needs from others |
| spec.install.spec.deployments | The operator Deployment OLM creates and keeps in shape |
| spec.install.spec.permissions | Namespaced RBAC; clusterPermissions holds cluster wide rules |
| alm-examples annotation | Sample custom resources the console offers in its create forms |
| spec.relatedImages | Every image the operator uses, which mirroring tools read |

You do not edit CSVs on a cluster. OLM owns them, and the next upgrade replaces them anyway. To change how the operator pod runs, use `spec.config` on the Subscription, as the earlier topic showed.

---

## 3. Install Modes and Copied CSVs

The `installModes` list must match the OperatorGroup in the namespace, or the CSV will not install.

| Install mode | Operator watches | OperatorGroup looks like |
|---|---|---|
| OwnNamespace | Only the namespace it is installed in | targetNamespaces is that same namespace |
| SingleNamespace | One other namespace | targetNamespaces lists one namespace |
| MultiNamespace | Several listed namespaces | targetNamespaces lists several |
| AllNamespaces | Every namespace | No targetNamespaces, like openshift-operators |

For an AllNamespaces operator, OLM has traditionally **copied** the CSV into every namespace, so developers can see in their own project which operators they can use. These copies are marked with a label and a special reason:

```bash
oc get csv -n team-claims
oc get csv openshift-pipelines-operator-rh.v1.20.3 -n team-claims \
  -o jsonpath='{.status.reason}{"  "}{.metadata.labels.olm\.copiedFrom}{"\n"}'
```

*A copied CSV in an application namespace, and where it came from.*

```plaintext
NAME                                      DISPLAY                       VERSION   REPLACES                                  PHASE
openshift-pipelines-operator-rh.v1.20.3   Red Hat OpenShift Pipelines   1.20.3    openshift-pipelines-operator-rh.v1.20.2   Succeeded
Copied  openshift-operators
```

On a cluster with 600 namespaces and ten global operators that is 6,000 extra objects for the API server and etcd to store and watch. OLM lets cluster admins switch copying off with the cluster wide OLMConfig:

```yaml
apiVersion: operators.coreos.com/v1
kind: OLMConfig
metadata:
  name: cluster
spec:
  features:
    disableCopiedCSVs: true
```

*Turn off copied CSVs. Developers then see global operators through the console's operator catalog instead.*

---

## 4. CSV Phases and How an Upgrade Flows

A CSV moves through phases. In a normal upgrade, two CSVs move at the same time: the new one climbs to Succeeded while the old one steps aside.

![Upgrade flow from top to bottom. A yellow node, new CSV v1.17.0 that replaces v1.16.1. Then Pending, where OLM checks CRDs and RBAC. Then Installing, where the Deployment rolls out. Then a black Succeeded node, new operator ready. Finally a grey node, old CSV v1.16.1, which goes to Replacing and then Deleting.](../images/openshift-clusterserviceversions/1796024260357-965837465.png)

*The old CSV is removed only after the new one reaches Succeeded.*

| Phase | Meaning | Common reason values |
|---|---|---|
| Pending | Waiting for requirements like CRDs and service accounts | RequirementsUnknown, RequirementsNotMet |
| InstallReady | Requirements met, about to install | AllRequirementsMet |
| Installing | Deployment created or updated, waiting to be ready | InstallWaiting |
| Succeeded | Operator running and healthy | InstallSucceeded, Copied |
| Failed | Something broke during or after install | InstallCheckFailed, InstallComponentFailed |
| Replacing and Deleting | An older CSV being retired | BeingReplaced, Replaced |

`Succeeded` is not a one time event. If someone deletes the operator's service account or the Deployment stays unavailable, OLM can move a healthy CSV back to Failed. The phase is a live health signal.

---

## 5. Reading a CSV on a Live Cluster

This is what Amaira should have run first. On Amaira's OpenShift 4.20 cluster the output looked like this; your versions will differ:

```bash
oc get csv -n cert-manager-operator
```

```plaintext
NAME                            DISPLAY                                       VERSION   REPLACES                        PHASE
cert-manager-operator.v1.17.0   cert-manager Operator for Red Hat OpenShift   1.17.0    cert-manager-operator.v1.16.1   Installing
cert-manager-operator.v1.16.1   cert-manager Operator for Red Hat OpenShift   1.16.1    cert-manager-operator.v1.15.1   Replacing
```

Two CSVs, the new one stuck in `Installing` and the old one in `Replacing`. The REPLACES column shows the upgrade graph in action. Next, ask the CSV why:

```bash
oc get csv cert-manager-operator.v1.17.0 -n cert-manager-operator \
  -o jsonpath='{.status.phase}{"  "}{.status.reason}{"\n"}{.status.message}{"\n"}'
```

```plaintext
Installing  InstallWaiting
installing: waiting for deployment cert-manager-operator-controller-manager to become ready: deployment "cert-manager-operator-controller-manager" not available: Deployment does not have minimum availability.
```

The message points straight at the Deployment, so look at its pods:

```bash
oc get pods -n cert-manager-operator
```

```plaintext
NAME                                                        READY   STATUS             RESTARTS   AGE
cert-manager-operator-controller-manager-6b7d9f8c54-x2kqp   0/1     ImagePullBackOff   0          38m
cert-manager-operator-controller-manager-5f8b7c9d46-m8wzn   1/1     Running            0          41d
```

The new pod could not pull its image. The old pod was still running because the rolling update keeps it until the new one is ready, which is why certificates kept renewing that night. `oc describe pod` on the new pod showed the image digest the mirror registry did not have.

---

## 6. When a CSV Is Not Succeeded

Use the phase to decide where to look next:

![Decision diagram. A black node at the top says CSV not Succeeded, read phase and reason. It branches three ways. Pending leads to requirementStatus, missing CRD or account. Installing leads to a yellow node, Deployment and pods, image pull or crash loop. Failed leads to status.message, fix the cause and OLM retries. All three end at a black node: phase Succeeded, operator is healthy.](../images/openshift-clusterserviceversions/1796024261082-777507785.png)

*The phase tells you which layer to inspect.*

- **Pending:** run `oc get csv NAME -o yaml` and read `status.requirementStatus`. Each entry shows a CRD, service account or API with its status, and the missing one stands out.
- **Installing for long:** the Deployment is not becoming ready. Check pods for ImagePullBackOff, CrashLoopBackOff, Pending due to node selectors, or failing webhooks.
- **Failed:** read `status.message`. Once the cause is fixed, OLM usually moves the CSV back through Pending and Installing by itself. Give it a few minutes before deleting anything.

> 💡 **The chain to remember**
> 
> Subscription says what you want. InstallPlan says what OLM will create. CSV says whether the operator actually runs. An InstallPlan marked Complete only means the objects were created, not that the operator is healthy.

---

## 7. Amaira's Upgrade, Fixed Properly

Once Amaira read the CSV, the fix took 25 minutes:

1. **Find the image:** `oc describe pod` showed the exact digest the new pod wanted.
2. **Find the gap:** the nightly `oc mirror` job had timed out halfway, so the catalog listed v1.17.0 but two of its images never reached the mirror.
3. **Mirror again:** rerunning the job copied the missing images, including every entry in the CSV's `relatedImages`.
4. **Let OLM finish:** the kubelet retried the pull, the pod became ready, the new CSV moved to `Succeeded` and the old one was deleted.
5. **Prevent it:** the mirror job now fails loudly, and a daily check lists every CSV that is not Succeeded.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get csv -A \
  -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.status.phase}{"\t"}{.status.reason}{"\n"}{end}' |
  while IFS=$'\t' read -r ns name phase reason; do
    if [[ "$phase" != "Succeeded" ]]; then
      echo "CHECK  $ns/$name phase=$phase reason=$reason"
    fi
  done
```

*csv-check.sh: every CSV in the cluster that is not in the Succeeded phase.*

```plaintext
CHECK  cert-manager-operator/cert-manager-operator.v1.17.0 phase=Installing reason=InstallWaiting
CHECK  cert-manager-operator/cert-manager-operator.v1.16.1 phase=Replacing reason=BeingReplaced
```

That output is from the Friday night, before the fix. Since then the check has run every morning, and the next three operator upgrades went through without a single page.

---

## 8. Common Myths

**✅ Pros**

- Reality: an InstallPlan marked Complete means objects were created; the CSV phase tells you if the operator works.
- Reality: OLM owns the CSV and reverts or replaces hand edits; use Subscription config instead.
- Reality: copied CSVs are display copies; the real operator runs only in its install namespace.
- Reality: Succeeded is a live state and can turn to Failed if the Deployment breaks later.

**❌ Cons**

- Myth: if the InstallPlan finished, the upgrade worked.
- Myth: you fix an operator by editing its CSV on the cluster.
- Myth: a CSV in every namespace means the operator runs everywhere.
- Myth: once a CSV is Succeeded it stays that way.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Stopping at the InstallPlan | A broken upgrade looks finished | Always check the CSV phase after approving |
| Deleting a CSV stuck in Installing | The operator is removed and the upgrade starts over | Read the reason and fix the Deployment first |
| Deleting copied CSVs by hand | OLM recreates them straight away | Use OLMConfig disableCopiedCSVs |
| Ignoring relatedImages on disconnected clusters | New pods hit ImagePullBackOff | Mirror every related image before approving |
| Installing with a mode the CSV does not support | CSV fails with an install mode error | Match the OperatorGroup to installModes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a CSV? | One operator version: Deployment, RBAC, owned and required CRDs, installModes, replaces |
| How does OLM know the upgrade path? | replaces, plus skips and olm.skipRange, form the graph in the catalog |
| What are copied CSVs? | Copies of AllNamespaces operators in every namespace, reason Copied, can be disabled in OLMConfig |
| A CSV is stuck in Installing. What do you check? | status.message, then the Deployment and its pods |
| Subscription, InstallPlan, CSV: how do they relate? | Intent, then plan, then the running version and its health |

#### A weak answer and a strong one

> A CSV is a file that has the operator's details like its name and version.

> A ClusterServiceVersion describes one version of an operator: the Deployment, RBAC, CRDs it owns, supported install modes and the version it replaces. The OLM operator installs from it and keeps its phase updated, so Succeeded means the operator is actually healthy. When an upgrade hung on a disconnected cluster, the InstallPlan said Complete, but the CSV said InstallWaiting, and the pods showed a missing image in our mirror.

The strong answer explains what is inside, how OLM uses it and how the candidate used the phase to debug a real problem.

---

## 11. Try This Today

About 30 minutes on a free setup.

- **Get a cluster:** OpenShift Local with a free Red Hat developer account, or kind with `operator-sdk olm install`.
- **Install a small operator:** use a Subscription, then run `oc get csv` in its namespace and note the phase.
- **Read the CSV:** with `-o yaml`, find installModes, owned CRDs, the Deployment spec, relatedImages and the alm-examples annotation.
- **Watch an upgrade:** approve a pending plan or move to a newer channel, then run `oc get csv -w` and watch two CSVs move through their phases.
- **Find copies:** if the operator is AllNamespaces, run `oc get csv -n default` and read `status.reason`.

---

## 12. Key Takeaways

- A CSV describes one exact operator version: Deployment, RBAC, CRDs, install modes and the version it replaces.
- status.phase is a live health signal; Succeeded means the operator really runs.
- During an upgrade the new CSV must reach Succeeded before the old one is deleted.
- Pending points to requirementStatus, Installing to the Deployment, Failed to status.message.
- Copied CSVs are display copies and can be switched off with OLMConfig.
- Next up is **Custom Resource Definitions**, which explains the new API types a CSV brings to the cluster and how your teams use them.
