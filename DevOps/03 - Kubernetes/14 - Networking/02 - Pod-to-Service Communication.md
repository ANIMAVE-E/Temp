# Pod-to-Service Communication

*Kubernetes › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-to-service-communication

Saanvi was an SRE at a food delivery startup in Bengaluru. On a Friday at 8:40 PM, peak dinner time, checkout started failing. The orders service could not reach the payments service, and in 25 minutes about 3,800 orders failed at the last step. Customers retried, some gave up, and the support channel filled with screenshots of a spinning Pay button.

The cause was embarrassing. Weeks earlier, during another incident, someone had put a payments Pod IP, `10.0.14.203`, straight into the orders ConfigMap as a quick fix. It kept working until that Friday, when the payments team deployed a new version. The old Pods were deleted, the new ones got new IPs, and orders kept calling an address that no longer existed. Saanvi's job was to make sure this could never happen again, and the answer was the right way for a Pod to talk to a Service.

![Map of this topic. A black header node reads Pod-to-Service Communication and points to six parts in a dashed box. Why Services, Pod IPs keep changing. Finding a Service, cluster DNS. ClusterIP to a Pod, kube-proxy rules. Debugging a Service, selector and ports. Saanvi's checkout bug, a hardcoded Pod IP. Interview questions, what they really ask.](../images/kubernetes-pod-to-service-communication/1796029174608-203643340.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod-to-Service Communication Means

> 💡 **In one line**
> 
> Pod-to-Service communication is how a Pod reaches a group of Pods through a stable Service name and virtual IP: cluster DNS turns the name into the ClusterIP, and rules programmed by kube-proxy on every node forward each connection to one ready Pod behind it.

In the last topic you saw that every Pod can reach every other Pod by IP. That works, but Pod IPs are temporary. A Deployment rollout, a node failure or a scale down replaces Pods, and each new Pod gets a new IP. Clients cannot chase those changes themselves.

A **Service** fixes this with two stable things: a DNS name such as `payments.payments.svc.cluster.local` and a **ClusterIP** that never changes for the life of the Service. Behind them, Kubernetes keeps an up to date list of ready Pods. The client always calls the same name, and whichever Pods exist right now receive the traffic.

---

## 2. The Service Object: selector, port and targetPort

Here is the payments Service and the part of its Deployment that matters for traffic. The Service finds Pods by **label selector**, not by name or IP.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: payments
  namespace: payments
spec:
  type: ClusterIP
  selector:
    app: payments
  ports:
    - name: http
      port: 80
      targetPort: http
      protocol: TCP
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payments
  template:
    metadata:
      labels:
        app: payments
    spec:
      containers:
        - name: payments
          image: registry.example.com/payments/api:5.12.0
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: http
            periodSeconds: 5
```

*The Service selects Pods labelled app: payments and forwards port 80 to the container port named http (8080).*

- **selector:** every Pod whose labels match becomes a candidate backend.
- **port:** the port clients call on the Service, here 80.
- **targetPort:** the port on the Pod. Using the port name `http` means you can change the container port later without touching the Service.
- **readinessProbe:** only Pods that pass it receive Service traffic.

On an Amazon EKS cluster the Service looks like this; your IPs will differ.

```bash
kubectl get svc payments -n payments
```

```plaintext
NAME       TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)   AGE
payments   ClusterIP   172.20.88.14   <none>        80/TCP    41d
```

---

## 3. Finding a Service: Cluster DNS

Every cluster runs a DNS server, almost always **CoreDNS**, behind a Service that is still called `kube-dns` in `kube-system`. The kubelet writes each Pod's `/etc/resolv.conf` to point at it.

```bash
kubectl exec -n orders deploy/orders -- cat /etc/resolv.conf
```

```plaintext
search orders.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.20.0.10
options ndots:5
```

The `search` line is why short names work. From a Pod in the `orders` namespace, `payments.payments` is tried as `payments.payments.orders.svc.cluster.local` first, fails, and then matches `payments.payments.svc.cluster.local`.

![DNS lookup from top to bottom. The orders Pod calls payments.payments. Its /etc/resolv.conf adds search domains, with ndots set to 5. The query goes to CoreDNS at 172.20.0.10, in yellow, which answers for cluster.local. The answer is 172.20.88.14, the Service ClusterIP, in black.](../images/kubernetes-pod-to-service-communication/1796029175607-494198142.png)

*DNS only turns the name into the ClusterIP. Picking a Pod happens later, on the node.*

| Name used in the client | Works from | Notes |
|---|---|---|
| payments | Pods in the payments namespace only | Shortest, breaks if the caller moves namespace |
| payments.payments | Any namespace | Service name plus namespace; a good default |
| payments.payments.svc.cluster.local | Any namespace | Fully qualified; clearest in config files |
| PAYMENTS_SERVICE_HOST env var | Pods in the same namespace started after the Service | Older mechanism; prefer DNS |

```bash
kubectl debug -n orders -it orders-5b7c9d6f4-k2m8x --image=nicolaka/netshoot -- nslookup payments.payments
```

```plaintext
Server:		172.20.0.10
Address:	172.20.0.10#53

