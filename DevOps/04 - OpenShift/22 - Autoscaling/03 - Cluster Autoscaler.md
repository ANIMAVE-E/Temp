# Cluster Autoscaler

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-autoscaler

Vanya is a platform engineer at an edtech company in Hyderabad. All their teams share one OpenShift 4.17 cluster on Azure in the Central India region: three control plane nodes and nine Standard_D8s_v5 workers spread over three zones. A few months earlier the team had switched on node autoscaling with a ClusterAutoscaler that had only one setting, `scaleDown.enabled: true`, and a MachineAutoscaler with a maximum of 20 on each zone's MachineSet. It worked well on exam result days, so nobody looked at it again.

Then, on a Friday at 7 PM, a load test script with a bug in its loop created a Job of 300 pods, each requesting 1 CPU, and the pods just slept. The cluster autoscaler did exactly what it was told. By 9 PM there were 51 workers. They ran all weekend, and on Monday the Azure cost report showed about ₹95,000 of extra spend. Worse, after Vanya deleted the Job, six nodes refused to go away for three days. This lesson explains how the cluster autoscaler thinks, so you can give it limits and know why it will or will not remove a node.

![Map of this topic. A black header node named Cluster Autoscaler points to six parts. What it is, nodes follow pod demand. Scale up and down, Pending pods and idle nodes. The ClusterAutoscaler, one object named default. Limits and priority, a ceiling on cost. Vanya's weekend, 9 workers to 51. And interview questions, what they really ask.](../images/openshift-cluster-autoscaler/1796032721046-561883368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Cluster Autoscaler Is

> 💡 **In one line**
> 
> The cluster autoscaler is a controller that adds worker nodes when pods cannot be scheduled for lack of resources and removes nodes whose pods fit elsewhere, and in OpenShift you turn it on and configure it with a single ClusterAutoscaler resource named default.

It is the upstream Kubernetes Cluster Autoscaler, packaged and managed by the **Cluster Autoscaler Operator**. When you create the ClusterAutoscaler resource, the operator runs a Deployment called `cluster-autoscaler-default` in the `openshift-machine-api` namespace. That pod talks to the Machine API and changes the `replicas` of MachineSets.

Two things keep it in check. The cluster wide ClusterAutoscaler sets total limits and timing. A **MachineAutoscaler** per MachineSet says which pools it may touch and how far, which is the next topic. Without at least one MachineAutoscaler, the autoscaler runs but has nothing it is allowed to scale.

> The cluster autoscaler looks at requests, never at real usage. It adds nodes for pods that cannot fit, not for nodes that look busy.

---

## 2. How It Decides to Scale Up

![Decision flow from top to bottom. A pod is Pending with FailedScheduling and Insufficient cpu, shown in black. The autoscaler loop, in yellow, runs every 10 seconds. A decision asks whether the pod's priority is above the threshold. If no, the pod is ignored and gets no node, in grey. If yes, the autoscaler simulates node groups to see which MachineSet fits it. A second decision asks whether the scale up stays inside the MachineSet max and the resource limits. If no, a NotTriggerScaleUp event appears on the pod, in grey. If yes, MachineSet replicas are raised and a new node joins, shown in black.](../images/openshift-cluster-autoscaler/1796032723099-685228333.png)

*Scale up starts from an unschedulable pod and passes two checks before any machine is created.*

- **Only Pending pods count:** the scheduler must have marked the pod unschedulable. A node at 95% CPU with no Pending pods triggers nothing.
- **Simulation:** the autoscaler pretends to add one node from each MachineSet, using its instance size, labels and taints, and checks if the pod would fit.
- **Expander:** if several MachineSets fit, the expander picks one. Random is the default; LeastWaste picks the group that leaves the least spare CPU and memory.
- **Batching:** many Pending pods are handled together, so 300 pods can turn into a request for dozens of nodes in one go. That is what happened to Vanya.

---

## 3. How It Decides to Scale Down

![Two rows. Top row from left to right: a node's requests are under 50% of its allocatable resources. Then a check, in yellow: can every pod move, looking at PodDisruptionBudgets, controllers and local storage. If so, the node stays unneeded for 10 minutes while a timer runs. An arrow leads to the bottom row: the node is cordoned and drained and its pods rescheduled. The Machine is deleted and MachineSet replicas lowered by one, in yellow. The result is a smaller cluster and a smaller cloud bill, shown in black.](../images/openshift-cluster-autoscaler/1796032725062-525101143.png)

*Low usage alone is not enough. Every pod on the node must have somewhere safe to go.*

A node is a scale down candidate when the sum of its pods' requests is below `utilizationThreshold`, 0.5 by default, and the autoscaler can place all of those pods on other nodes. These are the usual reasons a node stays, and they explain Vanya's six stubborn nodes.

| Blocker | Why it blocks | Fix |
|---|---|---|
| PDB with maxUnavailable 0 | No pod may be evicted, so draining fails | Allow at least one disruption |
| Bare pod with no controller | Nothing would recreate it after eviction | Run it from a Deployment or Job |
| Pod using local storage | emptyDir data would be lost if skipNodesWithLocalStorage is on | Use a PVC or mark the pod safe to evict |
| safe-to-evict set to false | The pod annotation forbids eviction | Remove it once the work is done |
| scale-down-disabled on the node | The node annotation protects it on purpose | Remove the annotation when debugging ends |
| Pods that fit nowhere else | Affinity, selectors or size leave no other node | Relax constraints or accept the node |

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: ledger
  namespace: payments
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: ledger
```

*ledger-pdb.yaml: the payments team had maxUnavailable: 0, which pinned two nodes. One allowed disruption keeps the service safe and lets nodes drain.*

---

## 4. The ClusterAutoscaler Resource, Field by Field

This is the version Vanya applied after the incident. It is cluster scoped, so there is no namespace, and the name must be `default`.

```yaml
apiVersion: autoscaling.openshift.io/v1
kind: ClusterAutoscaler
metadata:
  name: default
spec:
  podPriorityThreshold: -10
  balanceSimilarNodeGroups: true
  maxNodeProvisionTime: 15m
  resourceLimits:
    maxNodesTotal: 24
    cores:
      min: 96
      max: 192
    memory:
      min: 384
      max: 768
  scaleDown:
    enabled: true
    delayAfterAdd: 10m
    delayAfterDelete: 5m
    delayAfterFailure: 3m
    unneededTime: 10m
    utilizationThreshold: "0.5"
```

*cluster-autoscaler.yaml*

| Field | What it controls | Vanya's choice |
|---|---|---|
| maxNodesTotal | All nodes in the cluster, control plane included | 24, which is 3 control plane plus 21 workers |
| cores and memory | Total CPU cores and GiB of memory across the cluster | Matches 24 nodes of 8 cores and 32 GiB |
| podPriorityThreshold | Pods below this priority never trigger scale up | Kept at the default of -10 |
| balanceSimilarNodeGroups | Keeps similar MachineSets in different zones evenly sized | On, for three zones |
| maxNodeProvisionTime | How long to wait for a machine before giving up on it | 15m |
| unneededTime | How long a node must stay unneeded before removal | 10m |
| utilizationThreshold | Requests below this share make a node a candidate | 0.5, a string in quotes |

> **Note**
> 
> resourceLimits is the budget guard Vanya was missing. With maxNodesTotal: 24, the broken load test could have grown the cluster by 12 workers at most, not 42.

---

## 5. Priority: Not Every Pod Deserves a Node

Some pods should only use spare capacity and never buy new machines. Load tests, experiments and low value batch work fall here. Give them a PriorityClass below the threshold, and the autoscaler simply ignores them when they are Pending.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: loadtest-low
value: -100
globalDefault: false
preemptionPolicy: Never
description: Load test pods. They never trigger new nodes.
```

*loadtest-priority.yaml. Pods opt in with priorityClassName: loadtest-low in their spec.*

Low priority also helps scale down. Pods below the threshold do not keep a node alive, so the autoscaler can remove that node even though they are running on it.

---

## 6. Watching It Work

#### Is the autoscaler running?

```bash
oc get clusterautoscaler
oc get deployment cluster-autoscaler-default -n openshift-machine-api
```

```plaintext
NAME      AGE
default   94d
NAME                         READY   UP-TO-DATE   AVAILABLE   AGE
cluster-autoscaler-default   1/1     1            1           94d
```

#### Why did a pod not get a node?

```bash
oc get events -n loadtest --field-selector reason=NotTriggerScaleUp
```

After the limits were in place, a repeat of the broken test on Vanya's cluster showed this; your messages will differ.

```plaintext
LAST SEEN   TYPE     REASON              OBJECT                  MESSAGE
2m          Normal   NotTriggerScaleUp   pod/soak-test-4xk8p     pod didn't trigger scale-up: 3 max node group size reached
```

#### Why will a node not go away?

```bash
oc logs deployment/cluster-autoscaler-default -n openshift-machine-api --since=15m | grep 'cannot be removed'
```

```plaintext
I1202 09:14:05.381220       1 cluster.go:155] Fast evaluation: node prod-4hd8s-worker-centralindia1-7xk2p cannot be removed: not enough pod disruption budget to move payments/ledger-6d9f7b9c4-2hxkq
I1202 09:14:05.381402       1 cluster.go:155] Fast evaluation: node prod-4hd8s-worker-centralindia2-q9d4m cannot be removed: qa/debug-shell is not replicated
```

Those two lines are the whole diagnosis for most stuck nodes. The exact wording changes a little between autoscaler versions, so search for the node name if your grep finds nothing.

---

## 7. Vanya's Weekend, Replayed Properly

1. **Stop the bleed:** delete the runaway Job with `oc delete job soak-test -n loadtest`.
2. **Unstick nodes:** read the autoscaler logs, change the ledger PDB to `maxUnavailable: 1` and delete the forgotten bare debug pod.
3. **Cap the cluster:** apply the ClusterAutoscaler with `maxNodesTotal: 24` and matching core and memory limits.
4. **Tighten pools:** lower each zone's MachineAutoscaler maximum from 20 to 7.
5. **Demote test work:** create `loadtest-low` and require it for the load test project, plus a ResourceQuota there.
6. **Alert early:** add an alert when the worker count stays above 18 for 30 minutes.

Within 25 minutes of fixing the PDB and the debug pod, the six stuck nodes drained and were deleted, and the cluster settled back at nine workers. A month later another load test went wrong at night. This time its pods sat Pending with a NotTriggerScaleUp event, the cluster stayed at its normal size, and the cost report did not move.

> 💡 **What changed**
> 
> The autoscaler did not get smarter. Vanya gave it a budget, told it which pods are allowed to buy nodes, and removed the small things that stopped nodes from draining. An autoscaler only follows the rules you write down.

---

## 8. Common Myths

**✅ Pros**

- Reality: it reacts to Pending pods and requests, not to CPU graphs.
- Reality: without resourceLimits it can grow until every MachineAutoscaler max is reached.
- Reality: one PDB or bare pod can pin a node for days.
- Reality: it only changes MachineSets that have a MachineAutoscaler.

**❌ Cons**

- Myth: it adds a node when existing nodes look busy.
- Myth: autoscaling always saves money on its own.
- Myth: idle nodes are always removed after a few minutes.
- Myth: once enabled, it can scale every node in the cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No resourceLimits | A runaway workload buys dozens of nodes | Set maxNodesTotal, cores and memory |
| PDB with maxUnavailable 0 | Nodes never drain, so they never go away | Allow at least one disruption |
| Bare debug pods left running | The node they sit on can never be removed | Delete them, or run work from controllers |
| Unquoted utilizationThreshold | The field expects a string and the object is rejected | Write it as "0.5" in quotes |
| Same priority for test and prod pods | Test load can trigger costly scale up | Give test pods a priority below the threshold |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What triggers a scale up? | Unschedulable Pending pods, checked against node groups by simulation |
| Why does a node not scale down? | PDBs, bare pods, local storage, safe-to-evict, nowhere to move pods |
| HPA vs cluster autoscaler? | HPA changes pod count; the cluster autoscaler changes node count |
| How do you cap cost? | resourceLimits, MachineAutoscaler max and a priority threshold |
| How is it set up in OpenShift? | One ClusterAutoscaler named default plus MachineAutoscalers per MachineSet |

#### A weak answer and a strong one

> The cluster autoscaler adds nodes when CPU is high and removes them when CPU is low.

> It watches for pods the scheduler cannot place, simulates which MachineSet would fit them and raises its replicas, within the MachineAutoscaler max and the ClusterAutoscaler resource limits. It removes a node when requests are under the threshold and every pod can move, so PDBs and bare pods often block it. After a load test once grew our cluster from 9 to 51 workers, I added maxNodesTotal and a low PriorityClass for tests.

The strong answer gets the trigger right, names what blocks scale down and shows how the candidate controls cost. Interviewers ask about the CPU myth on purpose to see who corrects it.

---

## 11. Try This Today

Use a lab OpenShift cluster on a cloud that has MachineSets, such as a trial from the Red Hat Hybrid Cloud Console or a team lab cluster.

- **Inspect:** run `oc get clusterautoscaler default -o yaml` and note which limits are missing.
- **Create:** if none exists, apply a ClusterAutoscaler with `maxNodesTotal` set to the current node count plus 2.
- **Hit the limit:** scale a Deployment with large CPU requests until pods go Pending, then read the NotTriggerScaleUp event.
- **Block scale down:** add a PDB with `maxUnavailable: 0` to that Deployment, scale it down and find the cannot be removed log line.
- **Clean up:** delete the PDB and Deployment and watch the extra node leave after about 10 minutes.

---

## 12. Key Takeaways

- The cluster autoscaler adds nodes for unschedulable Pending pods and removes nodes whose pods can move elsewhere.
- In OpenShift it is configured by one ClusterAutoscaler resource named default.
- resourceLimits and podPriorityThreshold are how you stop autoscaling from becoming a surprise bill.
- PDBs, bare pods, local storage and annotations are the usual reasons nodes never scale down.
- The autoscaler logs and NotTriggerScaleUp events explain almost every decision it makes.
- Next up is **Machine Autoscaler**, which shows how to give each MachineSet its own minimum and maximum, including pools that scale to zero.
