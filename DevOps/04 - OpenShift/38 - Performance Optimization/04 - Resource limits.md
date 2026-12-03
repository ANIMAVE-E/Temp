# Resource limits

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-resource-limits-2

Harsh was an SRE at a quick commerce grocery app in Hyderabad. Every evening between 7 and 9 PM, people ordered dinner ingredients, and the `order-api` service on the company's OpenShift cluster took about 2,400 checkouts a minute. For three weeks the same complaint came in: the checkout button spun for two or three seconds, and about 4% of orders timed out. Product estimated the lost carts at roughly ₹14 lakh a week.

The dashboards looked calm. The 12 `order-api` pods averaged only 45% of their CPU limit, and memory sat well below the limit on the graph. The team did the usual thing and scaled to 20 pods. The cloud bill went up by about ₹1.1 lakh a month, and p99 latency only dropped from 1.9 seconds to 1.6 seconds. Then Harsh read one file inside a pod, `/sys/fs/cgroup/cpu.stat`, and saw that the pods were being frozen by the kernel in 38% of all scheduling periods. The limits were not a safety net. They were the bottleneck.

![Map of this topic. At the top is a black header node, Resource limits, pointing into a dashed box with six parts. CPU limits as quota, explained through 100 ms CFS periods. Measuring throttling with cpu.stat and PromQL. Memory limits, covering OOM kills and page cache. Sizing from data with oc set resources. Harsh at work, the 7 PM checkout lag. And interview questions, what they really ask.](../images/openshift-resource-limits-2/1796028821029-685347349.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Limit Does to Performance

> 💡 **In one line**
> 
> A resource limit is the hard ceiling on CPU or memory that a container can use, enforced by the Linux kernel through cgroups, so a CPU limit slows the container down by throttling it and a memory limit kills it when it goes over.

In the projects module you learnt what limits are. This module looks at them through a performance lens. A limit is not a hint to the scheduler like a request. The scheduler ignores limits when placing pods. The kubelet passes them to the container runtime, CRI-O on OpenShift, which writes them into the container's cgroup. From then on the kernel enforces them on every scheduling tick, whether the node is busy or idle.

That last part surprises people. A node can have 14 idle cores, and a container with a 1 core limit will still be stopped the moment it uses its share. Requests decide where a pod lands and what it is guaranteed. Limits decide where it stops, even when spare capacity is sitting right there.

|  | CPU limit | Memory limit |
|---|---|---|
| Kind of resource | Compressible: time can be shared | Incompressible: bytes cannot be taken back |
| cgroup v2 file | cpu.max (quota and period) | memory.max (bytes) |
| What happens at the limit | Threads are paused until the next period | Kernel reclaims cache, then OOM kills |
| Symptom you see | High latency, CPU graph looks fine | OOMKilled status, restarts climb |
| Used by the scheduler | No, only requests are | No, only requests are |

---

## 2. How a CPU Limit Becomes a Quota

The Linux Completely Fair Scheduler (CFS) enforces CPU limits with a quota per period. The default period is 100 ms. A limit of `1` core means 100 ms of CPU time in each 100 ms window. A limit of `500m` means 50 ms per window. The quota is shared by every thread in the container.

![How a CPU limit is enforced, top to bottom. limits.cpu: 1 in the Deployment YAML. The kubelet and CRI-O write cpu.max as 100000 100000 into the cgroup. Every 100 ms period allows 100 ms of CPU time, highlighted in yellow. Eight busy threads spend that budget in 12.5 ms. The container is throttled and all threads wait 87.5 ms for the next period, shown as the black final node.](../images/openshift-resource-limits-2/1796028821877-329623421.png)

*The quota is time across all threads, so many threads burn through it very fast.*

This is why Harsh's averages lied. The Spring Boot app ran Tomcat with up to 200 worker threads. During a burst of checkouts, eight threads would run at once on a 16 core node and finish the 100 ms budget in about 12.5 ms. For the remaining 87.5 ms every thread in the pod was paused. Requests that should take 40 ms took 140 ms or more, and the delays stacked up in the queue. Averaged over a minute, CPU use was still only 45% of the limit.

#### Reading the quota inside a pod

```bash
oc exec -n orders deploy/order-api -- cat /sys/fs/cgroup/cpu.max
```

*Recent OpenShift 4 releases run cgroup v2. The first number is the quota in microseconds and the second is the period.*

```plaintext
100000 100000
```

On an old cgroup v1 node, the same values live in `cpu.cfs_quota_us` and `cpu.cfs_period_us` under `/sys/fs/cgroup/cpu/`. A container with no CPU limit shows `max 100000` in `cpu.max`.

---

## 3. Measuring Throttling

CPU usage graphs show how much CPU was used. They do not show how often the container wanted more and was stopped. For that you read `cpu.stat`.

```bash
oc exec -n orders order-api-6d9f7c8b5d-2xkqp -- cat /sys/fs/cgroup/cpu.stat
```

*Run against one pod. The counters start when the container starts.*

```plaintext
usage_usec 8823411092
user_usec 7912003311
system_usec 911407781
nr_periods 412880
nr_throttled 157094
throttled_usec 6283760000
nr_bursts 0
burst_usec 0
```

- **nr_periods:** how many 100 ms periods the container was runnable in.
- **nr_throttled:** how many of those periods ended with the quota used up and threads paused.
- **throttled_usec:** total time spent paused, here about 6,284 seconds.

157,094 divided by 412,880 is 38%. More than one in three periods ended with the app frozen. Anything above a few percent on a latency sensitive service deserves a look.

#### Across all pods with Prometheus

OpenShift's built in monitoring stack scrapes cAdvisor metrics from every kubelet. In the web console go to **Observe** then **Metrics** and run this query:

```plaintext
sum by (pod) (rate(container_cpu_cfs_throttled_periods_total{namespace="orders", container="order-api"}[5m]))
/
sum by (pod) (rate(container_cpu_cfs_periods_total{namespace="orders", container="order-api"}[5m]))
```

*Fraction of periods throttled per pod over the last 5 minutes.*

For a quick check from the terminal, Harsh kept this small script, which loops over the pods and prints the ratio from `cpu.stat`:

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:-orders}"
for pod in $(oc get pods -n "$ns" -l app=order-api -o name); do
  read -r periods throttled < <(oc exec -n "$ns" "$pod" -- awk '/^nr_periods/{p=$2} /^nr_throttled/{t=$2} END{print p, t}' /sys/fs/cgroup/cpu.stat)
  if [ "$periods" -gt 0 ]; then
    echo "$pod throttled $((throttled * 100 / periods))% of periods"
  fi
