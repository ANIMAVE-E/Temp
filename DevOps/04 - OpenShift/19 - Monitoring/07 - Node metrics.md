# Node metrics

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-metrics

Ishaan looked after OpenShift for a logistics company in Hyderabad. The cluster ran on VMware in the company's own data centre: three control plane nodes and nine workers, each with 16 vCPU, 64 GiB of memory and a 120 GB disk. The shipment tracking API that 80,000 delivery partners used every day ran on it, six replicas spread across the workers.

Three nights in one fortnight, at about 3 AM, the same thing happened. Worker-07 started evicting pods. On the worst night 37 pods were evicted in twenty minutes, two tracking replicas went with them, and partners saw slow tracking for 14 minutes until the pods settled elsewhere. Each morning the node looked fine again because someone had cleaned it by hand. Ishaan kept checking cluster dashboards, which showed nothing unusual. The answer was sitting in the node metrics of one machine.

![Map of this topic. A black header node, Node metrics, points to a dashed box with six parts. Where they come from: node-exporter and kubelet. Quick CLI checks: top, describe and debug. Key PromQL queries: CPU, memory and disk. Pressure and eviction: when a node fights back. Built in alerts: what already fires. Interview questions: what they really ask.](../images/openshift-node-metrics/1796023507026-661291527.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Metrics Are

> 💡 **In one line**
> 
> Node metrics are the measurements of a single OpenShift node, such as CPU busy time, load, available memory, free disk space and inodes, disk and network throughput, pod count and the node conditions Ready, MemoryPressure, DiskPressure and PIDPressure.

Cluster metrics add everything up, and averages hide trouble. Nine workers at 60% disk and one at 92% still average out to a calm looking 63%. Node metrics keep every machine separate, so the one bad node stands out.

They matter for two reasons. First, the kubelet on each node protects itself: when memory, disk or process IDs run low, it starts evicting pods. Second, many incidents that look like application bugs, such as random restarts or slow responses on some replicas only, turn out to be one unhealthy node.

---

## 2. Where Node Metrics Come From

Two components on every node report about it, and a third reports what the API server knows about it.

![Where node metrics come from, top to bottom. A black node, the Linux kernel on RHCOS with /proc, /sys and file systems, feeds two yellow nodes. node-exporter turns it into node_* metrics. The kubelet tracks conditions, cAdvisor and eviction. The kubelet updates a white node, the Node object with Ready, DiskPressure and allocatable. The Node object is read by kube-state-metrics, which produces kube_node_* metrics. node-exporter, the kubelet and kube-state-metrics all feed a black node, prometheus-k8s, which stores every node series.](../images/openshift-node-metrics/1796023507758-458181985.png)

*node-exporter sees the machine, the kubelet sees Kubernetes on the machine.*

- **node-exporter:** a DaemonSet in `openshift-monitoring`, one pod per node, that reads the host's `/proc`, `/sys` and mounted file systems. Its metrics start with `node_`, for example `node_cpu_seconds_total` and `node_filesystem_avail_bytes`.
- **kubelet:** the agent on every node. It exposes its own metrics, such as `kubelet_running_pods`, and the built in cAdvisor metrics for containers. It also sets the node conditions and runs eviction.
- **kube-state-metrics:** reads Node objects from the API server and exposes `kube_node_status_condition`, `kube_node_status_allocatable`, `kube_node_spec_unschedulable` and `kube_node_role`.

In OpenShift, node-exporter series carry the node name in the `instance` label, while kube-state-metrics series carry it in the `node` label. Remember this when you join the two.

---

## 3. Quick Checks From the Command Line

The outputs below are from an OpenShift 4.19 cluster on vSphere, trimmed for space; your names and numbers will differ.

```bash
oc adm top nodes -l node-role.kubernetes.io/worker
oc describe node worker-07
```

*The label selector limits top to workers. describe shows taints, conditions and what pods have requested.*

```plaintext
NAME        CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
worker-01   4120m        26%    30112Mi         47%
worker-07   3874m        25%    28950Mi         45%
...

Taints:             node.kubernetes.io/disk-pressure:NoSchedule
Conditions:
  Type             Status  Reason                       Message
  ----             ------  ------                       -------
  MemoryPressure   False   KubeletHasSufficientMemory   kubelet has sufficient memory available
  DiskPressure     True    KubeletHasDiskPressure       kubelet has disk pressure
  PIDPressure      False   KubeletHasSufficientPID      kubelet has sufficient PID available
  Ready            True    KubeletReady                 kubelet is posting ready status
Allocated resources:
  Resource           Requests       Limits
  --------           --------       ------
  cpu                9230m (59%)    21 (135%)
  memory             31442Mi (49%)  48Gi (77%)
```

Read it top to bottom. CPU and memory are fine, the node is still Ready, but `DiskPressure` is True and a taint stops new pods from landing. Limits above 100% are normal; they are promises that not every pod will use at once.

With many nodes, a short script finds every node with a bad condition in one go.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get nodes -o json | jq -r '
  .items[] | .metadata.name as $n |
  .status.conditions[] |
  select((.type == "Ready" and .status != "True") or (.type != "Ready" and .status == "True")) |
  "\($n)\t\(.type)\t\(.reason)"'
```

*node-health.sh. Ready should be True and every pressure condition should be False. It prints only the exceptions.*

```plaintext
worker-07	DiskPressure	KubeletHasDiskPressure
```

---

## 4. The Node Metrics Worth Knowing by Heart

Run these in **Observe**, **Metrics**. Add `{instance="worker-07"}` to a node_ metric to look at one node.

| What | PromQL | Watch for |
|---|---|---|
| CPU busy percent | `100 * (1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])))` | Sustained above 80 to 90% |
| Load per core | `node_load1 / on (instance) count by (instance) (node_cpu_seconds_total{mode="idle"})` | Above 1 for long periods |
| Memory available percent | `100 * node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes` | Below 10%, close to eviction |
| Disk free percent | `100 * node_filesystem_avail_bytes{fstype!~"tmpfs\|overlay"} / node_filesystem_size_bytes{fstype!~"tmpfs\|overlay"}` | Below 15%, or falling fast |
| Disk busy time | `rate(node_disk_io_time_seconds_total[5m])` | Close to 1, the disk is saturated |
| Pods on the node | `kubelet_running_pods` | Close to the 250 pod default maximum |
| Bad conditions | `kube_node_status_condition{condition=~".*Pressure",status="true"} == 1` | Any result at all |

The disk query was the one that mattered. Plotted for seven days, worker-07's free space dropped by about 9 GB every day while the other eight workers stayed flat. A line that only goes down is a fault, not traffic.

> **Note**
> 
> Use MemAvailable, not MemFree. Linux fills free memory with page cache and hands it back when needed, so MemFree is often low on a perfectly healthy node.

---

## 5. Node Conditions, Pressure and Eviction

The kubelet watches a few signals against **hard eviction thresholds**. When one is crossed, it sets a pressure condition, the control plane adds a matching taint so the scheduler stops sending pods, and the kubelet evicts pods until the signal recovers. You can read the live thresholds from any node:

```bash
oc get --raw /api/v1/nodes/worker-07/proxy/configz | jq '.kubeletconfig | {evictionHard, imageGCHighThresholdPercent, imageGCLowThresholdPercent, maxPods}'
```

*configz returns the kubelet's running configuration through the API server.*

```plaintext
{
  "evictionHard": {
    "imagefs.available": "15%",
    "memory.available": "100Mi",
    "nodefs.available": "10%",
    "nodefs.inodesFree": "5%"
  },
  "imageGCHighThresholdPercent": 85,
  "imageGCLowThresholdPercent": 80,
  "maxPods": 250
}
```

![Eviction flow, top to bottom. A black node, disk keeps filling with images, logs and volumes, leads to a white node: image garbage collection at 85 percent removes unused images. If that is not enough, a yellow node: disk free under 10 percent, the nodefs.available hard eviction threshold. That triggers three white nodes in one row: DiskPressure becomes True as a node condition, a taint is added so no new pods land, and the kubelet evicts pods until the disk recovers. All three lead to a black node: an alert fires and you fix the real cause.](../images/openshift-node-metrics/1796023508389-472526507.png)

*Eviction is the node protecting itself. It treats the symptom, not the cause.*

Eviction picks pods that use more than they requested first, then ranks by priority and usage, so pods without requests go early. Evicting pods frees space only if those pods were the ones using it. On worker-07 they were not, and that is why the kubelet kept evicting.

---

## 6. Looking Inside the Node With oc debug

RHCOS nodes are not meant for SSH. `oc debug node` starts a privileged pod on the node with the host file system mounted at `/host`.

```bash
oc debug node/worker-07
chroot /host
df -h /var
du -sh /var/lib/containers /var/log /var/route-optimiser
crictl ps --name optimiser
```

*chroot /host makes the host's tools and paths available. crictl talks to CRI-O, the container runtime.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda4       120G  110G   10G  92% /var
21G	/var/lib/containers
1.8G	/var/log
41G	/var/route-optimiser
CONTAINER       IMAGE           CREATED       STATE     NAME        ATTEMPT   POD ID          POD
4f1c9a2e7b3d0   9e81b07c5a6f2   3 hours ago   Running   optimiser   0         a7d2e91f0c4b8   route-optimiser-6c9d7f5b8-qk2mx
```

