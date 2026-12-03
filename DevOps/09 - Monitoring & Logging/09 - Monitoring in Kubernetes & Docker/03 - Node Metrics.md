# Node Metrics

*Monitoring & Logging › Monitoring in Kubernetes & Docker*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-node-metrics

Ira was the only SRE at a food delivery startup in Hyderabad. Production ran on Amazon EKS: 9 worker nodes, about 210 pods, and a Grafana dashboard with two big panels, cluster CPU and cluster memory. On a Friday at 8:10 PM, right in the dinner rush, both panels looked calm. CPU averaged 41% and memory 58% across the cluster.

At 8:14 PM the checkout service started returning errors. Ira opened `kubectl get pods` and saw a wall of `Evicted`. Three nodes had run out of disk on their 20 GiB root volumes. Container images from a week of deployments plus temporary CSV files that a report service wrote into an `emptyDir` volume had filled them, the kubelet marked the nodes with `DiskPressure`, and it evicted 31 pods, including 4 of the 6 checkout replicas. For 14 minutes customers could not pay. About 2,300 orders, roughly ₹9 lakh of food, never got placed.

The cluster average had hidden everything. Six healthy nodes pulled the number down while three nodes were dying. And nobody was watching disk at all. That night Ira decided to monitor every node as its own machine, with the right signals, and this lesson follows that work.

