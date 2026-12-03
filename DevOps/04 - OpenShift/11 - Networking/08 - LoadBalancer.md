# LoadBalancer

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-loadbalancer

Kashvi was a platform engineer at a logistics company in Pune that tracked 12,000 delivery trucks. Every truck had a small GPS box that sent its location every 10 seconds to an MQTT broker running on OpenShift. MQTT is plain TCP on port 1883, not HTTP, so the usual OpenShift Route could not carry it. A teammate had exposed the broker with a NodePort service on port 31883 and burned the IP addresses of three worker nodes into the device firmware.

It worked for five months. Then a routine cluster upgrade replaced two of those worker nodes, the new machines came up with new IP addresses, and about 8,000 trucks lost their connection at 6:40 AM, right when morning dispatch started. The operations team watched the live map turn grey. Pushing new firmware to 8,000 devices over patchy mobile networks took four days, and the company paid around ₹6 lakh in late delivery penalties that week.

The lesson Kashvi took from it was simple: never give clients the address of a node. Give them one stable address that sits in front of the nodes. On OpenShift that address comes from a Service of type `LoadBalancer`.

![Map of this topic. A black header node reads LoadBalancer and points to six parts. What it adds: an external IP or hostname. How traffic flows: load balancer, NodePort, pod. Cloud setup: annotations on AWS and Azure. Bare metal: MetalLB pools and modes. Traffic policy: Cluster or Local. Interview questions: what they really ask.](../images/openshift-loadbalancer/1796025459140-228347381.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a LoadBalancer Service Is

> 💡 **In one line**
> 
> A LoadBalancer Service is a Service that asks the platform underneath OpenShift for an external load balancer with a stable IP address or DNS name, which forwards outside traffic on any TCP or UDP port to the pods behind the Service.

Service types build on each other. A `ClusterIP` Service gives pods a virtual IP inside the cluster. A `NodePort` Service adds a port, by default from 30000 to 32767, opened on every node. A `LoadBalancer` Service does both of those and then asks something outside the cluster to create a real load balancer that sends traffic to that NodePort.

OpenShift itself does not build that load balancer. On AWS, Azure or Google Cloud, the **cloud controller manager** talks to the cloud API and creates one. On bare metal there is no cloud API, so you install the **MetalLB Operator** to hand out IP addresses from a pool you own. If neither exists, the Service is still created, but its external IP stays `<pending>` forever.

---

## 2. LoadBalancer Compared With the Other Ways In

OpenShift gives you several ways to let outside clients reach a pod. Picking the right one saves money and outages.

| Option | Protocols | Address clients use | Good for |
|---|---|---|---|
| Route | HTTP, HTTPS, TLS with SNI | A hostname on the shared router, port 80 or 443 | Web apps and APIs, most traffic |
| NodePort | TCP, UDP, SCTP | Node IP plus a port from 30000 to 32767 | Labs, or behind a load balancer you manage |
| LoadBalancer | TCP, UDP, SCTP | One stable IP or DNS name on any port | MQTT, databases, gRPC on custom ports, game servers |
| Ingress | HTTP, HTTPS | Hostname, turned into a Route by OpenShift | Portable Kubernetes manifests |

Routes stay the default for web traffic because every Route shares the same router pods and the same cloud load balancer. Each LoadBalancer Service, on the other hand, gets its *own* cloud load balancer. On AWS in Mumbai a Network Load Balancer costs roughly ₹1,500 a month before data charges, so 20 careless LoadBalancer Services is a real line item on the bill.

---

## 3. How the Traffic Actually Flows

Once the load balancer exists, a connection from a truck travels through four hops before it reaches the broker.

![Path of one connection in two rows. Top row from left to right: a GPS device connects to port 1883. The cloud load balancer, an NLB in ap-south-1, shown in yellow, receives it. It forwards to any worker node on NodePort 31883. Bottom row: OVN-Kubernetes, in yellow, picks a ready endpoint. The broker pod listening on 1883, in black, receives the connection.](../images/openshift-loadbalancer/1796025460179-308482963.png)

*The load balancer only knows about nodes. OVN-Kubernetes finds the pod.*

- **Client:** connects to the load balancer DNS name or IP on port 1883.
- **Cloud load balancer:** health checks the nodes and forwards to the NodePort on a healthy node.
- **Node:** OVN-Kubernetes, the default network plugin in OpenShift 4, matches the NodePort and picks one ready pod from the Service endpoints.
- **Pod:** receives the connection on its `targetPort`.

This is why the NodePort keeps existing under a LoadBalancer Service. Kashvi's old design exposed that inner hop directly. The new design hides it behind an address that does not change when nodes are replaced.

---

## 4. Creating One on OpenShift in the Cloud

Here is the Service Kashvi wrote for the broker on the production cluster, which runs on AWS in `ap-south-1`.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: mqtt-broker
  namespace: fleet
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: nlb
spec:
  type: LoadBalancer
  selector:
    app: mqtt-broker
  ports:
    - name: mqtt
      protocol: TCP
      port: 1883
      targetPort: 1883
    - name: mqtts
      protocol: TCP
      port: 8883
      targetPort: 8883
  externalTrafficPolicy: Local
  loadBalancerSourceRanges:
    - 100.64.0.0/10
    - 49.36.0.0/16
```

*The annotation asks AWS for a Network Load Balancer. `loadBalancerSourceRanges` limits which client ranges may connect.*

- **type: LoadBalancer:** the field that triggers the whole process.
- **selector:** the pods that receive traffic, exactly like any other Service.
- **port and targetPort:** the port clients hit on the load balancer, and the port the container listens on.
- **externalTrafficPolicy:** how nodes forward traffic. Section 7 covers it.
- **loadBalancerSourceRanges:** an allow list of client CIDRs. On AWS it becomes security group rules.

```bash
oc apply -f mqtt-broker-svc.yaml
oc get svc mqtt-broker -n fleet
```

*Apply the Service, then watch for the external address.*

On an OpenShift 4.18 cluster on AWS the output looks like this a minute or two later; your names and ports will differ.

```plaintext
NAME          TYPE           CLUSTER-IP      EXTERNAL-IP                                                                    PORT(S)                         AGE
mqtt-broker   LoadBalancer   172.30.84.112   a7c41e9d2f3b84c1e9a0d5f6b7c8e9f0-1a2b3c4d5e6f7a8b.elb.ap-south-1.amazonaws.com   1883:31883/TCP,8883:30883/TCP   94s
```

Read the `PORT(S)` column carefully. `1883:31883/TCP` means port 1883 on the load balancer and NodePort 31883 on every node. The `CLUSTER-IP` is from the default service network `172.30.0.0/16`.

```bash
oc describe svc mqtt-broker -n fleet | tail -4
```

```plaintext
Events:
  Type    Reason                Age   From                Message
  ----    ------                ----  ----                -------
  Normal  EnsuringLoadBalancer  2m    service-controller  Ensuring load balancer
  Normal  EnsuredLoadBalancer   97s   service-controller  Ensured load balancer
```

Those two events come from the cloud controller manager. If you see `SyncLoadBalancerFailed` instead, the message usually names the problem: a missing subnet tag, a quota limit, or a permission the cluster does not have.

#### Internal load balancers

Not every LoadBalancer should face the internet. A database used only by a VPN connected office should get a private address. The annotation depends on the cloud.

| Cloud | Annotation for a private load balancer |
|---|---|
| AWS | service.beta.kubernetes.io/aws-load-balancer-internal: "true" |
| Azure | service.beta.kubernetes.io/azure-load-balancer-internal: "true" |

---

## 5. Bare Metal and On Premises: MetalLB

Kashvi's company also ran a second cluster in its own Pune data centre for the warehouse scanners. There was no cloud API there, so the first LoadBalancer Service sat at `<pending>`. The fix was the MetalLB Operator from OperatorHub, installed into the `metallb-system` namespace.

![Decision flow for a LoadBalancer Service, top to bottom. A black node: you apply a Service with type LoadBalancer. A yellow question: where does the cluster run? On AWS, Azure or GCP, the cloud controller manager creates a cloud load balancer. On bare metal or vSphere, MetalLB hands out an IP from a pool. Both lead to a black node: status.loadBalancer gets a hostname or IP filled in. If nothing is installed, a grey node: EXTERNAL-IP stays pending forever with no error.](../images/openshift-loadbalancer/1796025461527-416725530.png)

*Something outside the Service has to fill in the external address.*

```yaml
apiVersion: metallb.io/v1beta1
kind: MetalLB
metadata:
  name: metallb
  namespace: metallb-system
---
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: warehouse-pool
  namespace: metallb-system
spec:
  addresses:
    - 10.20.30.200-10.20.30.220
  autoAssign: true
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata:
  name: warehouse-l2
  namespace: metallb-system
spec:
  ipAddressPools:
    - warehouse-pool
```

*The MetalLB resource starts MetalLB. The pool lists 21 addresses the network team reserved. The L2Advertisement announces them on the local network.*

- **Layer 2 mode:** one node answers ARP requests for each service IP. Simple and works on any flat network, but all traffic for one IP enters through a single node, and failover takes a few seconds.
- **BGP mode:** every node peers with your routers and advertises the IP, so routers spread traffic across nodes. Needs a `BGPPeer` and a `BGPAdvertisement`, plus help from the network team.

```plaintext
NAME            TYPE           CLUSTER-IP      EXTERNAL-IP    PORT(S)          AGE
scanner-feed    LoadBalancer   172.30.19.240   10.20.30.200   5000:32114/TCP   12s
```

This is what `oc get svc scanner-feed -n warehouse` printed once MetalLB was running. The first address from the pool was assigned within seconds.

> **Note**
> 
> Make sure the MetalLB pool does not overlap with DHCP ranges or addresses already in use. Two machines answering for the same IP is one of the hardest network bugs to spot, because it fails only some of the time.

---

## 6. Cluster or Local: The Traffic Policy

The `externalTrafficPolicy` field decides what a node does when traffic arrives for a pod that may live elsewhere.

|  | Cluster (default) | Local |
|---|---|---|
| Which nodes forward | Every node, to a pod on any node | Only nodes that run a ready pod |
| Client source IP seen by the pod | Usually replaced by a node IP | The real client IP is kept |
| Extra network hop | Possible | None |
| How the LB knows | All nodes look healthy | A healthCheckNodePort answers only where pods run |
| Risk | Lost client IPs in logs | Uneven load if pods are bunched on one node |

Kashvi chose `Local` because the broker had to log each device's real IP for fraud checks. To keep load even, the broker Deployment used three replicas with a topology spread constraint across zones.

```bash
oc get svc mqtt-broker -n fleet -o jsonpath='{.spec.healthCheckNodePort}{"\n"}'
```

```plaintext
32460
```

OpenShift assigned port 32460 for health checks. Nodes running a broker pod return HTTP 200 on it; the others return 503, and the load balancer stops sending them traffic.

---

## 7. Kashvi's Rollout, Step by Step

1. **Pick the protocol path:** MQTT is raw TCP, so a Route will not do. A LoadBalancer Service it is.
2. **Write the Service:** NLB annotation, ports 1883 and 8883, `externalTrafficPolicy: Local`, source ranges for the mobile carriers.
3. **Apply and wait:** `oc get svc -w` until the hostname appears, then check events for `EnsuredLoadBalancer`.
4. **Give it a stable name:** create a DNS CNAME `mqtt.fleet.example.in` pointing at the NLB hostname, never at a node.
5. **Test from outside:** `nc -vz mqtt.fleet.example.in 1883` from a laptop on mobile data.
6. **Ship firmware once:** devices now point at the DNS name, which survives node upgrades.

```bash
nc -vz mqtt.fleet.example.in 1883
```

```plaintext
Connection to mqtt.fleet.example.in (13.234.118.42) 1883 port [tcp/*] succeeded!
```

Three months later the cluster went through another upgrade. All six worker nodes were replaced one by one. Not a single truck dropped off the live map, because no device knew or cared which node it reached.

> 💡 **Why it worked**
> 
> The load balancer owns the address and the cluster owns the endpoints. When a node leaves, the load balancer health check marks it unhealthy and stops using it, and the Service endpoints update on their own. Clients never see the change.

---

## 8. Common Myths

**✅ Pros**

- Reality: LoadBalancer works on bare metal too, once MetalLB or a similar provider is installed.
- Reality: for HTTP and HTTPS, one Route per app on the shared router is cheaper and usually better.
- Reality: a LoadBalancer Service still gets a NodePort and a ClusterIP underneath.
- Reality: pending with no error almost always means nothing in the cluster can create load balancers.

**❌ Cons**

- Myth: LoadBalancer Services only work on a public cloud.
- Myth: every app should get its own LoadBalancer Service.
- Myth: LoadBalancer is a completely different mechanism from NodePort.
- Myth: a pending external IP means the Service YAML is broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding node IPs in clients | Upgrades replace nodes and clients break | Point clients at a DNS name on the load balancer |
| A LoadBalancer for every web app | One cloud load balancer per app on the bill | Use Routes for HTTP and HTTPS |
| Waiting on pending forever | Nothing provisions it, and no error appears | Check events, then install MetalLB on bare metal |
| Local policy with one pod | Only one node passes the health check | Run several replicas spread across nodes |
| No source ranges on a database | Port 5432 is open to the whole internet | Set loadBalancerSourceRanges or use an internal LB |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a LoadBalancer Service work? | Builds on ClusterIP and NodePort; cloud controller or MetalLB creates the LB |
| Why is EXTERNAL-IP pending? | No provider in the cluster; check events, cloud permissions, MetalLB pools |
| Route or LoadBalancer? | Routes for HTTP and TLS with SNI; LoadBalancer for other TCP and UDP |
| How do you keep the client IP? | externalTrafficPolicy: Local and the health check node port |
| MetalLB Layer 2 vs BGP? | ARP on one node versus routers spreading traffic across nodes |

#### A weak answer and a strong one

> A LoadBalancer Service gives you an external IP so users can reach the app from outside.

> A LoadBalancer Service is a NodePort Service plus a request to the platform for a real load balancer. On AWS the cloud controller manager creates an NLB if you annotate it, and on bare metal MetalLB assigns an IP from a pool. I used one for an MQTT broker because Routes only carry HTTP and TLS, set externalTrafficPolicy to Local to keep device IPs, and pointed a DNS name at it so node upgrades no longer break clients.

The strong answer explains the layers, names who creates the load balancer in each environment and ties the choice to a real protocol and a real trade off.

---

## 11. Try This Today

You can see the whole lifecycle for free in about 30 minutes.

- **Get a cluster:** install OpenShift Local (CRC) with a free Red Hat developer account, then run `crc start`.
- **Create a Service:** `oc create deployment echo --image=registry.k8s.io/e2e-test-images/agnhost:2.53 -- /agnhost netexec --http-port=8080`, then `oc expose deployment echo --type=LoadBalancer --port=80 --target-port=8080`.
- **Watch it stay pending:** run `oc get svc echo` and note the `<pending>` external IP and the NodePort that was still assigned.
- **Reach it the inner way:** run `oc run curl --rm -i --restart=Never --image=curlimages/curl:8.10.1 -- curl -s http://echo/hostname` to prove the ClusterIP layer underneath already works.
- **Explain it:** write two lines on why it is pending and which component would fix it on AWS and on bare metal.

---

## 12. Key Takeaways

- A LoadBalancer Service adds an external load balancer on top of a ClusterIP and a NodePort.
- On a cloud the cloud controller manager creates it; on bare metal the MetalLB Operator assigns IPs from a pool.
- Use it for non HTTP traffic such as MQTT, databases and custom TCP or UDP ports; use Routes for web traffic.
- Clients should always point at the load balancer through DNS, never at node IPs.
- externalTrafficPolicy: Local keeps client IPs but needs pods spread across nodes.
- Next up is **Service discovery**, which shows how pods find each other by name inside the cluster without any load balancer at all.
