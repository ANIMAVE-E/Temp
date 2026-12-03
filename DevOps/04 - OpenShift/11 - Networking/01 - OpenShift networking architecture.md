# OpenShift networking architecture

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-networking-architecture

Kian was an SRE at a lending company in Mumbai that was moving its loan apps from virtual machines to a new OpenShift cluster on VMware: three control plane nodes, three workers and about 30 pods for the first pilot. The install went smoothly in under an hour. Then the loan service pods tried to reach the core lending database at `10.130.4.25`, and every connection timed out after five seconds.

From the bastion VM sitting next to the cluster, the same database answered instantly. The firewall team found no blocked traffic. Two days and three long calls later, the pilot was a week behind and the product head was asking why a database that worked from every VM in the office did not work from a container. The answer was not in any firewall. It was in four lines of the install configuration that Kian had accepted without reading.

![Map of this topic. A black header node reads OpenShift networking architecture and points to six parts. Four address ranges: machine, pod, service and internal. The building blocks: OVN-Kubernetes, DNS and routers. Seeing it live: oc get network.config. Packet journeys: pod to pod and user to pod. Kian's overlap problem: pods could not reach the database. Interview questions: what they really ask.](../images/openshift-openshift-networking-architecture/1796025959560-349547321.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Networking Architecture Means

> 💡 **In one line**
> 
> OpenShift networking architecture is the set of address ranges, operators and data paths that give every pod its own IP, let pods find each other through services and DNS, and carry outside traffic into the cluster through routers, all managed by the Cluster Network Operator with OVN-Kubernetes as the default network plugin.

Kubernetes defines the rules: every pod gets an IP, any pod can reach any other pod without NAT, and services give a stable address in front of changing pods. It does not say how. OpenShift answers the how with a fixed, supported stack that the platform installs and upgrades for you.

Since OpenShift 4.12 new clusters use **OVN-Kubernetes** by default, and the older OpenShift SDN plugin has been removed from current releases. Everything in this lesson assumes OVN-Kubernetes, which is what you will meet on any cluster installed today.

---

## 2. The Four Address Ranges

Every OpenShift cluster carves the network into separate ranges. They must not overlap with each other, and they must not overlap with anything your pods need to reach outside the cluster.

| Range | Default | Used for | Set when |
|---|---|---|---|
| Machine network | No default, your subnet | Node IPs on the real network | Install time |
| Cluster network | 10.128.0.0/14, hostPrefix 23 | Pod IPs, a /23 slice per node | Install time |
| Service network | 172.30.0.0/16 | ClusterIP addresses of services | Install time |
| OVN internal ranges | 100.64.0.0/16 join subnet and others | Traffic inside OVN between routers | Install time, rarely changed |

The `hostPrefix` of 23 means each node gets a /23 block, which is 512 addresses for its pods. A /14 holds 512 such blocks, so the default cluster network can serve up to 512 nodes. Plan this before installing; moving a running cluster to a different range is not a simple change.

These values come from the `networking` section of `install-config.yaml`. Here is the version Kian used for the reinstall, with a cluster network the bank's IP plan had reserved for OpenShift:

```yaml
networking:
  networkType: OVNKubernetes
  machineNetwork:
    - cidr: 10.20.16.0/24
  clusterNetwork:
    - cidr: 10.200.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
```

*Only the networking part of install-config.yaml. Every CIDR here was checked against the company IP address plan first.*

---

## 3. The Building Blocks and Who Runs Them

Networking in OpenShift is not one program. It is several components, each owned by an operator that keeps it running and upgrades it with the cluster.

![Layers of OpenShift networking from top to bottom. Users outside the cluster, using a browser or mobile app, reach the Ingress Controller, HAProxy router pods, in yellow. The router sends traffic to Services, which have a stable ClusterIP from 172.30.0.0/16. Services forward to the pod network, run by OVN-Kubernetes on 10.128.0.0/14, in yellow. At the bottom, in black, are the nodes and machine network: br-ex, the network card and Geneve tunnels.](../images/openshift-openshift-networking-architecture/1796025960320-305377597.png)

*Outside traffic enters through routers, finds a service and lands on a pod, all carried over the nodes' real network.*

| Component | Namespace | Job |
|---|---|---|
| Cluster Network Operator | openshift-network-operator | Deploys and configures the network plugin from the cluster config |
| OVN-Kubernetes | openshift-ovn-kubernetes | Pod IPs, routing, services, network policy, egress features |
| Multus | openshift-multus | Attaches extra network interfaces to pods when asked |
| CoreDNS via the DNS Operator | openshift-dns | Resolves names like payments.loans.svc.cluster.local |
| Ingress Controller | openshift-ingress | HAProxy routers that serve Routes and Ingress objects |

- **No kube-proxy:** with OVN-Kubernetes, services are implemented as OVN load balancers, so you will not find kube-proxy pods on the cluster.
- **Open vSwitch on every node:** each node runs OVS with an integration bridge, `br-int`, for pod traffic and an external bridge, `br-ex`, attached to the node's network card.
- **Geneve overlay:** pod traffic between nodes is wrapped in Geneve on UDP port 6081, so the physical network only sees node to node packets.

---

## 4. Seeing It on a Real Cluster

Three commands give you the whole picture in under a minute. Run them as a user with cluster read access.

#### What ranges and plugin does this cluster use?

```bash
oc get network.config/cluster -o yaml
```

*The cluster wide network config. The output below is trimmed to the spec; yours will show your own ranges.*

```plaintext
apiVersion: config.openshift.io/v1
kind: Network
metadata:
  name: cluster
spec:
  clusterNetwork:
  - cidr: 10.128.0.0/14
    hostPrefix: 23
  externalIP:
    policy: {}
  networkType: OVNKubernetes
  serviceNetwork:
  - 172.30.0.0/16
```

#### Are the network operators healthy?

```bash
oc get clusteroperator network dns ingress
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
network   4.18.14   True        False         False      12d
dns       4.18.14   True        False         False      12d
ingress   4.18.14   True        False         False      12d
```

#### Which pod subnet did a node get?

```bash
oc get node worker-0 -o jsonpath='{.metadata.annotations.k8s\.ovn\.org/node-subnets}{"\n"}'
```

*OVN-Kubernetes records each node's /23 slice as an annotation on the node.*

```plaintext
{"default":["10.128.2.0/23"]}
```

You can also list `oc get pods -n openshift-ovn-kubernetes`. You will see one `ovnkube-node` pod per node and a small number of `ovnkube-control-plane` pods on the control plane nodes.

---

## 5. How Packets Actually Travel

#### Pod to pod on different nodes

![Pod to pod flow in two rows. Top row: pod A on worker-0 with IP 10.128.2.15 sends a packet to br-int on worker-0, where OVS finds the route, shown in yellow. The packet goes into a Geneve tunnel on UDP 6081 between the nodes, also yellow. Bottom row: br-int on worker-1 unwraps the packet and delivers it to pod B on worker-1 with IP 10.128.4.9, shown in black.](../images/openshift-openshift-networking-architecture/1796025961071-108793622.png)

*The physical network only ever sees worker-0 talking to worker-1.*

Because every node owns a known /23, OVN knows that `10.128.4.9` lives on worker-1 and tunnels the packet there. Pods on the same node never leave `br-int` at all.

#### Pod to service

When a pod calls a ClusterIP such as `172.30.48.12`, the OVN load balancer on the *sending* node rewrites the destination to one of the ready backend pod IPs, and the packet then follows the pod to pod path above.

#### User to pod

Traffic from outside reaches the router pods in `openshift-ingress` through a cloud load balancer or, on VMware and bare metal, an ingress virtual IP that points at the nodes running the routers. HAProxy matches the host name of a Route and sends the request straight to a backend pod IP.

> **Note**
> 
> The Geneve header adds 100 bytes. On a network card with an MTU of 1500, OpenShift sets the cluster network MTU to 1400, and you can see it in the status of network.config/cluster as clusterNetworkMTU. If a firewall between nodes blocks UDP 6081 or a VPN shrinks the MTU, small requests work and large responses hang, which is one of the most confusing failures you will see.

---

## 6. Kian's Problem, Solved Properly

Look again at the database address, `10.130.4.25`. The default cluster network `10.128.0.0/14` runs from `10.128.0.0` to `10.131.255.255`. The database sat inside the pod range, so OVN treated it as a pod address and tried to deliver it inside the cluster, where nothing answered. The bastion and every office VM used normal routing, which is why it worked from there.

```bash
oc exec deploy/loan-api -n loans -- curl -sS -m 5 http://10.130.4.25:5432
```

*Run from Kian's laptop: the request goes out from inside a loan-api pod. curl is used only to test the TCP path; PostgreSQL does not speak HTTP.*

```plaintext
curl: (28) Connection timed out after 5001 milliseconds
```

```bash
curl -sS -m 5 http://10.130.4.25:5432
```

*The same request run directly on the bastion VM.*

```plaintext
curl: (52) Empty reply from server
```

The timeout from the pod and the empty reply from the node told the whole story: the bastion reached PostgreSQL and closed the connection, while the pod never left the overlay.

1. **Collect every range in use:** the network team exported the company IP plan, including VPN and data centre subnets.
2. **Pick free ranges:** `10.200.0.0/14` for pods, the default `172.30.0.0/16` for services, after confirming neither was routed anywhere.
3. **Check the OVN internal ranges too:** nothing in the company used `100.64.0.0/16`, so the default join subnet could stay.
4. **Reinstall the staging cluster:** for a two day old cluster this was faster than changing ranges in place.
5. **Test from a pod:** the same curl now returned an empty reply in 4 milliseconds.
6. **Write it down:** the chosen ranges went into the IP plan so nobody would reuse them for a new office VPN.

> 💡 **What changed**
> 
> Kian did not change a single firewall rule or application setting. The fix was choosing cluster ranges that do not collide with real destinations. On OpenShift, the address plan is part of the architecture, and it is decided before the install, not after.

---

## 7. Myth vs Reality

**✅ Pros**

- Reality: OVN-Kubernetes is the default, and OpenShift SDN is gone from current releases.
- Reality: services are OVN load balancers; there is no kube-proxy with OVN-Kubernetes.
- Reality: the physical network sees only node to node Geneve traffic, not pod IPs.
- Reality: overlapping ranges break traffic silently, with no error in any log you will check first.

**❌ Cons**

- Myth: OpenShift still uses OpenShift SDN unless you choose otherwise.
- Myth: every node runs kube-proxy, just like a kubeadm cluster.
- Myth: the office routers need routes for every pod IP.
- Myth: if two ranges overlap, the installer or the cluster will warn you.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Accepting default CIDRs blindly | Pods cannot reach real hosts inside the pod range | Check every range against the company IP plan |
| Ignoring 100.64.0.0/16 | Hosts in the carrier grade NAT range become unreachable | Change the OVN join subnet at install if it is in use |
| Blocking UDP 6081 between nodes | Pods on different nodes cannot talk | Allow Geneve traffic between all nodes |
| Choosing a tiny hostPrefix | Nodes run out of pod IPs early | Keep 23 unless you have a clear reason |
| Testing only from a VM outside the cluster | The VM works, so the network looks fine | Always test from inside a pod as well |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the default network plugin in OpenShift 4? | OVN-Kubernetes, with OpenShift SDN removed from current releases |
| What are the default pod and service ranges? | 10.128.0.0/14 with hostPrefix 23, and 172.30.0.0/16 |
| How does a pod reach a pod on another node? | OVS br-int, Geneve tunnel on UDP 6081, node subnets per node |
| How are services implemented? | OVN load balancers on each node, no kube-proxy |
| Pods time out to a host a VM can reach. Why? | The host IP sits inside the cluster or join range |

#### A weak answer and a strong one

> OpenShift uses SDN to give pods IPs, and routes are used for traffic from outside.

> OpenShift 4 uses OVN-Kubernetes, managed by the Cluster Network Operator. Pods get IPs from the cluster network, 10.128.0.0/14 by default with a /23 per node, services get ClusterIPs from 172.30.0.0/16 and are implemented as OVN load balancers, and traffic between nodes travels in Geneve tunnels. Outside traffic comes in through the HAProxy Ingress Controller. I once traced pod timeouts to a database whose IP sat inside the default pod range and fixed it by choosing new ranges before reinstalling.

The strong answer names the plugin, the ranges, the data path and the entry point, then proves it with a real failure. Interviewers often follow up on the overlap story, so be ready to explain why the bastion could connect when the pod could not.

---

## 10. Try This Today

Red Hat OpenShift Local runs a single node cluster on your laptop for free with a Red Hat developer account. It needs about 10 GB of free memory, and the first start can take a while.

- **Install and start:** download OpenShift Local, then run `crc setup` and `crc start`.
- **Log in:** use the `oc login` command that `crc start` prints for the kubeadmin user.
- **Read the config:** run `oc get network.config/cluster -o yaml` and note the plugin, ranges and clusterNetworkMTU.
- **Find the components:** list pods in `openshift-ovn-kubernetes`, `openshift-dns` and `openshift-ingress`.
- **Map one pod:** start a pod, read its IP with `oc get pod -o wide` and confirm it falls inside the node's subnet annotation.

---

## 11. Key Takeaways

- OpenShift 4 networking is OVN-Kubernetes, deployed and upgraded by the Cluster Network Operator.
- Four ranges matter: machine, cluster (10.128.0.0/14), service (172.30.0.0/16) and OVN internal ranges such as 100.64.0.0/16.
- Pods talk across nodes through Geneve tunnels on UDP 6081, and services are OVN load balancers, not kube-proxy rules.
- Outside traffic enters through the HAProxy Ingress Controller in openshift-ingress.
- Plan every range against your company IP plan before installing; overlaps fail silently.
- Next up is **Cluster network**, which goes deeper into the pod address range, hostPrefix sizing and how node subnets are handed out.