![Map of this topic. A black header node reads Node Metrics and points to six parts in a dashed box, in two rows. First row: What a node reports, CPU, memory, disk and network. Where data comes from, node-exporter and kubelet. PromQL for nodes, usage per node. Second row: Pressure and eviction, conditions and thresholds. Alerts that predict, predict_linear on disk. Interview questions, capacity versus allocatable.](../images/monitoring-logging-node-metrics/1796026017952-573169530.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Metrics Are

> 💡 **In one line**
> 
> Node metrics are the measurements of each worker machine in a cluster, its CPU, memory, disk, network and pressure, plus the state Kubernetes records for it, and they matter because every pod on a node shares those resources and suffers together when one runs out.

A Kubernetes node is just a Linux server, a VM on AWS, Azure or GCP, or a bare metal box in a data centre. Pods are scheduled onto it, and they all draw from the same CPU cores, the same RAM, the same root disk and the same network card. When the node runs short, it does not matter how well one pod was written. Everything on that machine slows down or gets evicted.

Node metrics fall into two groups:

- **Operating system metrics:** CPU time per mode, available memory, free disk space and inodes, disk I/O, network bytes and errors, load average and pressure stall information. These come from the Linux kernel.
- **Kubernetes node state:** whether the node is `Ready`, whether it reports `MemoryPressure`, `DiskPressure` or `PIDPressure`, and how much CPU and memory it can offer pods. These come from the Node object in the API server.

The previous lesson split cluster monitoring into layers. This lesson zooms into the node layer, the floor everything else stands on.

---

## 2. Where Node Metrics Come From

No single tool gives you both groups. A normal setup combines two exporters, both scraped by Prometheus.

![Where node metrics come from. The first column shows the Linux kernel with its /proc and /sys files feeding node-exporter on port 9100, highlighted yellow, which turns them into OS metrics. The second column shows the kubelet, which records node conditions on the Node object through the API server, read by kube-state-metrics, highlighted yellow, which exposes conditions and allocatable resources. Both node-exporter and kube-state-metrics are scraped by Prometheus at the bottom, shown in black, which scrapes, stores and alerts.](../images/monitoring-logging-node-metrics/1796026018619-983863301.png)

*OS numbers come from the kernel through node-exporter. Kubernetes state comes from the API server through kube-state-metrics.*

| Source | What it gives you | Runs as |
|---|---|---|
| node-exporter | OS metrics: CPU, memory, filesystems, disk I/O, network, load, pressure | A DaemonSet, one pod per node, port 9100 |
| kube-state-metrics | Node conditions, capacity, allocatable, taints, unschedulable flag | One Deployment for the whole cluster |
| kubelet and cAdvisor | Per container usage, plus the node summary used by metrics-server | Built into every node, no install needed |
| metrics-server | Current CPU and memory for `kubectl top nodes` and autoscaling | One small Deployment, keeps no history |

Ira already had metrics-server, which is why `kubectl top nodes` worked. But it keeps only the latest value and has no idea about disk. node-exporter was the missing piece.

---

## 3. Running node-exporter as a DaemonSet

A DaemonSet guarantees one copy of a pod on every node, including nodes added later by the autoscaler. If you install the **kube-prometheus-stack** Helm chart, node-exporter comes with it. It helps to see what the chart actually creates, because the host mounts are the whole trick.

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-exporter
  namespace: monitoring
  labels:
    app: node-exporter
spec:
  selector:
    matchLabels:
      app: node-exporter
  template:
    metadata:
      labels:
        app: node-exporter
    spec:
      hostNetwork: true
      hostPID: true
      tolerations:
        - operator: Exists
      containers:
        - name: node-exporter
          image: quay.io/prometheus/node-exporter:v1.9.1
          args:
            - --path.procfs=/host/proc
            - --path.sysfs=/host/sys
            - --path.rootfs=/host/root
            - --collector.filesystem.mount-points-exclude=^/(dev|proc|sys|run|var/lib/kubelet/.+)($|/)
          ports:
            - name: metrics
              containerPort: 9100
          resources:
            requests:
              cpu: 50m
              memory: 64Mi
            limits:
              memory: 128Mi
          securityContext:
            readOnlyRootFilesystem: true
          volumeMounts:
            - name: proc
              mountPath: /host/proc
              readOnly: true
            - name: sys
              mountPath: /host/sys
              readOnly: true
            - name: root
              mountPath: /host/root
              mountPropagation: HostToContainer
              readOnly: true
      volumes:
        - name: proc
          hostPath:
            path: /proc
        - name: sys
          hostPath:
            path: /sys
        - name: root
          hostPath:
            path: /
```

*node-exporter.yaml. Pin the image tag you tested.*

- **hostNetwork and hostPID:** let the exporter see the node's real network interfaces and processes, not the pod's own sandbox.
- **The three host mounts:** expose the node's `/proc`, `/sys` and root filesystem read only. The `--path.*` flags tell node-exporter where to find them.
- **tolerations with operator Exists:** let it run even on tainted nodes, such as nodes under DiskPressure. Those are exactly the nodes you most need to see.
- **mount-points-exclude:** skips pseudo filesystems and the per pod volume mounts under `/var/lib/kubelet`, which would otherwise create thousands of noisy series.

```bash
kubectl apply -f node-exporter.yaml
kubectl get daemonset node-exporter -n monitoring
```

```plaintext
daemonset.apps/node-exporter created
NAME            DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR   AGE
node-exporter   9         9         9       9            9           <none>          41s
```

*DESIRED should always equal the number of nodes. If READY is lower, one node has no OS metrics.*

---

## 4. The Metrics That Matter and How to Query Them

node-exporter exposes hundreds of metrics. These are the ones an on call engineer actually reads.

| Metric | What it tells you | Typical use |
|---|---|---|
| `node_cpu_seconds_total` | CPU seconds spent per core in each mode: idle, user, system, iowait, steal | CPU usage per node, iowait spikes |
| `node_memory_MemAvailable_bytes` | Memory apps can still get, counting reclaimable cache | Memory usage, memory pressure risk |
| `node_filesystem_avail_bytes` | Free bytes for normal users on each mount | Disk full alerts and forecasts |
| `node_filesystem_files_free` | Free inodes on each mount | Disk full of tiny files |
| `node_load1` | Average runnable and blocked tasks over 1 minute | Compare with core count |
| `node_pressure_memory_waiting_seconds_total` | Time tasks waited for memory (PSI) | Early sign of memory contention |
| `node_network_receive_bytes_total` | Bytes received per interface | Traffic, saturation of the NIC |
| `kube_node_status_condition` | Each condition with status true, false or unknown (from kube-state-metrics) | Ready and pressure alerts |

#### CPU usage per node

```plaintext
1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m]))
```

*PromQL. Idle time per core becomes a fraction, averaged per node, and subtracted from 1 to give usage.*

#### Memory usage per node

```plaintext
1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes
```

*PromQL. Uses available, not free, so page cache is not counted as used.*

#### Root disk usage per node

```plaintext
1 - node_filesystem_avail_bytes{mountpoint="/",fstype!~"tmpfs|overlay"}
  / node_filesystem_size_bytes{mountpoint="/",fstype!~"tmpfs|overlay"}
