# Minor upgrades

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-minor-upgrades

Harsh led the platform team at a logistics company in Gurugram. One OpenShift cluster, 3 control plane nodes and 57 workers, ran the parcel tracking system for 120 delivery hubs. The cluster was on 4.18, and the team had agreed to move to 4.19. Getting a four hour window was hard. Four teams had to sign off, and the only slot was Saturday from 11 PM to 3 AM, when parcel scans dropped to a few hundred an hour.

At 11 PM Harsh ran `oc adm upgrade --to-latest` and got 4.18.16, not 4.19. The cluster was still on `stable-4.18`. Harsh switched the channel and 4.19 versions appeared, but the update would not start. The cluster said `Upgradeable=False` for two reasons: it wanted an admin acknowledgement about removed Kubernetes APIs, and a third party backup Operator was marked as incompatible with anything newer than 4.18. Harsh spent two hours reading vendor notes. At 3 AM the window closed with nothing upgraded, and getting a new slot took nine days.

None of those blockers were hard to fix. They just had to be found on Thursday, not at midnight on Saturday. This topic is the process Harsh used the second time.

![Map of this topic. A black header node, Minor upgrades, points to six parts. What a minor upgrade is, for example 4.18 to 4.19. Pre checks for APIs, Operators and cluster health. What happens inside, the CVO, Operators and nodes. Harsh's lost window, four hours and no upgrade. The Upgradeable gate, admin acks and blockers. And interview questions, what they ask.](../images/openshift-minor-upgrades/1796029830935-488043146.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Minor Upgrade Is

> 💡 **In one line**
> 
> A minor upgrade moves an OpenShift cluster from one minor version to the next, such as 4.18 to 4.19, which brings a newer Kubernetes version, new features and sometimes removed APIs, so it needs a channel change and pre checks that a patch update does not.

OpenShift versions look like `4.y.z`. The **y** is the minor version and the **z** is the patch. Each new minor ships with a newer Kubernetes release. For example, 4.18 is based on Kubernetes 1.31 and 4.19 on Kubernetes 1.32. That jump is why minor upgrades need more care: APIs can be removed, Operators may need newer versions and default behaviour can change.

You also cannot skip a minor. From 4.18 you go to 4.19, then to 4.20. And there is no supported way back. OpenShift does not support downgrades, so once the control plane is on 4.19, recovery from a disaster means restoring an etcd backup, not clicking undo.

---

## 2. Minor, Patch and EUS to EUS Compared

|  | Patch update | Minor upgrade | EUS to EUS |
|---|---|---|---|
| Example | 4.18.9 to 4.18.16 | 4.18.16 to 4.19.6 | 4.18 to 4.20 |
| Channel change | No | Yes, to stable-4.19 | Yes, to eus-4.20 |
| Blocked by Upgradeable=False | No | Yes | Yes |
| Kubernetes version changes | No | Yes, one minor | Yes, two minors |
| Worker reboots | Usually once | Usually once | Once, if worker pools stay paused |
| Typical prep | Read the errata | API checks, Operator checks, backup | All of that for both versions |

EUS to EUS is not a real skip. The control plane still passes through 4.19 on the way to 4.20. The trick is that you pause the worker pools, so the workers reboot only once at the end. It only works between even numbered releases.

---

## 3. What Happens During a Minor Upgrade

![Two rows showing the upgrade flow. Top row from left to right: change channel to stable-4.19, pick the target with oc adm upgrade --to, then the Cluster Version Operator gets the release image and checks its signature, in yellow. Bottom row: the Operators update with etcd and the API server early, then the Machine Config Operator rolls the nodes by draining, updating and rebooting each one, in yellow, and finally 4.19 runs everywhere with all pools updated, in black.](../images/openshift-minor-upgrades/1796029832021-284530758.png)

*The Cluster Version Operator updates the platform, then the Machine Config Operator updates the nodes.*

- **Release image:** every OpenShift version is one release image on quay.io that lists the exact image of every platform component. The CVO downloads it and verifies Red Hat's signature.
- **Operators in order:** the CVO applies the new manifests in a fixed order of run levels. etcd and the Kubernetes API server move early, and dozens of Cluster Operators follow.
- **Nodes:** the Machine Config Operator (MCO) then updates Red Hat Enterprise Linux CoreOS on each node. It cordons, drains, updates and reboots one control plane node at a time, and workers according to the pool's `maxUnavailable`, which is 1 by default.

On a cluster this size, the control plane part usually takes an hour or more. Worker rollout depends on node count and how fast pods drain. With 57 workers rolling one at a time, Harsh's workers alone took about 90 minutes.

---

## 4. The Upgradeable Gate

Before any minor upgrade, the CVO looks at one condition on the ClusterVersion object: `Upgradeable`. If it is `False`, minor upgrades are blocked, while patch updates still work.

![Three sources feed the Upgradeable condition on ClusterVersion, shown in black. Admin acks about API removals, in yellow. OLM Operators with a maxOpenShiftVersion, in white. Cluster Operators, any one of which can block, in white. From the condition, True in yellow means a minor update can start, and False in grey means only patch updates are allowed.](../images/openshift-minor-upgrades/1796029833363-71047443.png)

*One condition, many possible reasons. Read every one of them.*

Here is roughly what Harsh saw on that Saturday. Your exact wording will differ by version.

```bash
oc adm upgrade
```

```plaintext
Cluster version is 4.18.16

Upgradeable=False

  Reason: MultipleReasons
  Message: Cluster should not be upgraded between minor versions for multiple reasons: AdminAckRequired,ClusterOperatorsNotUpgradeable
  * Kubernetes 1.32 and therefore OpenShift 4.19 remove several APIs which require admin consideration.
  * Cluster operator operator-lifecycle-manager should not be upgraded between minor versions: ClusterServiceVersions blocking cluster upgrade: backup/dataguard-operator.v3.2.0 is incompatible with OpenShift minor versions greater than 4.18

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.19 (available channels: candidate-4.18, candidate-4.19, eus-4.18, fast-4.18, fast-4.19, stable-4.18, stable-4.19)

Recommended updates:

  VERSION     IMAGE
  4.19.6      quay.io/openshift-release-dev/ocp-release@sha256:4d8a2f6c1e9b3a70d5c2e8f4b1a69c3d7e0f5b2a8c4d1e6f9a3b7c0d5e2f8a14
```

- **Admin acks:** when Kubernetes removes APIs, Red Hat adds a gate that waits until an admin confirms the cluster no longer depends on them.
- **OLM Operators:** an Operator can declare `olm.maxOpenShiftVersion`. OLM then blocks minor upgrades above that version until you update the Operator.
- **Cluster Operators:** any platform Operator can set Upgradeable to False, for example while a configuration it cannot carry forward is in place.

---

## 5. Pre Checks You Run Days Before

Harsh now runs this script on the Thursday before every minor window. It changes nothing.

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "== Upgradeable"
oc get clusterversion version -o jsonpath='{range .status.conditions[?(@.type=="Upgradeable")]}{.status}{"  "}{.reason}{"\n"}{end}'
echo "== Unhealthy Cluster Operators"
oc get co --no-headers | awk '$3!="True" || $4!="False" || $5!="False"'
echo "== Nodes not Ready"
oc get nodes --no-headers | awk '$2!="Ready"'
echo "== MachineConfigPools"
oc get mcp
echo "== APIs removed in a coming release that are still called"
oc get apirequestcounts -o jsonpath='{range .items[?(@.status.removedInRelease!="")]}{.status.removedInRelease}{"\t"}{.status.requestCount}{"\t"}{.metadata.name}{"\n"}{end}'
```

*Shows the Upgradeable condition, unhealthy Operators, nodes that are not Ready, pool status and deprecated APIs still in use.*

```plaintext
== Upgradeable
False  MultipleReasons
== Unhealthy Cluster Operators
== Nodes not Ready
== MachineConfigPools
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-6f2a9c41b7e3d58a0c19e4f27b6d3a85   True      False      False      3              3                   3                     0                      398d
worker   rendered-worker-1b8e4d07c3a95f62e7d0a1c4b9f3e826   True      False      False      57             57                  57                    0                      398d
== APIs removed in a coming release that are still called
1.32	14	flowschemas.v1beta3.flowcontrol.apiserver.k8s.io
1.32	14	prioritylevelconfigurations.v1beta3.flowcontrol.apiserver.k8s.io
```

Empty sections are good news. The last section matters most. Something still called the old `v1beta3` flow control APIs, which Kubernetes 1.32 removes. You find the caller by looking at the user agents in `oc get apirequestcounts flowschemas.v1beta3.flowcontrol.apiserver.k8s.io -o yaml`. In Harsh's case it was an old monitoring agent, fixed by upgrading its Helm chart.

#### Giving the admin acknowledgement

Only after the callers are fixed do you acknowledge the gate. The key is named in the Upgradeable message and in Red Hat's guide for that release.

```bash
oc -n openshift-config patch cm admin-acks --type=merge --patch '{"data":{"ack-4.18-kube-1.32-api-removals-in-4.19":"true"}}'
```

*Use the exact key your cluster asks for.*

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: admin-acks
  namespace: openshift-config
data:
  ack-4.18-kube-1.32-api-removals-in-4.19: "true"
```

*The ConfigMap after the patch. GitOps teams can manage it this way.*

For the backup Operator, Harsh changed its Subscription channel to the vendor's 3.3 stream, which supports 4.19, and waited for the new CSV to reach `Succeeded`. The Operator block disappeared on its own.

---

## 6. Starting and Watching the Upgrade

Take an etcd backup first. It runs on one control plane node and writes a snapshot plus static pod resources.

```bash
oc debug --as-root node/master-0 -- chroot /host /usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

```plaintext
Starting pod/master-0-debug ...
found latest kube-apiserver: /etc/kubernetes/static-pod-resources/kube-apiserver-pod-21
found latest kube-controller-manager: /etc/kubernetes/static-pod-resources/kube-controller-manager-pod-14
found latest kube-scheduler: /etc/kubernetes/static-pod-resources/kube-scheduler-pod-12
found latest etcd: /etc/kubernetes/static-pod-resources/etcd-pod-9
Snapshot saved at /home/core/assets/backup/snapshot_2026-11-28_230412.db
snapshot db and kube resources are successfully saved to /home/core/assets/backup

Removing debug pod ...
```

Copy that folder off the node. A backup that lives only on the cluster does not help when the cluster is gone. Then change the channel and pick the exact target.

```bash
oc adm upgrade channel stable-4.19
oc adm upgrade --to=4.19.6
```

```plaintext
Requested update to 4.19.6
```

Now watch it. These outputs are from the middle of Harsh's second window.

```bash
oc get clusterversion
oc get co | grep -v '4.19.6'
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.18.16   True        True          38m     Working towards 4.19.6: 512 of 903 done (56% complete), waiting on network

NAME                 VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
machine-config       4.18.16   True        False         False      398d
network              4.18.16   True        True          False      398d    DaemonSet "/openshift-ovn-kubernetes/ovnkube-node" is not available (awaiting 6 nodes)
```

When the control plane is done, ClusterVersion says `Cluster version is 4.19.6`, but workers can still be rolling. Keep watching `oc get mcp` until the worker pool shows `UPDATED True` and `UPDATEDMACHINECOUNT` equals the machine count.

> 💡 **Patience beats force**
> 
> If the update looks stuck, read the Cluster Operator that is Progressing or Degraded, and the node the MCO is draining. A pod with a PodDisruptionBudget that allows zero disruptions is the classic reason. Flags like --force and --allow-upgrade-with-warnings skip safety checks; they are not a fix for a slow upgrade.

---

## 7. Harsh's Second Window

Nine days later, Harsh ran the same upgrade with a proper runbook.

1. **Monday:** read the 4.19 release notes and Red Hat's guide for preparing to update to 4.19.
2. **Tuesday:** patch to the latest 4.18.z that has a path to 4.19, which was 4.18.16, in a short normal window.
3. **Wednesday:** run the pre check script, upgrade the monitoring agent, and move the backup Operator to its 3.3 channel.
4. **Thursday:** confirm no requests to removed APIs, then give the admin ack. `Upgradeable` turns `True`.
5. **Saturday 11 PM:** etcd backup copied to object storage, channel changed to `stable-4.19`, `oc adm upgrade --to=4.19.6`.
6. **Saturday 1:40 AM:** worker pool updated, all Cluster Operators on 4.19.6, tracking dashboards normal, change closed.

The upgrade took 2 hours 40 minutes, inside the same four hour window that had been wasted before. Parcel scans never dropped below normal for that hour.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift does not support downgrades; your safety net is a tested etcd backup and good pre checks.
- Reality: you must go one minor at a time, and EUS to EUS still passes through the odd release.
- Reality: Upgradeable=False blocks minor upgrades only; patch updates keep flowing.
- Reality: the admin ack is a confirmation that you checked, not a box to tick blindly.

**❌ Cons**

- Myth: if 4.19 goes badly, you can roll back to 4.18.
- Myth: you can jump straight from 4.18 to 4.20 on any cluster.
- Myth: Upgradeable=False means the cluster cannot take any update.
- Myth: admin acks are just paperwork, so ack them all on day one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running pre checks in the window | Blockers eat the whole window | Run them days before and fix them |
| Forgetting the channel change | Only patch versions are offered | Switch to stable-4.y+1 before choosing the target |
| Acking without checking API usage | Apps break when old APIs vanish | Check apirequestcounts and fix callers first |
| Using --force to get past a blocker | Signature and precondition checks are skipped | Fix the reason in the Upgradeable message |
| Leaving the etcd backup on the node | No backup when the node or cluster is lost | Copy it to safe storage before starting |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you upgrade OpenShift from 4.18 to 4.19? | Latest 4.18.z, pre checks, admin acks, backup, channel change, --to, watch Operators and pools |
| What does Upgradeable=False mean? | Minor upgrades blocked, patches allowed, read the reasons and fix them |
| How do you find workloads using removed APIs? | APIRequestCount objects, removedInRelease, user agents |
| Can you roll back a minor upgrade? | No supported downgrade; restore from etcd backup is disaster recovery |
| What is EUS to EUS? | Even to even, control plane passes through the odd release, worker pools paused so they reboot once |

#### A weak answer and a strong one

> I would select the new version in the web console and click Update, then wait for it to finish.

> First I patch to the latest 4.18.z that has an edge to 4.19. Days before the window I check the Upgradeable condition, fix callers of removed APIs using APIRequestCounts, update any Operator whose maxOpenShiftVersion is 4.18, and give the admin ack. In the window I take an etcd backup, switch to stable-4.19, run oc adm upgrade --to with the tested version, and watch Cluster Operators and MachineConfigPools. Downgrades are not supported, so the prep is the safety net.

---

## 11. Try This Today

You can see which 4.18 versions are allowed to jump to 4.19 using Red Hat's public update graph. No cluster or login is needed.

```bash
curl -s -H 'Accept: application/json' 'https://api.openshift.com/api/upgrades_info/v1/graph?channel=stable-4.19&arch=amd64' | jq -r '. as $g | $g.edges[] | select($g.nodes[.[0]].version | startswith("4.18.")) | "\($g.nodes[.[0]].version) -> \($g.nodes[.[1]].version)"' | sort -V | tail -5
```

*Lists edges that start on a 4.18 version inside the stable-4.19 channel.*

```plaintext
4.18.15 -> 4.19.5
4.18.16 -> 4.19.4
4.18.16 -> 4.19.5
4.18.16 -> 4.19.6
4.18.17 -> 4.19.6
```

- **Find the floor:** note the oldest 4.18 version that has any edge to 4.19. Clusters older than that must patch first.
- **Read the prep guide:** open Red Hat's documentation page on preparing to update to the next minor and list every admin ack it mentions.
- **Write a runbook:** turn Harsh's six steps into a checklist with an owner and a day for each step.

---

## 12. Key Takeaways

- A minor upgrade moves 4.y to 4.y+1, changes the Kubernetes version and needs a channel change.
- Upgradeable=False blocks minor upgrades only, and its reasons are admin acks, OLM Operators or Cluster Operators.
- Run pre checks days before the window: removed APIs, Operator compatibility, healthy Operators, nodes and pools.
- Take and copy an etcd backup, use `oc adm upgrade --to` with a tested version and watch both ClusterVersion and MachineConfigPools.
- There is no supported downgrade, so preparation is the real rollback plan.
- Next up is **Patch upgrades**, which covers the frequent 4.y.z updates that bring bug and security fixes and still reboot your nodes.
