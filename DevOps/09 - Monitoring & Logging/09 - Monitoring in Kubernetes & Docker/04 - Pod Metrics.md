# Pod Metrics

*Monitoring & Logging › Monitoring in Kubernetes & Docker*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-pod-metrics

Dhruv was a platform engineer at an edtech company in Pune. Every evening at 7 PM about 38,000 students joined live doubt solving classes, and every one of them connected through a service called `class-gateway`. It ran as 8 pods on Amazon EKS, each with a limit of 500m CPU and 512Mi memory, values someone had copied from a template two years earlier.

On a Monday the platform team had just added per node dashboards and disk alerts, so Dhruv felt safe. At 7:05 PM students started dropping out of classes. Nodes looked perfect: memory at 50%, CPU at 44%, disks at 30%. But inside the pods, two things were going wrong. Gateway containers kept hitting their memory limit and getting killed, 46 restarts in 25 minutes. The pods still alive were starved of CPU by their own limit, and p99 latency went from 140 ms to 2.3 seconds. Support got 1,900 tickets that night, and the company extended 1,200 subscriptions by a week as an apology.

The node layer was healthy. The trouble lived one layer up, inside each pod's own box of resources. Dhruv had no view of that box at all. This lesson builds it.

![Map of this topic. A black header node reads Pod Metrics and points to six parts in a dashed box, in two rows. First row: Usage versus limits, CPU and working set memory. Where data comes from, cAdvisor and kube-state-metrics. CPU throttling, the hidden slowdown. Second row: Pod state, phase, restarts and OOMKilled. Alerts per pod, OOM, throttling and pending. Interview questions, requests versus limits.](../images/monitoring-logging-pod-metrics/1796026183235-214604953.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Metrics Are

> 💡 **In one line**
> 
> Pod metrics describe each pod and its containers, how much CPU and memory they use compared with their requests and limits, how often they are throttled or killed, and what state Kubernetes says they are in, so you can see trouble inside a pod even when the node around it is healthy.

Every container in Kubernetes runs inside its own Linux cgroup. Requests tell the scheduler how much to reserve. Limits are a hard ceiling the kernel enforces. A pod can be in trouble against its own ceiling while the node has plenty of room, which is exactly what happened to Dhruv.

- **Usage metrics:** CPU seconds, memory working set, network bytes and filesystem use per container, measured from the cgroup.
- **Limit pressure:** CPU throttling and how close memory is to its limit.
- **State metrics:** pod phase, readiness, restart counts, last termination reason and container waiting reasons such as `CrashLoopBackOff`.

---

## 2. Where Pod Metrics Come From

![Where pod metrics come from. cAdvisor inside the kubelet gives container usage counters and feeds Prometheus, shown in black, which joins data on pod labels. kube-state-metrics, highlighted yellow, gives phase, restarts and limits and also feeds Prometheus. cAdvisor also feeds metrics-server in grey, which serves kubectl top and the HPA. Prometheus produces usage as a percentage of limit, highlighted yellow, one line per container.](../images/monitoring-logging-pod-metrics/1796026183954-598442555.png)

*Usage comes from the kubelet. Requests, limits and state come from the API server. Prometheus joins them.*

| Source | Key metrics | Notes |
|---|---|---|
| cAdvisor (inside the kubelet) | `container_cpu_usage_seconds_total`, `container_memory_working_set_bytes`, `container_cpu_cfs_throttled_periods_total` | Scraped from `/metrics/cadvisor` on each kubelet |
| kube-state-metrics | `kube_pod_status_phase`, `kube_pod_container_status_restarts_total`, `kube_pod_container_resource_limits` | Reads objects from the API server, no usage data |
| metrics-server | Current CPU and memory per pod | Feeds `kubectl top` and the HPA, keeps no history |

kube-prometheus-stack sets up scraping for both cAdvisor and kube-state-metrics, so after the install from the earlier lessons these series already exist in Prometheus.

---

## 3. A Quick Look With kubectl

Before opening Grafana, two commands tell you a lot. The outputs below are from Dhruv's cluster during the incident.

```bash
kubectl top pods -n live --containers --sort-by=memory | head -4
kubectl get pods -n live -l app=class-gateway
```

*`kubectl top` needs metrics-server. `--containers` splits each pod into its containers.*

```plaintext
POD                             NAME      CPU(cores)   MEMORY(bytes)
class-gateway-6b9f7c8d4d-k2x8p  gateway   499m         503Mi
class-gateway-6b9f7c8d4d-r7m4q  gateway   497m         488Mi
class-gateway-6b9f7c8d4d-9vtzn  gateway   500m         471Mi
NAME                             READY   STATUS             RESTARTS        AGE
class-gateway-6b9f7c8d4d-k2x8p   1/1     Running            6 (2m ago)      3d
class-gateway-6b9f7c8d4d-r7m4q   0/1     CrashLoopBackOff   7 (41s ago)     3d
class-gateway-6b9f7c8d4d-9vtzn   1/1     Running            5 (4m ago)      3d
```

*Trimmed to three of the eight pods. CPU sits at the 500m limit and memory is near 512Mi.*

```bash
kubectl describe pod class-gateway-6b9f7c8d4d-r7m4q -n live | grep -A6 'Last State'
```

```plaintext
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 23 Nov 2026 19:09:12 +0530
      Finished:     Mon, 23 Nov 2026 19:11:47 +0530
    Ready:          False
    Restart Count:  7
```

*Exit code 137 is 128 plus 9: the process got SIGKILL. With reason OOMKilled, the kernel killed it for crossing its memory limit.*

> **Note**
> 
> `kubectl top` and `describe` show only this moment. To know whether memory has been creeping up for a week, or how often throttling happens at 7 PM, you need the history in Prometheus.

---

## 4. Usage Against Requests and Limits

Raw usage means little on its own. 480Mi is fine with a 2Gi limit and a disaster with a 512Mi limit. Always compare usage with the pod's own requests and limits.

#### Memory working set as a share of the limit

```plaintext
sum by (namespace, pod, container) (
  container_memory_working_set_bytes{namespace="live", container!="", container!="POD"}
)
/
sum by (namespace, pod, container) (
  kube_pod_container_resource_limits{namespace="live", resource="memory"}
)
```

*PromQL. The filters drop pod level and pause container series so each line is one real container.*

Use **working set**, not total memory usage. Working set leaves out cache the kernel can reclaim, and it is the number the kubelet and `kubectl top` use. When it reaches the limit, the OOM killer steps in.

#### CPU usage and throttling

```plaintext
sum by (pod) (rate(container_cpu_usage_seconds_total{namespace="live", container="gateway"}[5m]))

sum by (pod) (rate(container_cpu_cfs_throttled_periods_total{namespace="live", container="gateway"}[5m]))
/
sum by (pod) (rate(container_cpu_cfs_periods_total{namespace="live", container="gateway"}[5m]))
```

*PromQL. The first query gives cores used per pod. The second gives the share of scheduler periods in which the container was throttled.*

A CPU limit is enforced by the Linux CFS scheduler in 100 ms periods. A 500m limit means 50 ms of CPU time per period. If the gateway burns its 50 ms in the first 30 ms of wall time, it waits for the rest of the period. Average usage can look moderate while requests pile up in those pauses. This is the hidden slowdown.

```plaintext
{pod="class-gateway-6b9f7c8d4d-k2x8p"}   0.61
{pod="class-gateway-6b9f7c8d4d-9vtzn"}   0.58
{pod="class-gateway-6b9f7c8d4d-x4bfw"}   0.64
```

*The throttling query at 7:10 PM, trimmed to three pods. Around 60% of periods were throttled.*

![What happens when a container hits its limit. A black node, Container hits its limit, leads to a yellow decision, Which resource? On the CPU branch, the container is throttled and waits for the next 100 ms period, which leads to slow responses, latency climbs, no restart. On the memory branch, the container is OOMKilled with exit code 137, which leads to a restart and then CrashLoopBackOff.](../images/monitoring-logging-pod-metrics/1796026184536-429710597.png)

*CPU limits make pods slow. Memory limits make pods die. Both need their own metric.*

| Signal | PromQL source | Healthy | Investigate |
|---|---|---|---|
| Memory vs limit | working set / limits | Under 80% at peak | Above 90%, or steady climb |
| CPU throttling | throttled periods / periods | Under 10% | Above 25% for latency sensitive apps |
| CPU vs request | usage / requests | Near 1 at peak | Far above (noisy) or far below (waste) |
| Restarts | increase of restarts_total | 0 per hour | Any steady increase |

---

## 5. Pod State Metrics

Usage tells you how a running pod behaves. State tells you whether it is running at all. kube-state-metrics turns each pod's status into series you can query.

```plaintext
increase(kube_pod_container_status_restarts_total{namespace="live"}[15m]) > 0

kube_pod_container_status_last_terminated_reason{namespace="live", reason="OOMKilled"} == 1

sum by (namespace) (kube_pod_status_phase{phase="Pending"}) > 0
```

*PromQL. Restarts in the last 15 minutes, containers whose last exit was an OOM kill, and pending pods per namespace.*

- **Restarts:** a counter per container. Use `increase` over a window, because the total since creation can be high from an old incident.
- **Last terminated reason:** OOMKilled, Error or Completed. It separates memory kills from crashes in your own code.
- **Phase Pending:** often means no node can fit the pod's requests, or an image cannot be pulled.
- **Waiting reason:** `kube_pod_container_status_waiting_reason` exposes CrashLoopBackOff and ImagePullBackOff.

---

## 6. Alerts Per Pod

kube-prometheus-stack already includes useful rules such as `KubePodCrashLooping` and `CPUThrottlingHigh`. Dhruv added rules aimed at the gateway's real risks.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: pod-health
  namespace: monitoring
  labels:
    release: monitoring
spec:
  groups:
    - name: pod.rules
      rules:
        - alert: ContainerMemoryNearLimit
          expr: |
            sum by (namespace, pod, container) (container_memory_working_set_bytes{container!="", container!="POD"})
            / sum by (namespace, pod, container) (kube_pod_container_resource_limits{resource="memory"}) > 0.9
          for: 10m
          labels:
            severity: warning
          annotations:
            summary: "{{ $labels.container }} in {{ $labels.pod }} is above 90% of its memory limit"
        - alert: ContainerOOMKilled
          expr: |
            increase(kube_pod_container_status_restarts_total[15m]) > 0
            and on (namespace, pod, container)
            kube_pod_container_status_last_terminated_reason{reason="OOMKilled"} == 1
          labels:
            severity: critical
          annotations:
            summary: "{{ $labels.container }} in {{ $labels.pod }} was OOMKilled"
        - alert: PodStuckPending
          expr: kube_pod_status_phase{phase="Pending"} == 1
          for: 15m
          labels:
            severity: warning
          annotations:
            summary: "{{ $labels.pod }} has been Pending for 15 minutes"
```

*pod-alerts.yaml. The `release` label must match your Helm release name.*

- **ContainerMemoryNearLimit:** warns before the OOM killer acts, while there is still time to raise the limit or find a leak.
- **ContainerOOMKilled:** joins a fresh restart with an OOM reason, so an old kill from last week does not fire forever.
- **PodStuckPending:** catches pods that cannot be scheduled, often because requests are larger than any node can offer.

---

## 7. Dhruv's Incident, Replayed Properly

The next morning Dhruv used a week of pod metrics instead of guesses.

1. **Measure real peaks:** `max_over_time` of gateway working set over 7 days showed peaks of about 610Mi at 7 PM, well above the 512Mi limit.
2. **Measure CPU:** peak usage was about 1.1 cores per pod for short bursts, with 60% throttling at a 500m limit.
3. **Right size:** memory request 700Mi and limit 900Mi; CPU request 600m and limit 1500m. Some teams drop CPU limits entirely and rely on requests, so follow your platform's policy.
4. **Add the alerts:** memory near limit, OOMKilled and throttling above 25% for the `live` namespace.
5. **Add a panel:** usage as a percentage of limit for every gateway container, next to restarts.
6. **Check the nodes:** bigger requests meant fewer pods per node, so the node group got one extra node.

> 💡 **What changed**
> 
> The code and the node count barely moved. What changed was that each pod was judged against its own box, its requests and limits, using a week of real data instead of a template copied two years ago.

At 7 PM the next Monday, 41,000 students joined. The gateway had zero restarts, throttling stayed under 5% and p99 latency held at 160 ms.

---

## 8. Common Myths

**✅ Pros**

- Reality: a pod can hit its own limit while the node is half empty. Node and pod metrics answer different questions.
- Reality: CPU limits cause throttling, which shows up as latency, not restarts. Watch the throttling ratio.
- Reality: working set is what matters for OOM kills. Total usage includes cache the kernel can reclaim.
- Reality: restart totals grow forever. Alert on the increase over a window.

**❌ Cons**

- Myth: if the node has free memory, no pod can be OOMKilled.
- Myth: a pod at 45% average CPU cannot be CPU starved.
- Myth: container_memory_usage_bytes is the best memory number.
- Myth: a high restart count always means a current problem.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying requests and limits from a template | Limits far from real usage cause kills or waste | Size from 7 days of peak working set and CPU |
| Graphing usage without limits | 480Mi looks fine until you see the 512Mi ceiling | Plot usage as a percentage of limit |
| Not filtering container="" | Pod level totals double count every container | Filter container!="" and container!="POD" |
| Ignoring throttling | Latency climbs with no error and no restart | Track throttled periods / periods |
| Alerting on restarts_total > 5 | Old restarts keep the alert firing for days | Use increase over 15 minutes |
| Watching only nodes | Pods die inside their own limits unseen | Add pod panels and per container alerts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do pod CPU and memory metrics come from? | cAdvisor in the kubelet for usage, kube-state-metrics for requests, limits and state |
| What does exit code 137 with OOMKilled mean? | SIGKILL from the kernel after the container crossed its memory limit |
| What is CPU throttling? | CFS limits CPU time per 100 ms period; once used up, the container waits, raising latency |
| Which memory metric do you alert on? | Working set as a share of the memory limit |
| How do you pick requests and limits? | From real peak usage over days, plus headroom, then verify with throttling and OOM alerts |

#### A weak answer and a strong one

> I check kubectl top pods and if memory is high I increase the limit.

> I look at container_memory_working_set_bytes against kube_pod_container_resource_limits, and the throttled period ratio for CPU, using a week of Prometheus data. I alert on memory above 90% of limit, fresh OOM kills and high throttling. Once a gateway had 46 OOM restarts at peak while nodes were half empty; sizing from real peaks took restarts to zero and p99 back to 160 ms.

The strong answer names the exact metrics, compares usage with limits, mentions throttling and backs it up with a real incident and its numbers.

---

## 11. Try This Today

Free on kind or minikube in about 30 minutes, with kube-prometheus-stack installed as in the earlier lessons.

- **Create a memory hog:** apply the Pod below. It tries to use 150M of memory with a 100Mi limit.
- **Watch it die:** run `kubectl get pod hog -w` and see OOMKilled and CrashLoopBackOff, then `kubectl describe pod hog` for exit code 137.
- **Query it:** in Prometheus, run the restarts and last terminated reason queries from section 5.
- **Throttle a pod:** run a busy loop with a 100m CPU limit and graph the throttling ratio from section 4.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: hog
spec:
  restartPolicy: Always
  containers:
    - name: hog
      image: polinux/stress
      command: ["stress"]
      args: ["--vm", "1", "--vm-bytes", "150M", "--vm-hang", "1"]
      resources:
        requests:
          memory: 50Mi
        limits:
          memory: 100Mi
```

*hog.yaml. Apply with `kubectl apply -f hog.yaml` and delete it when you are done.*

---

## 12. Key Takeaways

- Pod metrics judge each container against its own requests and limits, not against the node.
- Usage comes from cAdvisor in the kubelet; requests, limits and state come from kube-state-metrics.
- Memory at the limit means OOMKilled and exit code 137; CPU at the limit means throttling and slow responses.
- Use working set for memory, the throttled period ratio for CPU and increase over a window for restarts.
- Size requests and limits from a week of real peaks, then keep alerts on OOM kills, memory near limit and throttling.
- Next up is **Application Metrics**, which moves inside the container to the request rate, errors and latency your own code exposes.
