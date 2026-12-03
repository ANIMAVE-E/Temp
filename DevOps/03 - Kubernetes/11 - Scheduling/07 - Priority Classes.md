# Priority Classes

*Kubernetes › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-priority-classes

Vanya was an SRE at a quick commerce company in Gurugram that promised groceries in ten minutes. On the evening of a big festive sale, traffic jumped five times in fifteen minutes. The Horizontal Pod Autoscaler did its job and asked for 60 checkout pods instead of 20. But 38 of the new pods sat *Pending*.

The cluster was full. Nightly recommendation training jobs and a stack of analytics pods had taken almost every spare core on the 24 nodes. The Cluster Autoscaler started adding nodes, but new EC2 instances took about four minutes to join, and the checkout pods needed seven minutes to get running. In those seven minutes 4,200 checkouts failed, roughly ₹18 lakh of orders. Every pod in the cluster, from checkout to a batch report nobody would read until morning, had the same priority: zero. Kubernetes had no way to know which pods mattered more. That is what **PriorityClasses** are for.

![Map of this topic. A black header node named Priority Classes points to a dashed box with six parts. What priority means, who goes first. The PriorityClass object, value, default and policy. Designing your classes, a ladder that fits. Preemption, making room by eviction. Priority at work, Vanya's sale night. And interview questions, what they really ask.](../images/kubernetes-priority-classes/1796029094817-909519988.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Priority Means

> 💡 **In one line**
> 
> A PriorityClass is a cluster wide object that maps a name to an integer value; pods that name it get that priority, which decides their order in the scheduling queue and lets the scheduler evict lower priority pods to make room for them.

Every pod has a priority, stored as a number in `spec.priority`. When you do nothing, it is 0. A PriorityClass gives that number a name, so a pod spec says `priorityClassName: checkout-critical` instead of a magic number.

Priority changes three things. Higher priority pods are taken from the scheduling queue first. When a higher priority pod cannot fit, the scheduler may **preempt**, that is evict, lower priority pods. And when a node runs short of memory or disk, the kubelet considers priority when it picks pods to evict, after checking which pods use more than they requested.

> Priority does not make a pod faster. It decides who gets a seat when there are not enough seats.

---

## 2. The PriorityClass Object

PriorityClass is not namespaced. You create it once and any namespace can use it. Here are the four classes Vanya created after the sale.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: checkout-critical
value: 100000
globalDefault: false
description: "Customer facing order path: checkout, payments, cart"
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: standard
value: 1000
globalDefault: true
description: "Default for every pod that does not ask for a class"
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: batch-low
value: 100
globalDefault: false
description: "Analytics and recommendation jobs that can be restarted"
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: ml-queue
value: 5000
preemptionPolicy: Never
globalDefault: false
description: "Jumps the queue but never evicts anyone"
```

*Four classes in one file, applied with `kubectl apply -f priority-classes.yaml`.*

- **value:** a 32 bit integer. Higher means more important. Your own classes can go up to 1,000,000,000; values above that are reserved for system classes.
- **globalDefault:** when true, pods with no `priorityClassName` get this class's value. Only one class in the cluster may set it. Pods created before you add it keep their old priority.
- **preemptionPolicy:** `PreemptLowerPriority` (the default) or `Never`. More on this in section 5.
- **description:** free text. Write who should use the class, because other teams will read it.

#### Using a class in a workload

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop
spec:
  replicas: 20
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      priorityClassName: checkout-critical
      containers:
        - name: checkout
          image: registry.example.in/shop/checkout:5.2.0
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
```

*The admission controller looks up `checkout-critical` and writes its value into each pod's `spec.priority`.*

```bash
kubectl get priorityclass -o custom-columns='NAME:.metadata.name,VALUE:.value,PREEMPTION:.preemptionPolicy'
kubectl get pod -n shop -l app=checkout -o jsonpath='{.items[0].spec.priorityClassName} {.items[0].spec.priority}{"\n"}'
```

On Vanya's EKS cluster the output looks like this; the two system classes exist in every cluster.

```plaintext
NAME                      VALUE        PREEMPTION
batch-low                 100          PreemptLowerPriority
checkout-critical         100000       PreemptLowerPriority
ml-queue                  5000         Never
standard                  1000         PreemptLowerPriority
system-cluster-critical   2000000000   PreemptLowerPriority
system-node-critical      2000001000   PreemptLowerPriority
checkout-critical 100000
```

> **Note**
> 
> A pod that names a PriorityClass that does not exist is rejected when it is created. And you cannot change the priority of a running pod. Change the class in the Deployment template, and the rollout creates new pods with the new value.

---

## 3. Designing Your Priority Ladder

Keep the ladder short. Four or five classes with big gaps between values are easier to reason about than fifteen.

| Class | Value | Preemption | Typical workloads |
|---|---|---|---|
| system-node-critical | 2000001000 | Yes | kube-proxy, CNI agents; built in, do not use for apps |
| system-cluster-critical | 2000000000 | Yes | CoreDNS, metrics-server; built in, do not use for apps |
| checkout-critical | 100000 | Yes | Checkout, payments, login, the paths that earn money |
| ml-queue | 5000 | Never | Training jobs that should go first but not kill anyone |
| standard (global default) | 1000 | Yes | Every normal service that does not choose |
| batch-low | 100 | Yes | Reports, analytics, recommendation retraining |
| overprovisioning | -1 | Yes | Placeholder pods that hold spare room |

Notice that `standard` is not 0. Making the default a positive number leaves room below it for batch and placeholder classes, so you never need negative values for real work.

---

## 4. How Preemption Works

When a pod cannot fit on any node, the scheduler runs its preemption step, the **DefaultPreemption** plugin. It looks for a node where evicting some lower priority pods would free enough room, and picks the option that hurts the least: the lowest priority victims, as few as possible, with PodDisruptionBudgets respected where it can.

![Preemption from top to bottom. A high priority checkout pod with value 100000 is Pending. The filter step finds no node because every node lacks CPU. The preemption step, highlighted in yellow, asks which node can free enough room. The scheduler picks victims, lowest priority pods first. The victims terminate gracefully and the pending pod's nominatedNodeName is set. Finally, in a black node, the pod is scheduled on the freed node.](../images/kubernetes-priority-classes/1796029095572-955728130.png)

*Preemption only evicts pods with lower priority than the pending pod. Equal priority pods are never victims.*

Victims are not killed instantly. They get their normal `terminationGracePeriodSeconds`, so a pod with a 60 second grace period holds its room for up to a minute. Meanwhile the pending pod shows the chosen node in `status.nominatedNodeName`. You can see the evictions as events on the victims.

```bash
kubectl get events -n analytics --field-selector reason=Preempted
```

```plaintext
LAST SEEN   TYPE     REASON      OBJECT                              MESSAGE
38s         Normal   Preempted   pod/reco-train-29120840-q8m2x       Preempted by pod 3f2b9c1e-6d4a-4b8e-9a51-7c0d2e8f4a16 on node ip-10-20-31-44.ap-south-1.compute.internal
38s         Normal   Preempted   pod/daily-report-29120700-k4t7n     Preempted by pod 3f2b9c1e-6d4a-4b8e-9a51-7c0d2e8f4a16 on node ip-10-20-31-44.ap-south-1.compute.internal
```

Evicted pods that belong to a Deployment or Job are recreated by their controller. They then wait as Pending, often until the Cluster Autoscaler adds a node for them.

---

## 5. Non Preempting Classes

Sometimes you want a pod to go first in the queue without killing anything. Data scientists at Vanya's company wanted training jobs to start before analytics jobs, but not by evicting running work. That is exactly what `preemptionPolicy: Never` does.

![Decision for a pod that cannot fit anywhere because the cluster is full. A yellow decision asks: what is the preemptionPolicy of its class? With PreemptLowerPriority, the scheduler evicts lower priority pods and takes their room, and the pod runs quickly while the evicted pods are restarted later. With Never, the pod waits at the front of the scheduling queue, and runs when room frees, with nobody evicted.](../images/kubernetes-priority-classes/1796029096442-923720829.png)

*Both policies put the pod ahead of lower priority pods in the queue. Only PreemptLowerPriority evicts anyone.*

A non preempting pod can still be preempted itself by a higher priority pod. `Never` only controls what the pod does to others.

---

## 6. Keeping Spare Room with Placeholder Pods

Preemption needs something to preempt. A common pattern from the Cluster Autoscaler documentation is to run placeholder pods with a class just below everything else. They reserve space, real pods preempt them in seconds, and the evicted placeholders go Pending, which makes the autoscaler add a node in the background.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: overprovisioning
value: -1
globalDefault: false
description: "Placeholder pods that hold spare room"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: headroom
  namespace: kube-system
spec:
  replicas: 4
  selector:
    matchLabels:
      app: headroom
  template:
    metadata:
      labels:
        app: headroom
    spec:
      priorityClassName: overprovisioning
      terminationGracePeriodSeconds: 0
      containers:
        - name: pause
          image: registry.k8s.io/pause:3.10
          resources:
            requests:
              cpu: "2"
              memory: 4Gi
```

*Four pause pods hold 8 vCPUs and 16 GiB. Grace period 0 means they leave the instant a real pod needs the room.*

The value is -1, not something like -100, on purpose. The Cluster Autoscaler ignores pods below its expendable cutoff, which is -10 by default, so pods far below zero would never trigger a scale up.

---

## 7. Vanya's Next Sale, Done Properly

1. **Create the ladder:** the four classes from section 2, with `standard` as the global default.
2. **Tag the money path:** checkout, payments and cart Deployments got `priorityClassName: checkout-critical`.
3. **Mark batch as batch:** recommendation and analytics CronJobs moved to `batch-low`.
4. **Add headroom:** four placeholder pods with the `overprovisioning` class.
5. **Stop misuse:** a ResourceQuota blocks the analytics namespace from using the critical class.
6. **Rehearse:** a load test on staging scaled checkout from 20 to 60 and timed how long new pods took to run.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: no-critical-pods
  namespace: analytics
spec:
  hard:
    pods: "0"
  scopeSelector:
    matchExpressions:
      - operator: In
        scopeName: PriorityClass
        values:
          - checkout-critical
```

*Any pod in `analytics` that asks for `checkout-critical` is refused, so nobody quietly upgrades a batch job.*

At the next sale, checkout scaled from 20 to 55 pods. The first new pods were *Running* in about 15 seconds, first taking the placeholder room and then preempting batch pods. The recommendation jobs restarted four minutes later on fresh nodes and still finished before sunrise. Failed checkouts during the spike dropped to almost zero.

> 💡 **What changed**
> 
> The cluster did not get bigger at the critical moment. Vanya told Kubernetes which work mattered most, so the scheduler could trade a few minutes of batch work for customer orders instead of making customers wait for new servers.

---

## 8. Common Myths

**✅ Pros**

- Reality: priority decides order and eviction. It does not give a pod more CPU once it is running.
- Reality: preemption only removes pods with strictly lower priority.
- Reality: higher priority pods still need enough room on some node, or there must be lower priority pods to evict.
- Reality: with preemptionPolicy Never a pod can jump the queue without evicting anyone.

**❌ Cons**

- Myth: a high priority pod runs faster than others on the same node.
- Myth: preemption can evict any pod, even one with the same priority.
- Myth: a critical class guarantees the pod is scheduled instantly.
- Myth: priority always means some other pod gets killed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Giving every team the highest class | Priority means nothing, and preemption storms hit | Keep a short ladder and guard top classes with ResourceQuota |
| Using system-cluster-critical for apps | Apps outrank core components and can starve the cluster | Create your own classes below 1,000,000,000 |
| No global default | Unlabelled pods get 0 and sit below batch jobs | Set one class with globalDefault: true |
| Long grace periods on batch pods | Preemption waits minutes for victims to exit | Keep batch grace periods short and make jobs restartable |
| Placeholder class far below zero | Cluster Autoscaler ignores the evicted placeholders | Use a value like -1, above the -10 cutoff |

---

## 10. Interview Questions on This Topic

Priority and preemption come up in senior Kubernetes and SRE rounds, often as a capacity question.

| Question | What a strong answer includes |
|---|---|
| What is a PriorityClass? | Cluster wide name to integer mapping; pods reference it; value lands in spec.priority |
| How does preemption work? | Pending pod, no fit, scheduler evicts lower priority pods on one node, graceful termination, nominatedNodeName |
| What does preemptionPolicy Never do? | Pod goes ahead in the queue but never evicts others |
| What is globalDefault? | Value for pods with no class; only one class may set it; existing pods unchanged |
| How do you keep headroom for spikes? | Low priority placeholder pods that real pods preempt, plus Cluster Autoscaler |

#### A weak answer and a strong one

> PriorityClass sets the priority of a pod. High priority pods are more important.

> A PriorityClass maps a name to an integer that goes into each pod's spec.priority. Higher priority pods leave the scheduling queue first, and if one cannot fit, the scheduler preempts strictly lower priority pods on one node, respecting their grace period. I used a short ladder with a global default, preemptionPolicy Never for training jobs and placeholder pods at -1, so checkout scaled in seconds during a sale.

The second answer explains the mechanism, names the knobs and ends with a measured result.

---

## 11. Try This Today

Try preemption on a free kind cluster in about 20 minutes. Use a single worker so it fills up fast.

- **Create classes:** apply the `batch-low` and `checkout-critical` classes from section 2.
- **Fill the node:** `kubectl create deployment filler --image=nginx --replicas=20`, then use `kubectl edit` to set `priorityClassName: batch-low` in its template and request `cpu: 500m` per pod so some stay Pending.
- **Add important work:** create a `checkout` Deployment with `checkout-critical` and a similar CPU request.
- **Watch it happen:** `kubectl get events --field-selector reason=Preempted -w` and see filler pods evicted.
- **Compare:** change checkout to a class with `preemptionPolicy: Never` and notice it waits instead.

---

## 12. Key Takeaways

- A PriorityClass maps a name to an integer, and pods carry that value in spec.priority.
- Higher priority pods are scheduled first and can preempt strictly lower priority pods when the cluster is full.
- preemptionPolicy Never lets a pod jump the queue without evicting anyone.
- Set one globalDefault class, keep the ladder short, and guard top classes with ResourceQuota.
- Placeholder pods at -1 give instant headroom and nudge the Cluster Autoscaler to add nodes.
- Next up is **Pod Topology Spread Constraints**, which controls how replicas spread across zones and nodes so one failure cannot take them all down.
