# Resource Requests & Limits

*SRE › Kubernetes & Cloud Reliability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-resource-requests-limits

Jiya was the only SRE at a food delivery startup in Hyderabad, looking after a Kubernetes cluster of 12 nodes that cost about ₹4.2 lakh a month on AWS. Every evening at 8 PM, when dinner orders peaked at around 1,800 a minute, the checkout service started restarting. On one Friday the checkout pods restarted 23 times in 40 minutes, and the support team logged more than 600 failed payment complaints.

The strange part was that the cluster did not look busy. The dashboard showed nodes at 35% CPU on average. Yet new pods sat in `Pending`, the checkout pods kept dying, and a nightly report job on the same nodes ran three times slower than usual. When Jiya opened the manifests, the answer was in plain sight: half the deployments had no resource settings, and the rest had numbers someone had copied from a blog two years ago. This lesson is how Jiya fixed it.

![Map of this topic. A black header node reads Resource Requests and Limits and points to six parts. Requests versus limits, reserve versus cap. QoS and eviction, who dies first. CPU and memory units, 500m, 512Mi and 1Gi. Sizing from real data, kubectl top and VPA. Throttling and OOMKilled, what each limit does. Interview questions, what they really ask.](../images/sre-resource-requests-limits/1796026748430-651827154.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Requests and Limits Actually Are

> 💡 **In one line**
> 
> A resource **request** is the amount of CPU and memory Kubernetes reserves for a container when it picks a node, and a **limit** is the hard ceiling the node enforces while the container runs.

Every container in a pod can declare both values for CPU and memory. They do very different jobs, and most production pain comes from mixing them up.

- **Request:** used by the **scheduler**. A pod only lands on a node whose unreserved capacity covers the sum of its requests. It is a booking, not a measurement of real use.
- **Limit:** used by the **kubelet and the Linux kernel** through cgroups. The container cannot go above it. What happens when it tries depends on the resource.

A useful picture is a train reservation. The request is your confirmed berth: the railway will not sell it to anyone else. The limit is the rule that you cannot spread your luggage across three berths, however empty the coach looks.

---

## 2. Units: Millicores and Mebibytes

Kubernetes uses its own units, and a wrong suffix is a classic bug.

| Value | Meaning | Notes |
|---|---|---|
| cpu: 1 | One full vCPU or core | Same as 1000m |
| cpu: 250m | A quarter of a CPU | m means millicores |
| memory: 512Mi | 512 mebibytes, 536,870,912 bytes | Binary unit, the usual choice |
| memory: 512M | 512 megabytes, 512,000,000 bytes | Decimal unit, about 5% smaller than 512Mi |
| memory: 1Gi | 1024Mi | Use Mi and Gi consistently |
| memory: 512m | 0.512 bytes | A real typo that breaks pods; lower case m is milli |

CPU is a *compressible* resource: if a container wants more than it can get, it just runs slower. Memory is *incompressible*: the kernel cannot take memory back from a process without killing something. That single difference explains almost everything in the next sections.

---

## 3. How the Scheduler and the Kubelet Use Them

![Flow from top to bottom. A white pod spec node with requests of cpu 250m and memory 512Mi points to the yellow scheduler node, which finds a node with enough unreserved requests. That points to the kubelet on the node, which writes cgroup settings. The kubelet then splits into two outcomes: CPU over limit, where the container is throttled and responses slow down, and memory over limit, shown in black, where the container is OOMKilled with exit code 137.](../images/sre-resource-requests-limits/1796026749239-785867995.png)

*Requests decide where a pod runs. Limits decide what happens when it gets greedy.*

Each node reports its **allocatable** capacity, which is total capacity minus what is reserved for the operating system and the kubelet. The scheduler adds up the requests of every pod already on the node and only places a new pod if its requests still fit. Real usage does not enter this calculation at all.

That is why Jiya saw `Pending` pods on nodes that were 35% busy. The nodes were full of bookings, not full of work. On an EKS cluster you can see this with `kubectl describe node`; the output below is trimmed and your numbers will differ.

```bash
kubectl describe node ip-10-0-12-34.ap-south-1.compute.internal | grep -A 6 'Allocated resources'
```

*Shows the sum of requests and limits of all pods on this node, compared with its allocatable capacity.*

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                3610m (92%)    6200m (158%)
  memory             13312Mi (91%)  18944Mi (130%)
```

Requests at 91% mean the scheduler sees this node as almost full. Limits at 130% mean the node is **overcommitted**: if every pod used its full limit at once, the node would run out of memory. Overcommit is normal and useful, but it is exactly why the next section matters.

---

## 4. Throttling and OOMKilled: What Each Limit Does

#### CPU limit: the container slows down

A CPU limit becomes a CFS quota in the kernel. With `cpu: 500m` the container gets 50 milliseconds of CPU time in every 100 millisecond period. A busy Java or Node.js service with many threads can burn through that quota in the first 20 milliseconds and then wait. The pod stays healthy on paper while p99 latency climbs. The metric `container_cpu_cfs_throttled_periods_total` from cAdvisor shows how often this happens.

#### Memory limit: the container is killed

If a container tries to use more memory than its limit, the kernel OOM killer ends the process. Kubernetes restarts it and records the reason. This is what was happening to Jiya's checkout pods at 8 PM.

```bash
kubectl describe pod checkout-7d9f8c6b5d-2xk4p -n payments | grep -A 4 'Last State'
```

```plaintext
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Fri, 27 Nov 2026 20:04:11 +0530
      Finished:     Fri, 27 Nov 2026 20:09:52 +0530
```

Exit code 137 is 128 plus signal 9 (SIGKILL). The checkout pods had a memory limit of 512Mi, but the JVM heap grew to about 600Mi during peak traffic. No amount of restarting could fix a container that simply needed more memory than it was allowed.

> **Note**
> 
> A container with no memory limit is not safe either. It can grow until the whole node is under memory pressure, and then the kubelet starts evicting other pods that did nothing wrong.

---

## 5. QoS Classes and Who Gets Evicted First

From your requests and limits, Kubernetes assigns every pod a **Quality of Service class**. You never set it directly.

| QoS class | When a pod gets it | Eviction priority under node pressure |
|---|---|---|
| Guaranteed | Every container sets CPU and memory requests equal to limits | Evicted last |
| Burstable | At least one request or limit is set, but not Guaranteed | Evicted after BestEffort, most over request first |
| BestEffort | No container sets any request or limit | Evicted first |

![Eviction order in two rows. Top row: a black node for node memory pressure, when available memory runs low, points to BestEffort first, pods with no requests at all, which points to Burstable next, the pod most over its request. That points down to the second row: Guaranteed last, in yellow, pods whose requests equal limits, which points to evicted pods being rescheduled elsewhere.](../images/sre-resource-requests-limits/1796026749886-985727378.png)

*When a node runs short of memory, the kubelet picks victims in this order.*

```bash
kubectl get pods -n payments -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass
```

*Lists the QoS class Kubernetes assigned to each pod.*

```plaintext
NAME                         QOS
checkout-7d9f8c6b5d-2xk4p    Burstable
checkout-7d9f8c6b5d-9mfq1    Burstable
report-job-28871240-lx7cd    BestEffort
```

Jiya's nightly report job had no resources at all, so it was BestEffort. It could use any spare CPU, but it was the first pod thrown out whenever memory got tight, which is why the report kept restarting and taking three times longer.

---

## 6. Writing Good Resource Settings

Here is the checkout deployment after Jiya measured real usage. Memory request equals memory limit, so the pod never relies on memory it was not promised. CPU has a request sized for normal load and a higher limit for bursts.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: payments
spec:
  replicas: 6
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: registry.example.in/payments/checkout:4.12.0
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=75.0"
          resources:
            requests:
              cpu: 400m
              memory: 1Gi
            limits:
              cpu: "1"
              memory: 1Gi
```

*`MaxRAMPercentage=75.0` keeps the JVM heap at 75% of the container limit, leaving room for threads, metaspace and native memory.*

To stop new workloads arriving with no settings, Jiya added a **LimitRange** with defaults and a **ResourceQuota** to cap each team's namespace.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: default-resources
  namespace: payments
spec:
  limits:
    - type: Container
      defaultRequest:
        cpu: 100m
        memory: 256Mi
      default:
        cpu: 500m
        memory: 256Mi
      max:
        memory: 4Gi
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: payments-quota
  namespace: payments
spec:
  hard:
    requests.cpu: "12"
    requests.memory: 24Gi
    limits.memory: 32Gi
    pods: "80"
```

*`defaultRequest` and `default` fill in missing requests and limits. The quota refuses new pods once the namespace total is reached.*

Once a ResourceQuota covers `requests.cpu` or `requests.memory`, any pod without those values is rejected unless a LimitRange fills them in. That is why the two objects usually travel together.

---

## 7. Sizing From Real Data

Good numbers come from measurement, not guesses. Jiya followed these steps over one week of normal traffic.

1. **Check current use:** `kubectl top pods -n payments` (needs metrics-server) for a quick snapshot.
2. **Look at history:** in Prometheus, take the p95 of `container_cpu_usage_seconds_total` as a rate and the max of `container_memory_working_set_bytes` over seven days, including the 8 PM peak.
3. **Set requests:** CPU request near p95 CPU, memory request at peak working set plus 20 to 30% headroom.
4. **Set limits:** memory limit equal to memory request; CPU limit well above the request, or none for latency sensitive services if your platform team allows it.
5. **Get a second opinion:** run the Vertical Pod Autoscaler with `updateMode: "Off"` so it only recommends values.
6. **Watch after rollout:** alert on OOMKilled restarts and on CPU throttling above about 25% of periods.

```bash
kubectl top pods -n payments --sort-by=memory
```

```plaintext
NAME                        CPU(cores)   MEMORY(bytes)
checkout-7d9f8c6b5d-2xk4p   412m         687Mi
checkout-7d9f8c6b5d-9mfq1   388m         664Mi
report-job-28871240-lx7cd   1210m        402Mi
```

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: checkout-vpa
  namespace: payments
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: checkout
  updatePolicy:
    updateMode: "Off"
```

*VPA in Off mode writes recommendations into its status without touching pods. Read them with `kubectl describe vpa checkout-vpa -n payments`.*

---

## 8. Jiya's Friday Night, Fixed Properly

With the new settings rolled out on a Tuesday, Jiya watched the next Friday peak closely. Checkout pods had 1Gi of memory each and were Guaranteed on memory, so the OOM kills stopped completely: zero restarts during a peak of 1,950 orders a minute. The report job got a request of 500m CPU and 1Gi of memory and finished in 22 minutes instead of 70.

The surprise was the bill. Many services had been requesting 2 CPUs while using 200m. After right sizing, total requests dropped by about 30%, the cluster autoscaler removed three nodes, and the monthly bill fell from ₹4.2 lakh to about ₹3.1 lakh.

> 💡 **What changed**
> 
> The code and the nodes were the same. What changed was that every container now told Kubernetes the truth about what it needed, so the scheduler could pack nodes sensibly and the kernel only stepped in when something was genuinely wrong.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: requests drive scheduling and cost; real usage does not reserve anything.
- Reality: a CPU limit slows a container; only memory over its limit gets it killed.
- Reality: high limits with low requests overcommit the node and invite evictions.
- Reality: values should be revisited after big releases and traffic changes.

**❌ Cons**

- Myth: Kubernetes places pods based on how busy each node currently is.
- Myth: going over a CPU limit crashes the pod.
- Myth: bigger limits are always safer.
- Myth: once you set resources they are done for good.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No requests at all | Pods become BestEffort and are evicted first | Always set CPU and memory requests |
| Memory limit far above request | Node overcommits and evicts neighbours at peak | Keep memory request equal to limit |
| Tight CPU limit on a busy service | Silent throttling and p99 latency spikes | Raise or remove the CPU limit and watch throttling |
| JVM heap equal to the container limit | Native memory pushes the pod over and it is OOMKilled | Use MaxRAMPercentage around 70 to 75 |
| Writing 512m for memory | The value means 0.512 bytes and the pod fails | Use Mi and Gi for memory |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Request vs limit? | Scheduler uses requests; kubelet and cgroups enforce limits |
| What happens over a CPU limit vs a memory limit? | CPU is throttled; memory leads to OOMKilled, exit code 137 |
| What are QoS classes? | Guaranteed, Burstable, BestEffort, how each is derived and eviction order |
| Pods are Pending but nodes look idle. Why? | Requests are booked high; compare Allocated resources with real usage |
| How do you pick values? | Measure p95 and peak over a week, add headroom, use VPA recommendations, monitor |

#### A weak answer and a strong one

> Requests are the minimum and limits are the maximum resources a pod can use.

> Requests are what the scheduler reserves on a node, and limits are what the kernel enforces through cgroups. Over a CPU limit the container is throttled; over a memory limit it is OOMKilled with exit code 137. I keep memory request equal to limit and size from a week of Prometheus data. At my last job that stopped nightly OOM restarts and let us remove three nodes.

The weak answer is not wrong, but it misses who uses each value and what actually happens at the edge. The strong one explains the mechanism and ends with a real result.

---

## 11. Try This Today

You can do this on your laptop for free with kind or minikube in about 30 minutes.

- **Create a cluster:** `kind create cluster` or `minikube start`.
- **Trigger an OOM kill:** run a pod from the `polinux/stress` image with a memory limit of `100Mi` and the args `--vm 1 --vm-bytes 150M`, then check `kubectl describe pod` for OOMKilled and exit code 137.
- **See QoS classes:** create three pods with no resources, with requests only, and with requests equal to limits, then list their `.status.qosClass`.
- **Test a LimitRange:** apply the LimitRange from section 6 to a namespace, create a pod without resources and run `kubectl get pod -o yaml` to see the defaults filled in.

---

## 12. Key Takeaways

- Requests are reservations the scheduler uses; limits are ceilings the kernel enforces.
- Over a CPU limit a container is throttled; over a memory limit it is OOMKilled with exit code 137.
- QoS classes come from your settings, and BestEffort pods are evicted first.
- Set memory request equal to limit, and size everything from real usage plus headroom.
- LimitRange and ResourceQuota stop new workloads from arriving without sane values.
- Next up is **Multi-Availability Zone Deployment (Concept)**, which shows how to spread these well sized pods across zones so one data centre failure does not take the service down.