```

*PromQL. The fstype filter drops in-memory and container overlay mounts.*

This is the query Ira ran in the Prometheus UI the morning after. kube-prometheus-stack sets the `instance` label to the node name, so each line is one machine. The values below are from that EKS cluster, trimmed to four of the nine nodes.

```plaintext
{instance="ip-10-0-12-41.ap-south-1.compute.internal"}   0.93
{instance="ip-10-0-14-77.ap-south-1.compute.internal"}   0.91
{instance="ip-10-0-21-08.ap-south-1.compute.internal"}   0.89
{instance="ip-10-0-23-150.ap-south-1.compute.internal"}  0.46
```

*Even after the kubelet cleaned up, three nodes sat around 90% full. A cluster wide average would show about 62%.*

> **Note**
> 
> Always graph node metrics *per node*, or use `max by` instead of `avg` on summary panels. Averages across nodes are how Ira's dashboard showed green while a third of the cluster was failing.

---

## 5. Node Conditions, Pressure and Eviction

The kubelet on every node keeps checking a few **eviction signals**. When one crosses its hard threshold, the kubelet sets a condition on the Node object, taints the node so no new pods land there, and starts reclaiming resources.

| Signal | Default hard threshold on Linux | Condition it sets |
|---|---|---|
| `memory.available` | Below 100Mi | MemoryPressure |
| `nodefs.available` | Below 10% | DiskPressure |
| `nodefs.inodesFree` | Below 5% | DiskPressure |
| `imagefs.available` | Below 15% | DiskPressure |
| `pid.available` | No default, set by your config | PIDPressure |

![How disk pressure leads to eviction, in two rows. First row: Disk fills with images and scratch files. The kubelet check sees nodefs below 10 percent, highlighted yellow. DiskPressure is set and a taint means no new pods, highlighted yellow. Second row: image cleanup, unused images go. Pods evicted, overusers first. Finally, shown in black, pods move if there is room elsewhere.](../images/monitoring-logging-node-metrics/1796026019222-867651428.png)

*Eviction is the kubelet protecting the node. Your node metrics should warn you long before this starts.*

The kubelet first tries garbage collection of dead containers and unused images. If that is not enough, it evicts pods, starting with those using the most of the starved resource beyond their requests. Ira's checkout pods had no ephemeral storage requests, so they were early candidates. Here is what one of those nodes looked like.

```bash
kubectl describe node ip-10-0-12-41.ap-south-1.compute.internal | sed -n '/Taints/p;/Conditions:/,/Addresses:/p'
```

```plaintext
Taints:             node.kubernetes.io/disk-pressure:NoSchedule
Conditions:
  Type             Status  LastHeartbeatTime                 LastTransitionTime                Reason                       Message
  ----             ------  -----------------                 ------------------                ------                       -------
  MemoryPressure   False   Fri, 27 Nov 2026 20:16:02 +0530   Tue, 17 Nov 2026 10:02:41 +0530   KubeletHasSufficientMemory   kubelet has sufficient memory available
  DiskPressure     True    Fri, 27 Nov 2026 20:16:02 +0530   Fri, 27 Nov 2026 20:11:37 +0530   KubeletHasDiskPressure       kubelet has disk pressure
  PIDPressure      False   Fri, 27 Nov 2026 20:16:02 +0530   Tue, 17 Nov 2026 10:02:41 +0530   KubeletHasSufficientPID      kubelet has sufficient PID available
  Ready            True    Fri, 27 Nov 2026 20:16:02 +0530   Tue, 17 Nov 2026 10:03:15 +0530   KubeletReady                 kubelet is posting ready status
