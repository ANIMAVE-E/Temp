# Pending Pods

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pending-pods

Saanvi was the only DevOps engineer on the exams team of an edtech company in Bengaluru. On board results day, about 3.5 lakh students were expected to hit the `results-api` at exactly 10 AM. The HPA did its job and asked for 60 pods. Only 38 started. The other 22 sat in `Pending` for 25 minutes while the running pods returned timeouts, and the company's social media team watched angry posts pile up.

The Grafana dashboard made it more confusing. The six worker nodes showed only 30% CPU usage. "There is plenty of room, so why is Kubernetes not starting the pods?" asked the engineering manager on the bridge call. Someone restarted the scheduler pod, which changed nothing. Saanvi opened one Pending pod, read a single line in its events, and the real answer was right there. This lesson teaches how to read that line and act on it.

![Map of this topic. A black header node reads Pending Pods and points to a dashed box with six parts. What Pending means, accepted but no node. Reading FailedScheduling, the event decoded. The usual causes, resources, taints and volumes. Requests vs usage, why 30% CPU can still be full. Autoscaler and volumes, about Saanvi's results day. And interview questions, what they really ask.](../images/kubernetes-pending-pods/1796029630550-623431412.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pending Pod Really Is

> 💡 **In one line**
> 
> A Pending pod has been accepted by the API server and stored, but it is not running yet; in most cases the scheduler could not find any node that meets all of its requirements, and it tells you exactly why in a FailedScheduling event.

`Pending` is a pod *phase*. Strictly, a pod stays in this phase until all its containers are created, so image pulls and volume mounts also happen while the phase is Pending. In `kubectl get pods` those later stages show up as `ContainerCreating` or `Init:0/1`. When the STATUS column says plain `Pending`, the pod almost always has no node at all.

```bash
kubectl get pods -A --field-selector=status.phase=Pending
kubectl get pod results-api-6b8f9d7c4-qz5lm -n exams -o jsonpath='{.spec.nodeName}'
```

*The first command lists every Pending pod in the cluster. An empty result from the second one confirms the pod was never scheduled.*

The scheduler is not broken when this happens. It is doing its job: refusing to place a pod on a node where it would not fit or is not allowed. Restarting the scheduler, as the team tried, does not create room.

---

## 2. Reading the FailedScheduling Event

Everything starts with `kubectl describe pod`. On Saanvi's EKS cluster in Mumbai the events looked like this; node counts in your cluster will differ.

```bash
kubectl describe pod results-api-6b8f9d7c4-qz5lm -n exams | sed -n '/^Events:/,$p'
```

```plaintext
Events:
  Type     Reason             Age   From                Message
  ----     ------             ----  ----                -------
  Warning  FailedScheduling   4m    default-scheduler   0/8 nodes are available: 2 node(s) had untolerated taint {dedicated: monitoring}, 6 Insufficient cpu. preemption: 0/8 nodes are available: 2 Preemption is not helpful for scheduling, 6 No preemption victims found for incoming pod.
  Normal   NotTriggerScaleUp  3m    cluster-autoscaler  pod didn't trigger scale-up: 1 max node group size reached
```

Read it like a report card for every node:

- **0/8 nodes are available:** the scheduler checked 8 nodes and none passed.
- **2 node(s) had untolerated taint:** two monitoring nodes are reserved, and this pod has no matching toleration. That is correct behaviour.
- **6 Insufficient cpu:** the six worker nodes do not have enough *unrequested* CPU left for this pod's request.
- **preemption:** the scheduler also checked whether evicting lower priority pods would help. It would not.
- **NotTriggerScaleUp:** the Cluster Autoscaler wanted to add nodes, but the node group was already at its maximum size.

> **Note**
> 
> If a Pending pod has no events at all, check `spec.schedulerName`. A typo or a custom scheduler that is not running means no scheduler ever looks at the pod.

---

## 3. Requests, Not Usage, Decide Scheduling

This was the root of the confusion on the bridge call. The scheduler never looks at live CPU usage. It adds up the **requests** of every pod on a node and compares that with the node's **allocatable** capacity.

```bash
kubectl top node ip-10-0-2-41.ap-south-1.compute.internal
kubectl describe node ip-10-0-2-41.ap-south-1.compute.internal | sed -n '/Allocated resources/,/Events/p'
```

*`kubectl top` needs metrics-server and shows real usage. The describe section shows what is reserved by requests.*

```plaintext
NAME                                       CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)
ip-10-0-2-41.ap-south-1.compute.internal   1214m        30%      4870Mi          32%

Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                3720m (94%)   6 (153%)
  memory             5248Mi (34%)  9Gi (60%)
  ephemeral-storage  0 (0%)        0 (0%)
  hugepages-1Gi      0 (0%)        0 (0%)
  hugepages-2Mi      0 (0%)        0 (0%)
Events:              <none>
```

The node was using 30% of its CPU but 94% was already *promised*. Each `results-api` pod requested `cpu: 2`, copied from an old template, while its real peak usage was about 380m. A new pod needing 2 full cores could not fit anywhere.

> 💡 **Usage vs requests**
> 
> Dashboards show usage. The scheduler sees requests. A cluster can look idle on Grafana and still be completely full for the scheduler, and the reverse is also true.

---

## 4. The Usual Causes and Their Messages

![Decision flow. A black node says the pod is Pending with no nodeName yet. It leads to a yellow node: read the event with kubectl describe pod. Three arrows lead from it to three options side by side. Insufficient cpu, fix requests or capacity. Taint or affinity, fix tolerations and labels. Volume conflict, fix the PVC, zone or storage class.](../images/kubernetes-pending-pods/1796029632777-322398040.png)

*Almost every Pending pod falls into one of three groups, and the event message tells you which.*

| Event message contains | What it means | Typical fix |
|---|---|---|
| Insufficient cpu / Insufficient memory | Requests do not fit in any node's free allocatable | Right size requests or add nodes |
| had untolerated taint | Node is reserved and pod lacks a toleration | Add a toleration only if the pod belongs there |
| didn't match Pod's node affinity/selector | nodeSelector or affinity labels match no node | Fix the label or the selector |
| didn't match pod anti-affinity rules | Required anti-affinity leaves no valid node | Use preferred rules or add nodes |
| didn't match pod topology spread constraints | Spreading rule cannot be met with current nodes | Relax maxSkew or use ScheduleAnyway |
| had volume node affinity conflict | The PV lives in a zone with no usable node | Use WaitForFirstConsumer, nodes in that zone |
| unbound immediate PersistentVolumeClaims | PVC is not bound to any volume | Check the StorageClass and CSI driver |
| Too many pods | Node hit its max pods limit | Bigger nodes or more nodes |

Two cases look similar but are different. If a ResourceQuota is exceeded, the pod is never created at all; the error shows on the ReplicaSet, not as a Pending pod. And a pod with `schedulingGates` shows the status `SchedulingGated` until a controller removes the gate.

---

## 5. Quick Commands for Each Cause

```bash
kubectl get events -A --field-selector reason=FailedScheduling --sort-by=.lastTimestamp | tail -5
kubectl get nodes -o custom-columns=NAME:.metadata.name,TAINTS:.spec.taints[*].key,ZONE:.metadata.labels.topology\.kubernetes\.io/zone
kubectl get pvc -n exams
kubectl get pod results-api-6b8f9d7c4-qz5lm -n exams -o jsonpath='{.spec.containers[*].resources.requests}'
```

*Recent scheduling failures, node taints and zones, PVC status, and the requests of the stuck pod.*

```plaintext
NAME                                        TAINTS      ZONE
ip-10-0-1-12.ap-south-1.compute.internal    dedicated   ap-south-1a
ip-10-0-1-87.ap-south-1.compute.internal    dedicated   ap-south-1a
ip-10-0-2-41.ap-south-1.compute.internal    <none>      ap-south-1b
ip-10-0-2-63.ap-south-1.compute.internal    <none>      ap-south-1b
ip-10-0-3-19.ap-south-1.compute.internal    <none>      ap-south-1c
ip-10-0-3-55.ap-south-1.compute.internal    <none>      ap-south-1c
```

This trimmed view shows six of the eight nodes. It already answers two questions: which nodes are reserved, and which zones have normal workers.

---

## 6. How the Cluster Autoscaler Fits In

![Two rows. First row, left to right: a pod is unschedulable with a FailedScheduling event, the Cluster Autoscaler, shown in yellow, simulates whether a new node would fit it, and the node group grows with desired size going from 6 to 8. Second row: the new node becomes Ready and joins the cluster, then the scheduler binds the pod and it gets a nodeName, shown in black.](../images/kubernetes-pending-pods/1796029638020-213798282.png)

*Pending pods are the signal that makes a cluster grow. The scheduler still does the final placement.*

Cluster Autoscaler, and Karpenter on many EKS clusters, watch for unschedulable pods. They simulate whether a new node would fit them and then grow a node group or launch an instance. Three things can stop this:

- **Max size reached:** the node group's maximum is too low, which was Saanvi's case with a maximum of 6 workers.
- **No group would help:** for example, the pod requests more CPU than any instance type in the group has.
- **Constraints no new node meets:** a node selector or a volume zone that the group cannot satisfy.

---

## 7. Saanvi's Results Day, Fixed Properly

1. **Measure real usage:** two weeks of metrics showed peak CPU of about 380m per pod.
2. **Right size requests:** `cpu: 2` became `cpu: 500m`, so four times as many pods fit on each node.
3. **Raise the ceiling:** the worker node group maximum went from 6 to 20 so the autoscaler could grow on big days.
4. **Fix the storage class:** a PDF worker with an EBS volume had also been stuck with a volume node affinity conflict, so its StorageClass moved to `WaitForFirstConsumer`.
5. **Rehearse:** a load test at 9 AM the day before the next result announcement.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-wait
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 20
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      containers:
        - name: results-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:3.8.0
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*WaitForFirstConsumer creates the EBS volume in the zone where the pod is scheduled, so the volume and node always match.*

On the next results day, the HPA asked for 60 pods and all 60 were Running within 90 seconds. Because requests were smaller, the cluster needed only two extra nodes instead of ten, which also cut the day's EC2 bill by roughly ₹6,000.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: the scheduler compares requests with allocatable capacity, not live usage.
- Reality: a Pending pod with a FailedScheduling event means the scheduler is working.
- Reality: the event lists every node and the reason it was rejected.
- Reality: a taint blocking a pod is often the correct, intended behaviour.

**❌ Cons**

- Myth: low CPU on the dashboard means a pod will surely fit.
- Myth: restarting the scheduler fixes Pending pods.
- Myth: you have to guess why a pod is not scheduled.
- Myth: you should add tolerations until the pod schedules.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying huge requests between services | Nodes fill up while mostly idle | Set requests from measured usage |
| Low max size on node groups | Autoscaler cannot grow on peak days | Size the max for your worst day |
| Immediate binding for EBS volumes | Volume lands in a zone with no node | Use WaitForFirstConsumer |
| Required anti-affinity everywhere | Replicas beyond node count stay Pending | Prefer anti-affinity or topology spread |
| Skipping describe and going to logs | No logs exist for a pod never started | Read the events first |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A pod is Pending, what do you do first? | kubectl describe pod, read the FailedScheduling message node by node |
| Node shows 30% CPU but pods do not fit, why? | Scheduling uses requests vs allocatable, not usage |
| Pending vs ContainerCreating? | No node yet vs node chosen and sandbox or image in progress |
| What is a volume node affinity conflict? | PV in a zone with no usable node, fix with WaitForFirstConsumer |
| Why did the autoscaler not add nodes? | Max size, no fitting instance type, or constraints new nodes cannot meet |

#### A weak answer and a strong one

> I would check the logs of the pod and restart it, or add more nodes to the cluster.

> A Pending pod usually has no node, so there are no logs yet. I run kubectl describe pod and read the FailedScheduling event, which lists each node and why it failed, like Insufficient cpu or an untolerated taint. For resources I compare requests with allocatable using describe node, because usage does not matter to the scheduler. On a results day I fixed 22 Pending pods by cutting requests from 2 CPUs to 500m and raising the node group maximum.

The strong answer explains why logs are useless here, uses the event as evidence and shows the requests versus usage insight that interviewers look for.

---

## 10. Try This Today

Create and fix three kinds of Pending pods on a free local cluster in about 30 minutes.

- **Create a cluster:** `kind create cluster --name pending`.
- **Too big:** run `kubectl run big --image=nginx:1.27 --overrides='{"spec":{"containers":[{"name":"big","image":"nginx:1.27","resources":{"requests":{"cpu":"64"}}}]}}'` and read the Insufficient cpu event.
- **Taint:** run `kubectl taint nodes pending-control-plane demo=yes:NoSchedule`, create any pod and read the untolerated taint message, then remove it with `kubectl taint nodes pending-control-plane demo=yes:NoSchedule-`.
- **Selector:** create a pod with `nodeSelector: {disk: ssd}`, see it stay Pending, then run `kubectl label node pending-control-plane disk=ssd` and watch it schedule.
- **Compare:** run `kubectl describe node pending-control-plane` and find the Allocated resources section.

---

## 11. Key Takeaways

- A pod shown as Pending in kubectl usually has no node; read its FailedScheduling event before anything else.
- The event message lists every node and why it was rejected, so there is no need to guess.
- The scheduler uses requests against allocatable capacity, never live usage.
- Taints, affinity, topology spread and volume zones are the other common blockers.
- Autoscalers react to Pending pods but stop at the node group maximum, and WaitForFirstConsumer avoids zone conflicts for volumes.
- Next up is **CrashLoopBackOff**, which covers pods that do get a node but keep crashing, and how to read their exit codes and previous logs.
