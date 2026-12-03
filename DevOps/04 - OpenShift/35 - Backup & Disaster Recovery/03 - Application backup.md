# Application backup

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-application-backup

Harsh was a DevOps engineer at an edtech company in Noida. Its exam platform ran on a Red Hat OpenShift Service on AWS cluster in Mumbai, and on Sunday at 10 AM about 40,000 students were booked for a national mock test. On Saturday night a cluster upgrade went badly wrong, and by 11 PM the platform team decided that building a fresh cluster would be faster than repairing the old one.

Harsh was calm. Everything was in Git, or so the team believed. Argo CD synced the `exam-api` manifests to the new cluster in four minutes, and then nothing worked. Six Secrets, including the payment gateway keys and the JWT signing key, had been created by hand. A feature flag ConfigMap had been changed live with `oc edit` weeks earlier. A RoleBinding for the worker and a NetworkPolicy were missing too. The test started 3 hours and 20 minutes late, and the company refunded ₹6.1 lakh in test fees. Harsh's notes from that night ended with one line: "Git is not a backup of what is running."

![Map of this topic. At the top is application backup. Below it are six parts: what an app is, more than a Deployment. Find every object, because oc get all lies. Git, export and OADP, which does what. Backup with OADP, filters and ttl. Restore safely, order and changes. And interview questions, what they really ask.](../images/openshift-application-backup/1796029980944-57427072.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Backup Means

> 💡 **In one line**
> 
> Application backup is saving every Kubernetes and OpenShift object that makes an application run, as it exists in the cluster right now, so you can recreate the application on the same or another cluster.

This topic is about the objects: Deployments, Services, Routes, ConfigMaps, Secrets, RoleBindings and the rest. The data inside volumes is the next topic. Both are needed for a full restore, but they fail in different ways and use different tools.

The key words are *as it exists right now*. Git holds what someone intended. The cluster holds what is really running, including every hand made Secret, every live edit and every object an operator created. An application backup captures the second one.

> Git tells you what should run. A backup tells you what did run.

---

## 2. What Makes Up an Application on OpenShift

Ask a developer what `exam-api` is and they will say "a Deployment". The project actually held 112 objects.

![What makes up an application. At the top in black is the project exam-api. Inside a dashed box are six groups in two rows: workloads such as Deployments and CronJobs. Config, ConfigMaps and Secrets, in yellow. Networking, Services and Routes. Access, service accounts and RoleBindings, in yellow. Images and builds, ImageStreams. Storage claims, PVCs. Below the box, in grey, is outside the project: CRDs, PVs and cluster roles.](../images/openshift-application-backup/1796029982547-742138773.png)

*The yellow groups are the ones most often made by hand and missing from Git.*

| Group | Examples | Why it gets lost |
|---|---|---|
| Config | ConfigMaps, Secrets | Created by hand with oc create secret, edited live |
| Access | ServiceAccounts, RoleBindings | Granted once during an incident and forgotten |
| Networking | Services, Routes, NetworkPolicies | Route certificates pasted in the console |
| Images and builds | ImageStreams, BuildConfigs | Images exist only in the internal registry |
| Workloads | Deployments, CronJobs, HPA | Replica counts and limits changed with oc scale or oc set |
| Cluster scoped | CRDs, PVs, ClusterRoles, SCC grants | Live outside the project, so a namespace export misses them |

---

## 3. Finding Every Object in a Namespace

The first instinct is `oc get all`. It is a trap. The `all` category covers workloads, Services and some OpenShift types, but leaves out ConfigMaps, Secrets, PVCs, ServiceAccounts, RoleBindings, NetworkPolicies and most custom resources. The honest way is to ask the API server which namespaced types exist and check each one.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: export-ns.sh <namespace>}"
out="backup-${ns}-$(date +%F)"
mkdir -p "$out"

oc api-resources --verbs=list --namespaced -o name | grep -v '^events' | while read -r kind; do
  count=$(oc get "$kind" -n "$ns" --ignore-not-found -o name | wc -l | tr -d ' ')
  if [ "$count" -gt 0 ]; then
    oc get "$kind" -n "$ns" -o yaml > "$out/${kind}.yaml"
    echo "${kind}: ${count}"
  fi
