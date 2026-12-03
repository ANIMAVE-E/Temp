# Load Balancing

*SRE › Kubernetes & Cloud Reliability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-load-balancing

Siddhant was an SRE at a UPI payments startup in Gurugram. The `ledger-grpc` service recorded every transaction, and `checkout-api` called it over gRPC. During the Diwali sale, transactions doubled to 9,000 a minute. The HPA did its job and scaled ledger from 8 pods to 12. Yet p99 latency stayed at 2.1 seconds, and the payment success rate dipped to 97.8%.

Siddhant ran `kubectl top pods` and could not believe it. Three pods sat at 95% CPU. The other nine were almost idle, at 4%. The team was paying for 12 pods while 3 did all the work. On top of that, every deploy of the public API threw about 1.5% 502 errors for two minutes. Both problems had the same root: nobody had looked closely at how traffic was being spread.

![Map of this topic. At the top is a black header node, Load Balancing, pointing to six parts. Layer 4 vs layer 7, connections or requests. Algorithms, from round robin to hashing. Health checks and draining, deploys without 502s. Long lived connections, the gRPC trap. Load balancing at work, Siddhant's hot pods. And interview questions, what they really ask, shown in grey.](../images/sre-load-balancing/1796025683053-853540736.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Load Balancing Actually Is

> 💡 **In one line**
> 
> Load balancing is spreading incoming connections or requests across several healthy backends, so that no single server is overloaded, failed servers stop getting traffic, and you can add or remove servers without users noticing.

A load balancer gives clients one stable address, such as a DNS name or a Service IP, and hides the changing set of servers behind it. For an SRE it does three jobs: **spreading load**, **routing around failures** using health checks, and **enabling safe change**, because servers can be drained and replaced one at a time.

It sits at many levels. DNS can spread users across regions, a cloud load balancer spreads requests across pods or VMs, and inside Kubernetes every Service is a small load balancer too.

---

## 2. Layer 4 vs Layer 7

The most important question about any load balancer is what it can see.

|  | Layer 4 (transport) | Layer 7 (application) |
|---|---|---|
| Sees | IPs, ports, TCP or UDP | HTTP host, path, headers, cookies, gRPC methods |
| Balances | Whole connections | Individual requests |
| Examples | AWS NLB, Azure Load Balancer, kube-proxy | AWS ALB, Azure Application Gateway, Envoy, NGINX |
| Strengths | Very fast, any protocol, static IPs | Path routing, TLS termination, retries, per request balancing |
| Watch out for | Long lived connections stick to one backend | More processing, must understand the protocol |

Here is the path of a request through an AWS Application Load Balancer created by the AWS Load Balancer Controller for a Kubernetes Ingress.

![Two rows showing a request through an ALB. First row from left to right: a user request, an HTTPS call. The ALB at layer 7 handles TLS and path rules, highlighted in yellow. The target group runs health checks every 10 seconds. Second row: healthy pod IPs are chosen by least outstanding requests, highlighted in yellow, and the response goes back through the ALB, shown in black.](../images/sre-load-balancing/1796025683786-580919960.png)

*With target type ip, the ALB sends traffic straight to pod IPs and skips an extra hop through nodes.*

For new Kubernetes setups, the **Gateway API** is the modern way to describe this routing. It is supported by most controllers, including the AWS Load Balancer Controller, Envoy Gateway and Istio.

---

## 3. Balancing Algorithms

| Algorithm | How it picks | Best for |
|---|---|---|
| Round robin | Next backend in turn | Similar servers and similar requests |
| Least connections | Backend with the fewest open connections | Long or uneven connections |
| Least outstanding requests | Backend with the fewest requests in progress | APIs where some calls are slow |
| Weighted | Bigger share to bigger or newer backends | Mixed instance sizes, canary releases |
| Hash (IP or key) | Same key always goes to the same backend | Caches and sticky sessions |

Round robin is the usual default and works well when requests cost about the same. When one request can take 20 ms and another 2 seconds, least outstanding requests sends new work to whichever backend is actually free. Consistent hashing is used when moving a user to another server is expensive, for example a cache, because adding a server remaps only a small share of keys.

---

## 4. Health Checks and Draining

A load balancer is only as good as its health checks. Siddhant's 502s during deploys came from two gaps: the ALB kept sending requests to pods that were shutting down, and checked new pods too slowly. This Ingress fixes both.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: public-api
  namespace: payments
  annotations:
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
    alb.ingress.kubernetes.io/healthcheck-path: /ready
    alb.ingress.kubernetes.io/healthcheck-interval-seconds: "10"
    alb.ingress.kubernetes.io/healthy-threshold-count: "2"
    alb.ingress.kubernetes.io/unhealthy-threshold-count: "2"
    alb.ingress.kubernetes.io/target-group-attributes: deregistration_delay.timeout_seconds=30,load_balancing.algorithm.type=least_outstanding_requests
spec:
  ingressClassName: alb
  rules:
    - host: api.example.in
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: public-api
                port:
                  number: 80
```

*Check /ready every 10 seconds, mark a target healthy or unhealthy after 2 results, give leaving targets 30 seconds to finish, and send new requests to the least busy pod.*

A pod that is shutting down must stop getting traffic *before* it stops serving. Kubernetes removes the pod from endpoints and sends SIGTERM at about the same time, so a short `preStop` pause gives the load balancer time to notice.

```yaml
spec:
  terminationGracePeriodSeconds: 45
  containers:
    - name: api
      image: registry.example.in/public-api:5.2.0
      lifecycle:
        preStop:
          sleep:
            seconds: 15
```

*Wait 15 seconds before SIGTERM so the ALB deregisters the pod first, within a 45 second total grace period.*

```bash
aws elbv2 describe-target-health \
  --target-group-arn arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/k8s-payments-publicap-4f1c2d9e7a/0a1b2c3d4e5f6a7b \
  --query 'TargetHealthDescriptions[].[Target.Id,TargetHealth.State]' \
  --output table
```

```plaintext
----------------------------------
|      DescribeTargetHealth      |
+--------------+-----------------+
|  10.0.12.41  |  healthy        |
|  10.0.13.18  |  healthy        |
|  10.0.14.77  |  draining       |
|  10.0.12.90  |  initial        |
+--------------+-----------------+
```

This is a rolling deploy in progress; your IPs will differ. One old pod is *draining*, finishing its in flight requests, while a new one is *initial*, still passing its first health checks.

---

## 5. Load Balancing Inside Kubernetes

A ClusterIP Service is a virtual IP. kube-proxy on every node programs rules, using iptables by default or the newer nftables mode, that send each new connection to one of the ready pod IPs listed in the Service's EndpointSlices. Only pods passing their readiness probe are listed.

```bash
kubectl get endpointslices -n payments -l kubernetes.io/service-name=ledger-grpc
```

```plaintext
NAME                ADDRESSTYPE   PORTS   ENDPOINTS                                      AGE
ledger-grpc-7xk2p   IPv4          50051   10.0.12.41,10.0.13.18,10.0.14.77 + 9 more...   41d
```

> **Note**
> 
> kube-proxy works at layer 4. It chooses a pod once per connection, not once per request. For short HTTP/1.1 connections this evens out. For connections that stay open for hours, it does not.

---

## 6. The Long Lived Connection Trap

gRPC runs over HTTP/2, which sends thousands of requests over one connection that can stay open for hours. Siddhant's `checkout-api` pods each opened one connection when they started, and kube-proxy picked a ledger pod for each. The new pods the HPA added later got no connections, so they got no work.

![Two rows showing the long lived connection problem. First row from left to right: checkout-api opens one HTTP/2 connection. kube-proxy picks a pod once. Every request sticks to that pod, so one pod runs hot, highlighted in yellow. Second row: the fix is to balance per request, client side or through a proxy, highlighted in yellow, which leads to even load where all pods share the work, shown in black.](../images/sre-load-balancing/1796025684535-134332111.png)

*A layer 4 balancer cannot spread requests that all travel inside one connection.*

```plaintext
NAME                          CPU(cores)   MEMORY(bytes)
ledger-grpc-6b8f7c9d4-4kq2m   948m         412Mi
ledger-grpc-6b8f7c9d4-9tz7w   931m         398Mi
ledger-grpc-6b8f7c9d4-c2hxs   957m         405Mi
ledger-grpc-6b8f7c9d4-fp8ld   38m          201Mi
ledger-grpc-6b8f7c9d4-q6vnr   41m          198Mi
```

That is a trimmed `kubectl top pods -n payments` from the sale. There are two common fixes. One is a layer 7 proxy that understands HTTP/2, such as a service mesh sidecar or Envoy. The other, which Siddhant chose, is client side balancing: a headless Service returns every pod IP through DNS, and the gRPC client spreads requests across all of them.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: ledger-grpc-headless
  namespace: payments
spec:
  clusterIP: None
  selector:
    app: ledger-grpc
  ports:
    - name: grpc
      port: 50051
      targetPort: 50051
```

*clusterIP: None makes DNS return the IP of every ready pod instead of one virtual IP.*

```python
from concurrent import futures

import grpc

channel = grpc.insecure_channel(
    "dns:///ledger-grpc-headless.payments.svc.cluster.local:50051",
    options=[("grpc.lb_policy_name", "round_robin")],
)

server = grpc.server(
    futures.ThreadPoolExecutor(max_workers=32),
    options=[("grpc.max_connection_age_ms", 300000)],
)
```

*The client resolves every pod and balances per request. The server closes connections after 5 minutes so clients re-resolve and find new pods.*

---

## 7. Siddhant's Fix, Replayed Properly

1. **Measure first:** compared per pod CPU and request rates, which proved 3 of 12 ledger pods carried almost all the load.
2. **Balance gRPC per request:** added the headless Service and round robin policy in `checkout-api`, plus a 5 minute max connection age on ledger.
3. **Pick a smarter algorithm:** switched the public ALB target group to least outstanding requests.
4. **Tighten health checks:** a /ready path every 10 seconds with thresholds of 2, so new pods join in about 20 seconds.
5. **Drain properly:** added the 15 second preStop sleep and a 30 second deregistration delay.
6. **Gate rollouts:** labelled the namespace with `elbv2.k8s.aws/pod-readiness-gate-inject=enabled` so old pods are removed only after new ones are healthy in the target group.

Within a week, CPU across the 12 ledger pods sat between 31% and 38%. p99 latency fell from 2.1 seconds to 240 ms, payment success went back above 99.6%, and the HPA could run 8 pods instead of 12 at the same traffic. Deploys now finish with zero 502s.

> 💡 **What changed**
> 
> Siddhant did not add servers. The servers were already there. The fix was making sure every request could actually reach every healthy pod, and that pods left the pool before they stopped serving.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes Services balance connections, so long lived connections can still pile onto a few pods.
- Reality: health checks must test whether the app can serve, not just whether a port is open.
- Reality: without draining, every deploy drops some in flight requests.
- Reality: sticky sessions make scaling and failover harder, so keep state outside the app.

**❌ Cons**

- Myth: a Kubernetes Service always spreads requests evenly.
- Myth: if the TCP port answers, the backend is healthy.
- Myth: rolling updates are zero downtime by default.
- Myth: sticky sessions are a free and safe default.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| gRPC through a plain ClusterIP Service | A few pods take all the load | Client side balancing or an L7 proxy |
| Health check on / or a static page | Broken apps stay in the pool | Check a /ready path that tests real readiness |
| No preStop delay | 502s on every deploy | Short preStop sleep plus a deregistration delay |
| Default 300 second deregistration delay | Deploys take ages to finish | Set it near your longest normal request time |
| Round robin for very uneven requests | Slow calls pile up on one backend | Use least outstanding requests |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Layer 4 vs layer 7 load balancing? | Connections vs requests, NLB vs ALB, routing and TLS features |
| Why is gRPC unevenly balanced in Kubernetes? | HTTP/2 long lived connections, kube-proxy per connection, client side or mesh fix |
| How do you avoid 502s during deploys? | Readiness, preStop delay, deregistration delay, readiness gates |
| When would you use consistent hashing? | Caches and sharded state, few keys move when servers change |
| What makes a good health check? | Cheap, tests the app can serve, sensible interval and thresholds |

#### A weak answer and a strong one

> A load balancer sends traffic to servers in round robin so that none of them gets overloaded.

> It spreads connections or requests across healthy backends. Layer 4 balancers like an NLB or kube-proxy pick a backend per connection, while layer 7 ones like an ALB or Envoy pick per request. That difference matters for gRPC: I once saw 3 of 12 pods take all the load and fixed it with a headless Service and client side round robin. I also add a preStop delay and deregistration delay so deploys do not drop requests.

The strong answer explains the layer difference, links it to a real failure and covers draining. That is what separates operating a load balancer from just knowing what one is.

---

## 11. Try This Today

See per connection balancing for yourself in about 30 minutes on a free kind cluster.

- **Create a cluster:** run `kind create cluster --name lb-lab`.
- **Deploy 3 backends:** run `kubectl create deployment echo --image=registry.k8s.io/echoserver:1.10 --replicas=3` and `kubectl expose deployment echo --port=8080`.
- **Open a client pod:** run `kubectl run curl --rm -it --image=curlimages/curl:8.10.1 --command -- sh`.
- **New connection per request:** run `for i in 1 2 3 4 5 6; do curl -s http://echo:8080 | grep Hostname; done`. Each curl opens a new connection, so the pod names change.
- **One long connection:** run `curl -s http://echo:8080 http://echo:8080 http://echo:8080 | grep Hostname`. One curl reuses one connection, so every reply comes from the same pod.
- **Write it down:** explain in two lines why this is exactly the gRPC trap.

---

## 12. Key Takeaways

- Load balancing spreads work, routes around failures and lets you change servers safely.
- Layer 4 balances connections; layer 7 balances requests and understands HTTP.
- Kubernetes Services balance per connection, so gRPC and other long lived connections need client side or proxy balancing.
- Good health checks, a preStop delay and a sensible deregistration delay make deploys free of 502s.
- Pick the algorithm that matches your traffic: round robin, least outstanding requests or hashing.
- Next up is **Resource Requests & Limits**, which explains how CPU and memory settings decide where pods run and how they behave under pressure.
