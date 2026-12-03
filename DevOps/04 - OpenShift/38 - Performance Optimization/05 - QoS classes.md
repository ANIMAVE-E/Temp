# QoS classes

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-qos-classes

Samar was a platform engineer at an online test prep company in Pune. Twice a year the company ran a national mock exam, and in November about 60,000 students logged in at 10 AM sharp. The `exam-api` service ran as 24 pods on six OpenShift worker nodes with 64 GiB of memory each. The same nodes also ran an `analytics-report` job that crunched last week's results.

At 10:22 AM the alerts started. Nine `exam-api` pods were evicted in 14 minutes, and about 7,800 students saw a red error screen in the middle of a timed section. The report job, which nobody needed before Monday, kept running happily on the same nodes. Samar opened the events and found the line that explained everything: the node was low on memory, and each evicted `exam-api` container was using 2.6 GiB against a memory request of only 512 MiB.

The kubelet had done exactly what it was designed to do. The team had simply told it, through requests and limits, that the exam was less important than a weekly report. This topic is about how that message is sent: QoS classes.

![Map of this topic. At the top is a black header node, QoS classes, pointing into a dashed box with six parts. Three classes: Guaranteed, Burstable and BestEffort. How a class is set, from requests and limits. On the node, cgroups and OOM scores. Eviction order, who leaves first. Tuning eviction with KubeletConfig thresholds. And interview questions, what they really ask.](../images/openshift-qos-classes/1796029000932-716941528.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a QoS Class Is

> 💡 **In one line**
> 
> A Quality of Service (QoS) class is a label that OpenShift gives every pod, Guaranteed, Burstable or BestEffort, based only on its CPU and memory requests and limits, and the node uses it to decide which pods to protect and which to sacrifice first when it runs short of memory.

You never set the class directly. There is no `qosClass` field you can write in YAML. The API server works it out from your `resources` section when the pod is created and stores it in `status.qosClass`. Because it is computed at creation time, the only way to change a running pod's class is to change the requests and limits in its Deployment and let new pods roll out.

QoS matters only when a node is under pressure. On a calm node every class runs the same way. When memory runs low, the class shapes who gets killed by the kernel and who gets evicted by the kubelet, and that is a performance question as much as a reliability one.

---

## 2. How OpenShift Picks the Class

![Decision tree for the QoS class. A pod is created and every container is checked. First yellow question: are CPU and memory limits equal to requests in all containers? If yes, the pod is Guaranteed, protected the most, shown in black. If no, second yellow question: does any container have any request or limit at all? If yes, the pod is Burstable, protected up to its request. If no, the pod is BestEffort, first to go, shown in grey.](../images/openshift-qos-classes/1796029002281-81003982.png)

*The class comes only from requests and limits, checked across every container in the pod.*

- **Guaranteed:** every container, including init containers, has both CPU and memory requests and limits, and each request equals its limit.
- **Burstable:** at least one container has a CPU or memory request or limit, but the pod does not meet the Guaranteed rule.
- **BestEffort:** no container has any CPU or memory request or limit.

Two details catch people. If you set only limits, Kubernetes copies them into the requests, so a pod with only limits is Guaranteed. And one sidecar without resources is enough to drop the whole pod from Guaranteed to Burstable.

|  | Guaranteed | Burstable | BestEffort |
|---|---|---|---|
| Rule | requests = limits for CPU and memory in every container | some requests or limits, not all equal | no requests or limits at all |
| Scheduler reserves | the full request | the request only | nothing |
| oom_score_adj | -997 | 2 to 999, lower with a bigger memory request | 1000 |
| Eviction under memory pressure | last | after BestEffort, if over request | first |
| Good for | latency critical services, databases | most web apps and APIs | throwaway test and batch pods |

---

## 3. Checking the Class of Running Pods

Samar's first command after the incident listed the class of every pod in the two projects. On an OpenShift 4 cluster the output looks like this; your pod names will differ.

```bash
oc get pods -n exams -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass
oc get pods -n analytics -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass
```

```plaintext
NAME                        QOS
exam-api-7b9c6d5f4-2kxmp    Burstable
exam-api-7b9c6d5f4-8vt7q    Burstable
exam-api-7b9c6d5f4-hq4zn    Burstable
NAME                        QOS
analytics-report-28861440-5wz2h   Guaranteed
```

The exam had a 512Mi memory request and no memory limit, so it was Burstable. The report job had requests equal to limits, 8Gi each, so it was Guaranteed. On paper the weekly report was the most protected workload on the node.

---

## 4. What the Class Changes on the Node

The class shows up in two places on the worker: the cgroup tree and the kernel OOM score.

#### The cgroup tree

```bash
oc debug node/worker-3.exams.example.com -- chroot /host bash -c 'ls -d /sys/fs/cgroup/kubepods.slice/kubepods-*'
```

*oc debug starts a temporary pod on the node. chroot /host lets you use the node's own files.*

```plaintext
Starting pod/worker-3examsexamplecom-debug-k7r2p ...
To use host binaries, run `chroot /host`
/sys/fs/cgroup/kubepods.slice/kubepods-besteffort.slice
/sys/fs/cgroup/kubepods.slice/kubepods-burstable.slice
/sys/fs/cgroup/kubepods.slice/kubepods-pod5d0e71b2_8c3a_4f1e_9b6d_2a7f0c4e9d13.slice

Removing debug pod ...
```

Guaranteed pods get their own slice directly under `kubepods.slice`. Burstable and BestEffort pods live inside shared parent slices, which the kubelet sizes so the lower classes cannot squeeze the higher ones.

#### The OOM score

When the kernel itself runs out of memory before the kubelet reacts, it kills the process with the highest OOM score. The kubelet sets `oom_score_adj` by class.

```bash
oc exec -n exams exam-api-7b9c6d5f4-2kxmp -- cat /proc/1/oom_score_adj
```

```plaintext
992
```

For Burstable pods the value is 1000 minus 1000 times the memory request divided by node memory, kept between 2 and 999. A 512Mi request on a 64 GiB node gives about 992, almost as exposed as a BestEffort pod at 1000. A Guaranteed pod gets -997, which makes it one of the last things the kernel picks.

---

## 5. Eviction: Who Leaves First

Before the kernel OOM killer steps in, the kubelet watches node signals such as `memory.available`. When a signal crosses a hard threshold, it evicts pods to get memory back. The OpenShift default hard threshold for memory is 100Mi available.

![Eviction under memory pressure, in two rows. First row: node memory falls under the eviction threshold. The kubelet ranks pods, putting those over their request first. Then it looks at pod priority, then usage compared with request, highlighted in yellow. Second row: BestEffort pods, with a zero request, go first, shown in grey. Burstable pods over their request are evicted next, in yellow. Guaranteed pods are evicted last, shown in black.](../images/openshift-qos-classes/1796029003437-878974706.png)

*The kubelet ranks by usage over request and priority, which in practice follows the QoS order.*

Strictly, the kubelet does not read the QoS label when ranking. It asks whether usage is above the request, then compares pod priority, then how far usage is above the request. A BestEffort pod has a request of zero, so it is always over. A Guaranteed pod can never use more than its request, because its limit equals it. That is why the result follows the class order.

```bash
oc get events -n exams --field-selector reason=Evicted
```

```plaintext
LAST SEEN   TYPE      REASON    OBJECT                         MESSAGE
12m         Warning   Evicted   pod/exam-api-7b9c6d5f4-8vt7q   The node was low on resource: memory. Threshold quantity: 100Mi, available: 86420Ki. Container exam-api was using 2725108Ki, request is 512Mi, has larger consumption of memory.
```

The message says it all. The exam container was more than five times over its request, so it ranked ahead of the report job that sat exactly at its own request.

---

## 6. Tuning Eviction With KubeletConfig

On OpenShift you do not edit kubelet files on nodes. You create a `KubeletConfig` resource, and the Machine Config Operator rolls it out to a machine config pool node by node, draining each node as it goes.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: KubeletConfig
metadata:
  name: worker-eviction
spec:
  machineConfigPoolSelector:
    matchLabels:
      pools.operator.machineconfiguration.openshift.io/worker: ""
  kubeletConfig:
    evictionSoft:
      memory.available: 1Gi
    evictionSoftGracePeriod:
      memory.available: 1m30s
    evictionHard:
      memory.available: 500Mi
      nodefs.available: 10%
      nodefs.inodesFree: 5%
      imagefs.available: 15%
    evictionPressureTransitionPeriod: 0s
```

*A soft threshold at 1Gi with a 90 second grace period gives pods a gentle exit before the hard threshold at 500Mi.*

Raising thresholds starts eviction earlier, so the kernel OOM killer rarely has to act. It does not change the order. The order still comes from your requests, limits and priorities, which is where the real fix lies. Watch progress with `oc get mcp worker` until `UPDATED` is `True`.

> **Note**
> 
> Pod priority is part of the ranking. A low `PriorityClass` on batch work, with `preemptionPolicy: Never`, tells the kubelet that this work can go before your user facing services.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: batch-low
value: 1000
preemptionPolicy: Never
globalDefault: false
description: "Batch jobs that can wait or be evicted first"
```

---

## 7. Samar's Fix, Step by Step

1. **Measure:** peak working set of `exam-api` was about 2.6 GiB and busy CPU about 1.6 cores per pod.
2. **Make the exam Guaranteed:** set CPU 2 and memory 3Gi for both requests and limits, using the Deployment below.
3. **Right size the report:** lowered its requests to its real usage and gave it the `batch-low` PriorityClass.
4. **Add headroom on nodes:** applied the KubeletConfig so eviction starts at 1Gi instead of the last 100Mi.
5. **Check capacity:** 24 pods at 3Gi need 72 GiB of requests, which fit across six 64 GiB workers with room for the report.
6. **Rehearse:** ran a load test at 70,000 simulated students the week before the next exam.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
  namespace: exams
spec:
  replicas: 24
  selector:
    matchLabels:
      app: exam-api
  template:
    metadata:
      labels:
        app: exam-api
    spec:
      containers:
        - name: exam-api
          image: image-registry.openshift-image-registry.svc:5000/exams/exam-api:5.3.1
          resources:
            requests:
              cpu: "2"
              memory: 3Gi
            limits:
              cpu: "2"
              memory: 3Gi
```

*Equal requests and limits for every container make the pod Guaranteed.*

In the February exam, 64,000 students logged in. Memory pressure hit one node at 10:15 AM, the kubelet evicted two report pods, and not a single `exam-api` pod moved.

> 💡 **The trade off**
> 
> Guaranteed means the CPU limit equals the request, so a Guaranteed pod cannot burst above it. Samar sized the 2 core value from peak usage so throttling stayed low. For services where bursting matters more than eviction safety, a Burstable pod with an honest memory request is often the better choice.

---

## 8. Common Myths

**✅ Pros**

- Reality: the class is computed from requests and limits; you cannot set it directly.
- Reality: one container without resources makes the whole pod Burstable.
- Reality: QoS only matters under node pressure; on a calm node all classes run alike.
- Reality: a Burstable pod near its request is safe; one far above it is at risk.

**❌ Cons**

- Myth: you can add qosClass: Guaranteed to the pod spec.
- Myth: only the main container decides the class.
- Myth: Guaranteed pods are always faster than Burstable ones.
- Myth: every Burstable pod is evicted before any Guaranteed pod is touched.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tiny memory requests on busy services | Pod runs far over request and is evicted first | Set the memory request near real working set |
| Making batch jobs Guaranteed | Low value work outlives user facing pods | Right size batch requests and give them a low PriorityClass |
| Forgetting the sidecar's resources | Pod silently drops to Burstable | Set requests and limits on every container |
| Leaving pods with no resources | BestEffort pods vanish at the first pressure | Use a LimitRange to give defaults |
| Editing kubelet files on nodes | Changes are lost and nodes drift | Use a KubeletConfig resource |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the three QoS classes? | Guaranteed, Burstable, BestEffort and the exact rule for each |
| How does the kubelet pick pods to evict? | Usage above request, then priority, then usage relative to request |
| What is oom_score_adj per class? | -997 Guaranteed, 1000 BestEffort, 2 to 999 for Burstable based on request |
| When would you not use Guaranteed? | When bursting above the request matters, since CPU limit equals request |
| How do you change eviction thresholds on OpenShift? | KubeletConfig with a machineConfigPoolSelector, rolled out by the MCO |

#### A weak answer and a strong one

> QoS classes are Guaranteed, Burstable and BestEffort. Guaranteed pods are never evicted.

> The class comes from requests and limits: equal CPU and memory in every container gives Guaranteed, none at all gives BestEffort, and anything else is Burstable. Under memory pressure the kubelet evicts pods using more than their request first, then looks at priority. In our exam incident the API had a 512Mi request but used 2.6 GiB, so it was evicted before a Guaranteed report job. We made the API Guaranteed at 3Gi and gave the report a low PriorityClass.

The strong answer gives the rules, the real ranking logic and a story with numbers. It also avoids the false claim that Guaranteed pods are never evicted.

---

## 11. Try This Today

This takes about 15 minutes on the free Developer Sandbox for Red Hat OpenShift or OpenShift Local (CRC).

- **Create three pods:** save the three Pod manifests below in `qos.yaml`: one with equal requests and limits, one with small requests and only a memory limit, and one with no resources. Apply them with `oc apply -f qos.yaml`.
- **Read the classes:** run `oc get pods -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass`.
- **Read the OOM scores:** run `oc exec <pod> -- cat /proc/1/oom_score_adj` for each pod and match the numbers to the table above.
- **Notice the defaults:** if your project has a LimitRange, the pod with no resources shows Burstable, because defaults were filled in. Check with `oc describe limitrange`.
- **Clean up:** `oc delete -f qos.yaml`.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: qos-guaranteed
spec:
  containers:
    - name: app
      image: registry.access.redhat.com/ubi9/ubi-minimal:latest
      command: ["sleep", "3600"]
      resources:
        requests:
          cpu: 100m
          memory: 64Mi
        limits:
          cpu: 100m
          memory: 64Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: qos-burstable
spec:
  containers:
    - name: app
      image: registry.access.redhat.com/ubi9/ubi-minimal:latest
      command: ["sleep", "3600"]
      resources:
        requests:
          cpu: 50m
          memory: 32Mi
        limits:
          memory: 64Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: qos-besteffort
spec:
  containers:
    - name: app
      image: registry.access.redhat.com/ubi9/ubi-minimal:latest
      command: ["sleep", "3600"]
```

*qos.yaml: one pod for each class.*

---

## 12. Key Takeaways

- OpenShift computes Guaranteed, Burstable or BestEffort from requests and limits across every container.
- Under memory pressure, pods using more than their request go first, then priority decides.
- Guaranteed pods get oom_score_adj -997; BestEffort get 1000; Burstable sit between, based on request.
- Honest memory requests and a low PriorityClass for batch work protect what users care about.
- Eviction thresholds are tuned with a KubeletConfig, never by editing nodes.
- Next up is **Node tuning**, which shows how the Node Tuning Operator and Tuned profiles change kernel and system settings across whole pools of nodes.
