# Memory-based scaling

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-memory-based-scaling

Aarav was a DevOps engineer at an edtech company in Pune that publishes board exam results for coaching institutes. On result day at 2 PM, about 1.8 lakh students tried to download their PDF marksheets within half an hour. The report service ran on OpenShift as three Java pods with a 1 GiB memory limit, and every PDF needed around 150 MB while it was being built. The pods were OOMKilled 37 times in 40 minutes, and downloads failed for most of that window.

The next morning Aarav added a HorizontalPodAutoscaler on memory with a 75% target and a maximum of 12 pods. The following result day it worked: the service scaled out and nothing crashed. Then a different problem showed up. Traffic dropped to almost nothing by evening, yet the service stayed at 12 pods for nine days, holding three extra worker nodes and costing about ₹42,000 for no work at all. This lesson explains both halves of that story.

![Map of this topic. A black header node, Memory-based scaling, points to six parts in a dashed box. Working set, what gets measured. Good and bad fits, does memory follow load. Setting it up, memory plus CPU. Stuck at max, why it never shrinks. Watching it, top, hpa and OOMKilled. Interview questions, what they really ask.](../images/openshift-memory-based-scaling/1796032629452-1444579.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Memory-Based Scaling Actually Is

> 💡 **In one line**
> 
> Memory-based scaling is a HorizontalPodAutoscaler that adds or removes pod replicas to keep the average memory use of the pods near a target, usually a percentage of each container's memory request.

It uses the same HPA controller, the same `autoscaling/v2` API and the same replica formula as CPU-based scaling. Only the metric changes from `cpu` to `memory`. The difference is in behaviour. CPU rises and falls within seconds as requests come and go. Memory often rises quickly and then stays high long after the work is done, because runtimes and caches like to keep what they have allocated.

So memory is a useful signal only when memory truly follows load. For Aarav's report service it did on the way up, because every PDF in progress held real memory. It did not on the way down, and that was the trap.

---

## 2. What the HPA Actually Measures

The kubelet reports each container's **working set**: memory the container is actively using, including recently used file cache, minus cache that the kernel can easily reclaim. The kubelet also uses this number when it decides which pods to evict under memory pressure, so it is a sensible thing to scale on. Utilization is the working set divided by the memory request.

| Memory request | Working set | Utilization | Against a 75% target |
|---|---|---|---|
| 1Gi | 768Mi | 75% | On target, no change |
| 1Gi | 870Mi | About 85% | Scale up |
| 1Gi | 400Mi | About 39% | Scale down, after the window |
| 2Gi | 870Mi | About 42% | Probably scale down |
| Not set | 870Mi | Unknown | HPA cannot act on memory |

The formula is the one you already know: `ceil(currentReplicas x current / target)`. Three pods averaging 85% against a 75% target give ceil(3 x 85 / 75) = ceil(3.4) = 4 pods. The 10% tolerance, the 15 second loop and the 300 second scale down window all apply just as they do for CPU.

> **Note**
> 
> Memory is not compressible. When CPU runs short, a container slows down. When memory runs past the limit, the kernel kills the process with exit code 137. That makes memory headroom more urgent than CPU headroom.

---

## 3. Setting It Up Hands On

Here is the report service as Aarav fixed it. Each container has a memory request for the HPA to measure against, a limit 50% higher for safety, a cap on concurrent reports, and JVM flags that size the heap from the container limit and let G1 hand unused memory back to the operating system.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-api
  namespace: results
spec:
  selector:
    matchLabels:
      app: report-api
  template:
    metadata:
      labels:
        app: report-api
    spec:
      containers:
        - name: report-api
          image: image-registry.openshift-image-registry.svc:5000/results/report-api:4.2.0
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=70 -XX:G1PeriodicGCInterval=60000"
            - name: MAX_CONCURRENT_REPORTS
              value: "4"
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1536Mi
```

*MaxRAMPercentage sizes the heap from the container limit. G1PeriodicGCInterval, in milliseconds, lets an idle JVM return unused heap.*

The HPA uses two metrics. Memory catches the PDF bursts, and CPU covers ordinary request load.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: report-api
  namespace: results
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: report-api
  minReplicas: 3
  maxReplicas: 12
  metrics:
    - type: Resource
      resource:
        name: memory
        target:
          type: Utilization
          averageUtilization: 75
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
```

*With two metrics, the HPA computes a replica count for each and uses the highest.*

- **name: memory:** the built in memory metric, read from the resource metrics API like CPU.
- **averageUtilization: 75:** a percentage of the memory request. Keep it well under the point where limits would be hit.
- **Request and limit:** the request is the ruler for the HPA, and the limit is the hard ceiling that triggers OOM kills.
- **maxReplicas: 12:** check that the namespace quota covers 12 pods at 1Gi requests, which is 12 GiB.

If you prefer to think in absolute sizes, the `AverageValue` form targets a fixed amount per pod instead of a percentage:

```yaml
  metrics:
    - type: Resource
      resource:
        name: memory
        target:
          type: AverageValue
          averageValue: 800Mi
```

*Aim for an average of 800Mi per pod, whatever the request is.*

```bash
oc apply -f report-api-hpa.yaml -n results
oc get hpa report-api -n results
```

*Apply the HPA from Git, then confirm both metrics show real numbers.*

---

## 4. Watching It Work

These outputs come from an OpenShift 4.18 cluster on result day afternoon; your numbers will differ. The TARGETS column lists every metric.

```plaintext
NAME         REFERENCE               TARGETS                        MINPODS   MAXPODS   REPLICAS   AGE
report-api   Deployment/report-api   cpu: 41%/60%, memory: 86%/75%  3         12        6          21h
```

#### Per container memory

```bash
oc adm top pods -n results -l app=report-api --containers
```

```plaintext
POD                          NAME         CPU(cores)   MEMORY(bytes)
report-api-7b5d9c6f4-4nqzr   report-api   214m         902Mi
report-api-7b5d9c6f4-8kd2t   report-api   198m         871Mi
report-api-7b5d9c6f4-j6wpl   report-api   225m         889Mi
```

#### Was a pod OOMKilled?

```bash
oc get pod report-api-7b5d9c6f4-4nqzr -n results -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}{"\n"}'
```

```plaintext
OOMKilled
```

In the console, **Observe** then **Metrics** lets you graph the same number over time with the PromQL query `container_memory_working_set_bytes{namespace="results",container="report-api"}`. A line that climbs during load and never comes back down is the warning sign for the next section.

---

## 5. When Memory Is a Good Signal

Ask one question before you scale on memory: when the load goes away, does the memory go away too?

| Workload | Does memory follow load? | Fit for memory HPA |
|---|---|---|
| PDF, image or video processing | Yes, each job holds memory while it runs | Good, with a cap on concurrent jobs |
| Python or Node.js API with large request bodies | Mostly, if objects are freed after each request | Reasonable, together with CPU |
| Java service with a fixed large heap | No, the heap stays committed | Poor unless the JVM returns memory |
| In-memory cache or session store | No, memory grows with data, not traffic | Poor, scale on traffic instead |
| App with a memory leak | No, it only grows | Harmful, the HPA hides the leak |

If memory is the wrong signal, there are better tools. The Vertical Pod Autoscaler can recommend the right memory request per pod. Custom metrics such as queue depth or requests per second, covered in the next topic, track load directly.

---

## 6. Why It Refuses to Scale Down

Aarav's 12 idle pods had two causes working together. First, the JVM. After result day, garbage collection freed the PDF objects inside the heap, but the JVM kept that memory committed for later use. From the kernel's point of view the container still used about 85% of its request.

![Why memory stays high, in two rows. Top row: result day load means reports fill the heap. Garbage collection frees objects inside the heap. The JVM keeps memory committed and does not return it, highlighted in yellow. Bottom row: the working set stays near 85%, in yellow. The HPA sees busy pods and does not scale down. The result is 12 idle pods for 9 days, shown in black.](../images/openshift-memory-based-scaling/1796032630937-385367195.png)

*Freeing objects inside the heap is not the same as giving memory back to the operating system.*

Second, the multi metric rule. With more than one metric, the HPA works out a replica count for each one and uses the highest. CPU was down at 8% and wanted 3 pods, but memory still wanted 12, so 12 won every 15 seconds.

![How the HPA combines two metrics, in two rows. Top row: the memory metric at 85% against a 75% target, in yellow, wants 12 replicas. The CPU metric at 8% against a 60% target wants 3 replicas. Bottom row: the HPA takes the highest, 12 replicas, in yellow, and stays at 12 until every metric agrees, shown in black.](../images/openshift-memory-based-scaling/1796032630110-215220352.png)

*Scaling up needs one metric to ask. Scaling down needs all of them to agree.*

> 💡 **The real lesson**
> 
> Memory-based scaling is honest only when memory goes down after the work is done. Before you trust it, watch a pod's working set for an hour after a load test. If the line stays flat at the top, fix the runtime or pick another signal.

---

## 7. Aarav's Fix, Step by Step

1. **Prove the pattern:** a one hour load test showed the working set rising to 900Mi and staying there for hours after the test ended.
2. **Let the JVM give memory back:** `-XX:G1PeriodicGCInterval=60000` made an idle JVM run periodic collections and uncommit unused heap.
3. **Size the heap from the limit:** `-XX:MaxRAMPercentage=70` leaves room for metaspace, threads and native buffers under the 1536Mi limit.
4. **Cap the work per pod:** at most 4 reports in progress per pod, so one pod can no longer reach its limit by itself.
5. **Scale on two metrics:** memory at 75% and CPU at 60%, min 3 and max 12, stored in Git.
6. **Verify the shrink:** after the next result day the working set fell to about 420Mi within 20 minutes of the peak, and the HPA settled back at 3 pods by evening.

Zero OOM kills that afternoon, and the extra worker nodes were gone the same night.

---

## 8. Common Myths

**✅ Pros**

- Reality: a memory HPA spreads load across pods; one pod can still hit its own limit.
- Reality: freed heap objects do not lower the working set unless the runtime returns memory.
- Reality: memory works best as a second metric alongside CPU or a load metric.
- Reality: a growing line means a leak or cache; the fix is in the code, not more pods.

**❌ Cons**

- Myth: a memory HPA makes OOM kills impossible.
- Myth: garbage collection always makes memory usage drop.
- Myth: memory alone is a reliable scaling signal for any app.
- Myth: if memory keeps growing, raising maxReplicas solves it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No memory request | TARGETS shows unknown for memory | Set a realistic memory request on every container |
| Target close to the limit | Pods get OOMKilled before new pods are ready | Keep the target well below the limit |
| Memory HPA on a fixed JVM heap | Scales up once and never comes down | Let the JVM uncommit memory, or use another signal |
| Mixing Mi and M | 800M is about 763Mi, so targets are off | Use Mi and Gi consistently |
| Scaling to hide a leak | Replicas climb until quota runs out | Find the leak with heap dumps and fix it |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because the obvious answer is often wrong.

| Question | What a strong answer includes |
|---|---|
| Which memory number does the HPA use? | Container working set as a percentage of the memory request |
| Why might a memory HPA never scale down? | Runtimes keep memory committed, caches grow, and the highest metric wins |
| Does a memory HPA prevent OOM kills? | No, it adds pods; each pod still needs a safe limit and bounded work |
| CPU or memory for a Java API? | Usually CPU or a load metric, memory only if the heap returns memory |
| How are multiple metrics combined? | Each gives a replica count, the HPA uses the highest |

#### A weak answer and a strong one

> I would add memory to the HPA so that when memory goes high, more pods are created and the app does not crash.

> I first check whether memory follows load, by watching the working set after a load test. If it drops, I scale on memory as a percentage of the request together with CPU, knowing the HPA uses the highest metric. If it stays flat, as with a JVM that keeps its heap, I fix the runtime or scale on requests per second instead. On a report service we capped concurrent jobs per pod, enabled periodic G1 collections and went from 37 OOM kills to zero, and back to 3 pods by evening.

The strong answer tests the assumption first, explains the multi metric rule and proves it with a measured result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. Plan about 30 minutes.

- **Deploy:** create a small Python or Node.js app that allocates a 50 MB list per request and frees it afterwards, with a 256Mi memory request and a 384Mi limit.
- **Autoscale:** apply an HPA with a memory target of 70% and a CPU target of 60%, min 1 and max 4.
- **Load it:** send requests in a loop and watch `oc get hpa -w` and `oc adm top pods --containers`.
- **Observe the shrink:** stop the load and note how long the working set takes to fall and when the HPA scales back down. Then change the app to keep the lists in a global variable and see the HPA get stuck at max.

---

## 12. Key Takeaways

- Memory-based scaling uses the same HPA and formula as CPU, measured as working set over the memory request.
- It fits workloads whose memory rises and falls with in-progress work, such as PDF or image processing.
- Runtimes that keep memory committed, caches and leaks make a memory HPA scale up and never come down.
- With several metrics, the HPA uses the highest replica count, so one stuck metric blocks scale down.
- Bounded work per pod and safe limits still matter, because an HPA does not stop a single pod from being OOMKilled.
- Next up is **Custom metrics**, which shows how to scale on signals like requests per second or queue depth that follow load directly.