Name:	payments.payments.svc.cluster.local
Address: 172.20.88.14
```

> **Note**
> 
> With `ndots:5`, a name with fewer than five dots goes through the search list first. Calls to external hosts like `api.razorpay.com` can trigger several useless cluster lookups. A trailing dot, `api.razorpay.com.`, or a lower ndots in the Pod's dnsConfig avoids that.

---

## 4. From ClusterIP to a Pod: kube-proxy and EndpointSlices

The ClusterIP is virtual. No interface owns it and no process listens on it. The **EndpointSlice controller** watches Pods that match the selector and writes their IPs, ports and readiness into EndpointSlice objects. **kube-proxy** on every node watches Services and EndpointSlices and programs kernel rules (iptables, IPVS or nftables) that rewrite traffic for the ClusterIP to a real Pod IP.

```bash
kubectl get endpointslices -n payments -l kubernetes.io/service-name=payments
```

```plaintext
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                           AGE
payments-7xk2d   IPv4          8080    10.0.12.47,10.0.14.211,10.0.21.9    41d
```

![Packet path in two rows. First row, left to right: the orders Pod connects to 172.20.88.14 port 80. Node rules from kube-proxy match the ClusterIP, in yellow. They DNAT the connection to a Pod at 10.0.14.211 port 8080, in yellow. Second row: the Pod network carries it on the same or another node. The payments Pod answers, and conntrack fixes the reply so it appears to come from the ClusterIP, in black.](../images/kubernetes-pod-to-service-communication/1796029176432-138513375.png)

*The Service choice happens on the client's own node, before the packet ever leaves it.*

- **Choice per connection:** each new TCP connection picks a ready endpoint. A client with long lived keep alive connections may stick to one Pod for a long time.
- **Readiness:** a Pod failing its readiness probe is marked not ready in the EndpointSlice and gets no new connections.
- **No endpoints:** if nothing matches, kube-proxy rejects the connection, so the client sees *connection refused* straight away.

| Service option | What it changes | Typical use |
|---|---|---|
| clusterIP: None (headless) | DNS returns Pod IPs directly, no virtual IP | StatefulSets, client side load balancing |
| sessionAffinity: ClientIP | Same client IP goes to the same Pod | Apps that keep session state in memory |
| internalTrafficPolicy: Local | Only endpoints on the caller's node are used | Node level agents, avoiding cross node hops |
| type: ExternalName | DNS returns a CNAME to an outside host | Giving an external database a cluster name |

---

## 5. Debugging a Service That Does Not Answer

Most Service problems are one of four things: the selector matches nothing, the targetPort is wrong, the Pods are not ready, or DNS is failing. Saanvi wrote a small script that checks the first three in one go.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: check-svc.sh NAMESPACE SERVICE}"
svc="${2:?usage: check-svc.sh NAMESPACE SERVICE}"

echo "== Service"
kubectl get svc "$svc" -n "$ns" -o wide
echo "== EndpointSlices"
kubectl get endpointslices -n "$ns" -l "kubernetes.io/service-name=${svc}"
echo "== Pods and labels"
kubectl get pods -n "$ns" --show-labels
```

*check-svc.sh: shows the selector, the endpoints it produced and the labels the Pods really have.*

Run against the staging copy during Saanvi's rollout, it caught a typo before it reached production:

```bash
./check-svc.sh payments payments
```

```plaintext
== Service
NAME       TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)   AGE   SELECTOR
payments   ClusterIP   172.20.41.190   <none>        80/TCP    3m    app=payment
== EndpointSlices
NAME             ADDRESSTYPE   PORTS     ENDPOINTS   AGE
payments-q8r4n   IPv4          <unset>   <unset>     3m
== Pods and labels
NAME                        READY   STATUS    RESTARTS   AGE   LABELS
payments-6f8d9c7b5d-2xkqp   1/1     Running   0          12m   app=payments,pod-template-hash=6f8d9c7b5d
payments-6f8d9c7b5d-9vwtn   1/1     Running   0          12m   app=payments,pod-template-hash=6f8d9c7b5d
```

The Service selected `app=payment`, the Pods were labelled `app=payments`, so the EndpointSlice was empty and every call got connection refused. If endpoints exist but calls still fail, compare the EndpointSlice port with the port the app really listens on, then test DNS with nslookup and a direct Pod IP call to split the problem in half.

---

## 6. Saanvi's Checkout Fix, Done Properly

