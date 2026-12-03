# Headless Service

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-headless-service

Advik was a backend engineer at a logistics company in Gurugram that planned delivery routes for about 1,800 drivers every morning. A gRPC service called `route-optimizer` ran as 6 pods behind a normal ClusterIP Service, and a dispatcher service with 2 replicas called it thousands of times a minute.

Every day at 9 AM, when drivers started their routes, the dashboards showed something strange. Two optimizer pods sat at 95% CPU while the other four were almost idle. The p99 latency went from 180 milliseconds to 2.4 seconds, and drivers waited at the warehouse gate for their route lists. The autoscaler helpfully added four more pods, and those new pods received exactly zero requests.

Advik spent a whole evening convinced that Kubernetes load balancing was broken. It was not. The answer was a Service that does not load balance at all, and that is what this lesson is about.

![Map of this topic. A black header node reads Headless Service and points to six parts in a dashed box. What it is, clusterIP None. gRPC and long connections, client side balancing. What DNS returns, every ready pod IP. StatefulSets, stable pod DNS names. Your first manifest, and EndpointSlices. Interview questions, what they really ask.](../images/kubernetes-headless-service/1796028948909-383803684.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Headless Service Is

> 💡 **In one line**
> 
> A headless Service is a Service with `clusterIP: None`, so it gets no virtual IP and no kube-proxy load balancing; instead, cluster DNS returns the IP addresses of the ready pods behind it, and the client decides which pod to talk to.

A normal ClusterIP Service puts a virtual IP in front of your pods. Clients connect to that one IP, and kube-proxy rules on each node pick a backend pod. That is great for most apps, because clients never need to know how many pods exist.

Some clients do want to know. A database cluster needs to find each of its peers by name. A gRPC client wants to spread requests across all pods itself. Headless Services exist for these cases. Kubernetes still tracks the matching pods in EndpointSlices and still publishes DNS records, it just skips the virtual IP in the middle.

> A ClusterIP Service gives you a receptionist. A headless Service gives you the staff directory.

---

## 2. What DNS Returns: ClusterIP vs Headless

![Comparison of two lookups. A black node at the top shows a pod looking up route-optimizer.logistics. On the left, a ClusterIP Service where DNS returns one virtual IP, then kube-proxy picks a pod once per connection. On the right, in yellow, a headless Service where DNS returns all pod IPs, then the client picks pods and balances by itself, also in yellow.](../images/kubernetes-headless-service/1796028949904-23164342.png)

*Same name, very different answers.*

From a debug pod in Advik's cluster, the old ClusterIP Service returned one address. Outputs below come from an EKS cluster; your IPs will differ.

```bash
kubectl run dnsutils -it --rm --restart=Never -n logistics \
  --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 \
  -- dig +noall +answer route-optimizer.logistics.svc.cluster.local
```

```plaintext
route-optimizer.logistics.svc.cluster.local. 5 IN A 10.100.87.140
pod "dnsutils" deleted
```

After the switch to a headless Service, the same command returned one A record per ready pod.

```plaintext
route-optimizer.logistics.svc.cluster.local. 5 IN A 10.0.12.41
route-optimizer.logistics.svc.cluster.local. 5 IN A 10.0.15.7
route-optimizer.logistics.svc.cluster.local. 5 IN A 10.0.18.233
route-optimizer.logistics.svc.cluster.local. 5 IN A 10.0.21.96
route-optimizer.logistics.svc.cluster.local. 5 IN A 10.0.24.18
route-optimizer.logistics.svc.cluster.local. 5 IN A 10.0.27.150
pod "dnsutils" deleted
```

|  | ClusterIP | Headless with selector | Headless without selector | ExternalName |
|---|---|---|---|---|
| Virtual IP | Yes | No | No | No |
| kube-proxy rules | Yes | No | No | No |
| DNS answer | One A record, the virtual IP | A record per ready pod | Records from EndpointSlices you manage | CNAME to another name |
| Who balances load | kube-proxy, per connection | The client | The client | Nobody |
| Typical use | Most apps | gRPC, StatefulSets, peer discovery | Custom endpoints | Aliases for outside names |

---

## 3. Your First Headless Service

```yaml
apiVersion: v1
kind: Service
metadata:
  name: route-optimizer
  namespace: logistics
spec:
  clusterIP: None
  selector:
    app: route-optimizer
  ports:
    - name: grpc
      port: 50051
      targetPort: 50051
      protocol: TCP
```

*The only difference from a normal Service is `clusterIP: None`.*

- **clusterIP: None:** makes the Service headless. The type stays ClusterIP.
- **selector:** Kubernetes still finds matching pods and lists them in EndpointSlices, which CoreDNS reads.
- **ports:** with a headless Service no port translation happens, so clients connect to the pod port directly. Keep port and targetPort the same to avoid confusion.

```bash
kubectl apply -f route-optimizer-svc.yaml
kubectl get svc route-optimizer -n logistics
kubectl get endpointslices -n logistics -l kubernetes.io/service-name=route-optimizer
```

```plaintext
NAME              TYPE        CLUSTER-IP   EXTERNAL-IP   PORT(S)     AGE
route-optimizer   ClusterIP   None         <none>        50051/TCP   8s
NAME                    ADDRESSTYPE   PORTS   ENDPOINTS                                      AGE
route-optimizer-7x2kq   IPv4          50051   10.0.12.41,10.0.15.7,10.0.18.233 + 3 more...   8s
```

> **Note**
> 
> You cannot turn an existing ClusterIP Service into a headless one in place. The clusterIP field is immutable, so the API server rejects the change. Create a new Service with a new name, or delete and recreate the old one during a quiet window.

---

## 4. Why gRPC and Long Lived Connections Need It

Here is what actually happened to Advik. gRPC runs over HTTP/2, which keeps one connection open and sends thousands of requests over it. kube-proxy balances *connections*, not requests. Each of the 2 dispatcher replicas opened one connection to the ClusterIP, kube-proxy sent each one to some pod, and from then on every request rode those two connections to the same two pods. New pods never got a connection, so they never got traffic.

The fix is client side load balancing. With a headless Service, the gRPC client resolves the name, gets every pod IP, and keeps a connection to each one.

![gRPC client side balancing in two rows. First row: the gRPC client uses a dns:/// target. The headless lookup, in yellow, returns 6 pod IPs. The client opens one subchannel to every pod. Second row: the round_robin policy, in yellow, spreads every RPC across the subchannels. The server sets a max connection age and closes connections after 5 minutes. The client then re-resolves DNS, in black, so new pods get traffic.](../images/kubernetes-headless-service/1796028950783-352648287.png)

*Headless DNS gives the client the list; round_robin and connection age keep it fresh.*

```python
import grpc

channel = grpc.insecure_channel(
    "dns:///route-optimizer.logistics.svc.cluster.local:50051",
    options=[("grpc.lb_policy_name", "round_robin")],
)
```

*Client side: the dns:/// scheme resolves every A record, and round_robin sends each RPC to the next pod.*

```python
from concurrent import futures

import grpc

server = grpc.server(
    futures.ThreadPoolExecutor(max_workers=16),
    options=[
        ("grpc.max_connection_age_ms", 300000),
        ("grpc.max_connection_age_grace_ms", 30000),
    ],
)
server.add_insecure_port("[::]:50051")
```

*Server side: closing connections after 5 minutes makes clients reconnect and re-resolve DNS, so scaled up pods join the rotation.*

Without the max connection age, many gRPC clients only re-resolve when a connection breaks, so new pods would still wait a long time for traffic. A service mesh such as Istio or Linkerd is the other common answer, because its proxies balance per request without code changes.

A quick way to confirm the problem in your own cluster is to compare pod CPU with `kubectl top pods` and count the client replicas. If the number of hot pods matches the number of client pods, connection pinning is almost always the reason. Plain HTTP/1.1 clients with keep alive can show the same pattern, only less extreme, because they also reuse connections.

---

## 5. Headless Services and StatefulSets

The other big use is StatefulSets. A StatefulSet names its pods `redis-0`, `redis-1`, `redis-2`, and its `serviceName` field points to a headless Service. Together they give each pod a stable DNS name.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: redis
  namespace: cache
spec:
  clusterIP: None
  selector:
    app: redis
  ports:
    - name: redis
      port: 6379
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: redis
  namespace: cache
spec:
  serviceName: redis
  replicas: 3
  selector:
    matchLabels:
      app: redis
  template:
    metadata:
      labels:
        app: redis
    spec:
      containers:
        - name: redis
          image: redis:7.4
          ports:
            - name: redis
              containerPort: 6379
```

*serviceName must match the headless Service name.*

Each pod now has its own record in the form `<pod>.<service>.<namespace>.svc.cluster.local`. If `redis-1` is rescheduled and gets a new IP, the name stays the same and DNS follows the new IP.

```bash
kubectl run dnsutils -it --rm --restart=Never -n cache \
  --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 \
  -- dig +noall +answer SRV _redis._tcp.redis.cache.svc.cluster.local
```

*SRV records list every pod's DNS name and port for a named port.*

```plaintext
_redis._tcp.redis.cache.svc.cluster.local. 5 IN SRV 0 33 6379 redis-0.redis.cache.svc.cluster.local.
_redis._tcp.redis.cache.svc.cluster.local. 5 IN SRV 0 33 6379 redis-1.redis.cache.svc.cluster.local.
_redis._tcp.redis.cache.svc.cluster.local. 5 IN SRV 0 33 6379 redis-2.redis.cache.svc.cluster.local.
pod "dnsutils" deleted
```

> 💡 **Why databases want not ready pods in DNS**
> 
> By default DNS lists only ready pods. A database cluster that is bootstrapping often needs to find its peers before any of them is ready, which is a chicken and egg problem. Setting `publishNotReadyAddresses: true` on the headless Service publishes every pod, ready or not, so members can find each other and form the cluster. Keep a separate normal Service for client traffic so clients only reach ready pods.

---

## 6. Advik's Peak Hour, Fixed Properly

1. **Prove the cause:** `kubectl top pods -n logistics` showed 2 hot pods, matching the 2 dispatcher replicas.
2. **Create a headless Service:** `route-optimizer-headless` with `clusterIP: None`, alongside the old Service.
3. **Change the client:** the dispatcher used a `dns:///` target with the round_robin policy.
4. **Limit connection age:** the optimizer servers closed connections after 5 minutes with a 30 second grace period.
5. **Roll out and watch:** deploy the dispatcher, then compare CPU across all optimizer pods.
6. **Remove the old path:** once traffic was stable for a week, delete the unused ClusterIP Service.

The next morning all 6 pods sat between 38% and 46% CPU. The p99 latency stayed under 210 milliseconds through the 9 AM rush, and when the autoscaler added two pods at 9:20, both started taking requests within five minutes. The warehouse gate queue disappeared, and the team cut the optimizer's maximum replicas from 10 to 8 because the load was finally spread evenly.

---

## 7. Common Myths

**✅ Pros**

- Reality: headless Services do no load balancing; the client chooses the pod.
- Reality: they are useful for any client that needs pod level addresses, such as gRPC.
- Reality: a headless Service still has a selector, EndpointSlices and DNS records.
- Reality: only ready pods are listed unless you set publishNotReadyAddresses.

**❌ Cons**

- Myth: a headless Service balances load just like ClusterIP, only faster.
- Myth: headless Services are only for StatefulSets and databases.
- Myth: a headless Service has no endpoints, like ExternalName.
- Myth: every pod, even a crashing one, appears in headless DNS.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing a plain HTTP client at a headless name | It picks one IP and may stick to that pod for a long time | Use a normal ClusterIP unless the client balances itself |
| Editing clusterIP to None on a live Service | The API server rejects it because the field is immutable | Create a new headless Service and switch clients |
| Different port and targetPort on a headless Service | Clients connect to the wrong port, since nothing translates | Keep port and targetPort the same |
| StatefulSet serviceName not matching the Service | Pods get no stable per pod DNS names | Make serviceName equal to the headless Service name |
| gRPC round_robin without connection age | New pods wait a long time for traffic | Set max connection age on the server |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a headless Service? | clusterIP None, no virtual IP or kube-proxy, DNS returns ready pod IPs |
| Why do StatefulSets need one? | serviceName gives each pod a stable name like redis-0.redis.cache.svc.cluster.local |
| Why does gRPC load balance badly behind ClusterIP? | HTTP/2 reuses connections, kube-proxy balances per connection |
| What does publishNotReadyAddresses do? | Publishes pods that are not ready yet, used for peer discovery |
| Headless vs ExternalName? | Headless lists pod IPs from EndpointSlices, ExternalName returns a CNAME |

#### A weak answer and a strong one

> A headless Service is a Service without an IP, used for StatefulSets.

> A headless Service sets clusterIP to None, so there is no virtual IP and kube-proxy ignores it. DNS returns an A record for every ready pod, and with a StatefulSet each pod gets a stable name. I used one to fix gRPC hot spots: HTTP/2 kept two connections pinned to two pods, so we moved to a dns:/// target with round_robin and a max connection age on the server, and CPU evened out across all six pods.

The strong answer covers the mechanism, both main use cases and a real debugging story with numbers. That combination shows the candidate understands why the feature exists, not just its definition.

---

## 10. Try This Today

About 15 minutes on minikube or kind, free on your laptop.

```bash
kubectl create deployment web --image=nginx:1.27 --replicas=3
kubectl expose deployment web --name=web-headless --port=80 --cluster-ip=None
kubectl get svc web-headless
kubectl run dnsutils -it --rm --restart=Never \
  --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 \
  -- dig +noall +answer web-headless.default.svc.cluster.local
```

*kubectl expose accepts --cluster-ip=None to create a headless Service.*

- **Step 1:** run the commands and count the A records; there should be three.
- **Step 2:** run `kubectl scale deployment web --replicas=5` and repeat the dig. Two more IPs appear.
- **Step 3:** expose the same Deployment as a normal ClusterIP Service named web-normal and compare its dig output.
- **Step 4:** apply the redis StatefulSet from section 5 and look up `redis-0.redis.cache.svc.cluster.local`.

---

## 11. Key Takeaways

- A headless Service sets `clusterIP: None`, so there is no virtual IP and no kube-proxy load balancing.
- DNS for a headless Service returns one A record per ready pod, read from EndpointSlices.
- gRPC and other long connection clients need client side balancing, so use headless DNS with round_robin and a max connection age.
- StatefulSets use a headless Service through `serviceName` to give each pod a stable DNS name.
- `publishNotReadyAddresses` helps peers discover each other before they are ready.
- Next up is **Service Discovery**, which ties together DNS names, environment variables and EndpointSlices to show how pods find each other across the whole cluster.
