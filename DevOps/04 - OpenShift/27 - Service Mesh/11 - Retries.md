# Retries

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-retries

Aarav was an SRE at a food delivery startup in Hyderabad, running about 30 services on OpenShift with OpenShift Service Mesh. Every evening rollout of the `pricing` service caused a small burst of 503 errors, around 2% of requests for a minute, while old pods shut down. Customers saw a red "Something went wrong" banner on the cart page. The product team wanted it gone before the Diwali sale.

Aarav read that the mesh can retry failed calls, and added `retries: attempts: 4` to the VirtualServices for the gateway, frontend, cart and pricing. The rollout blips disappeared. Then on the first sale evening, pricing slowed down because of a database lock. Every layer retried, the retries retried, and pricing got hit with many times its normal traffic. The site was down for 38 minutes at 8 PM, the busiest slot of the year, and the business estimated ₹18 lakh in lost orders. Retries had fixed a small problem and created a big one.

![Map of this topic. A black header node reads Retries and points to six parts. How the sidecar retries: new pod, small backoff. Retry storms: layers multiply load. VirtualService retries: attempts and perTryTimeout. Seeing retries: routes, logs and metrics. What to retry: retryOn conditions. And interview questions: what they really ask.](../images/openshift-retries/1796031580521-56065303.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Retries Are in a Service Mesh

> 💡 **In one line**
> 
> A mesh retry is the caller's Envoy sidecar automatically sending a failed request again, usually to a different pod, after a short backoff, so that brief failures like a pod restarting never reach the application, as long as the request is safe to send twice.

Without a mesh, every team writes retry loops in code, in Java, Go and Node, each with different rules. In OpenShift Service Mesh, retries are configured once in the Istio `VirtualService` resource and enforced by the sidecar of the *calling* pod. The app makes one call and gets one answer.

Retries are perfect for **transient** failures: a pod being replaced, a connection reset, a node draining. They are dangerous for **overload** failures, where the service is failing because it already has too much work. Telling those two apart is the whole skill.

---

## 2. How the Sidecar Retries

When the cart app calls pricing, the request goes to the cart pod's own sidecar first. That sidecar picks a pricing pod, sends the request, and if the response matches the retry conditions, waits a short time and tries again.

![Retry flow drawn in two rows. Top row: the cart app calls pricing once. The cart sidecar, highlighted yellow, owns the retry policy. It sends to pricing pod 1, shown grey, which is restarting and returns 503. Bottom row: the sidecar waits a backoff of about 25 milliseconds plus jitter, then sends to pricing pod 2, a different host, which returns 200 OK. The cart app, shown black, sees one clean 200.](../images/openshift-retries/1796031586292-861493240.png)

*The application makes one call. The sidecar quietly handles the failed attempt and the retry.*

- **Different host:** Istio adds Envoy's previous hosts predicate, so a retry prefers a pod that has not already failed this request.
- **Backoff:** Envoy waits between attempts using exponential backoff with jitter, starting from a base of 25 ms by default, so retries do not all land at the same instant.
- **Default policy:** even with no retries in your VirtualService, Istio retries HTTP requests up to 2 times on `connect-failure`, `refused-stream`, `unavailable`, `cancelled` and `retriable-status-codes`.

That last point surprises people. Your mesh already retries. You can change the mesh wide default with `meshConfig.defaultHttpRetryPolicy`, which in OpenShift Service Mesh 3 lives under `spec.values.meshConfig` of the `Istio` resource.

---

## 3. Configuring Retries in a VirtualService

Here is the policy Aarav eventually settled on for pricing. It sits on the route that callers inside the mesh use.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: pricing
  namespace: shop
spec:
  hosts:
    - pricing.shop.svc.cluster.local
  http:
    - match:
        - method:
            exact: GET
      route:
        - destination:
            host: pricing.shop.svc.cluster.local
            port:
              number: 8080
      timeout: 3s
      retries:
        attempts: 2
        perTryTimeout: 1s
        retryOn: gateway-error,connect-failure,refused-stream
    - route:
        - destination:
            host: pricing.shop.svc.cluster.local
            port:
              number: 8080
      retries:
        attempts: 0
```

*GET requests get up to 2 retries. Every other method gets none, because a repeated POST could apply a coupon or create an order twice.*

| Field | What it means | Aarav's value |
|---|---|---|
| attempts | Number of retries after the first try, so 2 means up to 3 tries | 2 |
| perTryTimeout | How long each single try may take before it counts as failed | 1s |
| retryOn | Comma separated conditions that trigger a retry | gateway-error,connect-failure,refused-stream |
| timeout | Overall limit for the request across all tries | 3s |
| retryRemoteLocalities | Whether retries may go to pods in other zones or regions | not set, so false |

Notice how the numbers fit together: 3 tries of 1 second each fit inside the 3 second overall timeout. If perTryTimeout times attempts is bigger than the timeout, the later retries never get a chance to run. Setting `attempts: 0` switches retries off for that route, including the default policy.

---

## 4. What to Retry: retryOn Conditions

`retryOn` uses Envoy's retry conditions. Choosing them well matters more than the number of attempts.

| Condition | Retries when | Safe for non idempotent calls? |
|---|---|---|
| connect-failure | The TCP connection to the pod could not be made | Yes, the request never reached the app |
| refused-stream | The upstream refused the HTTP/2 stream before processing | Yes, nothing was processed |
| gateway-error | The response is 502, 503 or 504 | Only for idempotent requests |
| 5xx | Any 5xx response, or a reset or timeout | Only for idempotent requests, and use carefully |
| reset | The connection was reset or timed out mid request | No, the app may have done the work |
| retriable-4xx | The response is 409 Conflict | Depends on what the 409 means |

> **Note**
> 
> A request is idempotent when sending it twice has the same effect as sending it once. GET, PUT with a full object and DELETE usually are. POST usually is not, unless the API takes an idempotency key that the server checks.

---

## 5. Retry Storms: How Retries Multiply

This is what took Aarav's site down. Retries at each layer multiply. With `attempts: 4`, each layer can try up to 5 times. When pricing slowed down, every layer above it started retrying at once.

![Retry storm as a top to bottom chain. One user request, shown black, reaches the gateway with attempts 4, so up to 5 tries. The frontend sidecar can then make up to 25 calls to cart. The cart sidecar, highlighted yellow, can make up to 125 calls to pricing. Pricing, already slow and shown grey, is now drowning in retries. The final black node is the fix: retry at one layer, attempts 2, budgeted.](../images/openshift-retries/1796031587531-408805218.png)

*5 tries at each of three layers means up to 5 x 5 x 5 = 125 calls to the service that is already struggling.*

A service that is failing because of overload gets more load from every retry, so it fails more, so there are more retries. This feedback loop is called a **retry storm**. Fewer retries and a proper timeout would have let pricing recover in a minute or two.

> 💡 **The rule Aarav wrote on the team wiki**
> 
> Retry at one layer only, as close to the failing service as possible. Keep attempts at 1 or 2. Retry only conditions that mean the request never ran, or only idempotent requests. And put a cap on retries in the DestinationRule so a storm cannot grow without limit.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: pricing
  namespace: shop
spec:
  host: pricing.shop.svc.cluster.local
  trafficPolicy:
    connectionPool:
      http:
        maxRetries: 20
```

*maxRetries caps how many retries may be in flight to all pricing pods at once from each calling sidecar. Retries beyond the cap are not sent, which stops a storm from growing.*

---

## 6. Seeing Retries Happen

Retries are invisible to the app, so you need to know where to look. First, confirm what policy the sidecar actually has. This uses `istioctl` and `jq`; the output is from Aarav's cluster, trimmed.

```bash
istioctl proxy-config route deploy/cart -n shop --name 8080 -o json \
  | jq '.[0].virtualHosts[] | select(.name | startswith("pricing")) | .routes[0].route.retryPolicy'
```

```plaintext
{
  "retryOn": "gateway-error,connect-failure,refused-stream",
  "numRetries": 2,
  "perTryTimeout": "1s",
  "retryHostPredicate": [
    {
      "name": "envoy.retry_host_predicates.previous_hosts"
    }
  ],
  "hostSelectionRetryMaxAttempts": "5"
}
```

Next, look for requests that failed even after all retries. Envoy marks them with the response flag `URX`, upstream retry limit exceeded. With access logs turned on in the mesh, they appear in the caller's sidecar log:

```bash
oc logs deploy/cart -n shop -c istio-proxy --since=10m | grep -c ' URX '
```

```plaintext
37
```

For trends, query the standard Istio metric in Prometheus, which carries the same flag as a label:

```plaintext
sum(rate(istio_requests_total{reporter="source", destination_service_name="pricing", response_flags="URX"}[5m]))
```

A rising URX rate means retries are no longer hiding the problem. A high overall request rate to pricing with a flat user traffic graph means retries are adding load, which is the early sign of a storm.

---

## 7. Aarav's Fix, Step by Step

1. **Remove the layered retries:** set `attempts: 0` on the gateway and frontend routes so only one layer retries.
2. **Retry close to the problem:** keep retries only on the cart to pricing route, with `attempts: 2` and `perTryTimeout: 1s`.
3. **Retry only safe calls:** split the route so GET retries and POST does not.
4. **Pick narrow conditions:** `gateway-error,connect-failure,refused-stream` instead of `5xx`.
5. **Cap the storm:** add `maxRetries` in the pricing DestinationRule.
6. **Fix the real cause of rollout 503s:** add a readiness probe and a `preStop` sleep so pods stop getting traffic before they shut down.
7. **Watch it:** add a Grafana panel for the URX rate and an alert when it stays above 1% for 5 minutes.

At the next sale, the pricing database locked up again for about 90 seconds. This time pricing saw only a small rise in traffic, users got a quick error on a few cart refreshes, and the service recovered on its own. Rollout 503s stayed at zero, because the probes fixed them at the source and the retries caught the rest.

---

## 8. Common Myths

**✅ Pros**

- Reality: retries help with brief, random failures and hurt when a service is overloaded.
- Reality: Istio already retries twice on a few safe conditions, even with no retries configured.
- Reality: retries can repeat side effects, so POST calls need idempotency keys or no retries.
- Reality: retries at several layers multiply, so one layer with 1 or 2 attempts is usually enough.

**❌ Cons**

- Myth: more retries always means more reliability.
- Myth: if the VirtualService has no retries block, the mesh never retries.
- Myth: the mesh only retries requests that are safe to repeat.
- Myth: every service should have its own retries to be safe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Retries on every layer | One failure becomes dozens of calls and a retry storm | Retry at one layer, close to the failing service |
| Retrying POST on 5xx | Orders, payments or coupons get applied twice | Retry only idempotent routes, or use idempotency keys |
| perTryTimeout x attempts bigger than timeout | Later retries never run | Make all tries fit inside the overall timeout |
| Using retries to hide rollout errors | The real cause stays and costs latency | Fix readiness probes and graceful shutdown too |
| Never checking the live config | The policy you wrote is not the policy running | Use istioctl proxy-config route to confirm |

---

## 10. Interview Questions on This Topic

Retries are a favourite SRE interview topic because a wrong answer reveals a lack of production experience very quickly.

| Question | What a strong answer includes |
|---|---|
| Where are mesh retries configured and enforced? | In the VirtualService, enforced by the caller's sidecar |
| What does attempts: 2 mean? | Up to 2 retries after the first try, so 3 tries in total |
| Does Istio retry by default? | Yes, 2 retries on connect-failure, refused-stream, unavailable, cancelled, retriable-status-codes |
| What is a retry storm? | Retries at several layers multiplying load on an already failing service |
| Which requests are safe to retry? | Idempotent ones, or any request that never reached the app |

#### A weak answer and a strong one

> I would add retries with 5 attempts so the service is more reliable.

> I retry at one layer only, usually the caller closest to the flaky service, with attempts 2, a perTryTimeout that fits inside the route timeout, and retryOn limited to connect-failure, refused-stream and gateway-error on idempotent routes. I cap retries with maxRetries and watch the URX flag. On my last team, layered retries turned a slow database into a 38 minute outage, and this setup is what stopped it happening again.

The strong answer knows the cost of retries, not just the benefit. Interviewers look for that balance.

---

## 11. Try This Today

This takes about 40 minutes on a laptop with kind or minikube and upstream Istio, which uses the same VirtualService API as OpenShift Service Mesh.

- **Install:** `istioctl install --set profile=demo --set meshConfig.accessLogFile=/dev/stdout`, then label a namespace for injection and deploy the Istio `httpbin` and `curl` samples.
- **Make it fail:** call `http://httpbin:8000/status/503` from the curl pod and count the lines in the httpbin sidecar log. You will see the first try plus the default retries.
- **Change the policy:** add a VirtualService for httpbin with `attempts: 4` and `retryOn: gateway-error`, call again and count again. You should see 5 log lines.
- **Turn it off:** set `attempts: 0`, confirm only one line appears, and check the route with `istioctl proxy-config route`.

---

## 12. Key Takeaways

- Mesh retries are done by the caller's sidecar, usually to a different pod, with a short backoff.
- Istio retries twice on a few safe conditions by default; attempts: 0 turns that off for a route.
- attempts counts retries after the first try, and all tries must fit inside the overall timeout.
- Retry only idempotent requests or requests that never reached the app, at one layer only.
- Retries across layers multiply into storms; cap them with maxRetries and watch the URX flag.
- Next up is **Timeouts**, which shows how to stop slow calls from tying up every service in the chain, and how timeouts and retries must be set together.