done
```

*throttle.sh: prints the throttled percentage for each pod.*

```plaintext
pod/order-api-6d9f7c8b5d-2xkqp throttled 38% of periods
pod/order-api-6d9f7c8b5d-7mfwz throttled 41% of periods
pod/order-api-6d9f7c8b5d-k9q4c throttled 36% of periods
```

---

## 4. Memory Limits: Reclaim, Then OOM

Memory works differently. Bytes cannot be paused and handed back later, so when a container reaches `memory.max` the kernel first tries to free memory inside that cgroup, mostly by dropping page cache. If that is not enough, the OOM killer ends a process in the container.

![What happens at a memory limit, in two rows. First row: the app allocates heap, threads and buffers. memory.current reaches memory.max. The kernel reclaims memory by dropping page cache first, highlighted in yellow. Second row: the container is still over the limit with nothing left to reclaim, also yellow. The OOM killer kills the process. The container restarts, shows OOMKilled and RESTARTS goes up by one, shown as the black final node.](../images/openshift-resource-limits-2/1796028822647-188931917.png)

*Cache is dropped quietly. Only real working memory over the limit leads to a kill.*

Harsh found a second, quieter problem here. The memory limit was 1Gi, and the JVM had no heap setting, so it picked its own default. Under the evening load the working set touched the limit several times a night.

```bash
oc exec -n orders order-api-6d9f7c8b5d-2xkqp -- cat /sys/fs/cgroup/memory.events
```

```plaintext
low 0
high 0
max 1843
oom 6
oom_kill 6
oom_group_kill 0
```

`max 1843` means the cgroup hit its limit 1,843 times and the kernel had to reclaim. `oom_kill 6` means six times reclaim was not enough and a process was killed. Each kill meant a JVM restart of about 50 seconds with one pod fewer during peak.

> **Note**
> 
> Watch `container_memory_working_set_bytes`, not total usage, when sizing memory limits. Working set leaves out cache the kernel can drop easily, and it is the number the kubelet uses for eviction decisions.

---

## 5. Sizing Limits From Real Data

Good limits come from measurement under real load, not from copying another team's YAML. Harsh collected a week of peak data and then applied these rules:

- **Memory limit:** set it equal to the memory request, sized at the peak working set plus about 25% headroom. Equal values mean the scheduler reserves what the pod can actually use.
- **CPU request:** set it near the normal busy usage, so the scheduler places pods on nodes that can really serve them.
- **CPU limit:** set it well above the request so short bursts are not throttled, or leave it out on projects where the quota policy allows it.
- **Runtime settings:** tell the runtime about the limit. For Java use `-XX:MaxRAMPercentage` so the heap is a share of the container limit.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
  namespace: orders
spec:
  replicas: 12
  selector:
    matchLabels:
      app: order-api
  template:
    metadata:
      labels:
        app: order-api
    spec:
      containers:
        - name: order-api
          image: image-registry.openshift-image-registry.svc:5000/orders/order-api:2.14.0
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=70.0"
          resources:
            requests:
              cpu: "1"
              memory: 1536Mi
            limits:
              cpu: "3"
              memory: 1536Mi
```

