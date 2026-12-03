# drain

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-drain

Kartik worked as a platform engineer at a quick commerce startup in Pune. The company ran its order and rider tracking services on an Amazon EKS cluster in the Mumbai region, `ap-south-1`, with 12 worker nodes. One Tuesday the security team flagged a kernel vulnerability and asked for every node to be patched and rebooted within 48 hours.

Kartik picked a quiet hour, 3 PM, and rebooted the first node straight from the EC2 console. Within seconds, 14 pods on that node vanished at once, including two of the three replicas of the order API. For about four minutes, roughly 9,000 customers in Pune and Nashik saw "Something went wrong" at checkout, and the support team logged more than 300 tickets. Kartik had moved the work to the right hour but skipped the one Kubernetes command built for exactly this job: `kubectl drain`.

![Map of this topic. A black header node labelled kubectl drain points to six parts in two rows. What drain does, cordon then evict. PodDisruptionBudgets, the safety net. The eviction flow, step by step. Kartik's patch night, 12 nodes with zero downtime. Flags that matter, daemonsets, emptyDir and force. Interview questions, what they really ask.](../images/kubernetes-drain/1796029227286-602846607.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl drain Actually Does

> 💡 **In one line**
> 
> `kubectl drain` safely empties a node before maintenance: it first marks the node unschedulable so nothing new lands there, then politely evicts every pod it can, respecting PodDisruptionBudgets, so controllers recreate those pods on healthy nodes.

Draining is the Kubernetes way of saying "I am about to take this machine away, please move everything off it first". You run it before a kernel patch, an OS upgrade, a Kubernetes version upgrade, a disk replacement, or before you terminate a node to shrink the cluster.

Two things make drain different from simply rebooting the server. First, the pods leave one at a time through the **Eviction API**, which honours the disruption limits your team defined. Second, every pod gets its normal graceful shutdown, so in flight requests can finish and connections can close cleanly.

> Rebooting a node kills its pods. Draining a node moves them. The difference is about four minutes of checkout errors.

---

## 2. How a Drain Works, Step by Step

Under the hood, `kubectl drain` is not a special server feature. It is client side logic inside kubectl that combines a few ordinary API calls in the right order.

![Drain flow in two rows. Top row: kubectl drain with the node name and flags, then Cordon, which sets spec.unschedulable to true and is highlighted in yellow, then List pods on that node. Bottom row: Skip or refuse DaemonSet pods, emptyDir pods and bare pods, then the Eviction API with one request per pod, highlighted in yellow, and finally Node drained, which stays cordoned, shown in black.](../images/kubernetes-drain/1796029228224-628014464.png)

*Drain is cordon plus a careful loop of evictions.*

1. **Cordon:** kubectl patches the node with `spec.unschedulable: true`. The scheduler stops placing new pods there.
2. **List:** kubectl finds every pod whose `spec.nodeName` is this node.
3. **Filter:** mirror pods (static pods managed by the kubelet) are skipped. DaemonSet pods, pods with `emptyDir` volumes and pods with no controller block the drain unless you pass the matching flag.
4. **Evict:** for each remaining pod, kubectl creates an Eviction object. The API server checks any matching PodDisruptionBudget before allowing it.
5. **Wait:** kubectl waits until each evicted pod is actually gone, then prints `drained`.

The node stays cordoned after the drain finishes. That is deliberate. Your maintenance has not even started yet, so you do not want the scheduler filling the node back up.

---

## 3. Your First Drain and the Errors It Throws

First, see what is running on the node. The outputs below are from an EKS 1.33 cluster; your names and numbers will differ.

```bash
kubectl get pods -A -o wide --field-selector spec.nodeName=ip-10-0-14-52.ap-south-1.compute.internal
```

*The field selector lists only the pods scheduled on this one node, across all namespaces.*

```plaintext
NAMESPACE     NAME                           READY   STATUS    RESTARTS   AGE   IP            NODE                                        NOMINATED NODE   READINESS GATES
kube-system   aws-node-7xk2p                 2/2     Running   0          12d   10.0.14.52    ip-10-0-14-52.ap-south-1.compute.internal   <none>           <none>
kube-system   kube-proxy-q9wzt               1/1     Running   0          12d   10.0.14.52    ip-10-0-14-52.ap-south-1.compute.internal   <none>           <none>
orders        order-api-6c9d7f8b4-lm2vx      1/1     Running   0          3d    10.0.14.87    ip-10-0-14-52.ap-south-1.compute.internal   <none>           <none>
orders        report-worker-5f6b9c7d8-tp4ks  1/1     Running   0          3d    10.0.14.103   ip-10-0-14-52.ap-south-1.compute.internal   <none>           <none>
```

Now try the most basic drain with no flags.

```bash
kubectl drain ip-10-0-14-52.ap-south-1.compute.internal
```

```plaintext
node/ip-10-0-14-52.ap-south-1.compute.internal cordoned
error: unable to drain node "ip-10-0-14-52.ap-south-1.compute.internal" due to error: [cannot delete DaemonSet-managed Pods (use --ignore-daemonsets to ignore): kube-system/aws-node-7xk2p, kube-system/kube-proxy-q9wzt, cannot delete Pods with local storage (use --delete-emptydir-data to override): orders/report-worker-5f6b9c7d8-tp4ks], continuing command...
There are pending nodes to be drained:
 ip-10-0-14-52.ap-south-1.compute.internal
```

Notice that the node was cordoned even though the drain failed. It will not receive new pods until you uncordon it, so never walk away after a failed drain. Read the error: it tells you exactly which flag each blocker needs. The common, safe version looks like this.

```bash
kubectl drain ip-10-0-14-52.ap-south-1.compute.internal \
  --ignore-daemonsets \
  --delete-emptydir-data \
  --timeout=10m
```

*Skip DaemonSet pods, accept losing emptyDir scratch data, and give up after 10 minutes instead of hanging forever.*

```plaintext
node/ip-10-0-14-52.ap-south-1.compute.internal already cordoned
Warning: ignoring DaemonSet-managed Pods: kube-system/aws-node-7xk2p, kube-system/kube-proxy-q9wzt
evicting pod orders/report-worker-5f6b9c7d8-tp4ks
evicting pod orders/order-api-6c9d7f8b4-lm2vx
pod/report-worker-5f6b9c7d8-tp4ks evicted
pod/order-api-6c9d7f8b4-lm2vx evicted
node/ip-10-0-14-52.ap-south-1.compute.internal drained
```

---

## 4. The Flags That Matter

| Flag | What it does | When to use it |
|---|---|---|
| --ignore-daemonsets | Leaves DaemonSet pods running on the node | Almost always; the DaemonSet would recreate them on the same node anyway |
| --delete-emptydir-data | Allows evicting pods that use emptyDir volumes | When that data is scratch or cache you can lose |
| --force | Allows deleting pods with no controller behind them | Only when you accept that bare pods are gone for good |
| --timeout=10m | Stops waiting after the given time | In scripts and CI, so a stuck drain does not hang |
| --grace-period=60 | Overrides each pod's termination grace period | Rarely; the pod's own setting is usually right |
| --pod-selector=app=batch | Drains only pods matching a label selector | Partial drains during careful migrations |
| --dry-run=server | Shows what would happen without evicting anything | Before draining a node you do not know well |
| --disable-eviction | Deletes pods directly and bypasses PDBs | Emergencies only, with your eyes open |

> **Note**
> 
> Older blog posts use `--delete-local-data`. That flag was deprecated years ago in favour of `--delete-emptydir-data`, so always use the new name in runbooks and scripts.

---

## 5. PodDisruptionBudgets: The Safety Net

Drain is only as safe as the rules you give it. A **PodDisruptionBudget**, or PDB, tells Kubernetes how many replicas of an app must stay up during voluntary disruptions like a drain. This is the PDB Kartik later added for the order API, which runs three replicas.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: order-api-pdb
  namespace: orders
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: order-api
  unhealthyPodEvictionPolicy: AlwaysAllow
```

*At least two order-api pods must be available at all times. Pods that are already unhealthy can always be evicted, so a broken pod never blocks a drain.*

```bash
kubectl get pdb -n orders
```

```plaintext
NAME            MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
order-api-pdb   2               N/A               1                     6d
```

`ALLOWED DISRUPTIONS` is the number that matters during a drain. With three healthy replicas and `minAvailable: 2`, one pod may be evicted at a time. The second eviction has to wait until the replacement pod is Ready somewhere else.

![Eviction decision for one pod. An eviction request for one pod goes to the API server, which checks the matching PodDisruptionBudget, highlighted in yellow. If the budget allows, the pod terminates with SIGTERM and its grace period, and then the controller replaces it on another node, shown in black. If the budget is exhausted, the API server returns 429 Too Many Requests and kubectl retries every 5 seconds, looping back to a new eviction request.](../images/kubernetes-drain/1796029229026-942385768.png)

*Every eviction passes through the PDB check. A refused eviction is retried, not forced.*

When the budget is used up, you see this repeating in the drain output until a replacement becomes Ready.

```plaintext
evicting pod orders/order-api-6c9d7f8b4-r8hnc
error when evicting pods/"order-api-6c9d7f8b4-r8hnc" -n "orders" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

If this repeats for many minutes, check whether the budget can ever be met. A PDB with `minAvailable: 1` on a single replica Deployment allows zero disruptions, so the drain waits forever. That is a design problem in the workload, not a drain problem.

---

## 6. Kartik's Patch Night, Replayed Properly

After the checkout incident, Kartik wrote a short runbook. The next round of patching covered all 12 nodes in about 70 minutes, with zero failed orders.

1. **Check budgets first:** `kubectl get pdb -A` and fix any PDB showing 0 allowed disruptions.
2. **Confirm spare capacity:** `kubectl top nodes` shows the other 11 nodes can absorb one node's pods.
3. **Drain one node:** run the drain with `--ignore-daemonsets --delete-emptydir-data --timeout=10m`.
4. **Verify it is empty:** only DaemonSet pods remain in the field selector listing.
5. **Patch and reboot:** apply the update through SSM and wait for the node to return Ready.
6. **Uncordon:** `kubectl uncordon` the node, then move to the next one.

Kartik turned the loop into a small script so nobody would skip a step at 3 PM on a busy day.

```bash
#!/usr/bin/env bash
set -euo pipefail

node="$1"

kubectl drain "$node" --ignore-daemonsets --delete-emptydir-data --timeout=10m
echo "Pods still on $node:"
kubectl get pods -A -o wide --field-selector "spec.nodeName=$node"
read -r -p "Patch and reboot $node now, then press Enter when it is Ready "
kubectl wait --for=condition=Ready "node/$node" --timeout=15m
kubectl uncordon "$node"
```

*safe-patch.sh: drain, show leftovers, pause for the patch, wait for Ready, uncordon. With set -e, a failed drain stops the script before any reboot.*

> 💡 **What changed**
> 
> The nodes, the kernel patch and the hour were the same. What changed was the order of operations: protect the apps with PDBs, drain one node, do the work, uncordon, and only then touch the next node.

---

## 7. Common Myths

**✅ Pros**

- Reality: drain evicts through the API, so PDBs and graceful shutdown are respected.
- Reality: the node stays cordoned after a drain until you run uncordon.
- Reality: DaemonSet pods stay on the node; --ignore-daemonsets only lets the drain continue.
- Reality: a drain can wait forever if a PDB allows zero disruptions, so use --timeout.

**❌ Cons**

- Myth: drain is just a faster way to delete every pod on a node.
- Myth: drain puts the node back into service once all pods have left.
- Myth: --ignore-daemonsets deletes the DaemonSet pods for you.
- Myth: a drain always finishes in a few seconds.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebooting a node without draining | All its pods die at once and users see errors | Drain first, then patch or reboot |
| Draining several nodes in parallel | Spare capacity runs out and pods stay Pending | Drain one node at a time and check capacity |
| Reaching for --force by habit | Bare pods are deleted and never come back | Find out why a pod has no controller first |
| Using --disable-eviction to beat a slow PDB | Replicas drop below the safe minimum | Fix the PDB or add replicas instead |
| Forgetting to uncordon | The node sits idle and capacity quietly shrinks | Make uncordon the last step of every runbook |
| Single replica apps with a strict PDB | The drain blocks forever | Run at least two replicas for anything important |

---

## 9. Interview Questions on This Topic

Drain shows up in almost every Kubernetes operations interview, usually tied to upgrades.

| Question | What a strong answer includes |
|---|---|
| What does kubectl drain do? | Cordons the node, then evicts pods through the Eviction API, then waits |
| Drain versus delete pod? | Eviction checks PDBs; a plain delete does not |
| Why --ignore-daemonsets? | DaemonSet pods are meant to run on every node and the controller ignores unschedulable |
| A drain hangs. What do you check? | kubectl get pdb, ALLOWED DISRUPTIONS, Pending replacements, spare capacity |
| How do you upgrade nodes with no downtime? | PDBs, enough replicas, drain one node at a time, uncordon after |

#### A weak answer and a strong one

> kubectl drain removes all the pods from a node so we can do maintenance on it.

> Drain first cordons the node so nothing new is scheduled, then evicts each pod through the Eviction API. That respects PodDisruptionBudgets and each pod's grace period, so controllers can bring replicas up elsewhere before the next one goes. I usually pass --ignore-daemonsets, --delete-emptydir-data and a timeout. When we patched 12 EKS nodes, a drain hung on a PDB with zero allowed disruptions, so we raised replicas to three and the rollout went clean.

The strong answer explains the mechanism, names the safety net and ends with a real problem the candidate solved. That last sentence gives the interviewer an easy follow up question.

---

## 10. Try This Today

You can practise draining on your laptop for free in about 20 minutes, using kind (Kubernetes in Docker).

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*kind-drain.yaml: one control plane and two workers.*

- **Create the cluster:** `kind create cluster --name drain-lab --config kind-drain.yaml`.
- **Deploy an app:** `kubectl create deployment web --image=nginx:1.27 --replicas=4`, then check placement with `kubectl get pods -o wide`.
- **Add a PDB:** `kubectl create pdb web-pdb --selector=app=web --min-available=3`.
- **Drain a worker:** `kubectl drain drain-lab-worker --ignore-daemonsets` and watch evictions wait for the budget.
- **Clean up:** `kubectl uncordon drain-lab-worker`, then `kind delete cluster --name drain-lab`.

---

## 11. Key Takeaways

- kubectl drain cordons a node and then evicts its pods so they move to healthy nodes before maintenance.
- Eviction goes through the API server, which respects PodDisruptionBudgets and graceful shutdown.
- DaemonSet pods, emptyDir pods and bare pods block a drain until you pass the matching flag.
- A drain that never finishes usually means a PDB allows zero disruptions or the cluster has no spare capacity.
- The node stays cordoned after the drain, so finish every maintenance with uncordon.
- Next up is **cordon**, which looks at the first half of drain on its own: stopping new pods from landing on a node without moving the ones already there.
