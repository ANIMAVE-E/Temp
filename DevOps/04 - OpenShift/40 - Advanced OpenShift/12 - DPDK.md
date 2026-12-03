# DPDK

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-dpdk

Charvi worked at a network security company in Hyderabad that built a virtual firewall for internet service providers. The firewall ran as pods on bare metal OpenShift, and every pod already had an SR-IOV virtual function on a 25 Gbps Intel E810 port. A regional ISP wanted to run it in front of 4 lakh broadband users, and the requirement was blunt: 12 million packets per second per pod at small packet sizes, with no drops.

The first load test with 64 byte packets reached 2.1 million packets per second and then fell apart. Drops climbed to 3%, one CPU core sat at 100% in softirq handling interrupts, and the rest of the cores waited on system calls. Moving to SR-IOV had removed Open vSwitch from the path, but the Linux kernel itself was now the bottleneck. The ISP's acceptance test was in a month.

The fix was to take the kernel out of the data path completely. That is what DPDK does, and this lesson follows how Charvi made it work on OpenShift.

![Map of this topic. At the top is DPDK in a black box. Below it six parts: what DPDK is, packets in user space. Why the kernel is slow at millions of packets. Preparing the node, tuning and vfio-pci. The DPDK pod with hugepages, CPUs and a VF. Proving it with testpmd and real packet rates. And interview questions, what they really ask.](../images/openshift-dpdk/1796028375862-243424016.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DPDK Actually Is

> 💡 **In one line**
> 
> DPDK (Data Plane Development Kit) is an open source set of libraries and drivers that lets an application send and receive packets directly from the network card in user space, by polling the card's queues instead of waiting for kernel interrupts.

DPDK started at Intel and is now a Linux Foundation project. It is used in 5G user planes, virtual routers, firewalls, load balancers and trading systems. The application links DPDK libraries and becomes its own network driver.

- **EAL (Environment Abstraction Layer):** starts DPDK: finds CPUs, maps hugepage memory and probes the network devices you allow.
- **PMD (poll mode driver):** a user space driver for one family of cards, such as `net_iavf` for Intel VFs or `net_mlx5` for NVIDIA ConnectX. It reads the card's descriptor rings in a tight loop.
- **Hugepages:** 2 MiB or 1 GiB memory pages that hold packet buffers. Fewer, bigger pages mean fewer TLB misses and memory that never gets swapped or moved.
- **lcores:** the CPU cores DPDK threads are pinned to. Each forwarding core runs at 100% all the time, even with no traffic.

---

## 2. Why the Kernel Is Slow at Millions of Packets

A 10 Gbps link full of 64 byte packets carries about 14.88 million packets per second. That leaves roughly 67 nanoseconds per packet, less than a single cache miss to main memory in some cases. The kernel path spends that budget on interrupts, socket buffer allocation, copies from kernel to user memory and one system call per read.

![Two paths side by side, each under a grey header. On the left, the DPDK path from top to bottom: the VF is bound to vfio-pci and mapped into the app, the poll mode driver busy loops on the rings, and the app reads hugepage buffers with no copy and no system call, shown in black. On the right, the kernel path from top to bottom: the NIC raises an interrupt per batch of packets, the kernel driver and stack do softirq work, copies and checks, and the app calls recv(), one system call per read.](../images/openshift-dpdk/1796028376561-119056717.png)

*DPDK skips interrupts, copies and system calls by owning the device from user space.*

|  | SR-IOV netdevice (kernel) | SR-IOV with DPDK |
|---|---|---|
| Driver | Kernel driver such as iavf | User space PMD such as net_iavf |
| How packets arrive | Interrupts and softirq | Busy polling on dedicated cores |
| App code | Normal sockets | Written against DPDK APIs |
| CPU when idle | Near zero | 100% on each polling core |
| Node needs | SR-IOV VFs | VFs on vfio-pci, hugepages, isolated CPUs |
| Tools like ip and tcpdump on the VF | Work normally | Do not see the interface |

> **Note**
> 
> NVIDIA ConnectX cards work differently. Their DPDK driver is bifurcated: the VF stays on the kernel `mlx5_core` driver and DPDK talks to it through RDMA verbs. On OpenShift you use `deviceType: netdevice` with `isRdma: true` for these cards instead of vfio-pci.

---

## 3. Preparing the Node With a PerformanceProfile

DPDK needs three things from the node: dedicated CPUs that the kernel will not disturb, hugepages reserved at boot, and an IOMMU so vfio-pci can safely give a device to user space. On OpenShift the Node Tuning Operator handles the first two through a **PerformanceProfile**. Charvi labelled the firewall workers `worker-cnf` and gave them their own machine config pool first.

![The full chain in two rows. Top row from left to right: a yellow PerformanceProfile for CPUs and hugepages, then an SR-IOV policy putting VFs on vfio-pci, then a SriovNetwork that makes the attachment for the pod. Bottom row from left to right: a yellow Guaranteed pod with CPUs, hugepages and a VF, then the app finds its VF through the PCIDEVICE variable, then line rate, 14 Mpps per pod, in black.](../images/openshift-dpdk/1796028377220-222047578.png)

*Every piece a DPDK pod depends on, from node tuning to the running app.*

```yaml
apiVersion: performance.openshift.io/v2
kind: PerformanceProfile
metadata:
  name: cnf-perf
spec:
  cpu:
    reserved: "0-3,32-35"
    isolated: "4-31,36-63"
  hugepages:
    defaultHugepagesSize: 1G
    pages:
      - size: 1G
        count: 16
        node: 0
  numa:
    topologyPolicy: single-numa-node
  realTimeKernel:
    enabled: false
  machineConfigPoolSelector:
    machineconfiguration.openshift.io/role: worker-cnf
  nodeSelector:
    node-role.kubernetes.io/worker-cnf: ""
```

*Reserved CPUs run the OS and kubelet. Isolated CPUs are kept for pinned workloads. Sixteen 1 GiB hugepages are reserved on NUMA node 0, where the NIC sits.*

Applying the profile rolls out a MachineConfig, so each node in the pool reboots once. It also creates a RuntimeClass called `performance-cnf-perf`, which pods use to switch off CPU load balancing on their cores. After the reboot, Charvi checked the hugepages. The output is from a two socket Dell worker; your numbers will differ.

```bash
oc get node worker-cnf-0 -o jsonpath='{.status.allocatable.hugepages-1Gi}{"\n"}'
oc debug node/worker-cnf-0 -- chroot /host cat /proc/cmdline
```

```plaintext
16Gi
BOOT_IMAGE=(hd0,gpt3)/ostree/rhcos-4b1e.../vmlinuz-5.14.0-570.49.1.el9_6.x86_64 ... intel_iommu=on iommu=pt ... default_hugepagesz=1G hugepagesz=1G hugepages=16 ... isolcpus=managed_irq,4-31,36-63 systemd.cpu_affinity=0,1,2,3,32,33,34,35
```

---

## 4. Binding Virtual Functions to vfio-pci

For Intel cards the SR-IOV policy changes one field compared with a normal kernel setup. With `deviceType: vfio-pci` the VFs are unbound from `iavf` and bound to `vfio-pci`, so they disappear from `ip link` on the node and wait for a user space driver.

```yaml
apiVersion: sriovnetwork.openshift.io/v1
kind: SriovNetworkNodePolicy
metadata:
  name: fw-dpdk
  namespace: openshift-sriov-network-operator
spec:
  resourceName: fwnics
  nodeSelector:
    node-role.kubernetes.io/worker-cnf: ""
  priority: 20
  numVfs: 4
  mtu: 1500
  nicSelector:
    vendor: "8086"
    deviceID: "1593"
    pfNames:
      - ens1f1
  deviceType: vfio-pci
---
apiVersion: sriovnetwork.openshift.io/v1
kind: SriovNetwork
metadata:
  name: vfw-wan
  namespace: openshift-sriov-network-operator
spec:
  resourceName: fwnics
  networkNamespace: vfw
  vlan: 300
```

*No IPAM here. A DPDK app manages its own addresses, so Multus only needs to hand over the device.*

---

## 5. Writing the DPDK Pod Spec

This is where most first attempts fail. A DPDK pod must be in the **Guaranteed** QoS class with whole CPUs so it gets exclusive cores, must request hugepages, and needs a few Linux capabilities to lock memory.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: vfw-0
  namespace: vfw
  annotations:
    k8s.v1.cni.cncf.io/networks: vfw-wan
    cpu-load-balancing.crio.io: "disable"
    cpu-quota.crio.io: "disable"
    irq-load-balancing.crio.io: "disable"
spec:
  runtimeClassName: performance-cnf-perf
  serviceAccountName: vfw-dpdk
  containers:
    - name: vfw
      image: registry.example.in/netsec/vfw-dpdk:2.8.0
      securityContext:
        runAsUser: 0
        capabilities:
          add: ["IPC_LOCK", "SYS_RESOURCE", "NET_RAW"]
      volumeMounts:
        - name: hugepages
          mountPath: /dev/hugepages
      resources:
        requests:
          cpu: "4"
          memory: 2Gi
          hugepages-1Gi: 4Gi
          openshift.io/fwnics: "1"
        limits:
          cpu: "4"
          memory: 2Gi
          hugepages-1Gi: 4Gi
          openshift.io/fwnics: "1"
  volumes:
    - name: hugepages
      emptyDir:
        medium: HugePages
```

- **Equal requests and limits with whole CPUs:** puts the pod in Guaranteed QoS so the CPU Manager pins it to 4 exclusive cores.
- **The three crio.io annotations:** with the performance RuntimeClass, stop the kernel from balancing other work and interrupts onto those cores and remove CFS quota throttling.
- **hugepages-1Gi and the HugePages volume:** give the EAL 4 GiB of pinned memory for packet buffers.
- **Capabilities:** IPC_LOCK lets DPDK lock memory. The service account needs an SCC that allows these capabilities and root; keep that SCC bound to this one account only.

---

## 6. Proving the Data Path With testpmd

Before running the real firewall, Charvi tested the plumbing with `dpdk-testpmd`, the test app that ships with DPDK. The device plugin tells the pod which VF it got through an environment variable named after the resource.

```bash
oc exec -n vfw vfw-0 -- printenv PCIDEVICE_OPENSHIFT_IO_FWNICS
oc exec -n vfw vfw-0 -- cat /sys/fs/cgroup/cpuset.cpus.effective
```

```plaintext
0000:3b:11.0
4-5,36-37
```

Four exclusive CPUs, two physical cores with their hyperthread siblings, all on NUMA node 0. Now start testpmd on those CPUs with only that VF allowed. One lcore manages, two forward packets.

```bash
dpdk-testpmd -l 4,5,36 -a 0000:3b:11.0 -- --nb-cores=2 --forward-mode=mac --auto-start --stats-period 5
```

*`-l` picks lcores, `-a` allows one PCI device, and everything after `--` goes to testpmd itself.*

```plaintext
EAL: Detected CPU lcores: 64
EAL: Detected NUMA nodes: 2
EAL: Selected IOVA mode 'VA'
EAL: VFIO support initialized
EAL: Probe PCI driver: net_iavf (8086:1889) device: 0000:3b:11.0 (socket 0)
Configuring Port 0 (socket 0)
Port 0: 6E:1E:44:0B:92:80
Checking link statuses...
Done

  ######################## NIC statistics for port 0  ########################
  RX-packets: 71012344   RX-missed: 0          RX-bytes:  4544790016
  RX-errors: 0
  RX-nombuf:  0
  TX-packets: 71012344   TX-errors: 0          TX-bytes:  4544790016

  Throughput (since last show)
  Rx-pps:     14202468          Rx-bps:   7271663616
  Tx-pps:     14202468          Tx-bps:   7271663616
  ############################################################################
```

Read three things. `net_iavf` means the user space driver took the VF. `socket 0` means the device and the cores share a NUMA node. `RX-missed: 0` at 14.2 million packets per second means no drops.

---

## 7. Charvi's Firewall, Fixed Properly

1. **BIOS:** VT-d and SR-IOV on, and the NIC confirmed on socket 0 with `cat /sys/class/net/ens1f1/device/numa_node`.
2. **Node tuning:** PerformanceProfile with isolated CPUs and 16 x 1 GiB hugepages on node 0.
3. **VFs:** a second SR-IOV policy put 4 VFs on `ens1f1` into vfio-pci.
4. **Security:** a custom SCC allowing the three capabilities, bound only to the `vfw-dpdk` service account.
5. **Pod:** Guaranteed QoS, performance RuntimeClass, the crio annotations and a hugepages volume.
6. **Proof:** testpmd first, then the firewall itself on the same spec.

At the ISP's acceptance test each firewall pod held 13.6 million packets per second of mixed traffic with zero drops for six hours, using two polling cores. The old kernel based build had needed five pods for less than that.

> 💡 **What changed**
> 
> Charvi stopped asking the kernel to move packets. The app owns the VF, polls it from dedicated cores and keeps every buffer in hugepages on the same NUMA node as the card. OpenShift's job became preparing the node and handing over the device cleanly.

---

## 8. Common Myths

**✅ Pros**

- Reality: DPDK only helps apps written against its APIs; a normal app gains nothing.
- Reality: polling cores show 100% CPU by design, even when idle.
- Reality: NVIDIA ConnectX cards use the bifurcated driver, not vfio-pci.
- Reality: the pod keeps eth0 on the cluster network for everything else.

**❌ Cons**

- Myth: turning on DPDK makes any containerised app faster.
- Myth: a DPDK pod at 100% CPU is a bug that needs fixing.
- Myth: every NIC needs vfio-pci for DPDK.
- Myth: a DPDK pod cannot use Services or DNS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fractional CPU like 3500m | Pod is not Guaranteed, cores are shared, packets drop | Whole CPUs with requests equal to limits |
| Hugepages on the wrong NUMA node | EAL fails or traffic crosses sockets and slows | Reserve pages on the NIC's NUMA node |
| Forgetting the hugepages volume | EAL cannot map memory and exits at startup | Mount an emptyDir with medium HugePages |
| Using the privileged SCC for the whole namespace | Every pod there gets root powers | A tight custom SCC for one service account |
| Running tcpdump on the node to debug the VF | The VF is not a kernel interface any more | Use DPDK tools such as dpdk-pdump or app counters |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is DPDK? | User space drivers, poll mode, hugepages, bypassing interrupts and system calls |
| Why is the kernel slow for small packets? | Per packet interrupts, copies and syscalls against a 67 ns budget at 10 Gbps |
| What does a DPDK pod need on OpenShift? | PerformanceProfile, vfio-pci VFs, Guaranteed QoS, hugepages, capabilities, RuntimeClass |
| vfio-pci vs bifurcated driver? | Intel VFs bind to vfio-pci; NVIDIA mlx5 stays on the kernel driver with RDMA |
| How do you prove the path works? | testpmd on pinned lcores, check the PMD name, socket and RX-missed |

#### A weak answer and a strong one

> DPDK is a library that makes networking faster for containers.

> DPDK moves packet processing into user space. A poll mode driver reads the NIC rings from dedicated cores, buffers live in hugepages, and there are no interrupts or system calls per packet. On OpenShift we prepared workers with a PerformanceProfile, bound Intel VFs to vfio-pci through the SR-IOV operator, and ran a Guaranteed pod with hugepages. testpmd showed 14.2 Mpps with zero RX-missed before we shipped.

The strong answer explains the mechanism, lists every OpenShift piece and closes with a measured result.

---

## 11. Try This Today

You can run DPDK for free on any Ubuntu 24.04 VM, with no special NIC, in about 20 minutes.

- **Install:** `sudo apt install dpdk` gives you `dpdk-testpmd`.
- **Run with fake ports:** `sudo dpdk-testpmd --no-huge -m 512 --no-pci --vdev=net_null0 --vdev=net_null1 -- -i` starts testpmd on two null ports without hugepages or hardware.
- **Play:** type `start`, wait a few seconds, then `show port stats all` and `stop`. Watch a core hit 100% in `top` while it polls.
- **Read the spec:** validate the PerformanceProfile and pod YAML from this lesson with `kubeconform -strict -ignore-missing-schemas`.

---

## 12. Key Takeaways

- DPDK lets an app drive the NIC from user space with poll mode drivers, hugepages and pinned cores.
- It wins when packets are small and many; the kernel's per packet cost is the limit it removes.
- On OpenShift a PerformanceProfile isolates CPUs and reserves hugepages, and the SR-IOV operator binds VFs to vfio-pci.
- The pod must be Guaranteed with whole CPUs, hugepages, the performance RuntimeClass and narrow capabilities.
- Prove the path with testpmd: right PMD, same NUMA socket, zero RX-missed.
- Next up is **NUMA**, which explains why the card, the cores and the memory must sit on the same socket and how OpenShift keeps them there.
