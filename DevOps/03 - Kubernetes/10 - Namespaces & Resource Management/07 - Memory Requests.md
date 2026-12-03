# Memory Requests

*Kubernetes › Namespaces & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-memory-requests

Saanvi was a DevOps engineer at an edtech company in Hyderabad that ran live classes and online tests for about 40,000 school students. The `class-api` service ran as 12 replicas on a GKE cluster in Mumbai with three nodes of 16 GiB each. Its manifest had a memory request of 128Mi, copied from a tutorial two years earlier. Nobody had changed it since the service moved to Java.

On the morning of a mock board exam, at 10:05 AM, around 1,800 students were thrown out of their test. Pods on one node were being evicted one after another, and the dashboard showed a node condition Saanvi had never seen before: `MemoryPressure`. It took 12 minutes for replacement pods to come up elsewhere, and the support team handled more than 600 angry calls from parents that day.

Each `class-api` pod was really using about 900Mi, seven times its request. The scheduler had believed the 128Mi number and packed seven replicas onto one node next to a video transcoder. This lesson explains why that small number mattered so much.

![Map of this topic. A black header node, Memory Requests, points to a dashed box with six parts. What a request is, bytes and Mi versus M. Setting and measuring, with YAML and kubectl top. Scheduling with memory, allocatable minus requests. Eviction order, usage compared to request. Not compressible, no slowdown and only kills. And interview questions, what they really ask.](../images/kubernetes-memory-requests/1796028906230-793447032.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Memory Request Is

> 💡 **In one line**
> 
> A memory request is the amount of RAM a container says it needs, which the scheduler uses to place the pod and which the kubelet later uses to decide whose pods to evict first when a node runs short of memory.

Memory requests are written in bytes, with suffixes. The binary suffixes `Ki`, `Mi` and `Gi` are powers of 1024. The decimal suffixes `k`, `M` and `G` are powers of 1000. Most teams stick to `Mi` and `Gi`.

| You write | Bytes | Notes |
|---|---|---|
| memory: 256Mi | 268,435,456 | The common, safe form |
| memory: 256M | 256,000,000 | About 4.6% smaller than 256Mi |
| memory: 1Gi | 1,073,741,824 | One gibibyte |
| memory: 1G | 1,000,000,000 | About 74 MB less than 1Gi |
| memory: 400m | 0.4 bytes | A classic typo; lowercase m means milli |

That last row is not a joke. Lowercase `m` means one thousandth, which makes sense for CPU and is nonsense for memory. Always read memory values with the `i`.

---

## 2. Why Memory Behaves Differently From CPU

In **CPU Requests** you saw that CPU is compressible. A starved container just runs slower. Memory is *not* compressible. The kernel cannot take back memory a process is holding without killing something. So a memory shortage never shows up as slowness; it shows up as evictions and OOM kills.

|  | CPU request | Memory request |
|---|---|---|
| Unit | Cores, millicores (500m) | Bytes (512Mi, 2Gi) |
| Used by the scheduler | Yes, against allocatable CPU | Yes, against allocatable memory |
| When the node is short | Containers slow down | Kubelet evicts pods, or the kernel OOM kills |
| Effect on the node | Becomes a cgroup CPU weight | Feeds eviction ranking and the OOM score |
| Can usage go above it? | Yes, into idle CPU | Yes, but that puts the pod first in line for eviction |

One detail surprises many engineers: by default a memory request does not lock any RAM inside the Linux kernel. It is a promise the scheduler and kubelet keep, not a reservation the kernel enforces. The ceiling is the memory limit, covered in **Resource Limits**; going over it gets the container `OOMKilled` with exit code 137.

---

## 3. How the Scheduler Uses Memory Requests

The arithmetic is the same as for CPU. For each node the scheduler takes allocatable memory, subtracts the requests of pods already there, and checks if the new request fits. Live usage never enters the calculation.

![Flow in three rows. First row: a pod asks for memory 128Mi, then the scheduler fits it and only 128Mi is counted, shown in yellow. Second row: the app really uses 900Mi on the node, then the node runs low with memory.available under 100Mi, shown in grey. Last row, in black: the kubelet evicts pods and live classes drop.](../images/kubernetes-memory-requests/1796028908203-759041505.png)

*The scheduler trusts the request. If the request lies, the node pays for it later.*

```bash
kubectl get node gke-live-pool-1-7c2a9e1f-x8kq -o jsonpath='{.status.capacity.memory}{"\n"}{.status.allocatable.memory}{"\n"}'
kubectl describe node gke-live-pool-1-7c2a9e1f-x8kq | grep -A 6 "Allocated resources"
```

*Capacity versus allocatable, then how much of allocatable is already promised.*

On a 16 GiB GKE node the output looks roughly like this; your numbers will differ by machine type and provider:

```plaintext
16393196Ki
13564498Ki
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests     Limits
  --------           --------     ------
  cpu                3410m (87%)  4 (102%)
  memory             2370Mi (17%) 4Gi (30%)
```

This was Saanvi's busy node on exam morning. On paper it was only 17% booked for memory. In reality it was close to full, because seven `class-api` pods using 900Mi each and a transcoder using about 5Gi were all sitting on requests that added up to a fraction of that.

---

## 4. What Happens When a Node Runs Low

The kubelet watches `memory.available` on every node. When it falls below the eviction threshold, 100Mi by default for the hard threshold on Linux, the node gets the `MemoryPressure` condition and the kubelet starts evicting whole pods to protect the node.

![Eviction ranking from top to bottom. Node memory pressure, the eviction threshold is crossed, shown in black. The kubelet ranks pods by asking whether usage is above request, shown in yellow. Pods above their request are evicted first, ordered by priority, shown in grey. Pods within their request are evicted last, if ever, shown in white. An evicted pod's replacement is scheduled on another node.](../images/kubernetes-memory-requests/1796028909771-609368273.png)

*Usage compared to request decides who goes first.*

The ranking is simple. Pods using more memory than they requested go first, then pod priority, then how far usage is above the request. BestEffort pods have a request of zero, so any usage at all puts them at the front. Saanvi's pods at 900Mi against 128Mi were seven times over, so they were near the top of the list. The evicted pod tells you exactly this:

```bash
kubectl -n live describe pod class-api-5c8d7f9b6-4tmzq | grep -E "^(Status|Reason|Message)"
```

```plaintext
Status:           Failed
Reason:           Evicted
Message:          The node was low on resource: memory. Threshold quantity: 100Mi, available: 87132Ki. Container api was using 934120Ki, request is 128Mi, has larger consumption of memory.
```

If memory drains too fast for the kubelet to react, the Linux OOM killer steps in instead. Kubernetes sets each container's `oom_score_adj` from its QoS class and memory request: Guaranteed pods get -997, BestEffort pods get 1000, and Burstable pods sit in between, with a bigger request giving a lower score and better protection.

> 💡 **The request is your place in the queue**
> 
> Think of the memory request as your ticket number when the node runs out. Stay within it and you are among the last to be asked to leave. Go far above it and you are first out of the door.

---

## 5. Setting Memory Requests in a Manifest

Here is the fixed `class-api` Deployment. For memory, many teams set the request equal to the limit. That gives the scheduler a true number and stops the pod using memory nobody accounted for.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: class-api
  namespace: live
spec:
  replicas: 12
  selector:
    matchLabels:
      app: class-api
  template:
    metadata:
      labels:
        app: class-api
    spec:
      containers:
        - name: api
          image: registry.example.in/live/class-api:5.3.1
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=75.0"
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1Gi
```

*Request equals limit for memory. The JVM sizes its heap to 75% of the container limit, leaving room for metaspace, threads and buffers.*

The JVM flag matters. Modern JVMs read the container's memory limit, and `MaxRAMPercentage` tells the JVM how much of it to use for heap. Without it, the default heap is only a quarter of the limit, and teams often fix that by hard coding `-Xmx` values that drift away from the manifest.

To keep a whole namespace honest, a ResourceQuota caps the total memory that can be requested:

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: live-memory
  namespace: live
spec:
  hard:
    requests.memory: 24Gi
    limits.memory: 32Gi
```

*Once this quota exists, every new pod in the namespace must set memory requests and limits, or a LimitRange must supply defaults.*

---

## 6. Measuring Real Memory Usage

Requests should come from measurement, not tutorials. `kubectl top` reports the container's **working set**, which is memory actively in use and not easily reclaimable. This is the same number the kubelet uses for eviction decisions, so it is the right one to size against.

```bash
kubectl -n live top pod -l app=class-api --sort-by=memory | head -4
```

```plaintext
NAME                         CPU(cores)   MEMORY(bytes)
class-api-5c8d7f9b6-9wq2p    310m         912Mi
class-api-5c8d7f9b6-k7d4n    288m         897Mi
class-api-5c8d7f9b6-tm2xc    276m         884Mi
```

A snapshot is a start. For a proper number, look at a week of `container_memory_working_set_bytes` in Prometheus or Cloud Monitoring and take a high percentile, then add 10 to 20% headroom. Memory of long running services usually climbs after startup and then levels off, so measure after a full day of traffic, not five minutes after a deploy.

> **Note**
> 
> Do not size against the RSS or VSZ columns of `ps` inside the container. VSZ includes memory the process has only reserved, and RSS can differ from the cgroup working set. Use what the kubelet uses.

---

## 7. Saanvi's Fix, Step by Step

Before the next mock exam, Saanvi worked through this checklist:

1. **Measured:** seven days of working set data showed `class-api` at 850Mi to 940Mi.
2. **Set honest numbers:** memory request and limit both 1Gi, with `MaxRAMPercentage=75.0` for the JVM.
3. **Fixed the neighbour:** the transcoder got a 6Gi request and limit and moved to its own node pool.
4. **Capped the namespace:** a ResourceQuota stopped any team from slipping in pods with no memory request.
5. **Planned capacity:** 12 replicas at 1Gi no longer fitted on three nodes beside everything else, so the node pool grew to four.
6. **Verified:** `kubectl describe node` now showed memory requests at 70 to 80%, close to real usage.

The next exam had 2,400 more students than the first. No node reached MemoryPressure, no pod was evicted, and the support team had a quiet morning. The extra node cost about ₹9,000 a month, far less than one day of refunds and calls.

---

## 8. Common Myths

**✅ Pros**

- Reality: a memory request is used for scheduling and eviction ranking; it does not lock RAM in the kernel by default.
- Reality: running out of memory means evictions or OOM kills, never just slowness.
- Reality: pods using more than their request are the first ones evicted under pressure.
- Reality: 1Gi and 1G are different amounts, and 400m means less than one byte.

**❌ Cons**

- Myth: a memory request reserves physical RAM for the container.
- Myth: memory behaves like CPU, so a short node just gets slower.
- Myth: a small request is harmless as long as the pod has a large limit.
- Myth: memory suffixes are interchangeable, so any letter will do.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a tiny request from a tutorial | Scheduler overpacks nodes, then evictions follow | Measure working set and request that |
| Writing 512m instead of 512Mi | The pod asks for half a byte | Always use Mi or Gi for memory |
| Request far below limit | Pod looks small to the scheduler, acts big on the node | Set memory request close to or equal to the limit |
| Ignoring JVM heap settings | Heap grows past the limit and the container is OOMKilled | Use MaxRAMPercentage tied to the container limit |
| Sizing from a fresh pod | Usage grows later and the request is too low | Measure after a full day of real traffic |

---

## 10. Interview Questions on This Topic

Memory questions are often asked as a production story, so tie your answer to evictions and OOM kills.

| Question | What a strong answer includes |
|---|---|
| How is a memory request different from a CPU request? | Memory is incompressible; shortage means eviction or OOM kill, not throttling |
| What is the difference between 1Gi and 1G? | Binary 1,073,741,824 bytes versus decimal 1,000,000,000 bytes |
| Which pods does the kubelet evict first? | Pods whose usage exceeds their request, then by priority, then by how far over |
| Evicted versus OOMKilled? | Eviction is the kubelet removing a pod for node pressure; OOMKilled is a container passing its own limit |
| How do you pick a memory request? | Working set history, high percentile, headroom, often request equal to limit |

#### A weak answer and a strong one

> A memory request is how much memory the pod gets. Kubernetes gives it that much RAM.

> The scheduler uses the memory request to place pods, and when a node crosses the eviction threshold the kubelet evicts pods whose usage is above their request first. Because memory cannot be throttled, a low request does not slow things down, it gets pods evicted. We once had a 128Mi request on a Java service using 900Mi, which packed seven replicas on one node and caused evictions during an exam. We measured working set, set request equal to limit at 1Gi, and evictions stopped.

The strong answer explains both jobs of a memory request, uses the right vocabulary, and shows a real fix with numbers.

---

## 11. Try This Today

This runs free on minikube in about 20 minutes.

- **Start a cluster:** `minikube start --memory=4096` and `minikube addons enable metrics-server`.
- **Run a memory hog:** create a pod with the `polinux/stress` image, args `--vm 1 --vm-bytes 300M --vm-hang 0`, and a memory request of 64Mi.
- **Measure:** after a minute, run `kubectl top pod` and compare the working set with the request.
- **Read the score:** run `kubectl exec` into the pod and `cat /proc/1/oom_score_adj`, then change the request to 256Mi and compare the number.
- **Check the node:** run `kubectl describe node minikube` and see how the memory Requests column changes.

---

## 12. Key Takeaways

- Memory requests are bytes; use Mi and Gi, and never a lowercase m.
- The scheduler fits pods by memory requests against allocatable, never by live usage.
- Memory is incompressible, so a short node evicts or OOM kills instead of slowing down.
- Under node pressure, pods using more than their request are evicted first.
- Size requests from working set history, and for most services set the memory request equal to the limit.
- Next up is **Node Selector**, which starts the Scheduling module by showing how to send pods to specific nodes using simple labels.