Addresses:
```

*Output from an EKS worker node; your timestamps will differ. Note the node is still Ready. DiskPressure alone does not make it NotReady.*

#### Capacity versus allocatable

A node with 16 GiB of RAM does not offer 16 GiB to pods. The kubelet subtracts system reserved and kube reserved resources plus the eviction threshold. What is left is **allocatable**, and the scheduler only uses that. `kubectl top nodes` also shows percentages against allocatable, so 92% there means 92% of what pods may use, not of the physical RAM.

---

## 6. Alerts That Fire Before Pods Suffer

The goal is to know about a filling disk hours before the kubelet does. With the Prometheus Operator you write alerts as a `PrometheusRule` resource.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: node-health
  namespace: monitoring
  labels:
    release: monitoring
spec:
  groups:
    - name: node.rules
      rules:
        - alert: NodeDiskFillingUp
          expr: |
            predict_linear(node_filesystem_avail_bytes{mountpoint="/",fstype!~"tmpfs|overlay"}[6h], 4 * 3600) < 0
            and
            node_filesystem_avail_bytes{mountpoint="/",fstype!~"tmpfs|overlay"}
              / node_filesystem_size_bytes{mountpoint="/",fstype!~"tmpfs|overlay"} < 0.25
          for: 30m
          labels:
            severity: warning
          annotations:
            summary: "Root disk on {{ $labels.instance }} will be full within 4 hours"
        - alert: NodeMemoryLow
          expr: node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes < 0.10
          for: 10m
          labels:
            severity: critical
          annotations:
            summary: "Less than 10% memory available on {{ $labels.instance }}"
        - alert: NodeUnderPressure
          expr: kube_node_status_condition{condition=~"MemoryPressure|DiskPressure|PIDPressure",status="true"} == 1
          for: 2m
          labels:
            severity: critical
          annotations:
            summary: "{{ $labels.node }} reports {{ $labels.condition }}"
```

*node-alerts.yaml. The `release: monitoring` label must match your Helm release so Prometheus picks the rule up.*

- **predict_linear:** fits a straight line to the last 6 hours of free space and asks where it will be in 4 hours. Below zero means the disk will be full.
- **The second condition:** stops noise from a disk that is 10% full but briefly growing fast during a big image pull.
- **for:** makes the condition hold for a while before firing, so a short spike does not page anyone.
- **NodeUnderPressure:** is the last line of defence. If it fires, eviction has already started.

The chart already ships similar rules from the node-mixin project, such as `NodeFilesystemSpaceFillingUp`. Ira kept those and added the pressure alert, because the team had silenced the default rules months earlier after too many low severity warnings.

---

## 7. Ira's Incident, Replayed Properly

Three weeks later the same pattern started again on a different node. This time it went differently.

1. **Thursday, 4:05 PM:** `NodeDiskFillingUp` fires for `ip-10-0-23-150`. The root disk is at 78% and the forecast says full by about 8 PM, right into dinner.
2. **Look at the node panel:** the per node disk graph shows a steady climb since the morning report run.
3. **Find the cause:** on the node, `sudo du -sh /var/lib/kubelet/pods/*/volumes/kubernetes.io~empty-dir/* | sort -h | tail -3` points at the report service's scratch folder, 9 GB of CSV files nobody deleted.
4. **Fix the source:** the report job now deletes each file after upload, and the emptyDir gets a `sizeLimit` of 5Gi. The climb stops within minutes.
5. **Fix the platform:** node group volumes move from 20 GiB to 50 GiB gp3, giving images and scratch space real headroom.
6. **Protect key pods:** checkout gets `ephemeral-storage` requests so it is never the first to be evicted.

