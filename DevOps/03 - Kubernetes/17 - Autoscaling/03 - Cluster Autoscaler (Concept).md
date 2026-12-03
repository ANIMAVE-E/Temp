# Cluster Autoscaler (Concept)

*Kubernetes › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cluster-autoscaler-concept

Aarav was the DevOps engineer at an edtech company in Noida that publishes board exam results for coaching institutes. The `result-api` ran on Amazon EKS with an HPA that could go up to 40 pods. The cluster had a single node group of 6 `m6i.xlarge` nodes, fixed in size, because nobody had set up anything to change it.

On results day, at 10:00 AM sharp, about 2.5 lakh students opened the site in the same five minutes. The HPA did its job and asked for 40 pods. Only 22 could fit. The other 18 sat in `Pending` with `Insufficient cpu`, and students saw timeouts for 25 minutes until Aarav found the Auto Scaling group in the AWS console and raised its size by hand. The irony was that the same 6 nodes sat almost idle every night from 9 PM to 7 AM, costing about ₹30,000 a month for capacity nobody used.

The HPA had added pods. Nothing had added machines for those pods to run on. That missing piece is the Cluster Autoscaler.

![Map of this topic. A black header node, Cluster Autoscaler (Concept), points to a dashed box with six parts. What it does, adds and removes nodes. Scale down rules, empty nodes and safe moves. Scale up trigger, Pending pods only. CA versus Karpenter, and managed options. Node groups, ASGs with min and max. And interview questions, what they really ask.](../images/kubernetes-cluster-autoscaler-concept/1796029564352-409760021.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Cluster Autoscaler Is

> 💡 **In one line**
> 
> The Cluster Autoscaler is a Kubernetes add on that adds nodes when pods cannot be scheduled for lack of capacity, and removes nodes that have been underused for a while when their pods can safely run elsewhere.

It lives in the same `kubernetes/autoscaler` repository as VPA and is maintained by SIG Autoscaling. It runs as a Deployment, usually one replica in `kube-system`, and talks to your cloud provider to resize groups of identical machines, such as AWS Auto Scaling groups, Azure Virtual Machine Scale Sets or GKE node pools.

Put the three autoscalers side by side and the picture is simple. HPA decides how many pods. VPA decides how big each pod is. The Cluster Autoscaler makes sure there are enough nodes to hold them, and no more than needed.

---

## 2. The Only Trigger for Scale Up: Pending Pods

This is the single most important idea in this lesson. The Cluster Autoscaler does **not** look at node CPU usage. A node at 95% CPU will never trigger a scale up by itself. The trigger is a pod the scheduler could not place because no node had enough free *requested* capacity.

![Cluster Autoscaler scale up flow. First row: a pod is Pending with Insufficient cpu. The Cluster Autoscaler notices on its scan every 10 seconds, shown in yellow. It simulates scheduling on node group templates. Second row: the expander picks a group. CA resizes the Auto Scaling group, desired size 6 to 10, shown in yellow. The node joins and becomes Ready in 2 to 4 minutes. Final black node: the scheduler places the pod, and Pending becomes Running.](../images/kubernetes-cluster-autoscaler-concept/1796029570113-632174151.png)

*From Pending pod to Running pod. Most of the waiting is the cloud booting a new machine.*

On results day, this is what Aarav would have seen on a pending pod with the Cluster Autoscaler installed. The output is from `kubectl describe pod` on EKS, trimmed to the events; your names will differ.

```bash
kubectl -n results get pods --field-selector=status.phase=Pending
kubectl -n results describe pod result-api-6b8f9c7d5-qk2lp
```

```plaintext
Events:
  Type     Reason            Age   From                Message
  ----     ------            ----  ----                -------
  Warning  FailedScheduling  52s   default-scheduler   0/6 nodes are available: 6 Insufficient cpu. preemption: 0/6 nodes are available: 6 No preemption victims found for incoming pod.
  Normal   TriggeredScaleUp  44s   cluster-autoscaler  pod triggered scale-up: [{eks-general-a4c5e2f1-6b7d-4e1a-9c2b-3f8d7e6a5b4c 6->10 (max: 15)}]
```

If you instead see `NotTriggerScaleUp` with a message such as `max node group size reached`, the autoscaler wanted to help but hit your ceiling. Other common reasons are a node selector or taint that no node group can satisfy, or a pod asking for more CPU than the biggest instance type has.

---

## 3. Node Groups: What CA Actually Resizes

CA does not create random machines. It changes the desired size of node groups you already defined, inside their minimum and maximum. On EKS that means managed node groups backed by Auto Scaling groups.

```bash
aws eks update-nodegroup-config --cluster-name exam-prod --nodegroup-name general --scaling-config minSize=3,maxSize=15,desiredSize=3
```

*Run once by Aarav to set the floor and ceiling CA works within.*

Here is the core of Aarav's Cluster Autoscaler Deployment. The full manifest also needs a ServiceAccount, RBAC rules and an IAM role through IRSA or EKS Pod Identity, so CA can call the Auto Scaling APIs.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cluster-autoscaler
  namespace: kube-system
spec:
  replicas: 1
  selector:
    matchLabels:
      app: cluster-autoscaler
  template:
    metadata:
      labels:
        app: cluster-autoscaler
    spec:
      serviceAccountName: cluster-autoscaler
      priorityClassName: system-cluster-critical
      containers:
        - name: cluster-autoscaler
          image: registry.k8s.io/autoscaling/cluster-autoscaler:v1.33.0
          command:
            - ./cluster-autoscaler
            - --cloud-provider=aws
            - --node-group-auto-discovery=asg:tag=k8s.io/cluster-autoscaler/enabled,k8s.io/cluster-autoscaler/exam-prod
            - --balance-similar-node-groups
            - --expander=least-waste
            - --skip-nodes-with-system-pods=false
            - --scale-down-utilization-threshold=0.5
            - --scale-down-unneeded-time=10m
            - --scale-down-delay-after-add=10m
          resources:
            requests:
              cpu: 100m
              memory: 600Mi
```

*The image minor version should match the cluster's Kubernetes minor version, here 1.33.*

| Flag | What it controls |
|---|---|
| --node-group-auto-discovery | Finds ASGs by tag, so new node groups are picked up without editing CA |
| --expander | How to choose between groups: random, most-pods, least-waste, price or priority |
| --balance-similar-node-groups | Keeps identical groups in different zones at similar sizes |
| --scale-down-utilization-threshold | A node is a removal candidate when requests fall below this share |
| --scale-down-unneeded-time | How long a node must stay underused before removal |
| --scale-down-delay-after-add | Pause on scale down after any scale up, to avoid flapping |

---

## 4. How Scale Down Works

Scale down is where the money is saved, and also where most surprises happen. CA removes a node only when every condition holds.

![Cluster Autoscaler scale down decision from top to bottom. First, the node's requests are under 50% of allocatable CPU and memory. Second, shown in yellow, this is still true after 10 minutes, the scale-down-unneeded-time. Third, shown in yellow, can every pod move elsewhere, checking PDBs, annotations and local storage. If yes, the black node: drain and delete the node, and the ASG desired size drops. If no, the grey node: keep the node and check again on the next scan.](../images/kubernetes-cluster-autoscaler-concept/1796029571476-792049767.png)

*Scale down is deliberately cautious. One blocking pod keeps the whole node alive.*

#### What blocks a node from being removed

- **PodDisruptionBudgets:** if moving a pod would break its PDB, the node stays.
- **The safe-to-evict annotation:** a pod annotated `cluster-autoscaler.kubernetes.io/safe-to-evict: "false"` pins its node.
- **Pods with local storage:** pods using `emptyDir` or `hostPath` block scale down unless you allow it.
- **Bare pods:** a pod not managed by a Deployment, ReplicaSet, StatefulSet or Job would be lost, so CA will not move it.
- **kube-system pods without a PDB:** blocked by default; Aarav turned this off with `--skip-nodes-with-system-pods=false`.
- **Nowhere to go:** if the other nodes lack the requested capacity, or no node matches the pod's affinity or selectors.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: result-api
  namespace: results
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: result-api
```

*CA drains nodes one pod at a time within this budget, so result-api never loses more than one pod at once.*

> **Note**
> 
> Like the scheduler, CA does arithmetic on requests, not live usage. A node full of pods with huge requests but tiny real usage looks busy to CA and will never be removed. Right sizing requests with VPA advice is what makes scale down effective.

---

## 5. Cluster Autoscaler, Karpenter and Managed Options

| Option | How it adds capacity | Where you find it |
|---|---|---|
| Cluster Autoscaler | Resizes predefined node groups within min and max | Any major cloud, self installed on EKS |
| GKE cluster autoscaler | The same idea, built in and configured per node pool | GKE, plus node auto provisioning to create pools |
| AKS cluster autoscaler | Built in, enabled per node pool with min and max counts | AKS |
| Karpenter | Launches right sized instances directly from pending pod needs, no fixed groups | EKS, and on Azure through AKS Node Auto Provisioning |
| EKS Auto Mode | AWS manages node provisioning for you, built on Karpenter | EKS |

> 💡 **Which one to pick**
> 
> If your nodes are a few well known shapes and you want predictable behaviour, the Cluster Autoscaler is simple and battle tested. If you run many different workloads and want the cheapest fitting instance, including Spot, for each burst, Karpenter tends to fit better. On GKE and AKS, start with the built in autoscaler before adding anything else.

---

## 6. Making Scale Up Feel Instant: Overprovisioning

A new EC2 node takes 2 to 4 minutes to boot, join and become Ready. For results day, even that was too slow. The common fix is **overprovisioning**: run low priority placeholder pods that reserve spare nodes. When real pods arrive, the scheduler evicts the placeholders, real pods start in seconds, and the placeholders go Pending, which makes CA add nodes in the background.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: overprovisioning
value: -10
globalDefault: false
description: "Placeholder pods that real workloads can preempt"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: capacity-reserve
  namespace: kube-system
spec:
  replicas: 2
  selector:
    matchLabels:
      app: capacity-reserve
  template:
    metadata:
      labels:
        app: capacity-reserve
    spec:
      priorityClassName: overprovisioning
      terminationGracePeriodSeconds: 0
      containers:
        - name: pause
          image: registry.k8s.io/pause:3.10
          resources:
            requests:
              cpu: "3"
              memory: 8Gi
```

*Two pause pods each reserve most of an m6i.xlarge node. Raise replicas on big days, lower them on quiet ones.*

---

## 7. Aarav's Results Day, Done Properly

1. **Set node group limits:** min 3, max 15 on the `general` managed node group.
2. **Grant IAM permissions** through EKS Pod Identity so CA can describe and resize Auto Scaling groups.
3. **Deploy the Cluster Autoscaler** with auto discovery and the least-waste expander.
4. **Add PDBs** for every user facing Deployment so scale down never drops too many pods.
5. **Add overprovisioning** with 2 placeholder pods during the day, 0 at night and 4 the night before results, changed by a scheduled pipeline job.
6. **Load test** to 3 lakh simulated users and watch `kubectl get nodes -w` alongside `kubectl get hpa -w`.

```bash
kubectl get nodes -L node.kubernetes.io/instance-type
kubectl -n kube-system logs deployment/cluster-autoscaler --since=10m | grep -i scale
```

On the next results day, the HPA asked for 40 pods at 10:01 AM. The first 12 started at once on the reserved capacity, and CA grew the group from 5 to 12 nodes within about 4 minutes. No student saw a timeout. By 2 PM the cluster was back to 5 nodes, 3 for real work and 2 held by placeholders. Overnight, with the placeholders scaled to zero, it sat at the floor of 3. Results day had no errors, and the normal monthly bill dropped by about ₹22,000.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: CA scales up only for pods that cannot be scheduled, based on requests.
- Reality: a new node takes minutes to be Ready, so pair CA with overprovisioning for sharp spikes.
- Reality: CA respects PDBs and annotations, so one blocking pod can keep an empty looking node alive.
- Reality: HPA adds pods and CA adds nodes; you usually need both.

**❌ Cons**

- Myth: CA adds nodes when CPU usage on a node is high.
- Myth: once CA is installed, scaling is instant.
- Myth: CA will always remove a node that looks mostly empty.
- Myth: with CA installed, you no longer need HPA.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No resource requests on pods | CA cannot tell what fits, so scale up and down misbehave | Set requests on every container |
| maxSize left at the current size | Pods stay Pending with max node group size reached | Set a real ceiling with budget in mind |
| CA image version far from the cluster version | API mismatches and odd scheduling simulations | Match the CA minor version to Kubernetes |
| Mixing instance sizes in one node group | CA simulates with the wrong template | Keep each group to one shape, or use Karpenter |
| safe-to-evict false on many pods | Nodes never scale down and the bill stays high | Use PDBs instead, and the annotation only where truly needed |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What triggers a CA scale up? | Unschedulable pods due to insufficient requested capacity, not node CPU usage |
| When does CA remove a node? | Requests under the threshold for the unneeded time, and every pod can move |
| What blocks scale down? | PDBs, safe-to-evict false, local storage, bare pods, no room elsewhere |
| How do HPA and CA work together? | HPA creates pods, pending pods trigger CA, new nodes let them run |
| How do you make scale up faster? | Overprovisioning with low priority pause pods, faster AMIs, smaller images |
| Cluster Autoscaler or Karpenter? | Fixed node groups versus right sized instances per need, and the trade offs |

#### A weak answer and a strong one

> Cluster Autoscaler adds more nodes when the cluster is under heavy load and removes them when load is low.

> Cluster Autoscaler watches for pods that are Pending because no node has enough requested CPU or memory. It simulates scheduling on each node group's template, picks one with an expander, and raises its desired size within min and max. For scale down, a node must be under 50% requested for 10 minutes and every pod must be movable within its PDB. For our results day spike I added overprovisioning pods, so the first pods started instantly while new nodes booted.

The strong answer names the real trigger, the scale down rules and a practical trick for the boot delay.

---

## 10. Try This Today

Real node scaling needs a cloud provider, but you can practise every idea behind it for free in about 30 minutes.

- **Read the FAQ:** open the Cluster Autoscaler FAQ in the `kubernetes/autoscaler` repository and find the section on what prevents scale down.
- **Simulate Pending:** on minikube, create a Deployment with `kubectl create deployment big --image=nginx:1.27 --replicas=10`, then `kubectl set resources deployment big --requests=cpu=1`. Watch pods go Pending and read the `FailedScheduling` message.
- **Map it to CA:** for each Pending pod, write down which node size would fit it and how many nodes CA would need to add.
- **Optional cloud test:** using Google Cloud free trial credits, create a small GKE Standard cluster, enable autoscaling on a node pool with min 1 and max 3, repeat the test and watch new nodes appear. Delete the cluster afterwards.

---

## 11. Key Takeaways

- The Cluster Autoscaler adds nodes for pods that cannot be scheduled and removes underused nodes when their pods can move.
- The scale up trigger is Pending pods based on requests, never live node CPU usage.
- It resizes existing node groups within their min and max, using an expander to choose between groups.
- Scale down is cautious and can be blocked by PDBs, annotations, local storage and bare pods.
- Pair it with HPA for pods and overprovisioning for instant headroom; consider Karpenter for many instance shapes.
- Next up is **Metrics Server**, which explains the small add on that feeds live CPU and memory numbers to kubectl top and the HPA.
