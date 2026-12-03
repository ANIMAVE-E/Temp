# Upgrade prerequisites

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-upgrade-prerequisites

Vanya is a platform engineer at a general insurance company in Pune. The company runs about 140 applications on one OpenShift 4.19.14 cluster on VMware: 3 control plane nodes and 15 workers. Brokers across Maharashtra use the quote engine on that cluster to price motor policies, roughly 9,000 quotes on a busy weekday. Red Hat had shipped 4.20, and the security team wanted the cluster on it before the quarter closed.

The first attempt went badly. Vanya started at 11 PM on a Saturday with a four hour window. Within twenty minutes `oc adm upgrade` refused to offer 4.20 at all, because an old backup operator only supported 4.19. Vanya settled for a patch update instead, and then worker-04 sat in drain for over two hours: the quote engine had a PodDisruptionBudget that allowed zero pods to leave. At 3 AM the window closed with half the workers updated. On Monday about 600 quotes timed out while the pool finished rolling.

Nothing that night was an OpenShift bug. Every problem was visible days earlier. This lesson is the list of things to look at.

![Map of this topic. A black header node, Upgrade prerequisites, points to a dashed box with six parts in two rows of three. Cluster health, covering operators, pools and nodes. Operators and PDBs, what blocks drains. Update path, channel and graph. etcd backup, your only way back. Removed APIs, admin acks. Interview questions, what they really ask.](../images/openshift-upgrade-prerequisites/1796029560077-452806323.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Upgrade Prerequisites Are

> 💡 **In one line**
> 
> Upgrade prerequisites are the checks you finish before you start an OpenShift update: a healthy cluster, a supported update path, no callers of removed APIs, operators and disruption budgets that will not block the rollout, and a fresh etcd backup stored off the cluster.

An OpenShift update is not one program being replaced. The Cluster Version Operator updates around 30 cluster operators, and then the Machine Config Operator drains and reboots every node, one pool at a time. Anything that is already unhealthy, or anything that refuses to move, turns into a stuck update in the middle of your window.

Some prerequisites are enforced by the cluster. Others are only good practice. Run both kinds a few days before the window so there is time to fix what you find.

---

## 2. Where the Upgradeable Gate Comes From

The ClusterVersion resource named `version` has a condition called `Upgradeable`. When it is False, the cluster still accepts patch updates such as 4.19.14 to 4.19.17, but it blocks minor updates such as 4.19 to 4.20.

![Diagram of the Upgradeable gate. Three sources sit in a row at the top: Operators, where each cluster operator reports its own Upgradeable condition; Admin gates, for removed APIs; and Overrides, which mark parts of the cluster as unmanaged. All three feed the ClusterVersion Upgradeable condition, shown in yellow. From there one arrow goes to True, minor update can start, in black, and another to False, patch updates only, in grey.](../images/openshift-upgrade-prerequisites/1796029561436-977341534.png)

*Any one source can set Upgradeable to False and block a minor update.*

| Source | Example reason you will see | Usual fix |
|---|---|---|
| Operator Lifecycle Manager | An installed operator declares a maximum OpenShift version | Update the operator to a release that supports the target, or remove it |
| Admin gates | A Kubernetes API is removed in the next release | Migrate callers, then add the acknowledgement |
| CVO overrides | Someone set a managed component to unmanaged | Remove the override from `spec.overrides` |
| Cloud Credential Operator | Manual credentials mode needs new permissions for the target version | Update the cloud credentials, then annotate the target version |
| Other cluster operators | Their own checks, for example storage or network migrations | Read the message and follow the linked documentation |

---

## 3. Check 1: The Cluster Is Healthy Right Now

An update needs a clean starting point. Check the cluster version, every cluster operator, every machine config pool and every node. The outputs below are from Vanya's 4.19 cluster; your names and ages will differ.

```bash
oc get clusterversion
oc get co | awk 'NR==1 || $3!="True" || $4!="False" || $5!="False"'
```

*The awk filter prints the header plus any operator that is not Available, or is Progressing or Degraded.*

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.19.14   True        False         41d     Cluster version is 4.19.14
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
image-registry   4.19.14   True        False         True       3d      ImagePrunerDegraded: Job has reached the specified backoff limit
```

```bash
oc get mcp
oc get nodes | grep -v ' Ready '
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-6f0c2d8e41b7a9c35d2e8f1a07b4c6d9   True      False      False      3              3                   3                     0                      412d
worker   rendered-worker-1a9e7c3b5d0f2468ace13579bdf02468   True      False      False      15             15                  15                    0                      412d
NAME                  STATUS                     ROLES    AGE    VERSION
worker-09.ocp.local   Ready,SchedulingDisabled   worker   412d   v1.32.8
```

Two problems already. The image registry operator is Degraded because a prune job keeps failing, and worker-09 was cordoned during a hardware check last month and never uncordoned. Fix both before the window: rerun or fix the pruner, then `oc adm uncordon worker-09.ocp.local`.

> **Note**
> 
> Every cluster operator should show Available True, Progressing False and Degraded False, and every pool should show Updated True. A cluster that starts dirty finishes dirty, and you lose the ability to tell new problems from old ones.

---

## 4. Check 2: The Update Path and Channel

You cannot jump to any version you like. Red Hat publishes an update graph, and the cluster only offers versions that have a tested edge from your current version. The channel decides which part of that graph you see.

```bash
oc adm upgrade channel stable-4.20
oc adm upgrade
```

*Switching to the next minor's stable channel lets the cluster see 4.20 releases. It does not start anything.*

```plaintext
Cluster version is 4.19.14

Upgradeable=False

  Reason: IncompatibleOperatorsInstalled
  Message: Cluster operator operator-lifecycle-manager should not be upgraded between minor versions: ClusterServiceVersions blocking minor version upgrades to 4.20.0 or higher:
  - maximum supported OCP version for nightly-backup/vault-backup-operator.v2.3.1 is 4.19

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.20 (available channels: candidate-4.19, candidate-4.20, eus-4.20, fast-4.19, fast-4.20, stable-4.19, stable-4.20)

Recommended updates:

  VERSION     IMAGE
  4.20.8      quay.io/openshift-release-dev/ocp-release@sha256:d58449d8d38885c8292f88856859286f0a047f3e1a2c44e75e39a11826beec83
  4.19.17     quay.io/openshift-release-dev/ocp-release@sha256:84cd67cbed6026d9ebc698f84c221c745da1dff1b36cf0c809a411ec6f0dc4a1
```

This one command answers three questions. Is there a path to 4.20? Yes, 4.20.8 is offered. Is the cluster allowed to take it? Not yet, because of the backup operator. Which patch update is available meanwhile? 4.19.17. The exact wording of the blocking message varies a little between versions, but the reason field tells you which source raised it.

- **Stay on stable channels:** for production. `fast` gets releases earlier, `candidate` is for testing, and `eus` channels exist for Extended Update Support releases.
- **Conditional updates:** are edges Red Hat knows have a risk for some clusters. `oc adm upgrade --include-not-recommended` lists them with the reason. Read it before you choose one.
- **Latest patch first:** if no edge to the new minor exists from your version, update to a newer patch of your current minor first, then check again.

---

## 5. Check 3: Removed APIs and Admin Acks

Every OpenShift minor release ships a newer Kubernetes. When Kubernetes removes an old API version, any Helm chart, pipeline or operator still calling it breaks after the update. OpenShift records which APIs are being called in `APIRequestCount` objects, so you can find the callers first.

```bash
oc get apirequestcounts -o jsonpath='{range .items[?(@.status.removedInRelease!="")]}{.status.removedInRelease}{"\t"}{.metadata.name}{"\n"}{end}'
```

*Lists every API resource that is scheduled for removal and was called recently.*

On Vanya's cluster this printed nothing, which is the result you want. Here is what it printed on a 4.15 cluster before the 4.16 update, when the old flowcontrol API went away in Kubernetes 1.29:

```plaintext
1.29	flowschemas.v1beta2.flowcontrol.apiserver.k8s.io
1.29	prioritylevelconfigurations.v1beta2.flowcontrol.apiserver.k8s.io
```

For releases that remove APIs, Red Hat also adds an admin gate in the `admin-gates` config map in `openshift-config-managed`. The cluster stays not upgradeable until an administrator confirms the migration is done:

```bash
oc -n openshift-config patch cm admin-acks --type=merge \
  --patch '{"data":{"ack-4.15-kube-1.29-api-removals-in-4.16":"true"}}'
```

*Only add the acknowledgement after the callers are migrated. The ack is a promise, not a fix.*

---

## 6. Check 4: Operators and PodDisruptionBudgets

Two things hurt Vanya most last time, and both are easy to find in advance.

#### Operators with a maximum OpenShift version

An OLM operator can declare `olm.maxOpenShiftVersion` in its ClusterServiceVersion. If the installed version only supports 4.19, OLM sets Upgradeable to False. Check every installed operator and its channel:

```bash
oc get csv -A --no-headers | awk '{print $1, $2, $NF}' | sort -u -k2,2
```

*Shows namespace, the CSV name with its version, and phase. Copies of global operators are listed once. Compare each operator's support matrix against the target release.*

Vanya moved the backup operator to its newer channel, which supports 4.20, and the OLM message disappeared within a few minutes.

#### PodDisruptionBudgets that allow zero disruptions

During the update every node is drained. A drain uses the eviction API, and evictions respect PodDisruptionBudgets. A PDB with `minAvailable: 3` on a deployment with 3 replicas can never let one pod go, so the drain waits forever.

```bash
oc get pdb -A | awk 'NR==1 || $5=="0"'
```

```plaintext
NAMESPACE       NAME           MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
policy-quotes   quote-engine   3               N/A               0                     208d
```

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: quote-engine
  namespace: policy-quotes
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: quote-engine
```

*The fixed PDB. One pod may move at a time, so the app keeps 2 of 3 replicas serving while a node drains.*

Also check headroom. Pools update one node at a time by default (`maxUnavailable: 1`), so the remaining workers must fit everything from the node being drained. If your workers already run at 90% of requested CPU, pods will sit in Pending during the rollout.

---

## 7. Check 5: An etcd Backup, Then the Preflight Script

OpenShift does not support rolling a cluster back to an older version. If an update goes badly wrong, the recovery path is restoring etcd from a backup taken on the old version. So take one right before you start, from one control plane node:

```bash
oc debug --as-root node/master-0.ocp.local -- chroot /host /usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

```plaintext
found latest kube-apiserver: /etc/kubernetes/static-pod-resources/kube-apiserver-pod-118
found latest kube-controller-manager: /etc/kubernetes/static-pod-resources/kube-controller-manager-pod-31
found latest kube-scheduler: /etc/kubernetes/static-pod-resources/kube-scheduler-pod-27
found latest etcd: /etc/kubernetes/static-pod-resources/etcd-pod-14
Snapshot saved at /home/core/assets/backup/snapshot_2026-11-28_224517.db
snapshot db and kube resources are successfully saved to /home/core/assets/backup
```

The script writes two files: the etcd snapshot and a `static_kuberesources` archive. Copy both off the node to safe storage. A backup that only lives on a control plane node is lost exactly when you need it.

Vanya wrapped the repeatable checks into one script and ran it on Wednesday, then again an hour before the window:

```bash
#!/usr/bin/env bash
set -euo pipefail

fail=0

report() {
  local title="$1" rows="$2"
  if [ -n "$rows" ]; then
    echo "FAIL  $title"
    echo "$rows"
    fail=1
  else
    echo "OK    $title"
  fi
}

report "cluster operators healthy" \
  "$(oc get co --no-headers | awk '$3!="True" || $4!="False" || $5!="False"')"

report "machine config pools settled" \
  "$(oc get mcp --no-headers | awk '$3!="True" || $4!="False" || $5!="False"')"

report "nodes ready and schedulable" \
  "$(oc get nodes --no-headers | awk '$2!="Ready"')"

report "PDBs allow at least one disruption" \
  "$(oc get pdb -A --no-headers | awk '$5=="0"')"

upgradeable=$(oc get clusterversion version \
  -o jsonpath='{.status.conditions[?(@.type=="Upgradeable")].status}')
if [ "$upgradeable" = "False" ]; then
  report "Upgradeable condition" "$(oc adm upgrade | sed -n '/Upgradeable=False/,/^$/p')"
else
  report "Upgradeable condition" ""
fi

if [ "$fail" -ne 0 ]; then
  echo "NOT READY: fix the items above before starting the update"
  exit 1
fi
echo "READY: take the etcd backup, then start the update"
```

*preflight.sh: read only checks, safe to run any time with a cluster admin login.*

```plaintext
OK    cluster operators healthy
OK    machine config pools settled
OK    nodes ready and schedulable
OK    PDBs allow at least one disruption
OK    Upgradeable condition
READY: take the etcd backup, then start the update
```

![Preflight order in two rows. Top row from left to right: 1, Health, all green. 2, Path, an edge exists. 3, APIs, no old callers. The arrow continues to the bottom row: 4, Blockers, operators and PDBs. 5, Backup, etcd copied off the cluster, in yellow. Then Start, in the window, in black.](../images/openshift-upgrade-prerequisites/1796029562540-797677549.png)

*The order matters: the backup comes last so it captures the cluster exactly as it was.*

1. **Five days before:** run the preflight script and `oc adm upgrade` on the target channel.
2. **Fix what it finds:** degraded operators, cordoned nodes, blocking operators, zero disruption PDBs.
3. **Check removed APIs** and add admin acks only after callers are migrated.
4. **One hour before:** run the script again and confirm READY.
5. **Right before starting:** take the etcd backup and copy it off the cluster.

> 💡 **What changed**
> 
> The second Saturday, the update to 4.20.8 started at 11:05 PM and the last worker came back at 1:50 AM, well inside the window. The quote engine never dropped below two replicas. Vanya did not learn a single new trick. The difference was doing the checks on Wednesday instead of discovering them at midnight.

---

## 8. Common Myths

**✅ Pros**

- Reality: the cluster only blocks some problems; PDBs and capacity are your job to check.
- Reality: OpenShift has no supported downgrade, so the etcd backup is the safety net.
- Reality: Upgradeable False blocks minor updates but still allows patch updates.
- Reality: the admin ack only records that you migrated; it fixes nothing on its own.

**❌ Cons**

- Myth: if the console shows an update button, the cluster is ready.
- Myth: if it goes wrong, you can simply roll back to the old version.
- Myth: Upgradeable False means the cluster cannot be updated at all.
- Myth: adding the admin ack is what makes removed APIs safe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running checks only on the night | No time left to fix blockers | Run them days before and again just before |
| Ignoring a Degraded operator | It stays degraded or blocks the rollout | Fix every Degraded operator first |
| Leaving PDBs at zero allowed disruptions | Drains hang for hours | Use maxUnavailable: 1 or enough replicas |
| Keeping the etcd backup on the node | It is lost with the node | Copy it to storage outside the cluster |
| Using --force to skip checks | Signature and precondition checks are bypassed | Fix the reason instead of forcing |

---

## 10. Interview Questions on This Topic

Platform and SRE interviews for OpenShift roles often include an upgrade planning question, usually framed as a story.

| Question | What a strong answer includes |
|---|---|
| What do you check before an OpenShift update? | co, mcp, nodes, update path, removed APIs, operators, PDBs, capacity, etcd backup |
| What does Upgradeable False mean? | Minor updates are blocked, patch updates still allowed, read the reason |
| Why might a drain hang? | PDB with zero allowed disruptions, or no room for evicted pods |
| How do you find removed API users? | APIRequestCount with removedInRelease, then migrate and ack |
| Can you roll back an OpenShift update? | No supported downgrade; restore etcd from a backup |

#### A weak answer and a strong one

> I check that all the pods are running and then click update in the console.

> A few days before, I confirm every cluster operator and machine config pool is healthy and no node is cordoned. I set the next stable channel and read oc adm upgrade for a path and any Upgradeable False reason. I check APIRequestCount for removed APIs, look for operators with a max OpenShift version, and find PDBs with zero allowed disruptions. Right before starting I take an etcd backup and copy it off the cluster, because there is no supported downgrade.

The strong answer follows the order things fail in, and knows rollback is not an option.

---

## 11. Try This Today

You can practise the two most useful checks for free, without an OpenShift cluster.

- **See the update graph:** run `curl -sH 'Accept: application/json' 'https://api.openshift.com/api/upgrades_info/v1/graph?channel=stable-4.20' | jq -r '.nodes[].version' | sort -V | tail -5` to list the newest versions in that channel.
- **Reproduce a stuck drain:** create a kind cluster with one control plane node and two workers, deploy 3 replicas of nginx with a PDB of `minAvailable: 3`, then run `kubectl drain` on one worker with `--ignore-daemonsets` and watch the eviction get refused.
- **Fix it:** change the PDB to `maxUnavailable: 1` and drain again. It completes.
- **Write it down:** adapt the preflight script above into your own checklist.

---

## 12. Key Takeaways

- Run prerequisite checks days before the window, then again right before it.
- Every cluster operator, machine config pool and node must be healthy before you start.
- Upgradeable False blocks minor updates; the reason tells you which source raised it.
- Find removed API callers with APIRequestCount, migrate them, then add the admin ack.
- Operators with a max OpenShift version and PDBs with zero allowed disruptions are the classic blockers.
- Take an etcd backup right before the update and keep it off the cluster.
- Next up is **Cluster Version Operator**, which explains the component that reads the release payload and drives every one of these updates.
