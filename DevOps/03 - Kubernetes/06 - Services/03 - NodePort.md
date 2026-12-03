# NodePort

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-nodeport

Charvi ran the small platform team at a logistics company in Chennai. The company had its own Kubernetes cluster built with kubeadm on four VMs in the office data centre: one control plane and three workers, 192.168.10.11 to 192.168.10.13. The warehouse had 40 handheld scanners that loaded a parcel tracking dashboard, and the dashboard now ran as three pods in the cluster.

There was no cloud load balancer to ask for. Charvi created a **NodePort** Service on port 30080 and put `http://192.168.10.11:30080` into every scanner. It worked for three weeks. Then the infra team patched the workers one by one, and wk-1 was drained and rebooted at 6:10 AM, right as the morning shift began. Every scanner pointed at the one node that was down. For 25 minutes nobody could scan, and about 1,200 parcels missed the first truck to Coimbatore.

The tracker pods on wk-2 and wk-3 were healthy the whole time. NodePort had done its job; the setup around it was the problem. This topic shows how NodePort really works and how to use it without a single point of failure.

![Map of this topic. A black header node reads NodePort. It points to a dashed box with six parts in two rows: a port on every node from 30000 to 32767. Three ports in one Service, nodePort, port and targetPort. How a packet flows, any node to any pod. Traffic policy, Cluster or Local. A load balancer in front, HAProxy and health checks. Interview questions, what they really ask.](../images/kubernetes-nodeport/1796028905286-386550558.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What NodePort Is

> 💡 **In one line**
> 
> A NodePort Service is a ClusterIP Service that also opens the same fixed port, from 30000 to 32767 by default, on every node in the cluster, so anything that can reach a node IP can reach the pods behind it.

NodePort builds on ClusterIP rather than replacing it. The Service still gets a ClusterIP and a DNS name, and pods inside the cluster keep using those. What NodePort adds is a door on every node. Send a request to any node's IP on that port and kube-proxy forwards it to a ready pod, even if that pod lives on a different node.

The port range is set on the API server with `--service-node-port-range`. Most clusters keep the default. It is deliberately high so it never clashes with ports like 22, 80 or 443 that the node itself may use.

> ClusterIP is a door inside the building. NodePort puts the same door on every outside wall.

---

## 2. Three Ports in One Service

Here is the tracker Service Charvi wrote. A NodePort manifest carries three port numbers, and each describes a different hop.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: tracker
  namespace: warehouse
spec:
  type: NodePort
  selector:
    app: tracker
  ports:
    - name: http
      protocol: TCP
      nodePort: 30080
      port: 80
      targetPort: 8080
```

*tracker-svc.yaml*

| Field | Who uses it | Value here |
|---|---|---|
| nodePort | Clients outside the cluster, on any node IP | 30080 |
| port | Pods inside the cluster, on the ClusterIP | 80 |
| targetPort | The container that finally gets the request | 8080 |

If you leave `nodePort` out, Kubernetes picks a free one from the range. Random picks come mostly from the upper part of the range, so fixed ports chosen near 30000 are less likely to clash. Pick a fixed port only when something outside the cluster, like a load balancer or a firewall rule, needs to know it.

---

## 3. How a Packet Flows Through a Node

The surprising part for most people: a node does not need a matching pod to accept NodePort traffic. With the default settings, every node answers and forwards.

![Path of one request, top to bottom. A warehouse scanner opens 192.168.10.11 port 30080. Node wk-1 receives it, but there is no tracker pod on it. kube-proxy rules on wk-1, in yellow, pick a pod and apply DNAT and SNAT. The packet goes via the pod network to node wk-2. The tracker pod, in black, answers on port 8080.](../images/kubernetes-nodeport/1796028906297-789657627.png)

*Any node accepts the request and forwards it to a ready pod, wherever it runs.*

- **DNAT:** the destination changes from node IP and 30080 to pod IP and 8080, exactly as with a ClusterIP.
- **SNAT:** when the pod is on another node, the source is changed to the receiving node's IP so the reply comes back the same way. The pod sees wk-1's IP, not the scanner's.
- **Extra hop:** the request crossed from wk-1 to wk-2. On busy systems that hop adds a little latency and cross node traffic.

---

## 4. Creating and Testing a NodePort

The outputs below are from Charvi's kubeadm cluster running Kubernetes 1.33 on Ubuntu 24.04; your names, IPs and versions will differ.

```bash
kubectl apply -f tracker-svc.yaml
kubectl get svc tracker -n warehouse
kubectl get nodes -o wide
```

```plaintext
service/tracker created
NAME      TYPE       CLUSTER-IP     EXTERNAL-IP   PORT(S)        AGE
tracker   NodePort   10.104.27.9    <none>        80:30080/TCP   5s
NAME   STATUS   ROLES           AGE   VERSION   INTERNAL-IP     EXTERNAL-IP   OS-IMAGE             KERNEL-VERSION     CONTAINER-RUNTIME
cp-1   Ready    control-plane   92d   v1.33.4   192.168.10.10   <none>        Ubuntu 24.04.2 LTS   6.8.0-71-generic   containerd://1.7.27
wk-1   Ready    <none>          92d   v1.33.4   192.168.10.11   <none>        Ubuntu 24.04.2 LTS   6.8.0-71-generic   containerd://1.7.27
wk-2   Ready    <none>          92d   v1.33.4   192.168.10.12   <none>        Ubuntu 24.04.2 LTS   6.8.0-71-generic   containerd://1.7.27
wk-3   Ready    <none>          92d   v1.33.4   192.168.10.13   <none>        Ubuntu 24.04.2 LTS   6.8.0-71-generic   containerd://1.7.27
```

`80:30080/TCP` reads as ClusterIP port 80, node port 30080. Now test every worker from a machine on the office network.

```bash
for ip in 192.168.10.11 192.168.10.12 192.168.10.13; do
  printf '%s ' "$ip"
  curl -s -o /dev/null -w '%{http_code}\n' --max-time 3 "http://$ip:30080/healthz"
done
```

*Every node should answer, whether or not it runs a tracker pod.*

```plaintext
192.168.10.11 200
192.168.10.12 200
192.168.10.13 200
```

#### Two errors you will meet

```plaintext
The Service "tracker" is invalid: spec.ports[0].nodePort: Invalid value: 30080: provided port is already allocated

The Service "tracker" is invalid: spec.ports[0].nodePort: Invalid value: 8080: provided port is not in the valid range. The range of valid ports is 30000-32767
```

The first means another Service in the cluster already holds that node port. The second means the number is outside the configured range.

---

## 5. externalTrafficPolicy: Cluster or Local

One field decides whether every node answers and whether the pod sees the real client IP.

![Decision on externalTrafficPolicy. A black node reads externalTrafficPolicy. One branch is Cluster, the default, which leads to every node answers and the client IP is lost. The other branch, in yellow, is Local, only nodes with a pod, which leads to the client IP is kept and empty nodes drop traffic.](../images/kubernetes-nodeport/1796028908756-283056482.png)

*Cluster favours availability. Local favours the real client IP and one fewer hop.*

|  | Cluster (default) | Local |
|---|---|---|
| Which nodes answer | Every node | Only nodes running a ready pod |
| Client source IP at the pod | Replaced by a node IP | Kept as the real client IP |
| Extra hop between nodes | Possible | Never |
| Load spread | Even across pods | Even across nodes, so uneven if pods are uneven |
| What the load balancer must do | Health check any node | Health check each node so empty ones are skipped |

```yaml
apiVersion: v1
kind: Service
metadata:
  name: tracker
  namespace: warehouse
spec:
  type: NodePort
  externalTrafficPolicy: Local
  selector:
    app: tracker
  ports:
    - name: http
      nodePort: 30080
      port: 80
      targetPort: 8080
```

*Switch to Local only when the app needs the real client IP, for example for audit logs or rate limits.*

---

## 6. Putting a Load Balancer in Front

A NodePort is not meant to be handed to users as a single node IP. In front of it you put something that knows all the nodes and checks their health. In an office data centre that is often HAProxy or a hardware load balancer on a virtual IP. Here is the HAProxy config Charvi used on HAProxy 2.8.

```plaintext
frontend tracker_front
    bind 192.168.10.50:80
    mode http
    default_backend tracker_nodes

backend tracker_nodes
    mode http
    balance roundrobin
    option httpchk GET /healthz
    server wk-1 192.168.10.11:30080 check inter 2s fall 2 rise 2
    server wk-2 192.168.10.12:30080 check inter 2s fall 2 rise 2
    server wk-3 192.168.10.13:30080 check inter 2s fall 2 rise 2
```

*/etc/haproxy/haproxy.cfg, the tracker part only. Check it with haproxy -c -f /etc/haproxy/haproxy.cfg before reloading.*

- **bind:** the stable address scanners use, 192.168.10.50 on port 80.
- **option httpchk:** sends `GET /healthz` to each node port every 2 seconds.
- **fall 2 rise 2:** a node is removed after 2 failed checks and added back after 2 good ones, so a rebooting node drops out in about 4 seconds.

The node firewall must also allow the range from the load balancer. On Ubuntu nodes using ufw that is one rule.

```bash
sudo ufw allow from 192.168.10.50 to any port 30000:32767 proto tcp
```

> **Note**
> 
> This load balancer in front of every node's NodePort is exactly what a cloud provider builds for you automatically when you create a Service of type LoadBalancer, the subject of the next topic.

---

## 7. Charvi's Fix, Step by Step

1. **Keep the NodePort:** port 30080 stayed, so nothing in the cluster changed.
2. **Add a virtual IP:** two small HAProxy VMs shared 192.168.10.50 using keepalived, so HAProxy itself was not a single point of failure.
3. **Health check every node:** the backend listed wk-1, wk-2 and wk-3 with `option httpchk GET /healthz`.
4. **Open the firewall:** node ports allowed only from the HAProxy VMs, not from the whole office network.
5. **Repoint the scanners:** all 40 scanners moved to `http://192.168.10.50`, a URL that never names a node.
6. **Rehearse a patch:** `kubectl drain wk-1 --ignore-daemonsets` during the afternoon shift while a scanner refreshed every second. HAProxy marked wk-1 down within 4 seconds and no scan failed.

> 💡 **The real lesson**
> 
> NodePort makes every node a valid entry point. That only helps if clients actually use more than one node. The moment a single node IP is written into a client, the cluster's high availability is gone.

The next patch night came and went. The morning truck to Coimbatore left on time.

---

## 8. Common Myths

**✅ Pros**

- Reality: NodePort still creates a ClusterIP, and pods inside keep using it.
- Reality: any node forwards to a pod elsewhere, unless externalTrafficPolicy is Local.
- Reality: it is fine in production behind a load balancer with health checks, especially on premises.
- Reality: the range can be changed with --service-node-port-range, though most clusters keep the default.

**❌ Cons**

- Myth: NodePort replaces ClusterIP for the Service.
- Myth: only nodes running a matching pod open the port.
- Myth: NodePort is only for labs and should never reach production.
- Myth: NodePort can use any port, such as 80 or 443, out of the box.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Giving clients one node IP | That node's reboot takes the app down | Put a load balancer or DNS with health checks across all nodes |
| Forgetting the node firewall or security group | Requests time out even though the Service is fine | Allow 30000 to 32767 from the load balancer only |
| Hard coding a nodePort already in use | The API rejects the Service as already allocated | Check kubectl get svc -A first or let Kubernetes pick |
| Expecting the real client IP with the default policy | Logs show node IPs, so rate limits hit the wrong source | Use externalTrafficPolicy: Local with per node health checks |
| Opening node ports to the whole internet | Every Service with a NodePort is exposed | Restrict by source and prefer LoadBalancer or Ingress in cloud |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a NodePort Service? | ClusterIP plus a fixed port on every node, default range 30000 to 32767 |
| port vs targetPort vs nodePort? | ClusterIP port, container port, port on every node IP |
| Does a node without the pod answer? | Yes with Cluster policy; it forwards with SNAT. No with Local |
| How do you keep the client IP? | externalTrafficPolicy: Local, with health checks so empty nodes are skipped |
| Would you use NodePort in production? | On premises, behind a load balancer; in cloud, LoadBalancer or Ingress is usually better |

#### A weak answer and a strong one

> NodePort exposes the app on the node's IP and a port so we can access it from outside.

> NodePort is a ClusterIP Service that also opens a fixed port, 30000 to 32767 by default, on every node. kube-proxy on any node forwards to a ready pod, with SNAT if the pod is elsewhere, so the pod loses the client IP unless externalTrafficPolicy is Local. In our on premises cluster we run HAProxy with health checks across all workers so a node reboot never takes the app down.

---

## 11. Try This Today

Free with Docker and kind, about 20 minutes. kind nodes are containers, so you map a node port to your laptop first.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
    extraPortMappings:
      - containerPort: 30080
        hostPort: 30080
        protocol: TCP
```

*kind-nodeport.yaml*

- **Create the cluster:** `kind create cluster --config kind-nodeport.yaml`.
- **Deploy:** `kubectl create deployment tracker --image=nginxinc/nginx-unprivileged:1.27 --replicas=2`.
- **Expose:** `kubectl create service nodeport tracker --tcp=80:8080 --node-port=30080`.
- **Call it:** `curl -i http://localhost:30080` and look for `HTTP/1.1 200 OK`.
- **Break it:** try to create a second Service with `--node-port=30080` and read the error, then try 8080.

---

## 12. Key Takeaways

- NodePort is ClusterIP plus a fixed port, 30000 to 32767 by default, on every node.
- nodePort is for outside clients, port is the ClusterIP port, and targetPort is the container.
- With the default Cluster policy any node forwards to any pod, and the pod loses the client IP.
- externalTrafficPolicy: Local keeps the client IP but needs health checks to skip empty nodes.
- Never give clients a single node IP; put a health checked load balancer in front.
- Next up is **LoadBalancer**, which asks the cloud provider to build that health checked load balancer in front of your nodes automatically.