done
```

*export-ns.sh: lists every namespaced type the API server knows, skips events and saves each non empty type to a YAML file.*

```bash
./export-ns.sh exam-api
```

On Harsh's new cluster, run against the restored project, it printed this. Your types and counts will differ, especially if operators add custom resources.

```plaintext
configmaps: 7
endpoints: 3
persistentvolumeclaims: 1
pods: 6
secrets: 14
serviceaccounts: 4
services: 3
controllerrevisions.apps: 2
deployments.apps: 3
replicasets.apps: 21
horizontalpodautoscalers.autoscaling: 1
cronjobs.batch: 1
jobs.batch: 3
buildconfigs.build.openshift.io: 1
builds.build.openshift.io: 6
endpointslices.discovery.k8s.io: 3
imagestreams.image.openshift.io: 2
networkpolicies.networking.k8s.io: 3
poddisruptionbudgets.policy: 1
rolebindings.rbac.authorization.k8s.io: 6
roles.rbac.authorization.k8s.io: 1
routes.route.openshift.io: 2
```

Count the ones `oc get all` would never show: 14 Secrets, 7 ConfigMaps, 6 RoleBindings, 4 ServiceAccounts, 3 NetworkPolicies. Those were exactly the objects that broke Sunday morning.

> **Note**
> 
> These files contain Secrets in base64, which is encoding, not encryption. Never leave a manual export on a laptop or commit it to Git. If you must keep one, encrypt it, for example with age or SOPS.

---

## 4. Git, Manual Exports and OADP Compared

| Approach | Captures | Misses | Good for |
|---|---|---|---|
| GitOps repo | Manifests someone committed | Hand made Secrets, live edits, generated objects | The intended state and code review |
| Manual export script | Everything in the namespace at that moment | Cluster scoped needs, images, data; needs cleanup before reuse | A quick snapshot before a risky change |
| OADP Backup | Namespace objects plus related cluster objects, on a schedule | Nothing important, if filters and storage are set right | Real restores and cluster migration |

Exported YAML is also noisy. It carries `uid`, `resourceVersion`, `status`, `managedFields` and Service `clusterIP` values that must be removed before you apply it elsewhere. Velero does this cleanup for you during restore, which is a big reason teams use it instead of scripts.

---

## 5. Backing Up a Namespace With OADP

With the OADP Operator installed (covered later in this module), an application backup is one small custom resource. The `exam-api` app keeps its data in Amazon RDS, which has its own backups, so this backup skips volume snapshots and saves only objects.

```yaml
apiVersion: velero.io/v1
kind: Backup
metadata:
  name: exam-api-1129
  namespace: openshift-adp
spec:
  includedNamespaces:
    - exam-api
  excludedResources:
    - events
    - events.events.k8s.io
  snapshotVolumes: false
  storageLocation: dpa-prod-1
  ttl: 720h0m0s
```

*Every object in exam-api except events, kept for 30 days. snapshotVolumes false because the data lives in RDS.*

- **includedNamespaces:** the projects to back up. Use a list per application rather than one giant backup of everything.
- **excludedResources:** events are noisy and useless after a restore, so skip them.
- **Cluster scoped objects:** left unset, Velero includes the cluster scoped objects that the namespaced ones depend on, such as the PersistentVolume behind a PVC. The output below shows this as `auto`.
- **ttl:** how long to keep the backup. Without it the bucket only grows.

If several apps share one project, a label selector narrows it down to one of them.

```yaml
spec:
  includedNamespaces:
    - exam-api
  labelSelector:
    matchLabels:
      app.kubernetes.io/part-of: exam-platform
```

*Only objects carrying this label are saved. Hand made Secrets without the label are missed, so label everything.*

```bash
alias velero='oc -n openshift-adp exec deployment/velero -c velero -it -- ./velero'
velero backup describe exam-api-1129
```

```plaintext
Name:         exam-api-1129
Namespace:    openshift-adp
Phase:  Completed

Namespaces:
  Included:  exam-api
  Excluded:  <none>

Resources:
  Included:        *
  Excluded:        events, events.events.k8s.io
  Cluster-scoped:  auto

Started:    2026-11-29 20:30:04 +0000 UTC
Completed:  2026-11-29 20:30:19 +0000 UTC
Expiration: 2026-12-29 20:30:04 +0000 UTC

Total items to be backed up:  112
Items backed up:              112
```

Fifteen seconds for 112 objects. Images built into the internal registry are a separate concern: OADP can copy images referenced by ImageStreams into the bucket through its openshift plugin, but many teams simply push release images to an external registry such as Quay, so any cluster can pull them.

---

## 6. Restoring Safely and What Changes

Velero restores objects in a fixed priority order, so things a workload needs exist before the workload starts.

![Restore order in two rows. First row: the namespace is created or mapped, then storage, PVs and PVCs, then config and identity, Secrets, ConfigMaps and ServiceAccounts, highlighted in yellow. Second row: pods and ReplicaSets, the early workload objects, then everything else including Deployments, Services and Routes, shown in black.](../images/openshift-application-backup/1796029985889-891681234.png)

*Secrets and ConfigMaps land before the pods that read them, so pods do not crash on start.*

```yaml
apiVersion: velero.io/v1
kind: Restore
metadata:
  name: exam-api-to-new-cluster
  namespace: openshift-adp
spec:
  backupName: exam-api-1129
  includedNamespaces:
    - exam-api
  existingResourcePolicy: update
