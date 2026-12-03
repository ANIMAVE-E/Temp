# Resource Exhaustion

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-resource-exhaustion

Aarav ran the platform team at a quick commerce startup in Pune. Their checkout, cart and search services lived on an Amazon EKS cluster of six worker nodes, each with 4 vCPU and 16 GiB of memory. On the Sunday of a big festive sale, traffic hit four times the normal level at 10 AM. By 10:20 the checkout page took 4 seconds instead of 300 milliseconds, 23 pods had been evicted, and 40 new pods sat in `Pending`. Customers gave up on their carts, and the business team later estimated about ₹6 lakh of lost orders in under an hour.

Nothing had crashed in the usual sense. There was no bad deploy and no failing image. A reporting job written by another team had no memory limit and quietly grew to 9 GiB on one node. A chatty logging sidecar had filled a node's disk. Checkout pods were stuck at their CPU limit and running in slow motion. Every symptom had the same root: something ran out. Aarav spent the first 30 minutes chasing each symptom separately. This lesson is the map Aarav wished they had that morning.

![Map of this topic. In the centre is Resource Exhaustion. Around it are six parts: three levels, container, node and cluster. Compressible or not, CPU bends and memory breaks. Node pressure, where the kubelet evicts pods. CPU throttling, slow but never restarts. Guardrails, LimitRange, quota and reserved resources. And interview questions, what they really ask.](../images/kubernetes-resource-exhaustion/1796029394331-608564322.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Resource Exhaustion Means

> 💡 **In one line**
> 
> Resource exhaustion is when a container, a node, a namespace or the whole cluster runs out of CPU, memory, disk or process IDs, and Kubernetes responds by throttling, killing, evicting or refusing to schedule pods.

Earlier topics in this module looked at single symptoms: Pending pods, OOMKilled, Node Not Ready. Resource exhaustion is the thread that ties many of them together. The trick is to ask two questions first. **Which resource** ran out, and **at which level** did it run out?

- **Container level:** one container hits its own limit. Memory means an OOM kill, CPU means throttling.
- **Node level:** the node itself runs short. The kubelet marks a pressure condition and evicts pods.
- **Namespace level:** a ResourceQuota is used up, so new pods are rejected at creation time.
- **Cluster level:** no node has enough free requests left, so the scheduler leaves pods Pending.

> Before fixing anything, name the resource and the level. That one sentence saves most of the debugging time.

---

## 2. Compressible and Incompressible Resources

Kubernetes treats resources in two groups, and this decides what happens when they run out.

| Resource | Type | What happens at the limit | Where you see it |
|---|---|---|---|
| CPU | Compressible | The container is throttled and runs slower | Latency rises, no restarts |
| Memory | Incompressible | The kernel OOM killer ends the process | OOMKilled, exit code 137 |
| Ephemeral storage | Incompressible | The kubelet evicts the pod | Evicted, local storage message |
| Process IDs | Incompressible | New processes and threads fail to start | fork errors, PIDPressure on node |
| Node disk (nodefs, imagefs) | Incompressible | Image garbage collection, then evictions | DiskPressure condition |

CPU can be shared out in smaller slices, so the kernel simply gives a busy container less time. Memory cannot be taken back without ending a process. That is why a memory problem looks loud and a CPU problem looks quiet.

---

## 3. Node Pressure and Kubelet Eviction

The kubelet on each node watches free memory, disk, inodes and PIDs. When a value crosses an **eviction threshold**, it protects the node by removing pods before the whole machine falls over. On Linux the default hard thresholds are `memory.available<100Mi`, `nodefs.available<10%`, `imagefs.available<15%` and `nodefs.inodesFree<5%`.

![Eviction flow in two rows. First row from left to right: node memory drops below 100Mi available, the kubelet sets MemoryPressure to True, highlighted in yellow, and a taint is added so no new pods land on this node. Second row: the kubelet ranks pods with usage over requests first, highlighted in yellow, pods are evicted with status Failed and reason Evicted, and finally controllers recreate the pods on other nodes, shown in black.](../images/kubernetes-resource-exhaustion/1796029395144-995504114.png)

*Eviction is the kubelet saving the node by sacrificing some pods.*

The ranking matters. Pods using more than they requested go first, then lower priority pods, then pods by how far usage is above requests. In practice BestEffort pods (no requests at all) and Burstable pods over their requests are evicted before Guaranteed pods. The reporting job in Aarav's cluster had no requests, so it went first. But checkout pods had requests lower than their real usage, so they were also above their requests, and four of them were evicted in the same few minutes.

Run this against a node that is under pressure. The output below is from an EKS 1.33 node; your names and numbers will differ.

```bash
kubectl describe node ip-10-20-3-41.ap-south-1.compute.internal | sed -n '/Conditions:/,/Addresses:/p'
```

*Print only the Conditions block of the node description.*

```plaintext
Conditions:
  Type             Status  LastHeartbeatTime                 LastTransitionTime                Reason                       Message
  ----             ------  -----------------                 ------------------                ------                       -------
  MemoryPressure   True    Sun, 09 Nov 2026 10:14:52 +0530   Sun, 09 Nov 2026 10:11:37 +0530   KubeletHasInsufficientMemory kubelet has insufficient memory available
  DiskPressure     False   Sun, 09 Nov 2026 10:14:52 +0530   Thu, 30 Oct 2026 08:02:11 +0530   KubeletHasNoDiskPressure     kubelet has no disk pressure
  PIDPressure      False   Sun, 09 Nov 2026 10:14:52 +0530   Thu, 30 Oct 2026 08:02:11 +0530   KubeletHasSufficientPID      kubelet has sufficient PID available
  Ready            True    Sun, 09 Nov 2026 10:14:52 +0530   Thu, 30 Oct 2026 08:02:41 +0530   KubeletReady                 kubelet is posting ready status
Addresses:
```

Notice the node is still `Ready`. A node can be healthy enough to run pods and still be evicting them. While the condition is true the node also carries the taint `node.kubernetes.io/memory-pressure:NoSchedule`, so the scheduler sends new pods elsewhere.

---

## 4. Finding the Exhausted Resource

Aarav now keeps a small triage script that answers the first questions in one go. It only reads from the cluster, so it is safe to run during an incident.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "== Node usage =="
kubectl top nodes

echo "== Node pressure conditions =="
kubectl get nodes -o custom-columns='NAME:.metadata.name,MEM:.status.conditions[?(@.type=="MemoryPressure")].status,DISK:.status.conditions[?(@.type=="DiskPressure")].status,PID:.status.conditions[?(@.type=="PIDPressure")].status'

echo "== Pending pods =="
kubectl get pods -A --field-selector=status.phase=Pending --no-headers | wc -l

echo "== Evicted pods =="
kubectl get pods -A --field-selector=status.phase=Failed -o jsonpath='{range .items[?(@.status.reason=="Evicted")]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}'

echo "== Recent warnings =="
kubectl get events -A --field-selector=type=Warning --sort-by=.lastTimestamp | tail -15
```

*triage.sh: node usage, pressure flags, Pending count, evicted pods and the latest warning events. kubectl top needs metrics-server installed.*

The most useful part of a node description during exhaustion is *Allocated resources*. It shows how much of the node is already promised through requests, which is what the scheduler actually uses.

```bash
kubectl describe node ip-10-20-3-41.ap-south-1.compute.internal | grep -A 7 'Allocated resources'
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                3650m (93%)    7200m (183%)
  memory             14080Mi (94%)  19456Mi (130%)
  ephemeral-storage  2Gi (10%)      6Gi (31%)
  hugepages-1Gi      0 (0%)         0 (0%)
```

Requests at 93% CPU and 94% memory mean the node is almost full on paper, even if `kubectl top` shows lower real usage. Limits above 100% mean the node is **overcommitted**: if every pod used its limit at once, memory would run out and evictions or OOM kills would follow.

An evicted pod tells you exactly why it was removed:

```bash
kubectl get pod reports-batch-5f7d9c6b8-qx2lm -n reports -o jsonpath='{.status.message}'
```

```plaintext
The node was low on resource: memory. Threshold quantity: 100Mi, available: 87412Ki. Container reports was using 9437184Ki, request is 0, has larger consumption of request.
```

---

## 5. CPU Throttling, the Quiet Slowdown

This was the hardest part of Aarav's incident to spot. Checkout pods had a CPU limit of `500m`. Under sale traffic they wanted 900m, so the Linux CFS scheduler gave them 50 ms of CPU in every 100 ms period and then paused them. No restart, no error, just slow responses.

You can read the throttling counters straight from the container's cgroup. On a node using cgroup v2, the output looks like this; your numbers will differ.

```bash
kubectl exec -n shop deploy/checkout -- cat /sys/fs/cgroup/cpu.stat
```

```plaintext
usage_usec 48211934021
user_usec 41077205118
system_usec 7134728903
nr_periods 912644
nr_throttled 604117
throttled_usec 31890245117
nr_bursts 0
burst_usec 0
```

Here 604,117 of 912,644 periods were throttled, about 66%. In Prometheus the same idea is `container_cpu_cfs_throttled_periods_total` divided by `container_cpu_cfs_periods_total`. Anything above roughly 25% on a latency sensitive service is worth fixing.

> **Note**
> 
> Many teams now set a CPU request but no CPU limit for latency sensitive services, and keep a memory limit equal to the memory request. The request still guarantees a fair share, and the pod can borrow idle CPU instead of being throttled. Keep CPU limits where you must protect noisy neighbours.

---

## 6. Quota and Cluster Capacity Exhaustion

Two other kinds of exhaustion stop new pods from ever starting. The first is a namespace quota. A Deployment does not show the error itself; the ReplicaSet does.

```bash
kubectl describe rs -n reports reports-batch-5f7d9c6b8 | tail -3
```

```plaintext
  Type     Reason        Age                From                   Message
  ----     ------        ----               ----                   -------
  Warning  FailedCreate  12s (x6 over 41s)  replicaset-controller  Error creating: pods "reports-batch-5f7d9c6b8-zt7vk" is forbidden: exceeded quota: reports-quota, requested: requests.memory=2Gi, used: requests.memory=7Gi, limited: requests.memory=8Gi
```

The second is cluster capacity. When every node is full on requests, the scheduler leaves pods Pending and writes an event like this:

```plaintext
Warning  FailedScheduling  default-scheduler  0/6 nodes are available: 2 node(s) had untolerated taint {node.kubernetes.io/memory-pressure: }, 4 Insufficient memory. preemption: 0/6 nodes are available: 6 No preemption victims found for incoming pod.
```

When many unrelated pods across namespaces go Pending at the same time, suspect cluster capacity, not a single pod's YAML. The fix is more nodes, through the Cluster Autoscaler or Karpenter on EKS, or smaller and more honest requests.

![Four levels of exhaustion, each paired with its guardrail. Cluster level: pods Pending with Insufficient memory, guarded by the autoscaler adding nodes. Namespace level: FailedCreate with exceeded quota, guarded by a ResourceQuota per team. Node level: pressure conditions where the kubelet evicts pods, guarded by reserved CPU and memory for the system. Container level: OOMKilled or throttled, guarded by honest requests and limits, shown in black.](../images/kubernetes-resource-exhaustion/1796029395913-817334855.png)

*Each level has its own symptom and its own guardrail.*

---

## 7. Guardrails That Prevent It

After the sale, Aarav added three guardrails. First, every team namespace got a **LimitRange** for sensible defaults and a **ResourceQuota** for a hard ceiling.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: default-sizes
  namespace: reports
spec:
  limits:
    - type: Container
      defaultRequest:
        cpu: 250m
        memory: 256Mi
      default:
        cpu: "1"
        memory: 512Mi
      max:
        cpu: "2"
        memory: 2Gi
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: reports-quota
  namespace: reports
spec:
  hard:
    requests.cpu: "4"
    requests.memory: 8Gi
    limits.cpu: "8"
    limits.memory: 12Gi
    requests.ephemeral-storage: 20Gi
    pods: "30"
```

*The LimitRange fills in requests and limits for containers that forget them and caps any single container at 2Gi. The quota caps the whole reports namespace.*

Second, the node group's kubelet configuration now reserves room for the operating system and Kubernetes daemons, and starts evicting a little earlier and more gently.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
systemReserved:
  cpu: 100m
  memory: 300Mi
kubeReserved:
  cpu: 100m
  memory: 500Mi
evictionHard:
  memory.available: 200Mi
  nodefs.available: 10%
  imagefs.available: 15%
  nodefs.inodesFree: 5%
evictionSoft:
  memory.available: 500Mi
evictionSoftGracePeriod:
  memory.available: 1m30s
podPidsLimit: 4096
```

*Reserved resources are subtracted from node allocatable. Soft eviction gives pods a grace period; podPidsLimit stops one pod from using every process ID.*

Third, checkout got honest numbers taken from two weeks of real usage, plus an ephemeral storage limit so no pod can fill the node disk.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop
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
          image: registry.example.com/shop/checkout:4.12.0
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
              ephemeral-storage: 1Gi
            limits:
              memory: 768Mi
              ephemeral-storage: 2Gi
```

*A CPU request with no CPU limit, and memory request equal to the limit, so memory use is predictable and CPU can burst.*

---

## 8. Aarav's Incident, Replayed Properly

Three weeks later the next sale started. Here is how the first ten minutes of a capacity scare now go.

1. **Run triage.sh:** no node pressure, zero evictions, zero Pending pods, but the reports Deployment shows only 4 of 10 pods ready.
2. **Name the level:** only one namespace is affected and nothing is Pending, so this is not cluster capacity.
3. **Read the evidence:** `kubectl describe rs` shows FailedCreate with exceeded quota in `reports`. The quota worked and kept the batch job away from checkout.
4. **Check the critical path:** throttled periods on checkout stay under 5% because it has no CPU limit now.
5. **Scale on purpose:** the autoscaler adds two nodes for real checkout demand in about 3 minutes.
6. **Follow up:** the reports team moves the heavy job to 2 AM and sizes its requests from real usage.

> 💡 **What changed**
> 
> Aarav did not buy bigger servers. The cluster went from six to eight nodes only during the peak. What changed was that every pod had honest requests, every team had a ceiling, and the nodes kept room for themselves. The sale ran at 310 ms checkout latency with zero evictions.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: CPU over the limit is throttled, never killed, so it shows up as slowness.
- Reality: a node can be Ready and still evict pods under pressure.
- Reality: the scheduler places pods by requests, not by live usage.
- Reality: quotas protect teams from each other and make capacity planning possible.

**❌ Cons**

- Myth: a container that uses too much CPU will be restarted.
- Myth: if a node is Ready, it is fine.
- Myth: kubectl top showing 40% usage means there is room for more pods.
- Myth: quotas only slow developers down.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pods with no requests at all | BestEffort pods are evicted first and confuse the scheduler | Set requests on every container, or a LimitRange default |
| Requests copied from a template | Nodes look full on paper while sitting idle | Size requests from real usage over a week or two |
| Tight CPU limits on APIs | Silent throttling and high latency | Use a CPU request and watch throttled periods |
| No ephemeral storage limit | One noisy logger fills the node disk | Set ephemeral-storage requests and limits |
| Deleting evicted pods and moving on | The same pressure returns next peak | Read the eviction message and fix the cause |

---

## 10. Interview Questions on This Topic

Capacity questions are a favourite in SRE and platform interviews because they test real cluster experience.

| Question | What a strong answer includes |
|---|---|
| Why does CPU overuse not cause a restart? | CPU is compressible, CFS throttling, memory is not and gets OOM killed |
| What is node pressure eviction? | Kubelet thresholds, pressure conditions, taint, ranking by usage over requests and priority |
| Pods Pending across many namespaces? | Cluster capacity on requests, describe node Allocated resources, autoscaler |
| How do you stop one team starving others? | ResourceQuota per namespace plus LimitRange defaults |
| How do you detect throttling? | cpu.stat nr_throttled, cfs throttled periods metric, latency vs CPU limit |

#### A weak answer and a strong one

> If pods run out of resources, I would increase the limits or add more nodes.

> First I find which resource ran out and at which level. CPU over the limit is throttled, so I check throttled periods. Memory gives OOMKilled at container level or MemoryPressure evictions at node level. Pending pods across namespaces point to cluster capacity, and FailedCreate points to a quota. In one festive sale we fixed it with LimitRange defaults, a quota per team, kubelet reserved memory and honest requests, and evictions went to zero.

The strong answer shows a method, not a single fix, and ends with a real result the interviewer can ask about.

---

## 11. Try This Today

Use a free local cluster with kind or minikube and watch exhaustion happen safely in about 30 minutes.

- **Create a cluster:** `kind create cluster` and install metrics-server so `kubectl top` works.
- **Trigger a quota error:** apply the LimitRange and ResourceQuota above in a test namespace, then scale a Deployment to 40 replicas and read the ReplicaSet events.
- **See throttling:** run a busy loop container with a `200m` CPU limit and read `/sys/fs/cgroup/cpu.stat` twice, a minute apart.
- **Read the node:** run `kubectl describe node` and find Allocated resources and the pressure conditions.
- **Write it down:** for each test, name the resource and the level, exactly as in section 1.

---

## 12. Key Takeaways

- Always name the resource and the level: container, node, namespace or cluster.
- CPU is compressible and gets throttled; memory, disk and PIDs are not and lead to kills or evictions.
- The kubelet evicts pods under node pressure, starting with pods using more than they requested.
- The scheduler works on requests, so honest requests matter more than live usage graphs.
- LimitRange, ResourceQuota, kubelet reservations and an autoscaler together prevent most exhaustion.
- Next up is **API Version**, which starts the YAML and manifest module by explaining what the apiVersion field means and how to pick the right one for every object.
