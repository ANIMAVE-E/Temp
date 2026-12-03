# Pod-to-Pod Communication

*Kubernetes › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-to-pod-communication

Aarav was a DevOps engineer at an edtech startup in Hyderabad that ran live classes for exam aspirants. The platform ran on a self managed Kubernetes cluster on AWS EC2: six worker nodes, Flannel for networking, and about 40 microservices. One Sunday evening, before a mock test with 9,000 students, the team added four new worker nodes to handle the load. The nodes joined, Pods were scheduled on them, and every dashboard turned green.

Twenty minutes into the class, the chat panel started failing for roughly one student in three. The video session service could reach some chat Pods and simply hung on others. Restarting Pods changed which students were affected but never fixed it. It took Aarav 40 minutes to notice the pattern: calls failed only when one Pod sat on an old node and the other sat on a new one. To understand why, you need to know how one Pod actually reaches another.

![Map of this topic. A black header node reads Pod-to-Pod Communication and points to six parts in a dashed box. The network model, every Pod gets an IP. Same node traffic, veth pairs and a bridge. Across nodes, overlay or direct routes. The CNI plugin, who wires it all up. Aarav's chat outage, a blocked UDP port. Interview questions, what they really ask.](../images/kubernetes-pod-to-pod-communication/1796028976210-413741019.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod-to-Pod Communication Means

> 💡 **In one line**
> 
> Pod-to-Pod communication is Kubernetes' promise that every Pod gets its own IP address and can reach every other Pod in the cluster directly on that IP, on the same node or a different one, without any NAT in between.

Kubernetes does not ship the code that moves packets. It defines a **network model**, a set of rules, and leaves the implementation to a network plugin. The rules are short:

- **One IP per Pod:** every Pod gets its own cluster wide unique IP. Containers inside a Pod share it.
- **No NAT between Pods:** a Pod on any node can reach a Pod on any other node using the real Pod IP, and the receiver sees the sender's real IP.
- **Node agents can reach local Pods:** system daemons like the kubelet can talk to every Pod on their own node.

These rules make Pods feel like small virtual machines on one flat network. An app listening on port 8080 does not need to know which node it is on or worry about port clashes with other Pods.

---

## 2. One IP per Pod: What Lives Inside a Pod

Each Pod gets its own Linux **network namespace**: its own interfaces, IP, routes and ports. A tiny pause container created by the container runtime holds that namespace open, and every app container in the Pod joins it. That is why two containers in the same Pod talk over `localhost` and cannot both listen on the same port.

Start by seeing where Pods live and which IPs they got. The outputs below are from a kubeadm cluster on EC2 with Flannel; your names and IPs will differ.

```bash
kubectl get pods -n live -o wide
```

*The -o wide flag adds the Pod IP and the node it runs on.*

```plaintext
NAME                             READY   STATUS    RESTARTS   AGE   IP            NODE           NOMINATED NODE   READINESS GATES
chat-7d9f8b6c5-4kx2p             1/1     Running   0          2d    10.244.1.23   ip-10-0-1-41   <none>           <none>
chat-7d9f8b6c5-m8qzt             1/1     Running   0          3h    10.244.7.12   ip-10-0-2-17   <none>           <none>
video-session-5c6b9f7d8-r2wln    1/1     Running   0          2d    10.244.2.31   ip-10-0-1-52   <none>           <none>
```

Each node owns a slice of the cluster's Pod range, called its **podCIDR**. On kubeadm clusters with Flannel the cluster range is usually `10.244.0.0/16` and each node gets a `/24`, which is enough for about 250 Pods.

```bash
kubectl get nodes -o custom-columns=NAME:.metadata.name,PODCIDR:.spec.podCIDR
```

```plaintext
NAME           PODCIDR
ip-10-0-1-41   10.244.1.0/24
ip-10-0-1-52   10.244.2.0/24
ip-10-0-2-17   10.244.7.0/24
```

To look inside a Pod's network namespace without installing tools in your image, attach a debug container. It shares the Pod's network, so it sees the same `eth0`.

```bash
kubectl debug -n live -it chat-7d9f8b6c5-4kx2p --image=nicolaka/netshoot --target=chat -- ip -4 addr show eth0
```

```plaintext
2: eth0@if14: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1450 qdisc noqueue state UP group default qlen 1000 link-netnsid 0
    inet 10.244.1.23/24 brd 10.244.1.255 scope global eth0
       valid_lft forever preferred_lft forever
```

Two details matter. `eth0@if14` means the other end of this interface is interface 14 on the node, a veth pair. And the MTU is 1450, not 1500, because Flannel's VXLAN header needs 50 bytes of every packet.

---

## 3. Same Node: veth Pairs and a Bridge

A **veth pair** is a virtual cable with two ends. One end sits inside the Pod as `eth0`, the other sits on the node with a name like `veth3a9c1f2e`. With Flannel and the bridge plugin, the host ends plug into a Linux bridge called `cni0`, a small virtual switch. Calico skips the bridge and adds a route per Pod instead.

![Same node path in two rows. First row, left to right: Pod A eth0 with IP 10.244.1.23. The veth pair, host end of Pod A. The cni0 bridge with address 10.244.1.1 on the node, in yellow. Second row: the veth pair, host end of Pod B. Pod B eth0 with IP 10.244.1.40, in black.](../images/kubernetes-pod-to-pod-communication/1796028977418-682660717.png)

*Two Pods on one node talk through a bridge, and the packet never leaves the machine.*

---

## 4. Across Nodes: Overlay, Routing or Cloud Native

The harder case is Pod A on node 1 calling Pod B on node 2. The node network (the EC2 VPC, for example) does not know anything about `10.244.x.x` addresses. Plugins solve this in three main ways.

- **Overlay:** wrap the Pod packet inside a UDP packet addressed node to node. VXLAN is the common format. The underlying network only sees node IPs.
- **Direct routing:** teach the network or each node real routes to every podCIDR, for example with BGP. No wrapping, so no overhead, but the network must allow it.
- **Cloud native:** give Pods real addresses from the cloud network itself, so the VPC routes them like any VM.

![Cross node VXLAN path in two rows. First row, left to right: a Pod with IP 10.244.2.31 on node 10.0.1.52. The node route table sends 10.244.7.0/24 via flannel.1. flannel.1 wraps the packet in VXLAN over UDP 8472, in yellow. Second row: the node network carries it from 10.0.1.52 to 10.0.2.17, in yellow. flannel.1 unwraps it on the second node. Pod 10.244.7.12 gets the original packet, in black.](../images/kubernetes-pod-to-pod-communication/1796028978429-690453346.png)

*With an overlay, the cloud network only ever sees UDP packets between node IPs.*

You can see the overlay routes on any Flannel node. The node's own Pods use `cni0`; every other node's podCIDR goes through `flannel.1`.

```bash
ip route
```

*Run on node ip-10-0-1-52. A real cluster has one flannel.1 route per other node; three are shown here.*

```plaintext
default via 10.0.1.1 dev ens5 proto dhcp src 10.0.1.52 metric 100
10.0.1.0/24 dev ens5 proto kernel scope link src 10.0.1.52 metric 100
10.244.1.0/24 via 10.244.1.0 dev flannel.1 onlink
10.244.2.0/24 dev cni0 proto kernel scope link src 10.244.2.1
10.244.7.0/24 via 10.244.7.0 dev flannel.1 onlink
```

| Plugin or platform | How Pods reach other nodes | Worth knowing |
|---|---|---|
| Flannel | VXLAN overlay by default, UDP port 8472 | Simple; does not enforce NetworkPolicy on its own |
| Calico | BGP routing without wrapping, or IP in IP or VXLAN | Enforces NetworkPolicy; BGP uses TCP 179 |
| Cilium | eBPF datapath with VXLAN or Geneve tunnels, or native routing | NetworkPolicy plus deep visibility with Hubble |
| Amazon VPC CNI (EKS) | Pods get real VPC IPs from ENIs on the node | No overlay; Pods per node limited by ENI and IP limits |
| Azure CNI (AKS) | Pods get VNet IPs, or use Azure CNI Overlay | Overlay mode saves VNet address space |
| GKE VPC native | Pods get alias IP ranges in the VPC | Routable inside the VPC without an overlay |

---

## 5. The CNI Plugin's Job

**CNI**, the Container Network Interface, is the contract between the container runtime and the network plugin. When the kubelet asks containerd to start a Pod, containerd creates the network namespace and calls the CNI plugin binary with ADD. The plugin creates the veth pair, assigns an IP from the node's range (this part is called IPAM) and sets up routes. When the Pod is deleted, the runtime calls DEL and the plugin cleans up.

- **/etc/cni/net.d/:** the config the runtime reads; the first file in name order wins.
- **/opt/cni/bin/:** the plugin binaries such as flannel, bridge, host-local and portmap.
- **A DaemonSet:** most plugins also run an agent on every node, for example kube-flannel-ds or calico-node, that programs routes and tunnels.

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

*/etc/cni/net.d/10-flannel.conflist on a Flannel node. Flannel delegates the actual veth and bridge work to the bridge plugin.*

> **Note**
> 
> A node shows NotReady with a message like "network plugin not ready" or "cni plugin not initialized" when no valid CNI config exists yet. That usually means the plugin's DaemonSet Pod has not started on that node.

---

## 6. Testing and Restricting Pod-to-Pod Traffic

When two Pods cannot talk, test with the Pod IP directly. This takes Services, DNS and kube-proxy out of the picture, so a failure here is a pure Pod network problem.

```bash
kubectl debug -n live -it video-session-5c6b9f7d8-r2wln --image=nicolaka/netshoot -- bash
curl -s -m 3 http://10.244.1.23:8080/healthz
curl -s -m 3 http://10.244.7.12:8080/healthz
```

*From a debug container inside the video session Pod, call one chat Pod on an old node and one on a new node.*

```plaintext
ok
curl: (28) Connection timed out after 3002 milliseconds
```

Once Pods can reach each other, the flat network means *everything* can reach everything. A **NetworkPolicy** narrows that down. This one lets only video session Pods reach chat Pods on port 8080. It works only if your plugin enforces policies, so with plain Flannel it would be silently ignored.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: chat-allow-video-session
  namespace: live
spec:
  podSelector:
    matchLabels:
      app: chat
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: video-session
      ports:
        - protocol: TCP
          port: 8080
```

*Ingress to chat Pods only from video session Pods in the same namespace.*

---

## 7. Aarav's Outage, Fixed Properly

Here is how Aarav worked the problem once the pattern was clear.

1. **Map the failures:** `kubectl get pods -o wide` showed every failing call crossed from an old node to a new one.
2. **Test by Pod IP:** curl to the Pod IP timed out, so Services and DNS were not the cause.
3. **Check routes:** `ip route` on the old node had a correct `flannel.1` route for the new node's podCIDR.
4. **Watch the wire:** tcpdump on the old node showed VXLAN packets leaving for the new node and nothing coming back.
5. **Find the block:** the new nodes used a fresh security group that allowed TCP between nodes but not UDP 8472.
6. **Fix and guard:** allow UDP 8472 between the node security groups, then add a cross node check to the node join runbook.

```bash
sudo tcpdump -ni ens5 -c 2 udp port 8472
```

*Run on the sending node. tcpdump labels port 8472 as OTV, which is fine; it is Flannel's VXLAN traffic.*

```plaintext
tcpdump: verbose output suppressed, use -v[v]... for full protocol decode
listening on ens5, link-type EN10MB (Ethernet), snapshot length 262144 bytes
18:42:07.118204 IP 10.0.1.52.41522 > 10.0.2.17.8472: OTV, flags [I] (0x08), overlay 0, instance 1
IP 10.244.2.31.48712 > 10.244.7.12.8080: Flags [S], seq 2387410021, win 64860, options [mss 1410,sackOK,TS val 912345 ecr 0,nop,wscale 7], length 0
18:42:08.141377 IP 10.0.1.52.41522 > 10.0.2.17.8472: OTV, flags [I] (0x08), overlay 0, instance 1
IP 10.244.2.31.48712 > 10.244.7.12.8080: Flags [S], seq 2387410021, win 64860, options [mss 1410,sackOK,TS val 912345 ecr 0,nop,wscale 7], length 0
2 packets captured
2 packets received by filter
0 packets dropped by kernel
```

The same SYN going out twice with no reply is a retransmit; the far side never answered. The fix was one security group rule, applied by the team's infrastructure pipeline:

```bash
aws ec2 authorize-security-group-ingress \
  --group-id sg-0b7e4c2a91f3d6e58 \
  --protocol udp --port 8472 \
  --source-group sg-0c41f9a8d27b3e610
```

Within a minute every chat call succeeded. The next mock test ran with 9,000 students and zero chat errors, and new nodes now must pass a cross node Pod ping before they take traffic.

> 💡 **What changed**
> 
> Aarav stopped restarting Pods and followed the packet: Pod IP first, then routes, then the wire. Pod-to-Pod problems are almost always about the path between nodes, not the app.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes defines the network rules; a CNI plugin implements them.
- Reality: Pods talk directly by Pod IP; Services are a stable front for changing Pods.
- Reality: by default every Pod can reach every Pod; NetworkPolicy plus a supporting plugin restricts it.
- Reality: overlays need ports open between nodes, such as UDP 8472 for Flannel VXLAN.

**❌ Cons**

- Myth: Kubernetes itself moves the packets between Pods.
- Myth: Pods can only reach each other through a Service.
- Myth: Pods in different namespaces are isolated from each other.
- Myth: if nodes can SSH to each other, Pod traffic will work.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding Pod IPs in config | IPs change on every restart and calls break | Use a Service name for app to app calls |
| Blocking the overlay port between nodes | Only cross node calls fail, which looks random | Open the plugin's ports, such as UDP 8472 for VXLAN |
| Pod CIDR overlapping the VPC or office VPN | Traffic to some real hosts goes into the cluster | Pick a Pod range no other network uses |
| Writing NetworkPolicy on Flannel alone | Policies are accepted but nothing is enforced | Use a plugin that enforces them, such as Calico or Cilium |
| Restarting Pods to fix network errors | The symptom moves around and the cause stays | Test by Pod IP, check routes, then capture packets |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the Kubernetes network model? | IP per Pod, no NAT between Pods, node agents reach local Pods |
| How do containers in one Pod talk? | Shared network namespace held by the pause container, localhost, shared ports |
| How does a packet reach a Pod on another node? | Overlay such as VXLAN, direct routing such as BGP, or cloud native IPs |
| What does a CNI plugin do? | ADD and DEL calls from the runtime, veth pair, IPAM, routes, config in /etc/cni/net.d |
| Cross node Pod calls fail but same node calls work. Why? | Overlay port blocked, missing routes, MTU problems; test by Pod IP and tcpdump |

#### A weak answer and a strong one

> Pods talk to each other using Services, and Kubernetes handles the networking.

> Every Pod gets its own IP and can reach any other Pod directly without NAT. Kubernetes only defines that model; a CNI plugin builds it, with a veth pair per Pod and either an overlay like Flannel's VXLAN, BGP routes like Calico, or VPC IPs like the AWS VPC CNI. Services sit on top because Pod IPs change. I once debugged cross node failures that turned out to be UDP 8472 blocked in a new security group.

The strong answer separates the model from the plugin, explains both same node and cross node paths, and puts Services in their proper place.

---

## 11. Try This Today

This takes about 20 minutes on a free kind cluster on your laptop.

- **Create a multi node cluster:** write a kind config with one control plane and two workers, then run `kind create cluster --config kind.yaml`.
- **Run two Pods:** `kubectl run a --image=nginx` and `kubectl run b --image=nicolaka/netshoot -- sleep infinity`.
- **Find the IPs:** `kubectl get pods -o wide` and note which node each Pod landed on.
- **Call by Pod IP:** `kubectl exec b -- curl -s -o /dev/null -w '%{http_code}\n' http://POD_A_IP` should print 200.
- **Look at a node:** `docker exec -it kind-worker ip route` shows routes for the other node's podCIDR.

---

## 12. Key Takeaways

- Every Pod gets its own IP, and any Pod can reach any other Pod on that IP without NAT.
- Containers in one Pod share a network namespace, so they use localhost and share ports.
- On one node, traffic flows through veth pairs and a bridge or per Pod routes.
- Across nodes, plugins use overlays like VXLAN, direct routing like BGP, or cloud network IPs.
- When only cross node calls fail, test by Pod IP, check routes and look for blocked overlay ports.
- Next up is **Pod-to-Service Communication**, which explains how Pods reach a stable Service name and IP even as the Pods behind it change.
