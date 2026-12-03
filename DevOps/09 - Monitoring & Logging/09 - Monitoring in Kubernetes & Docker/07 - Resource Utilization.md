# Resource Utilization

*Monitoring & Logging › Monitoring in Kubernetes & Docker*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-resource-utilization

Anvi ran the platform team at an edtech company in Pune that hosted online exams for colleges. Every month the finance team forwarded the AWS bill with the same question. The EKS cluster had grown to 38 m5.xlarge nodes, and compute alone cost about ₹6.2 lakh a month. Yet the Grafana dashboard showed average CPU usage across the cluster at just 11 percent.

The strange part was that the cluster still felt full. New pods sat in `Pending` during deploys, so the autoscaler kept adding nodes. And during evening exam slots, two services misbehaved. The exam API answered in 2.4 seconds at p99 even though its pods used only a third of their CPU, and the video transcode service was `OOMKilled` seven times on one Sunday evening. Students lost answers, and colleges called the support line.

Anvi suspected the problem was not the code. It was the gap between what each container asked for and what it actually used. This lesson walks through how Anvi measured that gap and closed it.

![Map of this topic. A black header node reads Resource Utilization and points to six parts. Used vs requested, the numbers that matter. Right sizing with p95, peaks and VPA. Requests and limits, throttling and OOMKills. Anvi's cluster, 38 nodes down to 22. Measuring it with kubectl top and PromQL. Interview questions, what they really ask.](../images/monitoring-logging-resource-utilization/1796024112301-221543049.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Resource Utilization Means

> 💡 **In one line**
> 
> Resource utilization is how much CPU and memory a container, pod or node actually uses, measured against what it requested, what it is limited to and what the machine can offer.

In a container platform there are always three numbers to keep apart. **Usage** is what the process consumes right now. **Requests** are what the pod reserved, and the scheduler treats that capacity as taken whether or not it is used. **Limits** are the hard ceiling the kernel enforces. Most capacity problems are a mismatch between these three.

This topic closes the loop on the golden signals you met earlier. Utilization tells you how busy a resource is. **Saturation** tells you how much work is waiting because the resource is busy, such as CPU throttling or memory pressure. Brendan Gregg's USE method asks for both, plus errors, for every resource.

> Anvi's cluster was 11 percent used and almost 90 percent requested. To the scheduler it was full.

---

## 2. Requests, Limits and What Happens When You Cross Them

CPU is measured in cores or millicores, where `1000m` is one core. Memory is measured in bytes, usually written as `Mi` or `Gi`. Here is how the exam API looked after Anvi fixed it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
  namespace: exams
spec:
  replicas: 6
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
          image: registry.example.com/exam-api:4.2.0
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*CPU request for scheduling, no CPU limit, and a memory limit equal to the memory request.*

![What requests and limits do. The pod spec, at the top, has requests and limits. Requests, in yellow, mean the scheduler reserves this much, and they are checked against node allocatable, so the pod fits or stays Pending. Limits, in yellow, mean cgroups enforce the ceiling. Going over the CPU limit means the container is throttled and requests slow down. Going over the memory limit means the container is OOMKilled with exit code 137, shown in black.](../images/monitoring-logging-resource-utilization/1796024113195-344305326.png)

*Requests decide where a pod runs. Limits decide what happens when it gets greedy.*

- **CPU over limit:** the Linux CFS quota pauses the container until the next 100 ms period. A 500m limit allows 50 ms of CPU time per period. A busy app with 4 threads can burn that in about 12 ms and then wait 88 ms, so latency jumps while average CPU looks low.
- **Memory over limit:** the kernel OOM killer ends the process. Kubernetes reports `OOMKilled` with exit code 137 and restarts the container.
- **Node under memory pressure:** the kubelet evicts pods, starting with BestEffort pods and then Burstable pods using more than their request.

| QoS class | When a pod gets it | Eviction order under pressure |
|---|---|---|
| Guaranteed | Every container sets CPU and memory requests equal to limits | Last |
| Burstable | At least one request or limit is set, but not Guaranteed | Middle, those above their requests go first |
| BestEffort | No requests or limits at all | First |

---

## 3. Quick Checks with kubectl top and docker stats

`kubectl top` reads live numbers from metrics-server, which EKS, AKS and GKE all support as an add on. The outputs below are from Anvi's cluster on EKS with m5.xlarge nodes; your numbers will differ.

```bash
kubectl top nodes
kubectl top pods -n exams --sort-by=cpu
```

```plaintext
NAME                                         CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)
ip-10-0-12-41.ap-south-1.compute.internal    412m         10%      5210Mi          35%
ip-10-0-14-87.ap-south-1.compute.internal    455m         11%      4980Mi          33%

NAME                         CPU(cores)   MEMORY(bytes)
transcode-7b9d5c8f6-lm2pq    940m         1870Mi
exam-api-6f8c9d7b5-4kq2x     188m         412Mi
exam-api-6f8c9d7b5-9wz7m     176m         398Mi
```

Now compare that with what the same node has *reserved*.

```bash
kubectl describe node ip-10-0-12-41.ap-south-1.compute.internal | grep -A 9 "Allocated resources"
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                3600m (91%)   6 (153%)
  memory             12Gi (82%)    14Gi (96%)
  ephemeral-storage  0 (0%)        0 (0%)
  hugepages-1Gi      0 (0%)        0 (0%)
  hugepages-2Mi      0 (0%)        0 (0%)
```

10 percent used, 91 percent requested. That single comparison explained the Pending pods and the extra nodes. On a plain Docker host, `docker stats --no-stream` gives a similar snapshot per container, with CPU %, MEM USAGE / LIMIT and MEM %.

```bash
kubectl describe pod transcode-7b9d5c8f6-lm2pq -n exams | grep -A 6 "Last State"
```

```plaintext
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Sun, 29 Nov 2026 19:02:11 +0530
      Finished:     Sun, 29 Nov 2026 19:14:48 +0530
    Ready:          True
    Restart Count:  7
```

> **Note**
> 
> kubectl top shows a moment, not a history. Never size a workload from one kubectl top run. Use Prometheus data over days.

---

## 4. Measuring Over Time with Prometheus

For history you need two sources in Prometheus: **cAdvisor** metrics from the kubelet for usage, and **kube-state-metrics** for requests and limits. The kube-prometheus-stack Helm chart installs both.

| Metric | Source | What it tells you |
|---|---|---|
| container_cpu_usage_seconds_total | cAdvisor | CPU seconds used; wrap in rate() to get cores |
| container_memory_working_set_bytes | cAdvisor | Memory the kernel cannot easily reclaim; what OOM and eviction care about |
| container_cpu_cfs_throttled_periods_total | cAdvisor | How many 100 ms periods the container was throttled |
| kube_pod_container_resource_requests | kube-state-metrics | Requested CPU and memory per container |
| kube_pod_container_resource_limits | kube-state-metrics | Limits per container |
| kube_node_status_allocatable | kube-state-metrics | What each node can offer to pods |

#### CPU used as a share of CPU requested, per pod

```plaintext
sum by (pod) (rate(container_cpu_usage_seconds_total{namespace="exams", container!=""}[5m]))
/
sum by (pod) (kube_pod_container_resource_requests{namespace="exams", resource="cpu"})
```

*PromQL. A value of 0.2 means the pod uses 20 percent of what it reserved.*

#### How often the exam API is throttled

```plaintext
sum by (pod) (rate(container_cpu_cfs_throttled_periods_total{namespace="exams", pod=~"exam-api.*"}[5m]))
/
sum by (pod) (rate(container_cpu_cfs_periods_total{namespace="exams", pod=~"exam-api.*"}[5m]))
```

```plaintext
{pod="exam-api-6f8c9d7b5-4kq2x"}  0.38
{pod="exam-api-6f8c9d7b5-9wz7m"}  0.41
```

*Result during the 7 PM exam slot, before the fix. Throttled in about 4 of every 10 periods.*

#### Cluster wide: requested vs actually used

```plaintext
sum(kube_pod_container_resource_requests{resource="cpu"}) / sum(kube_node_status_allocatable{resource="cpu"})
sum(rate(container_cpu_usage_seconds_total{container!=""}[5m])) / sum(kube_node_status_allocatable{resource="cpu"})
```

Use `container_memory_working_set_bytes` for memory, not `container_memory_usage_bytes`. The usage metric includes page cache that the kernel can drop, so it makes containers look closer to their limit than they really are.

---

## 5. Right Sizing: Turning Numbers into Requests

Right sizing is a loop, not a one time cleanup. Traffic changes, code changes, and the numbers drift.

![Right sizing loop in two rows and a final step. First row, left to right: measure 7 to 14 days of usage, then find p95 and peak for CPU and working set memory, highlighted in yellow. Second row: compare against requests and limits, then update requests with 20 to 30 percent headroom. Below that, in black, watch and repeat: throttling, OOMKills and latency.](../images/monitoring-logging-resource-utilization/1796024114071-613465665.png)

*Measure, compare, adjust, then watch. Repeat every few weeks or after big releases.*

| Setting | A common starting rule | Why |
|---|---|---|
| CPU request | p95 CPU over 7 to 14 days, plus some headroom | CPU is compressible; short bursts can borrow idle CPU |
| CPU limit | Often left unset for latency sensitive services | Avoids CFS throttling while idle cores sit unused |
| Memory request | Peak working set plus 20 to 30 percent | Memory is not compressible; too low means eviction or OOM |
| Memory limit | Equal to the memory request | Predictable behaviour and no surprise overcommit |

The Vertical Pod Autoscaler can do the measuring for you. In `Off` mode it only recommends, which is the safe way to start.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: exam-api
  namespace: exams
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: exam-api
  updatePolicy:
    updateMode: "Off"
```

```bash
kubectl describe vpa exam-api -n exams
```

```plaintext
  Recommendation:
    Container Recommendations:
      Container Name:  exam-api
      Lower Bound:
        Cpu:     120m
        Memory:  380Mi
      Target:
        Cpu:     230m
        Memory:  460Mi
      Uncapped Target:
        Cpu:     230m
        Memory:  460Mi
      Upper Bound:
        Cpu:     610m
        Memory:  720Mi
```

*Trimmed output after a week of exam traffic. Your values will differ.*

Do not run VPA in an automatic mode and the Horizontal Pod Autoscaler on the same CPU or memory metric for one Deployment. They fight each other. A common pattern is HPA on CPU for replica count and VPA in Off mode for sizing advice.

---

## 6. Anvi's Cluster, Fixed Properly

Anvi did not change everything at once. The work took three weeks, one namespace at a time.

1. **Baseline:** recorded cluster CPU requested at 89 percent and used at 11 percent, with 38 nodes.
2. **Collect history:** ran VPA in Off mode on 40 Deployments for 14 days alongside the PromQL queries above.
3. **Fix the exam API:** CPU request from 1000m to 250m based on p95, CPU limit removed. Throttling fell from 0.4 to zero and p99 dropped from 2.4 s to 310 ms.
4. **Fix transcode:** working set peaked at 2.3Gi against a 2Gi limit, so memory request and limit both went to 3Gi. Zero OOMKills since.
5. **Shrink the rest:** cut CPU requests on 31 over sized services, deploying a few per day and watching latency.
6. **Let the autoscaler work:** with requests now honest, Cluster Autoscaler removed idle nodes on its own.

| Measure | Before | After |
|---|---|---|
| Nodes | 38 | 22 |
| CPU requested of allocatable | 89% | 58% |
| CPU actually used | 11% | 21% |
| Exam API p99 | 2.4 s | 310 ms |
| Compute cost per month | about ₹6.2 lakh | about ₹3.6 lakh |

> 💡 **What changed**
> 
> No code was rewritten and no instance types changed. Anvi simply made the requests tell the truth. Once the scheduler saw real numbers, the waste and the slowness went away together.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying requests from another service | Nodes fill with reserved but idle capacity | Size each service from its own p95 and peak |
| Tight CPU limits on latency sensitive apps | CFS throttling raises p99 while average CPU looks low | Set CPU requests and watch the throttled periods ratio |
| Memory limit far above the request | Nodes overcommit and pods get evicted under pressure | Set memory limit equal to the request |
| Sizing from one kubectl top run | You miss the evening peak and get OOMKilled | Use 7 to 14 days of Prometheus history |
| Watching container_memory_usage_bytes | Page cache makes memory look nearly full | Use container_memory_working_set_bytes |
| No requests at all | Pods are BestEffort and evicted first | Always set CPU and memory requests |

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler places pods by requests, so a cluster can be full while CPU usage is low.
- Reality: CPU throttling can hurt latency even when average CPU is far below the limit.
- Reality: an OOMKill comes from the memory limit, not from high CPU or slow disks.
- Reality: right sizing is a repeated loop because traffic and code keep changing.

**❌ Cons**

- Myth: low CPU usage means the cluster has plenty of room.
- Myth: if average CPU is under the limit, the app is never slowed down.
- Myth: a pod that restarts with exit code 137 has a bug in its CPU usage.
- Myth: once requests are set correctly you never need to touch them again.

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Requests vs limits? | Requests drive scheduling and are reserved; limits are enforced by cgroups |
| What happens when a container exceeds its CPU or memory limit? | CPU is throttled by CFS quota; memory triggers an OOMKill with exit code 137 |
| Why is the cluster full but CPU usage low? | Requests are much higher than real usage; compare requested and used against allocatable |
| Which memory metric do you trust? | Working set, because usage includes reclaimable page cache |
| How do you right size a service? | Two weeks of p95 and peak, VPA in Off mode, headroom, gradual rollout, watch throttling and OOMKills |

#### A weak answer and a strong one

> I would check kubectl top and increase the limits if the pod is using too much.

> First I compare usage, requests and allocatable. If requests are far above p95 usage, nodes look full while they sit idle, so I lower requests from two weeks of Prometheus data and VPA recommendations. For latency issues I check the CFS throttled periods ratio before blaming code, and for exit code 137 I compare the peak working set with the memory limit. On my last cluster that cut nodes from 38 to 22.

The strong answer separates the three numbers, names real metrics and ends with a measured result. That shows the candidate has actually done the work.

---

## 10. Try This Today

Use minikube on your laptop. It is free and takes about 20 minutes. Save this as `memory-hog.yaml`; it asks for 250 MB while limited to 100Mi.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: memory-hog
spec:
  containers:
    - name: hog
      image: polinux/stress
      resources:
        requests:
          memory: 50Mi
        limits:
          memory: 100Mi
      command: ["stress"]
      args: ["--vm", "1", "--vm-bytes", "250M", "--vm-hang", "1"]
```

```bash
minikube start
minikube addons enable metrics-server
kubectl apply -f memory-hog.yaml
kubectl get pod memory-hog -w
kubectl describe pod memory-hog | grep -A 3 "Last State"
```

- **Step 1:** watch the pod restart and confirm *Reason: OOMKilled* and *Exit Code: 137*.
- **Step 2:** change `--vm-bytes` to 60M, recreate the pod and check it with `kubectl top pod memory-hog`.
- **Step 3:** run `kubectl describe node minikube` and compare Allocated resources with the kubectl top nodes numbers.
- **Step 4:** write down requested vs used for every pod in the kube-system namespace. Which ones would you resize?

---

## 11. Key Takeaways

- Keep three numbers apart: usage, requests and limits, all compared against node allocatable.
- The scheduler places pods by requests, so inflated requests waste nodes even when usage is low.
- CPU over the limit is throttled; memory over the limit is OOMKilled with exit code 137.
- Use Prometheus history, working set memory and the throttled periods ratio, not a single kubectl top run.
- Right size from p95 and peak with headroom, use VPA in Off mode for advice, and repeat the loop.
- This completes the **Monitoring & Logging** course. You can now collect metrics, logs and traces, alert on what matters, and use real usage data to keep systems fast and costs under control.