*A 1 core request with room to burst to 3 cores, and a memory limit equal to the request. The heap gets 70% of 1536Mi, about 1075Mi, leaving room for threads, metaspace and buffers.*

For a quick change without editing YAML, `oc set resources` patches the Deployment and triggers a rollout:

```bash
oc set resources deployment/order-api -n orders -c order-api \
  --requests=cpu=1,memory=1536Mi --limits=cpu=3,memory=1536Mi
oc rollout status deployment/order-api -n orders
```

```plaintext
deployment.apps/order-api resource requirements updated
Waiting for deployment "order-api" rollout to finish: 4 out of 12 new replicas have been updated...
deployment "order-api" successfully rolled out
```

To confirm the new values on running pods, `oc adm top pods -n orders` shows live usage, and `oc describe pod` shows the requests and limits each pod got.

---

## 6. Project Guard Rails That Shape Limits

Cluster admins often enforce limits through a `LimitRange` in each project. If a container has no limit, the LimitRange fills one in. That is how many teams end up with a 500m CPU limit they never chose.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: orders-defaults
  namespace: orders
spec:
  limits:
    - type: Container
      default:
        cpu: "2"
        memory: 1Gi
      defaultRequest:
        cpu: 250m
        memory: 512Mi
      max:
        cpu: "4"
        memory: 4Gi
      maxLimitRequestRatio:
        cpu: "4"
