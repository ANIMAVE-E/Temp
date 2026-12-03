# NUMA

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-numa

Aarav was an SRE at a payments company in Hyderabad that scored every UPI transaction for fraud before approving it. The scoring service had a hard budget: answer within 50 milliseconds or the transaction falls back to a slower rules engine. It ran as six identical pods on three large OpenShift 4.20 worker nodes, each a two socket server with 128 CPUs and 512 GB of RAM.

The odd part was that the six pods were not equal. Two of them answered at p99 in 18 milliseconds. The other four sat at 41 milliseconds and crossed 50 during the evening peak of about 9,000 transactions a second, pushing 0.7% of payments to the fallback path. Same image, same config, same hardware. The team had already tried more replicas, which helped for a week. Aarav suspected the answer was not how much CPU the pods had, but *which* CPUs and *whose* memory.

![Map of this topic. A black header node reads NUMA and points to six parts in a dashed box. Sockets and memory, local versus remote. Topology Manager, single-numa-node. Reading the layout, lscpu and distances. Aarav's slow pods, 18 ms versus 41 ms. CPU Manager, exclusive whole cores. Interview questions, what they really ask.](../images/openshift-numa/1796029339025-684462987.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What NUMA Means

> 💡 **In one line**
> 
> NUMA (non uniform memory access) is a hardware design in which each CPU socket has its own directly attached memory, so a CPU reads its local memory faster than memory attached to another socket, and software that keeps a workload's CPUs and memory on the same node runs faster and more predictably.

In a two socket server, each socket and its memory form a **NUMA node**. Sockets are joined by an interconnect, such as Intel's UPI or AMD's Infinity Fabric. A CPU on node 0 can read memory on node 1, but the request has to cross that link. Remote access has higher latency and shares the link's bandwidth with everything else crossing it.

The Linux kernel knows the layout and, by default, allocates memory on the node where a thread is running when it first touches the memory. The trouble starts when a pod's threads wander across both sockets. The memory they touched on one side is read later from the other, and the latency becomes a coin toss.

---

## 2. Reading the NUMA Layout of a Node

Aarav started with the hardware. The output below is from one of the fraud nodes; your node will differ.

```bash
oc debug node/fraud-node-1 -- chroot /host sh -c 'lscpu | grep -i numa; cat /sys/devices/system/node/node0/distance /sys/devices/system/node/node1/distance'
```

*List the NUMA nodes and their CPUs, then the distance table the firmware reports.*

```plaintext
Starting pod/fraud-node-1-debug-m2t7c ...
To use host binaries, run `chroot /host`
NUMA node(s):                         2
NUMA node0 CPU(s):                    0-31,64-95
NUMA node1 CPU(s):                    32-63,96-127
10 21
21 10

Removing debug pod ...
```

- **NUMA node(s): 2:** one per socket on this server.
- **CPU lists:** CPUs 0 to 31 are physical cores on socket 0, and 64 to 95 are their hyperthread siblings. Socket 1 owns the rest.
- **Distances:** 10 means local. 21 means remote access costs roughly twice as much in the firmware's relative units.

![Layout of one worker node. In black, one worker node with 2 sockets and 128 CPUs. It splits into NUMA node 0, in yellow, with CPUs 0 to 31 and 64 to 95, and NUMA node 1 with CPUs 32 to 63 and 96 to 127. Node 0 reaches memory bank 0, 256 GB, locally at distance 10. Node 1 reaches memory bank 1, 256 GB, locally at distance 10. A dashed arrow shows node 0 reaching memory bank 1 remotely at distance 21.](../images/openshift-numa/1796029340264-587243990.png)

*Every CPU can reach every byte, but not at the same cost.*

|  | Local access | Remote access |
|---|---|---|
| Path | Socket to its own memory | Across the socket interconnect |
| Firmware distance | 10 | Often 20 to 32 on two socket servers |
| Bandwidth | Full memory channel bandwidth | Shared with all other cross socket traffic |
| Who decides | The kernel, by first touch | Happens when threads move to the other socket |

---

## 3. Finding the Problem in Aarav's Pods

Next, Aarav checked one of the slow pods: which CPUs it may run on, and where its memory actually sits. The second command sums pages per NUMA node from the process's `numa_maps`, assuming 4 KiB pages.

```bash
oc exec -n fraud deploy/fraud-scorer -- cat /sys/fs/cgroup/cpuset.cpus.effective
oc exec -n fraud deploy/fraud-scorer -- awk '{for(i=1;i<=NF;i++) if($i ~ /^N[0-9]+=/){split($i,a,"=");n[a[1]]+=a[2]}} END{for(k in n) printf "%s %.1f GiB\n", k, n[k]*4/1048576}' /proc/1/numa_maps
```

```plaintext
0-127
N0 14.2 GiB
N1 17.6 GiB
```

`0-127` means the pod could run on every CPU of both sockets. Its JVM threads drifted between them, and its memory ended up split 14.2 GiB on node 0 and 17.6 GiB on node 1. Roughly half of every model lookup crossed the interconnect. The two fast pods had, by luck, stayed mostly on one socket.

This is the default on OpenShift. The kubelet's CPU Manager policy is `none`, so containers share a pool of all CPUs and the Linux scheduler moves threads wherever it likes. It is fair and efficient for most workloads, and wrong for a latency budget measured in milliseconds.

---

## 4. The Kubelet Pieces That Handle NUMA

| Component | What it does | Setting |
|---|---|---|
| CPU Manager | Gives Guaranteed pods with whole CPU numbers exclusive CPUs | cpuManagerPolicy: static |
| Memory Manager | Pins Guaranteed pods' memory and huge pages to NUMA nodes | memoryManagerPolicy: Static |
| Device plugins | Report which NUMA node a NIC or GPU sits on | Provided by the device's operator |
| Topology Manager | Collects hints from the others and admits or rejects the pod | topologyManagerPolicy |

The Topology Manager has four policies. `none` ignores NUMA. `best-effort` prefers alignment but admits the pod anyway. `restricted` rejects a pod if its preferred alignment cannot be met. `single-numa-node` admits the pod only if all its resources fit on one NUMA node. The scope can be `container`, the default, or `pod`, which aligns all containers of a pod together.

![How the kubelet admits a NUMA aligned pod, in two rows. First row, left to right: a Guaranteed pod asking for 16 CPUs and 48Gi. The scheduler counts node totals only. Hint providers report CPU, memory and device options. Second row: the Topology Manager with the single-numa-node policy, in yellow, either admits the pod and pins it to one socket, shown in black, or rejects it with TopologyAffinityError, shown in grey.](../images/openshift-numa/1796029340964-371046114.png)

*The scheduler checks totals. The kubelet checks the NUMA fit.*

---

## 5. Turning On CPU and Topology Management

On OpenShift you change kubelet settings with a `KubeletConfig` that targets a MachineConfigPool. The fraud nodes already had their own pool called `fraud`, so Aarav labelled it.

```bash
oc label machineconfigpool fraud custom-kubelet=numa-aligned
```

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: KubeletConfig
metadata:
  name: numa-aligned
spec:
  machineConfigPoolSelector:
    matchLabels:
      custom-kubelet: numa-aligned
  kubeletConfig:
    cpuManagerPolicy: static
    cpuManagerReconcilePeriod: 5s
    topologyManagerPolicy: single-numa-node
    topologyManagerScope: pod
```

*Static CPU Manager, single NUMA node alignment, and pod scope so sidecars land on the same socket.*

- **cpuManagerPolicy: static:** Guaranteed pods whose CPU request is a whole number get exclusive CPUs. Everything else shares what is left.
- **cpuManagerReconcilePeriod: 5s:** how often the kubelet checks that the CPU sets it wrote are still in place.
- **topologyManagerPolicy: single-numa-node:** reject the pod rather than spread it across sockets.
- **topologyManagerScope: pod:** align the whole pod, not each container on its own.

> **Note**
> 
> A KubeletConfig change reboots each node in the pool, one at a time. Aarav rolled it out on a Tuesday afternoon outside the payment peak, with a PodDisruptionBudget keeping at least four scorer pods serving.

```bash
oc debug node/fraud-node-1 -- chroot /host grep -E '"(cpuManagerPolicy|topologyManagerPolicy|topologyManagerScope)"' /etc/kubernetes/kubelet.conf
```

```plaintext
  "cpuManagerPolicy": "static",
  "topologyManagerPolicy": "single-numa-node",
  "topologyManagerScope": "pod",
```

---

## 6. Making the Pod Qualify

The CPU Manager only gives exclusive CPUs to **Guaranteed** pods, where every container's requests equal its limits, and only for containers with a whole number of CPUs. A request of `15.5` or a missing memory limit quietly keeps the pod in the shared pool.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: fraud-scorer
  namespace: fraud
spec:
  replicas: 6
  selector:
    matchLabels:
      app: fraud-scorer
  template:
    metadata:
      labels:
        app: fraud-scorer
    spec:
      nodeSelector:
        node-role.kubernetes.io/fraud: ""
      containers:
        - name: scorer
          image: quay.io/example/fraud-scorer:5.2.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: "16"
              memory: 48Gi
            limits:
              cpu: "16"
              memory: 48Gi
```

*Requests equal limits and the CPU count is a whole number, so the pod is Guaranteed and gets exclusive CPUs.*

Sixteen CPUs and 48 GiB fit easily inside one socket's 64 CPUs and 256 GB, so the Topology Manager could place each pod on a single node. After the rollout, the same two checks told a different story.

```plaintext
2-9,66-73
N0 30.9 GiB
N1 0.4 GiB
```

`2-9,66-73` is eight physical cores and their hyperthread siblings, all on socket 0. The static policy prefers whole cores, so no other container shares those siblings. Memory followed: 30.9 GiB local and almost nothing remote. Without the Memory Manager, this comes from the kernel's first touch rule; enabling the Memory Manager, usually through a PerformanceProfile, turns it into a guarantee.

---

## 7. Aarav's Fix, Step by Step

1. **Read the hardware:** `lscpu` showed two NUMA nodes with a remote distance of 21.
2. **Read the pod:** `cpuset.cpus.effective` was `0-127` and `numa_maps` showed memory split across both sockets.
3. **Change the kubelet:** a KubeletConfig on the `fraud` pool set the static CPU Manager and the `single-numa-node` Topology Manager policy.
4. **Make the pod Guaranteed:** requests equal to limits, 16 whole CPUs and 48 GiB.
5. **Verify placement:** every pod's CPUs sat on one socket, and over 98% of its memory was local.
6. **Watch the peak:** at 9,000 transactions a second, all six pods held p99 between 16 and 19 milliseconds.

Fallbacks to the rules engine dropped from 0.7% to under 0.01%. The extra replicas the team had added the month before were removed, which saved about ₹2.6 lakh a month in node capacity.

> 💡 **Why more replicas never fixed it**
> 
> Each new replica had the same chance of straddling both sockets. Adding pods added more coin tosses. Pinning each pod to one NUMA node removed the coin toss.

---

## 8. Common Myths

**✅ Pros**

- Reality: on a two socket server, remote memory is slower and its bandwidth is shared.
- Reality: the default scheduler only checks node totals, not whether a pod fits one socket.
- Reality: only Guaranteed pods with whole CPU counts get exclusive, aligned CPUs.
- Reality: most web workloads do not need NUMA alignment; latency critical ones do.

**❌ Cons**

- Myth: memory is memory; where it sits does not matter.
- Myth: if a node has enough free CPUs, the pod will be NUMA aligned.
- Myth: turning on the static CPU Manager pins every pod.
- Myth: every OpenShift node should use single-numa-node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fractional CPU request like 15.5 | The pod stays in the shared pool | Request a whole number of CPUs |
| Requests lower than limits | The pod is Burstable, not Guaranteed | Set requests equal to limits |
| Asking for more than one socket holds | TopologyAffinityError on admission | Size pods to fit one NUMA node |
| single-numa-node on the general worker pool | Ordinary large pods start getting rejected | Use a dedicated pool for latency critical apps |
| Assuming the scheduler knows NUMA | Pods land on nodes where they cannot fit one socket | Use the NUMA Resources Operator for NUMA aware scheduling |

The last row deserves a word. When the kubelet rejects a pod with `TopologyAffinityError`, a Deployment simply creates another pod, which may land on the same node and fail again. The NUMA Resources Operator adds a secondary scheduler that knows each node's free resources per NUMA node.

---

## 10. Interview Questions on This Topic

NUMA comes up in OpenShift interviews for telco, trading, payments and performance engineering roles.

| Question | What a strong answer includes |
|---|---|
| What is NUMA? | Each socket has local memory; remote access crosses an interconnect and costs more |
| How do you see a node's NUMA layout? | lscpu, /sys/devices/system/node, distance values |
| What do CPU Manager and Topology Manager do? | Exclusive CPUs for Guaranteed pods; admission based on NUMA hints |
| Topology Manager policies? | none, best-effort, restricted, single-numa-node, and container or pod scope |
| What is TopologyAffinityError? | The kubelet rejected a pod that could not fit the policy on this node |

#### A weak answer and a strong one

> NUMA is about memory. We give the pod more CPU and memory so it does not get slow.

> NUMA means each socket has local memory and remote access costs more. Our fraud scoring pods ran on all 128 CPUs of two socket nodes, and numa_maps showed memory split across both sockets, so p99 swung between 18 and 41 milliseconds. I set the static CPU Manager and single-numa-node with pod scope through a KubeletConfig on a dedicated pool, made the pods Guaranteed with 16 whole CPUs, and verified the cpuset. Every pod settled at about 18 milliseconds.

The strong answer explains the hardware, shows evidence from the pod and names the exact kubelet settings.

---

## 11. Try This Today

You can do the first two on any Linux machine or free tier VM, and the rest on OpenShift Local.

- **Read your layout:** run `lscpu | grep -i numa` and `cat /sys/devices/system/node/node*/distance`. A laptop shows one node; a large cloud VM may show two.
- **Check a process:** run the `numa_maps` awk command from this lesson against your shell's own process with `/proc/$$/numa_maps`.
- **See the CPU Manager state:** on OpenShift Local run `oc debug node` and `cat /var/lib/kubelet/cpu_manager_state` to see the current policy.
- **Compare QoS:** create one pod with requests equal to limits and one without, then compare `cpuset.cpus.effective` inside each after enabling the static policy.

---

## 12. Key Takeaways

- NUMA nodes pair CPUs with local memory; remote access is slower and shares interconnect bandwidth.
- By default OpenShift pods share all CPUs, so threads and memory can straddle sockets.
- The static CPU Manager plus the single-numa-node Topology Manager keep a Guaranteed pod on one socket.
- Pods must have requests equal to limits and whole CPUs, and must fit inside one NUMA node.
- Verify with cpuset.cpus.effective and numa_maps. Aarav's six pods all settled near 18 milliseconds.
- Next up is **Performance profiles**, which bundle CPU isolation, huge pages, NUMA alignment and kernel tuning into one OpenShift resource.
