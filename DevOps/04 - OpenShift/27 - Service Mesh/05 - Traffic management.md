# Traffic management

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-traffic-management

Esha was a platform engineer at an insurance comparison startup in Gurugram. Their quote flow ran on Red Hat OpenShift Service on AWS: the web frontend called a `quote` service, which called `pricing`, which called an `insurer-gateway` that talked to 14 insurance company APIs. OpenShift Service Mesh 3 was already installed, but only for mTLS and the Kiali graph.

On a Sunday evening, during a cricket match ad break, one insurer's API slowed down. Pricing's p99 latency went from 300 ms to 9 seconds. The quote service used an HTTP client with a 30 second default timeout, so its 200 worker threads filled up with requests waiting on pricing. Then quote stopped answering, then the frontend health checks failed. The site was down for 22 minutes and about 11,000 quote requests failed, all because of one slow partner.

In the review, Esha's lead asked why one slow API could take down three services. The honest answer was that nothing between them said "stop waiting". The mesh could have said it, without a code change.

![Map of this topic. A black header node, Traffic management, points to six parts. The idea, rules in the proxy, in yellow. Building blocks, five mesh resources. Timeouts and retries, stop waiting forever. Circuit breaking, limits and ejection, in yellow. Fault injection, break it on purpose. Interview questions, what they really ask, in grey.](../images/openshift-traffic-management/1796031797771-164105716.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Traffic Management Means

> 💡 **In one line**
> 
> Traffic management in OpenShift Service Mesh is controlling how requests move between services, where they go, how long they wait, how often they retry and when a failing destination is cut off, using YAML rules that every Envoy proxy enforces instead of code inside each app.

Every pod in the mesh has an Envoy sidecar, and every request passes through the caller's sidecar first. That proxy is the perfect place for rules like "give up after 3 seconds" or "stop sending to a pod that failed five times". You write the rule once, istiod pushes it to the proxies, and every caller follows it, whether the app is written in Java, Go or Python.

Traffic management covers two kinds of work. **Routing** decides where a request goes: which version, which subset, which path. **Resilience** decides how it behaves when things go wrong: timeouts, retries, connection limits and outlier detection. Traffic splitting, which you saw earlier, is one routing feature. This lesson focuses on resilience.

---

## 2. The Building Blocks

Service Mesh 3 is built on upstream Istio, so it uses the standard Istio traffic resources.

| Resource | What it controls | Typical use |
|---|---|---|
| VirtualService | How requests to a host are routed | Path and header matching, weights, timeouts, retries, faults |
| DestinationRule | What happens after a destination is chosen | Subsets, load balancing, connection pools, outlier detection, TLS |
| Gateway | Traffic entering or leaving the mesh | Ports, hosts and TLS on an ingress or egress gateway |
| ServiceEntry | Hosts outside the mesh registry | External APIs and databases |
| Sidecar | What config each proxy receives | Limiting egress hosts per namespace |

Service Mesh 3 also supports the Kubernetes Gateway API, where an HTTPRoute plays a similar role to a VirtualService. The Istio resources are still the most common in existing clusters, so this module uses them.

![Where the rules apply inside the caller's proxy, top to bottom. The quote app calls pricing on port 8080. The request first meets the VirtualService rules, in yellow: match, timeout, retries and fault. Then the DestinationRule policy, in yellow: load balancer, connection pool and outlier detection. Then it goes to a healthy pricing pod picked from endpoints, shown in black. A dashed arrow from the DestinationRule policy, labelled pool full or pod ejected, leads to a fast 503 instead of a long wait, shown in grey.](../images/openshift-traffic-management/1796031799745-906233254.png)

*The VirtualService decides where and how long; the DestinationRule decides how the chosen service is protected.*

---

## 3. Timeouts and Retries

By default Istio sets no timeout on HTTP routes, so a caller waits as long as its own client allows. The proxy does retry a failed request twice by default for connection failures and similar errors. For pricing, Esha wanted an explicit budget.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: pricing
  namespace: quotes
spec:
  hosts:
    - pricing.quotes.svc.cluster.local
  http:
    - route:
        - destination:
            host: pricing.quotes.svc.cluster.local
      timeout: 3s
      retries:
        attempts: 2
        perTryTimeout: 1s
        retryOn: connect-failure,refused-stream,unavailable,cancelled,503
```

*pricing-vs.yaml: callers of pricing wait at most 3 seconds in total, and each try gets 1 second.*

- **timeout:** the total time for the request, including all retries. After 3 seconds the caller gets a 504 with the body `upstream request timeout`.
- **retries.attempts:** the number of retries after the first try. Here that is up to three tries in total.
- **perTryTimeout:** the limit for each single try. Three tries of 1 second fit inside the 3 second total.
- **retryOn:** which failures trigger a retry. These are network level errors plus 503, all safe for a read only price lookup.

> **Note**
> 
> Only retry requests that are safe to repeat. Retrying a payment or an order creation can charge a customer twice. Pricing just reads and calculates, so retries are safe there.

```bash
oc -n quotes apply -f pricing-vs.yaml
oc -n quotes get virtualservice pricing -o jsonpath='{.spec.http[0].timeout}{"\n"}'
```

```plaintext
virtualservice.networking.istio.io/pricing created
3s
```

---

## 4. Circuit Breaking and Outlier Detection

Timeouts stop one request from waiting forever. Circuit breaking stops a slow service from collecting an endless queue. Both live in a DestinationRule.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: pricing
  namespace: quotes
spec:
  host: pricing.quotes.svc.cluster.local
  trafficPolicy:
    loadBalancer:
      simple: LEAST_REQUEST
    connectionPool:
      tcp:
        maxConnections: 100
        connectTimeout: 2s
      http:
        http1MaxPendingRequests: 50
        http2MaxRequests: 200
    outlierDetection:
      consecutive5xxErrors: 5
      interval: 10s
      baseEjectionTime: 30s
      maxEjectionPercent: 50
```

*pricing-dr.yaml: cap connections and queued requests, and eject pods that keep failing.*

- **maxConnections:** at most 100 TCP connections from each calling proxy to pricing.
- **http1MaxPendingRequests:** at most 50 requests waiting for a connection. The 51st gets an immediate 503 instead of joining a long queue.
- **http2MaxRequests:** at most 200 requests in flight to pricing from each proxy.
- **outlierDetection:** a pod that returns 5 errors in a row is removed from the pool for 30 seconds, longer each time it happens again. Never more than half the pods are ejected at once.
- **loadBalancer:** LEAST_REQUEST sends new requests to the pod with fewer active ones. It is already Istio's default, written here so the intent is clear.

These limits apply per calling proxy, not across the whole mesh. With 6 quote pods, pricing can see up to 600 connections in total. Size the numbers from your load tests.

To see whether the breaker is firing, read the caller's Envoy stats. On a Service Mesh 3 pod the output looks like this; your numbers will differ.

```bash
oc -n quotes exec deploy/quote -c istio-proxy -- pilot-agent request GET stats | grep 'pricing' | grep 'pending'
```

```plaintext
cluster.outbound|8080||pricing.quotes.svc.cluster.local.circuit_breakers.default.rq_pending_open: 0
cluster.outbound|8080||pricing.quotes.svc.cluster.local.upstream_rq_pending_active: 0
cluster.outbound|8080||pricing.quotes.svc.cluster.local.upstream_rq_pending_failure_eject: 0
cluster.outbound|8080||pricing.quotes.svc.cluster.local.upstream_rq_pending_overflow: 37
cluster.outbound|8080||pricing.quotes.svc.cluster.local.upstream_rq_pending_total: 18422
```

**upstream_rq_pending_overflow: 37** means 37 requests were rejected quickly because the queue was full. That is the breaker doing its job: 37 fast failures instead of hundreds of threads stuck for 30 seconds.

---

## 5. Fault Injection: Break It on Purpose

You do not want to learn whether timeouts work during the next real outage. A VirtualService can inject faults: a **delay** before forwarding, or an **abort** that returns an error code. The Istio docs note that fault injection cannot be combined with retry or timeout settings in the same VirtualService. So inject the fault one level down and watch the timeout on the level above, the same way the Istio Bookinfo tasks do.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: insurer-gateway
  namespace: quotes-staging
spec:
  hosts:
    - insurer-gateway.quotes-staging.svc.cluster.local
  http:
    - fault:
        delay:
          percentage:
            value: 50.0
          fixedDelay: 8s
      route:
        - destination:
            host: insurer-gateway.quotes-staging.svc.cluster.local
```

*In staging, half of all calls to insurer-gateway wait 8 seconds. That makes pricing slow, so the timeout on calls to pricing gets a real test.*

Then call pricing 20 times from a meshed test pod and count the status codes.

```bash
#!/usr/bin/env bash
set -euo pipefail
NS="${1:-quotes-staging}"
COUNT="${2:-20}"
for _ in $(seq 1 "$COUNT"); do
  oc -n "$NS" exec deploy/curl -c curl -- \
    curl -s -o /dev/null -w "%{http_code}\n" "http://pricing:8080/price?plan=health"
done | sort | uniq -c
```

*fault-probe.sh: runs from a curl pod with a sidecar, so its calls follow the pricing VirtualService.*

```plaintext
     17 200
      3 504
```

This is a typical run in staging. Each try that hits the 8 second delay is cut off at 1 second and retried, and a retry has a fair chance of skipping the delay. Only requests unlucky three times in a row reach the 3 second limit and get a 504. Without the mesh rules, every delayed request would have waited the full 8 seconds.

---

## 6. Comparing the Tools

| Tool | Protects against | Set in | Watch out for |
|---|---|---|---|
| Timeout | Waiting forever on a slow service | VirtualService | Too short and healthy slow calls fail |
| Retries | Brief network blips and pod restarts | VirtualService | Retry storms and repeated writes |
| Connection pool limits | Queues that grow without limit | DestinationRule | Limits are per calling proxy |
| Outlier detection | One bad pod among healthy ones | DestinationRule | Small services can lose most capacity |
| Fault injection | Untested failure paths | VirtualService | Never leave it on in production by mistake |

---

## 7. Esha's Quote Flow, Fixed Properly

Esha rolled the changes out over two weeks, one layer at a time, and tested each layer in staging before production.

![Layers of protection in two rows. First row: timeout 3 seconds, no endless waits. Then retries, 2 more at 1 second each. Then connection pool, in yellow, which caps the queue. Second row: outlier detection, in yellow, which ejects failing pods. Then fault test in staging, shown in black, which proves it works.](../images/openshift-traffic-management/1796031801236-513368404.png)

*Each layer covers a different failure, and the fault test proves the layers really work together.*

1. **Measure first:** Grafana showed healthy pricing calls finish under 600 ms at p99, so 1 second per try and 3 seconds in total left room.
2. **Add the budget:** the pricing VirtualService got the timeout and retries shown above. Quote's own client timeout dropped to 4 seconds, just above the mesh limit.
3. **Cap the queue:** the DestinationRule set connection limits from a load test at twice the Sunday peak.
4. **Eject bad pods:** outlier detection removed pricing pods that kept failing, for example one stuck on a full disk.
5. **Prove it:** the staging fault test delayed half of insurer-gateway's calls by 8 seconds while a load test ran. Quote stayed up and showed "some prices are still loading" for the slow insurer.
6. **Remove the fault:** Esha deleted the staging fault VirtualService and added a check to the pipeline that fails if any production VirtualService contains a fault block.

A month later the same insurer slowed down again, this time at 9 PM on a Friday. Pricing calls for that insurer timed out at 3 seconds and quote returned the other 13 insurers' prices. The site stayed up, and the only alert was a warning about one partner's latency.

> 💡 **What changed**
> 
> The slow partner was still slow. What changed was that every hop now had a time budget and a queue limit, so a slow dependency turned into a fast, handled error instead of a pile of stuck threads.

---

## 8. Common Myths

**✅ Pros**

- Reality: retries help with brief failures but make a struggling service busier, so cap them.
- Reality: Istio sets no HTTP route timeout by default; you must add one.
- Reality: connection pool limits apply per calling proxy, so total load is limits times callers.
- Reality: app code still needs fallbacks; the mesh only turns waits into fast errors.

**❌ Cons**

- Myth: more retries always make a service more reliable.
- Myth: the mesh times out slow calls automatically after a sensible default.
- Myth: maxConnections 100 means the service never sees more than 100 connections.
- Myth: with a service mesh, apps no longer need to handle errors.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Retrying non idempotent requests | Duplicate orders or payments | Retry only reads and safe operations |
| perTryTimeout times tries larger than timeout | Later retries never get a chance | Keep tries times perTryTimeout within the total |
| Mesh timeout longer than the app's own client timeout | The app gives up first and the mesh rule never matters | Set the app timeout slightly above the mesh timeout |
| Fault and timeout in the same VirtualService | The test does not behave as expected | Inject one level down and watch the caller |
| Copying circuit breaker numbers from a blog | Healthy traffic gets 503s at peak | Size limits from your own load tests |

---

## 10. Interview Questions on This Topic

Traffic management questions are usually about cascading failures, and interviewers want to hear numbers.

| Question | What a strong answer includes |
|---|---|
| How do you stop one slow service taking down others? | Timeouts, capped retries, connection pool limits, app fallbacks |
| Where are timeouts and circuit breakers set in Istio? | Timeouts and retries in VirtualService, pools and outlier detection in DestinationRule |
| What does outlier detection do? | Ejects pods with consecutive errors for a time, with a max ejection percent |
| When are retries dangerous? | Non idempotent writes and retry storms on an overloaded service |
| How do you test resilience settings? | Fault injection in staging, one level below, plus load tests |

#### A weak answer and a strong one

> I would add retries in Istio so failed requests go through, and increase timeouts so slow calls can finish.

> I give every hop a time budget. For a read only pricing call I set a 3 second timeout and 2 retries with a 1 second per try timeout in the VirtualService. In the DestinationRule I cap pending requests and enable outlier detection. I prove it in staging by injecting an 8 second delay one level down while a load test runs. After we did this, a slow insurer API only caused fast 504s for that insurer instead of a 22 minute outage.

The strong answer gives numbers, puts each setting in the right resource and shows how it was tested.

---

## 11. Try This Today

Practise on a laptop for free in about an hour.

- **Set up:** create a kind cluster, install upstream Istio with `istioctl install --set profile=demo -y`, label the default namespace with `istio-injection=enabled` and deploy the Bookinfo sample.
- **Break it:** apply a VirtualService that delays calls to `ratings` by 2 seconds for all requests, then open productpage and time it.
- **Protect it:** add `timeout: 0.5s` to a VirtualService for `reviews` and reload. The page now loads fast and shows reviews as unavailable.
- **Trip a breaker:** deploy the httpbin and fortio samples, apply a DestinationRule with `http1MaxPendingRequests: 1`, run fortio with 3 connections and read the `upstream_rq_pending_overflow` stat.

---

## 12. Key Takeaways

- Traffic management moves routing and resilience rules into the Envoy proxies, so every caller follows them without code changes.
- VirtualServices hold routing, timeouts, retries and faults; DestinationRules hold load balancing, connection pools and outlier detection.
- Istio sets no HTTP route timeout by default, so give every hop an explicit time budget.
- Retry only safe requests, and keep retries within the total timeout.
- Prove resilience with fault injection in staging, one level below the timeout you want to test.
- Next up is **Virtual Services**, which takes the VirtualService apart field by field: hosts, match rules, rewrites, redirects and rule order.
