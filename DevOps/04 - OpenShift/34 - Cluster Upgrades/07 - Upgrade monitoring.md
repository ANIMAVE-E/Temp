# Upgrade monitoring

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-upgrade-monitoring

Aarav ran the OpenShift platform for a logistics company in Pune. The production cluster had 3 control plane nodes and 12 workers, and it carried the delivery app used by about 9,000 riders across Maharashtra. The update from 4.19.14 to 4.20.6 was planned for a Saturday night window between 11 PM and 3 AM. Aarav clicked Update in the web console and watched the progress bar crawl.

At 1:10 AM the page said *Cluster version is 4.20.6*. Aarav posted "upgrade done" in the team channel and went to sleep. What the screen did not shout was that only the control plane had finished. The worker pool was still rolling, and worker 7 had been stuck in drain for an hour because a Kafka pod could not be evicted. By Sunday 10 AM four workers were still on the old version, one was cordoned, and the morning batch of 40,000 delivery manifests ran on reduced capacity and finished 50 minutes late. Nothing had failed loudly. Aarav had simply been watching the wrong signal.

![Map of this topic. A black header node, Upgrade monitoring, points to six parts in a dashed box. ClusterVersion, target, progress and history. Alerts and metrics, what fires during updates. Cluster operators, Available, Progressing and Degraded. Upgrade night, Aarav's false finish. Pools and nodes, drain, reboot and Ready. Interview questions, what they really ask.](../images/openshift-upgrade-monitoring/1796029518335-886589749.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Upgrade Monitoring Means

> 💡 **In one line**
> 
> Upgrade monitoring is watching every layer that an OpenShift update touches, the ClusterVersion, the cluster operators, the MachineConfigPools, the nodes and the alerts, until all of them report the new version and a healthy state, not just until the progress bar stops.

An OpenShift 4 update is not one action. The **Cluster Version Operator** (CVO) downloads the new release image and applies hundreds of manifests in a fixed order. Each **cluster operator** then updates its own component. Finally the **Machine Config Operator** (MCO) rolls a new operating system image and configuration to every node, one pool at a time.

Each layer has its own status, and they finish at different times. Monitoring means knowing which signal belongs to which layer and what normal looks like, so you know about trouble before your users do.

---

## 2. Where the Signals Live

This is the order an update moves through a cluster. You can query every box with `oc`.

![How an update flows through the cluster, in two rows. Top row from left to right: ClusterVersion with the new target, shown in black. Operators, which update in order. MCO, the Machine Config Operator, highlighted in yellow, which renders the new node config. An arrow goes down to the second row: Pools, highlighted in yellow, master first and then worker. Nodes, which drain and reboot. Finally, in black, really done, when all pools show UPDATED.](../images/openshift-upgrade-monitoring/1796029519011-741401954.png)

*The update is only finished when the last box is true, not when the first one says so.*

| Layer | Command | What healthy looks like at the end |
|---|---|---|
| ClusterVersion | oc get clusterversion | AVAILABLE True, PROGRESSING False, new VERSION |
| Cluster operators | oc get co | All show the new version, True, False, False |
| MachineConfigPools | oc get mcp | UPDATED True, UPDATING False, DEGRADED False |
| Nodes | oc get nodes | All Ready, none SchedulingDisabled, new kubelet version |
| Alerts | Observe, Alerting in the console | No critical or warning alerts about operators or nodes |

---

## 3. Reading the ClusterVersion

The ClusterVersion object, always named `version`, is where the CVO writes its progress.

```bash
oc get clusterversion
```

*One line summary: current version, whether the CVO is still progressing and a short status message.*

On a cluster in the middle of a 4.19 to 4.20 update the output looks like this; your numbers will differ.

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.19.14   True        True          47m     Working towards 4.20.6: 712 of 908 done (78% complete), waiting on machine-config
```

The message tells you how many manifests are applied and which operator the CVO is waiting on. If the same *waiting on* name sits there for a long time, that operator is your first lead.

#### A richer summary

```bash
oc adm upgrade
```

*Shows the current version, the channel, any Upgradeable or Failing conditions and the available updates.*

```plaintext
info: An upgrade is in progress. Working towards 4.20.6: 712 of 908 done (78% complete), waiting on machine-config

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.20 (available channels: candidate-4.20, candidate-4.21, eus-4.20, fast-4.20, fast-4.21, stable-4.20)
No updates available. You may still upgrade to a specific release image with --to-image or wait for new updates to be available.
```

Recent `oc` clients also ship `oc adm upgrade status`, which splits the picture into a control plane section and a worker section with per pool completion. On some client versions it is a Technology Preview behind `OC_ENABLE_CMD_UPGRADE_STATUS=true`, so check `--help` on your client.

#### The history and the conditions

```bash
oc get clusterversion version -o jsonpath='{range .status.history[*]}{.version}{"\t"}{.state}{"\t"}{.startedTime}{"\t"}{.completionTime}{"\n"}{end}'
oc get clusterversion version -o jsonpath='{range .status.conditions[*]}{.type}{"="}{.status}{"  "}{.message}{"\n"}{end}'
```

*The first command lists every update the cluster has done. The second prints each condition with its message.*

```plaintext
4.20.6	Partial	2026-11-28T17:32:05Z	
4.19.14	Completed	2026-09-20T18:01:44Z	2026-09-20T19:12:09Z

RetrievedUpdates=True  
ReleaseAccepted=True  Payload loaded version="4.20.6" image="quay.io/openshift-release-dev/ocp-release@sha256:..."
Available=True  Done applying 4.19.14
Failing=False  
Progressing=True  Working towards 4.20.6: 712 of 908 done (78% complete), waiting on machine-config
Upgradeable=True  
```

**Partial** in the history means the update has started but not finished. The condition to watch most closely is `Failing`. When it turns True, its message says exactly what the CVO could not do.

---

## 4. Watching the Cluster Operators

There are around 30 cluster operators, such as etcd, kube-apiserver, ingress and machine-config. Each reports three conditions.

```bash
oc get co
```

```plaintext
NAME                       VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication             4.20.6    True        False         False      12m
etcd                       4.20.6    True        False         False      41m
ingress                    4.20.6    True        False         False      9m
kube-apiserver             4.20.6    True        False         False      22m
machine-config             4.19.14   True        True          False      3m      Working towards 4.20.6
monitoring                 4.20.6    True        False         False      7m
network                    4.20.6    True        False         False      18m
```

- **AVAILABLE:** the component works. False here is serious and usually means user impact.
- **PROGRESSING:** the operator is rolling out a change. True is normal during an update.
- **DEGRADED:** the operator cannot reach its desired state. A brief flip can be normal while pods restart; Degraded for more than a few minutes needs a look.

```bash
oc describe co machine-config | sed -n '/Conditions:/,/Extension:/p'
```

*Prints just the conditions block, with full messages.*

> **Note**
> 
> The order of operators is fixed by the release. etcd and kube-apiserver go early, machine-config goes near the end. If machine-config is the one being waited on, the control plane nodes are being updated and rebooted one by one, which can take 30 minutes or more on its own.

---

## 5. Machine Config Pools and Nodes

This is the layer Aarav missed. The MCO puts nodes into pools, by default `master` and `worker`. The CVO counts the update as complete once the control plane is done, but the worker pool keeps rolling after that. On a big cluster the workers can take hours.

```bash
oc get mcp
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-8c1d0f4b7e2a9c55d6f3b1e0a4c7d922   True      False      False      3              3                   3                     0                      412d
worker   rendered-worker-1f7a3c9e5b2d8a0466e1c7f9b3d5a812   False     True       False      12             7                   7                     0                      412d
```

Workers: 7 of 12 updated. They are done only when UPDATED is True and UPDATEDMACHINECOUNT equals MACHINECOUNT.

![How one node is updated inside a pool, in two rows. Top row: pick a node, up to maxUnavailable at a time. Cordon, so no new pods land there. Drain, highlighted in yellow because PodDisruptionBudgets can block. Arrow down to the second row: apply, the new files and OS image. Reboot, the node is briefly NotReady. Finally, in black, uncordon, and the node state becomes Done.](../images/openshift-upgrade-monitoring/1796029519779-205081036.png)

*Every node goes through this cycle. A node stuck at drain is the most common reason a pool stops moving.*

#### Which node is in which state

```bash
oc get nodes
oc get node worker-7 -o jsonpath='{.metadata.annotations.machineconfiguration\.openshift\.io/state}{"\n"}'
```

*The node list shows cordoned nodes. The state annotation is set by the Machine Config Daemon: Working, Done or Degraded.*

```plaintext
NAME        STATUS                     ROLES                  AGE    VERSION
master-0    Ready                      control-plane,master   412d   v1.33.5
worker-6    Ready                      worker                 412d   v1.33.5
worker-7    Ready,SchedulingDisabled   worker                 412d   v1.32.7
worker-8    Ready                      worker                 412d   v1.32.7

Working
```

worker 7 is cordoned, still on the old kubelet, and Working. If that lasts beyond 20 minutes, read its daemon log.

```bash
oc -n openshift-machine-config-operator get pods -o wide --field-selector spec.nodeName=worker-7 -l k8s-app=machine-config-daemon
oc -n openshift-machine-config-operator logs machine-config-daemon-x7k2p -c machine-config-daemon --tail=20
```

*Find the daemon pod for the node, then read its last lines.*

```plaintext
I1129 00:21:14.118230    5121 drain.go:153] Draining failed with: error when evicting pods/"kafka-broker-2" -n "orders": Cannot evict pod as it would violate the pod's disruption budget., retrying
```

That single line explains Aarav's whole Sunday. You can only fix what you can see.

---

## 6. Alerts, Metrics and a Watch Script

The platform monitoring stack already ships alerts that matter during updates. You see them under **Observe, Alerting** in the web console, and they go to whatever receivers you set in Alertmanager.

| Alert | What it tells you | What to check |
|---|---|---|
| ClusterOperatorDegraded | An operator has been Degraded for a while | oc describe co for its message |
| ClusterOperatorDown | An operator reports Available False | oc get co, then the operator namespace pods |
| ClusterVersionOperatorDown | The CVO itself is not running or scraped | Pods in openshift-cluster-version |
| MCDDrainError | A node drain keeps failing | PDBs and pods on that node |
| MCDRebootError | A node could not reboot into the new config | Daemon logs and the node console |
| KubeNodeNotReady | A node has been NotReady for too long | oc describe node and the node journal |
| PodDisruptionBudgetAtLimit | A PDB allows no more evictions | Replicas and readiness of that app |

In **Observe, Metrics** you can also query the metrics behind these alerts. Two useful ones during an update:

```plaintext
cluster_operator_conditions{condition="Degraded"} == 1
cluster_operator_up == 0
```

*The first returns any operator currently Degraded. The second returns any operator reporting itself unavailable.*

#### A small terminal dashboard

Many teams keep a simple loop running for the whole window that prints only what is still moving or unhealthy.

```bash
#!/usr/bin/env bash
set -euo pipefail

