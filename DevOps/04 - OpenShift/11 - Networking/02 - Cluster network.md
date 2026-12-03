# Cluster network

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-network

Tvisha was a platform engineer in the digital lending team of a private bank in Pune. The team had just built a new OpenShift cluster on VMware: 3 control plane nodes and 6 workers, ready to run the new loan origination service. Go live was 10 days away. On the first day of user acceptance testing, every loan service pod timed out while connecting to the core banking Oracle database at `10.129.40.15` on port 1521.

From a laptop on the bank's network, the same database answered in 3 milliseconds. The firewall team checked their rules twice. The DBA team saw no connection attempts at all. For two days around 4,000 test cases sat blocked while three teams blamed each other. Then Tvisha looked at one value that nobody had questioned during the install: the cluster network was the default `10.128.0.0/14`, which runs from 10.128.0.0 to 10.131.255.255. The database address sat right inside it.

The pods were never sending traffic to the database. OpenShift believed 10.129.40.15 was a pod inside the cluster and kept the packets inside. This lesson is about that range: what it is, how it is split, who manages it and how to choose it so this never happens to you.

![Map of this topic. A black header node reads Cluster network and points to six parts. The address ranges: cluster, service and machine. hostPrefix maths: one subnet per node. Inspecting it live with oc get network.config. Network operator: who builds and runs it. Overlap with your LAN: Tvisha's go live scare. Interview questions: what they really ask.](../images/openshift-cluster-network/1796025577234-875236072.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Cluster Network Is

> 💡 **In one line**
> 
> The cluster network is the private IP range that OpenShift carves up to give every pod its own address, split into one smaller subnet per node, and managed by the Cluster Network Operator through the OVN-Kubernetes network plugin.

Every pod in OpenShift gets a real IP address. Pods talk to each other directly on these addresses, with no NAT in between. Those addresses do not come from your company network. They come from a private range you pick at install time, called the **cluster network**. The default is `10.128.0.0/14`.

The cluster network is one of three ranges every OpenShift cluster has. Knowing which is which is the first step to debugging any network problem on the platform.

- **Cluster network:** addresses for pods. Default `10.128.0.0/14`. Lives only inside the cluster.
- **Service network:** virtual addresses for Services. Default `172.30.0.0/16`. These IPs are never on any interface; OVN-Kubernetes translates them to pod IPs.
- **Machine network:** the real network your nodes sit on, such as a VMware port group or an AWS VPC subnet. It must match your environment.

---

## 2. The Ranges You Choose at Install Time

All three ranges live in the `networking` section of `install-config.yaml`. This is the version Tvisha used when the cluster was rebuilt, trimmed to the parts that matter here.

```yaml
apiVersion: v1
baseDomain: bank.internal
metadata:
  name: lend-uat
networking:
  networkType: OVNKubernetes
  clusterNetwork:
    - cidr: 10.240.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
  machineNetwork:
    - cidr: 10.60.12.0/24
```

*The networking section of install-config.yaml. The installer copies these values into the cluster's Network configuration.*

- **networkType:** the network plugin. `OVNKubernetes` is the default and the only supported choice on current releases; the old OpenShift SDN plugin has been removed.
- **clusterNetwork.cidr:** the whole pod range. A /14 gives 262,144 addresses.
- **clusterNetwork.hostPrefix:** the size of the slice each node gets. 23 means every node gets a /23.
- **serviceNetwork:** exactly one range for Service ClusterIPs (one per IP family in dual stack).
- **machineNetwork:** the CIDR your node IPs come from, here a /24 on the bank's VMware network.

| Range | Default | Used for | Must not overlap with |
|---|---|---|---|
| Cluster network | 10.128.0.0/14 | Pod IPs | Machine network, service network, any network pods must reach |
| Service network | 172.30.0.0/16 | Service ClusterIPs | Cluster network, machine network, any network pods must reach |
| Machine network | 10.0.0.0/16 (set to match your hosts) | Node IPs | Cluster and service networks |
| OVN join subnet | 100.64.0.0/16 | Internal OVN routing | Anything pods or nodes must reach |
| OVN transit subnet | 100.88.0.0/16 | Links between nodes in OVN | Anything pods or nodes must reach |

---

## 3. How hostPrefix Splits the Range

OpenShift does not hand out pod IPs from one big pool. It cuts the cluster network into equal subnets, one per node, and each node assigns pod IPs only from its own slice. With `10.128.0.0/14` and `hostPrefix: 23` you get 2 to the power of 9, which is 512 node subnets, each with 512 addresses.

![How the cluster network is split. A black node at the top reads Cluster network, 10.128.0.0/14, 262,144 IPs. It points to a dashed box of three yellow node subnets in one row: worker-0 with 10.131.0.0/23, worker-1 with 10.128.2.0/23 and worker-2 with 10.131.2.0/23. Below, a white node reads New pod on worker-1 gets 10.128.2.15.](../images/openshift-cluster-network/1796025578090-109906894.png)

*Each node owns one slice of the cluster network, and every pod on that node gets an IP from its slice.*

This is why you can look at a pod IP and know which node it runs on. It also means the two numbers trade against each other: a bigger slice per node means fewer nodes.

| clusterNetwork | hostPrefix | Addresses per node | Maximum nodes |
|---|---|---|---|
| /14 | /23 | 512 | 512 |
| /14 | /24 | 256 | 1,024 |
| /16 | /23 | 512 | 128 |
| /16 | /24 | 256 | 256 |
| /12 | /23 | 512 | 2,048 |

A node runs 250 pods by default, and a few addresses in each slice are reserved for the gateway and the node's management port. A /24 therefore leaves little headroom, which is why /23 is the safe default. Count nodes you might add over three years, not just the nodes you have today.

---

## 4. Inspecting the Cluster Network on a Live Cluster

You need cluster admin rights for these commands. The outputs below come from an OpenShift 4.20 cluster with the default ranges; your names and numbers will differ.

#### The cluster wide setting

```bash
oc get network.config.openshift.io cluster -o yaml
```

*The Network config resource named cluster holds the ranges. The spec is what was asked for; the status is what is in use.*

```plaintext
apiVersion: config.openshift.io/v1
kind: Network
metadata:
  name: cluster
spec:
  clusterNetwork:
  - cidr: 10.128.0.0/14
    hostPrefix: 23
  networkType: OVNKubernetes
  serviceNetwork:
  - 172.30.0.0/16
status:
  clusterNetwork:
  - cidr: 10.128.0.0/14
    hostPrefix: 23
  clusterNetworkMTU: 1400
  networkType: OVNKubernetes
  serviceNetwork:
  - 172.30.0.0/16
```

Look at `clusterNetworkMTU: 1400`. Traffic between nodes is wrapped in a Geneve tunnel, which adds 100 bytes, so pods get the machine MTU minus 100. On a 1500 byte VMware network that is 1400. On AWS, where instances use 9001, it is 8901.

#### Which slice each node owns

```bash
oc get nodes -o custom-columns='NAME:.metadata.name,SUBNET:.metadata.annotations.k8s\.ovn\.org/node-subnets'
```

*OVN-Kubernetes records each node's slice in the k8s.ovn.org/node-subnets annotation.*

```plaintext
NAME       SUBNET
master-0   {"default":["10.128.0.0/23"]}
master-1   {"default":["10.130.0.0/23"]}
master-2   {"default":["10.129.0.0/23"]}
worker-0   {"default":["10.131.0.0/23"]}
worker-1   {"default":["10.128.2.0/23"]}
worker-2   {"default":["10.131.2.0/23"]}
```

The slices are not handed out in a neat order, and that is fine. What matters is that every node has exactly one and no two overlap.

---

## 5. Who Manages It: the Cluster Network Operator

You never configure OVN-Kubernetes by hand. The **Cluster Network Operator** (CNO) reads the Network configuration and deploys everything needed to make it real.

![Flow of the cluster network setup. First row: install-config.yaml networking section, then the Network config CR named cluster in config.openshift.io. Second row: the Cluster Network Operator, which reads and reconciles it, then ovnkube-control-plane, which hands each node a subnet. At the bottom, ovnkube-node, which wires pods on every node, shown as the final outcome.](../images/openshift-cluster-network/1796025579045-400250983.png)

*Your install-config values flow through the operator down to a pod on every node.*

```bash
oc get clusteroperator network
oc get pods -n openshift-ovn-kubernetes
```

*The network cluster operator reports health. The OVN-Kubernetes pods live in the openshift-ovn-kubernetes namespace.*

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
network   4.20.8    True        False         False      9d

NAME                                     READY   STATUS    RESTARTS   AGE
ovnkube-control-plane-7b6d9c5f4d-8tqzn   2/2     Running   0          9d
ovnkube-control-plane-7b6d9c5f4d-x2l7v   2/2     Running   0          9d
ovnkube-node-2kq8d                       8/8     Running   0          9d
ovnkube-node-5hmzw                       8/8     Running   0          9d
ovnkube-node-9fxrt                       8/8     Running   0          9d
```

There is one `ovnkube-node` pod per node, from a DaemonSet. If the network cluster operator shows `DEGRADED True`, start with `oc describe clusteroperator network` before touching anything else.

#### The ranges nobody tells you about

OVN-Kubernetes also uses a few internal ranges: a join subnet (`100.64.0.0/16`), a transit switch subnet (`100.88.0.0/16`) and a small masquerade range in `169.254.0.0/16`. Many Indian enterprises and telecom networks use the 100.64.0.0/10 shared address space for their own links. If yours does, change these ranges at install time with an extra manifest placed in the installer's `manifests` folder.

```yaml
apiVersion: operator.openshift.io/v1
kind: Network
metadata:
  name: cluster
spec:
  defaultNetwork:
    type: OVNKubernetes
    ovnKubernetesConfig:
      ipv4:
        internalJoinSubnet: 100.65.0.0/16
        internalTransitSwitchSubnet: 100.89.0.0/16
```

*cluster-network-03-config.yml. This operator level resource tunes OVN-Kubernetes itself.*

---

## 6. Changing the Range After Install

Pick the ranges as if you can never change them, because mostly you cannot. On OVN-Kubernetes, Red Hat supports one change: **expanding** the cluster network to a larger CIDR that still contains the old one, with the same hostPrefix.

```bash
oc patch Network.config.openshift.io cluster --type='merge' \
  --patch '{"spec":{"clusterNetwork":[{"cidr":"10.128.0.0/13","hostPrefix":23}],"networkType":"OVNKubernetes"}}'
```

*Grows the pod range from a /14 to a /13. Existing node slices stay where they are; new nodes can use the extra space.*

You cannot shrink the range, move it somewhere else or change hostPrefix on a running cluster. Tvisha's problem was a move, not a growth: the cluster had to leave 10.128.0.0/14 completely. Since the cluster was only a week old, rebuilding it was the clean answer.

> 💡 **Why the pods never reached the database**
> 
> Inside the cluster, OVN-Kubernetes routes every address in the cluster network to the node that owns that slice. 10.129.40.15 fell inside a slice that no pod was using, so packets were dropped inside OVN and never left the node. The firewall and the database never saw them, which is exactly what the other teams reported.

---

## 7. Tvisha's Overlap, Fixed Properly

Here is how the rebuild went, and how the team now plans every new cluster.

1. **Collect every range pods must reach:** core banking, branch VPNs, partner links, on premises DNS and the monitoring network. Tvisha got the list from the network team's IPAM tool.
2. **Check for overlaps with a script** instead of eyeballing octets.
3. **Reserve a fresh range in IPAM:** the network team marked `10.240.0.0/14` as owned by OpenShift so nobody would reuse it.
4. **Set it in install-config.yaml** along with the service network and the real machine network.
5. **Rebuild and verify:** after the install, `oc get network.config.openshift.io cluster` showed the new range and the loan service connected to Oracle in 4 milliseconds.
6. **Write it down:** the ranges went into the cluster runbook and the firewall team's notes.

```python
import ipaddress

cluster = ipaddress.ip_network("10.128.0.0/14")
others = {
    "core banking DB": "10.129.40.0/24",
    "branch VPN": "10.20.0.0/16",
    "service network": "172.30.0.0/16",
}
print(f"cluster network {cluster} runs from {cluster[0]} to {cluster[-1]}")
for name, cidr in others.items():
    net = ipaddress.ip_network(cidr)
    status = "OVERLAPS" if cluster.overlaps(net) else "ok"
    print(f"{name:16} {cidr:16} {status}")
```

*check_ranges.py uses only the Python standard library. Run it with python3 check_ranges.py.*

```plaintext
cluster network 10.128.0.0/14 runs from 10.128.0.0 to 10.131.255.255
core banking DB  10.129.40.0/24   OVERLAPS
branch VPN       10.20.0.0/16     ok
service network  172.30.0.0/16    ok
```

Two minutes with this script before the install would have saved two days of UAT. With `10.240.0.0/14` in place of the default, every line prints ok.

---

## 8. Common Myths

**✅ Pros**

- Reality: pod IPs are private to the cluster; outside systems see the node's IP because egress traffic is translated.
- Reality: the default range is only a suggestion and clashes often in large enterprise networks.
- Reality: you can only grow the cluster network later; moving it means a new cluster.
- Reality: the service network is virtual, so it still must not overlap anything pods need to reach.

**❌ Cons**

- Myth: pod IPs must be routable on the company network.
- Myth: 10.128.0.0/14 is always safe because it is the default.
- Myth: you can change the pod range any time with one oc patch.
- Myth: the service network is never used, so overlaps there do not matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Accepting default ranges without checking IPAM | Pods cannot reach real systems inside the overlapped range | Check every range pods must reach before the install |
| hostPrefix 24 on dense nodes | Nodes run out of pod IPs before reaching the 250 pod limit | Keep hostPrefix 23 unless you have a clear reason |
| A /16 cluster network for a growing cluster | Only 128 nodes fit with hostPrefix 23 | Size for three years of growth, usually a /14 |
| Ignoring the 100.64.0.0 internal ranges | Traffic to telecom or CGNAT links silently breaks | Override the join and transit subnets at install |
| Forgetting the MTU | Large packets drop when the underlay MTU is smaller than expected | Check clusterNetworkMTU matches machine MTU minus 100 |

---

## 10. Interview Questions on This Topic

Cluster networking questions come up in most OpenShift administrator and platform engineer interviews, often straight after the architecture round.

| Question | What a strong answer includes |
|---|---|
| What is the cluster network? | Private pod range, default 10.128.0.0/14, split per node by hostPrefix, managed by CNO |
| What does hostPrefix 23 mean? | Each node gets a /23 of 512 addresses; with a /14 that allows 512 nodes |
| Cluster network vs service network? | Pod IPs on interfaces vs virtual ClusterIPs translated by OVN-Kubernetes |
| Can you change the pod range later? | Only expand to a larger CIDR containing the old one, same hostPrefix |
| Why is the pod MTU 1400? | Geneve encapsulation adds 100 bytes on a 1500 byte underlay |

#### A weak answer and a strong one

> The cluster network is the network of the cluster. Pods use it to talk to each other.

> The cluster network is the private range pods get IPs from, 10.128.0.0/14 by default. The installer splits it by hostPrefix, so with 23 every node owns a /23 and OVN-Kubernetes assigns pod IPs from it. The Cluster Network Operator manages it from the Network config resource. It must not overlap anything pods need to reach. I once traced timeouts to an Oracle server at 10.129.40.15 sitting inside the default range, and we rebuilt with 10.240.0.0/14.

The strong answer explains the split, names the operator and ends with a real problem the candidate solved. Interviewers usually follow up on that example, and that is a good thing.

---

## 11. Try This Today

You can explore all of this for free in about 30 minutes.

- **Get a cluster:** install OpenShift Local with a free Red Hat developer account, run `crc setup` then `crc start`, and log in as `kubeadmin`.
- **Read the ranges:** run `oc get network.config.openshift.io cluster -o yaml` and note the cluster network, service network and MTU.
- **Find the node slice:** run the custom columns command from section 4, then `oc get pods -A -o wide | head` and check that pod IPs fall inside that slice.
- **Check your own network:** edit check_ranges.py with your home router range, office VPN and any cloud VPC you use, and see what overlaps.

---

## 12. Key Takeaways

- The cluster network is the private pod range, 10.128.0.0/14 by default, set in install-config.yaml.
- hostPrefix cuts it into one slice per node; /14 with /23 gives 512 nodes of 512 addresses each.
- The Cluster Network Operator turns the Network config into running OVN-Kubernetes pods.
- Pod MTU is the machine MTU minus 100 because of Geneve encapsulation.
- Check every range pods must reach for overlaps before the install; afterwards you can only expand.
- Next up is **Pod network**, which follows a single packet from one pod to another, on the same node and across nodes.