There it was. A route optimiser pod from the dispatch team wrote debug files to a `hostPath` volume at `/var/route-optimiser`. The team had been granted the `hostmount-anyuid` SCC months earlier for a test. Data on a hostPath belongs to the node, not the pod, so evicting pods never freed it. The kubelet evicted 37 innocent pods and the disk stayed full.

---

## 7. Ishaan's Disk, Fixed Properly

1. **Stop the bleeding:** scaled the optimiser to zero and moved the 41 GB of debug files off the node.
2. **Remove the hostPath:** removed the `hostmount-anyuid` SCC from the team's service account so pods fall back to the `restricted-v2` SCC, which blocks hostPath.
3. **Bound the scratch space:** moved the files to an `emptyDir` with a size limit and gave the container ephemeral storage requests and limits.
4. **Route node alerts:** sent `NodeFilesystemSpaceFillingUp` and `KubeNodeNotReady` to the platform on call channel.
5. **Watch per node:** added a panel of disk free percent by instance, sorted lowest first.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: route-optimiser
  namespace: dispatch
spec:
  replicas: 2
  selector:
    matchLabels:
      app: route-optimiser
  template:
    metadata:
      labels:
        app: route-optimiser
    spec:
      containers:
        - name: optimiser
          image: image-registry.openshift-image-registry.svc:5000/dispatch/route-optimiser:2.4.1
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
              ephemeral-storage: 2Gi
            limits:
              memory: 2Gi
              ephemeral-storage: 4Gi
          volumeMounts:
            - name: scratch
              mountPath: /tmp/routes
      volumes:
        - name: scratch
          emptyDir:
            sizeLimit: 3Gi
