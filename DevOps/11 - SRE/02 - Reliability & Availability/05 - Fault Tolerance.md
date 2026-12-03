# Fault Tolerance

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-fault-tolerance

Mira was an SRE at an online grocery company in Hyderabad. Every Saturday the app ran a two hour flash sale, and checkout traffic jumped to about 4,000 orders a minute. The checkout service was a Spring Boot app with a pool of 200 worker threads. For each order it called four other services: cart, inventory, payments and a small coupon service that applied discount codes.

One Saturday at 6:02 PM, a new coupon rule triggered a slow database query. Coupon responses went from 80 ms to about 9 seconds. Checkout had no timeout on that call, so each worker thread sat waiting. Within 90 seconds all 200 threads were stuck on coupons, and checkout stopped answering everything, including orders that had no coupon at all. The outage lasted 38 minutes. About 11,000 carts were abandoned and the company lost roughly ₹23 lakh in orders. The painful part for Mira was obvious in hindsight: a service that only gave discounts had taken down the service that took money.

![Map of this topic. A black header node says Fault Tolerance and points to six parts. Faults, errors and failures, stop the chain early. Timeouts, never wait forever. Retries with jitter and idempotency keys. Circuit breakers and bulkheads. Fault tolerance at work, Mira's sale day outage. And interview questions, what they really ask.](../images/sre-fault-tolerance/1796026800057-840935062.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Fault Tolerance Actually Means

> 💡 **In one line**
> 
> Fault tolerance is the ability of a system to keep doing its job, fully or in a reduced form, while some of its parts are failing.

Redundancy, from the last topic, gives you spare copies. Fault tolerance is about behaviour: how each component reacts when something it depends on is slow, broken or gone. Mira's checkout had three healthy replicas, so it was redundant. It was not fault tolerant, because all three replicas waited forever on the same slow dependency.

| Idea | Question it answers | Example |
|---|---|---|
| Redundancy | Do we have spares? | Three replicas across three zones |
| High availability | Is the service reachable most of the time? | 99.95% uptime with automatic failover |
| Fault tolerance | Does it keep working while parts fail? | Checkout works even when coupons are down |
| Resilience | How well does it absorb and recover? | All of the above, plus learning from incidents |

---

## 2. Faults, Errors and Failures

Reliability engineers separate three words that people often mix up.

- **Fault:** the root defect, like a slow query, a dead disk or a bad config value.
- **Error:** the wrong internal state the fault causes, like 200 threads stuck waiting.
- **Failure:** what users see: the service stops doing its job, like checkout returning 503.

Fault tolerance means stopping the chain before an error becomes a failure. You cannot stop faults; there will always be slow queries and dead nodes. You can stop a fault in one service from spreading through every caller.

> **Note**
> 
> Slow is often worse than down. A dead service fails fast with a connection error. A slow service holds threads, connections and memory in every caller while it thinks, and that is how one fault spreads across a whole system.

---

## 3. Timeouts: Never Wait Forever

Every network call needs a timeout. Many HTTP clients and drivers ship with no timeout or a very long one, so the default is often to wait indefinitely. Set two values: a connect timeout for opening the connection and a read timeout for the response.

Pick numbers from real latency data. If the coupon service has a p99 of 120 ms, a 300 ms read timeout leaves room for normal spikes and still frees the thread long before users give up. You can see a timeout in action with curl.

```bash
curl -s -o /dev/null --max-time 1 -w '%{http_code} %{time_total}\n' http://coupon.shop.svc.cluster.local:8080/v1/health
```

*--max-time caps the whole request. -w prints the status code and the total time taken.*

Run from a debug pod while the coupon service is slow, the output looks like this; timings will differ.

```plaintext
000 1.001427
```

The status `000` means no response arrived, and curl gave up after one second with exit code 28. Without `--max-time` the same command would hang for the full 9 seconds.

---

## 4. Retries With Backoff, Jitter and Idempotency

Many faults are brief: a pod restarting, a packet dropped, a connection reset. A retry turns those into successes. Done badly, retries become an attack on your own service, so three rules apply.

- **Back off:** wait longer after each failure, for example 100 ms, then 200 ms, then 400 ms, up to a cap.
- **Add jitter:** pick a random wait between zero and the backoff value, so thousands of clients do not retry at the same instant.
- **Keep it idempotent:** only retry calls that are safe to repeat, or send an idempotency key so the server ignores duplicates.

Here is the pattern in Python. Any language looks similar.

```python
import random
import time

import requests

COUPON_URL = "http://coupon.shop.svc.cluster.local:8080/v1/apply"


def apply_coupon(order_id, code, attempts=3, base=0.1, cap=1.0):
    for attempt in range(attempts):
        try:
            resp = requests.post(
                COUPON_URL,
                json={"order_id": order_id, "code": code},
                headers={"Idempotency-Key": f"coupon-{order_id}"},
                timeout=(0.2, 0.3),
            )
            if resp.status_code < 500:
                return resp
        except (requests.ConnectionError, requests.Timeout):
            pass
        if attempt < attempts - 1:
            time.sleep(random.uniform(0, min(cap, base * 2 ** attempt)))
    return None
```

*Connect timeout 0.2 s, read timeout 0.3 s, three attempts with full jitter, and an idempotency key so a retried request is applied once.*

It retries only on connection problems, timeouts and 5xx responses. A 400 or 404 is returned at once, because retrying a bad request just repeats the same answer. If every attempt fails it returns `None`, and the caller decides what to do without the coupon.

Watch out for **retry amplification**. If the app retries 3 times, the mesh retries 3 times and the client retries 3 times, one user click can become 27 calls to a service that is already struggling. Retry at one layer only.

---

## 5. Circuit Breakers

A timeout limits how long one call waits. A circuit breaker stops making calls at all once a dependency is clearly broken, so callers fail in microseconds instead of waiting for every timeout.

![Circuit breaker state machine. A white Closed node, calls flow normally, has an arrow labelled 50% of last 50 calls fail or are slow, leading to a black Open node, calls fail fast with no waiting. From Open, an arrow labelled after 30 seconds leads to a yellow Half open node, 5 trial calls allowed. From Half open, an arrow labelled trials succeed returns to Closed, and an arrow labelled trials fail returns to Open.](../images/sre-fault-tolerance/1796026800930-487412736.png)

*The breaker trips on a bad failure rate, rests, then tests the dependency with a few trial calls.*

On Spring Boot, Resilience4j is the common library. This is the config Mira added to the checkout service's `application.yml`.

```yaml
resilience4j:
  circuitbreaker:
    instances:
      coupon:
        slidingWindowType: COUNT_BASED
        slidingWindowSize: 50
        minimumNumberOfCalls: 20
        failureRateThreshold: 50
        slowCallDurationThreshold: 500ms
        slowCallRateThreshold: 50
        waitDurationInOpenState: 30s
        permittedNumberOfCallsInHalfOpenState: 5
  bulkhead:
    instances:
      coupon:
        maxConcurrentCalls: 20
        maxWaitDuration: 0ms
  timelimiter:
    instances:
      coupon:
        timeoutDuration: 300ms
```

*A breaker, a bulkhead and a time limiter, all named coupon so one annotation set applies them to the coupon client.*

- **slidingWindowSize and minimumNumberOfCalls:** judge the last 50 calls, but only after at least 20, so two early failures do not trip it.
- **slowCallDurationThreshold:** a call slower than 500 ms counts as bad, which catches exactly Mira's slow, not dead, failure.
- **waitDurationInOpenState:** stay open for 30 seconds before testing again in half open.

---

## 6. Bulkheads and Graceful Degradation

Ships are split into watertight compartments called bulkheads, so one leak does not sink the whole ship. In software, a **bulkhead** caps how many resources one dependency can use. With `maxConcurrentCalls: 20`, at most 20 of checkout's 200 threads can ever be inside the coupon call. Call number 21 is rejected at once, and the other 180 threads stay free for orders.

**Graceful degradation** decides what happens after the rejection. For each dependency, ask whether the request can still succeed without it.

| Dependency | Critical? | Fallback when it fails |
|---|---|---|
| Payments | Yes | Fail the order with a clear retry message |
| Inventory | Yes | Fail rather than oversell |
| Coupons | No | Place the order at full price and show a notice |
| Recommendations | No | Show a cached or generic list |

---

## 7. Fault Tolerance in the Service Mesh

On Kubernetes with Istio, the sidecar proxy can apply timeouts, retries and connection limits without code changes. A VirtualService sets timeouts and retries; a DestinationRule sets connection pools and outlier detection, which is Istio's form of circuit breaking.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: coupon
  namespace: shop
spec:
  hosts:
    - coupon
  http:
    - route:
        - destination:
            host: coupon
      timeout: 1s
      retries:
        attempts: 2
        perTryTimeout: 300ms
        retryOn: 5xx,connect-failure,reset
---
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: coupon
  namespace: shop
spec:
  host: coupon
  trafficPolicy:
    connectionPool:
      tcp:
        maxConnections: 50
      http:
        http1MaxPendingRequests: 20
        maxRequestsPerConnection: 10
    outlierDetection:
      consecutive5xxErrors: 5
      interval: 10s
      baseEjectionTime: 30s
      maxEjectionPercent: 50
```

*In Istio, attempts is the number of retries, so one try plus two retries at 300 ms each fits inside the 1 second total.*

`outlierDetection` ejects any single coupon pod that returns 5 errors in a row for 30 seconds, and `maxEjectionPercent: 50` keeps at least half the pods in rotation. To see these protections working, read the sidecar's Envoy stats.

```bash
kubectl exec -n shop deploy/checkout -c istio-proxy -- pilot-agent request GET stats | grep 'coupon.shop' | grep -E 'ejections_active|pending_overflow|upstream_rq_retry:|upstream_rq_timeout'
```

During a coupon slowdown on an Istio 1.27 cluster, the output looks like this; your counts will differ.

```plaintext
cluster.outbound|8080||coupon.shop.svc.cluster.local.outlier_detection.ejections_active: 1
cluster.outbound|8080||coupon.shop.svc.cluster.local.upstream_rq_pending_overflow: 312
cluster.outbound|8080||coupon.shop.svc.cluster.local.upstream_rq_retry: 1874
cluster.outbound|8080||coupon.shop.svc.cluster.local.upstream_rq_timeout: 96
```

One pod is ejected, 312 requests were rejected by the pending queue limit instead of piling up, and 96 calls hit the timeout. Each of those numbers is a fault that did not become a checkout failure.

---

## 8. Mira's Fix, Step by Step

1. **List every dependency** of checkout and mark each one critical or optional.
2. **Set timeouts everywhere** from p99 data: 300 ms for coupons, 2 seconds for payments.
3. **Retry in one layer only:** the Istio VirtualService retries; the app code does not.
4. **Add a bulkhead and breaker** for coupons with Resilience4j, using the config above.
5. **Write the fallback:** if coupons fail, place the order at full price and show a notice.
6. **Test it:** inject 5 seconds of delay into coupons in staging and confirm checkout latency stays flat.

![Request path in two rows. First row, left to right: the customer taps Pay, a checkout request. Then a yellow bulkhead, max 20 coupon calls. Then a yellow circuit breaker, closed or open. Second row: the coupon call with a 300 ms timeout and 2 retries, then a black fallback node, the order goes through with no coupon.](../images/sre-fault-tolerance/1796026801686-319594857.png)

*Each layer stops a coupon fault before it can reach the customer.*

Three weeks later a coupon deploy went wrong again during the Saturday sale. The breaker opened within 15 seconds, about 1,400 orders went through at full price with a notice, and checkout p99 stayed at 410 ms. Customer support credited the missed discounts later. Nobody lost an order.

> 💡 **The mindset shift**
> 
> Before the fix, Mira asked how to keep the coupon service up. After it, the question was how checkout should behave when coupons are down. You cannot control every dependency, but you can always control how you call it.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: retries without backoff and jitter make an outage worse.
- Reality: a slow dependency is often more dangerous than a dead one.
- Reality: a fallback can be as simple as skipping an optional feature.
- Reality: you only know it works after injecting faults on purpose.

**❌ Cons**

- Myth: more retries always mean more reliability.
- Myth: if a service is up, it cannot hurt its callers.
- Myth: fault tolerance needs a complex framework.
- Myth: setting the config is the same as being fault tolerant.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No timeout on a client | Threads wait forever on a slow call | Set connect and read timeouts on every call |
| Retrying non idempotent calls | Customers charged twice | Use idempotency keys or do not retry |
| Retries at every layer | One click becomes 27 calls | Retry at one layer only |
| Timeout longer than the caller's | Work continues after the user left | Keep inner timeouts shorter than outer ones |
| One shared thread pool | One dependency starves the rest | Use bulkheads per dependency |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Fault tolerance versus redundancy? | Spares versus behaviour under failure; you need both |
| How do you pick a timeout? | From p99 latency, shorter than the caller's own timeout |
| Why add jitter to retries? | Stops synchronised retry storms after an outage |
| Explain the circuit breaker states. | Closed, open, half open, with thresholds and wait time |
| What is a bulkhead? | A per dependency limit so one slow call cannot use every thread |

#### A weak answer and a strong one

> Fault tolerance means the system does not fail. We use retries and Kubernetes restarts pods if something breaks.

> Fault tolerance means the service keeps working when parts fail. I start by sorting dependencies into critical and optional. Every call gets a timeout from p99 data, retries happen in one layer with backoff and jitter, and only for idempotent calls. Optional dependencies get a bulkhead, a circuit breaker and a fallback. Then I prove it by injecting latency in staging and checking the caller's p99 stays flat.

The strong answer is a method, not a list of buzzwords, and it ends with how the candidate proves the design works.

---

## 11. Try This Today

Practise on your laptop for free in about 30 minutes with Docker and the httpbin test server.

- **Start a test server:** run `docker run -d -p 8080:80 kennethreitz/httpbin`. It has endpoints that delay or fail on demand.
- **Feel a missing timeout:** run `curl http://localhost:8080/delay/8` and wait. Then add `--max-time 1` and compare.
- **Test retries:** point the Python function above at `http://localhost:8080/status/503` and print each attempt with its sleep time.
- **Add a fallback:** wrap the call so a `None` result returns a default value, and time how long the fallback path takes.

---

## 12. Key Takeaways

- Fault tolerance is how a system behaves while parts of it fail, not just how many copies it has.
- Every network call needs a timeout based on real latency data.
- Retry only at one layer, with exponential backoff, jitter and idempotency keys.
- Circuit breakers fail fast when a dependency is broken; bulkheads stop one dependency using every thread.
- Optional features need fallbacks, and only fault injection proves they work.
- Next up is **Disaster Recovery**, which covers what to do when the failure is not one dependency but a whole database, account or region.
