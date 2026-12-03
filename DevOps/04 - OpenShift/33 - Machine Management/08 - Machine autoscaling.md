# Machine autoscaling

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machine-autoscaling

Advik ran the platform team at a fashion e commerce company in Pune. Their storefront lived on a self managed OpenShift 4.16 cluster on AWS in the Mumbai region: three control plane nodes and six m6i.2xlarge workers. On the first night of the Diwali sale, traffic jumped five times at 8 PM. The Horizontal Pod Autoscaler did its job and asked for 40 checkout pods instead of 12. Only 14 of them started. The other 26 sat in *Pending* because the six workers were full.

Advik noticed at 8:18 PM, edited the three MachineSets by hand to add more workers, and the new nodes were Ready at 8:29 PM. For about 25 minutes, customers saw slow checkout pages, and the business team later counted roughly 3,100 abandoned carts. Then the opposite problem arrived. Nobody remembered to scale the MachineSets back, so twelve workers ran at 15% usage for two weeks and added about ₹2.4 lakh to the AWS bill. Both problems had the same fix, and it was already built into OpenShift.

![Map of this topic. At the top is Machine autoscaling. Below it are six parts in two rows of three. First row: two objects, cluster and pool limits. How scale up works, from Pending pods to nodes. Writing the YAML, limits, delays, min and max. Second row: scale down rules, what blocks removal. Advik's sale night, the peak done properly. And interview questions, what they really ask.](../images/openshift-machine-autoscaling/1796029731986-889662252.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Machine Autoscaling Means

> 💡 **In one line**
> 
> Machine autoscaling in OpenShift is the cluster autoscaler adding worker machines when pods cannot be scheduled for lack of resources, and removing machines that stay underused, by changing the replica count of MachineSets within the limits you set.

There are two kinds of autoscaling in a cluster and people mix them up all the time. The **Horizontal Pod Autoscaler** changes the number of *pods*. Machine autoscaling changes the number of *nodes* those pods run on. HPA without machine autoscaling is what hurt Advik: plenty of pods requested, nowhere to put them.

Machine autoscaling sits on top of the Machine API you met earlier in this module. A MachineSet already knows how to create a worker on AWS, Azure, GCP, vSphere and other supported platforms. The autoscaler simply decides what its `replicas` value should be. If your cluster has no MachineSets, for example a user provisioned install where nobody created them, there is nothing for the autoscaler to scale.

> HPA asks for more pods. The cluster autoscaler makes room for them.

---

## 2. The Two Objects You Create

OpenShift splits the job into two custom resources. The Cluster Autoscaler Operator watches both and runs the real autoscaler for you.

|  | ClusterAutoscaler | MachineAutoscaler |
|---|---|---|
| API version | autoscaling.openshift.io/v1 | autoscaling.openshift.io/v1beta1 |
| How many | Exactly one, and it must be named default | One per MachineSet you want scaled |
| Scope | Cluster scoped | Lives in openshift-machine-api |
| What it sets | Total limits, scale down timing, priority threshold | minReplicas and maxReplicas for one MachineSet |
| What it creates | The cluster-autoscaler-default Deployment | Min and max annotations on the target MachineSet |
| Without the other | Runs but scales nothing | Has no effect |

The split makes sense once you see it. Cluster wide safety limits, such as the total number of nodes or cores you will ever pay for, belong in one place. Per pool limits belong next to each pool. A GPU MachineSet might scale from 0 to 2 while a general worker pool scales from 2 to 6.

---

## 3. How a Scale Up Actually Happens

The trigger for scale up is not CPU usage. It is a pod that the scheduler cannot place because no node has enough free *requested* CPU or memory. That pod gets a `FailedScheduling` event with a message like *Insufficient cpu*, and the cluster autoscaler notices it within about ten seconds.

![Scale up flow in two rows. First row: pods are Pending because there is not enough cpu. The cluster autoscaler, in yellow, simulates a new node. The MachineSet, in yellow, gets its replicas raised. Second row: a Machine is created and the cloud API is called. The instance boots and joins as a node. The node becomes Ready and the pods are scheduled, shown as the final outcome.](../images/openshift-machine-autoscaling/1796029734730-564418005.png)

*From a Pending pod to a running pod, the autoscaler only touches one number: MachineSet replicas.*

- **Simulation:** the autoscaler asks, for each MachineSet it manages, whether one more machine of that type would let the Pending pods fit. Pods that would not fit even on an empty new node are ignored.
- **Choice:** if several MachineSets would help, an expander picks one. With `balanceSimilarNodeGroups` on, similar pools in different zones grow evenly.
- **Machine API:** the MachineSet controller creates Machine objects, and the cloud provider creates instances from the MachineSet's providerSpec.
- **Joining:** the new RHCOS node boots, its certificate requests are approved automatically, and it turns Ready. On AWS this usually takes several minutes, so plan for it.

> **Note**
> 
> Because scale up looks at requests, a pod with no CPU or memory requests never triggers it. If your Deployments skip requests, the autoscaler is blind to them.

---

## 4. Writing the ClusterAutoscaler

Here is the ClusterAutoscaler Advik's team now runs. Every limit here counts the whole cluster, control plane nodes included, not just the machines the autoscaler manages.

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
      min: 24
      max: 160
    memory:
      min: 96
      max: 640
  scaleDown:
    enabled: true
    delayAfterAdd: 10m
    delayAfterDelete: 5m
    delayAfterFailure: 30s
    unneededTime: 10m
    utilizationThreshold: "0.5"
```

*cluster-autoscaler.yaml. Memory values are in GiB.*

- **podPriorityThreshold:** pods with a priority below this value do not trigger scale up and do not keep a node alive. The default is -10.
- **maxNodesTotal:** a hard ceiling on nodes in the cluster. Three control plane nodes plus up to 18 workers fits under 24 with room to spare.
- **cores and memory:** the autoscaler will not add a node that pushes the cluster past these totals. This is your cost guardrail.
- **maxNodeProvisionTime:** if a new machine is not Ready within this time, the autoscaler treats it as failed and may try another pool.
- **scaleDown:** `unneededTime` is how long a node must look unneeded before removal. `utilizationThreshold` is the requested resources divided by allocatable, below which a node counts as underused. The default threshold is 0.5.
- **delayAfterAdd:** after a scale up, wait this long before considering any scale down, so a fresh node is not removed during a spike.

```bash
oc apply -f cluster-autoscaler.yaml
oc get deployment cluster-autoscaler-default -n openshift-machine-api
```

*Create it, then confirm the operator started the autoscaler.*

```plaintext
clusterautoscaler.autoscaling.openshift.io/default created
NAME                         READY   UP-TO-DATE   AVAILABLE   AGE
cluster-autoscaler-default   1/1     1            1           34s
```

---

## 5. Writing a MachineAutoscaler

First list the MachineSets, because the MachineAutoscaler must point at an exact name. The output below is from a 4.16 cluster on AWS; your names will carry your own infrastructure ID.

```bash
oc get machinesets -n openshift-machine-api
```

```plaintext
NAME                                DESIRED   CURRENT   READY   AVAILABLE   AGE
shopkart-7xk2p-worker-ap-south-1a   2         2         2       2           212d
shopkart-7xk2p-worker-ap-south-1b   2         2         2       2           212d
shopkart-7xk2p-worker-ap-south-1c   2         2         2       2           212d
```

```yaml
apiVersion: autoscaling.openshift.io/v1beta1
kind: MachineAutoscaler
metadata:
  name: worker-ap-south-1a
  namespace: openshift-machine-api
spec:
  minReplicas: 2
  maxReplicas: 6
  scaleTargetRef:
    apiVersion: machine.openshift.io/v1beta1
    kind: MachineSet
    name: shopkart-7xk2p-worker-ap-south-1a
```

*machineautoscaler-1a.yaml. Make one of these for each zone.*

- **minReplicas:** the pool never shrinks below this. On supported clouds such as AWS, Azure and GCP it can be 0, which suits expensive GPU pools.
- **maxReplicas:** the pool never grows past this, even if pods stay Pending.
- **scaleTargetRef:** the MachineSet to manage. Only worker style MachineSets belong here, never control plane machines.

```bash
oc apply -f machineautoscaler-1a.yaml -f machineautoscaler-1b.yaml -f machineautoscaler-1c.yaml
oc get machineautoscaler -n openshift-machine-api
```

```plaintext
NAME                 REF KIND     REF NAME                            MIN   MAX   AGE
worker-ap-south-1a   MachineSet   shopkart-7xk2p-worker-ap-south-1a   2     6     41s
worker-ap-south-1b   MachineSet   shopkart-7xk2p-worker-ap-south-1b   2     6     41s
worker-ap-south-1c   MachineSet   shopkart-7xk2p-worker-ap-south-1c   2     6     41s
```

The operator writes the limits onto each MachineSet as the annotations `machine.openshift.io/cluster-api-autoscaler-node-group-min-size` and `machine.openshift.io/cluster-api-autoscaler-node-group-max-size`. That is how the autoscaler discovers which pools it may touch.

---

## 6. How Scale Down Decides

Scale down is deliberately slower and more careful than scale up. Removing a node means evicting every pod on it.

![Scale down decision from top to bottom. It starts with an underused node whose requests are below 50 percent. The first check, in yellow, is whether it has been unneeded long enough, meaning unneededTime has passed. If no, keep the node and check again later. If yes, the next check, in yellow, is whether every pod can move, found by simulating rescheduling. If no, the removal is blocked by a PDB, an annotation or a bare pod, shown in grey. If yes, the node is drained and the pods move elsewhere, and finally the Machine is deleted and the replicas are lowered.](../images/openshift-machine-autoscaling/1796029736070-61302004.png)

*A node is removed only when it is underused for long enough and every pod on it has somewhere else to go.*

| What blocks scale down | Why |
|---|---|
| A PodDisruptionBudget with no room | Evicting the pod would break the budget |
| A pod with no controller behind it | Nothing would recreate it after eviction |
| Pod annotation cluster-autoscaler.kubernetes.io/safe-to-evict: "false" | The owner asked for the pod to stay put |
| Node annotation cluster-autoscaler.kubernetes.io/scale-down-disabled: "true" | The node is excluded from scale down |
| Pods that fit nowhere else | Other nodes lack the free requests, affinity or tolerations |
| MachineSet already at minReplicas | The pool cannot go lower |

```bash
oc annotate node ip-10-0-142-37.ap-south-1.compute.internal cluster-autoscaler.kubernetes.io/scale-down-disabled=true
```

*Protect one node, for example while you debug something on it. Remove the annotation with a trailing minus when done.*

---

## 7. Watching It Work

When pods are Pending, the first thing to check is whether the autoscaler reacted. It leaves events on the pods themselves.

```bash
oc get events -n checkout --field-selector reason=TriggeredScaleUp
oc get machines -n openshift-machine-api -w
```

```plaintext
LAST SEEN   TYPE     REASON             OBJECT                          MESSAGE
38s         Normal   TriggeredScaleUp   pod/checkout-7d9f8c6b5d-q2xkz   pod triggered scale-up: [{MachineSet/openshift-machine-api/shopkart-7xk2p-worker-ap-south-1a 2->4 (max: 6)}]

NAME                                      PHASE          TYPE          REGION       ZONE          AGE
shopkart-7xk2p-worker-ap-south-1a-8kq2d   Running        m6i.2xlarge   ap-south-1   ap-south-1a   212d
shopkart-7xk2p-worker-ap-south-1a-r7vwn   Running        m6i.2xlarge   ap-south-1   ap-south-1a   212d
shopkart-7xk2p-worker-ap-south-1a-zx5mt   Provisioning                                             9s
shopkart-7xk2p-worker-ap-south-1a-hp4lc   Provisioning                                             9s
```

If instead you see `NotTriggerScaleUp`, read the message. *max node group size reached* means every pool hit maxReplicas. A message about a node affinity or taint means no pool can host that pod at all, so adding machines would not help. For deeper detail, read the autoscaler's own log.

```bash
oc logs deployment/cluster-autoscaler-default -n openshift-machine-api --since=10m | grep -iE 'scale-up|scale-down|unneeded'
```

#### Advik's next sale, done properly

1. **Requests everywhere:** every checkout and catalogue Deployment got CPU and memory requests, so Pending pods became visible to the autoscaler.
2. **One ClusterAutoscaler:** limits of 24 nodes and 160 cores, so a runaway HPA could never order 100 machines.
3. **Three MachineAutoscalers:** 2 to 6 workers in each of the three Mumbai zones, balanced.
4. **Pre scale for the known peak:** at 7 PM a pipeline job patched minReplicas to 4 in each MachineAutoscaler, so twelve warm nodes were Ready before 8 PM.
5. **Let it shrink:** at 1 AM the same job set minReplicas back to 2, and scale down removed idle nodes over the next half hour.

> 💡 **What changed**
> 
> The new machines still took about eight minutes to boot. What changed was that nobody had to notice. Unexpected spikes were handled by the autoscaler, the planned peak was handled by raising minReplicas an hour early, and the bill went back to normal on its own the next morning.

---

## 8. Common Myths

**✅ Pros**

- Reality: scale up is driven by unschedulable pods and their requests, not by live CPU graphs.
- Reality: a new cloud node takes minutes to be Ready, so known peaks still need pre scaling.
- Reality: the autoscaler only touches MachineSets that have a MachineAutoscaler.
- Reality: scale down respects PodDisruptionBudgets and annotations, so it is safe when apps are set up well.

**❌ Cons**

- Myth: nodes are added when node CPU crosses 80%.
- Myth: autoscaling means you never have to plan capacity again.
- Myth: creating a ClusterAutoscaler scales every MachineSet, including control plane ones.
- Myth: scale down randomly kills production pods.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pods with no resource requests | Nodes overfill and Pending never happens, so nothing scales | Set CPU and memory requests on every container |
| Naming the ClusterAutoscaler something other than default | The operator ignores it | Always use metadata.name: default |
| Typo in scaleTargetRef name | The pool never scales and no error stands out | Copy the name from oc get machinesets |
| No cores or memory limits | A bad HPA setting orders many costly machines | Set resourceLimits as a budget guardrail |
| Relying on scale up for a 9 PM sale | Users wait several minutes for nodes to boot | Raise minReplicas ahead of known peaks |
| PodDisruptionBudget with maxUnavailable 0 | Nodes can never drain, so scale down stalls | Allow at least one pod of disruption |

---

## 10. Interview Questions on This Topic

Machine autoscaling comes up in OpenShift admin interviews and in platform team rounds, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| How does OpenShift add nodes automatically? | ClusterAutoscaler plus MachineAutoscaler per MachineSet, driven by Pending pods |
| HPA vs cluster autoscaler? | HPA changes pod count; the cluster autoscaler changes node count so those pods fit |
| What triggers scale up? | Unschedulable pods due to insufficient requested resources, not CPU usage |
| Why is a node not scaling down? | PDBs, bare pods, safe-to-evict false, minReplicas, pods with nowhere to go |
| How do you control cost? | maxNodesTotal, cores and memory limits, maxReplicas, scale down timing |

#### A weak answer and a strong one

> OpenShift has autoscaling, so when CPU is high it adds more nodes automatically.

> You create one ClusterAutoscaler named default for cluster limits and scale down timing, and a MachineAutoscaler in openshift-machine-api for each MachineSet with min and max replicas. Pods that stay Pending for lack of requested CPU or memory trigger a scale up, and nodes below the utilization threshold for the unneeded time are drained and removed if PDBs allow. For our Diwali sale we also raised minReplicas an hour early, because AWS nodes take several minutes to join.

The strong answer names both objects, the real trigger and the scale down rules, and ends with a practical limit of autoscaling that only someone who ran it would mention.

---

## 11. Try This Today

A real Machine API cluster costs money, but you can practise the important parts for free in about 30 minutes.

- **Install OpenShift Local:** download it free with a Red Hat developer account, then run `crc setup` and `crc start`.
- **Create a Pending pod:** run `oc create deployment big --image=registry.access.redhat.com/ubi9/ubi-minimal -- sleep infinity`, then `oc set resources deployment/big --requests=cpu=64`.
- **Read the trigger:** run `oc describe pod -l app=big` and find the *FailedScheduling* event with *Insufficient cpu*. That is exactly the signal the cluster autoscaler watches.
- **Write the objects:** write a ClusterAutoscaler and a MachineAutoscaler for an imaginary pool and lint them with `yamllint` and `kubeconform -ignore-missing-schemas`.
- **Clean up:** run `oc delete deployment big`.

---

## 12. Key Takeaways

- Machine autoscaling changes MachineSet replicas; the HPA changes pod replicas. You usually need both.
- One ClusterAutoscaler named default holds cluster limits; one MachineAutoscaler per MachineSet holds min and max.
- Scale up is triggered by Pending pods that lack requested resources, so every container needs requests.
- Scale down waits for underused nodes and respects PDBs, annotations and minReplicas.
- New nodes take minutes, so raise minReplicas ahead of known peaks and keep cores and memory limits as a cost guardrail.
- Next up is **Node replacement**, which shows how to swap out a broken or outdated worker safely using Machines and MachineSets.
