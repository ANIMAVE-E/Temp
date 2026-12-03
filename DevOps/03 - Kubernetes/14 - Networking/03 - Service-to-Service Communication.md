# Service-to-Service Communication

*Kubernetes › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-service-to-service-communication

Advik worked as a platform engineer at a food delivery startup in Hyderabad. The product ran as 14 microservices on an Amazon EKS cluster: order, payment, restaurant, rider, notification and the rest. On a Friday afternoon the payments team moved their service into its own `payments` namespace so they could have separate access rules. The change went out at 4 PM, the dashboards stayed green, and everyone went home.

At 7:40 PM the dinner rush started and orders began failing. The order service logs were full of one line: `Could not resolve host: payment`. The order service still called `http://payment:8080`, a short name that only works inside the same namespace. Worse, a few order Pods that did reach payment through an old cached address hung for 30 seconds on every slow call, so worker threads piled up and healthy requests queued behind them. In 22 minutes about 1,140 orders failed, worth roughly ₹6 lakh. Advik fixed the name in eight minutes, but nobody on the team fully understood how one Service talks to another.

![Map of this topic. A black header node reads Service-to-Service Communication and points to six parts. How one call travels, through DNS, ClusterIP and kube-proxy. Names across namespaces, short name versus FQDN. Timeouts and retries, stopping slow chains early. Testing from a Pod with exec, curl and EndpointSlices. Advik at work, the dinner rush failures. And interview questions, what they really ask.](../images/kubernetes-service-to-service-communication/1796028747096-714699658.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Service-to-Service Communication Means

> 💡 **In one line**
> 
> Service-to-Service communication is one workload inside a Kubernetes cluster calling another workload through the other workload's Service name, which cluster DNS turns into a stable virtual IP that kube-proxy forwards to a ready Pod.

Pods come and go. A Deployment rollout replaces every Pod, a node failure moves Pods to another machine, and each new Pod gets a new IP address. So no Service should ever call another Pod by IP. Instead each workload sits behind a **Service**, a stable name and a stable **ClusterIP**. Callers use the name, and Kubernetes works out which Pod actually answers.

In a microservice system every service is both a client and a server. The order service is a server for the mobile app and a client of payment, restaurant and notification. Each hop is the same pattern repeated: resolve a name, send to a ClusterIP, land on a Pod.

---

## 2. How One Call Travels

Follow one request from an order Pod to a payment Pod. Four things happen, and knowing them tells you where to look when a call fails.

![Path of one Service call in two rows. Top row: the Order Pod calls payment.payments, CoreDNS returns the ClusterIP, and the ClusterIP is highlighted in yellow as a virtual address. Bottom row: kube-proxy rules, also yellow, rewrite the destination with DNAT to one ready Pod, and the Payment Pod at 10.244.2.9 port 8080 answers, shown in black as the final outcome.](../images/kubernetes-service-to-service-communication/1796028747960-473546661.png)

*The ClusterIP is not a real machine. Rules on every node rewrite it to a real Pod IP.*

1. **Name lookup:** the app asks the resolver for `payment.payments`. The Pod's `/etc/resolv.conf` points at the cluster DNS Service, which CoreDNS serves.
2. **Answer:** CoreDNS replies with the Service ClusterIP, for example `10.96.142.77`.
3. **Forwarding:** the packet leaves the Pod for that ClusterIP. Rules that kube-proxy programmed on the node (iptables, IPVS or nftables mode) pick one ready endpoint and rewrite the destination to its Pod IP.
4. **Reply:** the payment Pod answers, and connection tracking on the node rewrites the reply so the caller sees it coming from the ClusterIP.

Only Pods that pass their readiness probe appear as ready endpoints, so every called Service needs a correct probe.

---

## 3. Services, Ports and DNS Names Across Namespaces

Here is the payment side. The Service selects Pods by label and uses a named port, so the container port can change without touching callers.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: payment
  namespace: payments
spec:
  selector:
    app: payment
  ports:
    - name: http
      port: 8080
      targetPort: http
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payment
  template:
    metadata:
      labels:
        app: payment
    spec:
      containers:
        - name: payment
          image: registry.example.com/payment:2.4.1
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: http
            periodSeconds: 5
            failureThreshold: 2
```

*`targetPort: http` refers to the container port by name. The readiness probe keeps a Pod out of the Service until `/healthz` returns success.*

Every Service gets a DNS name of the form `<service>.<namespace>.svc.cluster.local`. Inside a Pod, the search list lets you shorten it. Look at the resolver file in an order Pod. On a kind cluster the output looks like this; the nameserver IP differs on EKS, AKS and GKE.

```bash
kubectl exec -n orders deploy/order -- cat /etc/resolv.conf
```

```plaintext
search orders.svc.cluster.local svc.cluster.local cluster.local
nameserver 10.96.0.10
options ndots:5
```

The first search entry is the Pod's own namespace. That is exactly why `payment` worked before the move and failed after: the resolver tried `payment.orders.svc.cluster.local`, which no longer existed.

| Name the caller uses | Resolves when | Good for |
|---|---|---|
| payment | Caller is in the same namespace | Calls inside one team's namespace |
| payment.payments | Always, from any namespace | Short cross namespace calls |
| payment.payments.svc | Always, from any namespace | Rarely used middle form |
| payment.payments.svc.cluster.local | Always, with the default cluster domain | Config shared across many teams |
| payment.payments.svc.cluster.local. (trailing dot) | Always, skips the search list | Cutting extra DNS lookups on hot paths |

Kubernetes also injects environment variables such as `PAYMENT_SERVICE_HOST` for Services in the same namespace, but only for Services that existed before the Pod started. DNS has no such ordering problem, so prefer DNS names and pass them in through config.

```yaml
env:
  - name: PAYMENT_URL
    value: "http://payment.payments.svc.cluster.local:8080"
  - name: PAYMENT_CONNECT_TIMEOUT_MS
    value: "1000"
  - name: PAYMENT_READ_TIMEOUT_MS
    value: "2000"
```

*Part of the order Deployment's container spec. The target and its timeouts live in config, not in code.*

---

## 4. Testing a Call From Inside the Cluster

Calls between Services happen inside the cluster network, so test from inside a Pod, not from your laptop. Start with the caller itself.

```bash
kubectl exec -n orders deploy/order -- curl -sS -m 3 -o /dev/null -w "%{http_code} %{remote_ip}\n" http://payment.payments:8080/healthz
```

*`-m 3` caps the whole call at 3 seconds. `-w` prints the status code and the IP curl connected to.*

```plaintext
200 10.96.142.77
```

The remote IP is the ClusterIP, not a Pod IP, which confirms DNS and the Service are working. If the name is wrong, curl fails at the lookup step instead:

```plaintext
curl: (6) Could not resolve host: payment
```

If DNS works but nothing answers, check whether the Service has any ready endpoints. An empty list almost always means the selector does not match the Pod labels or every Pod is failing its readiness probe.

```bash
kubectl get endpointslices -n payments -l kubernetes.io/service-name=payment
```

```plaintext
NAME            ADDRESSTYPE   PORTS   ENDPOINTS                           AGE
payment-7xk2p   IPv4          8080    10.244.1.12,10.244.2.9,10.244.3.4   3d
```

> **Note**
> 
> Debug one hop at a time. Test frontend to order, then order to payment, then payment to its database. The first hop that fails is usually the root cause, and every failure above it is only a symptom.

---

## 5. Timeouts, Retries and Failure Along a Chain

A Service does not retry anything. If a payment Pod is slow, the order Pod waits as long as its own HTTP client allows. Many client libraries wait 30 seconds or more by default, or forever. In a chain, that waiting spreads upward: threads, connections and memory fill up in every caller.

![A call chain with shrinking time budgets, in two rows. Top row: the user request has a 5 second budget, the Order Service waits at most 3 seconds for payment, and the Payment Service, in yellow, waits at most 2 seconds for the bank. Bottom row: the bank gateway in grey is slow and does not answer, so the chain fails fast with a clear error inside the budget, shown in black.](../images/kubernetes-service-to-service-communication/1796028748973-822234525.png)

*Each hop gets a smaller timeout than its caller, so the system gives up before the user does.*

Three rules keep chains healthy. Set an explicit connect timeout and read timeout on every outbound call. Make each hop's timeout shorter than its caller's. Retry only operations that are safe to repeat, such as a GET, and only a small number of times with backoff. Here is that idea in Python with the `requests` library.

```python
import os

import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

PAYMENT_URL = os.environ["PAYMENT_URL"]

retry = Retry(total=2, backoff_factor=0.2, status_forcelist=[502, 503, 504], allowed_methods=["GET"])
session = requests.Session()
session.mount("http://", HTTPAdapter(max_retries=retry))


def payment_status(order_id):
    resp = session.get(f"{PAYMENT_URL}/v1/payments/{order_id}", timeout=(1, 2))
    resp.raise_for_status()
    return resp.json()
```

*`timeout=(1, 2)` means 1 second to connect and 2 seconds to read. Retries apply only to GET, never to a POST that charges a card.*

> 💡 **Why retries can hurt**
> 
> If every hop in a four hop chain retries three times, one failing call at the bottom can turn into 3 x 3 x 3 = 27 attempts. Retry at one layer only, usually the one closest to the failure, and keep the count small.

#### Long lived connections and load balancing

kube-proxy balances *connections*, not requests. A plain HTTP/1.1 client that opens new connections spreads load well. A gRPC or HTTP/2 client keeps one connection open for a long time, so all its requests can land on the same payment Pod while the other two sit idle. Common fixes are a headless Service with client side load balancing, a server side maximum connection age, or a service mesh that balances per request.

---

## 6. Ways One Workload Can Reach Another

| Option | What the caller gets | Use it when |
|---|---|---|
| ClusterIP Service | One stable virtual IP, kube-proxy picks a Pod | The default for almost every internal call |
| Headless Service (clusterIP: None) | DNS returns every ready Pod IP | gRPC client side balancing, StatefulSet members |
| ExternalName Service | A DNS CNAME to an outside name | Pointing a cluster name at a managed database |
| Ingress or Gateway API | HTTP routing from outside the cluster | Traffic coming in from users, not between Services |
| Service mesh (Istio, Linkerd) | Sidecar or node proxy adds mTLS, retries, metrics | Many services needing uniform policy and tracing |

---

## 7. Advik's Dinner Rush, Replayed Properly

On Monday Advik walked the team through a proper fix. Here is what changed.

1. **Use full names in config:** every cross namespace target moved into a `*_URL` environment variable using `service.namespace.svc.cluster.local`.
2. **Check before a move:** a short script runs `kubectl exec ... curl` against each target from each caller before any namespace change is merged.
3. **Set timeouts:** order waits 1 second to connect and 3 seconds in total for payment; payment waits 2 seconds for the bank gateway.
4. **Retry carefully:** status lookups retry twice on 502, 503 and 504; charge requests never retry automatically and use an idempotency key instead.
5. **Fix readiness:** the payment probe now checks the database connection, so a broken Pod leaves the EndpointSlice within about 10 seconds.
6. **Watch it:** an alert fires when the order service sees more than 1% DNS or connection errors to any downstream Service for 2 minutes.

The next Saturday the bank gateway slowed down for six minutes during dinner. This time the payment service returned a clear error after 2 seconds, the app showed a friendly retry button, and order Pods never ran out of threads. Failed orders dropped from 1,140 to 37, and those users completed payment on the second tap.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a Service only forwards connections. Retries and timeouts belong to the client or a mesh.
- Reality: short names resolve only in the caller's own namespace.
- Reality: kube-proxy balances per connection, so long lived connections can pin to one Pod.
- Reality: plain Services work well for many teams; a mesh is an addition, not a requirement.

**❌ Cons**

- Myth: Kubernetes retries failed calls between Services for you.
- Myth: a Service name works the same from every namespace.
- Myth: every request is spread evenly across all Pods.
- Myth: you need a service mesh before microservices can talk.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling Pods by IP | Calls break after every rollout or reschedule | Always call the Service name |
| Short names across namespaces | Could not resolve host after a namespace move | Use service.namespace or the full FQDN |
| No client timeouts | Slow downstream calls exhaust threads upstream | Set connect and read timeouts on every call |
| Retrying POST requests | Customers get charged twice | Retry only safe calls, or use idempotency keys |
| Testing from a laptop | ClusterIPs are not reachable, so tests mislead | Test with kubectl exec from the calling Pod |

---

## 9. Interview Questions on This Topic

Expect these in Kubernetes and SRE rounds, often as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| How does one Pod reach another Service? | DNS to ClusterIP, kube-proxy rules DNAT to a ready Pod, readiness controls endpoints |
| Why does a short name fail across namespaces? | resolv.conf search list starts with the caller's namespace |
| How would you debug a failing call? | exec from the caller, curl with timeouts, check EndpointSlices, go hop by hop |
| Does Kubernetes retry failed calls? | No; client libraries or a mesh do, and only for safe operations |
| Why is gRPC traffic uneven across Pods? | Per connection balancing; use headless Service, max connection age or a mesh |

#### A weak answer and a strong one

> Services talk to each other using the Service name and Kubernetes handles the rest.

> The caller resolves the Service name through CoreDNS, gets a ClusterIP, and kube-proxy rules on the node rewrite it to one ready Pod. Short names only resolve in the same namespace, so I use service.namespace for cross namespace calls. Kubernetes does not retry, so I set timeouts on every client and retry only safe calls. When a payment call failed in production, I ran curl from inside the order Pod, saw a DNS error, and fixed the config to the full name.

The strong answer explains the mechanism, names the namespace trap and ends with a real debugging story.

---

## 10. Try This Today

Build a two namespace setup on a free local cluster in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster`, or use minikube.
- **Deploy a backend:** `kubectl create namespace payments`, then `kubectl create deployment payment -n payments --image=nginx:1.27 --replicas=2` and `kubectl expose deployment payment -n payments --port=8080 --target-port=80`.
- **Deploy a caller:** `kubectl create namespace orders`, then `kubectl run client -n orders --image=curlimages/curl:8.11.1 --command -- sleep 3600`.
- **Break and fix:** run `kubectl exec -n orders client -- curl -sS -m 3 http://payment:8080` and read the error, then retry with `payment.payments:8080`.
- **Look underneath:** check `cat /etc/resolv.conf` inside the client and `kubectl get endpointslices -n payments`, then scale payment to 0 and see what curl reports.

---

## 11. Key Takeaways

- Services call each other by Service name, never by Pod IP.
- Each hop is DNS to ClusterIP, then kube-proxy rules to one ready Pod.
- Short names resolve only inside the caller's namespace; use service.namespace or the FQDN across namespaces.
- Kubernetes does not retry or time out calls for you; set timeouts on every client and retry only safe operations.
- Debug from inside the calling Pod, one hop at a time, and check EndpointSlices when nothing answers.
- Next up is **CNI**, which explains the plugins that give every Pod its IP address and actually move these packets between nodes.
