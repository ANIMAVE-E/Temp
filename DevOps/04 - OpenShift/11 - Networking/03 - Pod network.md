# Pod network

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-network

Yash was the only platform engineer on call at an online grocery company in Hyderabad. The company ran its apps on an OpenShift cluster on bare metal servers in a colocation data centre: 3 control plane nodes and 4 workers. On Saturday the team added two new workers, worker-4 and worker-5, in a new rack. The install went cleanly, both nodes showed `Ready`, and pods started landing on them.

On Sunday morning, at the peak of weekend orders, roughly one in three checkout requests failed with a 504 timeout. The orders service called the pricing service, and some calls simply hung. In 50 minutes about 2,300 orders failed. Every pod showed `Running` and passed its readiness probe. CPU and memory looked normal. Restarting the orders deployment did nothing useful.

The pattern only became clear when Yash listed which pricing pods answered and which did not. Every pod on the two new nodes was unreachable from the old nodes. The problem was not in any application. It was in the pod network, the part of OpenShift most engineers never look at until it breaks.

![Map of this topic. A black header node reads Pod network and points to six parts. One IP per pod: no NAT between pods. Inside a pod: eth0, routes and gateway. How a pod gets an IP: CRI-O, Multus and OVN. Across nodes: the Geneve tunnel. Testing reachability: Yash's checkout outage. Interview questions: what they really ask.](../images/openshift-pod-network/1796025940516-370584678.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Pod Network Is

> 💡 **In one line**
> 
> The pod network is the flat virtual network that OVN-Kubernetes builds on top of your nodes, where every pod gets its own IP from its node's slice of the cluster network and can reach every other pod directly, without NAT, whichever node it runs on.

The previous topic covered the address plan: the cluster network, split into one subnet per node. The pod network is that plan in action. It follows the Kubernetes network model, which has three simple rules.

- **Every pod gets its own IP:** containers inside one pod share it and talk to each other on `localhost`.
- **Pods reach all pods without NAT:** the source IP the pricing pod sees is the real IP of the orders pod.
- **Nodes reach all pods:** agents on a node, such as the kubelet running probes, can talk to pods directly.

In OpenShift 4 this network is built by **OVN-Kubernetes**, the default and only supported network plugin on current releases. It uses Open vSwitch (OVS) on every node and OVN as the brain that programs it.

---

## 2. Inside a Pod: eth0, Routes and the Gateway

Each pod has its own Linux network namespace with a single interface called `eth0`. The outputs below come from an OpenShift 4.20 cluster with default ranges; your numbers will differ. Many slim images do not include the `ip` tool, so pick a pod whose image does or use a debug image.

```bash
oc get pod -n grocery -o wide -l app=orders
```

*The -o wide flag adds the pod IP and the node.*

```plaintext
NAME                      READY   STATUS    RESTARTS   AGE   IP            NODE       NOMINATED NODE   READINESS GATES
orders-6f8c9d7b54-k2xvp   1/1     Running   0          3h    10.128.2.15   worker-1   <none>           <none>
```

```bash
oc exec -n grocery orders-6f8c9d7b54-k2xvp -- ip -br addr
oc exec -n grocery orders-6f8c9d7b54-k2xvp -- ip route
```

*Show the pod's interfaces and its routing table.*

```plaintext
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0@if27        UP             10.128.2.15/23 fe80::858:aff:fe80:20f/64

default via 10.128.2.1 dev eth0
10.128.0.0/14 via 10.128.2.1 dev eth0
10.128.2.0/23 dev eth0 proto kernel scope link src 10.128.2.15
100.64.0.0/16 via 10.128.2.1 dev eth0
172.30.0.0/16 via 10.128.2.1 dev eth0
```

- **eth0@if27:** one end of a veth pair. The other end, interface 27, lives on the node and is plugged into the OVS bridge `br-int`.
- **10.128.2.15/23:** the pod IP, taken from worker-1's slice 10.128.2.0/23.
- **10.128.2.1:** the gateway, the router port of the node's logical switch inside OVN. Almost every route points to it.
- **172.30.0.0/16:** the service network. Traffic to a Service IP goes to the gateway, where OVN load balances it to a pod.

OVN also writes the pod's network details into an annotation, which is handy when the image has no tools at all.

```bash
oc get pod -n grocery orders-6f8c9d7b54-k2xvp -o jsonpath='{.metadata.annotations.k8s\.ovn\.org/pod-networks}'
```

```plaintext
{"default":{"ip_addresses":["10.128.2.15/23"],"mac_address":"0a:58:0a:80:02:0f","gateway_ips":["10.128.2.1"],"ip_address":"10.128.2.15/23","gateway_ip":"10.128.2.1","role":"primary"}}
```

Notice the MAC address. OVN builds it from `0a:58` followed by the IP in hex: 0a.80.02.0f is 10.128.2.15. One look at a MAC in a packet capture tells you which pod sent it.

---

## 3. How a Pod Gets Its IP

Nothing in the pod picks an address. The chain below runs every time a pod starts, usually in well under a second.

![How a pod gets its IP, in two rows. First row: the scheduler places the pod on worker-1, then CRI-O creates a network namespace. Second row: Multus calls the default network, then the OVN-Kubernetes CNI plugin creates a veth pair and assigns an IP. At the bottom, the final outcome: pod eth0 with 10.128.2.15/23.](../images/openshift-pod-network/1796025946871-701249760.png)

*CRI-O asks Multus, Multus asks OVN-Kubernetes, and the pod comes up with an IP from its node's slice.*

1. **The scheduler** picks a node, here worker-1.
2. **CRI-O**, the container runtime, creates the pod sandbox and an empty network namespace.
3. **Multus**, which OpenShift always runs as the CNI entry point, calls the default network plugin. It can also attach extra networks if the pod asks for them.
4. **OVN-Kubernetes**, through the ovnkube-node pod on that node, creates the veth pair, picks a free IP from the node's slice, adds a port on the logical switch and writes the pod-networks annotation.
5. **The containers start** and see a ready `eth0`.

If step 4 fails, the pod stays in `ContainerCreating` and `oc describe pod` shows an event starting with `FailedCreatePodSandBox`. That event is your sign that the problem is the pod network, not the app.

---

## 4. How Traffic Moves Between Pods

#### Pods on the same node

When orders and pricing run on the same node, the packet goes out of one veth, through `br-int`, and into the other veth. It never touches a physical network card. That is why same node calls kept working during Yash's outage.

#### Pods on different nodes

![Path of a packet between nodes in two rows. First row: the orders pod at 10.128.2.15 on worker-1 sends to br-int on worker-1, where OVS finds that the target lives on worker-4. Second row: the packet travels in a Geneve tunnel over UDP port 6081 from node to node, then br-int on worker-4 unwraps it. At the bottom, the final outcome: the pricing pod at 10.130.4.24 on worker-4.](../images/openshift-pod-network/1796025947528-694242639.png)

*Across nodes, the pod packet is wrapped in Geneve and carried over the node network on UDP port 6081.*

OVS on worker-1 knows that 10.130.4.0/23 belongs to worker-4. It wraps the whole pod packet inside a **Geneve** header and sends it over the real node network as UDP to port **6081** on worker-4. Worker-4 unwraps it and delivers the original packet, still with source 10.128.2.15, to the pricing pod.

> 💡 **Why no NAT matters**
> 
> Because the original pod IPs survive the trip, the receiving pod, its logs and every NetworkPolicy see the real sender. That is also why the tunnel needs its own 100 bytes of headroom, and why pods get an MTU of 1400 on a 1500 byte network. If any device in the path blocks UDP 6081 or shrinks the MTU, only cross node traffic breaks.

---

## 5. Inspecting and Testing the Pod Network

These checks need cluster admin access for the node level commands. Run them from your workstation with `oc` logged in.

#### See the OVS bridges on a node

```bash
oc debug node/worker-1 -- chroot /host ovs-vsctl list-br
```

*br-int carries pod traffic. br-ex connects the node to the outside network.*

```plaintext
br-ex
br-int
```

#### Test pod to pod reachability for every pod

```bash
#!/usr/bin/env bash
set -euo pipefail
ns=grocery
src=$(oc get pod -n "$ns" -l app=orders -o jsonpath='{.items[0].metadata.name}')
oc get pod -n "$ns" -l app=pricing -o jsonpath='{range .items[*]}{.status.podIP} {.spec.nodeName}{"\n"}{end}' |
while read -r ip node; do
  code=$(oc exec -n "$ns" "$src" -- curl -s -o /dev/null -m 3 -w '%{http_code}' "http://$ip:8080/healthz" < /dev/null || true)
  echo "$node $ip $code"
done
```

*pod-reach.sh calls every pricing pod IP directly from one orders pod, skipping the Service, so each pod is tested on its own.*

```plaintext
worker-1 10.128.2.31 200
worker-2 10.131.2.18 200
worker-4 10.130.4.24 000
worker-5 10.129.6.12 000
```

`000` means curl got no HTTP reply within 3 seconds. Two healthy pods, two dead ones, split exactly by node. That is the fingerprint of a pod network problem between nodes.

#### Watch the tunnel on the wire

```bash
oc debug node/worker-4 -- tcpdump -i br-ex -nn -c 5 udp port 6081
```

*The debug pod shares the node's network, so tcpdump sees Geneve packets arriving on br-ex.*

On Yash's cluster this command printed nothing, even while worker-1 was sending. The packets were leaving worker-1 and dying somewhere on the way.

---

## 6. The Pod Network Compared With Other Options

|  | Default pod network | Secondary network (Multus) | hostNetwork: true |
|---|---|---|---|
| IP comes from | Node slice of the cluster network | A NetworkAttachmentDefinition you create | The node itself |
| Typical use | Almost every app | Storage, telco or legacy VLANs | Routers on bare metal, node agents |
| Interface in pod | eth0 | net1, net2 and so on, next to eth0 | All node interfaces |
| NetworkPolicy support | Yes | Only with MultiNetworkPolicy | No, node firewall rules apply |
| How you get it | Automatic for every pod | A NAD plus a pod annotation | An SCC that allows host networking |

Recent OpenShift releases also offer user defined networks, which let a project get its own isolated primary network. You will meet those later; for now, the default pod network is what nearly every workload uses.

---

## 7. Yash's Outage, Fixed Properly

With the node pattern in hand, the fix took 20 minutes.

1. **Find the pattern:** pod-reach.sh showed only pods on worker-4 and worker-5 failing.
2. **Confirm the tunnel:** tcpdump on worker-4 saw no UDP 6081 packets from worker-1.
3. **Check the path:** the new rack sat behind a different data centre firewall that only allowed SSH, the API port and the kubelet port between racks.
4. **Open the right port:** the network team allowed UDP 6081 between every node in the machine network, both directions.
5. **Verify:** pod-reach.sh printed 200 for all four pods, and checkout errors dropped to zero within a minute.
6. **Prevent it:** Yash added the full OpenShift node port list to the rack build checklist and a nightly job that runs pod-reach.sh against a test app.

```plaintext
worker-1 10.128.2.31 200
worker-2 10.131.2.18 200
worker-4 10.130.4.24 200
worker-5 10.129.6.12 200
```

> **Note**
> 
> Readiness probes passed the whole time because the kubelet probes pods on its own node. A probe can never catch a cross node problem. Only a test from another node can.

---

## 8. Common Myths

**✅ Pros**

- Reality: pod IPs change whenever a pod is recreated, so apps should call Services, not pod IPs.
- Reality: OVN keeps the real source pod IP; there is no NAT between pods.
- Reality: same node and cross node traffic take different paths, so test both.
- Reality: Running and Ready only prove the pod works locally, not that other nodes can reach it.

**❌ Cons**

- Myth: a pod keeps its IP for life, so hard coding it is fine.
- Myth: traffic between pods is NATed through the node IP.
- Myth: if one pod to pod call works, the whole pod network works.
- Myth: a Ready pod is always reachable from every other pod.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Blocking UDP 6081 between nodes | Only cross node pod traffic fails, which looks random | Allow Geneve between all nodes in both directions |
| Hard coding pod IPs in config | Calls break after the next rollout | Use Service names and DNS |
| Testing only through a Service | Failures hide behind load balancing | Curl each pod IP directly when debugging |
| Ignoring FailedCreatePodSandBox events | Hours spent debugging app code | Read oc describe pod events first |
| A smaller MTU somewhere in the path | Small requests work, large responses hang | Keep pod MTU at underlay MTU minus 100 |

---

## 10. Interview Questions on This Topic

Pod networking questions separate people who have run clusters from people who have only deployed to them.

| Question | What a strong answer includes |
|---|---|
| What is the Kubernetes network model? | One IP per pod, pod to pod without NAT, nodes reach pods |
| How does a pod get its IP in OpenShift? | CRI-O, Multus, OVN-Kubernetes CNI, veth into br-int, IP from node slice |
| How do pods on different nodes talk? | OVS on br-int, Geneve tunnel on UDP 6081 over the node network |
| Pod stuck in ContainerCreating? | Check FailedCreatePodSandBox events and ovnkube-node pod on that node |
| Some pods unreachable, all Ready. Why? | Probes are local; check UDP 6081 and MTU between those nodes |

#### A weak answer and a strong one

> Pods get IPs from the CNI and talk to each other over the network.

> Every pod gets its own IP from its node's slice of the cluster network. CRI-O creates the namespace, Multus calls OVN-Kubernetes, and OVN plugs a veth into br-int. Same node traffic stays in OVS; cross node traffic is wrapped in Geneve on UDP 6081, with no NAT, so pods see real source IPs. I once found a third of checkout calls failing because a new rack's firewall blocked 6081, even though every pod was Ready.

The strong answer walks the path in order and finishes with a failure only someone who has debugged it would know.

---

## 11. Try This Today

This takes about 30 minutes on a free OpenShift Local cluster (`crc start`) or the free Developer Sandbox, which gives you a project but not node access.

- **Deploy two pods:** `oc new-app --name web registry.access.redhat.com/ubi9/httpd-24` then `oc scale deploy/web --replicas=2`.
- **Read the IPs:** run `oc get pods -o wide` and the pod-networks annotation command from section 2, then decode the MAC address by hand.
- **Call a pod directly:** `oc exec deploy/web -- curl -s -o /dev/null -w '%{http_code}\n' http://POD_IP:8080/` using the other pod's IP.
- **Break and observe:** delete one pod with `oc delete pod`, watch the new one get a different IP, and see why apps must use Services.

---

## 12. Key Takeaways

- Every pod gets its own IP from its node's slice of the cluster network, and pods reach each other without NAT.
- CRI-O, Multus and the OVN-Kubernetes CNI plugin give a pod its eth0 in under a second.
- Same node traffic stays inside br-int; cross node traffic rides a Geneve tunnel on UDP 6081.
- Pod IPs are temporary, so apps should always talk to Services.
- Ready pods can still be unreachable from other nodes; test pod to pod across nodes when calls fail by node.
- Next up is **Node network**, which looks at the real network under the nodes: br-ex, required ports, bonds and VLANs.
