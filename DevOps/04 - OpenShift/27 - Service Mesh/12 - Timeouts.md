# Timeouts

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-timeouts

Saanvi was a DevOps engineer at an insurance aggregator in Gurugram. Customers got car insurance quotes from the `quote` service, which called a `kyc` service to verify PAN details, which in turn called an internal `vendor-adapter` that talked to an outside KYC vendor. Everything ran on OpenShift with OpenShift Service Mesh.

One Monday morning the KYC vendor started accepting connections and then not answering. Calls hung for about two minutes each. Within seconds every one of the 200 Tomcat threads in the quote pods was stuck waiting on kyc. The quote page stopped loading for everyone, even people who had already finished KYC. The outage lasted 26 minutes and about 4,000 quotes failed. In the postmortem, Saanvi found that not a single hop in the chain had a timeout. The mesh had been politely waiting forever.

![Map of this topic. A black header node reads Timeouts and points to six parts. Why no timeout hurts: threads pile up. Timeouts with retries: one budget for all tries. Timeouts at every hop: outer longer than inner. Test and observe: fault delay, UT and 504. VirtualService timeout: off unless you set it. And interview questions: what they really ask.](../images/openshift-timeouts/1796031825493-966941231.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Timeouts Are and Why They Matter

> 💡 **In one line**
> 
> A timeout is the longest a caller will wait for an answer before giving up and returning an error, and in a service mesh the caller's Envoy sidecar enforces it, so one slow dependency fails fast instead of holding threads, connections and users hostage.

A slow service is often worse than a dead one. A dead service fails in milliseconds and the caller moves on. A slow one keeps every caller waiting, and each waiting request holds a thread, a connection and memory.

The maths from Saanvi's outage is simple. The quote service received about 25 requests per second that needed KYC. With each one stuck for 120 seconds, 200 threads were gone in 8 seconds. After that, even requests that never touched kyc had no thread to run on. One missing timeout turned a vendor problem into a full site outage.

> **Note**
> 
> In Istio, and so in OpenShift Service Mesh, the HTTP request timeout on a route is disabled by default. Unless you set one, the sidecar waits as long as the connection stays open.

---

## 2. Timeouts at Every Hop

A request to the quote page crosses several hops, and each hop can have its own timeout. The rule is that outer timeouts must be longer than inner ones, so the innermost hop fails first and every layer above it gets a clear error with time left to respond.

![Timeouts along one request, drawn in two rows. Top row: the OpenShift router, HAProxy with a 30 second default, sends to the ingress gateway, whose route to quote has a 10 second timeout, then to the quote sidecar, highlighted yellow, whose call to kyc has a 3 second timeout. Bottom row: the kyc sidecar, also yellow, whose call to the adapter has a 2 second timeout, sends to the vendor-adapter, shown black, which calls the KYC vendor.](../images/openshift-timeouts/1796031831823-686488025.png)

*Each hop gets a shorter timeout than the hop in front of it: 30s, 10s, 3s, 2s.*

| Timeout | Where it is set | Default | What it limits |
|---|---|---|---|
| Route timeout | haproxy.router.openshift.io/timeout annotation on the OpenShift Route | 30s | Time the router waits for the backend |
| Request timeout | timeout on an http route in a VirtualService | Disabled | Whole HTTP request, including all retries |
| Per try timeout | retries.perTryTimeout in a VirtualService | Same as the request timeout | One single attempt |
| Connect timeout | connectionPool.tcp.connectTimeout in a DestinationRule | 10s | Opening a TCP connection to a pod |
| HTTP idle timeout | connectionPool.http.idleTimeout in a DestinationRule | 1h | How long an unused upstream connection stays open |

---

## 3. Setting a Request Timeout in a VirtualService

The request timeout lives on the http route. It applies to callers inside the mesh that use this host, and the caller's sidecar enforces it.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: kyc
  namespace: kyc
spec:
  hosts:
    - kyc.kyc.svc.cluster.local
  http:
    - route:
        - destination:
            host: kyc.kyc.svc.cluster.local
            port:
              number: 8080
      timeout: 3s
```

*Any call to kyc from inside the mesh now gives up after 3 seconds.*

When the timeout fires, the caller's sidecar cancels the upstream request and returns HTTP 504 with a short body. On Saanvi's staging cluster, with the vendor made slow on purpose, a call from the quote pod looked like this:

```bash
oc exec -n quote deploy/quote -c quote -- \
  curl -s -w '\n%{http_code} %{time_total}s\n' http://kyc.kyc.svc:8080/verify/ABCDE1234F
```

```plaintext
upstream request timeout
504 3.004812s
```

Three seconds, a clear 504, and the thread is free again. The quote app can now catch that error and show something useful, such as "KYC verification is taking longer than usual, we will email your quote".

---

## 4. Timeouts With Retries

The request timeout and the retry policy share one budget. `timeout` is the total time across every try, and `perTryTimeout` is the limit for each single try. Saanvi used both on the kyc route:

```yaml
http:
  - route:
      - destination:
          host: kyc.kyc.svc.cluster.local
          port:
            number: 8080
    timeout: 3s
    retries:
      attempts: 2
      perTryTimeout: 1s
      retryOn: gateway-error,connect-failure,refused-stream
```

*Up to 3 tries of 1 second each, all inside a 3 second total. KYC lookups are read only, so they are safe to retry.*

![Timeline of one call from top to bottom. Quote calls kyc and a 3 second budget starts, shown black. Try 1 on kyc pod A gets no answer in 1 second, shown grey. After a backoff, try 2 goes to kyc pod B. Try 2 answers in 0.4 seconds, highlighted yellow. A 200 goes back to quote at about 1.5 seconds, shown black. A dotted branch from the second try, labelled if pod B fails too, leads to a grey node saying that if every try fails, quote gets a 504 by 3 seconds at the latest.](../images/openshift-timeouts/1796031832835-347228408.png)

*perTryTimeout stops one stuck pod from eating the whole budget. timeout guarantees an answer by a fixed time.*

> 💡 **The budget rule**
> 
> perTryTimeout times the number of tries should fit inside timeout, and timeout should be shorter than whatever is calling you. If quote has 3 seconds for kyc and kyc has 2 seconds for the adapter, kyc still has a second left to return a clean error instead of being cut off mid sentence.

If you set `perTryTimeout` without `timeout`, each try is limited but the total is not. Always set both on routes that retry.

---

## 5. Connection Timeouts and the OpenShift Route

The VirtualService timeout covers HTTP requests. Two other limits matter. A DestinationRule controls how long a sidecar waits to open a TCP connection, which also applies to plain TCP services where HTTP timeouts do not exist.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: vendor-adapter
  namespace: kyc
spec:
  host: vendor-adapter.kyc.svc.cluster.local
  trafficPolicy:
    connectionPool:
      tcp:
        connectTimeout: 500ms
      http:
        idleTimeout: 300s
```

*Inside one cluster a connection should open in milliseconds, so 500ms is generous. Idle connections close after 5 minutes instead of the 1 hour default.*

At the edge, the OpenShift router has its own timeout, 30 seconds by default. A report export endpoint that genuinely takes 50 seconds needs a longer one, set with an annotation on the Route:

```bash
oc annotate route quote-reports -n quote --overwrite haproxy.router.openshift.io/timeout=60s
oc get route quote-reports -n quote -o jsonpath='{.metadata.annotations.haproxy\.router\.openshift\.io/timeout}{"\n"}'
```

```plaintext
route.route.openshift.io/quote-reports annotated
60s
```

Raise the router timeout only for the routes that need it, and make sure the mesh timeouts behind it are shorter, or the router will cut the request off before the mesh can return its own error.

---

## 6. Testing and Observing Timeouts

A timeout you have never seen fire is a guess. Istio fault injection lets you add a delay on purpose. Like the Istio documentation examples, Saanvi injected the delay one hop deeper than the timeout under test: on the kyc to vendor-adapter route, only for requests carrying a test header.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: vendor-adapter
  namespace: kyc
spec:
  hosts:
    - vendor-adapter.kyc.svc.cluster.local
  http:
    - match:
        - headers:
            x-test-delay:
              exact: "true"
      fault:
        delay:
          fixedDelay: 5s
          percentage:
            value: 100
      route:
        - destination:
            host: vendor-adapter.kyc.svc.cluster.local
    - route:
        - destination:
            host: vendor-adapter.kyc.svc.cluster.local
      timeout: 2s
```

*Requests with x-test-delay: true are held for 5 seconds. Everyone else gets the normal route with its 2 second timeout. The kyc app must pass the header along for this to work.*

Next, confirm the sidecar really has the timeout. Istio writes it into the Envoy route; a route with no timeout shows `0s`, which means disabled.

```bash
istioctl proxy-config route deploy/quote -n quote --name 8080 -o json \
  | jq -r '.[0].virtualHosts[] | select(.name | startswith("kyc")) | .routes[0].route.timeout'
```

```plaintext
3s
```

When a timeout fires, the caller's access log shows response code 504 with the Envoy flag `UT`, upstream request timeout. In Prometheus, the same flag is a label on the standard metric:

```plaintext
sum(rate(istio_requests_total{reporter="source", destination_service_name="kyc", response_code="504", response_flags="UT"}[5m]))
```

---

## 7. Saanvi's Fix, Step by Step

1. **Draw the chain:** list every hop for the quote page with Kiali, from the OpenShift Route to the vendor-adapter.
2. **Set a budget from the outside in:** router 30s, gateway route to quote 10s, quote to kyc 3s, kyc to vendor-adapter 2s.
3. **Write the VirtualServices:** add `timeout` to each route, plus `perTryTimeout` where there are retries.
4. **Add connection limits:** a DestinationRule with a 500ms `connectTimeout` for in cluster services.
5. **Handle the error in code:** quote catches the 504 from kyc and shows a "KYC pending" message instead of a broken page.
6. **Prove it:** inject a 5 second delay with a test header in staging and confirm the 504 arrives at 3 seconds.
7. **Alert on it:** page the on call engineer when the UT rate on kyc stays above 2% for 5 minutes.

Six weeks later the KYC vendor hung again for 40 minutes. This time the vendor-adapter calls failed at 2 seconds, kyc returned a clean error, and quote kept issuing quotes with a "KYC pending" note. Thread usage in the quote pods never went above 30%. Customers barely noticed, and the alert told the team exactly which hop was slow.

---

## 8. Common Myths

**✅ Pros**

- Reality: Istio route timeouts are disabled by default, so you must set them yourself.
- Reality: a slow dependency is often more dangerous than a dead one, because it holds resources.
- Reality: inner timeouts must be shorter than outer ones, or the outer layer cuts the request off first.
- Reality: the timeout covers all retries together; perTryTimeout limits each single try.

**❌ Cons**

- Myth: the mesh has a sensible timeout out of the box.
- Myth: a service that answers slowly is better than one that fails.
- Myth: the same long timeout everywhere is the safe choice.
- Myth: each retry gets a fresh copy of the full timeout.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No timeout on calls to slow dependencies | Threads and connections pile up until the caller dies | Set timeout on every http route that leaves your service |
| Inner timeout longer than outer | The router or gateway gives up first with a vague error | Shrink timeouts from the edge inwards |
| perTryTimeout without timeout | Retries can run far longer than the user will wait | Always set both, with all tries fitting inside timeout |
| Raising the router timeout for everything | Slow requests tie up the router for every app | Annotate only the routes that need a longer timeout |
| Never testing the timeout | The value in Git is not what the sidecar runs | Use fault delay in staging and istioctl proxy-config route |

---

## 10. Interview Questions on This Topic

Timeouts come up in SRE and platform interviews, usually right after a question on retries.

| Question | What a strong answer includes |
|---|---|
| What is the default HTTP timeout in Istio? | Disabled on routes; you set timeout on the VirtualService http route |
| timeout vs perTryTimeout? | Total budget across all tries vs limit on a single try |
| How do you choose timeout values across hops? | Outer longer than inner, based on real p99 latency plus headroom |
| What does a timeout look like in logs? | 504 with response flag UT and body upstream request timeout |
| How do you test a timeout? | Fault injection delay one hop deeper in staging, then check proxy-config |

#### A weak answer and a strong one

> I would set a timeout of 60 seconds everywhere so requests do not fail.

> Istio has no route timeout by default, so I set one on every VirtualService route that calls a dependency. I size them from p99 latency and shrink them from the edge inwards, like 30, 10, 3 and 2 seconds. Where there are retries, perTryTimeout times the tries fits inside timeout. I test with a fault delay in staging and alert on the UT flag. After we did this, a 40 minute vendor outage turned into a KYC pending message instead of a full site outage.

The strong answer shows that a timeout is a design decision about failure, not just a number in YAML.

---

## 11. Try This Today

About 40 minutes on kind or minikube with upstream Istio, which uses the same VirtualService fields as OpenShift Service Mesh.

- **Install:** `istioctl install --set profile=demo --set meshConfig.accessLogFile=/dev/stdout`, enable injection on a namespace and deploy the Istio `httpbin` and `curl` samples.
- **Call a slow endpoint:** from the curl pod run `curl -s -o /dev/null -w '%{http_code} %{time_total}\n' http://httpbin:8000/delay/5` and note that it waits the full 5 seconds.
- **Add a timeout:** create a VirtualService for httpbin with `timeout: 2s`, call again and confirm a 504 at about 2 seconds.
- **Read the evidence:** check the curl pod's istio-proxy log for `UT`, and run `istioctl proxy-config route` on the curl pod to see the 2s timeout.

---

## 12. Key Takeaways

- A slow dependency without a timeout can exhaust every thread in the caller and take the whole site down.
- Istio route timeouts are disabled by default; set timeout on each VirtualService http route.
- Shrink timeouts from the edge inwards: router, gateway, then each service hop.
- timeout is the total budget across retries, perTryTimeout is the limit for one try.
- Timeouts show up as 504 with the UT flag; test them with fault injection and confirm with istioctl.
- Next up is **Circuit breaking**, which shows how the mesh stops sending traffic to a struggling service altogether, so it can recover instead of being buried.
