# NUMA

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-numa-2

Aarav was an SRE at a stock broking firm in Mumbai. The firm ran its market data feed handlers on a bare metal OpenShift cluster: pods that read the exchange's multicast feed through an SR-IOV virtual function, decoded it and passed prices to the trading engines. The target was a p99 of 20 microseconds from wire to engine, and on a good day the handlers hit 18.

The trouble was that good days were random. After roughly one in three redeployments, p99 jumped to 70 microseconds and stayed there until the next rollout. Same image, same node type, same traffic. Traders noticed because their orders reached the exchange a few microseconds late, and in that business a few microseconds can mean lakhs of rupees in missed fills over a busy week.

Aarav finally compared a fast pod with a slow one and found the only difference: which CPUs each pod landed on. The slow pod was running on the other socket from its network card. That was Aarav's introduction to NUMA.

![Map of this topic. At the top is NUMA in a black box. Below it six parts: what NUMA is, local and remote memory. Reading the layout with lscpu and sysfs. Pinning a pod, one socket for everything. Topology Manager, policies and hints. NUMA aware scheduling with the NUMA Resources Operator. And interview questions, what they really ask.](../images/openshift-numa-2/1796028550461-422683215.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What NUMA Actually Is

> 💡 **In one line**
> 
> NUMA (Non Uniform Memory Access) is a server design where each CPU socket has its own local memory and PCIe devices, so a core reaches its own socket's memory and cards quickly and the other socket's memory and cards more slowly, over an interconnect.

A modern two socket server is really two computers glued together. Each socket has its own cores, its own memory channels and its own PCIe lanes. When a core needs data from the other socket's memory, or a packet from a card plugged into the other socket, the request crosses an interconnect: UPI on Intel Xeon, Infinity Fabric on AMD EPYC. That trip adds latency and uses shared bandwidth.

- **NUMA node:** a group of cores plus the memory and devices closest to them. Usually one per socket, but AMD EPYC settings such as NPS2 or NPS4 split one socket into several nodes.
- **Local access:** a core reading memory or a device on its own NUMA node. This is the fast path.
- **Remote access:** a core reaching across the interconnect. It works, just more slowly, and the cost shows up most in latency sensitive code.

![Two NUMA nodes, one above the other, each in a dashed box. NUMA node 0, in black, holds cores 0 to 23 and siblings 48 to 71. Its yellow socket 0 cores, fast to local parts, connect to local RAM of 192 GB with fast access and to the E810 NIC on the PCIe lanes of socket 0. NUMA node 1, in black, holds cores 24 to 47 and siblings 72 to 95. Its yellow socket 1 cores, with no NIC of their own, connect to their own local RAM of 192 GB and to a grey UPI link to node 0, where remote access is slower.](../images/openshift-numa-2/1796028551177-916234815.png)

*The NIC belongs to node 0. A pod on node 1 pays a toll on every packet.*

For a web API this barely matters. For a feed handler, a DPDK app or a GPU job moving gigabytes per second, the gap between local and remote access becomes the jitter you see in p99.

---

## 2. Reading the NUMA Layout of a Node

Before tuning anything, find out which CPUs, memory and devices belong to which node. Aarav ran these from a debug shell on a two socket worker with 24 core Xeons. Your ranges and names will differ.

```bash
oc debug node/worker-cnf-0
chroot /host
lscpu | grep -i numa
cat /sys/class/net/ens1f0/device/numa_node
grep -h HugePages_Total /sys/devices/system/node/node*/meminfo
```

*`lscpu` lists CPUs per NUMA node. The sysfs file gives the NIC's node. The last line shows hugepages reserved on each node.*

```plaintext
NUMA node(s):                         2
NUMA node0 CPU(s):                    0-23,48-71
NUMA node1 CPU(s):                    24-47,72-95
0
Node 0 HugePages_Total:     8
Node 1 HugePages_Total:     8
```

Three facts fall out. The NIC is on node 0. Logical CPUs 48 to 71 are hyperthread siblings of cores 0 to 23. Hugepages are split evenly, which is fine only if pods that need them can use either side. A `numa_node` value of `-1` means the platform did not report one, which you will often see on single socket machines and VMs.

> **Note**
> 
> GPUs and NVMe drives have the same file: `/sys/bus/pci/devices/<address>/numa_node`. Check it for every device a latency sensitive pod will use.

---

## 3. How the Kubelet Keeps a Pod on One Node

The kubelet has four managers that work together. Three of them know about one resource each and offer **hints**, lists of NUMA nodes that could satisfy the request. The **Topology Manager** combines the hints and decides whether to admit the pod.

- **CPU Manager:** with the `static` policy, gives Guaranteed pods with whole CPUs exclusive cores.
- **Memory Manager:** with the `Static` policy, reserves memory and hugepages for Guaranteed pods on specific NUMA nodes.
- **Device Manager:** passes on hints from device plugins, such as the SR-IOV or GPU plugins, about where each device sits.
- **Topology Manager:** applies a policy to the merged hints, at container or pod scope.

![Admission flow. Top row from left to right: a Guaranteed pod reaches the kubelet, the hint providers for CPU, memory and devices offer NUMA hints, and the yellow Topology Manager merges the hints. Below it a yellow decision asks whether everything fits on one NUMA node. If yes, the pod is admitted and pinned to node 0, shown in black. If no, it is rejected with TopologyAffinityError, shown in grey.](../images/openshift-numa-2/1796028551967-785254038.png)

*With single-numa-node, a pod either fits on one node or is refused by the kubelet.*

| Topology Manager policy | What it does | When to use it |
|---|---|---|
| none | No alignment; the default in plain Kubernetes | General purpose nodes |
| best-effort | Prefers aligned resources, admits the pod anyway | Nice to have, not critical |
| restricted | Admits only if preferred alignment is possible | Strict apps that can span nodes |
| single-numa-node | Admits only if all aligned resources fit on one node | Telco, DPDK, low latency trading |

---

## 4. Turning It On With a PerformanceProfile

On OpenShift you rarely set these kubelet options by hand. The Node Tuning Operator sets the CPU Manager, Memory Manager and Topology Manager together from the `numa` section of a PerformanceProfile.

```yaml
apiVersion: performance.openshift.io/v2
kind: PerformanceProfile
metadata:
  name: feed-perf
spec:
  cpu:
    reserved: "0-1,48-49"
    isolated: "2-47,50-95"
  hugepages:
    defaultHugepagesSize: 1G
    pages:
      - size: 1G
        count: 12
        node: 0
      - size: 1G
        count: 4
        node: 1
  numa:
    topologyPolicy: single-numa-node
  nodeSelector:
    node-role.kubernetes.io/worker-cnf: ""
```

*Hugepages are now skewed towards node 0, where the NIC lives, and the Topology Manager policy is single-numa-node.*

Once the nodes reboot with the new MachineConfig, confirm what the kubelet is really using. On OpenShift the kubelet config is a JSON file.

```bash
oc debug node/worker-cnf-0 -- chroot /host grep -E 'cpuManagerPolicy|memoryManagerPolicy|topologyManagerPolicy' /etc/kubernetes/kubelet.conf
```

```plaintext
  "cpuManagerPolicy": "static",
  "memoryManagerPolicy": "Static",
  "topologyManagerPolicy": "single-numa-node",
```

---

## 5. Pinning a Pod to One NUMA Node

Alignment only applies to **Guaranteed** pods: every container has requests equal to limits, and CPU is a whole number. Aarav's feed handler asked for CPUs, memory, hugepages and one VF.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: feed-handler-0
  namespace: marketdata
  annotations:
    k8s.v1.cni.cncf.io/networks: nse-feed
spec:
  containers:
    - name: handler
      image: registry.example.in/trading/feed-handler:5.2.0
      resources:
        requests:
          cpu: "6"
          memory: 4Gi
          hugepages-1Gi: 2Gi
          openshift.io/feednics: "1"
        limits:
          cpu: "6"
          memory: 4Gi
          hugepages-1Gi: 2Gi
          openshift.io/feednics: "1"
      volumeMounts:
        - name: hugepages
          mountPath: /dev/hugepages
  volumes:
    - name: hugepages
      emptyDir:
        medium: HugePages
```

Now check where the pod landed. The cgroup files inside the container show its CPUs and its allowed memory nodes.

```bash
oc exec -n marketdata feed-handler-0 -- cat /sys/fs/cgroup/cpuset.cpus.effective /sys/fs/cgroup/cpuset.mems.effective
```

```plaintext
2-4,50-52
0
```

Six CPUs, three physical cores with their siblings, all on node 0, with memory limited to node 0 as well. That is the same node as the NIC from section 2, so every packet and buffer stays local.

---

## 6. The Scheduler Does Not See NUMA

A week later Aarav hit the second NUMA problem. A new handler pod sat in a state that looked alarming.

```bash
oc get pods -n marketdata
oc describe pod feed-handler-3 -n marketdata | tail -3
```

```plaintext
NAME             READY   STATUS                   RESTARTS   AGE
feed-handler-0   1/1     Running                  0          6d
feed-handler-3   0/1     TopologyAffinityError    0          42s
  Type     Reason                 Age   From     Message
  ----     ------                 ----  ----     -------
  Warning  TopologyAffinityError  42s   kubelet  Resources cannot be allocated with Topology locality
```

The default scheduler only sees totals per node. The worker had 14 free CPUs in total, so the pod was placed there. But node 0, where the NIC and most hugepages were, had only 4 free CPUs. The kubelet refused the pod at admission, and it did not move elsewhere on its own.

The fix is the **NUMA Resources Operator**. It runs an exporter on each tuned node that publishes free resources per NUMA zone as `NodeResourceTopology` objects, and it deploys a secondary, NUMA aware scheduler that reads them.

```yaml
apiVersion: nodetopology.openshift.io/v1
kind: NUMAResourcesOperator
metadata:
  name: numaresourcesoperator
spec:
  nodeGroups:
    - machineConfigPoolSelector:
        matchLabels:
          pools.operator.machineconfiguration.openshift.io/worker-cnf: ""
---
apiVersion: nodetopology.openshift.io/v1
kind: NUMAResourcesScheduler
metadata:
  name: numaresourcesscheduler
spec:
  imageSpec: registry.redhat.io/openshift4/noderesourcetopology-scheduler-rhel9:v4.20
```

*Install the operator from OperatorHub first. Match the scheduler image tag to your cluster's minor version.*

Pods opt in with one line in their spec, `schedulerName: topo-aware-scheduler`. That scheduler only picks a worker where a single NUMA zone can hold the whole pod.

```bash
oc get noderesourcetopology worker-cnf-0 -o jsonpath='{range .zones[*]}{.name}{" cpu available: "}{.resources[?(@.name=="cpu")].available}{"\n"}{end}'
```

```plaintext
node-0 cpu available: 4
node-1 cpu available: 10
```

---

## 7. Aarav's Feed Handlers, Fixed Properly

1. **Map the hardware:** NIC, GPU and NVMe `numa_node` values recorded for every worker.
2. **Tune the nodes:** PerformanceProfile with `single-numa-node` and hugepages weighted towards the NIC's node.
3. **Make pods Guaranteed:** whole CPUs, equal requests and limits, hugepages and the VF requested together.
4. **Schedule with NUMA in mind:** NUMA Resources Operator installed and handlers moved to `topo-aware-scheduler`.
5. **Verify every rollout:** a post deploy check reads `cpuset.mems.effective` and fails the rollout if it is not the NIC's node.

Over the next 40 redeployments, p99 stayed between 17 and 19 microseconds every time. No pod got stuck in TopologyAffinityError, because the scheduler now only chose workers where one NUMA node had room.

> 💡 **What changed**
> 
> The app, the image and the hardware stayed the same. Aarav made placement deliberate: the kubelet keeps a pod's CPUs, memory and devices on one NUMA node, and the scheduler knows which nodes can actually do that before it picks one.

---

## 8. Common Myths

**✅ Pros**

- Reality: Burstable and BestEffort pods are never aligned; only Guaranteed pods are.
- Reality: the default scheduler counts totals and can place pods the kubelet then rejects.
- Reality: AMD NPS settings can create several NUMA nodes inside one socket.
- Reality: remote access works, it is just slower, so a NUMA miss shows up as latency.

**❌ Cons**

- Myth: setting single-numa-node aligns every pod on the node.
- Myth: if a node has enough free CPU in total, the pod will run there.
- Myth: one socket always means one NUMA node.
- Myth: a pod on the wrong NUMA node will crash or log errors.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fractional CPU requests | Pod is not aligned and floats across sockets | Whole CPUs with requests equal to limits |
| Hugepages split evenly by default | Node with the NIC runs out first | Reserve more pages on the device's NUMA node |
| Ignoring device numa_node | CPUs aligned but NIC or GPU on the other socket | Record numa_node for every device |
| single-numa-node without a NUMA aware scheduler | Pods land on nodes and fail with TopologyAffinityError | Use the NUMA Resources Operator scheduler |
| Pods larger than one NUMA node | They can never be admitted | Size pods to fit a single node's free resources |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is NUMA? | Per socket memory and PCIe, local versus remote access, interconnect cost |
| How do you find a NIC's NUMA node? | /sys/class/net/IFACE/device/numa_node, lscpu for CPU ranges |
| What does the Topology Manager do? | Merges hints from CPU, memory and device managers and applies a policy |
| What is TopologyAffinityError? | Kubelet rejected a pod because aligned resources did not fit on one node |
| How do you avoid it? | NUMA Resources Operator, NodeResourceTopology data and topo-aware-scheduler |

#### A weak answer and a strong one

> NUMA is about memory on servers with many CPUs, and you should keep things close together.

> On NUMA servers each socket has local memory and PCIe devices, and crossing the interconnect adds latency. On OpenShift a PerformanceProfile with single-numa-node turns on the static CPU and Memory Managers and the Topology Manager, so a Guaranteed pod gets CPUs, memory and its VF from one node. Because the default scheduler only sees totals, we added the NUMA Resources Operator and its scheduler. That took our feed handler p99 from a random 18 or 70 microseconds to a steady 18.

The strong answer covers hardware, kubelet and scheduler, and backs it with a measured result.

---

## 11. Try This Today

You can explore NUMA for free in about 20 minutes on any Linux machine.

- **Look at your layout:** run `lscpu | grep -i numa` and `ls /sys/devices/system/node/`. A laptop usually shows a single node0.
- **Install numactl:** `sudo apt install numactl`, then `numactl --hardware` shows nodes, memory per node and the distance table.
- **Find device placement:** run `cat /sys/class/net/*/device/numa_node` and note any device that reports -1.
- **Validate the YAML:** check the PerformanceProfile, pod and NUMA operator objects from this lesson with `kubeconform -strict -ignore-missing-schemas`.

---

## 12. Key Takeaways

- NUMA servers give each socket its own memory and devices; crossing to the other socket costs latency.
- Read the layout with lscpu and the numa_node file of every NIC, GPU and NVMe drive.
- The Topology Manager merges hints from the CPU, Memory and Device Managers; single-numa-node is the strict policy for latency work.
- Only Guaranteed pods with whole CPUs are aligned, and the PerformanceProfile turns all of it on together.
- The default scheduler sees totals, so use the NUMA Resources Operator and topo-aware-scheduler to avoid TopologyAffinityError.
- Next up is **Real-time workloads**, which builds on isolated, NUMA aligned CPUs with the real time kernel for predictable response times.
