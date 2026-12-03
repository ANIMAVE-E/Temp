# CPU optimization

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cpu-optimization

Aadhya was the platform engineer on call at a food delivery company in Hyderabad. Every weekday between 12:30 and 2:00 PM, lunch orders jumped five times, and the `checkout-api` on their OpenShift cluster started to crawl. The p99 latency went from 180 ms to 1.9 seconds. Payment pages timed out, and support tickets about orders stuck at "Placing your order" piled up by the hundred.

The Grafana panel said the pods were using only 38% of their CPU limit, so nobody suspected CPU. The team did the usual thing and added capacity: 24 pods became 48, and 8 worker nodes became 13. The AWS bill grew by about ₹1.2 lakh a month and the latency barely moved. Aadhya had a feeling the problem was not how much CPU the cluster had, but how each pod was being allowed to use it. That feeling turned out to be right.

![Map of this topic. A black header node says CPU optimization and points to six parts. Requests and limits, weight versus quota. Spot throttling, cpu.stat and PromQL. Right size with VPA, recommendations first. Runtimes and HPA, JVM threads and scale out. Aadhya's lunch peak, 1.9 s back to 210 ms. Interview questions, what they really ask.](../images/openshift-cpu-optimization/1796028875944-106229509.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CPU Optimization Means on OpenShift

> 💡 **In one line**
> 
> CPU optimization on OpenShift is the work of giving every container a CPU request that matches what it really uses, a limit policy that does not throttle it at the worst moment, and a scaling rule that adds pods before CPU becomes the bottleneck, so you get low latency without paying for idle cores.

On OpenShift, CPU is measured in **cores** and **millicores**. `1000m` is one full core, `250m` is a quarter of a core. On AWS, Azure and GCP one core in a pod spec maps to one vCPU, which is usually one hyperthread of a physical core.

Optimization works in both directions. Ask for too little CPU and pods get starved or throttled, so users wait. Ask for too much and the scheduler reserves cores that sit idle, so you buy extra worker nodes for nothing. Aadhya's team was doing both at once.

---

## 2. How OpenShift Shares CPU Between Pods

OpenShift does not invent its own CPU scheduler. The kubelet and CRI-O on each node translate your pod spec into Linux **cgroup** settings, and the kernel's CFS scheduler enforces them. OpenShift 4.14 and later use cgroup v2 by default on new clusters, so the files below are the cgroup v2 ones.

![How a pod spec becomes CPU behaviour. A pod spec with a request of 500m and a limit of 1 CPU goes to the kubelet and CRI-O, which write the container cgroup. That splits into two yellow nodes: cpu.weight, which comes from the request, and cpu.max, which comes from the limit. cpu.weight leads to a white node: on a busy node, CPU is split by weight. cpu.max leads to a black node: when the quota is used up, the container is throttled until the next 100 ms period.](../images/openshift-cpu-optimization/1796028876754-849155243.png)

*The request and the limit end up as two very different kernel settings.*

- **Request:** used twice. The scheduler only places a pod on a node with enough unreserved CPU, and the kubelet turns the request into `cpu.weight`. Weight only matters when the node is busy: then CPU is shared in proportion to requests.
- **Limit:** turned into `cpu.max`, a quota per 100 ms period. A limit of 1 CPU means 100 ms of CPU time in every 100 ms window. Use it up early, and every thread in the container waits until the next window starts. That wait is **throttling**.
- **No limit:** the container can use any idle CPU on the node, but it still gets at least its weighted share when the node is busy.

Here is the catch Aadhya found. A Java service with 8 busy threads can burn 100 ms of quota in about 12 ms of wall clock time, then sit frozen for the remaining 88 ms. Averaged over a minute the pod looks calm. A single request that lands in the frozen part of the window waits, and at lunch, many requests did.

---

## 3. Measuring CPU and Spotting Throttling

#### Quick view from the CLI

```bash
oc adm top pods -n checkout -l app=checkout-api
oc adm top node -l node-role.kubernetes.io/worker
```

*`oc adm top` reads the metrics API. It shows a recent average, so short bursts are hidden.*

```plaintext
NAME                            CPU(cores)   MEMORY(bytes)
checkout-api-7d9f8b6c5d-2kqzt   412m         903Mi
checkout-api-7d9f8b6c5d-8hvmx   388m         876Mi
checkout-api-7d9f8b6c5d-tq4lw   441m         911Mi
NAME                                         CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-41-17.ap-south-1.compute.internal    3412m        43%    18211Mi         58%
ip-10-0-52-90.ap-south-1.compute.internal    2980m        38%    16120Mi         51%
```

#### The truth from the cgroup itself

You can read the kernel's own counters from inside any running container. This works even when you have no access to cluster monitoring.

```bash
oc exec -n checkout deploy/checkout-api -- cat /sys/fs/cgroup/cpu.max /sys/fs/cgroup/cpu.stat
```

```plaintext
100000 100000
usage_usec 48211934021
user_usec 44102330112
system_usec 4109603909
nr_periods 1284022
nr_throttled 539290
throttled_usec 91833204511
nr_bursts 0
burst_usec 0
```

The first line says the quota is 100000 microseconds per 100000 microsecond period, which is a limit of 1 CPU. Then divide `nr_throttled` by `nr_periods`: 539290 out of 1284022 is 42%. In 42% of all 100 ms windows, this container was frozen at some point. These counters are from Aadhya's pod after six days of uptime; yours will differ.

#### The same numbers across every pod

In the OpenShift web console, go to **Observe** and then **Metrics**, and run these PromQL queries against the built in Prometheus.

```plaintext
sum by (pod) (rate(container_cpu_usage_seconds_total{namespace="checkout", container!=""}[5m]))

sum by (pod) (increase(container_cpu_cfs_throttled_periods_total{namespace="checkout", container!=""}[5m]))
  /
sum by (pod) (increase(container_cpu_cfs_periods_total{namespace="checkout", container!=""}[5m]))
```

*The first query is real CPU use in cores. The second is the share of periods where the container was throttled.*

A throttle ratio above about 10% on a latency sensitive service is worth fixing. Use this flow to decide what to fix.

![Decision flow for a slow pod whose average CPU looks fine. Start at the black node, slow pod. First yellow question: are throttled periods above 10 percent? If yes, fix the limit: raise or remove it and cap thread counts. If no, second yellow question: is usage near the request on a busy node? If yes, fix the request: raise it or scale out with the HPA. If no, a grey node says it is not a CPU problem, so check garbage collection, I/O and the database.](../images/openshift-cpu-optimization/1796028877479-740954339.png)

*Throttling first, then contention, then look outside CPU.*

---

## 4. Right Sizing Requests With the Vertical Pod Autoscaler

Guessing requests is how Aadhya's team ended up with 500m everywhere. A better source is the **Vertical Pod Autoscaler**, installed on OpenShift through the VerticalPodAutoscaler Operator from OperatorHub. Run it in `Off` mode first: it watches real usage and recommends values without restarting anything.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: checkout-api-vpa
  namespace: checkout
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: checkout-api
  updatePolicy:
    updateMode: "Off"
```

*updateMode Off means recommend only. Nothing is evicted or changed.*

```bash
oc apply -f checkout-api-vpa.yaml
oc get vpa checkout-api-vpa -n checkout
oc get vpa checkout-api-vpa -n checkout -o jsonpath='{.status.recommendation.containerRecommendations[0].target}'
```

```plaintext
NAME               MODE   CPU    MEM          PROVIDED   AGE
checkout-api-vpa   Off    680m   1155651584   True       6d
{"cpu":"680m","memory":"1155651584"}
```

*Output after six days of real traffic. Memory is shown in bytes, about 1.1 GiB.*

The recommendation of 680m was far above the 500m request every pod had. Under the lunch load, nodes were packed with pods that asked for less than they used, so they fought over CPU by weight. Aadhya rounded the request up to 700m.

> **Note**
> 
> Let the VPA watch at least one full business cycle, including your peak hours, before trusting a recommendation. A recommendation built only from a quiet weekend will be too small.

---

## 5. Limits, Runtimes and Thread Counts

Now the limit. For latency sensitive services, many teams keep a memory limit but drop the CPU limit once requests are accurate. The pod is guaranteed its request under contention, and can borrow idle CPU during a burst instead of freezing. Keep CPU limits where you must hard cap a noisy tenant, or where a ResourceQuota on `limits.cpu` forces every pod to declare one.

The runtime inside the container matters just as much as the YAML around it.

| Runtime | What it sees in a container | What to set |
|---|---|---|
| Java 17 and later | The CPU limit if there is one; without a limit, every core on the node | -XX:ActiveProcessorCount to match the request, so GC and thread pools stay sane |
| Go 1.25 and later | GOMAXPROCS follows the CPU limit automatically | Older Go: set GOMAXPROCS yourself or use the automaxprocs library |
| Node.js | One main thread for your JavaScript | Requests above 1 CPU help little; scale out with more pods instead |
| Python with Gunicorn | Whatever worker count you configure | Workers roughly equal to requested cores, not node cores |

Without a CPU limit, a JVM on a 16 core worker would size its garbage collector and common thread pool for 16 cores while being guaranteed less than one. That is why the final deployment pins it to 2 processors.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: checkout
spec:
  replicas: 6
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      containers:
        - name: checkout-api
          image: image-registry.openshift-image-registry.svc:5000/checkout/checkout-api:2.14.0
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:ActiveProcessorCount=2"
          resources:
            requests:
              cpu: 700m
              memory: 1200Mi
            limits:
              memory: 1200Mi
```

*Request from the VPA, memory limit kept, CPU limit removed, JVM told how many cores to plan for.*

---

## 6. Scale Out Before CPU Runs Out

Right sized pods still run out of CPU if traffic grows five times. The **HorizontalPodAutoscaler** adds pods based on CPU use, and its percentage is measured against the *request*, not the limit. That is one more reason accurate requests matter: with a fake low request, the HPA panics early; with a fake high one, it reacts too late.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: checkout-api
  namespace: checkout
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: checkout-api
  minReplicas: 6
  maxReplicas: 30
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

```bash
oc apply -f checkout-api-hpa.yaml
oc get hpa -n checkout
```

```plaintext
NAME           REFERENCE                 TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
checkout-api   Deployment/checkout-api   cpu: 61%/70%   6         30        18         3d
```

*Captured at 1:15 PM on a weekday; 61% of a 700m request is about 427m per pod.*

Finally, protect the node itself. If system daemons and the kubelet compete with pods for CPU, everything slows down. On OpenShift, a `KubeletConfig` can size the reserved CPU and memory automatically from the node size.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: KubeletConfig
metadata:
  name: worker-auto-reserved
spec:
  autoSizingReserved: true
  machineConfigPoolSelector:
    matchLabels:
      pools.operator.machineconfiguration.openshift.io/worker: ""
```

*The Machine Config Operator rolls this out to the worker pool one node at a time.*

| Lever | Fixes | Watch out for |
|---|---|---|
| Accurate requests | Contention on busy nodes, bad scheduling | Needs real usage data from peak hours |
| Removing CPU limits | Throttling during bursts | Quotas on limits.cpu, noisy neighbours |
| Runtime thread settings | Runtimes sized for the whole node | Set per language, test under load |
| HPA on CPU | Sustained traffic growth | Percent is of the request, not the limit |
| Reserved system CPU | Kubelet and CRI-O starved by pods | Node rollout when the config changes |
| CPU manager static policy | Jitter for low latency workloads | Needs Guaranteed pods with whole cores |

---

## 7. Aadhya's Lunch Peak, Fixed Properly

Here is what Aadhya did over one week, with no new hardware.

1. **Measured throttling:** read `cpu.stat` in one pod and found 42% of periods throttled, then confirmed the same with the PromQL ratio across all pods.
2. **Collected real usage:** created a VPA in Off mode and let it watch five full lunch peaks.
3. **Fixed the request:** raised the CPU request from 500m to 700m, based on the 680m recommendation.
4. **Removed the CPU limit:** kept the memory limit at 1200Mi and dropped the 1 CPU limit.
5. **Tamed the JVM:** set `-XX:ActiveProcessorCount=2` so the garbage collector stopped planning for 16 cores.
6. **Added an HPA:** 6 to 30 replicas at 70% of the request, and enabled automatic reserved CPU on workers.

The next Monday lunch peak ran at a p99 of 210 ms. The HPA settled at 18 pods instead of the 48 that had been running all day, and the cluster autoscaler took the worker pool back down from 13 nodes to 9. The extra ₹1.2 lakh a month mostly disappeared, and the throttle ratio sat under 1%.

> 💡 **What changed**
> 
> Aadhya never added a single core. The CPU was already there. The pods were simply told the wrong story about it: too small a request for the scheduler, too tight a limit for the bursts, and a JVM that thought it owned the whole node.

---

## 8. Common Myths

**✅ Pros**

- Reality: average CPU hides throttling; check throttled periods, not just usage.
- Reality: more pods help only if each pod is allowed to use its CPU properly.
- Reality: CPU is compressible; a pod over its limit slows down, it is not killed.
- Reality: HPA percentages are measured against the request you set.

**❌ Cons**

- Myth: if CPU usage is under the limit, CPU cannot be the problem.
- Myth: adding replicas always fixes a slow service.
- Myth: a container that hits its CPU limit gets OOMKilled.
- Myth: the HPA compares usage with the CPU limit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying 500m to every service | Some pods starve, others waste cores | Use VPA recommendations per service |
| Tight CPU limit on a multi threaded app | Quota burns in milliseconds, then freezes | Raise or remove the limit, measure throttling |
| Forgetting the namespace LimitRange | A default CPU limit appears that nobody wrote | Check oc describe limitrange in the namespace |
| Trusting oc adm top alone | Short bursts are averaged away | Read cpu.stat or the throttle PromQL |
| Ignoring runtime thread counts | JVM or workers sized for the whole node | Set ActiveProcessorCount or worker counts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Request versus limit for CPU? | Request drives scheduling and cpu.weight; limit becomes a CFS quota per 100 ms period |
| What is CPU throttling? | Quota used up inside a period, threads wait; seen in nr_throttled and the cfs throttled metrics |
| CPU low but latency high. What next? | Check throttle ratio, then contention on the node, then GC and downstream calls |
| How do you pick CPU requests? | VPA in Off mode over a peak cycle, then round up and review |
| What does the HPA percentage mean? | Average usage as a share of the pod's CPU request |

#### A weak answer and a strong one

> If a pod is slow I increase its CPU limit or add more replicas until it gets better.

> I first check whether the pod is throttled, using nr_throttled over nr_periods in cpu.stat or the cfs throttled metrics in Prometheus. Requests decide scheduling and weight, limits become a 100 ms quota, so a multi threaded app can be throttled at 40% average use. In my last team we set requests from VPA recommendations, removed CPU limits on latency sensitive APIs, capped JVM processors and let an HPA at 70% of request handle the peak. p99 dropped from 1.9 s to 210 ms with fewer nodes.

The strong answer explains the mechanism, names the exact metric and ends with a measured result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local on your laptop. This takes about 15 minutes and shows throttling with your own eyes.

```bash
oc create deployment burn --image=registry.access.redhat.com/ubi9/ubi-minimal -- sha256sum /dev/zero
oc set resources deployment/burn --requests=cpu=100m --limits=cpu=200m
oc rollout status deployment/burn
oc exec deploy/burn -- cat /sys/fs/cgroup/cpu.max /sys/fs/cgroup/cpu.stat
```

*sha256sum on /dev/zero burns one full core forever, so a 200m limit throttles it constantly.*

- **Step 1:** run the commands, wait one minute, and run the last command again. Work out nr_throttled divided by nr_periods.
- **Step 2:** run `oc adm top pods` and note that usage sits near 200m, exactly the limit.
- **Step 3:** raise the limit to 1 CPU with `oc set resources`, let the new pod run a minute and compare the ratio.
- **Clean up:** `oc delete deployment burn` so you do not waste your sandbox quota.

---

## 12. Key Takeaways

- CPU requests drive scheduling and cpu.weight; CPU limits become a quota per 100 ms period.
- Average CPU can look fine while throttling freezes a pod many times a second.
- Measure with cpu.stat or the cfs throttled metrics before changing anything.
- Set requests from VPA recommendations, and drop CPU limits on latency sensitive services when policy allows.
- Tell runtimes how many cores they really have, and let an HPA at a share of the request handle peaks.
- Next up is **Memory optimization**, which covers the resource that cannot be throttled: when memory runs out, containers get OOMKilled instead of slowed down.