while true; do
  clear
  date '+%H:%M:%S'
  oc get clusterversion
  echo
  echo "Operators not yet settled:"
  oc get co --no-headers | awk '$3 != "True" || $4 != "False" || $5 != "False"'
  echo
  oc get mcp
  echo
  echo "Nodes not plainly Ready:"
  oc get nodes --no-headers | awk '$2 != "Ready"'
  sleep 60
done
```

*watch-upgrade.sh: every minute, the version line, any operator not Available True, Progressing False and Degraded False, the pools, and any node not plainly Ready.*

---

## 7. Aarav's Next Upgrade, Replayed Properly

Three months later the same cluster moved to 4.20.10. This time Aarav wrote a short runbook and followed it.

1. **Before starting:** `oc get co` and `oc get mcp` show everything healthy, and the time of each step goes into a shared note.
2. **Start and watch:** run `watch-upgrade.sh` in one terminal and keep Observe, Alerting open in the console.
3. **Control plane:** follow the *waiting on* message; expect etcd and kube-apiserver early and machine-config last.
4. **Masters:** watch the master pool go to UPDATED True with 3 of 3, one reboot at a time.
5. **Workers:** watch UPDATEDMACHINECOUNT climb; if a node stays cordoned for more than 20 minutes, read its daemon log.
6. **Declare done only when:** every pool is UPDATED True, every node is Ready and schedulable on the new kubelet version, and no update related alert is firing.

At 1:05 AM the CVO reported 4.20.10, and this time Aarav kept watching. The worker pool finished at 2:20 AM. One node sat in drain for 12 minutes because a deployment had a single replica behind a strict budget; Aarav saw it in the daemon log, scaled the deployment to 2 replicas and the drain went through. The team channel got the "done" message at 2:24 AM with screenshots of all three commands.

> 💡 **What changed**
> 
> The cluster and the tools were the same. Aarav stopped trusting one progress bar and started reading the layer the update was actually on: ClusterVersion for the control plane, pools for the nodes, and the daemon log for the node that was not moving.

---

## 8. Common Myths

**✅ Pros**

- Reality: Cluster version done means the control plane is done; worker pools can keep rolling for hours.
- Reality: a short Degraded flip while pods restart is normal; a long one is what needs action.
- Reality: the default platform alerts already cover operators, drains and nodes during updates.
- Reality: the oc output tells you which operator or node is slow, so you rarely need to guess.

**❌ Cons**

- Myth: once the console says the new version, the update is finished.
- Myth: any Degraded True during an update means the update has failed.
- Myth: you need a separate monitoring tool to watch an OpenShift update.
- Myth: a stuck progress bar can only be explained by Red Hat Support.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Watching only the console progress bar | Worker pools are still updating when you declare done | Check oc get mcp until every pool is UPDATED True |
| Starting an update on an unhealthy cluster | An already Degraded operator blocks or slows the update | Make sure all operators and pools are healthy first |
| Panicking at the first Degraded flip | People cancel or force things that would have settled | Give it a few minutes, then read the condition message |
| Never reading the daemon log | A drain blocked by a PDB goes unnoticed for hours | Read the machine-config-daemon log of any slow node |
| Silencing all alerts for the window | Real problems hide behind the silence | Silence only known noisy alerts, and for the window only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you monitor an OpenShift update? | ClusterVersion, cluster operators, MachineConfigPools, nodes and alerts, in that order |
| The console shows the new version. Is the update done? | Only the control plane; check the worker pools with oc get mcp |
| A pool has been updating for two hours. What do you do? | Find the cordoned node, read its daemon log, look for drain or reboot errors |
| What does Failing True on ClusterVersion mean? | The CVO cannot apply part of the release; the condition message names what |
| Which alerts matter during an update? | ClusterOperatorDegraded, ClusterOperatorDown, MCDDrainError, MCDRebootError, KubeNodeNotReady |

#### A weak answer and a strong one

> I open the web console and wait until the progress bar shows that the cluster is on the new version.

> I watch it layer by layer. oc get clusterversion and oc adm upgrade show the CVO progress and which operator it is waiting on. oc get co shows Available, Progressing and Degraded for each operator. Once the control plane is done I switch to oc get mcp and oc get nodes, because the worker pool keeps rolling after the CVO finishes. If a node stays cordoned I read its machine-config-daemon log; last time it was a PodDisruptionBudget blocking the drain. I call it done only when every pool is updated and no update alerts are firing.

---

## 11. Try This Today

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account. It is a single node cluster and cannot be updated in place, but every status object is there.
- **Read the top layer:** run `oc get clusterversion`, `oc adm upgrade` and the history jsonpath command from section 3, and note the version and channel.
- **Read the lower layers:** run `oc get co`, `oc get mcp` and `oc get nodes`, and find the state annotation on your node.
- **Run the script:** save `watch-upgrade.sh`, check it with `shellcheck` and run it.

---

## 12. Key Takeaways

- An OpenShift update moves through ClusterVersion, cluster operators, the Machine Config Operator, pools and nodes, and each layer has its own status.
- oc get clusterversion and oc adm upgrade show CVO progress and the operator it is waiting on; the Failing condition explains real problems.
- The CVO reports the new version when the control plane is done; worker pools can keep updating long after that.
- oc get mcp, oc get nodes and the machine-config-daemon log show exactly which node is slow and why.
- Platform alerts like ClusterOperatorDegraded and MCDDrainError already cover the most common update problems.
- Next up is **Upgrade failures**, which takes the signals from this topic and walks through fixing the problems they reveal.
