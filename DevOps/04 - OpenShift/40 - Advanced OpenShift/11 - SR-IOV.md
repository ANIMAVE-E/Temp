# SR-IOV

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-sr-iov

Kartik was a platform engineer at a telecom software company in Gurugram. The team was building a 5G user plane function, the part of the mobile core that actually carries subscriber traffic, for an Indian operator. It ran as pods on a bare metal OpenShift cluster with Intel E810 network cards at 25 Gbps per port. The contract said each user plane pod had to push 20 Gbps with p99 latency under 100 microseconds.

In the lab, the numbers were painful. Through the normal pod network, each pod topped out near 7 Gbps. Six CPU cores on every worker were busy doing nothing but moving packets through the kernel and Open vSwitch, and p99 latency during the evening peak test touched 900 microseconds. The demo was in three weeks, and the card itself sat at less than a third of its capacity.

A senior engineer looked at the graphs and said one word: SR-IOV. This lesson is what Kartik learned that week.

![Map of this topic. At the top is SR-IOV in a black box. Below it six parts: what SR-IOV is, one NIC with many VFs. Why pod networking caps out, the default packet path. The SR-IOV Operator, install and node checks. Carving VFs with SriovNetworkNodePolicy. A pod with its own VF using SriovNetwork and net1. And interview questions, what they really ask.](../images/openshift-sr-iov/1796028184775-817507527.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SR-IOV Actually Is

> 💡 **In one line**
> 
> SR-IOV (Single Root I/O Virtualization) is a PCI Express standard that lets one physical network card present itself as many separate lightweight network devices, so each pod or VM can get its own slice of the hardware and send packets without going through the host's software switch.

A network card that supports SR-IOV exposes two kinds of PCI functions. The real port is the **physical function**. The small copies it creates are **virtual functions**. Each virtual function has its own MAC address, its own transmit and receive queues and its own PCI address, and the card's internal switch sorts incoming frames to the right one in hardware.

- **PF (physical function):** the full featured port, for example `ens1f0`. The host driver (`ice` for Intel E810, `mlx5_core` for NVIDIA ConnectX) controls it and creates the VFs.
- **VF (virtual function):** a lightweight PCI device carved from the PF. It can be handed to a pod as a normal Linux interface or bound to `vfio-pci` for user space drivers.
- **Embedded switch:** logic inside the NIC that forwards traffic between the wire, the PF and each VF by MAC address and VLAN.

![One physical NIC port called ens1f0, the PF at 25 Gbps, shown in black at the top. Below it three yellow virtual functions, VF 0, VF 1 and VF 2, each with its own MAC address and queues. Each VF connects down to one pod: pod upf-0 sees VF 0 as net1, pod upf-1 sees VF 1 as net1, and pod upf-2 sees VF 2 as net1.](../images/openshift-sr-iov/1796028185677-706227528.png)

*One physical port, many virtual functions, and each pod owns one of them.*

---

## 2. Why the Default Pod Network Hits a Ceiling

On OpenShift the default pod network is OVN-Kubernetes. A packet leaving a pod crosses a veth pair, goes through Open vSwitch on the node, may get Geneve encapsulation to reach another node, and only then reaches the NIC. Each step costs CPU and a little latency. For web apps this is fine. At millions of packets per second it becomes exactly what Kartik saw: busy cores and a mostly idle card.

SR-IOV removes the software hop for one extra interface. The pod keeps its normal `eth0` on the cluster network for health checks, DNS and API calls, and gets a second interface, usually `net1`, that is a VF straight on the hardware.

| Option | Packet path | Typical fit | Main catch |
|---|---|---|---|
| OVN-Kubernetes (default) | veth, Open vSwitch, maybe Geneve, then NIC | Almost every normal app | CPU cost per packet limits very high throughput |
| macvlan secondary network | Kernel macvlan on the host NIC | Pods that need an IP on a physical VLAN | Still uses the host kernel stack |
| SR-IOV with netdevice | VF driver inside the pod's network namespace | High throughput, low latency apps using kernel sockets | Needs supported NICs and bare metal |
| SR-IOV with vfio-pci | VF bound to vfio-pci, used from user space | DPDK packet processing apps | App must bring its own driver and huge pages |

> **Note**
> 
> SR-IOV interfaces are secondary networks attached through Multus. The default pod network, Services and Routes keep working on eth0. Traffic on net1 does not go through OVN-Kubernetes, so normal NetworkPolicy objects do not filter it. OpenShift offers MultiNetworkPolicy for secondary networks when you need filtering there.

---

## 3. How the SR-IOV Network Operator Works

You never create VFs by hand on OpenShift. The **SR-IOV Network Operator** does it, and it splits the job into two custom resources that you write and several components that act on them.

![Flow in two rows. Top row from left to right: a yellow node policy, the SriovNetworkNodePolicy, says which NIC and how many VFs. The config daemon creates the VFs. The device plugin advertises the resource. Bottom row from left to right: a yellow SriovNetwork writes the network attachment definition. Multus and the SR-IOV CNI plugin move a VF into the pod. The pod runs in black with eth0 plus net1.](../images/openshift-sr-iov/1796028186446-866932001.png)

*Policy creates the VFs, the network describes how pods use them.*

- **SriovNetworkNodePolicy:** selects nodes and NICs, sets the number of VFs, the MTU and the driver type, and names a resource such as `upfnics`.
- **sriov-network-config-daemon:** a DaemonSet on SR-IOV capable nodes that applies the policy. Changing VFs can drain the node, and some changes need a reboot.
- **Device plugin:** reports the free VFs to the kubelet as an extended resource, `openshift.io/upfnics`, so the scheduler can count them like CPU.
- **SriovNetwork:** describes the VLAN, IP address management and security flags, and generates a NetworkAttachmentDefinition in the target namespace.
- **Network resources injector:** a webhook that adds the VF resource request to pods that ask for an SR-IOV network, so a missing request does not break scheduling.

---

## 4. Checking the Hardware and Installing the Operator

SR-IOV starts in the server, not in YAML. SR-IOV and Intel VT-d (or AMD IOMMU) must be enabled in the BIOS, and the NIC must be on the supported list for your OpenShift version. Kartik checked one worker from a debug shell. The output below is from a Dell server with an Intel E810 card; your device IDs and names will differ.

```bash
oc debug node/worker-0
chroot /host
lspci -nn | grep -i ethernet
cat /sys/class/net/ens1f0/device/sriov_totalvfs
```

*`lspci -nn` shows vendor and device IDs in brackets. `sriov_totalvfs` is the maximum number of VFs this port can create.*

```plaintext
3b:00.0 Ethernet controller [0200]: Intel Corporation Ethernet Controller E810-C for SFP [8086:1593] (rev 02)
3b:00.1 Ethernet controller [0200]: Intel Corporation Ethernet Controller E810-C for SFP [8086:1593] (rev 02)
128
```

The pair `8086:1593` is the vendor ID (Intel) and the device ID. You will put both into the policy. Next, install the operator through OperatorHub in the web console, or apply these three objects.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-sriov-network-operator
  annotations:
    workload.openshift.io/allowed: management
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: sriov-network-operators
  namespace: openshift-sriov-network-operator
spec:
  targetNamespaces:
    - openshift-sriov-network-operator
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: sriov-network-operator-subscription
  namespace: openshift-sriov-network-operator
spec:
  channel: stable
  name: sriov-network-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*The operator lives in its own namespace and is installed from the Red Hat catalog on the stable channel.*

If the default operator configuration is not already present on your release, create it. It switches on the admission webhook and the resources injector.

```yaml
apiVersion: sriovnetwork.openshift.io/v1
kind: SriovOperatorConfig
metadata:
  name: default
  namespace: openshift-sriov-network-operator
spec:
  enableInjector: true
  enableOperatorWebhook: true
  logLevel: 2
```

```bash
oc get csv -n openshift-sriov-network-operator
oc get sriovnetworknodestates -n openshift-sriov-network-operator
```

*The first command confirms the install. The second lists one state object per SR-IOV capable node, created by the operator after it inspects the hardware.*

```plaintext
NAME                                        DISPLAY                   VERSION               REPLACES   PHASE
sriov-network-operator.v4.20.0-202611041532 SR-IOV Network Operator   4.20.0-202611041532              Succeeded
NAME       SYNC STATUS   DESIRED SYNC STATE   AGE
worker-0   Succeeded     Idle                 6m
worker-1   Succeeded     Idle                 6m
```

---

## 5. Carving Virtual Functions With a Policy

This policy tells the operator to create 8 VFs on port `ens1f0` of every node labelled as SR-IOV capable, and to publish them as the resource `openshift.io/upfnics`.

```yaml
apiVersion: sriovnetwork.openshift.io/v1
kind: SriovNetworkNodePolicy
metadata:
  name: upf-e810
  namespace: openshift-sriov-network-operator
spec:
  resourceName: upfnics
  nodeSelector:
    feature.node.kubernetes.io/network-sriov.capable: "true"
  priority: 10
  mtu: 9000
  numVfs: 8
  nicSelector:
    vendor: "8086"
    deviceID: "1593"
    pfNames:
      - ens1f0
  deviceType: netdevice
```

*Every policy lives in the operator namespace, whatever namespace the pods will run in.*

- **resourceName:** the name pods request, prefixed with `openshift.io/`. Letters, numbers and underscores only.
- **nodeSelector:** which nodes get VFs. The label shown is set by Node Feature Discovery or by you.
- **numVfs:** how many VFs to create on each matching port, up to `sriov_totalvfs`.
- **nicSelector:** matches the card by vendor and device ID, and optionally by port name or PCI address.
- **deviceType:** `netdevice` gives pods a normal kernel interface. `vfio-pci` is for DPDK apps.
- **mtu:** set on the PF and its VFs. It must match what the switch port allows.

Applying the policy is not instant. The config daemon cordons and drains each node in turn, configures the VFs and uncordons it. When the sync finishes, the node advertises the VFs.

```bash
oc get node worker-0 -o jsonpath='{.status.allocatable.openshift\.io/upfnics}{"\n"}'
oc debug node/worker-0 -- chroot /host ip link show ens1f0
```

```plaintext
8
4: ens1f0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 9000 qdisc mq state UP mode DEFAULT group default qlen 1000
    link/ether b4:96:91:a2:3c:10 brd ff:ff:ff:ff:ff:ff
    vf 0     link/ether 00:00:00:00:00:00 brd ff:ff:ff:ff:ff:ff, spoof checking on, link-state auto, trust off
    vf 1     link/ether 00:00:00:00:00:00 brd ff:ff:ff:ff:ff:ff, spoof checking on, link-state auto, trust off
    vf 2     link/ether 00:00:00:00:00:00 brd ff:ff:ff:ff:ff:ff, spoof checking on, link-state auto, trust off
    ...
```

---

## 6. Giving a Pod Its Own VF

The SriovNetwork object turns the resource into something a namespace can attach to. Kartik's user plane used VLAN 120 on the switch, and the team used Whereabouts to hand out addresses from a fixed range.

```yaml
apiVersion: sriovnetwork.openshift.io/v1
kind: SriovNetwork
metadata:
  name: upf-n3
  namespace: openshift-sriov-network-operator
spec:
  resourceName: upfnics
  networkNamespace: upf
  vlan: 120
  spoofChk: "on"
  trust: "off"
  ipam: |
    {
      "type": "whereabouts",
      "range": "10.120.0.0/24"
    }
```

*The operator creates a NetworkAttachmentDefinition called upf-n3 inside the upf namespace.*

A pod asks for the network with the Multus annotation and requests one VF. With the injector enabled, the request is added for you, but writing it out makes the pod spec honest.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: upf-0
  namespace: upf
  annotations:
    k8s.v1.cni.cncf.io/networks: upf-n3
spec:
  containers:
    - name: upf
      image: registry.example.in/telco/upf:3.4.1
      resources:
        requests:
          cpu: "4"
          memory: 8Gi
          openshift.io/upfnics: "1"
        limits:
          cpu: "4"
          memory: 8Gi
          openshift.io/upfnics: "1"
```

```bash
oc exec -n upf upf-0 -- ip -br addr
oc get pod upf-0 -n upf -o jsonpath='{.metadata.annotations.k8s\.v1\.cni\.cncf\.io/network-status}'
```

*The first shows the interfaces inside the pod. The second shows what Multus attached, including the VF's PCI address.*

```plaintext
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0@if38        UP             10.131.2.27/23 fe80::858:aff:fe83:21b/64
net1             UP             10.120.0.11/24 fe80::6c1e:44ff:fe0b:927f/64
[{"name":"ovn-kubernetes","interface":"eth0","ips":["10.131.2.27"],"mac":"0a:58:0a:83:02:1b","default":true,"dns":{}},{"name":"upf/upf-n3","interface":"net1","ips":["10.120.0.11"],"mac":"6e:1e:44:0b:92:7f","dns":{},"device-info":{"type":"pci","version":"1.1.0","pci":{"pci-address":"0000:3b:01.1"}}}]
```

Notice that `net1` has no `@if` suffix. It is not a veth pair. It is the VF itself, moved into the pod's network namespace.

---

## 7. Kartik's Packet Gateway, Fixed Properly

The rollout took two days, mostly waiting for node drains.

1. **BIOS check:** SR-IOV and VT-d enabled on all six workers, confirmed with `sriov_totalvfs`.
2. **Switch work:** the network team trunked VLAN 120 and raised the port MTU to 9000.
3. **Operator:** installed from OperatorHub, default config created with the injector on.
4. **Policy:** 8 VFs on `ens1f0` per worker, applied one node at a time.
5. **Network:** `upf-n3` in the `upf` namespace with Whereabouts addresses.
6. **Pods:** user plane Deployment updated with the annotation and the VF request, user traffic moved to `net1`, health checks left on `eth0`.

The next load test told the story. Each pod pushed 23 Gbps, p99 latency dropped to 45 microseconds, and the six cores that had been burning on packet forwarding went back to the application.

> 💡 **What changed**
> 
> The application code did not change at all. Kartik only changed where its packets travel. Moving the data path from a software switch onto a hardware virtual function removed the per packet CPU cost, and the cluster network stayed in place for everything else.

---

## 8. Common Myths

**✅ Pros**

- Reality: the pod keeps eth0 on the cluster network; SR-IOV only adds a second interface.
- Reality: netdevice VFs work with ordinary sockets; DPDK is optional and uses vfio-pci.
- Reality: the operator creates and tracks VFs; nobody should write to sysfs by hand.
- Reality: VFs are a fixed pool per port, so plan pod density around them.

**❌ Cons**

- Myth: a pod using SR-IOV loses Services, DNS and Routes.
- Myth: you need DPDK to benefit from SR-IOV.
- Myth: you enable SR-IOV with an echo command on each node.
- Myth: you can schedule as many SR-IOV pods as you like on a node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the BIOS settings | sriov_totalvfs is 0 and the policy never syncs | Enable SR-IOV and VT-d or IOMMU first |
| Creating the policy in the app namespace | The operator ignores it | Put policies and SriovNetworks in openshift-sriov-network-operator |
| Applying a policy at peak hours | Nodes drain and pods restart mid traffic | Treat policy changes as a maintenance window |
| MTU on the policy higher than the switch | Large packets vanish without errors in the pod | Match the MTU end to end with the network team |
| Expecting NetworkPolicy on net1 | Traffic on the VF is not filtered | Use MultiNetworkPolicy or switch level controls |

---

## 10. Interview Questions on This Topic

Telco and trading teams running OpenShift on bare metal ask these often.

| Question | What a strong answer includes |
|---|---|
| What is SR-IOV? | PCIe standard, one PF split into many VFs, hardware switching, bypasses the software switch |
| PF vs VF? | PF is the full port the host controls; VF is a lightweight PCI device handed to a pod or VM |
| How does a pod get a VF on OpenShift? | Operator, SriovNetworkNodePolicy, device plugin resource, SriovNetwork, Multus annotation |
| netdevice vs vfio-pci? | Kernel interface for normal sockets versus user space access for DPDK |
| What are the trade offs? | Bare metal and supported NICs, fixed VF pool, node drains, no NetworkPolicy on net1 |

#### A weak answer and a strong one

> SR-IOV makes networking faster by giving the pod direct hardware access.

> SR-IOV lets one physical function on a NIC expose many virtual functions, each with its own MAC and queues. On OpenShift the SR-IOV Network Operator creates them from a SriovNetworkNodePolicy, the device plugin exposes them as a resource, and a SriovNetwork plus a Multus annotation gives the pod a net1 interface while eth0 stays on OVN-Kubernetes. On our user plane it took each pod from 7 to 23 Gbps, but we had to plan for node drains and the fixed number of VFs.

The strong answer names both custom resources, keeps eth0 in the picture and ends with a real number and a real trade off.

---

## 11. Try This Today

You can learn most of this without a telecom lab, in about 30 minutes.

- **Check your own hardware:** on any Linux machine or bare metal cloud server, run `lspci -nn | grep -i ethernet` and `cat /sys/class/net/*/device/sriov_totalvfs` to see whether a port supports VFs.
- **Explore the API:** install OpenShift Local with a free Red Hat developer account, add the SR-IOV Network Operator from OperatorHub, and run `oc explain sriovnetworknodepolicy.spec`. The CRDs install even without SR-IOV hardware.
- **Validate the manifests:** save the policy, network and pod from this lesson to files and check them with `kubeconform -strict -ignore-missing-schemas`.

---

## 12. Key Takeaways

- SR-IOV splits one physical NIC port (the PF) into many virtual functions (VFs) switched in hardware.
- Pods keep eth0 on OVN-Kubernetes and get a VF as a secondary interface such as net1 through Multus.
- SriovNetworkNodePolicy creates VFs and names a resource; SriovNetwork describes VLAN, IPAM and security for a namespace.
- Policy changes drain nodes, the VF pool is fixed, and NetworkPolicy does not cover the VF interface.
- Use netdevice for kernel sockets and vfio-pci when the app brings its own user space driver.
- Next up is **DPDK**, which shows how apps bind a VF to vfio-pci and process packets in user space for even lower latency.