```

*existingResourcePolicy update patches objects that already exist instead of skipping them, useful when Argo CD has already created some.*

Some things are different after a restore, and you should expect them.

- **Service clusterIP:** Velero clears it, so the new cluster assigns a fresh IP. Apps that call Services by DNS name never notice.
- **Route hosts:** a host generated from the old cluster's apps domain is dropped and regenerated by the openshift plugin. A custom host such as `api.examprep.in` stays, so DNS must point at the new router.
- **Existing objects:** by default Velero skips objects that already exist and logs a warning. That is why the policy above is set to update.
- **Cluster level grants:** SCC grants and cluster roles bound to a project's service accounts must exist on the target cluster. Check them before cut over.

---

## 7. Harsh's Incident, Replayed Properly

After that Sunday, Harsh added a nightly Schedule for every production project and ran a migration drill to a spare cluster.

1. **Confirm the backup:** `velero backup get` shows last night's `exam-api` backup as Completed with 112 items.
2. **Point the spare cluster at the same bucket:** install OADP there with the same storage location, so it can see the backups.
3. **Restore:** apply the Restore and watch it reach Completed in under two minutes.
4. **Check the yellow groups:** all 14 Secrets, 7 ConfigMaps and 6 RoleBindings are present, and the feature flags match production.
5. **Switch traffic:** update DNS for `api.examprep.in` to the new router and run a smoke test of login and test submission.
6. **Record the time:** 14 minutes from start to students able to log in, against 3 hours and 20 minutes on that Sunday.

> 💡 **What changed**
> 
> The team still uses Argo CD for every change. What changed is that the cluster's real state is now saved every night outside the cluster, so hand made objects and live edits can no longer disappear with a broken cluster.

---

## 8. Common Myths

**✅ Pros**

- Reality: Git holds intent; hand made Secrets and live edits exist only in the cluster.
- Reality: oc get all skips ConfigMaps, Secrets, PVCs, RoleBindings and more.
- Reality: exported YAML needs cleanup of uid, status and clusterIP before reuse.
- Reality: stateless apps still need object backups; their Secrets and config are state too.

**❌ Cons**

- Myth: if we use GitOps, we do not need application backups.
- Myth: oc get all -o yaml backs up a whole namespace.
- Myth: you can apply exported YAML straight onto another cluster.
- Myth: a stateless app has nothing worth backing up.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting oc get all | Secrets and ConfigMaps are never saved | Back up whole namespaces with OADP |
| Using a label selector on unlabelled objects | Hand made objects without the label are skipped | Label everything, or back up the namespace |
| Keeping manual exports on a laptop | Secrets leak in plain base64 | Store backups in a locked bucket, encrypted |
| Forgetting images in the internal registry | ImageStreams restore but point at nothing | Push release images to an external registry |
| Never restoring to another cluster | Route hosts, SCC grants and DNS surprise you during the outage | Run a migration drill every quarter |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it separates people who have restored an app from people who have only read about it.

| Question | What a strong answer includes |
|---|---|
| We use GitOps. Why back up apps? | Git is intent; the cluster has hand made Secrets, live edits and generated objects |
| How do you list every object in a namespace? | oc api-resources --namespaced with a loop, not oc get all |
| What changes when you restore to a new cluster? | clusterIP, generated route hosts, existing objects, cluster scoped grants |
| How do you back up only one app in a shared project? | Label selector, with the warning that unlabelled objects are missed |
| How do you prove app backups work? | Restore drills into another cluster with timed results |

#### A weak answer and a strong one

> Our manifests are in Git, so if the cluster dies we just sync again.

> Git holds what we intended, but the cluster drifts: Secrets made by hand, live ConfigMap edits, RoleBindings added during incidents. So every production namespace has a nightly OADP backup to S3 with a 30 day ttl, excluding events. Our last drill restored exam-api, 112 objects, onto a spare cluster in 14 minutes, and we found one missing SCC grant that we then added to Git.

The strong answer explains drift, names the tool and filters, and ends with a drill that found a real gap.

---

## 11. Try This Today

Practise for free on OpenShift Local or the Developer Sandbox.

- **Deploy an app:** `oc new-app --name hello registry.access.redhat.com/ubi9/httpd-24` and `oc expose service/hello`.
- **Add drift:** create a Secret and a ConfigMap by hand with `oc create`, and scale the Deployment to 3.
- **Compare:** run `oc get all`, then the export script above, and list what `all` missed.
- **Restore:** delete everything, apply the exported files to a fresh project, and note every error about uid, resourceVersion or clusterIP. That list is why Velero exists.

---

## 12. Key Takeaways

- An application is every object in its namespace plus the cluster scoped objects it depends on, not just a Deployment.
- Git holds intent; application backups hold the real running state, including hand made Secrets and live edits.
- oc get all is not a backup; enumerate types with oc api-resources or use OADP.
- Velero restores in a safe order and cleans up fields such as clusterIP, but route hosts, DNS and cluster grants still need checking.
- Only a timed restore drill proves an application backup works.
- Next up is **Persistent volume backup**, which covers the data inside PVCs: snapshots, data movement, Kopia and consistent database copies.
