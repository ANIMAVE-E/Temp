# Taints

*Kubernetes › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-taints

Harsh was the only platform engineer at a computer vision startup in Hyderabad that counted shoppers in CCTV footage for retail chains. The EKS cluster in Mumbai had six general nodes and three `g5.xlarge` GPU nodes, each costing roughly ₹75,000 a month. One Monday the data science team pinged Harsh in a panic. Their weekly model training job had been *Pending* for three hours, and a client demo was on Wednesday.

Harsh opened the GPU nodes and found them busy, just not with GPU work. Fourteen replicas of a reporting API, two CronJobs and a Redis cache had landed there over the weekend because those nodes had free CPU. The training pod needed 3 vCPUs and one GPU, and a `g5.xlarge` has only 4 vCPUs. The GPUs sat at 0% while about ₹2.25 lakh of hardware per month quietly ran a reporting API. Nothing in the cluster told the scheduler that those nodes were special. That is exactly the job of a **taint**.

![Map of this topic. A black header node named Taints points to a dashed box with six parts. What a taint is, a keep out sign on a node. Key, value, effect, the kubectl taint commands. How the scheduler reads them, filter and score. NoExecute eviction, pods pushed off a node. Taints at work, Harsh's idle GPU nodes. And interview questions, what they really ask.](../images/kubernetes-taints/1796028714820-562913052.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Taint Actually Is

> 💡 **In one line**
> 
> A taint is a key, value and effect stored on a node that tells the Kubernetes scheduler to keep pods away from that node, unless a pod carries a matching toleration that says it is allowed there.

Most scheduling features you have seen so far, like `nodeSelector` and node affinity, live in the pod spec. The pod says where it wants to go. A taint works from the other side. The node says who it does *not* want, and every pod is turned away by default.

Think of a taint as a "Staff only" sign on a door. Most people walk past it. A person with a staff badge, the **toleration**, may go in. The sign never drags anyone inside, it only filters who is allowed. Tolerations get their own topic next, so this lesson focuses on the node side.

> Affinity attracts pods to nodes. Taints repel pods from nodes. Real clusters usually need both.

---

## 2. Key, Value and Effect: The kubectl taint Commands

Every taint has three parts written as `key=value:effect`. The key and value follow label rules, the value is optional, and the effect is one of three fixed words. You add, view and remove taints with `kubectl`.

#### Add a taint

```bash
kubectl taint nodes gpu-node-1 dedicated=gpu:NoSchedule
```

*Puts the taint `dedicated=gpu` with effect `NoSchedule` on the node `gpu-node-1`.*

```plaintext
node/gpu-node-1 tainted
```

#### See which taints a node has

```bash
kubectl describe node gpu-node-1 | grep -A2 Taints
kubectl get nodes -o custom-columns='NAME:.metadata.name,KEY:.spec.taints[*].key,EFFECT:.spec.taints[*].effect'
```

*The first command checks one node. The second lists every node with its taint keys and effects.*

On a cluster like Harsh's, after tainting all three GPU nodes, the output looks like this; your node names will differ.

```plaintext
Taints:             dedicated=gpu:NoSchedule
Unschedulable:      false
Lease:

NAME           KEY         EFFECT
general-1      <none>      <none>
general-2      <none>      <none>
gpu-node-1     dedicated   NoSchedule
gpu-node-2     dedicated   NoSchedule
gpu-node-3     dedicated   NoSchedule
```

#### Change or remove a taint

```bash
kubectl taint nodes gpu-node-1 dedicated=ml:NoSchedule --overwrite
kubectl taint nodes gpu-node-1 dedicated=ml:NoSchedule-
```

*`--overwrite` changes the value of an existing taint. A trailing minus removes it.*

```plaintext
node/gpu-node-1 modified
node/gpu-node-1 untainted
```

To taint many nodes at once, select them by label: `kubectl taint nodes -l workload=gpu dedicated=gpu:NoSchedule`. You can also remove every taint with a given key by writing only the key and a minus, such as `kubectl taint nodes gpu-node-1 dedicated-`. All of these commands edit one field, `spec.taints`, on the Node object.

```yaml
apiVersion: v1
kind: Node
metadata:
  name: gpu-node-1
spec:
  taints:
    - key: dedicated
      value: gpu
      effect: NoSchedule
```

*The same taint as it is stored on the Node object. You will see this in `kubectl get node gpu-node-1 -o yaml`.*

---

## 3. The Three Effects

The effect decides how strict the taint is and whether it touches pods that are already running.

| Effect | New pods without a toleration | Pods already running | Typical use |
|---|---|---|---|
| NoSchedule | Never scheduled on the node | Left alone | Dedicated nodes such as GPU or licensed software nodes |
| PreferNoSchedule | Avoided if any other node fits | Left alone | Soft preference, such as keeping batch jobs off expensive nodes |
| NoExecute | Never scheduled on the node | Evicted unless they tolerate it | Node failures, maintenance, draining a node quickly |

`NoSchedule` is the one you will use most. `PreferNoSchedule` is a hint, so pods can still land there when the cluster is full. `NoExecute` is the strongest, because it also pushes out pods that are already running.

---

## 4. How the Scheduler Reads Taints

The kube-scheduler handles taints through a built in plugin called **TaintToleration**. It runs twice for every pod: once to filter out nodes, and once to score the nodes that are left.

![How the scheduler handles taints, from top to bottom. A new pod is created with no node assigned yet. The filter step, run by the TaintToleration plugin and highlighted in yellow, checks a decision: does the pod tolerate every NoSchedule taint on this node? If no, the node is filtered out and an untolerated taint event is recorded. If yes, the node moves to the score step, where untolerated PreferNoSchedule taints lower its score. Finally the pod is bound to the best remaining node.](../images/kubernetes-taints/1796028715641-731298908.png)

*NoSchedule and NoExecute taints filter nodes out. PreferNoSchedule only changes the score.*

When no node passes the filter, the pod stays *Pending* and the scheduler writes an event that names the taint. This is the message Harsh's training pod would have shown if the GPU nodes had been tainted but the pod had no toleration.

```bash
kubectl describe pod train-yolo-v8 -n ml | tail -4
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  42s   default-scheduler  0/9 nodes are available: 3 node(s) had untolerated taint {dedicated: gpu}, 6 node(s) didn't match Pod's node affinity/selector. preemption: 0/9 nodes are available: 9 Preemption is not helpful for scheduling.
```

Read this line slowly in an incident. It tells you how many nodes were rejected and why, grouped by reason. "Untolerated taint" means the fix is either a toleration on the pod or a taint removed from the node.

> **Note**
> 
> A node can carry many taints. A pod must tolerate every NoSchedule and NoExecute taint on a node to be scheduled there. Tolerating three out of four is not enough.

---

## 5. NoExecute and Taint Based Eviction

Kubernetes itself adds taints when something goes wrong with a node. When a kubelet stops reporting, the node lifecycle controller inside the kube-controller-manager adds `node.kubernetes.io/unreachable:NoExecute`. Pods without a matching toleration are evicted.

![Taint based eviction from top to bottom. The node goes silent because the kubelet stops reporting. The node lifecycle controller, highlighted in yellow, adds the unreachable NoExecute taint. Each pod on the node is checked against its tolerations. Then two branches side by side: pods with no toleration are evicted right away, while pods with tolerationSeconds 300 are evicted after 5 minutes. Both paths end at a black node: controllers recreate the pods on healthy nodes.](../images/kubernetes-taints/1796028716446-120634580.png)

*Every normal pod gets a 300 second toleration for not ready and unreachable nodes, which is why failover takes about five minutes.*

Why five minutes? The `DefaultTolerationSeconds` admission plugin adds two tolerations to every pod that does not set its own: one for `not-ready` and one for `unreachable`, both with `tolerationSeconds: 300`. You can see them on any pod.

```bash
kubectl get pod web-7c9d5f6b8-x2kqp -o jsonpath='{.spec.tolerations}' | jq .
```

```plaintext
[
  {
    "effect": "NoExecute",
    "key": "node.kubernetes.io/not-ready",
    "operator": "Exists",
    "tolerationSeconds": 300
  },
  {
    "effect": "NoExecute",
    "key": "node.kubernetes.io/unreachable",
    "operator": "Exists",
    "tolerationSeconds": 300
  }
]
```

#### Taints Kubernetes adds for you

| Taint | Effect | When it appears |
|---|---|---|
| node.kubernetes.io/not-ready | NoExecute | Node condition Ready is False |
| node.kubernetes.io/unreachable | NoExecute | Node condition Ready is Unknown, the kubelet went silent |
| node.kubernetes.io/memory-pressure | NoSchedule | Node is low on memory |
| node.kubernetes.io/disk-pressure | NoSchedule | Node is low on disk space |
| node.kubernetes.io/pid-pressure | NoSchedule | Node is running out of process IDs |
| node.kubernetes.io/unschedulable | NoSchedule | Someone ran kubectl cordon on the node |
| node-role.kubernetes.io/control-plane | NoSchedule | kubeadm control plane nodes, so app pods stay off them |

DaemonSet pods automatically get tolerations for most of these built in taints, so log shippers and network plugins keep running on stressed or cordoned nodes. They do *not* get tolerations for your own custom taints.

---

## 6. Taints in Real Clusters

Typing `kubectl taint` by hand is fine for a lab. In production, nodes come and go with autoscaling, so the taint must be part of how the node is created. Otherwise a fresh GPU node joins without a taint and the old problem returns.

#### EKS managed node group with eksctl

```yaml
apiVersion: eksctl.io/v1alpha5
kind: ClusterConfig
metadata:
  name: vision-prod
  region: ap-south-1
managedNodeGroups:
  - name: gpu-a10g
    instanceType: g5.xlarge
    desiredCapacity: 3
    labels:
      workload: gpu
    taints:
      - key: dedicated
        value: gpu
        effect: NoSchedule
```

*Every node this group creates joins with the label `workload=gpu` and the taint `dedicated=gpu:NoSchedule`.*

#### GKE and AKS node pools

```bash
gcloud container node-pools create gpu-pool --cluster=vision-prod --node-taints=dedicated=gpu:NoSchedule
az aks nodepool add --resource-group rg-vision --cluster-name vision-prod --name gpupool --node-taints dedicated=gpu:NoSchedule
```

*Both clouds take the taint as a node pool setting, so new nodes always carry it.*

#### Self managed nodes

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
registerWithTaints:
  - key: dedicated
    value: gpu
    effect: NoSchedule
```

*On a node you build yourself, the kubelet can register the node with taints already in place.*

Some platforms add taints on their own. GKE, for example, taints GPU node pools with `nvidia.com/gpu=present:NoSchedule`. Always run `kubectl describe node` on a new pool before you assume it is untainted.

---

## 7. Harsh's GPU Nodes, Fixed Properly

Here is what Harsh did that Monday, and what the setup looks like now.

1. **Confirm the cause:** `kubectl get pods -A -o wide --field-selector spec.nodeName=gpu-node-1` showed reporting API pods and a Redis cache on the GPU node.
2. **Taint the nodes:** `kubectl taint nodes -l workload=gpu dedicated=gpu:NoSchedule` stopped any new non GPU pod from landing there.
3. **Move the squatters gently:** `kubectl rollout restart deployment/reporting-api -n reports` recreated those pods, and the scheduler now placed them on general nodes.
4. **Give the training job a badge and an address:** a toleration so it may enter, plus a `nodeSelector` so it actually goes there.
5. **Make it permanent:** the taint moved into the eksctl node group config, so new GPU nodes join already tainted.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: train-yolo-v8
  namespace: ml
spec:
  tolerations:
    - key: dedicated
      operator: Equal
      value: gpu
      effect: NoSchedule
  nodeSelector:
    workload: gpu
  containers:
    - name: trainer
      image: registry.example.in/vision/trainer:2.4.1
      resources:
        requests:
          cpu: "3"
          memory: 12Gi
        limits:
          nvidia.com/gpu: 1
          memory: 12Gi
```

*The toleration lets the pod past the taint. The nodeSelector makes sure it goes to a GPU node and not a general one.*

The training pod was *Running* within two minutes, GPU use climbed from 0% to about 90%, and the Wednesday demo happened on time. Harsh did not use `NoExecute` for step 2, because that would also have evicted the log shipper DaemonSet, which had no toleration for the custom `dedicated` key.

> 💡 **What changed**
> 
> The nodes did not change and the pods did not change. Harsh simply gave the nodes a way to say no. A taint keeps the wrong pods out, and a toleration plus a node selector brings the right pods in.

---

## 8. Common Myths

**✅ Pros**

- Reality: a taint only repels. A pod needs node affinity or a nodeSelector to be pulled onto that node.
- Reality: NoSchedule leaves running pods where they are. Only NoExecute evicts.
- Reality: Kubernetes itself adds taints for unreachable, not ready and cordoned nodes.
- Reality: kubectl taint changes are lost when an autoscaled node is replaced, so put taints in the node group config.

**❌ Cons**

- Myth: a toleration makes the pod run on the tainted node.
- Myth: adding a NoSchedule taint clears the node of existing pods.
- Myth: taints are something only admins add by hand.
- Myth: once you taint a node, the taint stays forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tainting nodes but skipping node affinity | Tolerating pods still land on general nodes | Pair the toleration with a nodeSelector or node affinity |
| Using NoExecute for dedicated nodes | DaemonSets like log shippers get evicted too | Use NoSchedule and restart the stray workloads |
| Tainting by hand on autoscaled nodes | New nodes join without the taint | Set taints in the node group, node pool or kubelet config |
| Typo in the key or value | Pods stay Pending with untolerated taint | Copy the exact taint from kubectl describe node |
| Removing the control plane taint to save money | App pods compete with etcd and the API server | Keep it and add worker nodes instead |

---

## 10. Interview Questions on This Topic

Taints come up in almost every Kubernetes round, often as "how would you dedicate nodes to one team?"

| Question | What a strong answer includes |
|---|---|
| What is a taint? | Key, value and effect on a node that repels pods without a matching toleration |
| NoSchedule vs NoExecute? | NoSchedule blocks new pods only; NoExecute also evicts running pods |
| Why do app pods not run on control plane nodes? | kubeadm adds node-role.kubernetes.io/control-plane:NoSchedule |
| Why does a pod take about 5 minutes to move off a dead node? | Default 300 second tolerations for not-ready and unreachable NoExecute taints |
| How do you dedicate GPU nodes to ML jobs? | Taint the nodes, add a toleration and node affinity to the jobs, set the taint in the node pool |

#### A weak answer and a strong one

> A taint is used so that pods do not go to a node. You add a toleration so they can go.

> A taint is a key, value and effect on a node. NoSchedule and NoExecute make the TaintToleration filter reject pods that do not tolerate them, and NoExecute also evicts running pods. A taint only repels, so to dedicate GPU nodes I taint them, give ML jobs a toleration plus node affinity, and set the taint in the EKS node group so autoscaled nodes get it too. That fixed a case where reporting pods were eating CPU on our GPU nodes.

The second answer names the effects, explains the repel versus attract gap and ends with a real fix.

---

## 11. Try This Today

You can practise taints free on your laptop with kind (Kubernetes in Docker) in about 15 minutes.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*Save this as `kind.yaml`. It creates one control plane node and two workers.*

- **Create the cluster:** `kind create cluster --name taints-lab --config kind.yaml`
- **Look at the built in taint:** `kubectl describe node taints-lab-control-plane | grep Taints`
- **Taint one worker:** `kubectl taint nodes taints-lab-worker dedicated=gpu:NoSchedule`
- **Scale a test app:** `kubectl create deployment web --image=nginx --replicas=6`, then `kubectl get pods -o wide` and notice every pod is on `taints-lab-worker2`.
- **Try NoExecute:** `kubectl taint nodes taints-lab-worker2 maint=now:NoExecute` and watch the pods go Pending, then remove it with a trailing minus.
- **Clean up:** `kind delete cluster --name taints-lab`

---

## 12. Key Takeaways

- A taint is a key, value and effect on a node that keeps pods away unless they tolerate it.
- NoSchedule blocks new pods, PreferNoSchedule is a soft hint, and NoExecute also evicts running pods.
- The scheduler's TaintToleration plugin filters nodes, and the Pending event names the untolerated taint.
- Kubernetes adds its own taints for unreachable, not ready, pressured and cordoned nodes, which drives the 5 minute failover.
- Taints only repel, so pair them with node affinity, and set them in node pool config for autoscaled nodes.
- Next up is **Tolerations**, which shows the pod side of this deal: operators, effects, tolerationSeconds and how to write them without opening every door.