```

*If the pod writes more than its limit, the kubelet evicts only that pod and the space goes with it.*

Since the change, worker-07's free space line is flat at 58%, no tracking replica has been evicted in six weeks, and the 3 AM pages have stopped.

> 💡 **Node first, app second**
> 
> When only some replicas of an app misbehave, check which nodes they run on before reading app logs. `oc get pods -o wide` shows the node column, and if every bad replica shares one node, start with that node's metrics.

---

## 8. Built In Node Alerts

OpenShift ships alerting rules for node metrics. Most teams only need to route them, not write new ones.

| Alert | Fires when | First thing to check |
|---|---|---|
| KubeNodeNotReady | A node has not been Ready for 15 minutes | oc describe node, kubelet logs with oc adm node-logs |
| NodeFilesystemSpaceFillingUp | Free space is low and predicted to run out within hours at the current rate | du inside oc debug, what is writing |
| NodeFilesystemAlmostOutOfSpace | Free space is below a small fixed percentage | Same as above, act now |
| KubeletTooManyPods | Running pods are close to the node's pod capacity | Pod density, DaemonSets, maxPods |
| NodeClockNotSynchronising | The node clock is not syncing with NTP | chronyd on the node, network to NTP servers |

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: one unhealthy node can hurt an app while cluster averages look normal.
- Reality: low MemFree is normal; MemAvailable is the number that matters.
- Reality: eviction frees resources only when the evicted pods were using them.
- Reality: oc debug node gives a safe, audited shell on RHCOS without SSH.

**❌ Cons**

- Myth: if the cluster dashboard looks fine, every node is fine.
- Myth: low free memory means the node is about to run out.
- Myth: eviction always fixes a full disk.
- Myth: you need SSH keys to look inside an OpenShift node.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looking only at cluster averages | One sick node stays hidden | Graph per instance and sort by worst |
| Joining instance and node labels blindly | Queries return nothing | Use label_replace or on() to match names |
| Granting hostmount-anyuid for a quick test | Pods write to node disks and outlive eviction | Use emptyDir or a PVC with limits |
| Ignoring inodes | Disk shows free space but writes fail | Watch node_filesystem_files_free too |
| Cleaning a full node by hand and moving on | It fills again next week | Find the writer, then alert on the trend |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do node metrics come from? | node-exporter for the machine, kubelet and cAdvisor for pods, kube-state-metrics for Node objects |
| What are node pressure conditions? | MemoryPressure, DiskPressure, PIDPressure set by the kubelet against eviction thresholds |
| What happens when a node has DiskPressure? | Taint blocks new pods, image GC, kubelet evicts pods by usage over requests |
| MemFree vs MemAvailable? | Cache counts as reclaimable; MemAvailable is the real headroom |
| How do you inspect an RHCOS node? | oc debug node, chroot /host, df, du, crictl |

#### A weak answer and a strong one

> If a node has problems I would SSH into it, check top, and reboot it if it is slow.

> I first check which node the failing pods share, then read that node's conditions with oc describe node and its trends in Prometheus: CPU busy, MemAvailable, disk free and inodes from node-exporter. For a disk problem I use oc debug node and du to find the writer. Once a hostPath volume kept a node in DiskPressure because eviction could not free that data, so we removed the SCC that allowed it and bounded scratch space with ephemeral storage limits.

The strong answer shows a method, uses real metric names and explains why eviction alone did not help.

---

## 11. Try This Today

Use Red Hat OpenShift Local, free with a Red Hat developer account, with cluster monitoring turned on.

- **Start:** run `crc config set enable-cluster-monitoring true`, then `crc start`, and log in as kubeadmin.
- **Read the node:** run `oc describe node` and find its conditions, allocatable and allocated resources.
- **Query:** in Observe, Metrics run the memory available and disk free queries from section 4.
- **Look inside:** run `oc debug node/<name>`, then `chroot /host`, `df -h /var` and `crictl ps`. Type `exit` twice to leave.
- **Read thresholds:** run the configz command from section 5 and note the eviction values.

---

## 12. Key Takeaways

- Node metrics keep every machine separate, so one unhealthy node cannot hide behind cluster averages.
- node-exporter reports the machine, the kubelet reports conditions and containers, and kube-state-metrics reports Node objects.
- Watch CPU busy, load per core, MemAvailable, disk free, inodes and pressure conditions per node.
- Crossing an eviction threshold sets a pressure condition, taints the node and evicts pods, which helps only if those pods caused the pressure.
- oc debug node with chroot /host is the supported way to look inside an RHCOS node.
- Next up is **Pod metrics**, which goes one level deeper to the CPU, memory, restarts and throttling of each pod and container.
