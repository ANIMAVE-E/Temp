# NodePort

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-nodeport

Parth looked after an on premises OpenShift cluster for a logistics company in Ahmedabad. Around 2,000 trucks carried GPS trackers that opened a plain TCP connection every 30 seconds and sent a few bytes of location data. No HTTP, no TLS, just raw TCP to port 5023. Routes could not carry it, and the bare metal cluster had no cloud load balancer, so Parth created a NodePort Service on port 31523 and set every tracker to `10.20.4.11:31523`, the IP of worker-1.

It worked for four months. Then a routine cluster upgrade drained and rebooted worker-1. For 35 minutes not a single truck appeared on the dispatch map, and the operations team in the control room phoned drivers one by one to find out where 140 urgent deliveries were. The NodePort itself was fine the whole time and every other node was still answering on 31523. The trackers were simply pointed at the one node that was down.

![Map of this topic. A black header node named NodePort points to six parts: a port on every node in the range 30000 to 32767, traffic policy Cluster or Local, when to use it for raw TCP and bare metal, a load balancer in front and never one node IP, YAML and oc with nodePort and nc tests, and interview questions.](../images/openshift-nodeport/1796025789354-242086761.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a NodePort Is

> 💡 **In one line**
> 
> A NodePort Service opens the same port, from the range 30000 to 32767, on every node in the cluster, and forwards any connection that arrives on that port to the Service's ready pods, so clients outside the cluster can reach them.

A NodePort Service is a ClusterIP Service with one extra feature. It still gets a ClusterIP for traffic inside the cluster, and it also claims a port on every node's IP address. Connect to *any* node on that port, even a node with no matching pod, and the cluster network forwards you to a ready pod.

That "any node" part is the key idea Parth missed. A NodePort is not tied to a node. It is a cluster wide door that exists on every node at once, which is exactly why clients should never depend on a single node's IP.

---

## 2. When NodePort Makes Sense on OpenShift

On OpenShift most web traffic enters through Routes, handled by the HAProxy based ingress controller on ports 80 and 443. NodePort is for the cases Routes do not cover.

| Need | Best fit | Why |
|---|---|---|
| HTTP or HTTPS website or API | Route | Host based routing, TLS, one shared entry point |
| Raw TCP or UDP on bare metal, no MetalLB | NodePort plus an external load balancer | Works with any protocol and any hardware |
| Raw TCP or UDP on AWS, Azure or GCP | LoadBalancer Service | The cloud creates and manages the load balancer |
| An existing F5 or HAProxy pair in the data centre | NodePort | The appliance targets node IPs on a fixed port |
| Quick lab test from your laptop | NodePort | Fast to set up, no extra components |

> **Note**
> 
> Routes can carry non HTTP traffic only when it is TLS with SNI, using passthrough termination. Parth's trackers sent plain TCP with no TLS, so a Route was never an option.

---

## 3. The NodePort YAML

```yaml
apiVersion: v1
kind: Service
metadata:
  name: gps-ingest
  namespace: fleet
spec:
  type: NodePort
  selector:
    app: gps-ingest
  ports:
    - name: tracker
      protocol: TCP
      port: 5023
      targetPort: tracker
      nodePort: 31523
  externalTrafficPolicy: Cluster
```

*gps-ingest-svc.yaml: one fixed node port for the GPS trackers.*

- **type: NodePort:** asks for a port on every node in addition to the ClusterIP.
- **port:** the port on the ClusterIP, used by pods inside the cluster.
- **targetPort:** the named container port on the pods, which maps to 5023.
- **nodePort:** the port opened on every node. Leave it out and OpenShift picks a free one from 30000 to 32767. Set it when an external device or load balancer needs a fixed number.
- **externalTrafficPolicy:** Cluster by default. Section 5 explains when to switch to Local.

---

## 4. Creating and Checking a NodePort

```bash
oc apply -f gps-ingest-svc.yaml
oc get svc gps-ingest -n fleet
oc get nodes -l node-role.kubernetes.io/worker -o wide
```

*Apply the Service, read its ports, then list worker node IPs.*

On Parth's OpenShift 4.18 bare metal cluster the output looks like this; columns on the right of the node list are trimmed.

```plaintext
service/gps-ingest created
NAME         TYPE       CLUSTER-IP     EXTERNAL-IP   PORT(S)          AGE
gps-ingest   NodePort   172.30.112.9   <none>        5023:31523/TCP   4s
NAME       STATUS   ROLES    AGE    VERSION   INTERNAL-IP
worker-1   Ready    worker   210d   v1.31.6   10.20.4.11
worker-2   Ready    worker   210d   v1.31.6   10.20.4.12
worker-3   Ready    worker   210d   v1.31.6   10.20.4.13
worker-4   Ready    worker   210d   v1.31.6   10.20.4.14
```

Read `5023:31523/TCP` as "port 5023 on the ClusterIP, port 31523 on every node". Now test from a machine outside the cluster that can reach the node network, such as a jump host.

```bash
for ip in 10.20.4.11 10.20.4.12 10.20.4.13 10.20.4.14; do nc -vz -w 2 "$ip" 31523; done
```

*nc -z only checks that the TCP port accepts a connection. -w 2 gives up after two seconds.*

On an Ubuntu 24.04 jump host the output looks like this. Every node answers, including any node that runs no gps-ingest pod.

```plaintext
Connection to 10.20.4.11 31523 port [tcp/*] succeeded!
Connection to 10.20.4.12 31523 port [tcp/*] succeeded!
Connection to 10.20.4.13 31523 port [tcp/*] succeeded!
Connection to 10.20.4.14 31523 port [tcp/*] succeeded!
```

---

## 5. How a Packet Travels, and Traffic Policy

On OpenShift 4 the NodePort is handled by OVN-Kubernetes. External traffic enters the node through the `br-ex` bridge, where the node's OVN gateway router matches the port and rewrites the destination to a ready pod. That pod may live on the same node or on another one.

![Packet path in two rows. First row: a GPS tracker sends TCP to port 5023, an external HAProxy picks a healthy node, and the packet reaches any worker node at 10.20.4.12 port 31523, highlighted in yellow. Second row: the OVN gateway on br-ex does DNAT to a pod IP, also in yellow, and the gps-ingest pod listening on 5023 receives it, shown in black as the outcome.](../images/openshift-nodeport/1796025790026-560706820.png)

*Clients hit the load balancer, the load balancer hits any node, and OVN finds a pod.*

What happens next depends on `externalTrafficPolicy`.

![Decision from the top. A packet hits a node on the NodePort, shown in black. With the Cluster policy, the default, it can go to any pod in the cluster, and the source IP becomes the node's IP. With the Local policy, highlighted in yellow, it goes only to pods on this node and the client IP is kept, also in yellow. Under Local, if there is no local pod, the packet is dropped, shown in grey.](../images/openshift-nodeport/1796025790809-888668455.png)

*Cluster spreads load but hides the client IP. Local keeps the client IP but needs smart health checks.*

|  | Cluster (default) | Local |
|---|---|---|
| Which pods can serve | Any ready pod on any node | Only ready pods on the receiving node |
| Client source IP seen by the pod | Replaced with a node IP when forwarded | Preserved |
| Node with no matching pod | Still forwards traffic | Drops the traffic |
| Load spread | Even across pods | Can be uneven if pods are uneven across nodes |
| Needs | Nothing extra | Load balancer health checks per node |

Parth needed the trackers' real IPs to block a batch of cloned devices, so the final setup used Local. The HAProxy health checks then removed nodes without a gps-ingest pod automatically.

---

## 6. Putting a Load Balancer in Front

Clients should reach a NodePort through a load balancer that knows every node and checks their health. In a data centre that is often a pair of HAProxy VMs sharing a virtual IP, or an F5 appliance. This is the HAProxy config Parth used.

```plaintext
defaults
    mode tcp
    timeout connect 5s
    timeout client 10m
    timeout server 10m

frontend gps_in
    bind :5023
    default_backend ocp_nodeport

backend ocp_nodeport
    balance roundrobin
    option tcp-check
    server worker-1 10.20.4.11:31523 check inter 2s fall 2 rise 2
    server worker-2 10.20.4.12:31523 check inter 2s fall 2 rise 2
    server worker-3 10.20.4.13:31523 check inter 2s fall 2 rise 2
    server worker-4 10.20.4.14:31523 check inter 2s fall 2 rise 2
```

*haproxy.cfg on the external load balancer VMs. Trackers connect to the VIP on 5023; HAProxy spreads them over the nodes on 31523.*

- **check inter 2s fall 2:** a node that fails two TCP checks in a row, about four seconds, is taken out.
- **rise 2:** it comes back only after two good checks, so a rebooting node does not flap.
- **timeout client 10m:** trackers keep long lived connections, so short timeouts would cut them.

If you ever need ports outside 30000 to 32767, OpenShift lets a cluster admin widen the range. It can only be expanded, never shrunk, and your firewalls must allow the new ports to the nodes.

```bash
oc patch network.config.openshift.io cluster --type=merge \
  -p '{"spec":{"serviceNodePortRange":"30000-33000"}}'
```

```plaintext
network.config.openshift.io/cluster patched
```

---

## 7. Parth's Outage, Replayed Properly

1. **Stop pointing at one node:** trackers get a DNS name that resolves to the HAProxy virtual IP on port 5023.
2. **Add every worker:** HAProxy lists all four worker IPs on 31523 with TCP health checks.
3. **Keep client IPs:** set `externalTrafficPolicy: Local` and run gps-ingest as three replicas spread across nodes.
4. **Open the firewall:** allow 31523 from the HAProxy VMs to the worker network only, not from the internet.
5. **Rehearse an upgrade:** drain worker-2 with `oc adm drain worker-2 --ignore-daemonsets --delete-emptydir-data` and watch HAProxy mark it down.

> 💡 **What the rehearsal showed**
> 
> When worker-2 drained, HAProxy took it out within four seconds, trackers reconnected to the other nodes on their next 30 second cycle, and the dispatch map never went blank. The same NodePort, used properly, survived the event that caused a 35 minute outage.

The next real upgrade rebooted all four workers one by one over two hours. Zero trucks went missing from the map.

---

## 8. Common Myths

**✅ Pros**

- Reality: the port is open on every node, whether or not a pod runs there.
- Reality: production clients should go through a load balancer that health checks all nodes.
- Reality: OpenShift picks from 30000 to 32767 and an admin can widen the range.
- Reality: with the default Cluster policy the pod sees a node IP, not the client.

**❌ Cons**

- Myth: a NodePort only works on the node where the pod is running.
- Myth: giving clients one node IP is fine for production.
- Myth: you can pick any port such as 443 as a nodePort.
- Myth: NodePort always shows the real client IP to your app.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Clients pointed at one node IP | A drain or reboot cuts every client off | Use a load balancer or DNS over all nodes |
| Using NodePort for normal web apps | Odd ports, no host routing, no shared TLS | Use a Route for HTTP and HTTPS |
| Local policy without health checks | Nodes with no pod silently drop traffic | Health check each node on the NodePort |
| Opening the range to the internet | Every NodePort on every node is exposed | Allow only the load balancer's IPs |
| Letting OpenShift pick the port, then hard coding it | Recreating the Service changes the number | Set nodePort explicitly when outsiders depend on it |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a NodePort Service? | ClusterIP plus a port in 30000 to 32767 opened on every node |
| When would you use it on OpenShift? | Raw TCP or UDP on bare metal, external F5 or HAProxy; Routes for HTTP |
| Cluster vs Local traffic policy? | Cluster spreads load and hides client IP; Local keeps it but drops on nodes without pods |
| A node is drained and clients fail. Why? | Clients used one node IP; put a health checked load balancer in front |
| Can you change the NodePort range? | Yes, serviceNodePortRange in network.config, expand only, update firewalls |

#### A weak answer and a strong one

> NodePort exposes a Service on a port of the node so you can access it from outside.

> A NodePort is a ClusterIP Service that also opens one port from 30000 to 32767 on every node, so any node forwards to a ready pod. On OpenShift I use Routes for HTTP and keep NodePort for raw TCP on bare metal, always behind a load balancer with per node health checks. If the app needs the client IP, I set externalTrafficPolicy to Local and let the health checks skip nodes without pods.

The strong answer covers every node, the port range, when to choose it over a Route, and the traffic policy trade off. Mentioning the load balancer shows production thinking.

---

## 11. Try This Today

Use OpenShift Local on your laptop, which is free with a Red Hat developer account.

- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24`.
- **Expose:** `oc expose deployment/web --type=NodePort --port=8080`, then `oc get svc web` and note the node port.
- **Find the node IP:** `oc get nodes -o wide` and copy the INTERNAL-IP.
- **Test from the node:** `oc debug node/<node-name> -- chroot /host curl -s -o /dev/null -w '%{http_code}\n' http://<internal-ip>:<node-port>` should print 200.
- **Compare policies:** patch `externalTrafficPolicy` to Local and read the change in `oc describe svc web`.

---

## 12. Key Takeaways

- A NodePort is a ClusterIP Service plus one port from 30000 to 32767 opened on every node.
- Any node accepts the connection and OVN-Kubernetes forwards it to a ready pod.
- On OpenShift, use Routes for HTTP and keep NodePort for raw TCP or UDP and external load balancers.
- Never give clients a single node IP; put a health checked load balancer in front of all nodes.
- externalTrafficPolicy Local keeps the client IP but drops traffic on nodes without a local pod.
- Next up is **LoadBalancer**, which asks a cloud provider or MetalLB to create the external load balancer for you.
