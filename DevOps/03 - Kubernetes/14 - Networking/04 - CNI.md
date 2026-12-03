# CNI

*Kubernetes › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cni

Aadhya was the only DevOps engineer at a logistics startup in Gurugram. Their apps ran on Amazon EKS with 12 `t3.medium` nodes spread over three small subnets that someone had created two years earlier. On the evening of a big festive sale, the batch team scaled the route planning jobs from 80 Pods to 300. The cluster autoscaler added nodes as expected, the dashboards showed plenty of CPU, and yet 64 Pods sat in `ContainerCreating` for 40 minutes.

Every stuck Pod had the same event: `failed to assign an IP address to container`. Drivers in five cities waited for routes, and the support team logged 900 complaints that night. Aadhya knew Kubernetes scheduling well, but this was not a scheduling problem. The nodes had room. The network had run out of addresses. To fix it properly, Aadhya first had to understand who actually gives a Pod its IP, and that is the job of CNI.

![Map of this topic. A black header node reads CNI and points to six parts. The network model, one IP per Pod with no NAT. How a Pod gets an IP, through the kubelet, the runtime and the plugin. Files on the node, under /etc/cni and /opt/cni. Choosing a plugin, Calico, Cilium and cloud CNIs. Aadhya at work, Pods stuck without IPs. And interview questions, what they really ask.](../images/kubernetes-cni/1796028931333-60267339.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CNI Is

> 💡 **In one line**
> 
> CNI, the Container Network Interface, is a CNCF specification that says how a container runtime calls a network plugin to add a container to a network and remove it again, and in Kubernetes that plugin is what gives every Pod its IP address and routes.

Kubernetes itself does not wire up Pod networking. The kubelet asks the container runtime (containerd or CRI-O) to start a Pod sandbox, and the runtime calls whichever **CNI plugin** is installed on the node. The plugin creates the network interface, assigns an IP, and sets up routes. Swap the plugin and you change how the whole cluster network works, without changing Kubernetes.

CNI has two parts. The **specification** defines the contract: a plugin is an executable that receives JSON config on stdin and a few environment variables, and prints a JSON result. The **plugins** are the programs that do the work, such as Calico, Cilium, Flannel or the AWS VPC CNI.

---

## 2. The Network Model Every Plugin Must Deliver

Kubernetes sets the rules, and every CNI plugin must make them true:

- **One IP per Pod:** every Pod gets its own unique IP address, shared by all containers in that Pod.
- **Pod to Pod without NAT:** any Pod can reach any other Pod on any node using that Pod's real IP.
- **Node to Pod:** agents on a node, such as the kubelet, can reach every Pod on that node.

Services and kube-proxy sit on top of this. They assume the Pod network already works. When a CNI plugin is missing or broken, Services, DNS and everything above them fail too.

---

## 3. How a Pod Gets Its Network

![How a Pod gets its network, in two rows. Top row: the kubelet sees a Pod scheduled to its node, containerd creates a network namespace for the Pod sandbox, and the CNI plugin, highlighted in yellow, is called with the ADD command. Bottom row: IPAM, also yellow, picks the address 10.244.1.17, the plugin creates a veth pair and routes so the Pod has eth0, and the Pod runs with its IP reported to the API server, shown in black.](../images/kubernetes-cni/1796028932938-193650604.png)

*The kubelet never touches the network directly. The runtime calls the plugin, and the plugin does the wiring.*

1. The scheduler places a Pod on a node, and the kubelet there asks the runtime to create the Pod sandbox.
2. The runtime creates a new network namespace for the Pod.
3. The runtime runs the plugin binary from `/opt/cni/bin` with `CNI_COMMAND=ADD`, the namespace path in `CNI_NETNS`, the interface name in `CNI_IFNAME` and the config from `/etc/cni/net.d` on stdin.
4. The plugin's IPAM part picks a free IP, usually from the node's Pod CIDR, creates a veth pair with one end as `eth0` inside the Pod, and adds routes.
5. The plugin prints the result, the runtime reports the IP, and the kubelet writes it into the Pod status.

When the Pod is deleted, the runtime calls the plugin with `DEL` and the IP goes back to the pool. The spec also defines `CHECK` and `VERSION`, and the 1.1 spec adds `STATUS` and `GC` for health and cleanup.

---

## 4. Looking at CNI on a Node

Two folders matter on every node. These outputs are from a kubeadm worker running Flannel on Ubuntu 24.04; your file names depend on the plugin.

```bash
ls /etc/cni/net.d/
ls /opt/cni/bin/
```

*`/etc/cni/net.d` holds the config. `/opt/cni/bin` holds the plugin executables.*

```plaintext
10-flannel.conflist
bandwidth  bridge  dhcp  dummy  firewall  flannel  host-device  host-local  ipvlan  loopback  macvlan  portmap  ptp  sbr  static  tap  tuning  vlan  vrf
```

The runtime reads the config file that sorts first by name. A `.conflist` chains plugins: here `flannel` sets up the Pod interface and `portmap` handles `hostPort` mappings.

```json
{
  "name": "cbr0",
  "cniVersion": "0.3.1",
  "plugins": [
    {
      "type": "flannel",
      "delegate": {
        "hairpinMode": true,
        "isDefaultGateway": true
      }
    },
    {
      "type": "portmap",
      "capabilities": {
        "portMappings": true
      }
    }
  ]
}
```

*The `type` field is the name of a binary in /opt/cni/bin.*

Each node also owns a slice of the cluster Pod range, and Pod IPs come from that slice.

```bash
kubectl get nodes -o custom-columns=NAME:.metadata.name,PODCIDR:.spec.podCIDR
```

```plaintext
NAME       PODCIDR
cp-1       10.244.0.0/24
worker-1   10.244.1.0/24
worker-2   10.244.2.0/24
```

> **Note**
> 
> Not every plugin uses spec.podCIDR. Calico and Cilium can manage their own IP pools, and the AWS VPC CNI hands out real VPC addresses. Always check which IPAM your plugin uses before planning address ranges.

---

## 5. A Fresh Cluster Without a CNI

On a new kubeadm cluster, nodes stay `NotReady` until a plugin is installed. This is the most common first CNI error people meet.

```bash
sudo kubeadm init --pod-network-cidr=10.244.0.0/16
kubectl get nodes
kubectl describe node cp-1 | grep NetworkReady
```

*`--pod-network-cidr` must match the range the plugin expects. Flannel defaults to 10.244.0.0/16.*

```plaintext
NAME   STATUS     ROLES           AGE   VERSION
cp-1   NotReady   control-plane   2m    v1.34.2
  Ready            False   Sun, 29 Nov 2026 10:02:11 +0530   Sun, 29 Nov 2026 10:00:05 +0530   KubeletNotReady              container runtime network not ready: NetworkReady=false reason:NetworkPluginNotReady message:Network plugin returns error: cni plugin not initialized
```

CoreDNS Pods also stay `Pending` at this point. Installing the plugin as a DaemonSet fixes both, because it drops a binary and a config file on every node.

```bash
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml
kubectl get nodes
```

```plaintext
NAME   STATUS   ROLES           AGE   VERSION
cp-1   Ready    control-plane   4m    v1.34.2
```

---

## 6. Overlay, Routed and Cloud Native Networking

Inside a node, the plugin connects Pods with veth pairs. Between nodes it has three broad choices.

![Pod to Pod traffic across nodes, in two rows. Top row: Pod A on node 1 with IP 10.244.1.17 sends a packet, node 1 routing finds the target node, and the overlay or routed step, highlighted in yellow, either wraps the packet in VXLAN or sends it on a direct route. Bottom row: node 2 routing unwraps it and hands it to the right veth, and Pod B on node 2 with IP 10.244.2.9 receives the packet, shown in black.](../images/kubernetes-cni/1796028934529-861001477.png)

*The Pod IPs never change on the way. Only the path between nodes differs by plugin.*

| Approach | How it works | Examples | Trade off |
|---|---|---|---|
| Overlay | Wraps Pod packets in VXLAN or Geneve between nodes | Flannel VXLAN, Calico VXLAN, OVN-Kubernetes | Works on any network, small overhead per packet |
| Routed | Nodes share routes, often with BGP, no wrapping | Calico BGP, Cilium native routing | Fast, but the network must accept Pod routes |
| Cloud native | Pods get addresses from the cloud network itself | AWS VPC CNI, Azure CNI | Pods are first class in the VPC, but use many IPs |

#### Choosing a plugin

| Plugin | Known for | NetworkPolicy |
|---|---|---|
| Flannel | Simple overlay, easy for labs | No, needs another tool |
| Calico | BGP or overlay, mature policy engine | Yes, plus its own policy CRDs |
| Cilium | eBPF data plane, can replace kube-proxy, Hubble visibility | Yes, plus L7 aware policies |
| AWS VPC CNI | Default on EKS, real VPC IPs for Pods | Yes, when its network policy agent is enabled |
| Azure CNI | Default family on AKS, with overlay and Cilium powered modes | Yes, through Azure or Cilium policy |
| OVN-Kubernetes | Default on current OpenShift releases | Yes |

> 💡 **A quick rule**
> 
> Use the managed default on EKS, AKS, GKE and OpenShift unless you have a clear reason not to. On self managed clusters, Calico or Cilium are the usual production picks, and Flannel is fine for learning.

---

## 7. Aadhya's IP Exhaustion, Replayed Properly

Back to the festive sale. With CNI understood, the cause was clear: the AWS VPC CNI gives every Pod a real VPC IP from secondary addresses on the node's network interfaces, and the old subnets had too few addresses left. Here is how the debugging and fix went.

```bash
kubectl describe pod route-plan-7d9f8-xk2mq -n batch | tail -3
kubectl get daemonset aws-node -n kube-system
```

*The first command shows the failure. The second confirms the VPC CNI DaemonSet, called aws-node, is the plugin in use.*

```plaintext
Warning  FailedCreatePodSandBox  2m (x41 over 40m)  kubelet  Failed to create pod sandbox: rpc error: code = Unknown desc = failed to setup network for sandbox: plugin type="aws-cni" name="aws-cni" failed (add): add cmd: failed to assign an IP address to container
NAME       DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR              AGE
aws-node   15        15        15      15           15          <none>                     2y
```

1. **Confirm the cause:** the VPC console showed the three node subnets with only a handful of free addresses each.
2. **Add room:** Aadhya created three new /20 subnets, one per availability zone, and a new managed node group in them.
3. **Use prefixes:** prefix delegation was turned on so each interface slot holds a /28 block of 16 addresses instead of one IP.
4. **Raise max Pods:** nodes in the new group were launched with a higher max Pods value (110 for this size, as AWS recommends with prefixes).
5. **Move and drain:** workloads moved to the new group, and the old nodes were cordoned and drained.
6. **Alert early:** a CloudWatch alarm now fires when any Pod subnet drops below 20% free addresses.

```bash
kubectl set env daemonset aws-node -n kube-system ENABLE_PREFIX_DELEGATION=true WARM_PREFIX_TARGET=1
```

*Prefix delegation works on Nitro based instance types and needs free contiguous /28 blocks in the subnet.*

At the next sale the batch team scaled to 450 Pods. Every Pod got an IP within seconds, no Pod waited in `ContainerCreating`, and routes reached drivers on time.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: the CNI plugin assigns Pod IPs; Kubernetes only records them.
- Reality: Flannel alone does not enforce NetworkPolicy objects.
- Reality: a node can have free CPU and memory and still run out of Pod IPs.
- Reality: you can change plugins, but it usually means a planned migration, not a quick swap.

**❌ Cons**

- Myth: Kubernetes has its own built in Pod network.
- Myth: any CNI plugin enforces NetworkPolicy.
- Myth: if the scheduler placed the Pod, networking will work.
- Myth: switching CNI plugins on a live cluster is a one line change.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No CNI after kubeadm init | Nodes stay NotReady, CoreDNS stays Pending | Install a plugin right after init |
| Pod CIDR overlaps the office or VPC range | Traffic to some internal hosts goes to Pods | Pick a Pod range no other network uses |
| Two configs in /etc/cni/net.d | The runtime picks the wrong plugin | Remove the old plugin's files fully |
| Tiny subnets with the AWS VPC CNI | Pods stuck in ContainerCreating | Size subnets for Pods, use prefix delegation |
| Assuming Flannel enforces policies | Policies exist but nothing is blocked | Use Calico, Cilium or a plugin with policy |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is CNI? | A CNCF spec plus plugins; runtime calls the plugin with ADD and DEL |
| Why is a new kubeadm node NotReady? | No CNI plugin installed, network plugin not initialized |
| Where does a node keep CNI files? | Config in /etc/cni/net.d, binaries in /opt/cni/bin |
| Overlay versus routed networking? | VXLAN wrapping versus BGP or native routes, with trade offs |
| Pods stuck in ContainerCreating on EKS? | VPC CNI IP exhaustion, subnet size, prefix delegation, max Pods |

#### A weak answer and a strong one

> CNI is the networking part of Kubernetes that connects Pods.

> CNI is a CNCF spec that defines how a runtime like containerd calls a network plugin. When a Pod sandbox starts, the runtime runs the plugin from /opt/cni/bin with ADD and the config from /etc/cni/net.d, and the plugin creates the veth pair, assigns an IP and adds routes. Plugins differ in data path: Flannel uses an overlay, Calico can use BGP, Cilium uses eBPF and the AWS VPC CNI gives Pods real VPC IPs. I once fixed Pods stuck in ContainerCreating on EKS by moving to larger subnets and enabling prefix delegation.

---

## 10. Try This Today

Build a cluster with no network plugin, watch it fail, then install one. It is free and takes about 30 minutes with Docker installed.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
networking:
  disableDefaultCNI: true
  podSubnet: 192.168.0.0/16
nodes:
  - role: control-plane
  - role: worker
```

*Save as kind-nocni.yaml. 192.168.0.0/16 is Calico's default Pod range.*

- **Create it:** `kind create cluster --config kind-nocni.yaml`, then `kubectl get nodes` and see NotReady.
- **Install Calico:** `kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.29.1/manifests/calico.yaml` and watch the nodes turn Ready.
- **Look inside:** run `docker exec kind-worker ls /etc/cni/net.d /opt/cni/bin` and read the conflist.
- **Check IPs:** start two Pods and compare their IPs with `kubectl get pods -o wide`.

---

## 11. Key Takeaways

- CNI is a spec plus plugins; the runtime calls the plugin, and the plugin gives each Pod its IP and routes.
- Every plugin must deliver one IP per Pod and Pod to Pod traffic without NAT.
- Config lives in /etc/cni/net.d and binaries in /opt/cni/bin on every node.
- Overlay, routed and cloud native plugins differ in the path between nodes, not in what Pods see.
- A node can have spare CPU and still run out of Pod IPs, so plan address ranges early.
- Next up is **Network Policies**, which shows how to control which Pods may talk to which, using the enforcement your CNI plugin provides.
