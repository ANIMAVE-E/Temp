# Pod Scheduling Basics

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-scheduling-basics

Saanvi was a platform engineer at a grocery delivery startup in Hyderabad. The company ran its apps on a six node Amazon EKS cluster in the Mumbai region. On the evening of a big festive sale, the team scaled the checkout service from 6 to 20 replicas at 7:40 PM, twenty minutes before the sale opened. Fourteen new pods were created. Five started, and nine sat in `Pending` and never moved.

By 8:05 PM checkout latency had climbed from 300 ms to 2.8 seconds. Saanvi added three more nodes to the cluster, waited for them to join, and watched the same nine pods stay Pending. Thirty five minutes and roughly 1,200 abandoned carts later, a senior engineer typed one command, read one line of output and explained the problem. The pods were not short of servers. They were asking for the wrong servers, and asking for far too much CPU. That evening Saanvi learnt how the Kubernetes scheduler actually decides where a pod runs.

![Map of this topic. At the top is Pod Scheduling Basics. Below it are six parts: filter and score, how a node gets picked. Taints and tolerations, keep pods off nodes. Requests decide fit, the CPU and memory a pod asks for. Debugging Pending pods, read the events. nodeSelector, pick nodes by label. And interview questions, what they really ask.](../images/kubernetes-pod-scheduling-basics/1796028150781-144440764.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Scheduling Means

> 💡 **In one line**
> 
> Pod scheduling is the job of choosing a node for every new pod: the kube-scheduler finds the nodes that can run the pod, ranks them, and records the winner in the pod's `spec.nodeName` so the kubelet on that node can start it.

When you create a Deployment, the API server stores new pod objects with no node assigned. The **kube-scheduler**, a control plane component, watches for exactly these pods. For each one it picks a node and writes a **binding** back to the API server. The kubelet on the chosen node sees a pod assigned to it and asks the container runtime to start the containers.

The scheduler never starts containers itself, and it never moves a running pod. Once a pod is bound to a node, it stays there until it is deleted or evicted. That is why getting placement right at creation time matters so much.

---

## 2. How the Scheduler Picks a Node

Every pod goes through the same pipeline. First the scheduler **filters**: any node that cannot run the pod is dropped. Then it **scores** the nodes that survive and binds the pod to the highest score. If no node survives filtering, the pod stays Pending and the scheduler records the reason as an event.

![Scheduling flow in two rows. Top row: a new pod with no nodeName yet, it waits its turn in the queue, then the filter step drops unfit nodes, highlighted in yellow. Bottom row: the score step ranks the rest, also yellow, then the bind step sets nodeName, and finally the kubelet starts the containers, shown in black.](../images/kubernetes-pod-scheduling-basics/1796028151471-384127379.png)

*Filter removes impossible nodes, score picks the best of the rest, bind makes it official.*

| Stage | Built in plugins you will hear about | What they check |
|---|---|---|
| Filter | NodeResourcesFit | Do the node's free requests cover the pod's CPU and memory requests? |
| Filter | NodeAffinity | Does the node carry the labels the pod's nodeSelector or affinity asks for? |
| Filter | TaintToleration | Does the pod tolerate every NoSchedule taint on the node? |
| Filter | NodePorts, VolumeBinding | Is the hostPort free, can the volume attach in this zone? |
| Score | NodeResourcesBalancedAllocation | Prefer nodes where CPU and memory use stay balanced |
| Score | ImageLocality, PodTopologySpread | Prefer nodes that already have the image, spread replicas out |

If filtering fails for a high priority pod, a **PostFilter** step called preemption can evict lower priority pods to make room. Most clusters never set priorities, so for now just remember that the word *preemption* in an event message comes from this step.

---

## 3. Requests Decide Where a Pod Fits

The scheduler does not look at live CPU usage. It looks at **requests**, the amount each container declares it needs. A node's capacity for scheduling is its **allocatable** value, which is the machine size minus what is reserved for the kubelet and the operating system.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: checkout
  labels:
    app: checkout
spec:
  containers:
    - name: app
      image: nginx:1.27
      resources:
        requests:
          cpu: 500m
          memory: 512Mi
        limits:
          memory: 512Mi
```

*`500m` means half a CPU core. The scheduler adds up the requests of every container in the pod and looks for a node with that much unrequested room.*

To see how full a node is from the scheduler's point of view, describe it and read the allocated section.

```bash
kubectl describe node ip-10-0-2-15.ap-south-1.compute.internal | grep -A 8 'Allocated resources'
```

On an EKS node of type m5.xlarge (4 vCPU, 16 GiB) the output looks like this; your numbers will differ.

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                3600m (91%)   4 (102%)
  memory             6144Mi (40%)  7Gi (47%)
  ephemeral-storage  0 (0%)        0 (0%)
  hugepages-1Gi      0 (0%)        0 (0%)
  hugepages-2Mi      0 (0%)        0 (0%)
```

This node has about 3920m of allocatable CPU and 3600m already requested. A new pod asking for 500m will not fit here, even if `top` on the node shows the CPU 70% idle. This was exactly half of Saanvi's problem: each checkout pod requested 1500m while really using about 300m.

---

## 4. nodeSelector: Picking Nodes by Label

Every node carries labels. Some are added automatically, such as `kubernetes.io/arch`, `kubernetes.io/os` and `topology.kubernetes.io/zone`. You can add your own and then ask for them in a pod's `nodeSelector`.

```bash
kubectl label node ip-10-0-2-15.ap-south-1.compute.internal pool=checkout
kubectl get nodes -l pool=checkout
```

*The first command adds a label to a node. The second lists only nodes that carry it.*

```plaintext
NAME                                        STATUS   ROLES    AGE   VERSION
ip-10-0-2-15.ap-south-1.compute.internal    Ready    <none>   41d   v1.33.5-eks-113cf36
ip-10-0-3-102.ap-south-1.compute.internal   Ready    <none>   41d   v1.33.5-eks-113cf36
```

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: checkout
spec:
  nodeSelector:
    pool: checkout
    kubernetes.io/arch: amd64
  containers:
    - name: app
      image: nginx:1.27
      resources:
        requests:
          cpu: 500m
          memory: 512Mi
```

*Every key in nodeSelector must match. Two entries mean the node needs both labels.*

nodeSelector is a strict AND with exact values. If you need "zone a or zone b" or a soft preference, you need node affinity, which a later module covers in full. The other half of Saanvi's problem lived here: the three new nodes did not carry `pool=checkout`, so they were filtered out for every checkout pod.

---

## 5. Taints and Tolerations: Keeping Pods Away

Labels plus nodeSelector pull a pod towards nodes. A **taint** works the other way: it pushes pods away from a node unless the pod carries a matching **toleration**. Teams use taints to reserve expensive GPU nodes or to keep ordinary apps off nodes meant for one team.

```bash
kubectl taint nodes ip-10-0-5-40.ap-south-1.compute.internal dedicated=gpu:NoSchedule
kubectl taint nodes ip-10-0-5-40.ap-south-1.compute.internal dedicated=gpu:NoSchedule-
```

*The first line adds a taint. The same command with a trailing minus removes it.*

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: model-server
spec:
  nodeSelector:
    dedicated: gpu
  tolerations:
    - key: dedicated
      operator: Equal
      value: gpu
      effect: NoSchedule
  containers:
    - name: server
      image: nginx:1.27
```

*The toleration lets the pod onto tainted nodes. The nodeSelector makes sure it actually goes there, assuming the GPU nodes are also labelled dedicated=gpu.*

| Taint effect | New pods without a toleration | Pods already running |
|---|---|---|
| NoSchedule | Never scheduled on the node | Left alone |
| PreferNoSchedule | Avoided if another node fits | Left alone |
| NoExecute | Never scheduled on the node | Evicted unless they tolerate it |

> **Note**
> 
> A toleration only permits a pod onto a tainted node. It does not attract the pod there. To dedicate nodes to a workload, combine a taint on the nodes with a toleration and a nodeSelector on the pod.

You have already met one taint without knowing it. On kubeadm clusters, control plane nodes carry `node-role.kubernetes.io/control-plane:NoSchedule`, which is why your apps never land there.

---

## 6. nodeName, nodeSelector and Affinity Compared

There is also a blunt option: set `spec.nodeName` yourself. The scheduler then ignores the pod completely and the kubelet on that node tries to run it. If the node lacks room, the kubelet rejects the pod with a status such as `OutOfcpu` and nothing tries another node.

| Field | Goes through the scheduler | Flexible | Use it for |
|---|---|---|---|
| spec.nodeName | No, skipped entirely | No, one exact node | Rare debugging on a known node |
| nodeSelector | Yes | Exact label match, all must match | Most simple placement needs |
| Node affinity | Yes | Operators like In, NotIn, soft preferences | Zones, either or rules, preferences |
| Taints and tolerations | Yes | Works from the node side | Reserving or isolating nodes |

---

## 7. Debugging a Pending Pod

A Pending pod is almost always a scheduling question, and Kubernetes tells you the answer if you ask.

![Debugging flow from top to bottom. A pod stuck in Pending, seen with kubectl get pods, shown in black. Next, kubectl describe pod to read the FailedScheduling event, highlighted in yellow. It branches three ways. Insufficient cpu or memory means requests are too big, fixed by right sizing requests or adding capacity. Didn't match selector means no node has the label, fixed by correcting node labels or the nodeSelector. Untolerated taint means the node repels the pod, fixed by adding a toleration or using another pool.](../images/kubernetes-pod-scheduling-basics/1796028152232-543730235.png)

*One describe command tells you which of the three common causes you are facing.*

```bash
kubectl get pods -n shop -l app=checkout -o wide
kubectl describe pod checkout-7d9f8b6c5-x2kqp -n shop
```

*The wide output shows the NODE column, which reads none for a pod that was never scheduled.*

Here is what Saanvi's senior colleague saw that evening, after the three extra nodes had joined. The events section at the bottom of the describe output read:

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  4m2s  default-scheduler  0/9 nodes are available: 2 Insufficient cpu, 7 node(s) didn't match Pod's node affinity/selector. preemption: 0/9 nodes are available: 2 No preemption victims found for incoming pod, 7 Preemption is not helpful for scheduling.
```

Read it as a count of reasons. Two nodes had the right label but not enough unrequested CPU. Seven nodes were never candidates because they lacked the label. Adding more unlabelled nodes could never help.

#### Saanvi's sale, replayed properly

1. **Look first:** `kubectl get pods -n shop -o wide` shows nine checkout pods Pending with no node.
2. **Ask why:** `kubectl describe pod` shows Insufficient cpu on two nodes and a selector mismatch on the rest.
3. **Check real usage:** `kubectl top pods -n shop` shows each checkout pod using about 300m CPU.
4. **Right size:** lower the CPU request from 1500m to 500m in the Deployment and apply it.
5. **Fix the labels:** add `pool=checkout` to the new node group's labels so new nodes join already labelled.
6. **Verify:** `kubectl get events -n shop --field-selector reason=FailedScheduling` stops showing new entries and all 20 pods are Running.

> 💡 **What changed**
> 
> The cluster was never the problem. The pods asked for 1500m of CPU they did not use, and for a label the new nodes did not have. Reading the FailedScheduling message turned a 35 minute guessing game into a two minute fix, and the next sale ran on nine nodes with every checkout pod placed in under a minute.

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler uses requests, not live usage, to decide if a pod fits.
- Reality: a toleration only allows a pod onto a tainted node; a nodeSelector or affinity is still needed to send it there.
- Reality: the scheduler places a pod once; it does not move running pods to better nodes.
- Reality: more nodes only help when the pod's labels, taints and requests allow those nodes.

**❌ Cons**

- Myth: if the node's CPU looks idle in top, any pod will fit.
- Myth: adding a toleration makes the pod run on the tainted node.
- Myth: Kubernetes keeps rebalancing pods across nodes automatically.
- Myth: a Pending pod always means the cluster needs more nodes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying huge requests from another service | Nodes look full while CPU sits idle | Set requests from kubectl top and real metrics |
| No requests at all | Scheduler packs too many pods on one node | Always set CPU and memory requests |
| Using spec.nodeName in a Deployment | Pods never move if that node dies or fills up | Use nodeSelector or affinity |
| Labelling nodes by hand | New or replaced nodes miss the label | Set labels in the node group or node pool config |
| Adding nodes before reading events | Money spent, pods still Pending | Run kubectl describe pod first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does the scheduler choose a node? | Watches pods with no nodeName, filters, scores, binds, kubelet starts it |
| Does the scheduler use actual usage? | No, it compares requests with node allocatable |
| nodeSelector versus taints? | nodeSelector pulls pods to labelled nodes, taints push pods away |
| What happens with spec.nodeName set? | Scheduler is skipped, kubelet may reject with OutOfcpu, no fallback |
| A pod is Pending. What do you do? | describe pod, read FailedScheduling, map the reason to a fix |

#### A weak answer and a strong one

> If a pod is Pending I would add more nodes to the cluster, because it means the cluster is full.

> I would run kubectl describe pod and read the FailedScheduling event, which counts how many nodes failed and why. Insufficient cpu points to oversized requests or real capacity limits, a selector mismatch means labels are wrong, and an untolerated taint means the pod needs a toleration or a different pool. I once saw nine checkout pods Pending where adding nodes did nothing because the new nodes lacked the label in the nodeSelector.

The strong answer starts with evidence instead of spending money, names the three common reasons and shows the candidate has seen the message in real life.

---

## 11. Try This Today

You need a free local cluster with more than one node. kind runs nodes as Docker containers on your laptop.

- **Create the cluster:** write a kind config with one control plane and two workers, then run `kind create cluster --config kind.yaml`.
- **Label one worker:** `kubectl label node kind-worker pool=demo`, then create a pod with `nodeSelector: {pool: demo}` and check its node with `kubectl get pod -o wide`.
- **Break it:** change the selector to `pool=missing`, apply it, and read the FailedScheduling event with `kubectl describe pod`.
- **Taint and tolerate:** taint `kind-worker2` with `dedicated=test:NoSchedule` and watch which pods can still land there.
- **Clean up:** `kind delete cluster`.

---

## 12. Key Takeaways

- The kube-scheduler assigns every new pod to a node by filtering, scoring and binding; the kubelet then starts it.
- Placement is decided by requests against allocatable, never by live usage.
- nodeSelector pulls pods to labelled nodes; taints push pods away unless they carry a toleration.
- spec.nodeName skips the scheduler and has no fallback, so keep it for debugging.
- For a Pending pod, always read the FailedScheduling event before adding capacity.
- Next up is **Pod Manifest**, which walks through every important field in a pod's YAML so you can write one from scratch with confidence.
