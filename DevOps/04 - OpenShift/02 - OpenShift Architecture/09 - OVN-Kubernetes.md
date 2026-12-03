# OVN-Kubernetes

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-ovn-kubernetes

Esha was a platform engineer at an online travel booking company in Gurugram. The company ran its hotel search and checkout on an OpenShift cluster in its own data centre: 3 control plane nodes and 9 workers on VMware. With the Diwali sale two weeks away, Esha added 4 new workers in a fresh rack. The nodes joined and showed `Ready`.

The next morning 28% of hotel searches timed out. Search pods on the old nodes worked perfectly. Search pods on the new nodes could not reach the Redis cache pods on the old nodes, yet they could reach Redis pods on their own node. For three hours the team restarted pods and suspected DNS. Sales estimated ₹14 lakh of lost bookings.

The cause was a firewall rule between the two racks. It had been copied from a 2021 ticket, written when the cluster still ran the old OpenShift SDN plugin. It allowed UDP port 4789 and nothing else. OVN-Kubernetes, the network plugin the cluster actually used, sends pod traffic between nodes on UDP 6081. This lesson explains how OVN-Kubernetes works.

![Map of this topic. A black header node reads OVN-Kubernetes and points to six parts. OVS, OVN and ovnkube: the three layers. On a live cluster: pods, config and annotations. Pod to pod packet: Geneve on UDP 6081. Leaving the cluster: gateways and br-ex. Policy and egress: Esha's blocked tunnel. Interview questions: what they really ask.](../images/openshift-ovn-kubernetes/1796032833225-474114662.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OVN-Kubernetes Is

> 💡 **In one line**
> 
> OVN-Kubernetes is the default network plugin of OpenShift: it gives every pod an IP address, connects pods across nodes through Geneve tunnels, and enforces Services, network policies and egress rules, all built on Open Virtual Network (OVN) and Open vSwitch (OVS).

Kubernetes itself does not move packets. A **CNI plugin** gives each pod an interface and an IP and makes every pod reachable without NAT. In OpenShift that plugin is **OVN-Kubernetes**. It became the default for new clusters in OpenShift 4.12. The older OpenShift SDN plugin was deprecated in 4.14 and removed in 4.17, so every current cluster runs OVN-Kubernetes.

|  | OVN-Kubernetes | OpenShift SDN (removed) |
|---|---|---|
| Tunnel between nodes | Geneve, UDP 6081 | VXLAN, UDP 4789 |
| Tunnel overhead | 100 bytes, so MTU 1400 on a 1500 NIC | 50 bytes, so MTU 1450 |
| How rules are built | OVN logical network turned into OpenFlow | Plugin wrote OpenFlow rules directly |
| IPv6 and dual stack | Supported | Not supported |
| IPsec between nodes | Supported | Not supported |
| Status in late 2026 | Default and only supported plugin | Removed since 4.17 |

---

## 2. The Building Blocks: OVS, OVN and ovnkube

OVN-Kubernetes is three layers stacked on each other.

- **Open vSwitch (OVS):** a virtual switch that runs on every node as a systemd service. It owns the bridges `br-int` (where pods plug in) and `br-ex` (connected to the node's real network card). OVS only follows OpenFlow rules.
- **OVN:** Open Virtual Network. You describe a logical network (switches, routers, ACLs, load balancers) in the **northbound database**. `northd` compiles it into logical flows in the **southbound database**, and `ovn-controller` turns those into OpenFlow rules in OVS.
- **ovnkube:** the Kubernetes part. It watches pods, Services, nodes and network policies through the API server and writes the matching logical objects into OVN.

![Architecture of OVN-Kubernetes in two rows. First row: the network operator reads the Network config, then ovnkube-control-plane hands out node subnets, then ovnkube-controller, one per node, watches the API, highlighted in yellow. Second row: the local northbound database holds switches and routers, then northd and the southbound database produce logical flows, then ovn-controller writes OpenFlow rules, highlighted in yellow. At the bottom, shown as the outcome, Open vSwitch, where br-int moves the real packets.](../images/openshift-ovn-kubernetes/1796032834036-696766292.png)

*Kubernetes objects become OVN objects, OVN objects become OpenFlow rules, and OVS moves the packets.*

Since OpenShift 4.14, OVN-Kubernetes uses an **interconnect** design. Each node runs its own small copy of the northbound database, `northd` and the southbound database inside its `ovnkube-node` pod, and only stores the parts of the network that node needs. A **transit switch** joins the nodes together. This is why the `ovnkube-node` pod has eight containers.

---

## 3. Looking at It on a Live Cluster

The outputs below come from an OpenShift 4.18 cluster on VMware like Esha's. Names and numbers on your cluster will differ.

#### Which plugin and which MTU?

```bash
oc get network.config cluster -o jsonpath='{.status.networkType}{"\n"}{.status.clusterNetworkMTU}{"\n"}'
```

*The cluster wide Network config reports the active plugin and the MTU pods get.*

```plaintext
OVNKubernetes
1400
```

The node NIC has an MTU of 1500. Geneve adds 100 bytes of headers, so pods get 1400.

#### Which pods run the network?

```bash
oc get pods -n openshift-ovn-kubernetes -o wide
```

```plaintext
NAME                                     READY   STATUS    RESTARTS   AGE   IP           NODE       NOMINATED NODE   READINESS GATES
ovnkube-control-plane-7b6d9c5f4d-8tqzn   2/2     Running   0          41d   10.20.4.11   master-0   <none>           <none>
ovnkube-control-plane-7b6d9c5f4d-x2l7v   2/2     Running   0          41d   10.20.4.12   master-1   <none>           <none>
ovnkube-node-2kq8d                       8/8     Running   0          41d   10.20.4.22   worker-2   <none>           <none>
ovnkube-node-7qv4m                       8/8     Running   0          1d    10.20.6.31   worker-7   <none>           <none>
```

The `ovnkube-node` pods use host networking, so their IP is the node IP.

#### Which slice and which pod address?

```bash
oc get node worker-7 -o jsonpath='{.metadata.annotations.k8s\.ovn\.org/node-subnets}{"\n"}'
oc get pod search-api-6d8f7c9b5-kx2rt -n travel -o jsonpath='{.metadata.annotations.k8s\.ovn\.org/pod-networks}{"\n"}'
```

*OVN-Kubernetes stores its decisions as annotations on nodes and pods.*

```plaintext
{"default":["10.130.4.0/23"]}
{"default":{"ip_addresses":["10.130.4.18/23"],"mac_address":"0a:58:0a:82:04:12","gateway_ips":["10.130.4.1"],"ip_address":"10.130.4.18/23","gateway_ip":"10.130.4.1","role":"primary"}}
```

Look closely at the MAC address. After the fixed `0a:58` prefix, `0a:82:04:12` is simply 10.130.4.18 written in hex. The gateway `10.130.4.1` is the node's port on the OVN cluster router.

#### What does OVN think the network looks like?

```bash
oc exec -n openshift-ovn-kubernetes ovnkube-node-7qv4m -c nbdb -- ovn-nbctl ls-list
oc exec -n openshift-ovn-kubernetes ovnkube-node-7qv4m -c nbdb -- ovn-nbctl lr-list
```

*Lists logical switches and logical routers in worker-7's local northbound database.*

```plaintext
5f1c2d7e-3a4b-4c8d-9e0f-1a2b3c4d5e6f (ext_worker-7)
8a3b4c5d-6e7f-4a1b-8c2d-3e4f5a6b7c8d (join)
c9d0e1f2-a3b4-4c5d-8e6f-7a8b9c0d1e2f (transit_switch)
e4f5a6b7-c8d9-4e0f-a1b2-c3d4e5f6a7b8 (worker-7)
1b2c3d4e-5f6a-4b7c-8d9e-0f1a2b3c4d5e (GR_worker-7)
7d8e9f0a-1b2c-4d3e-9f4a-5b6c7d8e9f0a (ovn_cluster_router)
```

- **worker-7:** the node logical switch. Every pod on this node plugs into it.
- **ovn_cluster_router:** routes between pod subnets and towards other nodes through `transit_switch`.
- **join, GR_worker-7, ext_worker-7:** the path out through the node gateway router to `br-ex`.

---

## 4. How a Packet Travels From One Pod to Another

Take the exact flow that broke for Esha: a search pod on new node worker-7 calling a Redis pod on old node worker-2.

![Pod to pod packet path in two rows. First row: pod A on worker-7 at 10.130.4.18 sends a packet. br-int on worker-7 finds which node owns the destination, highlighted in yellow. The packet gets a Geneve wrap addressed to 10.20.4.22 port 6081, highlighted in yellow. Second row: br-int on worker-2 unwraps it and checks network policy, highlighted in yellow. Pod B on worker-2 at 10.128.2.25 receives it, shown as the final outcome.](../images/openshift-ovn-kubernetes/1796032834649-287818611.png)

*Between nodes, every pod packet travels inside a Geneve packet on UDP 6081. Block that port and only same node traffic works.*

1. The pod sends from its `eth0`. The other end of that veth pair sits on `br-int` on worker-7.
2. OpenFlow rules programmed by `ovn-controller` see that `10.128.2.25` belongs to worker-2's slice `10.128.2.0/23`.
3. OVS wraps the original packet in a Geneve header and sends it from node IP `10.20.6.31` to node IP `10.20.4.22` on UDP 6081.
4. On worker-2, OVS unwraps it, applies any network policy ACLs and delivers it to the Redis pod's veth.

You can see the tunnels on any node with a debug pod. Each remote node gets one Geneve port on `br-int`.

```bash
oc debug node/worker-7 -- chroot /host ovs-vsctl show
```

```plaintext
Bridge br-int
    fail_mode: secure
    datapath_type: system
    Port ovn-5a1c3e-0
        Interface ovn-5a1c3e-0
            type: geneve
            options: {csum="true", key=flow, remote_ip="10.20.4.22"}
    Port ovn-k8s-mp0
        Interface ovn-k8s-mp0
            type: internal
    Port "3f9a2b1c4d5e6f7"
        Interface "3f9a2b1c4d5e6f7"
Bridge br-ex
    Port br-ex
        Interface br-ex
            type: internal
    Port ens192
        Interface ens192
            type: system
    Port patch-br-ex_worker-7-to-br-int
        Interface patch-br-ex_worker-7-to-br-int
            type: patch
            options: {peer=patch-br-int-to-br-ex_worker-7}
ovs_version: "3.4.2"
```

> **Note**
> 
> The tunnel port existing does not prove packets get through. OVS creates the port as soon as OVN knows about the other node. A firewall can still drop every packet.

---

## 5. Traffic Leaving the Cluster: Gateways and br-ex

When a pod calls something outside the cluster, such as a payment gateway or a database on a VM, the packet goes from the node switch through `join` to the node's gateway router `GR_worker-7`. There it is SNATed to the node IP and sent out through `br-ex`. How that last hop works depends on the gateway mode.

| Setting | Shared gateway (default) | Local gateway |
|---|---|---|
| Config value | routingViaHost: false | routingViaHost: true |
| Path out | Straight from OVN through br-ex | Through the host's own routing table first |
| Uses host routes and firewall rules | No | Yes |
| When teams pick it | Most clusters, best performance | Need custom host routes or a second NIC for egress |

```bash
oc get network.operator.openshift.io cluster -o jsonpath='{.spec.defaultNetwork.ovnKubernetesConfig}{"\n"}'
```

*The operator level Network resource holds the OVN-Kubernetes tuning knobs.*

```plaintext
{"egressIPConfig":{},"gatewayConfig":{"ipv4":{},"ipv6":{},"routingViaHost":false},"genevePort":6081,"ipsecConfig":{"mode":"Disabled"},"mtu":1400,"policyAuditConfig":{"destination":"null","maxFileSize":50,"maxLogFiles":5,"rateLimit":20,"syslogFacility":"local0"}}
```

Switching to local gateway mode is one patch, but plan it in a maintenance window.

```bash
oc patch network.operator.openshift.io cluster --type=merge \
  -p '{"spec":{"defaultNetwork":{"ovnKubernetesConfig":{"gatewayConfig":{"routingViaHost":true}}}}}'
```

---

## 6. Policies and Egress Rules

Every NetworkPolicy you write becomes OVN **ACLs** on the logical switches, enforced in OVS on every node. OVN-Kubernetes adds its own resources in the `k8s.ovn.org` API group for traffic leaving the cluster.

#### EgressFirewall: what a namespace may call outside

```yaml
apiVersion: k8s.ovn.org/v1
kind: EgressFirewall
metadata:
  name: default
spec:
  egress:
    - type: Allow
      to:
        dnsName: api.partner.example.com
    - type: Allow
      to:
        cidrSelector: 10.30.0.0/16
      ports:
        - protocol: TCP
          port: 5432
    - type: Deny
      to:
        cidrSelector: 0.0.0.0/0
```

*Apply it with oc apply -n checkout -f egressfirewall.yaml. There is one per namespace and it must be named default. Rules are checked top to bottom.*

#### EgressIP: a fixed source IP for a namespace

```yaml
apiVersion: k8s.ovn.org/v1
kind: EgressIP
metadata:
  name: checkout-egress
spec:
  egressIPs:
    - 10.20.6.200
  namespaceSelector:
    matchLabels:
      kubernetes.io/metadata.name: checkout
```

*Traffic from the checkout namespace leaves with source 10.20.6.200, so a partner can whitelist one IP.*

```bash
oc label node worker-7 k8s.ovn.org/egress-assignable=""
```

*EgressIPs are only placed on nodes carrying this label.*

To see which policy dropped a packet, turn on ACL audit logging for a namespace with an annotation. Denied flows then appear in `/var/log/ovn/acl-audit-log.log` on the node.

```bash
oc annotate namespace checkout k8s.ovn.org/acl-logging='{"deny":"alert","allow":"notice"}'
```

---

## 7. Esha's Outage, Fixed Properly

With the packet path in mind, the diagnosis takes about ten minutes.

1. **Spot the pattern:** same node works, cross node fails, and only for the 4 new workers. That points at the tunnel, not DNS or Redis.
2. **Check the plugin is healthy:** `oc get co network` shows Available, and all `ovnkube-node` pods are 8/8.
3. **Check the tunnels exist:** `ovs-vsctl show` on worker-7 lists a Geneve port to 10.20.4.22.
4. **Watch the wire on the receiving node:** run tcpdump on worker-2 for UDP 6081 while a pod on worker-7 calls Redis.
5. **Fix the firewall:** allow UDP 6081 both ways between all node subnets, then repeat the capture.
6. **Prevent it:** add the OpenShift node port list (including UDP 6081) to the rack onboarding checklist.

```bash
oc debug node/worker-2 -- timeout 20 tcpdump -i ens192 -nn udp port 6081 -c 3
```

*The debug pod shares the host network, so tcpdump sees the node's real NIC.*

Before the fix the capture ended with `0 packets captured`. After the firewall team allowed UDP 6081, the same command showed this:

```plaintext
listening on ens192, link-type EN10MB (Ethernet), snapshot length 262144 bytes
11:42:07.512933 IP 10.20.6.31.54121 > 10.20.4.22.6081: Geneve, Flags [C], vni 0x3, proto TEB (0x6558), options [8 bytes]: IP 10.130.4.18.41230 > 10.128.2.25.6379: Flags [S], seq 2918377412, win 64860, options [mss 1360,sackOK,TS val 3311 ecr 0,nop,wscale 7], length 0
11:42:07.513402 IP 10.20.4.22.60233 > 10.20.6.31.6081: Geneve, Flags [C], vni 0x3, proto TEB (0x6558), options [8 bytes]: IP 10.128.2.25.6379 > 10.130.4.18.41230: Flags [S.], seq 1180044210, ack 2918377413, win 64308, options [mss 1360,sackOK,TS val 9921 ecr 3311,nop,wscale 7], length 0
11:42:07.513911 IP 10.20.6.31.54121 > 10.20.4.22.6081: Geneve, Flags [C], vni 0x3, proto TEB (0x6558), options [8 bytes]: IP 10.130.4.18.41230 > 10.128.2.25.6379: Flags [.], ack 1, win 507, options [nop,nop,TS val 3312 ecr 9921], length 0
3 packets captured
3 packets received by filter
0 packets dropped by kernel
```

The outer header is node to node on port 6081. The inner header is the search pod opening a TCP connection to Redis on 6379, with an MSS of 1360 (1400 minus 40 bytes of headers).

> 💡 **What changed**
> 
> Nothing on the cluster. The fix was one firewall rule. What changed was Esha knowing that OVN-Kubernetes carries every cross node pod packet inside Geneve on UDP 6081, so a same node yes and cross node no pattern means: check the tunnel port first.

---

## 8. Common Myths

**✅ Pros**

- Reality: OVN-Kubernetes is the only supported plugin, so every OpenShift engineer meets it.
- Reality: OVN-Kubernetes uses UDP 6081 for Geneve. Old VXLAN rules on 4789 are not enough.
- Reality: the operator owns the config. You change it through the Network resources, never by editing OVS by hand.
- Reality: Ready nodes with a tunnel port can still drop every cross node packet if the underlay blocks it.

**❌ Cons**

- Myth: networking is the network team's job, so platform engineers can ignore the plugin.
- Myth: the firewall rules from the OpenShift SDN days still work after the move to OVN.
- Myth: you can fix a flow quickly with ovs-ofctl and it will stay fixed.
- Myth: if oc get nodes shows Ready, the pod network between nodes must be fine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Opening only UDP 4789 between nodes | Cross node pod traffic silently drops | Allow UDP 6081 between all node subnets |
| Setting pod MTU equal to the NIC MTU | Large responses hang while small requests work | Leave 100 bytes for Geneve, for example 1400 on 1500 |
| Editing OVS flows by hand | ovn-controller overwrites them within seconds | Change Kubernetes objects and let OVN reconcile |
| Using 100.64.0.0/16 on the company network | Clashes with the OVN join subnet | Move internalJoinSubnet at install time |
| Debugging policy drops by guessing | Hours lost on the wrong NetworkPolicy | Turn on ACL audit logging for the namespace |

---

## 10. Interview Questions on This Topic

OpenShift networking rounds almost always start here.

| Question | What a strong answer includes |
|---|---|
| What is OVN-Kubernetes? | Default and only CNI plugin, built on OVN and OVS, pod IPs, Services, policies |
| How do pods on two nodes talk? | br-int, OpenFlow lookup, Geneve tunnel on UDP 6081 between node IPs |
| Why is the pod MTU 1400? | Geneve adds 100 bytes on a 1500 byte NIC |
| Shared vs local gateway mode? | OVN sends egress straight out br-ex vs through the host routing table |
| How do you give a namespace a fixed source IP? | EgressIP with egress-assignable nodes |

#### A weak answer and a strong one

> OVN-Kubernetes is the networking in OpenShift. It connects the pods using OVS.

> OVN-Kubernetes is the default and now only network plugin in OpenShift. ovnkube watches the API and writes logical switches, routers and ACLs into OVN, and ovn-controller turns them into OpenFlow rules in Open vSwitch on each node. Pods on different nodes talk through Geneve tunnels on UDP 6081, which is why the pod MTU is 100 bytes below the NIC. I once traced cross node timeouts on new workers to a firewall that only allowed the old VXLAN port 4789.

The strong answer names the layers, the packet path and a real incident.

---

## 11. Try This Today

Explore OVN-Kubernetes on a free cluster in about 30 minutes.

- **Get a cluster:** use the free Red Hat Developer Sandbox, or OpenShift Local (CRC) on a laptop with 16 GB of RAM or more. The Sandbox gives you a project, not cluster admin.
- **On the Sandbox:** run `oc get pod -o jsonpath='{.items[0].metadata.annotations.k8s\.ovn\.org/pod-networks}'` on a pod you deploy, and decode its MAC address back into the pod IP.
- **On OpenShift Local:** log in as kubeadmin and run `oc get pods -n openshift-ovn-kubernetes`, `ovn-nbctl ls-list` in the nbdb container and `ovs-vsctl show` from `oc debug node`.
- **Then:** write an EgressFirewall that allows one external host and denies the rest, and confirm with `curl` from a pod that only the allowed host answers.

---

## 12. Key Takeaways

- OVN-Kubernetes is the default and only supported network plugin in OpenShift; OpenShift SDN was removed in 4.17.
- ovnkube writes logical networks into OVN, ovn-controller turns them into OpenFlow, and Open vSwitch moves the packets.
- Cross node pod traffic rides Geneve tunnels on UDP 6081, which costs 100 bytes of MTU.
- Egress leaves through the node gateway router and br-ex; EgressFirewall and EgressIP control where and how it goes.
- Same node works but cross node fails means: check the Geneve port in the underlay first.
- Next up is **Operators**, which explains how OpenShift uses controllers like the Cluster Network Operator to install, configure and heal every part of the platform.
