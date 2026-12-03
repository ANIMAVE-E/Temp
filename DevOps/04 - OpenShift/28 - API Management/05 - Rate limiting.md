# Rate limiting

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rate-limiting

Charvi was a platform engineer at a travel booking company in Jaipur. Its fare search API ran on OpenShift and served about 40 partner travel agencies, which together sent roughly 150 requests per second on a normal day. Every search that missed the cache called an airline supplier API, and the supplier charged 5 paise per lookup.

One Thursday evening a partner shipped a buggy retry loop. When a search timed out, their code retried immediately, forever. Within a few minutes that one partner was sending about 1,800 requests per second. The database connection pool ran dry, the other 39 partners started getting timeouts, and in 35 minutes about 4,200 bookings failed. The supplier bill for that evening alone came to almost ₹1.9 lakh. Nothing in the platform said "one partner may not use more than its share". Charvi spent the next week fixing exactly that.

![Map of this topic. A black header node, Rate limiting, points to a dashed box with six parts in two rows. What a limit is, requests per time window, in yellow. RateLimitPolicy, per partner limits, in yellow. How counting works, windows and buckets. Testing a 429 and polite clients. Route annotations, quick per IP limits. Interview questions, what they really ask, in grey.](../images/openshift-rate-limiting/1796031238032-373582368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Rate Limiting Is

> 💡 **In one line**
> 
> Rate limiting caps how many requests a client may send to an API in a time window, and rejects the extra ones, usually with HTTP 429 Too Many Requests, so one noisy client cannot starve everyone else.

A limit has three parts: **who** is being counted (an IP, an API key, a user, or everyone together), **how many** requests are allowed, and **over what window** (per second, per minute, per day). "50 requests per second per partner" is a complete rule. "Not too many requests" is not.

Rate limiting protects three things at once: your backend capacity, your money when calls cost something downstream, and fairness between clients. It is different from **quotas**, which are long windows tied to a plan (10 lakh calls per month on the Gold plan), and from **autoscaling**, which adds capacity instead of refusing work. You usually want all three.

---

## 2. How Limits Are Counted

Every rate limiter keeps counters. The algorithm decides how those counters behave at the edges of a window.

| Algorithm | How it counts | Good at | Weak spot |
|---|---|---|---|
| Fixed window | One counter per window, reset when the window ends | Simple and cheap to store | A client can burst at the end of one window and the start of the next |
| Sliding window | Weights the previous window's count into the current one | Smoother than fixed windows | Slightly more state and maths |
| Token bucket | Tokens refill at a steady rate; each request spends one | Allows short bursts up to the bucket size | Burst size needs careful tuning |
| Leaky bucket | Requests queue and drain at a constant rate | Very even traffic to the backend | Queued requests add latency |

![Life of one fixed window counter in two rows. Top row: window opens, the first hit starts the clock. Requests counted, each call adds 1. Limit reached, 1,200 in this minute, in yellow. Bottom row: extra calls rejected with 429 until the window ends, in yellow. Window resets, counter back to 0, in black.](../images/openshift-rate-limiting/1796031246527-765789610.png)

*A fixed window is easy to reason about, which is why many gateways start with it.*

A common trick for the burst weakness is to stack two rates on the same client: a short one like 50 per second to stop spikes, and a longer one like 1,200 per minute to cap the total. Charvi used exactly this pair.

---

## 3. Where You Can Limit on OpenShift

There are three realistic places, and they suit different jobs.

| Option | Counts by | What the client sees | Best for |
|---|---|---|---|
| Route annotations on the HAProxy router | Client IP, per router pod | Connection rejected, not a clean 429 | A quick shield for a single Route |
| Red Hat Connectivity Link RateLimitPolicy | Anything in the request or the auth identity | HTTP 429 from the gateway | Per user or per partner limits on Gateway API |
| Red Hat 3scale API Management | Application and plan, per metric | HTTP 429 from APIcast | Paid plans, developer portal, monthly quotas |

Connectivity Link is Red Hat's product built on the Kuadrant project. It adds policies to Gateway API resources. For rate limits, Envoy in the gateway runs a small WebAssembly shim that asks **Limitador**, the counting service, whether each request is allowed. If an AuthPolicy is also attached, Authorino checks the credentials first, so the limit can count by who the caller really is.

![Request flow for a rate limited partner call, top to bottom. A partner request with APIKEY in the header, in black, reaches the Gateway Envoy, which runs the Connectivity Link wasm shim. Authorino checks the key is valid and finds the partner id. Limitador, in yellow, adds 1 to the partner counter. If the partner is under the limit, the request is forwarded to the fares service. If it is over the limit, the gateway returns 429 Too Many Requests, in black.](../images/openshift-rate-limiting/1796031240678-257091145.png)

*Authentication runs first, so the counter belongs to a real partner, not to a header anyone can fake.*

---

## 4. Quick Limits With Route Annotations

If you only have a plain Route, the OpenShift router can limit by client IP with a few annotations. This is what Charvi switched on during the incident itself, as a stopgap.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: fares
  namespace: bookings
  annotations:
    haproxy.router.openshift.io/rate-limit-connections: "true"
    haproxy.router.openshift.io/rate-limit-connections.concurrent-tcp: "20"
    haproxy.router.openshift.io/rate-limit-connections.rate-http: "100"
spec:
  host: fares.yatrahub.in
  to:
    kind: Service
    name: fares
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*The first annotation turns the feature on. The others cap open connections and HTTP requests per client IP over a short window.*

- **rate-limit-connections:** must be `"true"`, or the other annotations do nothing.
- **concurrent-tcp:** the number of open connections one IP may hold at the same time.
- **rate-http:** the number of HTTP requests one IP may make in a short window; the OpenShift docs describe it as 3 seconds.
- **rate-tcp:** the same idea for new TCP connections, useful for non HTTP traffic.

The same change from the command line, which is handy in an incident:

```bash
oc annotate route fares -n bookings --overwrite \
  haproxy.router.openshift.io/rate-limit-connections=true \
  haproxy.router.openshift.io/rate-limit-connections.rate-http=100
```

```plaintext
route.route.openshift.io/fares annotated
```

This stopped the bleeding, but it has real limits. It counts by IP, and three partners sat behind the same corporate NAT address, so they shared one bucket. Each router pod keeps its own counters, so with two router replicas a client can get close to double the limit. And the router just drops the extra requests instead of sending a 429 that a client can understand.

---

## 5. Per Partner Limits With RateLimitPolicy

The proper fix needed counting by partner. The fares API already sat behind a Gateway API `HTTPRoute` called `fares-route`, with partners sending API keys that Authorino checked. Charvi added one response filter to the AuthPolicy, so the partner id stored on each key's Secret becomes available to the rate limiter.

```yaml
apiVersion: kuadrant.io/v1
kind: AuthPolicy
metadata:
  name: partner-keys
  namespace: bookings
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: fares-route
  rules:
    authentication:
      partner-api-key:
        apiKey:
          selector:
            matchLabels:
              app: partner-api
        credentials:
          authorizationHeader:
            prefix: APIKEY
    response:
      success:
        filters:
          identity:
            json:
              properties:
                partner:
                  selector: auth.identity.metadata.annotations.yatrahub\.in/partner-id
```

*The filter publishes the partner id as auth.identity.partner for the next step.*

Then the rate limit itself, attached to the same route:

```yaml
apiVersion: kuadrant.io/v1
kind: RateLimitPolicy
metadata:
  name: partner-limits
  namespace: bookings
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: fares-route
  limits:
    per-partner:
      rates:
        - limit: 50
          window: 1s
        - limit: 1200
          window: 1m
      counters:
        - expression: auth.identity.partner
    search-ceiling:
      rates:
        - limit: 400
          window: 1s
      when:
        - predicate: "request.path.startsWith('/v1/search')"
```

*Two limits: every partner gets its own counters, and all search traffic together has a hard ceiling.*

- **limits:** a map of named limits. Each one is checked on its own, and breaking any one returns 429.
- **rates:** one or more limit and window pairs. Windows are durations like `1s`, `1m` or `1h`.
- **counters:** CEL expressions that split the count. Without them a limit is shared by every caller of the route.
- **when:** CEL predicates that decide whether the limit applies to this request at all.

Check that the policy was accepted and is actually enforced:

```bash
oc get ratelimitpolicy partner-limits -n bookings \
  -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
```

```plaintext
Accepted=True
Enforced=True
```

> **Note**
> 
> Limitador keeps counters in memory by default. If you run more than one Limitador replica, point it at Redis through the storage section of the Limitador resource so every replica sees the same counts.

---

## 6. Testing a Limit and Reading the 429

Never trust a limit you have not hit yourself. A burst of parallel curl calls is enough. The output below is from a test against a staging gateway; your counts will differ slightly depending on timing.

```bash
seq 1 60 | xargs -P 30 -I{} curl -s -o /dev/null -w '%{http_code}\n' \
  -H "Authorization: APIKEY $PARTNER_KEY" \
  'https://api.yatrahub.in/v1/search?from=JAI&to=BOM' | sort | uniq -c
```

*Sixty requests, 30 at a time, so they all land inside one second.*

```plaintext
     50 200
     10 429
```

Fifty calls passed inside the first second and the rest were refused. A 429 is a promise to the client: you are not broken, you are just too fast. Good clients slow down. Charvi shared this pattern with every partner, so retries back off instead of hammering the API.

```python
import random
import time

import requests


def get_fares(url, api_key, attempts=5):
    resp = None
    for attempt in range(attempts):
        resp = requests.get(url, headers={"Authorization": f"APIKEY {api_key}"}, timeout=10)
        if resp.status_code != 429:
            return resp
        retry_after = resp.headers.get("Retry-After", "")
        if retry_after.isdigit():
            wait = int(retry_after)
        else:
            wait = min(30, 2 ** attempt) + random.uniform(0, 1)
        time.sleep(wait)
    return resp
```

*Honour Retry-After when the server sends it, otherwise back off exponentially with a little random jitter.*

---

## 7. Charvi's Fix, Step by Step

1. **Stop the bleeding:** add the Route rate limit annotations to the old `fares` Route during the incident.
2. **Measure first:** pull a week of request counts per partner from the gateway metrics. The busiest honest partner peaked at 31 requests per second.
3. **Pick limits with headroom:** 50 per second and 1,200 per minute per partner, plus a 400 per second ceiling on search overall.
4. **Count by identity:** add the partner id filter to the AuthPolicy, then attach the RateLimitPolicy to `fares-route`.
5. **Share Limitador state:** run two Limitador replicas backed by Redis so the counts are exact.
6. **Test and tell:** run the parallel curl test in staging, then send every partner the limits and the backoff example a week before go live.
7. **Watch it:** alert when any partner gets more than 5% of calls rejected for 10 minutes, which usually means a bug on their side.

Three weeks later the same partner shipped another bad retry loop. This time the partner got a wall of 429s, the other 39 partners noticed nothing, and the supplier bill for the day stayed under ₹9,000. The on call alert fired, Charvi emailed the partner's tech lead, and the fix was in by lunch.

> 💡 **What changed**
> 
> The backend did not get bigger. Charvi simply decided who gets how much, counted it by real identity instead of IP, and gave clients a clear 429 to react to.

---

## 8. Common Myths

**✅ Pros**

- Reality: autoscaling adds capacity, but downstream databases and paid supplier APIs do not scale with it.
- Reality: limits per IP break behind NAT and are easy to dodge; count by API key or user where you can.
- Reality: a 429 with Retry-After lets good clients recover by themselves.
- Reality: internal callers cause outages too; a retry storm from your own service hurts just as much.

**❌ Cons**

- Myth: with autoscaling you never need rate limits.
- Myth: limiting by IP address is always good enough.
- Myth: rejected requests are lost users, so never reject anything.
- Myth: rate limits only matter for public APIs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Guessing limits without data | Honest heavy users get blocked on day one | Measure real peaks per client and add headroom |
| No counters on a RateLimitPolicy limit | All callers share one counter, so one bad client blocks everyone | Add a counter expression such as the partner or user id |
| Counting by a header the client sets | Clients fake the header and skip the limit | Count by an identity checked by AuthPolicy |
| Several Limitador replicas without Redis | Each replica counts on its own and limits leak | Configure shared Redis storage |
| Clients retrying 429 instantly | Retry storms make the overload worse | Honour Retry-After and back off with jitter |

---

## 10. Interview Questions on This Topic

Rate limiting comes up in API design, SRE and platform interviews, often as a follow up to a design question.

| Question | What a strong answer includes |
|---|---|
| What is rate limiting and why use it? | Who, how many, what window; protects capacity, cost and fairness; 429 |
| Fixed window vs token bucket? | Boundary bursts in fixed windows; token bucket allows controlled bursts |
| How would you rate limit on OpenShift? | Route annotations for quick per IP limits; Connectivity Link RateLimitPolicy for per client limits; 3scale for plans |
| Why not just limit by IP? | NAT shares IPs, attackers rotate IPs, identity based counting is fairer |
| How do limits stay correct with many replicas? | Shared counter store such as Redis behind Limitador |

#### A weak answer and a strong one

> Rate limiting means blocking users who send too many requests. We can add it in the code.

> Rate limiting caps requests per client per window and returns 429 for the extra ones. On OpenShift I would use a Connectivity Link RateLimitPolicy on the HTTPRoute, counting by partner id from the AuthPolicy, with a per second and a per minute rate together and Redis behind Limitador. We did this after one partner's retry loop sent 1,800 requests per second, and the next time it happened only that partner was affected.

The strong answer names who is counted, where the limit lives, how state is shared, and a real result.

---

## 11. Try This Today

You can try Route based limits for free in about 30 minutes.

- **Get a cluster:** sign up for the free Developer Sandbox for Red Hat OpenShift, or run OpenShift Local on your laptop.
- **Deploy an app:** `oc new-app nodejs~https://github.com/sclorg/nodejs-ex --name=hello`, then `oc expose service hello`.
- **Add the limit:** annotate the Route with `rate-limit-connections=true` and `rate-limit-connections.rate-http=10`.
- **Hit it:** run the parallel curl command from section 6 against the Route host and see how many requests fail.
- **Think it through:** write down why the failures show up as code 000 instead of 429, and what you would need for per user limits.

---

## 12. Key Takeaways

- A rate limit names who is counted, how many requests are allowed and over what window.
- Fixed windows are simple; stacking a per second and a per minute rate controls bursts and totals together.
- Route annotations give quick per IP limits per router pod, but no clean 429.
- Connectivity Link RateLimitPolicy counts by real identity from AuthPolicy, with Limitador doing the counting.
- Clients should honour Retry-After and back off with jitter instead of retrying instantly.
- Next up is **API policies**, which shows how auth, limits and other rules are combined and managed as policies across many APIs.
