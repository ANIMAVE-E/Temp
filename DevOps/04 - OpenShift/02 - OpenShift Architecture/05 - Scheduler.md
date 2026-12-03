# Scheduler

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-scheduler

Saanvi was a DevOps engineer at an online fashion retailer in Hyderabad. The shop ran on OpenShift on AWS with 24 worker nodes, each an m5.2xlarge with 8 vCPU and 32 GiB of memory. On the first night of the big festive sale, traffic hit four times the normal level at 8 PM. The horizontal pod autoscaler did its job and asked for 60 checkout pods instead of 20.

Only 38 of them started. The other 22 sat in *Pending* for 18 minutes, and the checkout page slowed to 9 seconds. The confusing part was the dashboard: worker memory use was only 36% across the cluster. There was plenty of free RAM, yet OpenShift insisted there was no room. The team added six more nodes at about ₹1,800 per node per day just to get through the night. The next morning Saanvi sat down to understand the component that had said no: the **scheduler**.

![Map of this topic. A black header node reads Scheduler and points to a dashed box with six parts. What it decides, one node for each pod. Why pods stay Pending, reading the events. Filter, score, bind, the scheduling cycle. Profiles and priority, spread, pack and preempt. Requests, not usage, what it really counts. Interview questions, what they really ask.](../images/openshift-scheduler/1796033139438-23645464.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Scheduler Actually Does

> 💡 **In one line**
> 
> The scheduler is the control plane component that watches for new pods with no node assigned, picks the best node for each one based on requests, rules and scores, and records that choice in the API server.

The scheduler does not start containers. It only makes a decision and writes it down by setting the pod's `spec.nodeName`. The kubelet on that node sees the assignment through the API server and starts the containers. If the scheduler cannot find any node that fits, the pod stays in the *Pending* phase and the scheduler keeps retrying.

The scheduler also decides only once. After a pod is running, the scheduler never moves it, even if a better node appears later. Moving running pods is the job of a separate tool, the Kube Descheduler Operator.

> The scheduler is a matchmaker, not a mover. It places each new pod once and then forgets about it.

---

## 2. Where the Scheduler Runs in OpenShift

In OpenShift, the scheduler is the upstream `kube-scheduler`, run as a static pod on every control plane node in the `openshift-kube-scheduler` namespace. Only one copy is active at a time. The copies use a Lease object for leader election, and the others wait to take over if the leader fails. The kube-scheduler operator manages configuration and rollouts.

```bash
oc get clusteroperator kube-scheduler
oc get pods -n openshift-kube-scheduler -l app=openshift-kube-scheduler -o custom-columns=NAME:.metadata.name,STATUS:.status.phase
oc get lease kube-scheduler -n openshift-kube-scheduler -o jsonpath='{.spec.holderIdentity}{"\n"}'
```

*The last command shows which control plane node holds the leader lease right now.*

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
kube-scheduler   4.18.21   True        False         False      58d
NAME                                                          STATUS
openshift-kube-scheduler-ip-10-0-21-140.ap-south-1.compute.internal   Running
openshift-kube-scheduler-ip-10-0-58-12.ap-south-1.compute.internal    Running
openshift-kube-scheduler-ip-10-0-93-77.ap-south-1.compute.internal    Running
ip-10-0-58-12_3f6c1d2e-8a4b-4c9e-b1d7-52e0a9f4c6b3
```

*Sample output from an OpenShift 4.18 cluster on AWS; your names and versions will differ.*

---

## 3. Filter, Score, Bind: The Scheduling Cycle

Every pod goes through the same cycle. The scheduler is built from plugins, and each step runs a set of them.

![Scheduling cycle in two rows. First row: a new pod with no nodeName yet enters the scheduling queue, which is sorted by priority, and then reaches the filter step, highlighted in yellow, where 27 nodes are checked and 9 can fit. Second row: the score step, also yellow, ranks the 9 nodes. The bind step writes nodeName to the API server. Finally the kubelet starts the pod and it is Running, shown in black.](../images/openshift-scheduler/1796033140139-635999484.png)

*Filter removes nodes that cannot run the pod. Score picks the best of the rest. Bind records the choice.*

- **Filter:** remove every node that cannot run the pod. Plugins check free requests (`NodeResourcesFit`), node selectors and affinity (`NodeAffinity`), taints (`TaintToleration`), topology spread rules, host ports, and whether the pod's volumes can attach in that zone.
- **Score:** give each remaining node points. Plugins prefer balanced CPU and memory use, nodes that already have the image, and nodes that satisfy preferred affinity rules. The highest total wins, with ties broken at random.
- **Bind:** send a Binding to the API server that sets `spec.nodeName`. From here the kubelet takes over.

If no node passes the filter, the scheduler tries **preemption**: if the pod has a higher priority than some running pods, it can evict them to make room. If that does not help either, the pod stays Pending and a *FailedScheduling* event explains why.

---

## 4. The Scheduler Counts Requests, Not Usage

This is the single most important fact about the scheduler, and it explains Saanvi's sale night. When the scheduler checks whether a pod fits, it adds up the **resource requests** of all pods already on the node and compares them to the node's *allocatable* capacity. Actual CPU and memory use does not matter at all.

```bash
oc adm top nodes | head -3
oc describe node ip-10-0-77-36.ap-south-1.compute.internal | grep -A 6 'Allocated resources'
```

*`oc adm top` shows real usage. The Allocated resources section of `oc describe node` shows what has been requested.*

```plaintext
NAME                                         CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-21-51.ap-south-1.compute.internal   2104m        28%    10871Mi         36%
ip-10-0-77-36.ap-south-1.compute.internal   1987m        26%    11204Mi         37%
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests        Limits
  --------           --------        ------
  cpu                6910m (92%)     11 (146%)
  memory             28934Mi (95%)   30Gi (101%)
```

*Sample output from Saanvi's cluster during the sale. Memory is 37% used but 95% requested.*

The checkout pods each requested 4 GiB of memory, a number copied from an old Java service. Each pod really used about 900 MiB. So every node was "full" on paper while two thirds of its memory sat idle. The scheduler was doing exactly what it was told.

> 💡 **Requests are a promise**
> 
> A request tells the scheduler to reserve that much for the pod, whether it uses it or not. Set requests close to real steady usage, measured from metrics, and use limits to cap spikes. Requests that are too high waste money; requests that are too low cause noisy neighbours and OOM kills.

---

## 5. Reading Why a Pod Is Pending

The scheduler always explains itself in an event. Saanvi now keeps this small script handy.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: why-pending.sh <namespace>}"

oc get pods -n "$ns" --field-selector=status.phase=Pending -o name
oc get events -n "$ns" --field-selector reason=FailedScheduling \
  --sort-by=.lastTimestamp -o custom-columns=POD:.involvedObject.name,MESSAGE:.message \
  | tail -3
```

*Lists Pending pods, then the latest FailedScheduling messages for the namespace.*

```plaintext
pod/checkout-6f8d9c7b5-2xkqm
pod/checkout-6f8d9c7b5-7hfwz
POD                        MESSAGE
checkout-6f8d9c7b5-2xkqm   0/27 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 24 Insufficient memory. preemption: 0/27 nodes are available: 3 Preemption is not helpful for scheduling, 24 No preemption victims found for incoming pod.
checkout-6f8d9c7b5-7hfwz   0/27 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 24 Insufficient memory. preemption: 0/27 nodes are available: 3 Preemption is not helpful for scheduling, 24 No preemption victims found for incoming pod.
```

*Sample output; the wording of these messages can change slightly between versions.*

Read the message as a tally. 27 nodes were checked. The 3 control plane nodes were rejected because of their taint, which is normal. The other 24 were rejected for memory. Most Pending pods fall into one of three buckets.

![Decision diagram for a Pending pod, highlighted in yellow: read the FailedScheduling event. Three possible causes branch out. Insufficient cpu or memory: fix requests or add nodes. Untolerated taint: fix selectors or tolerations. Volume node affinity conflict: the disk is in another zone. All three lead to the pod being scheduled within seconds, shown in black.](../images/openshift-scheduler/1796033140877-51810462.png)

*The FailedScheduling event tells you which filter rejected the nodes.*

| Message contains | What it means | Usual fix |
|---|---|---|
| Insufficient cpu or Insufficient memory | Requests do not fit any node | Right size requests, add nodes, or enable the cluster autoscaler |
| untolerated taint | Nodes are tainted and the pod has no toleration | Add a toleration only if the pod belongs there |
| didn't match Pod's node affinity/selector | No node has the required labels | Fix the label on nodes or the selector on the pod |
| volume node affinity conflict | The persistent volume lives in a different zone | Use a WaitForFirstConsumer storage class |
| didn't match pod topology spread constraints | Placing it would break the spread rule | Add nodes in the short zone or relax maxSkew |

---

## 6. Profiles, Priority and Spreading

OpenShift exposes scheduler settings through one cluster wide object named `scheduler/cluster`. You do not edit the scheduler pods directly.

```yaml
apiVersion: config.openshift.io/v1
kind: Scheduler
metadata:
  name: cluster
spec:
  mastersSchedulable: false
  profile: LowNodeUtilization
```

*Change it with `oc edit scheduler cluster`. The operator rolls out new scheduler pods one node at a time.*

- **LowNodeUtilization:** the default. Spreads pods across nodes so each node stays lightly used.
- **HighNodeUtilization:** packs pods onto as few nodes as possible, useful with the cluster autoscaler to save money.
- **NoScoring:** skips the score step for the fastest decisions, at the cost of placement quality.
- **mastersSchedulable:** keep it `false` on normal clusters so apps never compete with etcd and the API server. Three node compact clusters set it to true.

For a critical service, Saanvi now combines right sized requests, a priority class and a zone spread rule in the Deployment itself.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: shop-critical
value: 100000
globalDefault: false
description: "Checkout and payment pods during sales"
---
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
      priorityClassName: shop-critical
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: checkout
      containers:
        - name: checkout
          image: image-registry.openshift-image-registry.svc:5000/shop/checkout:2.14.0
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1536Mi
```

*Higher priority pods are queued first and may preempt lower priority ones. The spread rule keeps zones within one pod of each other.*

> **Note**
> 
> Priority is powerful. If every team marks its pods as critical, preemption starts evicting the wrong workloads. Keep high priority classes for a short, agreed list of services.

---

## 7. Saanvi's Sale Night, Fixed Properly

Here is what Saanvi changed before the next sale weekend, and what happened.

1. **Measure real usage:** a week of metrics showed checkout using 700 to 950 MiB of memory and about 300m of CPU per pod at peak.
2. **Right size requests:** requests went from 4Gi and 2 CPU to 1Gi and 500m, with a 1536Mi memory limit.
3. **Check the effect:** `oc describe node` showed memory requests drop from 95% to about 48% on most workers.
4. **Protect checkout:** the `shop-critical` priority class lets checkout preempt batch reports if room runs out.
5. **Spread across zones:** the topology spread rule keeps checkout balanced across the three availability zones.
6. **Load test:** scaling from 20 to 80 checkout pods took 40 seconds with zero Pending pods.

On the next sale night the autoscaler went to 72 pods, every one scheduled within seconds, and checkout stayed under 1.2 seconds. The six extra nodes were never needed, which saved about ₹10,800 a day during the sale, and the team later removed four regular workers as well.

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler compares requests with allocatable capacity; live usage is ignored.
- Reality: the scheduler places each pod once and never moves running pods.
- Reality: only one scheduler instance is active; the others wait as standby.
- Reality: a Pending pod always has a FailedScheduling event that says why.

**❌ Cons**

- Myth: if nodes show low memory usage, pods will always fit.
- Myth: the scheduler keeps rebalancing pods as load changes.
- Myth: three scheduler pods split the work between them.
- Myth: a Pending pod is a mystery you fix by restarting things.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying huge requests from another service | Nodes look full while RAM sits idle | Set requests from measured usage |
| Leaving requests empty | Pods get BestEffort and are evicted first under pressure | Always set CPU and memory requests |
| Making control plane nodes schedulable | Apps compete with etcd and the API server | Keep mastersSchedulable false on normal clusters |
| Adding tolerations to silence errors | Pods land on nodes meant for other work | Fix the real selector or capacity problem |
| Marking every workload as high priority | Preemption evicts the wrong pods | Reserve high priority for a short agreed list |

---

## 10. Interview Questions on This Topic

Scheduler questions are common in OpenShift and Kubernetes interviews, usually as a troubleshooting scenario about a Pending pod.

| Question | What a strong answer includes |
|---|---|
| What does the scheduler do? | Assigns a node to each unscheduled pod by setting nodeName; the kubelet runs it |
| Explain the scheduling cycle. | Queue by priority, filter feasible nodes, score them, bind the winner |
| Requests or usage, which does it use? | Requests against allocatable; actual usage is ignored |
| A pod is Pending. What do you do? | Read the FailedScheduling event, then fix requests, taints, selectors or zones |
| Does the scheduler move running pods? | No; that is the descheduler's job |
| How do you change scheduling behaviour in OpenShift? | scheduler/cluster profile, priority classes, affinity and spread rules |

#### A weak answer and a strong one

> The scheduler puts pods on nodes that have enough free resources.

> The kube-scheduler watches for pods without a nodeName, filters out nodes that cannot fit the pod's requests, taints or affinity rules, scores the rest and binds the best one. It counts requests, not live usage. In OpenShift it runs on the control plane with one active leader and is tuned through the scheduler/cluster profile. During a sale we had 22 Pending pods with nodes 36% used; requests were 4Gi for an app using 900Mi, and right sizing fixed it.

The strong answer walks the cycle, makes the requests point clearly and backs it with real numbers from an incident.

---

## 11. Try This Today

You can see the scheduler at work for free in about 30 minutes on OpenShift Local or the Developer Sandbox.

- **Create a pod that cannot fit:** deploy a pod that requests `memory: 100Gi` and watch it stay Pending.
- **Read the reason:** run `oc describe pod` and find the FailedScheduling event with *Insufficient memory*.
- **Fix it:** lower the request to `256Mi`, apply again and watch it get a node within seconds.
- **Try a selector:** add `nodeSelector: {disktype: ssd}` and read the new event about node affinity or selector.
- **Look at capacity:** on OpenShift Local as kubeadmin, compare `oc adm top nodes` with the Allocated resources section of `oc describe node`.

---

## 12. Key Takeaways

- The scheduler picks a node for each new pod and writes it as spec.nodeName; the kubelet does the rest.
- Every pod goes through filter, score and bind, with preemption as a last resort for higher priority pods.
- The scheduler counts requests against allocatable capacity, never live usage.
- A Pending pod always has a FailedScheduling event; read it before changing anything.
- In OpenShift, tune behaviour with the scheduler/cluster profile, priority classes and topology spread rules.
- Next up is **Controller Manager**, which explains the controllers that keep comparing what you asked for with what is running and fix the difference.
