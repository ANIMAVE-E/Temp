# Upgrade process

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-upgrade-process

Charvi runs the platform team at an online exam company in Hyderabad. Their OpenShift cluster has 3 control plane nodes and 24 workers on VMware, and on a normal weekday it serves mock tests to around 40,000 students. In the last update, a colleague set the worker pool to update six nodes at once to finish faster, and started on a Friday afternoon.

By 6 PM, a quarter of the workers were draining or rebooting at the same time as evening practice tests began. The exam service lost a quarter of its capacity, pods sat in Pending, and about 1,200 students saw errors halfway through a timed test. Support handled refund requests for a week. This time the cluster had to go from 4.20.8 to 4.21.4, and Charvi wanted a process nobody would remember for the wrong reasons.

![Map of this topic. A black header node, Upgrade process, points to a dashed box with six parts in two rows of three. Two phases, control plane then nodes. Planning the window, times and order. Starting the update, CLI or console. Node rollout, canary, pause and batches. Watching and finishing, Charvi's night. Interview questions, what they really ask.](../images/openshift-upgrade-process/1796029961544-693340052.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Upgrade Process Is

> 💡 **In one line**
> 
> The OpenShift upgrade process is the sequence in which the Cluster Version Operator updates every cluster operator to a new release, followed by the Machine Config Operator draining, updating and rebooting each node pool, all while applications keep running.

OpenShift updates are rolling and in place. You do not build a new cluster and migrate. The same nodes are updated one after another, and well designed applications with several replicas keep serving throughout. That is also why a careless rollout hurts: capacity drops while nodes are away, and you decide how much.

This lesson assumes the prerequisites from earlier are done: a healthy cluster, a valid update path, no blockers and a fresh etcd backup.

---

## 2. The Two Phases: Control Plane, Then Nodes

![Flow of an update from top to bottom. oc adm upgrade sets the desired version, in black. The CVO applies the payload, in yellow. It updates the Cluster operators in run levels. From there two branches: the Master pool, updated one node at a time, and Worker pools, updated maxUnavailable nodes at a time. Both lead to the final black node, Cluster on new version, with all pools Updated.](../images/openshift-upgrade-process/1796029966182-528889601.png)

*The CVO handles the operators. The Machine Config Operator rolls the pools, and worker pools can be held back.*

- **Phase 1, operators:** the CVO applies the new payload. etcd, the API servers, networking, ingress and the other operators move to the new version in run level order. Control plane components run with several replicas, so the API stays available.
- **Phase 2, nodes:** the Machine Config Operator renders a new configuration that points at the new RHCOS image. Each pool then updates node by node: cordon, drain, write the new OS, reboot, uncordon.
- **Order of pools:** the master pool updates its three nodes one at a time. Worker pools update in parallel with it, limited by each pool's `maxUnavailable`, which defaults to 1.

The cluster version can show the new version as complete while worker pools are still rolling or paused. Always check `oc get mcp` before you call an update finished.

---

## 3. Planning the Window

Rough timings help you size a window. These are from Charvi's cluster; yours depend on node count, drain time and boot speed.

| Stage | What happens | Typical time on Charvi's cluster |
|---|---|---|
| Payload load | Version pod pulls the release, signature verified | 2 to 5 minutes |
| Cluster operators | Operators updated in run levels | 45 to 75 minutes |
| Master pool | 3 control plane nodes drained and rebooted one by one | 30 to 45 minutes |
| Each worker | Drain, OS update, reboot, ready again | 8 to 15 minutes |
| 24 workers at maxUnavailable 1 | One after another | About 4 to 5 hours |

A full update at the default pace did not fit one night. So Charvi split it: control plane and two canary workers on Thursday night, then the remaining 22 workers two at a time on Friday night, all after 11 PM when test traffic is near zero.

---

## 4. Starting the Update

First point the cluster at the target minor's channel and read what it offers:

```bash
oc adm upgrade channel stable-4.21
oc adm upgrade
```

```plaintext
Cluster version is 4.20.8

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.21 (available channels: candidate-4.20, candidate-4.21, eus-4.20, fast-4.20, fast-4.21, stable-4.20, stable-4.21)

Recommended updates:

  VERSION     IMAGE
  4.21.4      quay.io/openshift-release-dev/ocp-release@sha256:ccf32382b8169559722b5ae0282769dbc9fdf0461967e897a2b5feef42b335a2
  4.20.12     quay.io/openshift-release-dev/ocp-release@sha256:51b00c4c494d9de7db1636ba3ad71bf8ef86012b04c2f1940a004e2f77b03488
```

Then request the exact version. Always name a version you saw in the list instead of using `--to-latest` in production, so the change record says exactly what was installed.

```bash
oc adm upgrade --to=4.21.4
```

*The CLI only writes the desired version into ClusterVersion. Everything after that is done by the operators.*

The web console does the same thing from **Administration**, **Cluster Settings**, **Details**, where you pick a version and confirm. Use whichever your team records better; the result is identical.

> **Note**
> 
> Avoid `--force` and `--allow-explicit-upgrade` with a raw image unless Red Hat support asks for it. They skip checks that exist to protect the cluster, such as signature verification and update preconditions.

---

## 5. Controlling the Node Rollout

Phase 2 is where you have real control. Three tools matter.

#### A canary pool

A custom machine config pool lets a few workers update first, so you can test real traffic on the new version before trusting the rest. It inherits all worker configuration:

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: workerpool-canary
spec:
  machineConfigSelector:
    matchExpressions:
    - key: machineconfiguration.openshift.io/role
      operator: In
      values:
      - worker
      - workerpool-canary
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/workerpool-canary: ""
```

*workerpool-canary.yaml: a pool that uses the same configs as the worker pool.*

```bash
oc apply -f workerpool-canary.yaml
oc label node worker-01.ocp.local worker-02.ocp.local node-role.kubernetes.io/workerpool-canary=
```

*Labelled nodes move from the worker pool into the canary pool.*

#### Pausing a pool

A paused pool does not roll its nodes even when a new configuration is ready. Charvi paused the main worker pool before starting, so only the masters and the canaries updated on night one:

```bash
oc patch mcp worker --type merge --patch '{"spec":{"paused":true}}'
```

#### Batch size

`maxUnavailable` sets how many nodes in a pool update at once. Raising it is fine when you have spare capacity; Charvi's colleague raised it to six on a pool with no spare capacity at peak time.

```bash
oc patch mcp worker --type merge --patch '{"spec":{"maxUnavailable":2}}'
```

| Tool | Use it for | Watch out for |
|---|---|---|
| Canary pool | Testing the new version on a few real workers | Move nodes back to worker after the update if you do not need it |
| Pause | Holding worker reboots for a later window | Paused pools also hold back certificate updates; unpause within days |
| maxUnavailable | Faster rollouts when capacity allows | Never above what remaining nodes can absorb |
| Master pool | Leave it unpaused | Staged updates pause worker pools only |

The same trick powers EUS to EUS updates. Between two even numbered Extended Update Support releases, such as 4.18 to 4.20, you pause worker pools, move the control plane through 4.19 to 4.20, then unpause, so workers reboot only once.

---

## 6. Watching and Finishing: Charvi's Night

Thursday, 11:05 PM. Charvi started the update and watched the CVO progress. On a 4.20 to 4.21 update the cluster version output looks like this midway; your counts will differ:

```bash
oc get clusterversion
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.20.8    True        True          38m     Working towards 4.21.4: 512 of 905 done (56% complete), waiting on kube-apiserver
```

At 12:50 AM the status read `Cluster version is 4.21.4`. The pools told the rest of the story:

```bash
oc get mcp
```

```plaintext
NAME                CONFIG                                                        UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master              rendered-master-9b2e4f7a1c3d5e6f8a0b2c4d6e8f0a1b              True      False      False      3              3                   3                     0                      530d
worker              rendered-worker-1a9e7c3b5d0f2468ace13579bdf02468              False     False      False      22             22                  0                     0                      530d
workerpool-canary   rendered-workerpool-canary-7d1f3a5c9e2b4d6f8a0c1e3b5d7f9a2c   True      False      False      2              2                   2                     0                      9d
```

Masters and canaries were on 4.21.4. The 22 paused workers were still on the old configuration, which is exactly the plan. On Friday morning the team watched the canary workers serve real mock tests for eight hours with no errors. Each node went through the same cycle:

![The per node cycle in two rows. Top row: Cordon, no new pods. Drain, evict pods while respecting PDBs, in yellow. New OS image, the config is written. The arrow continues to the bottom row: Reboot into the new RHCOS. Uncordon, pods return. Next node, until the pool is done, in black.](../images/openshift-upgrade-process/1796029969438-980653023.png)

*Every node in every pool goes through this cycle. The drain is where most stuck updates get stuck.*

For the remaining workers, Charvi used a small script that unpauses a pool and waits for it to finish:

```bash
#!/usr/bin/env bash
set -euo pipefail

pool="${1:?usage: roll-pool.sh <pool name>}"

oc patch mcp "$pool" --type merge --patch '{"spec":{"paused":false}}'
oc wait mcp "$pool" --for=condition=Updating --timeout=15m
oc wait mcp "$pool" --for=condition=Updated --timeout=180m
oc get mcp "$pool"
oc get nodes -l "node-role.kubernetes.io/${pool}"
```

*roll-pool.sh: the first wait makes sure the rollout has really started before waiting for it to end.*

1. **Night one:** pause the worker pool, start the update, let masters and canaries finish.
2. **Next day:** watch canary workers under real traffic and check application dashboards.
3. **Night two:** set `maxUnavailable` to 2 and run `roll-pool.sh worker`; 22 workers finish in about two and a half hours.
4. **Confirm:** every pool shows Updated True and `oc get nodes` shows every node on the new kubelet version.
5. **Clean up:** set `maxUnavailable` back to 1 and move canary nodes back if you want one worker pool.

> 💡 **What changed**
> 
> The update took two nights instead of one afternoon, and not one student noticed. Exam capacity never dropped by more than two workers, every drain happened after 11 PM, and the canary day caught nothing because there was nothing to catch. Charvi's colleague called it slow. The support team called it the first quiet update in a year.

---

## 7. Common Myths

**✅ Pros**

- Reality: updates are rolling and in place on the same nodes.
- Reality: Completed on the cluster version can come before worker pools finish.
- Reality: you control the node rollout with pools, pause and maxUnavailable.
- Reality: replicas, PDBs and spare capacity are what keep apps up during drains.

**❌ Cons**

- Myth: an OpenShift update means building a new cluster.
- Myth: when the cluster version says the new version, the update is done.
- Myth: once started, the node rollout cannot be shaped at all.
- Myth: OpenShift keeps every app running during an update automatically.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting during peak traffic | Drains remove capacity when users need it | Start in the quietest window you have |
| Raising maxUnavailable without spare capacity | Pods go Pending and users see errors | Size it from real headroom |
| Using --to-latest in production | The installed version is not what was approved | Use --to with the exact version |
| Leaving pools paused for weeks | Certificate updates and later updates are held back | Unpause within the planned days |
| Calling it done from oc get clusterversion | Workers are still on the old version | Check that every pool is Updated |

---

## 9. Interview Questions on This Topic

Interviewers for OpenShift admin roles often ask you to walk through an update, then probe how you would protect production.

| Question | What a strong answer includes |
|---|---|
| Walk me through an OpenShift update. | Channel, oc adm upgrade --to, CVO phase, MCO phase, pool checks |
| How do you limit impact on workers? | maxUnavailable, PDBs, quiet window, paused pools |
| What is a canary pool? | Custom MCP with a few workers that update first |
| How does an EUS to EUS update work? | Pause workers, control plane through the odd release, unpause once |
| How do you know the update is finished? | Cluster version on the new version and every MCP Updated |

#### A weak answer and a strong one

> I click update in the console and wait for it to finish, then check that pods are running.

> After the prerequisites, I set the target channel and run oc adm upgrade --to with the exact version. The CVO updates the operators first; then the MCO rolls the master pool and worker pools node by node with cordon, drain and reboot. I pause the main worker pool and let a two node canary pool go first, check real traffic, then unpause in a quiet window with maxUnavailable sized to our spare capacity. I only call it done when every pool shows Updated.

The strong answer separates the two phases and shows the candidate can shape the risk, not only start the update.

---

## 10. Try This Today

You can practise the node rollout part for free on your laptop with kind.

- **Create a cluster:** make a kind cluster with one control plane node and three workers.
- **Deploy an app:** create an nginx deployment with 4 replicas and a PDB with `maxUnavailable: 1`.
- **Roll by hand:** for each worker run `kubectl cordon`, `kubectl drain --ignore-daemonsets --delete-emptydir-data`, wait a minute as if it rebooted, then `kubectl uncordon`.
- **Watch:** keep `kubectl get pods -o wide -w` open in a second terminal and notice how pods move and how many stay Running at each step.

---

## 11. Key Takeaways

- An OpenShift update has two phases: the CVO updates operators, then the MCO rolls each node pool.
- Start with the target channel and oc adm upgrade --to an exact version from the list.
- Each node is cordoned, drained, given the new RHCOS image, rebooted and uncordoned.
- Canary pools, paused pools and maxUnavailable let you shape when and how fast workers update.
- The update is finished only when the cluster version is new and every pool shows Updated.
- Next up is **Upgrade monitoring**, which covers how to watch an update in real time and spot trouble before it becomes an outage.