```

*default fills in limits, defaultRequest fills in requests, max caps any single container, and maxLimitRequestRatio stops limits from being far above requests.*

A `ResourceQuota` with `limits.cpu` or `limits.memory` also matters. When such a quota exists, every new pod in the project must declare those limits or be rejected, so dropping CPU limits entirely is only possible when the quota does not count them. Check with `oc describe quota -n orders` and `oc describe limitrange -n orders` before you change anything.

---

## 7. Harsh's Evening, Replayed Properly

Here is the order Harsh followed once the cause was clear. The whole change went out on a Tuesday afternoon, well before the evening rush.

1. **Measure:** ran `throttle.sh` and the PromQL ratio, which showed 36% to 41% throttling on every pod during the 7 PM peak.
2. **Check memory too:** read `memory.events` and found 6 OOM kills in a week.
3. **Collect real usage:** peak working set was about 1.2Gi, and normal busy CPU was about 0.9 cores per pod.
4. **Check the guard rails:** the project LimitRange allowed up to 4 cores and a ratio of 4, so a 1 core request with a 3 core limit was allowed.
5. **Apply:** ran `oc set resources` with the new values and set `MaxRAMPercentage` to 70.
6. **Verify at peak:** that evening throttling fell below 2%, p99 dropped to 240 ms, and OOM kills stopped.
7. **Scale back:** a week later the team went from 20 pods back to 12, saving the extra ₹1.1 lakh a month.

> 💡 **What changed**
> 
> Harsh did not buy more nodes or rewrite the app. The pods simply stopped fighting their own ceilings. Latency problems that hide behind a calm CPU graph are very often CPU throttling, and the counters in cpu.stat prove it in seconds.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a pod can be throttled hard while its average CPU graph shows 40%.
- Reality: CPU limits are enforced even on an idle node with spare cores.
- Reality: hitting a CPU limit slows the app; hitting a memory limit kills it.
- Reality: adding replicas does not fix throttling inside each replica.

**❌ Cons**

- Myth: if average CPU is below the limit, the limit is not hurting you.
- Myth: limits only matter when the node is full.
- Myth: going over any limit gets the container killed.
- Myth: scaling out is always the cure for slow pods.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tight CPU limit on a multi threaded app | Bursts burn the quota in milliseconds and latency spikes | Give room above the request and watch nr_throttled |
| Memory limit lower than the JVM heap | Repeated OOMKilled restarts at peak | Set MaxRAMPercentage so the heap fits inside the limit |
| Sizing memory from total usage with cache | Limits get set far too high and waste nodes | Size from working set plus about 25% headroom |
| Accepting LimitRange defaults silently | Pods get limits nobody chose | Set explicit requests and limits for every container |
| Changing limits during the peak | A rolling restart removes capacity when you need it most | Change in a quiet window and verify at the next peak |

---

## 9. Interview Questions on This Topic

Performance rounds for OpenShift and Kubernetes roles nearly always include a throttling or OOM scenario.

| Question | What a strong answer includes |
|---|---|
| How is a CPU limit enforced? | CFS quota per 100 ms period in cpu.max, shared by all threads |
| Why is latency high but CPU usage low? | Throttling within periods; check nr_throttled in cpu.stat or the cAdvisor metrics |
| CPU limit vs memory limit behaviour? | CPU is compressible and throttled; memory is not, so reclaim then OOM kill |
| How do you pick memory limits for Java? | Working set plus headroom, limit equal to request, heap through MaxRAMPercentage |
| Can you remove CPU limits? | Often helps latency, but quotas on limits.cpu or LimitRange defaults may require them |

#### A weak answer and a strong one

> Limits stop a pod from using too many resources. If the app is slow, I would increase the limits or add more pods.

> A CPU limit becomes a CFS quota, for example 100 ms per 100 ms period for one core, shared across all threads. A busy multi threaded app can spend it in a few milliseconds and then freeze, so I check nr_throttled in cpu.stat or the throttled periods metric. On our order service throttling was 38%; we moved to a 1 core request with a 3 core limit, sized memory from working set, and p99 fell from 1.9 seconds to 240 ms.

The strong answer explains the mechanism, names the exact counters and finishes with measured numbers from real work.

---

## 10. Try This Today

You can see throttling with your own eyes in about 20 minutes on the free Developer Sandbox for Red Hat OpenShift, or on a local OpenShift Local (CRC) cluster.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: burner
spec:
  restartPolicy: Never
  containers:
    - name: burner
      image: registry.access.redhat.com/ubi9/ubi:latest
      command: ["bash", "-c", "for i in 1 2 3 4; do (while :; do :; done) & done; wait"]
      resources:
        requests:
          cpu: 100m
          memory: 64Mi
        limits:
          cpu: 200m
          memory: 128Mi
```

*burner.yaml: four busy loops inside a 200m CPU limit.*

- **Create the pod:** save the YAML as `burner.yaml` and run `oc apply -f burner.yaml`.
- **Read the quota:** `oc exec burner -- cat /sys/fs/cgroup/cpu.max` should show `20000 100000`.
- **Watch throttling:** run `oc exec burner -- cat /sys/fs/cgroup/cpu.stat` twice, a minute apart, and compare nr_periods with nr_throttled.
- **Compare usage:** `oc adm top pod burner` will show about 200m even though four loops want four cores.
- **Clean up:** `oc delete pod burner`.

---

## 11. Key Takeaways

- Limits are enforced by the kernel through cgroups; the scheduler only looks at requests.
- A CPU limit is a quota per 100 ms period shared by all threads, so bursts get throttled even on an idle node.
- nr_throttled in cpu.stat and the cAdvisor throttled periods metric reveal throttling that average CPU graphs hide.
- A memory limit triggers reclaim and then an OOM kill; size it from working set and make the runtime aware of it.
- LimitRange defaults and quotas on limits shape what you can set, so check them first.
- Next up is **QoS classes**, which shows how the way you set requests and limits decides which pods the node protects and which it evicts first under pressure.
