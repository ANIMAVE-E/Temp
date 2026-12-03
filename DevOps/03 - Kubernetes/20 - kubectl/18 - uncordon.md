# uncordon

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-uncordon

Aarav was a DevOps engineer at a food delivery startup in Bengaluru. The company ran its payments and order services on 6 worker nodes in an Amazon EKS cluster in `ap-south-1`. One Saturday night Aarav patched the nodes one by one: drain, patch, reboot. Three nodes were finished properly. On the last three, Aarav got pulled into a long call, rebooted them, saw them come back Ready and logged off. Nobody ran `kubectl uncordon` on them.

On Monday at 12:30 PM, the lunch rush hit. The autoscaler tried to scale the payments API from 12 to 30 pods, but half the cluster was closed to new work. 18 pods went Pending, checkout latency climbed past 4 seconds for about 7 minutes, and the Cluster Autoscaler added 3 brand new nodes while 3 healthy ones sat almost empty. Those extra nodes ran for 9 days, roughly ₹11,000 of compute, before anyone noticed. And when Aarav finally uncordoned the forgotten nodes, they stayed nearly empty. This lesson is about that last step, and why it needs more care than one command.

![Map of this topic. A black header node labelled kubectl uncordon points to six parts in two rows. What uncordon does, it reopens a node. Inside the cluster, the field, the taint and the scheduler. Check before uncordon, Ready, version and taints. Pods do not flow back, and how to rebalance. Aarav's lost nodes, 3 idle and 3 extra paid. Interview questions, what they really ask.](../images/kubernetes-uncordon/1796029511459-816601491.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl uncordon Actually Does

> 💡 **In one line**
> 
> `kubectl uncordon` marks a cordoned or drained node as schedulable again, so the scheduler may place new pods on it; it does not move any existing pod back.

Cordon closes the entry gate of a node. Drain closes the gate and then moves everyone out. Uncordon simply opens the gate again. Kubernetes never assumes your maintenance is finished, so a node stays closed until a person or a tool explicitly reopens it.

That is a safety feature. A node that just rebooted might still be pulling images, might have come back on an old kernel, or might be missing a GPU driver. Kubernetes lets you decide when it is truly ready for work.

> Drain is how a node leaves service. Uncordon is how it comes back. Forget the second step and you pay for a node that does nothing.

---

## 2. What Changes Inside the Cluster

![Uncordon flow in two rows. Top row: kubectl uncordon with the node name, then the API server, which stores spec.unschedulable false and is highlighted in yellow, then the node controller, which removes the taint. Bottom row: the scheduler, highlighted in yellow, scores the node again, then only new pods can land there, and finally old pods stay where they are, shown in black.](../images/kubernetes-uncordon/1796029512297-135358433.png)

*Uncordon reverses one field. Nothing already running moves.*

- **The node object:** kubectl patches `spec.unschedulable` back to false. That is the whole command.
- **The node lifecycle controller:** removes the `node.kubernetes.io/unschedulable:NoSchedule` taint it added during the cordon.
- **The scheduler:** includes the node again for every new pod it places from now on.
- **Running pods:** are not touched anywhere in the cluster. Pods evicted during the drain already live on other nodes and stay there.

---

## 3. Uncordon in Practice

The outputs below are from an EKS 1.33 cluster; your names and versions will differ.

```bash
kubectl uncordon ip-10-0-21-77.ap-south-1.compute.internal
kubectl get nodes
```

*Reopen one node, then check the STATUS column.*

```plaintext
node/ip-10-0-21-77.ap-south-1.compute.internal uncordoned
NAME                                         STATUS                     ROLES    AGE   VERSION
ip-10-0-11-34.ap-south-1.compute.internal    Ready                      <none>   41d   v1.33.5-eks-113cf36
ip-10-0-21-77.ap-south-1.compute.internal    Ready                      <none>   41d   v1.33.5-eks-113cf36
ip-10-0-31-150.ap-south-1.compute.internal   Ready,SchedulingDisabled   <none>   41d   v1.33.5-eks-113cf36
```

The first node is back to plain `Ready`. The third one is still cordoned. Running uncordon twice is harmless; the second run just prints `already uncordoned`.

#### Find every node that is still closed

Node objects support a field selector on `spec.unschedulable`, which is the fastest way to catch forgotten cordons.

```bash
kubectl get nodes --field-selector spec.unschedulable=true
```

```plaintext
NAME                                         STATUS                     ROLES    AGE   VERSION
ip-10-0-31-150.ap-south-1.compute.internal   Ready,SchedulingDisabled   <none>   41d   v1.33.5-eks-113cf36
```

#### Reopen a group of nodes

```bash
kubectl uncordon -l eks.amazonaws.com/nodegroup=app-ng-v2 --dry-run=client
kubectl uncordon -l eks.amazonaws.com/nodegroup=app-ng-v2
```

*Preview, then uncordon every node in one node group. The patch equivalent is kubectl patch node NAME -p '{"spec":{"unschedulable":false}}'.*

```plaintext
node/ip-10-0-21-77.ap-south-1.compute.internal already uncordoned (dry run)
node/ip-10-0-31-150.ap-south-1.compute.internal uncordoned (dry run)
node/ip-10-0-21-77.ap-south-1.compute.internal already uncordoned
node/ip-10-0-31-150.ap-south-1.compute.internal uncordoned
```

---

## 4. Check the Node Before You Reopen It

Uncordoning a broken node invites the scheduler to send new pods into trouble. A minute of checks avoids that.

![Flow for finishing maintenance. Maintenance finished, after a patch, reboot or upgrade. A yellow check asks whether the node is Ready, on the right version, with no pressure conditions. If no, keep it cordoned and investigate first. If yes, run kubectl uncordon so SchedulingDisabled is gone. Then rebalance if needed with rollout restart or the descheduler, highlighted in yellow. The flow ends with the node back in service carrying real load, shown in black.](../images/kubernetes-uncordon/1796029513110-602593113.png)

*Reopen only a healthy node, then make sure it actually gets work.*

```bash
kubectl get node ip-10-0-31-150.ap-south-1.compute.internal -o wide
kubectl describe node ip-10-0-31-150.ap-south-1.compute.internal | grep -E 'Taints|MemoryPressure|DiskPressure|PIDPressure|Ready'
```

*Check the kubelet version, kernel, leftover taints and pressure conditions.*

```plaintext
NAME                                         STATUS                     ROLES    AGE   VERSION               INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                        KERNEL-VERSION                    CONTAINER-RUNTIME
ip-10-0-31-150.ap-south-1.compute.internal   Ready,SchedulingDisabled   <none>   41d   v1.33.5-eks-113cf36   10.0.31.150   <none>        Amazon Linux 2023.9.20251117   6.12.53-69.119.amzn2023.x86_64   containerd://2.1.4
Taints:             node.kubernetes.io/unschedulable:NoSchedule
  MemoryPressure   False   Fri, 28 Nov 2026 23:41:10 +0530   Fri, 28 Nov 2026 23:12:52 +0530   KubeletHasSufficientMemory   kubelet has sufficient memory available
  DiskPressure     False   Fri, 28 Nov 2026 23:41:10 +0530   Fri, 28 Nov 2026 23:12:52 +0530   KubeletHasNoDiskPressure     kubelet has no disk pressure
  PIDPressure      False   Fri, 28 Nov 2026 23:41:10 +0530   Fri, 28 Nov 2026 23:12:52 +0530   KubeletHasSufficientPID      kubelet has sufficient PID available
  Ready            True    Fri, 28 Nov 2026 23:41:10 +0530   Fri, 28 Nov 2026 23:13:04 +0530   KubeletReady                 kubelet is posting ready status
```

The node is Ready, on the expected kernel, and the only taint is the cordon taint. It is safe to reopen. If you see an extra taint someone added by hand during the maintenance, remember that uncordon does not remove it; use `kubectl taint nodes NAME key-` for that.

---

## 5. Why Pods Do Not Flow Back

This is the part that surprised Aarav. After uncordon, the reopened node shows almost no pods while the others run hot. That is normal. The Kubernetes scheduler only decides where a pod goes when the pod is created. It never moves a running pod to a better node by itself.

So an uncordoned node fills up only as new pods appear: during deploys, scaling or crashes. On a quiet cluster that can take days. When you need balance sooner, you have a few options.

| Option | How it works | Good for |
|---|---|---|
| Wait for normal churn | New pods from deploys and scaling land on the emptier node | Clusters that deploy many times a day |
| kubectl rollout restart | Replaces pods gradually; the scheduler favours less loaded nodes | One or two busy Deployments right now |
| Descheduler | A kubernetes-sigs tool that evicts pods from crowded nodes through the Eviction API | Ongoing automatic rebalancing |
| Topology spread constraints | Tell the scheduler to keep replicas spread across nodes or zones | Preventing imbalance on future placements |

```bash
kubectl rollout restart deployment/payments-api -n payments
kubectl rollout status deployment/payments-api -n payments
```

*A rolling restart creates fresh pods, which the scheduler spreads onto the reopened nodes. PDBs and maxUnavailable still protect the service.*

```plaintext
deployment.apps/payments-api restarted
Waiting for deployment "payments-api" rollout to finish: 4 out of 12 new replicas have been updated...
Waiting for deployment "payments-api" rollout to finish: 9 out of 12 new replicas have been updated...
Waiting for deployment "payments-api" rollout to finish: 2 old replicas are pending termination...
deployment "payments-api" successfully rolled out
```

---

## 6. Aarav's Patch Weekend, Replayed Properly

After the expensive Monday, Aarav changed the runbook so the node is not considered done until it is uncordoned and carrying load.

1. **Drain one node:** `kubectl drain` with `--ignore-daemonsets --delete-emptydir-data --timeout=10m`.
2. **Patch and reboot:** apply the update and wait for `kubectl wait --for=condition=Ready`.
3. **Check the node:** version, kernel, taints and pressure conditions as in section 4.
4. **Uncordon it:** before moving on to the next node, never in a batch at the end.
5. **Rebalance:** once all nodes are done, restart the two busiest Deployments.
6. **Final sweep:** run the check script below and attach its output to the change ticket.

```bash
#!/usr/bin/env bash
set -euo pipefail

cordoned=$(kubectl get nodes --field-selector spec.unschedulable=true -o name)

if [[ -n "$cordoned" ]]; then
  echo "Still cordoned:"
  echo "$cordoned"
  exit 1
fi

echo "All nodes are schedulable"
```

*check-cordons.sh: fails loudly if any node is still closed, so it can also run as the last step of a pipeline.*

> 💡 **What changed**
> 
> The patching itself was fine both times. What changed was the definition of done: a node counts as finished only when it is uncordoned, healthy and carrying real pods, and a script checks that nothing was left closed.

> **Note**
> 
> Many teams take the human out of this loop. kured, the Kubernetes Reboot Daemon from the CNCF, watches for nodes that need a reboot after OS updates, then cordons, drains, reboots and uncordons them one at a time. Managed node group upgrades on EKS avoid the problem differently: they bring up new nodes and remove the old ones instead of reopening them. Even with automation, keep the cordon check in your runbook, because a script that crashes halfway leaves exactly the kind of closed node Aarav forgot.

The next patch weekend ended with 6 of 6 nodes schedulable, no Pending pods on Monday and no surprise autoscaler nodes on the bill.

---

## 7. Common Myths

**✅ Pros**

- Reality: uncordon only reopens the node; old pods stay where they are.
- Reality: a reboot does not clear a cordon; spec.unschedulable lives in the node object.
- Reality: uncordon removes only the cordon taint, not taints you added yourself.
- Reality: a forgotten cordon costs money quietly, often through extra autoscaled nodes.

**❌ Cons**

- Myth: after uncordon, the evicted pods move back to their old node.
- Myth: when the node reboots and turns Ready, it is schedulable again.
- Myth: uncordon clears every taint on the node.
- Myth: a cordoned node is harmless if you forget about it.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting to uncordon after maintenance | Capacity shrinks, pods go Pending at peak | Make uncordon a runbook step with a final check |
| Uncordoning before the node is healthy | New pods land on a broken node and crash | Check Ready, version and pressure first |
| Expecting pods to rebalance by themselves | The reopened node stays nearly empty | Rollout restart or run the descheduler |
| Uncordoning all nodes at the very end | Capacity drops further with every node patched | Uncordon each node before draining the next |
| Uncordoning a node someone else cordoned | You undo an ongoing removal or investigation | Read node events and ask before reopening |

---

## 9. Interview Questions on This Topic

Uncordon questions are short, but interviewers use them to check whether you understand how the scheduler really works.

| Question | What a strong answer includes |
|---|---|
| What does kubectl uncordon do? | Sets spec.unschedulable to false, the taint is removed, new pods can land |
| Do pods move back after uncordon? | No; the scheduler only places new pods, existing ones stay |
| How do you rebalance after maintenance? | Rollout restart, descheduler, topology spread constraints |
| How do you find forgotten cordons? | kubectl get nodes --field-selector spec.unschedulable=true |
| What do you check before uncordoning? | Ready condition, kubelet and kernel version, taints, pressure conditions |

#### A weak answer and a strong one

> Uncordon brings the node back so the pods go back to it.

> Uncordon sets spec.unschedulable back to false and the node controller removes the unschedulable taint, so the scheduler can use the node again. It does not move existing pods, because the scheduler only places pods when they are created. After a patch round we had three uncordoned nodes sitting almost empty, so we restarted the busiest Deployments and later added the descheduler with LowNodeUtilization.

The strong answer corrects the common misunderstanding, explains why and shows the candidate has dealt with the result in a real cluster.

---

## 10. Try This Today

Practise the whole cycle on your laptop for free with kind (Kubernetes in Docker) in about 20 minutes.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*kind-uncordon.yaml: one control plane and two workers.*

- **Create and deploy:** `kind create cluster --name uncordon-lab --config kind-uncordon.yaml`, then `kubectl create deployment web --image=nginx:1.27 --replicas=6`.
- **Drain one worker:** `kubectl drain uncordon-lab-worker --ignore-daemonsets` and see all 6 pods move to uncordon-lab-worker2.
- **Uncordon it:** `kubectl uncordon uncordon-lab-worker` and check `kubectl get pods -o wide`. The pods do not come back.
- **Rebalance:** `kubectl rollout restart deployment/web`, then look again; the pods spread across both workers.
- **Clean up:** `kind delete cluster --name uncordon-lab`.

---

## 11. Key Takeaways

- kubectl uncordon sets spec.unschedulable back to false so the scheduler can place new pods on the node.
- It never moves existing pods; an uncordoned node fills up only as new pods are created.
- Check Ready, version, taints and pressure conditions before reopening a node.
- Use rollout restart, the descheduler or topology spread constraints when you need balance soon.
- Find forgotten cordons with kubectl get nodes --field-selector spec.unschedulable=true and make that check part of every runbook.
- Next up is **Kubernetes Control Loop**, which explains the watch, compare and act cycle behind the node controller, the scheduler and every other part you saw in this module.
