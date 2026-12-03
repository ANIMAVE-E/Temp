# Performance issues

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-performance-issues

Kartik is an SRE at a quick commerce company in Hyderabad. The checkout service runs on an OpenShift 4.17 cluster with 12 worker nodes. On a Saturday sale at 8 PM, orders jumped from about 900 to 2,700 a minute. Checkout p99 latency went from 220 ms to 3.1 seconds, and 11% of checkouts timed out. The business team later put the loss at around ₹18 lakh in 40 minutes.

The Grafana board said the worker nodes were only at 45% CPU, so the team assumed the cluster was fine and blamed the payment gateway. Then someone added four more worker nodes, which cost money and changed nothing. The pods were still slow on half empty machines.

The real cause was one line of YAML: a CPU limit of `500m` on a Java service running 16 request threads. The pods were being throttled by the kernel for most of every 100 ms. This lesson shows how to find causes like that layer by layer, with commands and metrics instead of guesses.

![Map of this topic. A black header node reads Performance issues and points to six parts. Where slowness lives: pod, node and control plane. First checks: oc adm top and describe. CPU throttling: limits and CFS quota. Memory and nodes: OOMKilled and pressure. etcd and API server: fsync and request latency. Interview questions: what they really ask.](../images/openshift-performance-issues/1796028765298-836846643.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Performance Issue Really Is

> 💡 **In one line**
> 
> A performance issue is when workloads on OpenShift still work but too slowly, because some layer between the request and the hardware (pod limits, the node, network and storage, or the control plane) cannot keep up with the load.

Outages are loud: pods crash, routes return 503. Performance problems are quiet. Everything is green, but latency creeps up, `oc` commands take five seconds, or builds that took 4 minutes now take 15. The skill is to measure each layer and find the one that is actually saturated, before anyone spends money on more nodes.

OpenShift helps here because monitoring is built in. Prometheus, Alertmanager and the dashboards under **Observe** in the web console come with every cluster, so CPU, memory, throttling and etcd metrics are already being collected.

---

## 2. Where Slowness Lives

![A top to bottom chain of layers. A black node at the top says request is slow, p99 latency jumps. Below it the pod layer, highlighted in yellow: throttling, heap and garbage collection. Then the node layer: CPU, memory and disk pressure. Then network and storage: router, IOPS and latency. At the bottom, highlighted in yellow, the control plane: API server and etcd.](../images/openshift-performance-issues/1796028766114-130116499.png)

*Check from the top down. Most app slowness is found in the first two layers.*

| Symptom | Likely layer | First check |
|---|---|---|
| One app slow, nodes look idle | Pod CPU limit throttling | Throttling ratio in Observe, Metrics |
| Pods restart under load | Memory limit, OOMKilled | lastState of the container |
| Many apps slow on one node | Node saturated or overcommitted | oc adm top nodes, oc describe node |
| Slow only when writing data | Storage latency or IOPS limit | Volume metrics and cloud disk type |
| oc commands and deploys slow | API server or etcd | etcd fsync and API request latency |

---

## 3. First Checks: oc adm top and describe

These read live data from the cluster metrics pipeline. The outputs below are from an OpenShift 4.17 cluster during Kartik's sale; your numbers will differ.

```bash
oc adm top nodes
```

```plaintext
NAME       CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
master-0   1214m        16%    14820Mi         48%
master-1   1102m        14%    13996Mi         45%
master-2   1187m        15%    14305Mi         46%
worker-0   3580m        46%    20114Mi         66%
worker-1   3402m        44%    19870Mi         65%
worker-4   3655m        47%    21002Mi         69%
```

```bash
oc adm top pods -n checkout --containers
```

*`--containers` splits usage per container, which matters when a pod has sidecars.*

```plaintext
POD                            NAME   CPU(cores)   MEMORY(bytes)
checkout-api-7c9d8b6f4-5kq2x   api    498m         1402Mi
checkout-api-7c9d8b6f4-8hd7w   api    500m         1388Mi
checkout-api-7c9d8b6f4-r2m9p   api    497m         1415Mi
```

This is the first clue. Every pod sits at almost exactly 500m, the limit. Usage pinned flat at the limit while the node has spare CPU nearly always means throttling.

```bash
oc describe node worker-4 | grep -A 8 "Allocated resources"
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                7120m (93%)    13800m (181%)
  memory             25610Mi (84%)  41200Mi (135%)
  ephemeral-storage  0 (0%)         0 (0%)
  hugepages-1Gi      0 (0%)         0 (0%)
```

Requests at 93% mean the scheduler sees this node as nearly full even though real usage is 47%. That is why new pods go Pending while nodes look idle: requests, not usage, decide placement.

---

## 4. CPU Throttling: Limits and CFS Quota

A CPU limit is enforced by the Linux CFS scheduler as a quota per 100 ms period. A limit of `500m` means 50 ms of CPU time per 100 ms, summed across all threads. A JVM with 16 busy threads burns that in about 3 ms of wall clock time and then waits for the next period.

![How CPU throttling slows a request, in two rows. Top row: a CPU limit of 500m means 50 ms per 100 ms. 16 busy threads use the quota in about 3 ms, highlighted in yellow. The container is throttled and waits about 97 ms, highlighted in yellow. An arrow drops to the bottom row: requests queue up and p99 goes to seconds. Then the fix in black: right size the resources, then add an HPA.](../images/openshift-performance-issues/1796028766861-384494612.png)

*Average CPU looks fine. The damage happens inside each 100 ms period.*

Measure it in the console under **Observe, Metrics** with this PromQL query. It gives the share of periods in which each pod was throttled.

```plaintext
sum by (pod) (rate(container_cpu_cfs_throttled_periods_total{namespace="checkout", container="api"}[5m]))
/
sum by (pod) (rate(container_cpu_cfs_periods_total{namespace="checkout", container="api"}[5m]))
```

*Above about 0.25 for a latency sensitive service is worth fixing.*

```plaintext
{pod="checkout-api-7c9d8b6f4-5kq2x"}  0.64
{pod="checkout-api-7c9d8b6f4-8hd7w"}  0.61
{pod="checkout-api-7c9d8b6f4-r2m9p"}  0.66
```

Throttled in 64% of periods. Here is the corrected Deployment and an autoscaler so the next spike adds pods instead of queueing requests.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: checkout
spec:
  replicas: 4
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      containers:
        - name: api
          image: quay.io/example/checkout-api:3.8.0
          ports:
            - containerPort: 8080
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=75 -XX:ActiveProcessorCount=2"
          resources:
            requests:
              cpu: "1"
              memory: 2Gi
            limits:
              cpu: "2"
              memory: 2Gi

```

*Requests are what the pod really needs. The CPU limit has headroom, and the JVM is told how many CPUs and how much memory to plan for.*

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
  minReplicas: 4
  maxReplicas: 16
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70

```

*The HPA measures utilization against the CPU request, so the request must be realistic for scaling to work.*

> **Note**
> 
> Many platform teams drop CPU limits entirely for latency sensitive services and keep only requests, while always keeping memory limits. If your cluster enforces limits through a LimitRange, set them generously rather than at the request value.

---

## 5. Memory, OOMKilled and Node Pressure

Memory behaves differently. CPU over the limit is slowed down; memory over the limit is killed. A pod that restarts every few minutes under load often shows up as "slow" to users before anyone sees the restarts.

```bash
oc get pod checkout-api-7c9d8b6f4-5kq2x -n checkout \
  -o jsonpath='{.status.containerStatuses[0].restartCount}{" "}{.status.containerStatuses[0].lastState.terminated.reason}{"\n"}'
```

```plaintext
7 OOMKilled
```

For JVM apps, a heap sized for the whole node instead of the container is the usual cause, which is why `-XX:MaxRAMPercentage` appears in the Deployment above. When a whole node runs short, the kubelet reports `MemoryPressure` or `DiskPressure` and starts evicting pods.

```bash
oc describe node worker-4 | grep -E 'MemoryPressure|DiskPressure|PIDPressure'
```

```plaintext
  MemoryPressure   False   Sat, 28 Nov 2026 20:14:02 +0530   Sat, 21 Nov 2026 09:02:44 +0530   KubeletHasSufficientMemory   kubelet has sufficient memory available
  DiskPressure     False   Sat, 28 Nov 2026 20:14:02 +0530   Sat, 21 Nov 2026 09:02:44 +0530   KubeletHasNoDiskPressure     kubelet has no disk pressure
  PIDPressure      False   Sat, 28 Nov 2026 20:14:02 +0530   Sat, 21 Nov 2026 09:02:44 +0530   KubeletHasSufficientPID      kubelet has sufficient PID available
```

To see which containers on a node are using the most, open a debug shell on the node. It runs a privileged pod, and `chroot /host` gives you the node's own tools.

```bash
oc debug node/worker-4
chroot /host
crictl stats | head -5
```

```plaintext
CONTAINER           NAME                CPU %               MEM                 DISK                INODES
0b7c41e2a9d3f       api                 49.92               1.371GB             32.77kB             12
3e5a19c07f2bd       api                 49.87               1.355GB             32.77kB             12
7d2f0a6c4b8e1       kube-rbac-proxy     0.12                24.6MB              16.38kB             9
91c3e8d5a7f02       node-exporter       1.48                41.2MB              16.38kB             10
```

*Output from the debug shell on worker-4. CPU % is relative to one core, so 49.9 is half a core, exactly the 500m limit.*

---

## 6. When the Control Plane Is Slow

If every `oc` command is slow, deployments take minutes to start and operators report timeouts, look at the API server and etcd. etcd writes every change to disk and is very sensitive to disk latency.

```bash
oc rsh -n openshift-etcd etcd-master-0 etcdctl endpoint status --cluster -w table
```

*`oc rsh` lands in the etcdctl container of the etcd pod, which already has the certificates set up.*

```plaintext
+---------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
|         ENDPOINT          |        ID        | VERSION | DB SIZE | IS LEADER | IS LEARNER | RAFT TERM | RAFT INDEX | RAFT APPLIED INDEX | ERRORS |
+---------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
| https://10.0.12.21:2379   | 4f1c2b7a9e3d5c11 |  3.5.16 |  412 MB |     false |      false |        18 |   98214455 |           98214455 |        |
| https://10.0.12.22:2379   | 9a7e3c5d1b2f4e80 |  3.5.16 |  409 MB |      true |      false |        18 |   98214455 |           98214455 |        |
| https://10.0.12.23:2379   | c2d4e6f8a1b3c5d7 |  3.5.16 |  415 MB |     false |      false |        18 |   98214456 |           98214456 |        |
+---------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
```

Then check disk latency in Observe, Metrics. Red Hat recommends a p99 WAL fsync under 10 ms and a p99 backend commit under 25 ms. Slower disks show up as leader changes and slow API calls across the whole cluster.

```plaintext
histogram_quantile(0.99, sum by (instance, le) (rate(etcd_disk_wal_fsync_duration_seconds_bucket{job="etcd"}[5m])))

histogram_quantile(0.99, sum by (verb, le) (rate(apiserver_request_duration_seconds_bucket{verb!~"WATCH|CONNECT"}[5m])))
```

*The first query is etcd disk latency. The second is API server latency by verb, excluding long running watches.*

---

## 7. Kartik's Incident, Replayed Properly

Here is the same Saturday once Kartik works layer by layer. The fix takes about 15 minutes and no new nodes.

1. **Define the symptom:** only checkout is slow, other apps on the same nodes are fine, so start at the pod layer.
2. **Look at usage:** `oc adm top pods --containers` shows every pod flat at 500m, the limit.
3. **Prove throttling:** the CFS ratio query shows 0.6 or more for every checkout pod.
4. **Right size:** set the CPU request to 1, the limit to 2, and tell the JVM how many CPUs it has.
5. **Scale on demand:** add the HPA with 4 to 16 replicas at 70% of request.
6. **Verify:** throttling drops below 0.05 and p99 returns to about 240 ms within ten minutes.
7. **Clean up:** remove the four extra worker nodes that never helped.

> 💡 **What changed**
> 
> At the next sale, orders reached 3,100 a minute. The HPA scaled checkout to 11 pods, p99 stayed under 300 ms, and the node dashboard looked almost the same as before. Kartik had stopped reading averages and started reading the metric that matched the symptom.

---

## 8. Common Myths

**✅ Pros**

- Reality: a pod can be heavily throttled while the node sits at 45% CPU.
- Reality: more nodes help only when requests, not usage, are the bottleneck.
- Reality: requests drive scheduling and HPA; limits drive throttling and OOM kills.
- Reality: slow oc commands across the cluster usually point to etcd disk latency.

**❌ Cons**

- Myth: if node CPU is low, the app cannot be CPU bound.
- Myth: adding worker nodes fixes any slowness.
- Myth: requests and limits are just two names for the same setting.
- Myth: control plane slowness is always an app problem.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting a tiny CPU limit on a multi threaded app | Heavy throttling and latency spikes | Measure throttling and give the limit headroom |
| Reading only average CPU graphs | Throttling and short spikes stay hidden | Use the CFS throttled periods ratio |
| Requests far above real usage | Nodes look full, pods go Pending | Set requests from observed usage |
| JVM heap not sized to the container | OOMKilled restarts under load | Use MaxRAMPercentage and a memory limit |
| Running etcd on slow shared disks | Cluster wide slow API calls | Use fast SSD storage for control plane nodes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Requests versus limits? | Requests for scheduling and HPA, limits for throttling and OOM kill |
| App slow but nodes idle, why? | CPU limit throttling, how CFS quota works, the throttling metric |
| How do you find a slow layer? | Pod, node, network and storage, control plane, with a command for each |
| Why is the whole cluster slow? | etcd disk latency, fsync under 10 ms, API server request latency |
| When does adding nodes help? | When requests block scheduling, not when pods are throttled |

#### A weak answer and a strong one

> If the app is slow I would add more replicas or more nodes and check CPU usage.

> I would first find which layer is slow. If one app is slow and nodes are idle, I check oc adm top for pods pinned at their limit and the CFS throttled periods ratio in Prometheus. At a sale our checkout was throttled 64% of the time with a 500m limit on 16 threads. We right sized requests and limits, added an HPA, and p99 went from 3.1 seconds back to about 240 ms without new nodes.

The strong answer names a method, the exact metric and a real before and after.

---

## 11. Try This Today

Create throttling yourself in about 30 minutes on Red Hat OpenShift Local (free with a Red Hat developer account) or the free Developer Sandbox.

- **Deploy:** a pod running `stress-ng --cpu 4` with a CPU limit of `200m`.
- **Watch:** `oc adm top pods --containers` and note usage pinned at 200m.
- **Measure:** run the throttling ratio query in Observe, Metrics and see it near 1.0.
- **Fix:** raise the limit to `2`, redeploy and watch the ratio fall.

---

## 12. Key Takeaways

- Find the saturated layer first: pod, node, network and storage, or control plane.
- CPU limits are a quota per 100 ms; multi threaded apps can be throttled while nodes look idle.
- Requests drive scheduling and HPA; limits drive throttling and OOM kills.
- etcd needs fast disks; watch WAL fsync and API server latency when the whole cluster is slow.
- Right size and autoscale before buying more nodes.
- Next up is **Disconnected clusters**, which explains how OpenShift is installed and updated when the cluster cannot reach the internet.
