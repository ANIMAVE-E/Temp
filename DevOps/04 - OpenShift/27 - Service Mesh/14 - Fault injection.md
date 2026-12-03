# Fault injection

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-fault-injection

Aadhya was the site reliability engineer at a bus ticketing company in Chennai. Their booking platform ran on OpenShift, and the Pongal sale was the biggest week of the year, with about 1,500 bookings a minute at peak. On the first morning of the sale, a database lock made the seat inventory service slow. Its replies went from 80 milliseconds to around 6 seconds.

Inventory never went down, it just got slow. But the booking service called it with no timeout, so every booking request sat waiting. In a few minutes all 200 worker threads in each booking pod were stuck, and the whole booking page started failing. It took 38 minutes to find and clear the lock. About 9,000 bookings failed, worth close to ₹76 lakh in tickets at an average fare of ₹850.

The post incident review had one uncomfortable line: *we never tested what happens when inventory is slow*. The cluster already ran OpenShift Service Mesh 3. Aadhya learned that the mesh could make inventory slow on purpose, for test traffic only, any day of the week.

![Map of this topic. A black header node, Fault injection, points to six parts. The idea, break things on purpose. Where it happens, the caller's sidecar. Delay faults, add 5 seconds. Abort faults, return 503 on demand. Game day, Aadhya's sale rehearsal. Interview questions, what they really ask.](../images/openshift-fault-injection/1796031525395-628158521.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Fault Injection Is

> 💡 **In one line**
> 
> Fault injection is deliberately adding delays or error responses to calls between services, using mesh routing rules, so you can see how the rest of the system behaves when a dependency is slow or failing before a real outage shows you.

In OpenShift Service Mesh, which is built on Istio, fault injection is part of the **VirtualService**. You add a `fault` block to a route, and the Envoy proxy either waits before forwarding the request or answers with an error without forwarding it at all. No code changes, no special build, and you remove it by deleting a few lines of YAML.

There are two kinds of fault:

- **Delay:** the proxy holds the request for a fixed time, for example 5 seconds, then sends it on. This copies a slow database, a busy dependency or a bad network.
- **Abort:** the proxy returns an error, such as HTTP 503, and the real service never sees the request. This copies a crashed or overloaded dependency.

Fault injection is a form of chaos engineering, but at the application layer. You are not killing pods or nodes. You are testing one question at a time: does my service handle a slow or failing dependency well?

---

## 2. Where the Fault Actually Happens

Like all VirtualService rules, faults are applied on the **client side**. When the booking pod calls inventory, the request leaves through the Envoy sidecar in the booking pod. That sidecar has the fault rule that **istiod** pushed to it, and its fault filter decides whether to delay the request, abort it or let it pass.

![How a fault is applied. At the top, the booking pod calls inventory on port 8080, and istiod, in grey, pushes the fault rule. Both point to the Envoy sidecar in the booking pod, highlighted in yellow, whose fault filter checks the rules. On the delay path it waits 5 seconds and then forwards the request to the inventory pod, which answers normally. On the abort path it returns 503 straight away, shown in black, and inventory is never called.](../images/openshift-fault-injection/1796031526477-772967350.png)

*The fault is created inside the caller's proxy. The target service runs normally the whole time.*

Three things follow from this design.

- **The target is untouched:** inventory pods see no extra load from an abort test, and their metrics stay clean.
- **Only meshed callers are affected:** a pod without a sidecar calls inventory directly and never sees the fault.
- **Retries and timeouts switch off:** the Istio reference says that when faults are enabled on a route, the timeout and retry settings of that route are not applied. So an injected fault tests your *application's* handling, not the mesh's retry policy.

---

## 3. Injecting a Delay

Aadhya wanted booking to see a slow inventory, but only for test traffic. This VirtualService adds a 5 second delay to half of the inventory calls that carry the header `x-chaos-test: delay`. Everything else takes the normal route.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: inventory
  namespace: tickets
spec:
  hosts:
    - inventory.tickets.svc.cluster.local
  http:
    - name: chaos-delay
      match:
        - headers:
            x-chaos-test:
              exact: "delay"
      fault:
        delay:
          fixedDelay: 5s
          percentage:
            value: 50.0
      route:
        - destination:
            host: inventory.tickets.svc.cluster.local
    - name: default
      route:
        - destination:
            host: inventory.tickets.svc.cluster.local
```

*The first rule only matches test traffic. The second rule is the normal route for every real customer.*

- **match.headers:** limits the fault to requests carrying the test header. The booking service already forwards tracing headers, so the team added this one to the same list.
- **fixedDelay:** how long the proxy waits, written as a duration like `5s` or `500ms`.
- **percentage.value:** the share of matching requests that get the fault. Always set it explicitly so nobody has to guess the default.

```bash
oc -n tickets apply -f inventory-delay.yaml
oc -n tickets get virtualservice inventory
```

```plaintext
virtualservice.networking.istio.io/inventory created
NAME        GATEWAYS   HOSTS                                     AGE
inventory              ["inventory.tickets.svc.cluster.local"]   4s
```

Now call booking four times with the header and time each request. The calls start inside a meshed curl pod in the same namespace.

```bash
#!/usr/bin/env bash
set -euo pipefail
for i in 1 2 3 4; do
  printf 'request %s: ' "$i"
  oc -n tickets exec deploy/curl -c curl -- \
    curl -s -o /dev/null -w '%{http_code} %{time_total}s\n' \
    -H 'x-chaos-test: delay' \
    'http://booking:8080/api/seats?bus=TN01-4471'
done
```

*check-delay.sh: prints the status code and total time for four test requests.*

```plaintext
request 1: 200 5.231s
request 2: 200 0.118s
request 3: 200 5.207s
request 4: 200 0.104s
```

This is the kind of output you see on a cluster before any fix; your timings will differ. Half the requests took over 5 seconds and booking still returned 200. That means booking simply waited for as long as inventory took. Under sale traffic, that waiting is exactly what filled every thread.

---

## 4. Injecting an Abort

Next question: what does booking do when inventory fails outright? Replace the delay with an abort for 10% of test requests.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: inventory
  namespace: tickets
spec:
  hosts:
    - inventory.tickets.svc.cluster.local
  http:
    - name: chaos-abort
      match:
        - headers:
            x-chaos-test:
              exact: "abort"
      fault:
        abort:
          httpStatus: 503
          percentage:
            value: 10.0
      route:
        - destination:
            host: inventory.tickets.svc.cluster.local
    - name: default
      route:
        - destination:
            host: inventory.tickets.svc.cluster.local
```

*10% of requests carrying x-chaos-test: abort get an immediate 503 from the caller's proxy.*

For gRPC services, use `grpcStatus`, for example `UNAVAILABLE`, in place of `httpStatus`. To check the abort itself, count status codes from 200 requests sent straight to inventory.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc -n tickets exec deploy/curl -c curl -- sh -c '
  for i in $(seq 1 200); do
    curl -s -o /dev/null -w "%{http_code}\n" -H "x-chaos-test: abort" http://inventory:8080/api/stock
  done' | sort | uniq -c
```

*count-abort.sh: sends 200 test requests to inventory and counts each status code.*

```plaintext
    181 200
     19 503
```

Close to 10%, as expected, since each request is chosen at random. If you print the body of an aborted response, Envoy returns the text `fault filter abort`, which is a quick way to tell an injected error from a real one in logs.

> **Note**
> 
> A delay and an abort can sit in the same fault block. They are applied independently, so a request may be delayed, aborted, both or neither, depending on the two percentages.

---

## 5. Fault Injection Compared With Other Chaos Tools

| Tool | What it breaks | Good for | Watch out for |
|---|---|---|---|
| Istio VirtualService fault | Single calls between services: delay or error | Timeouts, fallbacks, error handling | Only affects callers in the mesh |
| oc delete pod or scale to zero | Whole pods of a service | Restart and failover behaviour | Hits every caller, not just test traffic |
| krkn from the Red Hat chaos team | Pods, nodes, network, zones on OpenShift | Cluster level resilience tests | Needs careful scoping on shared clusters |
| Chaos Mesh or LitmusChaos | Pods, network, I/O, stress | Scheduled chaos experiments | Extra operator to install and secure |

Mesh fault injection is the gentlest of these. It needs nothing beyond the mesh you already run, and with a header match it touches only the traffic you choose.

---

## 6. Aadhya's Game Day, Done Properly

Three weeks before the next big sale, Aadhya ran a planned game day with the booking team in a staging namespace that mirrored production.

![A game day in two rows. First row: write a hypothesis, booking survives slow inventory. Then inject small, using the test header on 50 percent of requests. Then observe, highlighted in yellow: p99 latency, errors and threads. Second row: fix what broke, such as adding a timeout and a fallback, then rerun and remove, deleting the fault rule, shown in black.](../images/openshift-fault-injection/1796031527487-222300096.png)

*Every fault test starts with a written hypothesis and ends with the fault rule deleted.*

1. **Write the hypothesis:** if inventory takes 5 seconds, booking still answers within 2 seconds and shows cached seat maps.
2. **Inject:** apply the delay rule for test traffic only, and run a 300 request per second load test with the header.
3. **Observe:** booking p99 climbed to 5.3 seconds and busy threads rose quickly. The hypothesis failed, which is the point of a test.
4. **Fix:** the team added a 1.5 second client timeout on the inventory call and a fallback to the seat map cached a minute earlier.
5. **Rerun:** with the same fault, booking p99 stayed at 1.6 seconds, with zero thread exhaustion.
6. **Clean up:** delete the fault rule and record the result in the runbook.

```bash
oc -n tickets apply -f inventory-default.yaml
oc -n tickets get virtualservice inventory -o yaml | grep -c fault
```

*inventory-default.yaml holds only the normal route. The grep count confirms no fault block is left.*

```plaintext
virtualservice.networking.istio.io/inventory configured
0
```

At the next sale, the inventory database had a slow patch again for about four minutes. Booking served cached seat maps, held p99 under 2 seconds and lost fewer than 50 bookings, all of which the app retried.

> 💡 **What changed**
> 
> The database was just as slow. What changed was that the team had already watched booking fail under a fake slowdown, fixed it and proved the fix, all on a quiet Tuesday instead of during the sale.

---

## 7. Common Myths

**✅ Pros**

- Reality: with a header match, only test requests carry the fault and real users are untouched.
- Reality: faults are YAML in a VirtualService, so no code or image changes are needed.
- Reality: the target service runs normally, because the caller's proxy creates the fault.
- Reality: route level retries and timeouts are not applied while a fault is on that route.

**❌ Cons**

- Myth: fault injection always means breaking production for real users.
- Myth: you need to add special failure code to the service you want to test.
- Myth: an abort test puts extra load on the target service.
- Myth: injected faults also exercise the mesh retry policy on the same route.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fault rule with no match block | Every caller, including customers, gets the fault | Always scope with a header or source label match |
| Leaving the fault rule in place | Random delays appear weeks later | Delete it at the end and check with grep |
| Header not forwarded by the app | The fault never triggers deeper in the call chain | Add the test header to the propagated header list |
| Testing from a pod without a sidecar | No fault appears and the test looks green | Run test clients inside a meshed namespace |
| No hypothesis written first | Nobody knows if the result is good or bad | State the expected latency and error rate up front |

---

## 9. Interview Questions on This Topic

Fault injection comes up in service mesh, SRE and chaos engineering interviews, often as "how would you test resilience".

| Question | What a strong answer includes |
|---|---|
| What faults can Istio inject? | Delay with fixedDelay and abort with httpStatus or grpcStatus, each with a percentage |
| Where is the fault applied? | In the calling pod's Envoy sidecar; the target service is untouched |
| How do you keep it safe? | Header or source label match, small percentage, staging first, remove after |
| Why might mesh retries not help in the test? | Route timeouts and retries are not applied when faults are enabled on that route |
| What did you learn from a test? | A real finding such as a missing timeout and the fix that followed |

#### A weak answer and a strong one

> Fault injection is when you inject faults into the system to test it.

> In OpenShift Service Mesh I add a fault block to a VirtualService. A delay holds requests for a set time and an abort returns a status like 503, each for a set percentage. The caller's sidecar applies it, and I scope it with a test header so customers are never affected. On one game day a 5 second delay on inventory showed our booking service had no timeout, so we added a 1.5 second timeout with a cached fallback and proved it with the same fault.

The strong answer explains both fault types, where they run, how to keep them safe and what a real test found.

---

## 10. Try This Today

You can run the classic Istio fault injection exercise for free on a laptop in under an hour.

- **Set up:** create a kind cluster, install upstream Istio with `istioctl install --set profile=demo`, label the default namespace with `istio-injection=enabled` and deploy the Bookinfo sample from the Istio release folder.
- **Inject a delay:** write a VirtualService for `ratings` with a 7 second delay for requests where the `end-user` header is `jason`, then log in as jason on the product page.
- **Read the result:** the reviews section fails even though ratings is only slow. Work out which timeout inside the sample is shorter than 7 seconds.
- **Inject an abort:** change the fault to an HTTP 500 abort for the same user and see how the page degrades.

The VirtualService fields are the same ones OpenShift Service Mesh 3 uses, so the YAML carries straight over.

---

## 11. Key Takeaways

- Fault injection adds delays or errors to service calls on purpose, so you find weak spots before real outages do.
- A VirtualService fault block supports delay with fixedDelay and abort with httpStatus or grpcStatus, each with a percentage.
- The caller's sidecar applies the fault, so the target runs normally and callers outside the mesh are not affected.
- Scope every fault with a header or source match, start small and delete the rule when the test ends.
- Route level retries and timeouts are not applied while a fault is enabled on that route.
- Next up is **Traffic splitting**, which uses VirtualService weights to send a chosen share of requests to each version of a service.
