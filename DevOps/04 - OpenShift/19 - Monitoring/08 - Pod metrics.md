# Pod metrics

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-metrics

Anvi was the SRE for the checkout service at a food delivery startup in Bengaluru. Checkout was a Spring Boot app running as eight pods on Red Hat OpenShift Service on AWS in the Mumbai region. Between 8 PM and 9 PM the app handled about 70,000 orders, the busiest hour of the day.

For three Fridays in a row, dinner went badly. Pods restarted 31 times in that hour, p95 checkout latency jumped from 400 ms to 4.1 seconds, and about 2,100 orders failed at payment. The app logs showed nothing useful because each crashed container took its logs with it. The team's first instinct was to add more replicas. Anvi wanted to know *why* the pods were dying first, and pod metrics had the answer within ten minutes.

![Map of this topic. A black header node, Pod metrics, points to a dashed box with six parts. Where they come from: cAdvisor and pod state. Quick checks: top, describe and the console. Memory and OOMKilled: working set vs limit. CPU and throttling: limits that slow you. Alerts for your pods: rules in your namespace. Interview questions: what they really ask.](../images/openshift-pod-metrics/1796023698820-382355412.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Metrics Are

> 💡 **In one line**
> 
> Pod metrics are the per pod and per container measurements of CPU usage, memory working set, CPU throttling, network traffic, restarts and termination reasons, read next to the requests and limits that each container declares.

Cluster metrics tell you whether the platform has room. Node metrics tell you whether one machine is healthy. Pod metrics tell you how your own workload behaves inside the box you gave it, and whether that box is the wrong size.

Most pod problems are sizing problems. A memory limit that is too small gets the container killed. A CPU limit that is too small makes it slow without killing it. Requests that are too big waste cluster capacity. Pod metrics show all three.

---

## 2. Where Pod Metrics Come From

![Where pod metrics come from. A black node, the container cgroup with CPU, memory and throttling, feeds a yellow node, kubelet cAdvisor, which produces container_* metrics. A second black node, pod status with restarts and last state, feeds a yellow node, kube-state-metrics, which produces kube_pod_* metrics. Both feed a white node, prometheus-k8s, read through Thanos Querier, which feeds a black node, console Observe and the pod Metrics tab. cAdvisor also feeds a white node, metrics-server, live usage only, which feeds a black node, oc adm top pods, right now numbers.](../images/openshift-pod-metrics/1796023699572-420472842.png)

*Usage comes from cgroups through cAdvisor. Restarts, reasons, requests and limits come from kube-state-metrics.*

| Metric family | Source | Examples |
|---|---|---|
| Container usage | kubelet cAdvisor | `container_cpu_usage_seconds_total`, `container_memory_working_set_bytes` |
| Throttling | kubelet cAdvisor | `container_cpu_cfs_throttled_periods_total`, `container_cpu_cfs_periods_total` |
| Pod network | kubelet cAdvisor | `container_network_receive_bytes_total`, `container_network_transmit_bytes_total` |
| Requests and limits | kube-state-metrics | `kube_pod_container_resource_requests`, `kube_pod_container_resource_limits` |
| Health and restarts | kube-state-metrics | `kube_pod_container_status_restarts_total`, `kube_pod_container_status_last_terminated_reason` |

cAdvisor also reports a pod level series with an empty `container` label, which already adds up every container. Filter with `container!=""` when you sum by pod, or you count everything twice.

---

## 3. Quick Checks From the CLI and Console

These need only view access to the namespace. The outputs are from the checkout namespace during the 8 PM rush; your names and numbers will differ.

```bash
oc get pods -n checkout
oc adm top pods -n checkout --containers
oc describe pod checkout-7d9f8c6b5-2xkqp -n checkout
```

*get shows restarts, top shows live usage per container, describe shows why the last container stopped.*

```plaintext
NAME                       READY   STATUS             RESTARTS       AGE
checkout-7d9f8c6b5-2xkqp   1/1     Running            4 (6m12s ago)  2d
checkout-7d9f8c6b5-8lmwz   0/1     CrashLoopBackOff   5 (48s ago)    2d
checkout-7d9f8c6b5-c4vtn   1/1     Running            3 (11m ago)    2d
...

POD                        NAME       CPU(cores)   MEMORY(bytes)
checkout-7d9f8c6b5-2xkqp   checkout   499m         497Mi
checkout-7d9f8c6b5-c4vtn   checkout   500m         488Mi
...

    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
    Restart Count:  4
    Limits:
      cpu:     500m
      memory:  512Mi
    Requests:
      cpu:      250m
      memory:   512Mi
```

Three clues in one screen: memory at 497Mi against a 512Mi limit, CPU pinned at exactly the 500m limit, and a last termination reason of `OOMKilled` with exit code 137, which means the process was killed with signal 9.

In the web console, open the pod and select the **Metrics** tab for memory, CPU, file system and network graphs of that pod. **Observe**, **Dashboards** has a pod level dashboard too, and **Observe**, **Metrics** runs PromQL scoped to namespaces you can see.

---

## 4. The Pod Metrics Worth Knowing by Heart

| What | PromQL | Watch for |
|---|---|---|
| CPU cores per pod | `sum by (pod) (rate(container_cpu_usage_seconds_total{namespace="checkout",container!=""}[5m]))` | Flat at the CPU limit |
| Memory per pod | `sum by (pod) (container_memory_working_set_bytes{namespace="checkout",container!=""})` | A line that climbs and never drops |
| Memory against limit | `max by (pod, container) (container_memory_working_set_bytes{namespace="checkout",container!=""}) / max by (pod, container) (kube_pod_container_resource_limits{namespace="checkout",resource="memory"})` | Above 0.9 |
| Throttled share | `sum by (pod) (rate(container_cpu_cfs_throttled_periods_total{namespace="checkout",container!=""}[5m])) / sum by (pod) (rate(container_cpu_cfs_periods_total{namespace="checkout",container!=""}[5m]))` | Above about 0.25 on a latency sensitive app |
| Restarts in the last hour | `increase(kube_pod_container_status_restarts_total{namespace="checkout"}[1h])` | Anything above 0 |
| Killed for memory | `kube_pod_container_status_last_terminated_reason{namespace="checkout",reason="OOMKilled"} == 1` | Any result |

> **Note**
> 
> Use the working set, not container_memory_usage_bytes. Usage includes file cache the kernel can drop. The working set is what the kernel counts when it decides to OOM kill, and what the kubelet uses for eviction.

---

## 5. Memory: Working Set, Limits and OOMKilled

A memory limit is a hard wall enforced by the kernel through the container's cgroup. When the working set hits the limit and the kernel cannot reclaim enough, it kills the biggest process in that cgroup. The kubelet records `OOMKilled`, restarts the container and, after repeated crashes, backs off into `CrashLoopBackOff`.

For a JVM this needs care. The heap is only part of the memory. Metaspace, thread stacks, the code cache and direct buffers all live outside it. The checkout team had set `-Xmx450m` inside a 512Mi limit, leaving about 60 MiB for everything else. That was fine at lunch and fatal at dinner, when 200 busy threads and bigger payment buffers pushed non heap memory past the gap.

The memory query showed it clearly: every pod's working set climbed in a sawtooth up to 512Mi, dropped to zero at the kill, and started again.

---

## 6. CPU: Usage, Requests, Limits and Throttling

CPU behaves differently. A CPU limit is enforced by the kernel's CFS quota in periods of 100 ms. A 500m limit allows 50 ms of CPU time per period. When the container uses that up, it waits until the next period. Nothing is killed; everything just gets slower.

```plaintext
pod                          value
checkout-7d9f8c6b5-2xkqp     0.64
checkout-7d9f8c6b5-c4vtn     0.61
checkout-7d9f8c6b5-8lmwz     0.67
```

*The throttled share query from section 4 in Observe, Metrics at 8:20 PM. About two thirds of all periods were throttled.*

Throttling hurt checkout twice. Requests queued while the container waited for its next slice, and garbage collection pauses stretched, which also kept memory high for longer. The request of 250m was also wrong, since real usage at peak was close to 1 core.

![Failure flow, top to bottom. A black node, dinner traffic rises at the 8 PM order peak, leads to two white nodes in one row. Working set nears 512Mi, heap plus non heap. CPU hits the 500m limit every 100 ms period. The memory node leads to a yellow node: kernel OOM kill, exit code 137, restart. The CPU node leads to a yellow node: CFS throttling, slow garbage collection and requests. Both lead to a black node: failed and slow orders, p95 at 4.1 seconds.](../images/openshift-pod-metrics/1796023700333-997538561.png)

*Two sizing mistakes, two different symptoms: memory kills, CPU slows.*

> 💡 **Kill versus slow**
> 
> Memory is not compressible, so going over the limit kills the container. CPU is compressible, so going over the limit only throttles it. That is why OOMKilled shows up in pod status, while throttling hides until you query for it.

---

## 7. Anvi's Dinner Rush, Fixed Properly

1. **Measure a normal week:** took the p95 working set and CPU per pod across seven days from Prometheus: about 690 MiB and 0.9 cores at peak.
2. **Size memory with headroom:** set request and limit to 1Gi so the pod gets a predictable amount.
3. **Let the JVM follow the limit:** removed `-Xmx450m` and set `-XX:MaxRAMPercentage=60`, so the heap is about 614 MiB and non heap memory gets about 400 MiB.
4. **Fix CPU:** raised the CPU request to 1 core and, after agreeing with the platform team, removed the CPU limit so peaks borrow idle CPU instead of throttling.
5. **Alert on it:** added rules for OOM kills and memory near the limit in the checkout namespace.
6. **Re run the peak:** load tested at 1.5 times Friday traffic before the next weekend.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: checkout
spec:
  replicas: 8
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
          image: image-registry.openshift-image-registry.svc:5000/checkout/checkout:3.8.2
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=60"
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: "1"
              memory: 1Gi
            limits:
              memory: 1Gi
```

*JAVA_TOOL_OPTIONS is read by the JVM at start. Some clusters require CPU limits through a LimitRange; if yours does, set the limit well above peak usage.*

The next Friday the eight pods had zero restarts, throttled share stayed under 2%, and p95 checkout latency held at 380 ms through the peak. Failed orders at payment dropped from about 2,100 to 40, all of them declined cards.

---

## 8. Alerting on Your Own Pods

OpenShift ships alerts such as `KubePodCrashLooping` and `KubePodNotReady`, but the platform rules are scoped to platform namespaces like `openshift-*`. Your app namespaces need their own rules. With user workload monitoring enabled, a `PrometheusRule` in your namespace can use these platform pod metrics for that namespace.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: checkout-pod-health
  namespace: checkout
spec:
  groups:
    - name: checkout-pods
      rules:
        - alert: CheckoutContainerOOMKilled
          expr: |
            increase(kube_pod_container_status_restarts_total{namespace="checkout"}[15m]) > 0
            and on (namespace, pod, container)
            kube_pod_container_status_last_terminated_reason{namespace="checkout", reason="OOMKilled"} == 1
          labels:
            severity: warning
          annotations:
            summary: "{{ $labels.pod }} was OOMKilled in the last 15 minutes"
        - alert: CheckoutMemoryNearLimit
          expr: |
            max by (pod, container) (container_memory_working_set_bytes{namespace="checkout", container!=""})
            /
            max by (pod, container) (kube_pod_container_resource_limits{namespace="checkout", resource="memory"})
            > 0.9
          for: 10m
          labels:
            severity: warning
          annotations:
            summary: "{{ $labels.pod }} is above 90 percent of its memory limit"
```

*The first rule catches a kill right after it happens. The second warns before the next one.*

Enabling user workload monitoring and writing richer rules each get their own topics later in this module.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: more replicas with the same wrong limits just means more pods getting killed.
- Reality: CPU throttling can make an app slow while CPU graphs look modest.
- Reality: the JVM heap is only part of a Java container's memory.
- Reality: developers can read pod metrics for their own namespaces without cluster admin rights.

**❌ Cons**

- Myth: scaling out fixes pods that keep restarting.
- Myth: if a pod is not using much CPU, CPU cannot be the problem.
- Myth: setting -Xmx just under the limit is safe.
- Myth: only the platform team can see pod metrics.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Watching container_memory_usage_bytes | Cache makes pods look closer to the limit than they are | Watch container_memory_working_set_bytes |
| Summing without container!="" | Pod totals come out doubled | Filter out the pod level series |
| Reading app logs after an OOM kill | The killed container's logs are gone | Use oc logs --previous and pod metrics |
| Copying requests from a template | Waste or starvation across the cluster | Size from a week of p95 usage |
| Relying on platform alerts for app namespaces | Crash loops go unnoticed | Write a PrometheusRule in your namespace |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does exit code 137 with OOMKilled mean? | Container hit its memory limit, kernel sent SIGKILL, kubelet restarted it |
| Working set vs memory usage? | Usage includes reclaimable cache; working set drives OOM kills and eviction |
| What is CPU throttling and how do you see it? | CFS quota per 100 ms period; throttled periods divided by total periods |
| Why can a Java pod be OOMKilled with a heap below the limit? | Metaspace, threads, code cache and direct buffers live outside the heap |
| How do you right size a pod? | p95 usage over a representative week, headroom, request equals limit for memory |

#### A weak answer and a strong one

> If pods keep restarting I would increase the number of replicas and maybe give them more memory.

> I would check oc describe pod for the last terminated reason. OOMKilled with exit code 137 means the working set hit the limit, so I compare container_memory_working_set_bytes with kube_pod_container_resource_limits. I also check throttled periods, because CPU limits slow a pod without killing it. On a Spring Boot service we replaced a fixed -Xmx with MaxRAMPercentage, set memory to 1Gi and removed a tight CPU limit, and restarts went from 31 an hour to zero.

The strong answer reads the evidence before acting, separates memory from CPU and ends with numbers.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift gives you a namespace with monitoring already on. Red Hat OpenShift Local works too.

- **Deploy:** run `oc create deployment stress --image=quay.io/fedora/fedora:latest -- sleep infinity` and set limits with `oc set resources deployment/stress --limits=memory=128Mi,cpu=200m`.
- **Watch:** open the pod's Metrics tab and run the memory and throttling queries from section 4 in Observe, Metrics.
- **Throttle it:** use `oc rsh` into the pod and run `timeout 60 sh -c 'while :; do :; done'`, then watch CPU flatten at 200m and throttled share rise.
- **Kill it:** run `oc create deployment hog --image=quay.io/fedora/fedora:latest -- tail /dev/zero` and give it `--limits=memory=128Mi` with oc set resources. tail waits for a newline that never comes and keeps growing. Within seconds `oc describe pod` shows OOMKilled and exit code 137. Delete both Deployments when done.

---

## 12. Key Takeaways

- Pod metrics come from cAdvisor for usage and throttling and from kube-state-metrics for restarts, reasons, requests and limits.
- Compare container_memory_working_set_bytes with the memory limit; OOMKilled and exit code 137 mean the limit was hit.
- CPU limits throttle instead of kill, so query throttled periods for latency sensitive apps.
- For Java, size the heap as a percentage of the limit and leave room for non heap memory.
- Platform alerts cover platform namespaces, so write your own PrometheusRule for app pods.
- Next up is **Application metrics**, which moves from what the container uses to what your code reports, such as requests, errors and latency.
