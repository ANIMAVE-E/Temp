# Resource Limits

*Kubernetes › Namespaces & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-resource-limits

Charvi was a DevOps engineer at an edtech company in Noida that ran live classes for about 40,000 students every evening. The class session API was a Java service on Kubernetes with 12 replicas, each with a CPU limit of 500m and a memory limit of 1Gi. Every day at 7 PM, when classes started, its p99 latency jumped from 120 milliseconds to around 1.8 seconds. Students saw a frozen join button, and teachers started classes five minutes late.

The CPU graphs made no sense. Average CPU per pod was about 200m, only 40% of the limit. At the same time, the PDF report worker in the same namespace was restarting all night. One morning it showed 37 restarts, and teachers' weekly reports were missing. Charvi had copied both limits from a blog post a year earlier and never looked at them again. Two very different problems, and both came from the same line in the manifest: `limits`.

![Map of this topic. At the top is Resource Limits. Below it are six parts: a hard ceiling enforced by cgroups. CPU at the limit, throttled, not killed. Memory at the limit, OOMKilled with exit code 137. QoS and overcommit, limits above 100 percent. Sizing limits for the JVM and real usage. And interview questions, what they really ask.](../images/kubernetes-resource-limits/1796029031405-485012443.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Limit Is

> 💡 **In one line**
> 
> A resource limit is the maximum CPU, memory or ephemeral storage a container is allowed to use, enforced on the node by Linux cgroups and the kubelet, and what happens at that ceiling depends on which resource it is.

The previous topic showed that a request is a booking the scheduler uses. A limit is the opposite side: a ceiling the container itself must stay under. The scheduler does not look at limits when placing pods. The kubelet passes them to the container runtime, which writes them into the container's cgroup, and from then on the Linux kernel enforces them.

The important part is that CPU and memory behave in completely different ways at the limit. CPU is **compressible**: the kernel can simply give a container less time. Memory is **not compressible**: once a process holds memory, the only way to take it back is to kill the process.

> Hit the CPU limit and you get slow. Hit the memory limit and you get killed.

---

## 2. Writing Limits in a Manifest

Limits sit next to requests under `resources`. This is the report worker container as Charvi first wrote it.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: report-worker
  namespace: classes
spec:
  containers:
    - name: worker
      image: registry.example.com/report-worker:2.3.0
      env:
        - name: JAVA_TOOL_OPTIONS
          value: "-Xmx1g"
      resources:
        requests:
          cpu: 250m
          memory: 512Mi
        limits:
          cpu: 500m
          memory: 1Gi
```

*report-worker.yaml: a 1 GiB Java heap inside a 1 GiB memory limit. Section 4 shows why this cannot work.*

|  | Request | Limit |
|---|---|---|
| Meaning | What is reserved for the container | The most the container may use |
| Used by the scheduler | Yes, to pick a node | No |
| Enforced by | Scheduler math and CPU weight | cgroup cpu.max, memory.max and the kubelet |
| Can usage go above it? | Yes, if the node has spare | No |
| Sum across a node | Never above allocatable | Can go above 100%, called overcommit |

---

## 3. CPU at the Limit: Throttling

A CPU limit becomes a quota in the Completely Fair Scheduler. By default the kernel works in periods of 100 milliseconds. A limit of 500m means the container may use 50 milliseconds of CPU time in each 100 millisecond period, added up across all its threads.

![CPU throttling in two rows. First row: a 100 millisecond period starts with a quota of 50 milliseconds for a 500m limit. Eight threads burst, highlighted in yellow, and the quota is gone in 12 milliseconds. The container is throttled in grey and waits about 88 milliseconds. Second row: the next period starts and the quota is refilled. The request finishes late and p99 latency jumps, the final outcome in black.](../images/kubernetes-resource-limits/1796029032224-998709240.png)

*Many threads can burn the whole quota early in a period, then wait for the rest of it.*

That is exactly what hit Charvi's session API. At 7 PM each request woke up 8 JVM threads at once. Together they used the 50 millisecond quota in about 12 milliseconds, and then every thread waited until the next period. Averaged over a minute, CPU looked like 40% of the limit. Inside each 100 millisecond window, the container was frozen most of the time. You can see the quota from inside the container on a cgroup v2 node:

```bash
kubectl exec -n classes session-api-7b9d6c5f4-k8x2m -- cat /sys/fs/cgroup/cpu.max /sys/fs/cgroup/cpu.stat
```

On a node running Amazon Linux 2023 with cgroup v2 the output looks like this; your numbers will differ, and newer kernels may print extra fields.

```plaintext
50000 100000
usage_usec 8123456789
user_usec 7012345678
system_usec 1111111111
nr_periods 412345
nr_throttled 98765
throttled_usec 3456789012
nr_bursts 0
burst_usec 0
```

- **50000 100000:** a quota of 50,000 microseconds in every 100,000 microsecond period, which is 500m.
- **nr_throttled:** 98,765 of 412,345 periods hit the quota, so the container was throttled in about 24% of all periods.
- **throttled_usec:** total time spent waiting, here close to an hour across the container's life.

In production you watch this as a ratio from the cAdvisor metrics that most Prometheus setups already scrape:

```plaintext
sum by (pod) (rate(container_cpu_cfs_throttled_periods_total{namespace="classes", container="api"}[5m]))
/
sum by (pod) (rate(container_cpu_cfs_periods_total{namespace="classes", container="api"}[5m]))
```

*PromQL: the share of CPU periods in which each pod was throttled. Above about 0.25 for a latency sensitive service deserves a look.*

> **Note**
> 
> Throttling never shows up as a restart or an error event. The pod stays Running and Ready. The only symptoms are higher latency and timeouts, which is why it is easy to miss without the throttling metric.

---

## 4. Memory at the Limit: OOMKilled

A memory limit becomes `memory.max` in the container's cgroup. When the container needs more and the kernel cannot reclaim enough, for example from file cache, the kernel's out of memory killer ends a process in that container with SIGKILL. There is no graceful shutdown and in flight work is lost. The kubelet records the reason and restarts the container according to the pod's restart policy.

```bash
kubectl describe pod report-worker -n classes | grep -A6 'Last State'
```

```plaintext
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 23 Nov 2026 01:12:40 +0530
      Finished:     Mon, 23 Nov 2026 01:19:02 +0530
    Ready:          True
    Restart Count:  37
```

Exit code 137 is 128 plus 9, the number of SIGKILL. When restarts repeat quickly, the pod status turns into `CrashLoopBackOff` with growing delays between attempts. Charvi's worker had `-Xmx1g`, so the Java heap alone was allowed to fill the entire 1Gi limit. Thread stacks, metaspace, the JIT compiler and native buffers needed another 200 to 300 MiB on top, so every large report ended in an OOM kill.

---

## 5. The Asymmetry, Side by Side

![What happens when a container reaches a limit. At the top in black: container reaches a limit. Three branches. CPU limit in yellow, set as cgroup cpu.max, leads to throttled: keeps running, slower. Memory limit in yellow, set as cgroup memory.max, leads to a grey box: OOMKilled, exit code 137, restart. Ephemeral storage in white, where the kubelet checks disk use, leads to a grey box: pod evicted and recreated by its controller.](../images/kubernetes-resource-limits/1796029033186-766712818.png)

*Three resources, three different consequences at the ceiling.*

| Resource | Enforced by | At the limit | Where you see it |
|---|---|---|---|
| CPU | Kernel CFS quota, cpu.max | Throttled, keeps running | Throttling metrics, latency |
| Memory | Kernel OOM killer, memory.max | Container killed and restarted | OOMKilled, exit code 137, restart count |
| Ephemeral storage | Kubelet disk checks | Whole pod evicted | Evicted status and an event naming ephemeral storage |

Ephemeral storage covers container writable layers, logs and `emptyDir` volumes. A limit like `ephemeral-storage: 2Gi` protects the node disk from a container that writes too many temporary files.

---

## 6. Limits, QoS and Overcommit

#### A limit without a request

If a container sets a limit and no request, Kubernetes copies the limit into the request. A container with only CPU and memory limits therefore reserves the full limit, and if every container in the pod is like that, the pod becomes **Guaranteed**.

#### Overcommit on a node

Requests on a node can never add up to more than allocatable, but limits can. That is overcommit: a bet that not every container bursts at the same time.

```bash
kubectl describe node ip-10-0-21-88.ap-south-1.compute.internal | grep -A5 'Allocated resources'
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                2850m (72%)   7 (178%)
  memory             10Gi (69%)    18Gi (124%)
```

CPU overcommit is fairly safe, because the worst case is contention and throttling. Memory overcommit is where nodes get into trouble: if many containers grow towards their limits together, the node runs short and the kubelet starts evicting pods. That is why many teams keep the memory limit equal to or close to the memory request for important services.

| Common pattern | CPU | Memory | Trade off |
|---|---|---|---|
| Guaranteed | Request = limit | Request = limit | Predictable, no burst, last to be evicted |
| Burst CPU, fixed memory | Request set, no limit | Request = limit | Uses idle CPU, no throttling, safe memory |
| Loose | Limit far above request | Limit far above request | High packing, risky under node pressure |

---

## 7. Charvi's Fix

Charvi fixed the two problems separately, because they were different problems.

1. **Measure throttling:** the PromQL ratio showed the session API throttled in 60% of periods at 7 PM.
2. **Fix the CPU:** set the CPU request to 600m from measured peak usage and removed the CPU limit, so the API could use idle CPU on the node instead of waiting.
3. **Measure memory:** the report worker peaked at about 1.3 GiB of real memory for large reports.
4. **Fix the memory:** raised request and limit to 1536Mi and replaced `-Xmx1g` with `-XX:MaxRAMPercentage=70.0`, so the heap scales with the limit and leaves room for non heap memory.
5. **Add alerts:** one on throttling above 25% for 10 minutes, one on any OOMKilled restart.
6. **Watch a week:** confirm zero OOM kills and normal p99 before closing the incident.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-worker
  namespace: classes
spec:
  replicas: 2
  selector:
    matchLabels:
      app: report-worker
  template:
    metadata:
      labels:
        app: report-worker
    spec:
      containers:
        - name: worker
          image: registry.example.com/report-worker:2.3.0
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=70.0"
          resources:
            requests:
              cpu: 250m
              memory: 1536Mi
            limits:
              memory: 1536Mi
              ephemeral-storage: 2Gi
```

*Memory request equals the limit, the heap is a share of the limit, and temporary PDF files are capped at 2Gi.*

> 💡 **What changed**
> 
> The next evening p99 for the session API stayed under 150 milliseconds at 7 PM, and the report worker ran for 30 days with zero restarts. The limits did not get bigger everywhere. They got matched to how each resource actually behaves.

---

## 8. Common Myths

**✅ Pros**

- Reality: hitting a CPU limit slows the container; only memory and storage limits end it.
- Reality: average CPU can look low while the container is throttled inside each 100ms period.
- Reality: the scheduler ignores limits; only requests decide placement.
- Reality: runtimes like the JVM need heap settings that leave room below the memory limit.

**❌ Cons**

- Myth: a container that hits its CPU limit gets killed.
- Myth: if CPU usage is under the limit on the graph, there is no throttling.
- Myth: a high limit makes the scheduler reserve more space for the pod.
- Myth: setting the heap equal to the memory limit uses memory efficiently.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tight CPU limits on latency sensitive APIs | Throttling, slow p99 with low average CPU | Watch the throttle ratio; raise or drop the CPU limit |
| Java heap equal to the memory limit | OOMKilled under load, exit code 137 | Use MaxRAMPercentage around 60 to 75 |
| Memory limit far above the request | Node memory pressure and evictions | Keep memory limit close to the request |
| Only checking restarts for CPU problems | Throttling never restarts anything | Alert on container_cpu_cfs_throttled_periods_total |
| Setting only limits by accident | Requests copy the limits and waste capacity | Set requests explicitly from usage |
| No ephemeral storage limit | One container fills the node disk | Set ephemeral-storage limits for heavy writers |

---

## 10. Interview Questions on This Topic

Limits are a favourite follow up to requests, and the CPU versus memory difference is almost always asked.

| Question | What a strong answer includes |
|---|---|
| What happens when a container hits its CPU limit? | CFS quota throttling, keeps running, latency rises |
| And its memory limit? | Kernel OOM killer, OOMKilled, exit code 137, restart |
| Low CPU usage but slow responses. What do you check? | Throttle ratio from cfs periods metrics or cpu.stat |
| What is overcommit? | Sum of limits above allocatable, safe for CPU, risky for memory |
| Only a limit is set. What is the request? | The request copies the limit |
| Should every service have a CPU limit? | Trade offs: predictability vs throttling, measure first |

#### A weak answer and a strong one

> Limits stop a container from using too many resources. If it uses too much, Kubernetes restarts it.

> A limit is a ceiling enforced by cgroups. At the CPU limit the CFS quota throttles the container, so it keeps running but latency rises, which you see in the throttled periods metric. At the memory limit the kernel OOM killer ends it with exit code 137 and the kubelet restarts it. I once fixed a 1.8 second p99 on a service that showed only 40% CPU by removing a tight CPU limit, and fixed OOM kills on a Java worker by sizing the heap with MaxRAMPercentage.

The strong answer separates the two behaviours, names how each is detected and closes with a real fix.

---

## 11. Try This Today

Use a free kind or minikube cluster and the stress image from the Kubernetes documentation, about 20 minutes.

- **Trigger an OOM kill:** run a pod from image `polinux/stress` with a 100Mi memory limit and args `stress --vm 1 --vm-bytes 250M --vm-hang 1`.
- **Read the evidence:** `kubectl get pod` shows OOMKilled, then CrashLoopBackOff; `kubectl describe pod` shows exit code 137.
- **Trigger throttling:** run a pod with a 200m CPU limit and args `stress --cpu 2`.
- **Read the quota:** `kubectl exec` into it and read `/sys/fs/cgroup/cpu.max` and `cpu.stat` twice, a minute apart, and watch nr_throttled grow.
- **Compare:** note that the throttled pod never restarts while the OOM pod restarts again and again.

---

## 12. Key Takeaways

- A limit is a ceiling enforced by cgroups and the kubelet; the scheduler ignores it.
- At the CPU limit a container is throttled and keeps running, so the symptom is latency, not restarts.
- At the memory limit the kernel OOM killer ends the container with exit code 137.
- Exceeding an ephemeral storage limit gets the whole pod evicted.
- CPU overcommit is mostly safe; memory overcommit causes node pressure, so keep memory limits close to requests.
- Next up is **CPU Requests**, which looks closely at millicores, CPU weight under contention and how to size CPU for real workloads.
