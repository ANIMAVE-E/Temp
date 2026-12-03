# MachineConfigPool

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machineconfigpool

Vanya was the platform engineer at an edtech company in Bengaluru that hosted board exam results for three state boards. Their OpenShift 4.16 cluster on Google Cloud in the Mumbai region had three control plane nodes and twelve workers. A security team asked for a new kernel argument on every worker, which meant a MachineConfig and a reboot of each node. The first time Vanya tried it, the worker pool updated one node at a time and took three and a half hours. That felt far too slow.

So on the morning of a results day, Vanya applied the next change after setting the pool's `maxUnavailable` to 6. At 9:40 AM six workers drained at once. At 10 AM results went live, two lakh students hit the site together, and half the cluster was rebooting. Forty pods sat in *Pending*, and the results page returned 503 errors for fourteen minutes. The MachineConfig itself was fine. What went wrong was the **MachineConfigPool**: which nodes it grouped, how many it touched at once, and when it was allowed to move.

![Map of this topic. At the top is MachineConfigPool. Below it are six parts in two columns: what a pool is, nodes plus configs. Rollout speed, maxUnavailable and pause. Reading oc get mcp, every column explained. Vanya's result day, rolled out safely. Custom pools, for infra, canary and critical nodes. And interview questions, what they really ask.](../images/openshift-machineconfigpool/1796030808406-845530581.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a MachineConfigPool Is

> 💡 **In one line**
> 
> A MachineConfigPool is an OpenShift object that groups a set of nodes with a set of MachineConfigs, renders one merged config for them and controls how that config rolls out, including how many nodes update at once and whether updates are paused.

In the previous topic you wrote a MachineConfig with the label `machineconfiguration.openshift.io/role: worker`. That label means nothing on its own. A pool is what reads it. The pool says: these MachineConfigs, merged together, belong on these nodes, and here is how carefully to apply them.

Every cluster starts with two pools. **master** holds the control plane nodes and **worker** holds the compute nodes. You can add your own pools, and every node belongs to exactly one pool at a time.

> The MachineConfig decides what changes. The pool decides where, how fast and when.

---

## 2. Reading oc get mcp

This is the most useful command for anything node related in OpenShift. The output below was taken in the middle of Vanya's first, slow rollout; your hashes and counts will differ.

```bash
oc get mcp
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-9c4e1a7b3d5f8e2c6a0b4d9f1e3c7a5b   True      False      False      3              3                   3                     0                      301d
worker   rendered-worker-2f6b8d0a4c9e1f3b5d7a2c8e0f4b6d9a   False     True       False      12             6                   6                     0                      301d
```

| Column | What it means | What to look for |
|---|---|---|
| CONFIG | The rendered config the pool wants its nodes on | Changes hash when any source config changes |
| UPDATED | All nodes run the target config | True when the rollout is finished |
| UPDATING | A rollout is in progress | True while nodes drain and reboot |
| DEGRADED | Something failed in the pool | Must be False before you start upgrades |
| MACHINECOUNT | Nodes in the pool | Matches your node count for that role |
| READYMACHINECOUNT | Updated nodes that are also Ready | Climbs during a rollout |
| UPDATEDMACHINECOUNT | Nodes already on the target config | Equals MACHINECOUNT when done |
| DEGRADEDMACHINECOUNT | Nodes the daemon could not update | Anything above 0 needs attention |

---

## 3. Inside a Pool: Selectors, maxUnavailable and paused

A pool has two selectors and two rollout controls. Here is the default worker pool, trimmed to the fields that matter.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: worker
spec:
  machineConfigSelector:
    matchLabels:
      machineconfiguration.openshift.io/role: worker
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/worker: ""
  maxUnavailable: 1
  paused: false

```

*If maxUnavailable is not set, it defaults to 1.*

- **machineConfigSelector:** which MachineConfigs belong to this pool, by label.
- **nodeSelector:** which nodes belong to this pool, by node label.
- **maxUnavailable:** how many nodes can be updating at once. A number or a percentage.
- **paused:** when true, the pool renders new configs but applies none of them to its nodes.

![How a pool joins configs and nodes, top to bottom. At the top, side by side, are the machineConfigSelector, which picks configs with role worker or results, and the nodeSelector, which picks nodes labelled with role results. Both lead into the pool named results, highlighted in yellow, which matches both sides. The pool produces one merged config called rendered-results. That config is applied to its 4 nodes, one at a time.](../images/openshift-machineconfigpool/1796030809869-394696487.png)

*A pool selects configs on one side and nodes on the other, then joins them.*

---

## 4. Custom Pools

A custom pool lets a group of nodes roll out on its own schedule or get extra configs. Common reasons are infra nodes that run the router and monitoring, a one node canary pool for testing changes, and critical nodes like Vanya's results API nodes.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: results
spec:
  machineConfigSelector:
    matchExpressions:
      - key: machineconfiguration.openshift.io/role
        operator: In
        values:
          - worker
          - results
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/results: ""
  maxUnavailable: 1
  paused: false

```

*mcp-results.yaml. The pool takes every worker config plus any config labelled results.*

Including `worker` in the values list is the important part. It means the results nodes still get every normal worker change, and a MachineConfig labelled `results` adds to them. Then you label the nodes.

```bash
oc apply -f mcp-results.yaml
for n in w-results-1 w-results-2 w-results-3 w-results-4; do
  oc label node "$n" node-role.kubernetes.io/results=
done
oc get mcp
```

*The nodes keep their worker label too. When a node matches worker and one custom pool, the custom pool wins.*

```plaintext
machineconfigpool.machineconfiguration.openshift.io/results created
node/w-results-1 labeled
node/w-results-2 labeled
node/w-results-3 labeled
node/w-results-4 labeled
NAME      CONFIG                                              UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master    rendered-master-9c4e1a7b3d5f8e2c6a0b4d9f1e3c7a5b    True      False      False      3              3                   3                     0                      301d
results   rendered-results-5a1d7c3e9b2f4a6c8e0d1b3f5a7c9e2d   True      False      False      4              4                   4                     0                      3m
worker    rendered-worker-2f6b8d0a4c9e1f3b5d7a2c8e0f4b6d9a    True      False      False      8              8                   8                     0                      301d
```

The worker pool dropped from 12 to 8 machines and the new results pool has 4. Since the results pool has no extra configs yet, its rendered config has the same content as the worker one, so no node rebooted.

> **Note**
> 
> A node can be in the worker pool plus one custom pool, never two custom pools. To move a node back, remove the custom role label with `oc label node w-results-1 node-role.kubernetes.io/results-`, and it returns to the worker pool.

---

## 5. Controlling Rollout Speed and Timing

When a pool gets a new rendered config, the controller walks through its nodes in a loop until every node is updated.

![Rollout loop of a pool, top to bottom: a new rendered config arrives and the pool is not paused. The controller picks nodes, up to maxUnavailable, highlighted in yellow. Each picked node is cordoned and drained, with PodDisruptionBudgets respected. The daemon on the node writes the config and reboots. The node is uncordoned, its state is Done and it counts as updated. If nodes are left, the loop goes back to picking nodes.](../images/openshift-machineconfigpool/1796030811066-22757258.png)

*maxUnavailable sets how many nodes are in this loop at the same time.*

```bash
oc patch mcp results --type merge -p '{"spec":{"paused":true}}'
oc patch mcp worker --type merge -p '{"spec":{"maxUnavailable":2}}'
oc get mcp results -o jsonpath='{.spec.paused}{"\n"}'
```

*Pause the critical pool and let the worker pool update two nodes at a time.*

```plaintext
machineconfigpool.machineconfiguration.openshift.io/results patched
machineconfigpool.machineconfiguration.openshift.io/worker patched
true
```

| Setting | Effect | Good use |
|---|---|---|
| maxUnavailable: 1 | Slowest and safest, one node at a time | Small clusters, critical pools, always the master pool |
| maxUnavailable: 2 or 20% | Faster, still leaves most capacity | Large worker pools with spare headroom |
| paused: true | New configs wait, nodes stay as they are | Peak traffic windows, canary upgrades |
| PodDisruptionBudget | Drain waits until pods can move safely | Every app with more than one replica |

Keep the master pool at 1, because etcd needs a quorum of control plane nodes. Keep pauses short too. Nothing new reaches a paused pool, including the node side of a cluster upgrade, and it is easy to forget one for weeks. During an upgrade, a paused worker pool lets the control plane move ahead while those nodes stay on the old version until you unpause, which is how canary style upgrades work.

---

## 6. When a Pool Goes Degraded

A Degraded pool stops rolling and also blocks cluster upgrades, so learn the three commands that find the cause. The output below is from a pool where someone had edited a node file by hand.

```bash
oc get mcp worker -o jsonpath='{range .status.conditions[*]}{.type}{"="}{.status}{"  "}{end}{"\n"}'
oc get pods -n openshift-machine-config-operator -o wide --field-selector spec.nodeName=w-app-07
oc logs -n openshift-machine-config-operator machine-config-daemon-x8k2v -c machine-config-daemon --tail=3
```

```plaintext
RenderDegraded=False  NodeDegraded=True  Degraded=True  Updated=False  Updating=True
NAME                          READY   STATUS    RESTARTS   AGE    IP            NODE       NOMINATED NODE   READINESS GATES
machine-config-daemon-x8k2v   2/2     Running   0          44d    10.40.2.17    w-app-07   <none>           <none>
E1128 10:42:17.318204    4127 writer.go:226] Marking Degraded due to: unexpected on-disk state validating against rendered-worker-2f6b8d0a4c9e1f3b5d7a2c8e0f4b6d9a: content mismatch for file "/etc/chrony.conf"
```

- **NodeDegraded:** a node failed to apply the config. Read its daemon logs or its reason annotation.
- **RenderDegraded:** the controller could not merge the configs, usually two conflicting MachineConfigs or invalid Ignition.
- **Drain stuck:** a PodDisruptionBudget with no room to move, or a pod that refuses to terminate. After repeated failed attempts the pool reports a drain error.

---

## 7. Vanya's Results Day, Done Properly

After the outage, Vanya rebuilt the process. The next kernel change rolled out across all fifteen nodes over two quiet evenings with zero errors.

1. **Split the pools:** created a `results` pool for the four nodes that run the results API, and a one node `canary` pool.
2. **Set sane speeds:** worker pool at `maxUnavailable: 2`, results and master pools at 1.
3. **Add PodDisruptionBudgets:** the results API got `minAvailable: 3`, so a drain can never take it below three replicas.
4. **Pause for the window:** the results pool is paused from the evening before a result day until the morning after.
5. **Test on the canary first:** label the change for the canary pool, check the node for an hour, then roll it to the rest.
6. **Watch, then unpause:** follow `oc get mcp -w`, and unpause the results pool after the traffic peak.

> 💡 **The real lesson**
> 
> Speed was never the enemy. Doing all nodes in the same place at the same time was. Separate pools, a small maxUnavailable and a pause around peak hours turned the same MachineConfig from an outage into a non event.

On the next result day the site served 2.4 lakh students at the 10 AM peak, while the worker pool had finished its update the night before and the results pool waited, paused, until 2 PM.

---

## 8. Common Myths

**✅ Pros**

- Reality: a higher maxUnavailable trades capacity for speed, so use it only with real headroom.
- Reality: custom pools still get every worker config when worker is in the selector.
- Reality: a paused pool still renders configs; it just waits to apply them.
- Reality: Degraded pools block upgrades, so they are worth fixing straight away.

**❌ Cons**

- Myth: maxUnavailable is a free speed knob.
- Myth: moving nodes to a custom pool cuts them off from normal worker changes.
- Myth: pausing a pool throws away changes made while it is paused.
- Myth: a Degraded pool is cosmetic and can wait.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| High maxUnavailable at peak time | Half the cluster reboots under load | Keep it small and roll out in quiet hours |
| Custom pool selector without worker | Nodes lose all normal worker configs | Use In with worker and your pool name |
| Node in two custom pools | The MCO refuses to pick a pool for it | One custom role label per node |
| Raising maxUnavailable on master | etcd can lose quorum | Leave the master pool at 1 |
| Forgetting a paused pool | Nodes miss fixes and upgrades for weeks | Pause for a window, then unpause |
| No PodDisruptionBudgets | Drains evict every replica of an app at once | Set PDBs for every multi replica app |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a MachineConfigPool? | Groups nodes and configs, renders one config, controls rollout |
| How does a pool pick its configs and nodes? | machineConfigSelector by role label, nodeSelector by node role label |
| How would you create an infra pool? | Selector with worker and infra, label nodes, node keeps worker label |
| How do you control rollout speed? | maxUnavailable, PDBs, pausing, keep master at 1 |
| A pool is Degraded. What do you check? | Conditions, node reason annotation, daemon logs, drain errors |

#### A weak answer and a strong one

> A MachineConfigPool is a group of machines, like master and worker.

> A MachineConfigPool joins MachineConfigs and nodes through two selectors, renders one merged config and rolls it out with maxUnavailable and pause controls. I created a custom pool for critical nodes that inherits worker configs, kept maxUnavailable at 1 there, added PodDisruptionBudgets and paused it during peak hours, which stopped reboots from hitting our busiest service.

The strong answer explains both selectors and the rollout controls, and it shows a real decision with a real reason.

---

## 11. Try This Today

You can read pools on **OpenShift Local**, the free single node cluster from Red Hat, and practise writing pools on any laptop.

- **Read:** run `oc get mcp` and `oc get mcp worker -o yaml`, and match each column to the table in section 2.
- **Write:** create a `canary` pool YAML that selects worker and canary configs and nodes labelled `node-role.kubernetes.io/canary`.
- **Validate:** check it with `yamllint` and `kubeconform -strict -ignore-missing-schemas`.
- **On a multi node lab cluster:** apply it, label one worker, and watch MACHINECOUNT move from the worker pool to canary. Then pause and unpause it with `oc patch`.

---

## 12. Key Takeaways

- A MachineConfigPool joins MachineConfigs and nodes through two selectors and renders one config.
- Every cluster has master and worker pools; custom pools should include worker in their selector.
- maxUnavailable sets how many nodes update at once; keep master at 1.
- Pausing a pool holds changes back for a window, but do not leave it paused.
- A Degraded pool blocks upgrades; check conditions, node annotations and daemon logs.
- Next up is **Nodes**, which looks at the node objects these pools manage, their roles, labels, conditions and how to inspect them.