1. **Remove the Pod IP:** the orders ConfigMap now points at the Service name, never an IP.
2. **Use the namespaced name:** orders and payments live in different namespaces, so the URL uses `payments.payments.svc.cluster.local`.
3. **Name the port:** targetPort refers to `http`, so a container port change cannot silently break the Service.
4. **Gate traffic on readiness:** a readiness probe on `/healthz` keeps starting Pods out of the EndpointSlice.
5. **Check before shipping:** check-svc.sh runs in the pipeline and fails if a Service has zero ready endpoints.
6. **Prove it:** deploy payments during a load test and watch the orders error rate.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: orders-config
  namespace: orders
data:
  PAYMENTS_URL: http://payments.payments.svc.cluster.local
  PAYMENTS_TIMEOUT_MS: "2000"
```

*The orders service now finds payments by Service name.*

The next Friday, the payments team deployed twice during dinner. Pods came and went with new IPs each time, and the orders error rate stayed at zero. Nobody outside the payments team even noticed the deploys.

> 💡 **What changed**
> 
> Saanvi stopped letting clients know anything about individual Pods. Clients know a name, DNS gives a stable IP, and the node forwards to whichever ready Pods exist right now.

---

## 7. Common Myths

**✅ Pros**

- Reality: the ClusterIP is virtual; kernel rules on each node rewrite it to a Pod IP.
- Reality: DNS returns the ClusterIP; the Pod choice happens per connection on the node.
- Reality: ping to a ClusterIP usually fails even when the Service works; test with curl on the real port.
- Reality: Services balance connections, not requests, so long lived connections can stick to one Pod.

**❌ Cons**

- Myth: some server or process listens on the ClusterIP.
- Myth: CoreDNS picks which Pod receives each request.
- Myth: if you cannot ping the Service, it is broken.
- Myth: a Service always spreads every request evenly.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling Pod IPs from config | Calls break on the next deploy or restart | Always call the Service name |
| Selector does not match Pod labels | Empty EndpointSlice, connection refused | Compare the selector with kubectl get pods --show-labels |
| targetPort differs from the container port | Connections reach the Pod but get refused | Use a named port and reference it |
| Short name across namespaces | payments only resolves inside its own namespace | Use payments.payments or the full name |
| No readiness probe | Traffic reaches Pods still starting up | Add a readiness probe on a real health path |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why not call Pods by IP? | Pod IPs change on every replacement; Services give a stable name and ClusterIP |
| How does a Pod resolve a Service name? | resolv.conf search domains, ndots, CoreDNS behind kube-dns, svc.cluster.local |
| What happens to a packet sent to a ClusterIP? | kube-proxy rules on the client node DNAT it to a ready endpoint, conntrack handles replies |
| What are EndpointSlices? | Lists of Pod IPs, ports and readiness per Service, kept by a controller |
| A Service gives connection refused. How do you debug? | Check EndpointSlices, selector vs labels, targetPort, readiness, then DNS |

#### A weak answer and a strong one

> The Pod calls the Service and the Service load balances to the Pods.

> The Pod resolves the Service name through CoreDNS using the search domains in resolv.conf and gets the ClusterIP. That IP is virtual: kube-proxy has programmed rules on the client's node from the Service's EndpointSlices, so the connection is DNATed to one ready Pod and conntrack rewrites the reply. If the selector matches nothing, the slice is empty and clients get connection refused. We once had an outage from a hardcoded Pod IP, and moving to the Service name fixed it for good.

The strong answer walks the real path, DNS then node rules then Pod, and shows the candidate can debug it when it breaks.

---

## 10. Try This Today

About 15 minutes on a free kind or minikube cluster.

- **Deploy:** `kubectl create deployment web --image=nginx --replicas=3` then `kubectl expose deployment web --port=80`.
- **Look at the plumbing:** `kubectl get svc web` and `kubectl get endpointslices -l kubernetes.io/service-name=web`.
- **Call it by name:** `kubectl run t --rm -it --image=nicolaka/netshoot -- curl -s -o /dev/null -w '%{http_code}\n' http://web` should print 200.
- **Break it:** `kubectl set selector svc web app=wrong`, repeat the curl and the EndpointSlice check, and watch connection refused and empty endpoints.
- **Fix it:** set the selector back to `app=web` and confirm the endpoints return.

---

## 11. Key Takeaways

- Pods should call Services by name, never by Pod IP, because Pod IPs change on every replacement.
- CoreDNS turns the Service name into a stable ClusterIP, helped by the search domains in resolv.conf.
- kube-proxy rules on the client's node rewrite the ClusterIP to one ready Pod from the EndpointSlices.
- Empty endpoints mean connection refused; check the selector, labels, targetPort and readiness first.
- Use the namespaced name across namespaces and named ports to keep Services robust.
- Next up is **Service-to-Service Communication**, which looks at how whole microservices find and call each other across namespaces in a real cluster.
