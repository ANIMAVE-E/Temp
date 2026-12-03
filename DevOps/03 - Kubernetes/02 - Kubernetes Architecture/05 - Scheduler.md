# Scheduler

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-scheduler

Harsh was a DevOps engineer at an edtech company in Hyderabad that ran live mock tests for engineering entrance exams. The platform ran on Amazon EKS with 12 worker nodes. Every Sunday at 10 AM around 80,000 students logged in within the same five minutes, so the team scaled the `exam-api` Deployment from 20 to 60 pods at 9:30 AM.

One Sunday, only 22 of those pods started. The other 38 sat in `Pending`. The nodes looked half idle on the CPU graphs, so nobody understood why. Students saw a spinning loader, support received 3,000 tickets in 25 minutes, and the test was pushed back by half an hour. Harsh finally ran one command, read one line of text, and realised the cluster had not been short of CPU at all. It had been short of understanding about how the scheduler decides.

![Map of this topic. At the top is a black header node, Scheduler. Below it, a dashed box holds six parts in two rows. Filter, score, bind, how one pod gets a node. Requests drive placement, not real usage. Steering pods with affinity, taints and spread. Pending pods, reading FailedScheduling. Harsh's exam day, with 38 pods stuck. Interview questions, what they really ask.](../images/kubernetes-scheduler/1796028356526-759040777.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Scheduler Actually Is

> 💡 **In one line**
> 
> The kube-scheduler is the control plane component that watches for new pods with no node assigned, picks the best node for each one, and records that choice through the API server so the kubelet on that node can start it.

The scheduler does not start containers, pull images or move running pods. It only answers one question per pod: *which node?* It writes the answer as a **binding**, which sets `spec.nodeName`. The kubelet on that node sees the change through its watch and does the rest.

On a kubeadm cluster the scheduler runs as a static pod named `kube-scheduler-<node>` in `kube-system` and serves its health and metrics on port 10259. With three control plane nodes, three schedulers run but only one is active. They elect a leader through a Lease object, and the others wait.

```bash
kubectl -n kube-system get lease kube-scheduler
```

```plaintext
NAME             HOLDER                                      AGE
kube-scheduler   cp1_6f2b3c1e-8a4d-4f0e-9b7a-2d5c1e9f0a33    41d
```

On EKS, AKS and GKE the provider runs the scheduler for you, but it behaves the same way, so everything below still applies.

---

## 2. How a Scheduling Decision Is Made

Every pod goes through the same cycle, one pod at a time.

![Scheduling cycle in two rows. First row: a new pod arrives with nodeName empty, it waits in the scheduling queue ordered by priority, then the filter step drops nodes that cannot fit it, highlighted in yellow. Second row: the score step ranks the nodes left, highlighted in yellow, the bind step writes nodeName through the API, and finally the kubelet on that node starts the containers, shown in black.](../images/kubernetes-scheduler/1796028357236-659072980.png)

*Filter removes nodes that cannot run the pod. Score picks the best of the rest.*

- **Queue:** pending pods wait here, higher priority first. Pods that failed recently wait in a backoff queue so they do not hammer the scheduler.
- **Filter:** plugins check every node and drop those that fail: not enough requested CPU or memory, a taint the pod does not tolerate, a label the pod requires, a host port already in use.
- **Score:** plugins give each remaining node a score from 0 to 100, these are weighted and added up, and the highest total wins. Ties are broken at random.
- **Bind:** the scheduler tells the API server which node it chose. The decision is now stored in etcd.

If no node passes the filter, the scheduler tries **preemption**: it looks for lower priority pods it could evict to make room. If that also fails, the pod stays Pending and the scheduler records the reason as an event.

---

## 3. The Plugins Behind Each Step

The default scheduler is built from plugins. These are the ones you will meet most often.

| Plugin | Step | What it checks |
|---|---|---|
| NodeResourcesFit | Filter and score | Pod requests fit in the node's allocatable CPU and memory |
| NodeAffinity | Filter and score | nodeSelector and node affinity rules match node labels |
| TaintToleration | Filter and score | Pod tolerates every NoSchedule taint on the node |
| PodTopologySpread | Filter and score | Pods stay spread across zones or nodes within maxSkew |
| InterPodAffinity | Filter and score | Pods land near or away from other pods by label |
| VolumeBinding | Filter | Requested volumes can be bound in that node's zone |
| ImageLocality | Score | Prefers nodes that already have the image |

#### Priority and preemption

A PriorityClass tells the scheduler which pods matter more. When the cluster is full, a pending high priority pod can evict lower priority pods to take their place.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: exam-critical
value: 100000
globalDefault: false
preemptionPolicy: PreemptLowerPriority
description: "Live exam traffic. May preempt batch jobs."
```

*Higher `value` means higher priority. Values above one billion are reserved for system classes like `system-node-critical`.*

---

## 4. Requests Drive Placement, Not Real Usage

This is the single idea that would have saved Harsh's Sunday. The scheduler never looks at live CPU graphs. It adds up the **requests** of every pod already on a node and compares them with the node's allocatable capacity.

```bash
kubectl describe node ip-10-20-41-118.ap-south-1.compute.internal | grep -A 8 'Allocated resources'
```

On one of Harsh's four exam nodes, an m6i.4xlarge with 16 vCPU and 64 GiB, the output looked like this.

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                15100m (95%)  16 (100%)
  memory             18Gi (29%)    30Gi (48%)
  ephemeral-storage  0 (0%)        0 (0%)
  hugepages-1Gi      0 (0%)        0 (0%)
  hugepages-2Mi      0 (0%)        0 (0%)
```

Requests were at 95% of CPU while real usage was under 20%. Each `exam-api` pod asked for 2 CPU but used about 300m. On paper the node was full, so the NodeResourcesFit filter rejected it.

> **Note**
> 
> Set requests close to what a pod actually uses at normal peak. Too high wastes nodes and blocks scheduling. Too low lets pods crowd a node and fight for CPU.

---

## 5. Steering Pods to the Right Nodes

Four tools control where pods may and should go.

| Tool | Set on | Hard or soft | Typical use |
|---|---|---|---|
| nodeSelector | Pod | Hard | Simple must run on label, such as pool: gpu |
| Node affinity | Pod | Required or preferred | Richer rules with In, NotIn, Exists |
| Taints and tolerations | Node and pod | Hard for NoSchedule | Keep ordinary pods off special nodes |
| Topology spread | Pod | DoNotSchedule or ScheduleAnyway | Spread replicas across zones |

Taints work the other way round from affinity. A taint on a node pushes pods away unless they carry a matching toleration. Harsh's team had tainted their three GPU nodes like this.

```bash
kubectl taint nodes gpu-node-1 nvidia.com/gpu=present:NoSchedule
```

Only pods that tolerate the taint, like this video encoding pod, can land there. The nodeSelector makes sure it actually goes to a GPU node and not just anywhere.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: video-encode
  namespace: media
spec:
  tolerations:
    - key: nvidia.com/gpu
      operator: Equal
      value: present
      effect: NoSchedule
  nodeSelector:
    pool: gpu
  containers:
    - name: encoder
      image: nvcr.io/nvidia/cuda:12.6.3-runtime-ubuntu24.04
      command: ["sleep", "3600"]
      resources:
        limits:
          nvidia.com/gpu: 1
```

---

## 6. Reading a Pending Pod

![Debug path for a Pending pod in two rows. First row: the pod stays Pending with no node assigned, you run kubectl describe pod and read the Events, and find the FailedScheduling event with reasons per node, highlighted in yellow. Second row: match each reason such as cpu, taint or affinity, then fix the pod or the nodes by changing requests, labels or tolerations, highlighted in yellow, and finally the scheduler retries and the pod gets a node, shown in black.](../images/kubernetes-scheduler/1796028357973-229995407.png)

*The scheduler always explains itself. You only have to read the event.*

```bash
kubectl -n exams describe pod exam-api-7c9d8f6b5-x2kqp | sed -n '/Events:/,$p'
```

This is the exact kind of message Harsh found that Sunday; pod names and counts will differ in your cluster.

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  2m    default-scheduler  0/12 nodes are available: 3 node(s) had untolerated taint {nvidia.com/gpu: present}, 4 Insufficient cpu, 5 node(s) didn't match Pod's node affinity/selector. preemption: 0/12 nodes are available: 4 No preemption victims found for incoming pod, 8 Preemption is not helpful for scheduling.
```

Every node is accounted for. 3 GPU nodes were tainted. 4 nodes carried the old `pool=exam` label but were full on requests. The other 5 were dropped because the Deployment still had a hard `nodeSelector` for `pool: exam`, a label someone had added to only four nodes a year earlier.

```bash
kubectl get events -A --field-selector reason=FailedScheduling
```

---

## 7. Harsh's Exam Day, Replayed Properly

The next Sunday went very differently. Here is what Harsh changed during the week.

1. **Measured real usage:** `kubectl top pods -n exams` during a load test showed about 300m CPU per pod at peak.
2. **Fixed requests:** lowered CPU requests from 2 to 500m, which leaves headroom above the measured peak.
3. **Softened placement:** replaced the hard nodeSelector with a preferred node affinity, so exam nodes are favoured but not required.
4. **Spread across zones:** added a topology spread constraint over `topology.kubernetes.io/zone`.
5. **Set priority:** gave exam pods the `exam-critical` PriorityClass so they can preempt batch jobs.
6. **Verified:** scaled to 60 replicas on Saturday and watched `kubectl get pods -o wide` place every pod in under 40 seconds.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
  namespace: exams
spec:
  replicas: 60
  selector:
    matchLabels:
      app: exam-api
  template:
    metadata:
      labels:
        app: exam-api
    spec:
      priorityClassName: exam-critical
      affinity:
        nodeAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
            - weight: 80
              preference:
                matchExpressions:
                  - key: pool
                    operator: In
                    values:
                      - exam
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: exam-api
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/exam-api:2.14.0
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*Preferred affinity, zone spread, a PriorityClass and honest requests, all in one Deployment.*

On the next mock test 90,000 students logged in and all 60 pods were Running before 9:31 AM.

> 💡 **What changed**
> 
> The cluster had the same 12 nodes. Harsh stopped reading CPU graphs to guess why pods were Pending and started reading the scheduler's own explanation. Requests, labels and taints decide placement, and the FailedScheduling event names all three.

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler places pods using requests, not live CPU or memory usage.
- Reality: it only assigns a node; the kubelet starts the containers.
- Reality: once placed, a pod is not moved by the scheduler even if a better node appears.
- Reality: preferred affinity is a hint, so pods can still land elsewhere.

**❌ Cons**

- Myth: the scheduler sends pods to whichever node is least busy right now.
- Myth: the scheduler starts pods and pulls their images.
- Myth: the scheduler keeps rebalancing pods as load changes.
- Myth: any affinity rule guarantees where a pod lands.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying huge requests from another app | Nodes look full while CPU sits idle | Measure with kubectl top and set requests near peak |
| Using hard nodeSelector for preferences | Pods stay Pending when those nodes are full | Use preferred node affinity |
| Tainting nodes without matching selectors | Tolerating pods still land on normal nodes | Pair the toleration with a nodeSelector or affinity |
| Giving every app high priority | Preemption stops meaning anything | Reserve high classes for truly critical workloads |
| Guessing why a pod is Pending | Hours lost on the wrong fix | Read the FailedScheduling event first |

---

## 10. Interview Questions on This Topic

Scheduler questions show up in nearly every Kubernetes interview, often as a Pending pod scenario.

| Question | What a strong answer includes |
|---|---|
| What does the kube-scheduler do? | Watches unassigned pods, filters and scores nodes, binds the pod; the kubelet starts it |
| Does it use real CPU usage? | No, it sums requests against allocatable capacity |
| Affinity versus taints? | Affinity attracts pods to nodes; taints repel pods unless they tolerate |
| A pod is Pending. What do you do? | kubectl describe pod, read FailedScheduling, fix requests, labels or tolerations |
| What is preemption? | Evicting lower priority pods so a higher priority pending pod can fit |

#### A weak answer and a strong one

> The scheduler puts pods on nodes that have free resources.

> The kube-scheduler watches for pods with no nodeName. It filters out nodes that cannot run the pod, using requests, taints, affinity and spread rules, scores the rest and binds the pod to the winner, and then the kubelet starts it. It uses requests, not live usage. Once our exam pods were stuck Pending; the FailedScheduling event showed a stale nodeSelector and 2 CPU requests for a pod using 300m, and fixing both got all 60 pods scheduled in under a minute.

The strong answer names the cycle, clears up the requests confusion and proves it with a real debugging story.

---

## 11. Try This Today

Use a free kind cluster with two worker nodes to see every filter in action.

- **Create it:** write a kind config with one control plane and two workers, then `kind create cluster --config kind.yaml`.
- **Force Insufficient cpu:** create a Deployment with `cpu: 50` in its requests and read the event with `kubectl describe pod`.
- **Try a taint:** `kubectl taint nodes kind-worker team=data:NoSchedule`, scale a Deployment and see every pod land on `kind-worker2`.
- **Try a selector:** add `nodeSelector: {disk: ssd}` to a pod, watch it stay Pending, then run `kubectl label nodes kind-worker2 disk=ssd` and watch it schedule.

---

## 12. Key Takeaways

- The scheduler picks a node for each unassigned pod and writes a binding; the kubelet starts the containers.
- Every decision is filter, then score, then bind, with preemption as a fallback.
- Placement uses requests against allocatable capacity, never live usage.
- nodeSelector, affinity, taints and topology spread steer pods; prefer soft rules when you can.
- The FailedScheduling event explains every Pending pod, node by node.
- Next up is **Controller Manager**, which runs the control loops that create those pods in the first place and keep the cluster matching what you asked for.
