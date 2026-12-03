# Circuit breaking

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-circuit-breaking

Advik was a platform engineer at a digital lending app in Bengaluru. Loan applications went through `loan-api`, which called a `credit-score` service running as 6 pods on OpenShift. One Saturday evening the company ran a cricket ad campaign that cost about ₹12 lakh, and traffic tripled to 600 applications a minute.

At 8:40 PM one credit-score pod got stuck in a long garbage collection loop. It still passed its liveness probe, but it answered real requests with HTTP 500 after about 9 seconds. One in six calls went to that pod. loan-api waited on each of them, and its own retries made it worse. Requests piled up in memory until the loan-api pods were OOMKilled and restarted, which pushed even more load onto the survivors.

For 45 minutes about 20% of applications failed, roughly 3,100 people on the night of the biggest campaign of the quarter. One sick pod out of six had taken down the front door. The fix was already sitting in the cluster: OpenShift Service Mesh 3 can break the circuit before a problem spreads.

![Map of this topic. A black header node, Circuit breaking, points to six parts. The idea, fail fast, not slowly. Connection limits, cap what can wait. Outlier detection, eject the bad pod. Watching it trip, with fortio and proxy stats. Lending app fix, Advik's cascade stopped. Interview questions, what they really ask.](../images/openshift-circuit-breaking/1796031678874-167571852.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Circuit Breaking Is

> 💡 **In one line**
> 
> Circuit breaking is stopping calls to a service, or to one of its pods, as soon as it is overloaded or failing, so callers get a fast error instead of waiting, and one sick part cannot drag the whole system down.

The name comes from the breaker in your home's electrical board. When too much current flows, the breaker trips and cuts power to that circuit, so the wiring does not catch fire. In software, the "fire" is a cascade: a slow service makes its callers slow, which makes their callers slow, until everything is stuck.

In OpenShift Service Mesh, which is built on Istio, circuit breaking lives in a **DestinationRule** and has two parts:

- **Connection pool limits:** caps on connections and queued requests to a service. When a cap is hit, the proxy returns 503 at once instead of letting requests wait.
- **Outlier detection:** watches each pod's responses. A pod that returns too many errors in a row is *ejected* from load balancing for a while, then given another chance.

You set both without touching application code. They are a safety net around the code, not a replacement for good timeouts inside it.

---

## 2. Where the Breaker Lives

Circuit breaking runs in the **caller's** Envoy sidecar. When loan-api calls credit-score, the sidecar in the loan-api pod keeps count of open connections, queued requests and errors per credit-score pod. istiod pushes the DestinationRule limits to that sidecar.

![Where the breaker lives. At the top, the loan-api pod calls credit-score, and istiod, in grey, pushes the DestinationRule. Both point to the Envoy sidecar in loan-api, highlighted in yellow, which counts connections and errors. When under limits, the request goes to healthy credit-score pods and is served. When a limit is reached, the sidecar returns an instant 503 with the response flag UO, shown in black, and nothing waits.](../images/openshift-circuit-breaking/1796031680863-562792725.png)

*Each calling proxy enforces the limits on its own and fails fast when they are reached.*

> **Note**
> 
> Limits are per calling proxy, not global. If 10 loan-api pods each allow 100 connections, credit-score can still receive up to 1,000. Size the numbers with the caller replica count in mind.

---

## 3. Connection Pool Limits

Here is the DestinationRule Advik wrote for credit-score. This section covers the `connectionPool` part.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: credit-score
  namespace: lending
spec:
  host: credit-score.lending.svc.cluster.local
  trafficPolicy:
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

*Connection pool limits and outlier detection for credit-score, applied by every calling sidecar.*

- **tcp.maxConnections:** the most connections one caller's proxy keeps open to the whole service. Extra requests have to queue.
- **tcp.connectTimeout:** how long to wait for a new TCP connection before giving up.
- **http.http1MaxPendingRequests:** how many requests may wait in the queue for a connection. One more and the proxy returns 503 straight away.
- **http.http2MaxRequests:** the most requests in flight at once to the service. Despite the name, it applies to HTTP/1.1 as well as HTTP/2.

Pick numbers from real data, not guesses. Advik looked at Prometheus: at triple traffic each loan-api pod had about 40 requests in flight to credit-score at peak. A limit of 200 left plenty of room for normal spikes while still cutting off a runaway pile up.

```bash
oc -n lending apply -f credit-score-dr.yaml
oc -n lending get destinationrule credit-score
```

```plaintext
destinationrule.networking.istio.io/credit-score created
NAME           HOST                                     AGE
credit-score   credit-score.lending.svc.cluster.local   5s
```

---

## 4. Outlier Detection

Connection limits protect against too much load. Outlier detection protects against a *bad pod*, which is exactly what hit Advik. The fields from the same file:

- **consecutive5xxErrors:** how many 5xx responses in a row mark a pod as an outlier. Connection failures and timeouts count too.
- **interval:** how often the proxy runs its check.
- **baseEjectionTime:** how long an ejected pod gets no traffic. Each time the same pod is ejected again, the time grows: 30 seconds, then 60, then 90.
- **maxEjectionPercent:** the most pods that may be ejected at once. Istio's default is 10%, which is too low to matter for small services, so set it explicitly.

![Life of one pod under outlier detection, in two rows. First row: the pod is in the pool and gets normal traffic. Then it returns 5 errors in a row, highlighted in yellow, checked every 10 seconds. Then it is ejected, shown in black, with no traffic for 30 seconds. Second row: it comes back in the pool, on trial again. If it fails again, shown in grey, it is ejected for 60 seconds.](../images/openshift-circuit-breaking/1796031683910-632163537.png)

*Ejection is temporary. A pod that keeps failing stays out for longer each time.*

If you know the classic circuit breaker pattern with closed, open and half open states, this maps closely. A pod in the pool is closed, an ejected pod is open, and the first requests after the ejection time are the half open trial.

---

## 5. Watching the Breaker Trip

Never trust a breaker you have not seen trip. In a lab namespace, apply deliberately tiny limits: one connection, one queued request and one request per connection.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: credit-score
  namespace: lending-lab
spec:
  host: credit-score.lending-lab.svc.cluster.local
  trafficPolicy:
    connectionPool:
      tcp:
        maxConnections: 1
      http:
        http1MaxPendingRequests: 1
        maxRequestsPerConnection: 1
```

*Lab only. These limits are far too small for real traffic and exist to make the breaker trip on purpose.*

Then send 30 requests over 3 parallel connections with fortio, the load tool from the Istio samples, running in a meshed pod.

```bash
oc -n lending-lab exec deploy/fortio -c fortio -- \
  /usr/bin/fortio load -c 3 -qps 0 -n 30 -loglevel Warning http://credit-score:8080/score
```

*-c 3 opens 3 connections, -qps 0 sends as fast as possible, -n 30 sends 30 requests in total.*

```plaintext
Code 200 : 18 (60.0 %)
Code 503 : 12 (40.0 %)
```

This is the end of a typical fortio summary; your split will differ a little on each run. The 503s did not come from credit-score at all. The fortio pod's sidecar refused them the moment the queue was full. To prove it, read that sidecar's own counters.

```bash
oc -n lending-lab exec deploy/fortio -c istio-proxy -- \
  pilot-agent request GET stats | grep credit-score | grep pending
```

```plaintext
cluster.outbound|8080||credit-score.lending-lab.svc.cluster.local.upstream_rq_pending_active: 0
cluster.outbound|8080||credit-score.lending-lab.svc.cluster.local.upstream_rq_pending_failure_eject: 0
cluster.outbound|8080||credit-score.lending-lab.svc.cluster.local.upstream_rq_pending_overflow: 12
cluster.outbound|8080||credit-score.lending-lab.svc.cluster.local.upstream_rq_pending_total: 19
```

`upstream_rq_pending_overflow: 12` matches the twelve 503s exactly. In access logs, these requests carry the response flag **UO**, upstream overflow, and a pool with no healthy pods left shows up as **UH**, no healthy upstream. Those two flags are the fastest way to tell a breaker from a real application error.

---

## 6. Circuit Breaking Compared With Its Neighbours

| Mechanism | Protects against | Where it runs | Typical setting |
|---|---|---|---|
| Connection pool limits | Too many requests piling up | Caller's Envoy proxy | maxConnections, http1MaxPendingRequests |
| Outlier detection | One bad pod among healthy ones | Caller's Envoy proxy | consecutive5xxErrors, baseEjectionTime |
| Timeouts | Waiting forever on a slow call | VirtualService or app client | timeout: 2s |
| Retries | Brief, random failures | VirtualService or app client | attempts: 2 with perTryTimeout |
| App level breaker such as Resilience4j | Failures inside one service's logic | Application code | failure rate threshold, open state duration |

These work best together. Retries without a breaker can multiply load on a struggling service, while a breaker without timeouts still lets each call hang until it fails.

---

## 7. Advik's Fix, Done Properly

After the incident, Advik ran the change through staging first and then production, step by step.

1. **Measure:** read peak in flight requests and error rates per pod from Prometheus for the last 30 days.
2. **Apply limits:** roll out the DestinationRule with connection limits and outlier detection set to 5 errors, 30 seconds and 50%.
3. **Trip it in staging:** make one staging pod return 500s on purpose and confirm in Kiali that it is ejected within about 10 seconds.
4. **Add a timeout:** set a 3 second route timeout and at most 2 retries in the VirtualService, so retries cannot pile on.
5. **Alert on overflow:** alert when the UO flag or the overflow counter rises, because a tripped breaker is a signal, not a fix.

Six weeks later, during another campaign, one credit-score pod hit the same garbage collection problem. Within 12 seconds every loan-api sidecar had ejected it. The other five pods carried the load, loan-api p99 stayed under 800 milliseconds and the on call engineer replaced the pod the next morning. Failed applications that night: 14.

> 💡 **What changed**
> 
> The pod failed in exactly the same way. What changed was that the mesh stopped sending traffic to it in seconds, and loan-api failed fast instead of waiting, so the problem stayed in one pod instead of spreading to the front door.

---

## 8. Common Myths

**✅ Pros**

- Reality: limits are counted per calling proxy, so the target can receive many times the number you set.
- Reality: an ejected pod returns after the ejection time and is tested again with real traffic.
- Reality: liveness probes check one endpoint; outlier detection judges real responses.
- Reality: a breaker returns fast errors, so the app still needs fallbacks and timeouts.

**❌ Cons**

- Myth: maxConnections 100 means the service never sees more than 100 connections.
- Myth: once a pod is ejected it is removed for good until someone restarts it.
- Myth: health probes already catch every bad pod, so outlier detection is redundant.
- Myth: with circuit breaking on, users will never see errors.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying lab limits like maxConnections: 1 to production | Healthy traffic gets 503s at normal load | Size limits from measured peak traffic |
| Leaving maxEjectionPercent at the default | With 6 pods, only one can be ejected at a time | Set it to around 50 for small services |
| Treating UO 503s as app bugs | Hours spent debugging healthy code | Check access log flags and overflow stats first |
| Aggressive retries with no breaker | Retries triple the load on a sick service | Cap retries and add outlier detection |
| No alert on breaker activity | The breaker hides a growing problem | Alert on the overflow counter and ejections |

---

## 10. Interview Questions on This Topic

Circuit breaking is a favourite in microservices and SRE interviews, often asked as a cascade failure scenario.

| Question | What a strong answer includes |
|---|---|
| How do you configure circuit breaking in Istio? | DestinationRule trafficPolicy with connectionPool and outlierDetection |
| Are the limits global? | No, each calling Envoy proxy enforces its own limits |
| How do you tell a breaker 503 from an app 503? | Response flag UO or UH in access logs, overflow stats in the proxy |
| What happens to an ejected pod? | No traffic for baseEjectionTime, then a trial; repeat ejections last longer |
| How does it relate to retries and timeouts? | They work together; retries without a breaker amplify load |

#### A weak answer and a strong one

> Circuit breaking means stopping requests when a service fails, like Hystrix.

> In OpenShift Service Mesh it is a DestinationRule. connectionPool caps connections and queued requests, so callers get an instant 503 with the UO flag instead of piling up. outlierDetection ejects a pod after, say, 5 consecutive 5xx errors for 30 seconds, then retries it. The limits are per calling proxy, so I size them with replica counts in mind. We used it after one bad pod caused a cascade, and the next time the same failure was contained in 12 seconds.

The strong answer names both parts, knows they are enforced per proxy, explains how to spot a tripped breaker and ends with a real result.

---

## 11. Try This Today

You can watch a circuit breaker trip for free on a laptop in about 45 minutes.

- **Set up:** create a kind cluster, install upstream Istio with `istioctl install --set profile=demo`, enable injection in a namespace and deploy the httpbin sample and the fortio client from the Istio samples.
- **Trip the breaker:** apply a DestinationRule for httpbin with `maxConnections: 1` and `http1MaxPendingRequests: 1`, then run fortio with `-c 3 -n 30` and count the 503s.
- **Read the counters:** run `pilot-agent request GET stats` in the fortio sidecar and find the pending overflow number.
- **Raise the limits:** set both values to 10, run the same load and see the 503s disappear.

The DestinationRule fields are the same ones OpenShift Service Mesh 3 uses, so everything carries straight over.

---

## 12. Key Takeaways

- Circuit breaking makes callers fail fast when a service is overloaded or a pod is unhealthy, which stops cascades.
- In the mesh it is a DestinationRule with connectionPool limits and outlierDetection.
- The caller's sidecar enforces the limits, and each proxy counts on its own.
- Breaker 503s carry the UO or UH flag and show up in the proxy's overflow and ejection stats.
- Size limits from real traffic, set maxEjectionPercent explicitly and alert when the breaker trips.
- Next up is **Fault injection**, which lets you add delays and errors on purpose to test that breakers, timeouts and fallbacks really work.
