# Node network

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-network

Ruhi ran the OpenShift platform at a logistics company in Ahmedabad. The cluster lived on 6 bare metal workers and 3 control plane servers in the company's own data centre, and it powered the tracking API used by about 1,200 delivery drivers. Every server had two 10 GbE ports, but only the first one was cabled into anything useful. Everything went over it: API calls, pod traffic between nodes, application traffic and storage.

For three weeks, something odd happened around 1 AM. The nightly job that copied about 2 TB of PostgreSQL backups to an NFS server started, and a few minutes later one or two workers flipped to `NotReady`. One night worker-3 stayed `NotReady` long enough for its 48 pods to be evicted and rescheduled. Drivers on the night shift saw the app spin for six minutes while deliveries piled up.

The monitoring graphs told the story once Ruhi looked at the node network instead of the pods. The first port on each worker hit 9.8 Gbps during the backup. Kubelet heartbeats to the API server were stuck in the same queue as 2 TB of backup files. The fix was not a bigger server. It was understanding the network under the nodes and giving each kind of traffic its own lane.

![Map of this topic. A black header node reads Node network and points to six parts. The machine network: real IPs under the cluster. Inside a node: br-ex, br-int and mp0. Traffic it carries: control, pods and storage. Ports to allow: API, kubelet and Geneve. NMState and VLANs: Ruhi's 1 AM backups. Interview questions: what they really ask.](../images/openshift-node-network/1796026098691-601042107.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Node Network Is

> 💡 **In one line**
> 
> The node network is the real physical or virtual network your OpenShift nodes are plugged into, called the machine network, which carries every byte the cluster sends: control plane traffic, Geneve tunnels for pods, traffic to and from users, and storage.

The last two topics were about virtual networks: the cluster network plan and the pod network built from it. Those exist only inside OpenShift. The node network is the one your network team owns. It has switches, VLANs, firewalls and cables, and every pod packet that leaves a node rides on it.

- **Control traffic:** kubelets talking to the API server on 6443, etcd between control plane nodes, the machine config server on 22623.
- **Pod traffic between nodes:** Geneve tunnels on UDP 6081, which you met in the pod network topic.
- **North south traffic:** users reaching the ingress routers, and pods reaching outside systems. Pod traffic leaving the cluster is translated to the node IP by default.
- **Storage and backups:** NFS, iSCSI or Ceph traffic from the node to storage systems.

---

## 2. Node IPs and the Machine Network

You set the machine network in `install-config.yaml` under `networking.machineNetwork`. It must match the subnet your nodes really live on. On Ruhi's cluster that was `10.40.8.0/24`. The outputs below come from that OpenShift 4.20 cluster; your names and numbers will differ.

```bash
oc get nodes -o wide
```

*The INTERNAL-IP column shows each node's IP on the machine network.*

```plaintext
NAME       STATUS   ROLES                  AGE    VERSION   INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                                                KERNEL-VERSION                 CONTAINER-RUNTIME
master-0   Ready    control-plane,master   212d   v1.33.5   10.40.8.11    <none>        Red Hat Enterprise Linux CoreOS 9.6.20251015-0 (Plow)   5.14.0-570.52.1.el9_6.x86_64   cri-o://1.33.5
worker-3   Ready    worker                 212d   v1.33.5   10.40.8.23    <none>        Red Hat Enterprise Linux CoreOS 9.6.20251015-0 (Plow)   5.14.0-570.52.1.el9_6.x86_64   cri-o://1.33.5
```

On bare metal and vSphere, each node picks its IP at boot from the interface on the machine network. Node IPs end up inside certificates, etcd membership and load balancer pools, so treat them as permanent. Changing the IP of a running node is not something you do casually; replacing the node is usually cleaner.

---

## 3. Inside a Node: br-ex, br-int and Friends

OVN-Kubernetes rewires the node's networking at install time. Look at worker-3 from a debug pod.

```bash
oc debug node/worker-3 -- chroot /host ip -br addr
```

*oc debug starts a privileged pod on the node; chroot /host runs the command in the node's own file system.*

```plaintext
lo               UNKNOWN        127.0.0.1/8 ::1/128
eno1             UP
eno2             UP
ovs-system       DOWN
br-ex            UNKNOWN        10.40.8.23/24 169.254.0.2/17 fe80::3eec:efff:fe41:9a10/64
br-int           DOWN
genev_sys_6081   UNKNOWN        fe80::c4d1:7bff:fe2a:51e3/64
ovn-k8s-mp0      UNKNOWN        10.131.4.2/23 fe80::8c2f:4aff:fe9b:12c7/64
```

![Path from pods to the physical network inside one node, top to bottom. Pods on worker-3 with eth0 on the pod network. Then br-int, the OVS bridge for pod traffic, in yellow. Then br-ex with the node IP 10.40.8.23, in yellow. Then eno1, the physical NIC, which has no IP itself. At the bottom, the top of rack switch, which is the machine network.](../images/openshift-node-network/1796026099474-659513773.png)

*On an OVN-Kubernetes node the IP moves from the physical NIC to the br-ex bridge.*

| Interface | What it is | What to notice |
|---|---|---|
| eno1 | Physical NIC on the machine network | No IP of its own; it is a port inside br-ex |
| br-ex | OVS bridge to the outside world | Holds the node IP and a 169.254 masquerade address |
| br-int | OVS integration bridge for pods | Shows DOWN in ip output; that is normal for OVS |
| genev_sys_6081 | Geneve tunnel endpoint | Carries pod traffic to other nodes on UDP 6081 |
| ovn-k8s-mp0 | Management port into the pod network | Gets the .2 address of the node's pod subnet |
| eno2 | Second NIC | Unused here, which is the waste Ruhi fixed |

The key change from a plain Linux server is that the node IP lives on `br-ex`, not on `eno1`. Anyone who runs `nmcli` on the node and edits eno1 by hand can cut the node off the cluster.

---

## 4. Ports the Node Network Must Allow

Firewalls between racks, VLANs or cloud security groups must let these through between nodes. This list is the one Ruhi's network team now keeps on every rack build checklist.

| Port | Protocol | Used for | Between |
|---|---|---|---|
| 6443 | TCP | Kubernetes API server | All nodes and the API load balancer to control plane |
| 22623 | TCP | Machine config server | New nodes to control plane during boot |
| 2379 to 2380 | TCP | etcd server and peer traffic | Control plane nodes only |
| 10250 | TCP | Kubelet API (logs, exec, metrics) | Control plane to all nodes |
| 6081 | UDP | Geneve tunnel for the pod network | All nodes to all nodes |
| 9000 to 9999 | TCP and UDP | Host level services such as node exporter on 9100 | All nodes to all nodes |
| 30000 to 32767 | TCP and UDP | NodePort Services | All nodes, and clients if used |
| 500 and 4500 | UDP | IPsec, only if encryption is enabled | All nodes to all nodes |
| 80 and 443 | TCP | Ingress routers | Load balancer to router nodes |

> **Note**
> 
> A node network can look healthy for SSH and the API while one missing UDP rule quietly breaks pod traffic. Test UDP ports as well as TCP whenever a new rack or subnet joins the cluster.

---

## 5. One NIC, a Bond or Separate Lanes

How much traffic shares one link is a design choice you make before production, not after the first outage.

| Design | How it works | Good for | Watch out for |
|---|---|---|---|
| Single NIC | All traffic on one port through br-ex | Labs and small clusters | Backups or big batch jobs starve control traffic |
| Bonded primary | Two ports as one link under br-ex, set at install | Surviving a cable or switch failure | Bond mode must match the switch configuration |
| Separate storage VLAN | Second NIC or VLAN just for storage | Heavy NFS, iSCSI or backup traffic | Routes must send storage traffic to the right interface |
| Secondary networks for pods | Multus attaches extra networks to selected pods | Apps that must sit on a specific VLAN | Needs NetworkAttachmentDefinitions and planning |

The primary interface that becomes br-ex, including any bond under it, is best configured at install time through the installer's network configuration. Changing it on a live node is possible in limited cases but risky. Extra interfaces, VLANs and bonds that are not the primary one are a different story, and that is where NMState comes in.

---

## 6. Configuring Node Networking with NMState

The **Kubernetes NMState Operator**, installed from OperatorHub, lets you describe node network settings as Kubernetes objects. After installing the operator, you create one NMState instance to switch it on.

```yaml
apiVersion: nmstate.io/v1
kind: NMState
metadata:
  name: nmstate
```

*The NMState instance must be named nmstate. It starts the handler pods on every node.*

Then you write a **NodeNetworkConfigurationPolicy** (NNCP). This is the one Ruhi applied to every worker.

```yaml
apiVersion: nmstate.io/v1
kind: NodeNetworkConfigurationPolicy
metadata:
  name: storage-vlan-120
spec:
  nodeSelector:
    node-role.kubernetes.io/worker: ""
  maxUnavailable: 1
  desiredState:
    interfaces:
      - name: eno2
        type: ethernet
        state: up
        ipv4:
          enabled: false
        ipv6:
          enabled: false
      - name: eno2.120
        type: vlan
        state: up
        vlan:
          base-iface: eno2
          id: 120
        ipv4:
          enabled: true
          dhcp: true
        ipv6:
          enabled: false
```

*storage-vlan-120.yaml brings eno2 up and adds a VLAN 120 interface that gets its IP from DHCP.*

- **nodeSelector:** applies the policy only to workers.
- **maxUnavailable: 1:** changes one node at a time, so a mistake cannot hit every worker at once.
- **desiredState:** the end state in nmstate format. The handler works out the steps.
- **vlan.base-iface and id:** VLAN 120 tagged on top of eno2, matching the switch port configuration.

```bash
oc apply -f storage-vlan-120.yaml
oc get nncp
oc get nnce
```

*NNCP is the policy. NNCE (enactment) shows the result on each node.*

```plaintext
nodenetworkconfigurationpolicy.nmstate.io/storage-vlan-120 created

NAME               STATUS      REASON
storage-vlan-120   Available   SuccessfullyConfigured

NAME                        STATUS      STATUS AGE   REASON
worker-0.storage-vlan-120   Available   6m           SuccessfullyConfigured
worker-1.storage-vlan-120   Available   5m           SuccessfullyConfigured
worker-3.storage-vlan-120   Available   3m           SuccessfullyConfigured
```

> 💡 **The safety net**
> 
> After applying a change, the NMState handler checks that the node can still reach its default gateway and the API server. If it cannot, the handler rolls the change back on its own. That is why NMState is much safer than running nmcli by hand on twelve nodes at 1 AM.

---

## 7. Ruhi's 1 AM Problem, Fixed Properly

![Before and after diagram. First row: Before, everything on eno1, shown in grey, leads to NNCP applied, VLAN 120 on eno2, in yellow. Second row, side by side: eno1 via br-ex carries API, kubelet, Geneve and app traffic, and eno2.120 carries NFS backups only. At the bottom, the final outcome: every node stays Ready.](../images/openshift-node-network/1796026100232-596645434.png)

*Separating storage from everything else gave control traffic its own lane again.*

1. **Prove the cause:** node exporter graphs showed eno1 at 9.8 Gbps from 1:02 AM, and the kubelet logs showed failed lease updates at the same minute.
2. **Agree the design:** the network team trunked VLAN 120 to every eno2 port and added DHCP reservations in 10.40.120.0/24, next to the NFS server at 10.40.120.50.
3. **Install NMState:** the Kubernetes NMState Operator from OperatorHub, then the nmstate instance.
4. **Apply the NNCP:** one worker at a time, watching `oc get nnce`.
5. **Check the route:** confirm the node now reaches the NFS server through the new interface.
6. **Watch the next run:** at 1 AM eno1 stayed around 1.2 Gbps, eno2 carried the backup, and not a single node went NotReady.

```bash
oc debug node/worker-3 -- chroot /host ip route get 10.40.120.50
```

*Asks the kernel which interface it would use to reach the NFS server.*

```plaintext
10.40.120.50 dev eno2.120 src 10.40.120.23 uid 0
    cache
```

The backup job itself did not change at all. Because the NFS server sat on the directly connected 10.40.120.0/24 subnet, the kernel sent the traffic over eno2.120 on its own.

---

## 8. Common Myths

**✅ Pros**

- Reality: on OVN-Kubernetes nodes the IP lives on br-ex, and eno1 is just a port in that bridge.
- Reality: pod traffic between nodes also rides the node network, so its capacity and firewalls matter.
- Reality: node network changes belong in NNCP or install config, where they are declarative and repeatable.
- Reality: a single busy link can make healthy nodes look dead by delaying heartbeats.

**❌ Cons**

- Myth: the node IP is on the physical NIC, as on any Linux server.
- Myth: the node network only matters for SSH and the API.
- Myth: running nmcli on each node is the normal way to add a VLAN.
- Myth: a NotReady node always means the node itself has crashed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing eno1 with nmcli on a live node | The node drops off the network or drifts from the others | Use NNCP, or set the primary interface at install |
| machineNetwork that does not match the real subnet | Install fails or nodes pick the wrong IP | Copy the subnet from the real network design |
| Allowing only TCP between racks | Geneve on UDP 6081 is blocked and pods break across nodes | Use the full port table, TCP and UDP |
| All traffic on one link | Backups starve kubelet heartbeats and nodes go NotReady | Move storage to its own NIC or VLAN |
| Applying an NNCP to all nodes at once | A typo hits every node together | Set maxUnavailable and test on one node first |

---

## 10. Interview Questions on This Topic

Bare metal and on premises OpenShift roles ask these often, because node networking is where most of their outages start.

| Question | What a strong answer includes |
|---|---|
| What is br-ex? | OVS bridge that holds the node IP and connects the node and its pods to the outside |
| Which ports must be open between nodes? | 6443, 22623, 10250, UDP 6081, 9000 to 9999, NodePorts, etcd on control plane |
| How do you add a VLAN to workers? | Kubernetes NMState Operator, an NNCP with nodeSelector, check NNCE status |
| Why might nodes go NotReady at night? | Link saturation delays kubelet lease updates; check interface graphs |
| Can you change a node IP later? | Not casually; IPs are in certs and etcd, so replace the node instead |

#### A weak answer and a strong one

> The node network is the network the nodes use. You configure it with nmcli.

> The node network is the machine network the servers are plugged into. With OVN-Kubernetes the node IP moves onto br-ex, pods hang off br-int, and pod traffic between nodes rides it as Geneve on UDP 6081. Extra VLANs and bonds go in through NMState NNCPs, while the primary interface is set at install. I once fixed workers going NotReady during nightly backups by moving NFS to a VLAN on the second NIC with an NNCP.

The strong answer names the bridges, the ports and the tool, and closes with a fix the interviewer can dig into.

---

## 11. Try This Today

You can explore a real node's network for free on OpenShift Local in about 20 minutes.

- **Start a cluster:** `crc setup` then `crc start`, and log in as kubeadmin.
- **Find the node:** run `oc get nodes -o wide` and note the INTERNAL-IP.
- **Look inside:** `oc debug node/NODE_NAME -- chroot /host ip -br addr` and find br-ex, br-int, genev_sys_6081 and ovn-k8s-mp0.
- **Check the bridges:** `oc debug node/NODE_NAME -- chroot /host ovs-vsctl show` and see which ports sit inside br-ex.
- **Read the routes:** `oc debug node/NODE_NAME -- chroot /host ip route` and explain which line sends pod network traffic to ovn-k8s-mp0.

---

## 12. Key Takeaways

- The node network, or machine network, is the real network under the cluster and carries control, pod, user and storage traffic.
- On OVN-Kubernetes nodes the node IP lives on br-ex; pods connect through br-int and other nodes through genev_sys_6081.
- Firewalls must allow the full OpenShift port list, including UDP 6081 and 9000 to 9999 between all nodes.
- Set the primary interface and its bond at install; add VLANs and extra interfaces with NMState NNCPs.
- Giving heavy storage traffic its own lane keeps kubelet heartbeats and nodes healthy.
- Next up is **Services**, which gives a changing set of pods one stable name and IP that the rest of the cluster can rely on.
