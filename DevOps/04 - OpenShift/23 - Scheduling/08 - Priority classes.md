# Priority classes

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-priority-classes

Saanvi was an SRE at an online grocery company in Gurugram, running everything on an OpenShift 4.16 cluster with 12 worker nodes. On the first evening of the big festive sale, at 7:45 PM, a CronJob started 60 reconciliation pods that compared the day's orders with payment gateway reports. Each pod asked for 1 CPU and they quietly filled almost every spare core on the cluster.

At 8:00 PM the sale went live. Traffic tripled and the HorizontalPodAutoscaler tried to take `checkout-api` from 20 to 50 replicas. Only 28 started. The other 22 sat in Pending for 9 minutes while the cluster autoscaler brought up new machines. Checkout errors touched 6% and the business team later estimated about ₹14 lakh of abandoned carts. The reconciliation report, which nobody would read until morning, finished right on time. The cluster had no idea that checkout mattered more than a report. This lesson is about how you tell it, with **priority classes**.

![Map of this topic. A black header node labelled Priority classes points to six parts. What priority means, a number on every pod. Preemption, evicting lower pods for room. Built in classes, system and openshift critical. Sale night fix, Saanvi's pending checkout pods. Your own classes, value, default and policy. And interview questions, what they really ask.](../images/openshift-priority-classes/1796032329589-286511897.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Priority Class Actually Is

> 💡 **In one line**
> 
> A priority class is a cluster wide object that maps a name to an integer value, and every pod that names it gets that value as its priority, which decides scheduling order and which pods can be evicted to make room.

Without priority classes every pod has priority 0, so the scheduler treats a payment pod and a log cleanup pod the same way. With them, a higher number means two things. The pod is taken from the scheduling queue earlier, and if no node has room, the scheduler may **preempt**, which means evict lower priority pods to free space.

A `PriorityClass` is not namespaced. You create it once for the whole cluster, and any team can reference it by name with `priorityClassName` in a pod spec. When the pod is admitted, its numeric priority is copied into `spec.priority`.

> Requests and limits tell the cluster how big a pod is. Priority tells it how much the pod matters.

---

## 2. The Classes OpenShift Already Has

Every OpenShift cluster ships with three priority classes. Run this on any cluster:

```bash
oc get priorityclasses
```

On an OpenShift 4.16 cluster the output looks like this, before you add your own:

```plaintext
NAME                      VALUE        GLOBAL-DEFAULT   AGE
openshift-user-critical   1000000000   false            214d
system-cluster-critical   2000000000   false            214d
system-node-critical      2000001000   false            214d
```

![Priority ladder from top to bottom. system-node-critical with value 2000001000, used by node agents, shown in black at the top. system-cluster-critical with value 2000000000, for core platform pods. openshift-user-critical with value 1000000000, used by Prometheus pods. Your own classes, for example 100000 and 1000, highlighted in yellow. At the bottom in grey, pods with no class at all, which get priority 0 by default.](../images/openshift-priority-classes/1796032331030-168904537.png)

*Higher numbers win. Your own classes must stay at or below one billion.*

| Class | Value | Who uses it |
|---|---|---|
| system-node-critical | 2000001000 | Pods that must stay on every node, such as networking and DNS daemons |
| system-cluster-critical | 2000000000 | Core control plane and platform pods |
| openshift-user-critical | 1000000000 | Important platform pods with unpredictable usage, such as Prometheus in openshift-monitoring and openshift-user-workload-monitoring |
| Your classes | Up to 1000000000 | Application tiers you define, like checkout or batch |
| No class | 0 | Every pod that names no class when no global default exists |

Leave the system classes to the platform. If application pods use them, a busy app can push out the very components that keep the cluster alive.

---

## 3. Creating Your Own Priority Classes

Saanvi's team settled on two tiers to start with: one for customer facing checkout pods and one for batch work that can wait.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: checkout-critical
value: 100000
globalDefault: false
preemptionPolicy: PreemptLowerPriority
description: "Customer facing checkout and payment pods"
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: batch-low
value: 1000
globalDefault: false
description: "Reports and reconciliation jobs that can wait"
```

*Two classes in one file. Apply it with oc apply -f priority-classes.yaml as a cluster admin.*

- **value:** the priority number. Higher wins. User defined classes can go up to 1,000,000,000; anything above is reserved for system classes.
- **globalDefault:** if true, pods with no `priorityClassName` get this value. Only one class in the cluster can have it set.
- **preemptionPolicy:** `PreemptLowerPriority` is the default. `Never` keeps the queue advantage but never evicts anyone.
- **description:** free text. Write who should use the class, because developers will read it with `oc describe priorityclass`.

You can also create a class with one command, which is handy in a lab:

```bash
oc create priorityclass batch-low --value=1000 --description="Reports and reconciliation jobs that can wait"
```

---

## 4. Using a Class in a Workload

A workload opts in with a single field in the pod template.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: payments
spec:
  replicas: 20
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      priorityClassName: checkout-critical
      containers:
        - name: api
          image: quay.io/acme/checkout-api:5.2.0
          resources:
            requests:
              cpu: "1"
              memory: 1Gi
            limits:
              memory: 1Gi
```

*priorityClassName sits next to containers in the pod spec, not in the Deployment spec.*

After the rollout, check what the admission step actually stored on the pods:

```bash
oc get pods -n payments -o custom-columns=NAME:.metadata.name,PRIORITY:.spec.priority,CLASS:.spec.priorityClassName | head -4
```

```plaintext
NAME                            PRIORITY   CLASS
checkout-api-6f8d9c7b54-2xkqm   100000     checkout-critical
checkout-api-6f8d9c7b54-8hd4r   100000     checkout-critical
checkout-api-6f8d9c7b54-q9wlz   100000     checkout-critical
```

> **Note**
> 
> The number is copied into the pod when it is created. The API does not let you edit the value of an existing class, so to change it you delete and recreate the class. Running pods keep their old number until they are recreated.

---

## 5. How Preemption Works

When a pod with priority cannot fit anywhere, the scheduler does not give up straight away. It runs a preemption step.

![Preemption flow in two rows. Top row from left to right: a high priority pod is Pending because no node fits, highlighted in yellow. The scheduler searches for which lower priority pods to remove. Victims are chosen, lowest priority first. Bottom row: the victims terminate with a graceful shutdown and the node is nominated for the waiting pod, shown in grey. Finally, in black, the pod is scheduled on the freed node.](../images/openshift-priority-classes/1796032330344-568925819.png)

*Preemption picks a node where evicting the fewest, lowest priority pods makes enough room.*

1. The scheduler looks at each node and asks: if I removed pods with lower priority than this one, would it fit?
2. It prefers the node where the victims have the lowest priority and where fewer PodDisruptionBudgets are broken.
3. It writes the chosen node into the pending pod's `status.nominatedNodeName`.
4. The victims get their normal graceful termination period, 30 seconds by default, to shut down.
5. Once the space is free, the pending pod is scheduled on that node.

Before Saanvi had priority classes, the Pending checkout pods showed this, because all pods had the same priority and nothing could be preempted:

```plaintext
Warning  FailedScheduling  default-scheduler  0/15 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 12 Insufficient cpu. preemption: 0/15 nodes are available: 12 No preemption victims found for incoming pod, 3 Preemption is not helpful for scheduling.
```

With the classes in place, the victims show a `Preempted` event instead. The exact wording differs a little between versions:

```bash
oc get events -n reports --field-selector reason=Preempted
```

```plaintext
LAST SEEN   TYPE     REASON      OBJECT                           MESSAGE
2m11s       Normal   Preempted   pod/recon-28817460-7xk2p         Preempted by payments/checkout-api-6f8d9c7b54-q9wlz on node ip-10-0-58-12.ap-south-1.compute.internal
```

---

## 6. Non Preempting Classes and Other Effects

Sometimes you want a pod to go first in the queue but you do not want it to kill anything. A data science team training a model is a good example. Their pods should start before ordinary batch jobs when space frees up, but evicting a running job to start a training run would waste hours of work.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: ml-training-nonpreempting
value: 50000
preemptionPolicy: Never
description: "Jumps the queue but never evicts other pods"
```

> 💡 **Priority does more than preemption**
> 
> Priority also decides the order of the scheduling queue, and when a node runs short of memory or disk, the kubelet considers priority while choosing which pods to evict. Pods using more than they requested go first, and among them lower priority pods go before higher ones.

| Situation | Without priority classes | With priority classes |
|---|---|---|
| Many pods waiting to schedule | Roughly first come, first served | Higher priority pods are tried first |
| Cluster full, critical pod pending | Waits for autoscaler or manual cleanup | Lower priority pods are preempted |
| Node under memory pressure | Eviction by usage over requests only | Usage over requests, then priority |
| Class with preemptionPolicy Never | Not applicable | Queue advantage, no evictions |

---

## 7. Saanvi's Fix, Done Properly

Priority is power, so Saanvi also limited who could use the top class. A `ResourceQuota` with a scope selector caps how many checkout-critical pods each namespace may run. Namespaces without such a quota can still use the class, so a cluster admin can add a matching quota with zero pods to every other namespace.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: critical-pods
  namespace: payments
spec:
  hard:
    pods: "80"
    requests.cpu: "80"
  scopeSelector:
    matchExpressions:
      - operator: In
        scopeName: PriorityClass
        values:
          - checkout-critical
```

*Only pods using checkout-critical count against this quota, so payments can never run more than 80 of them.*

The full rollout took one afternoon:

1. **Agree the tiers:** checkout and payment at 100000, everything else at 0, batch and reports at 1000 or lower.
2. **Create the classes:** apply the PriorityClass file as a cluster admin.
3. **Fence the top class:** add the scoped ResourceQuota in payments and a zero quota for the class in other namespaces.
4. **Label the workloads:** add `priorityClassName` to checkout-api and to the reconciliation CronJob's job template.
5. **Test it:** in staging, fill the cluster with batch pods, scale checkout up and watch for Preempted events.
6. **Watch the batch side:** make sure reconciliation jobs have a `backoffLimit` so preempted pods are retried later.

On the next sale evening, checkout scaled from 20 to 55 replicas in under a minute. Nineteen reconciliation pods were preempted, retried after the peak and the report still landed before 6 AM. Checkout errors stayed under 0.2%.

---

## 8. Common Myths

**✅ Pros**

- Reality: priority only matters when resources are short; on a quiet cluster it changes nothing visible.
- Reality: preemption respects PodDisruptionBudgets only on a best effort basis, so it can still break one.
- Reality: PriorityClass is cluster scoped and shared by every namespace.
- Reality: preemptionPolicy Never keeps the queue advantage without evicting anyone.

**❌ Cons**

- Myth: a higher priority makes a pod run faster.
- Myth: preemption never touches pods protected by a PodDisruptionBudget.
- Myth: each project needs its own copy of the priority class.
- Myth: a pod either preempts others or has no priority benefit at all.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using system-cluster-critical for apps | App pods can push out platform components | Create your own classes below one billion |
| Setting globalDefault on a high class | Every new pod becomes high priority, so priority means nothing | Make the default low or leave it unset |
| Too many tiers | Nobody remembers which to use and preemption becomes hard to predict | Start with two or three classes |
| No retries on low priority jobs | Preempted batch work simply fails | Set backoffLimit and make jobs safe to rerun |
| No quota on the top class | Any team can mark everything critical | Use a ResourceQuota with a PriorityClass scope |

---

## 10. Interview Questions on This Topic

Expect these in OpenShift and Kubernetes administrator interviews, often wrapped in an outage story.

| Question | What a strong answer includes |
|---|---|
| What is a PriorityClass? | Cluster scoped name to value mapping, priorityClassName in the pod, spec.priority set at admission |
| What is preemption? | Evicting lower priority pods so a pending higher priority pod fits, nominatedNodeName, graceful termination |
| What does preemptionPolicy Never do? | Queue ordering benefit without evicting other pods |
| What happens to pods with no class? | Priority 0, or the globalDefault value if one class sets it |
| How do you stop teams abusing high priority? | ResourceQuota with scopeSelector on PriorityClass, few clear tiers |

#### A weak answer and a strong one

> Priority classes give some pods higher priority so they are more important.

> A PriorityClass maps a name to a number, and pods reference it with priorityClassName. Higher priority pods are scheduled first, and if the cluster is full the scheduler preempts lower priority pods, which get a graceful shutdown. I keep apps below the system classes, use preemptionPolicy Never for queue jumpers that must not evict, and cap the top tier with a scoped ResourceQuota. On a sale night it let our checkout pods take capacity from batch jobs in seconds instead of waiting for new nodes.

The strong answer covers scheduling order, preemption, the guard rails and a real result.

---

## 11. Try This Today

Use Red Hat OpenShift Local on your laptop, free with a Red Hat developer account. It has one node, which makes preemption easy to see.

- **Create two classes:** `oc create priorityclass lab-low --value=10` and `oc create priorityclass lab-high --value=1000`.
- **Fill the node:** create a Deployment with `priorityClassName: lab-low` and a large CPU request, then scale it until some pods go Pending.
- **Bring in a high pod:** create one pod with `priorityClassName: lab-high` and the same CPU request.
- **Watch:** `oc get events --field-selector reason=Preempted` and check `.status.nominatedNodeName` on the high pod.
- **Clean up:** delete the lab Deployment, the pod and both classes with `oc delete priorityclass lab-low lab-high`.

---

## 12. Key Takeaways

- A PriorityClass is a cluster wide name to number mapping, used through priorityClassName in the pod spec.
- Higher priority pods are scheduled first and can preempt lower priority pods when the cluster is full.
- OpenShift ships system-node-critical, system-cluster-critical and openshift-user-critical; keep apps below them.
- preemptionPolicy Never gives queue priority without evicting anyone.
- Guard the top tier with a scoped ResourceQuota and keep low priority jobs safe to retry.
- Next up is **Pod topology spread**, which spreads replicas across zones and nodes so one failure cannot take them all down.
