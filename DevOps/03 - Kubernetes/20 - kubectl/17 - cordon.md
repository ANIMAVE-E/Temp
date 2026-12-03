# cordon

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cordon

Charvi was a site reliability engineer at an online exam platform in Hyderabad. Every Sunday the platform ran a national mock test, and this Sunday 25,000 students logged in at 2 PM. The exam service ran on an Amazon EKS cluster in the Hyderabad region, `ap-south-2`, with 8 worker nodes, and the autoscaler pushed the exam pods from 20 to 60 within minutes.

At 2:20 PM the alerts started. One node had a faulty network interface and was dropping about 4% of packets. Worse, the scheduler kept placing fresh exam pods on it, because the node still looked Ready. In 15 minutes, 11 new pods landed there, and around 1,200 students saw questions loading in 8 to 10 seconds. A teammate suggested draining the node, but that would have evicted 6 running pods and cut the live sessions of about 1,800 students in the middle of the paper. Charvi needed a way to say "no more pods here" without touching the ones already running. That is exactly what `kubectl cordon` does.

![Map of this topic. A black header node labelled kubectl cordon points to six parts in two rows. What cordon does, it blocks new pods only. Inside the cluster, the field, the taint and the scheduler. What still gets through, DaemonSets and nodeName pods. Cordon, drain or taint, picking the right tool. Charvi's exam day, 25,000 students online. Interview questions, what they really ask.](../images/kubernetes-cordon/1796029373023-273518218.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl cordon Actually Does

> 💡 **In one line**
> 
> `kubectl cordon` marks a node as unschedulable, so the scheduler stops placing new pods on it, while every pod already running there keeps running exactly as before.

Think of cordon as closing the entry gate of a parking lot. Cars already parked stay where they are and can leave whenever they want, but no new car can drive in. The node is still part of the cluster, still Ready, and its pods still serve traffic. It just stops receiving new work.

Cordon is the first half of `kubectl drain`. Drain cordons the node and then evicts its pods. Running cordon on its own gives you a pause between those two steps, and sometimes that pause is the whole point.

> Cordon changes where future pods go. It never changes where current pods are.

---

## 2. What Changes Inside the Cluster

Cordon looks simple from the terminal, but three components react to it.

![Cordon flow in two rows. Top row: kubectl cordon with the node name, then the API server, which stores spec.unschedulable true and is highlighted in yellow, then the node controller, which adds the unschedulable taint. Bottom row: the scheduler, highlighted in yellow, filters the node out, then new pods land on other nodes, and finally running pods keep serving traffic, shown in black.](../images/kubernetes-cordon/1796029373911-842455226.png)

*Cordon flips one field. The scheduler does the rest.*

- **The node object:** kubectl patches the node and sets `spec.unschedulable: true`. That is the only thing the command itself changes.
- **The node lifecycle controller:** inside kube-controller-manager, it sees the field and adds the taint `node.kubernetes.io/unschedulable:NoSchedule` to the node.
- **The scheduler:** its NodeUnschedulable filter skips the node for any pod that does not tolerate that taint. New pods go to other nodes.
- **The kubelet:** does nothing special. Existing containers keep running, and their Service endpoints stay the same because readiness has not changed.

---

## 3. Cordon in Practice

The outputs below are from an EKS 1.33 cluster; your names and versions will differ.

```bash
kubectl cordon ip-10-20-7-118.ap-south-2.compute.internal
kubectl get nodes
```

*Cordon one node, then look at the STATUS column.*

```plaintext
node/ip-10-20-7-118.ap-south-2.compute.internal cordoned
NAME                                         STATUS                     ROLES    AGE   VERSION
ip-10-20-3-41.ap-south-2.compute.internal    Ready                      <none>   9d    v1.33.5-eks-113cf36
ip-10-20-5-202.ap-south-2.compute.internal   Ready                      <none>   9d    v1.33.5-eks-113cf36
ip-10-20-7-118.ap-south-2.compute.internal   Ready,SchedulingDisabled   <none>   9d    v1.33.5-eks-113cf36
```

`Ready,SchedulingDisabled` is the signature of a cordoned node. It is healthy, it is running pods, and it is closed to new ones. You can confirm the taint and the field with describe.

```bash
kubectl describe node ip-10-20-7-118.ap-south-2.compute.internal | grep -E 'Taints|Unschedulable'
```

```plaintext
Taints:             node.kubernetes.io/unschedulable:NoSchedule
Unschedulable:      true
```

#### Cordon many nodes at once

During a node group migration, you often want to close a whole group of old nodes. Cordon accepts a label selector, and a client side dry run shows what would happen first.

```bash
kubectl cordon -l eks.amazonaws.com/nodegroup=exam-ng-v1 --dry-run=client
kubectl cordon -l eks.amazonaws.com/nodegroup=exam-ng-v1
```

```plaintext
node/ip-10-20-3-41.ap-south-2.compute.internal cordoned (dry run)
node/ip-10-20-5-202.ap-south-2.compute.internal cordoned (dry run)
node/ip-10-20-3-41.ap-south-2.compute.internal cordoned
node/ip-10-20-5-202.ap-south-2.compute.internal cordoned
```

Under the hood, cordon is the same as this patch. Knowing it helps when you read audit logs or write automation without kubectl.

```bash
kubectl patch node ip-10-20-7-118.ap-south-2.compute.internal -p '{"spec":{"unschedulable":true}}'
```

---

## 4. What Still Gets Through a Cordon

Cordon is not a wall. It only stops the scheduler from choosing the node, so anything that skips that decision can still run there.

| Kind of pod | Lands on a cordoned node? | Why |
|---|---|---|
| New Deployment or Job pods | No | The scheduler filters the node out |
| Pods already running | Yes, they stay | Cordon never evicts anything |
| DaemonSet pods | Yes | The DaemonSet controller adds a toleration for the unschedulable taint |
| Pods with spec.nodeName set | Yes | They bypass the scheduler and go straight to that kubelet |
| Pods tolerating node.kubernetes.io/unschedulable | Yes | The NodeUnschedulable filter lets them through |
| Static pods from the kubelet manifest folder | Yes | The kubelet starts them itself |

The `spec.nodeName` rule is useful. `kubectl debug node` creates a pod pinned to the node by name, so you can investigate a cordoned node from the inside.

```bash
kubectl debug node/ip-10-20-7-118.ap-south-2.compute.internal -it --image=busybox:1.36
```

*The node's root file system is mounted at /host inside the debug container.*

```plaintext
Creating debugging pod node-debugger-ip-10-20-7-118.ap-south-2.compute.internal-x7k2p with container debugger on node ip-10-20-7-118.ap-south-2.compute.internal.
If you don't see a command prompt, try pressing enter.
/ #
```

---

## 5. Cordon, Drain or Taint?

|  | cordon | drain | taint |
|---|---|---|---|
| Stops new pods | Yes, all without a toleration | Yes, it cordons first | Yes, for pods without a matching toleration |
| Moves running pods | No | Yes, through the Eviction API | Only with the NoExecute effect |
| Respects PDBs | Not needed, nothing is evicted | Yes | NoExecute evictions do not check PDBs |
| Typical use | Pause a sick node, prepare maintenance | Patching, upgrades, removing a node | Dedicated or special hardware nodes |
| Undo with | kubectl uncordon | kubectl uncordon | kubectl taint ... key- |

![Decision flow for a misbehaving node. The node is misbehaving with errors, latency or alerts. A yellow decision asks whether its pods can move now, after checking live sessions and PDBs. If yes, drain now, which is cordon plus evict. If no because of live traffic, cordon it to stop new pods only, then investigate with logs and kubectl debug node, then drain later in a quiet window. Both paths end at fix or replace the node, shown in black.](../images/kubernetes-cordon/1796029375207-306879981.png)

*Cordon buys time when moving pods right now would hurt more than the sick node does.*

#### You will see cordons you did not create

Automation cordons nodes too. During an EKS managed node group update, AWS cordons and drains the old nodes before terminating them. Karpenter taints a node with `karpenter.sh/disrupted:NoSchedule` before it removes it, and the Cluster Autoscaler adds its own `ToBeDeletedByClusterAutoscaler` taint when scaling down. So when you find a node marked SchedulingDisabled or carrying an unfamiliar NoSchedule taint, check the recent events before you uncordon it. Someone or something may be halfway through removing it.

```bash
kubectl get events -A --field-selector involvedObject.kind=Node --sort-by=.lastTimestamp | tail -5
```

*Recent node events often show who cordoned the node and why.*

---

## 6. Charvi's Exam Day, Replayed Properly

Here is how the same Sunday goes once the team has a runbook. The sick node stops hurting new sessions within a minute, and no running exam is cut.

1. **Spot the node:** the latency dashboard and `kubectl get pods -o wide` show that the slow pods share one node.
2. **Cordon it:** `kubectl cordon ip-10-20-7-118.ap-south-2.compute.internal`. The autoscaler's next 25 pods all land on the other 7 nodes.
3. **Check capacity:** `kubectl top nodes` confirms the remaining nodes have room, and the cluster autoscaler adds one more node.
4. **Investigate:** `kubectl debug node` plus the node's kernel log confirm interface errors.
5. **Drain after the exam:** at 5:15 PM, with the paper over, run `kubectl drain` with `--ignore-daemonsets`.
6. **Replace the node:** terminate the instance and let the node group bring up a fresh one.

> 💡 **What changed**
> 
> The faulty network card was the same. What changed was choosing the smallest safe action first: stop the damage from growing with cordon, keep live users untouched, and do the disruptive part when nobody is writing an exam.

After the incident, the team added an exam session PDB and moved long lived websocket pods behind graceful shutdown, so the next drain could happen even during a paper if needed.

---

## 7. Common Myths

**✅ Pros**

- Reality: cordon only blocks new scheduling; running pods are not touched.
- Reality: a cordoned node is still Ready and still serves traffic.
- Reality: DaemonSet pods and pods with nodeName can still start there.
- Reality: cordon stays until someone runs uncordon, even across reboots.

**❌ Cons**

- Myth: cordon moves pods off the node.
- Myth: a cordoned node is out of the cluster and receives no traffic.
- Myth: absolutely nothing new can run on a cordoned node.
- Myth: rebooting the node clears the cordon automatically.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Cordoning and expecting the node to empty | Pods keep running there for days | Drain when the pods must actually leave |
| Cordoning many nodes at once in a busy cluster | New pods go Pending for lack of room | Check spare capacity with kubectl top nodes first |
| Forgetting the node after the incident | Capacity quietly shrinks and costs stay the same | Track every cordon in the incident ticket |
| Using cordon for permanent placement rules | Nobody remembers why the node is closed | Use taints and tolerations for lasting rules |
| Draining a node with live sessions in a panic | Users lose their work in the middle of a task | Cordon first, drain in a quiet window |

---

## 9. Interview Questions on This Topic

Cordon questions usually come as a pair with drain, often as a small scenario.

| Question | What a strong answer includes |
|---|---|
| What does kubectl cordon do? | Sets spec.unschedulable, adds the NoSchedule taint, running pods untouched |
| Cordon versus drain? | Cordon stops new pods; drain cordons and then evicts |
| Can any pod still start on a cordoned node? | DaemonSet pods, pods with nodeName, pods that tolerate the taint |
| How do you spot a cordoned node? | Ready,SchedulingDisabled in kubectl get nodes |
| When would you cordon without draining? | Sick node with live traffic, or a pause before planned maintenance |

#### A weak answer and a strong one

> Cordon takes the node out of the cluster so we can fix it.

> Cordon sets spec.unschedulable on the node, the node controller adds the node.kubernetes.io/unschedulable NoSchedule taint, and the scheduler stops picking it. Running pods are untouched and DaemonSet pods still land there. During a live exam we had a node dropping packets, so we cordoned it to protect new sessions and drained it after the exam ended.

The strong answer explains the mechanism, names the exceptions and shows a real reason to choose cordon over drain.

---

## 10. Try This Today

Practise on your laptop for free with kind (Kubernetes in Docker) in about 15 minutes.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*kind-cordon.yaml: one control plane and two workers.*

- **Create the cluster:** `kind create cluster --name cordon-lab --config kind-cordon.yaml`.
- **Cordon one worker:** `kubectl cordon cordon-lab-worker`, then `kubectl get nodes` and find SchedulingDisabled.
- **Deploy and watch:** `kubectl create deployment web --image=nginx:1.27 --replicas=4` and check with `kubectl get pods -o wide` that every pod lands on cordon-lab-worker2.
- **Cordon the other worker:** scale to 6 replicas and run `kubectl describe pod` on a Pending pod to read the scheduler's reason.
- **Clean up:** `kind delete cluster --name cordon-lab`.

With both workers cordoned, the Pending pod's events show something like this.

```plaintext
Warning  FailedScheduling  12s  default-scheduler  0/3 nodes are available: 1 node(s) had untolerated taint {node-role.kubernetes.io/control-plane: }, 2 node(s) were unschedulable. preemption: 0/3 nodes are available: 3 Preemption is not helpful for scheduling.
```

---

## 11. Key Takeaways

- kubectl cordon sets spec.unschedulable on a node so the scheduler stops placing new pods there.
- Running pods stay put and keep serving traffic; cordon never evicts anything.
- A cordoned node shows Ready,SchedulingDisabled and carries the node.kubernetes.io/unschedulable NoSchedule taint.
- DaemonSet pods, pods with nodeName and pods that tolerate the taint can still start there.
- Cordon first when moving pods right now would hurt users, then drain in a quiet window.
- Next up is **uncordon**, which puts a node back into service and explains why pods do not flow back to it on their own.