> 💡 **What changed**
> 
> The cluster, the traffic and the tools stayed the same. What changed was that every node was now watched as its own machine, disk was watched at all, and the alert looked at where the numbers were heading instead of where they already were.

Not a single pod was evicted that Thursday, and the dinner rush passed without one failed checkout.

---

## 8. Common Myths

**✅ Pros**

- Reality: one hot node can break a service while the cluster average looks fine. Watch per node and use max.
- Reality: disk and inode exhaustion cause many evictions. CPU and memory are only half the picture.
- Reality: metrics-server is for kubectl top and autoscaling. It keeps no history and sends no alerts.
- Reality: a node can be Ready and still under DiskPressure, evicting pods.

**❌ Cons**

- Myth: if cluster CPU and memory averages are green, every node is healthy.
- Myth: disk does not matter on Kubernetes nodes because pods are stateless.
- Myth: metrics-server is enough to monitor nodes.
- Myth: a Ready node is a healthy node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Averaging across all nodes | A few full nodes hide behind healthy ones | Graph per node, alert per instance, use max on summaries |
| Reading free memory instead of available | Page cache looks like a memory leak | Use node_memory_MemAvailable_bytes |
| No disk or inode alerts | DiskPressure evictions arrive with no warning | Alert on free space, inodes and predict_linear |
| node-exporter without tolerations | It skips tainted nodes, the ones in trouble | Tolerate all taints in the DaemonSet |
| Not excluding kubelet volume mounts | Thousands of useless filesystem series | Use mount-points-exclude for /var/lib/kubelet |
| Comparing usage to full RAM | Pods get evicted while the graph shows headroom | Compare against allocatable |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you collect node metrics in Kubernetes? | node-exporter DaemonSet for OS metrics, kube-state-metrics for conditions, Prometheus scraping both |
| Why run node-exporter with host mounts and hostPID? | It must read the node's /proc, /sys and root filesystem, not the container's |
| What triggers DiskPressure? | nodefs or imagefs available space or inodes below kubelet thresholds, such as 10% and 15% |
| Capacity versus allocatable? | Allocatable is capacity minus system reserved, kube reserved and eviction threshold |
| How do you alert on a disk before it fills? | predict_linear on node_filesystem_avail_bytes plus a percentage guard and a for duration |

#### A weak answer and a strong one

> We install node exporter and watch CPU and memory on a Grafana dashboard.

> We run node-exporter as a DaemonSet with read only host mounts and kube-state-metrics for node conditions. Panels are per node, never averaged, and we alert on available memory, root disk space and inodes, with predict_linear to warn hours ahead, plus a critical alert on any pressure condition. After a DiskPressure eviction that hit checkout, I added ephemeral storage requests and bigger node volumes, and we have had no disk evictions since.

The strong answer covers both data sources, explains why averages are dangerous, includes disk and ends with a real incident and its fix.

---

## 11. Try This Today

You can do this free on your laptop in about 30 minutes with kind or minikube.

- **Create a cluster:** `kind create cluster --name nodes-lab` or `minikube start`.
- **Install the stack:** add the prometheus-community Helm repo and install kube-prometheus-stack into a `monitoring` namespace.
- **Check the DaemonSet:** `kubectl get ds -n monitoring` and confirm DESIRED equals your node count.
- **Query:** port forward Prometheus with `kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090` and run the CPU, memory and disk queries from section 4.
- **Look at conditions:** run `kubectl describe node` and find capacity, allocatable and the four conditions.

---

## 12. Key Takeaways

- Every pod on a node shares its CPU, memory, disk and network, so one starved node hurts all of them.
- node-exporter gives OS metrics from /proc and /sys; kube-state-metrics gives node conditions and allocatable.
- Graph and alert per node. Cluster averages hide the nodes that are failing.
- Disk and inodes cause DiskPressure and evictions; watch them as closely as CPU and memory.
- Use predict_linear to warn hours before a disk fills, and keep a critical alert on pressure conditions.
- Next up is **Pod Metrics**, which moves up one layer to see which pods are using those node resources and how close each one is to its limits.
