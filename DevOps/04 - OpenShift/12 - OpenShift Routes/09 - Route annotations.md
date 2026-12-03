# Route annotations

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-route-annotations

Myra was the only platform engineer at an edtech company in Pune that ran its learning platform on OpenShift. Every month the platform let 2,400 partner schools download a progress report for all their students. Small schools got the PDF in a few seconds. The big schools, with 3,000 or more students, waited a long time and then saw a plain page that said *504 Gateway Time-out*.

The app logs made it more confusing. The report service finished the large reports in 70 to 95 seconds and returned them with status 200. Yet every failed browser request had ended at almost exactly 30 seconds. By 11 AM on report day the support team had 340 tickets. Myra's manager suggested raising the timeout on the whole cluster router, which also served 60 other apps. Myra knew there had to be a smaller, safer fix that touched only this one route. There was, and it was a single line of metadata called an annotation.

![Map of this topic. A black header node reads Route annotations and points to six parts. What they are, hints for HAProxy. Security, allowlists and HSTS. Timeouts, timeout and timeout-tunnel. At work, Myra's 504 fix. Traffic control, balance, cookies and limits. And interview questions, what they really ask.](../images/openshift-route-annotations/1796025190546-918749913.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Route Annotations Are

> 💡 **In one line**
> 
> Route annotations are key value pairs in a Route's metadata that the OpenShift router reads to change how HAProxy handles that one route, such as its timeout, load balancing, cookies, rate limits and allowed client IPs.

A Route's `spec` describes the basics: the host name, the path, the target Service and the TLS mode. Everything else about how traffic behaves lives in `metadata.annotations`. The default IngressController in OpenShift runs HAProxy inside router pods in the `openshift-ingress` namespace. Those pods watch every Route in the cluster and turn each one into a backend section in the HAProxy configuration file.

Most of these annotations start with `haproxy.router.openshift.io/`, and a few start with `router.openshift.io/`. The values are always strings. The router applies them per route, so one team can give its upload API a long timeout without changing anything for the payment API in the next namespace.

> The Route spec says where traffic goes. The annotations say how it behaves on the way.

---

## 2. How the Router Turns an Annotation Into Behaviour

Nothing magical happens when you add an annotation. It is stored on the Route object like any other metadata. The router pods are the ones that act on it.

![Flow of an annotation in two rows. First row: you run oc annotate route, the API server stores the Route object, and the router pod, highlighted in yellow, watches every Route. Second row: the template, highlighted in yellow, writes the backend block for that route, HAProxy reloads with the new config without downtime, and the final black node shows new behaviour for this route only.](../images/openshift-route-annotations/1796025191880-10197837.png)

*The router renders annotations into HAProxy configuration, then reloads HAProxy gracefully.*

1. You add or change an annotation with `oc annotate` or by applying YAML.
2. The API server saves the updated Route.
3. Each router pod gets a watch event for that Route.
4. The router fills its HAProxy template, so the route's backend block now has, for example, `timeout server 120s`.
5. HAProxy reloads. Existing connections finish on the old process, new ones use the new config.

This is why a change usually takes effect within a few seconds and needs no pod restart. It is also why a misspelt annotation key does nothing at all: the template only looks for the exact names it knows, and the API server accepts any key without complaint.

---

## 3. Timeouts: The Annotation That Fixes Most 504s

By default the OpenShift router waits 30 seconds for a backend pod to send a response. That default comes from the IngressController and applies to every route. When a pod takes longer, HAProxy gives up and returns 504 to the client, even if the pod later finishes the work. That was exactly Myra's problem.

#### Seeing the problem

```bash
curl -s -o /dev/null -w '%{http_code} %{time_total}\n' "https://reports.apps.example.in/schools/1187/report.pdf"
```

*Print only the status code and the total time for a large school's report.*

```plaintext
504 30.041872
```

#### Fixing it for one route

```bash
oc -n lms annotate route reports haproxy.router.openshift.io/timeout=120s --overwrite
oc -n lms get route reports -o jsonpath='{.metadata.annotations}{"\n"}'
```

*`--overwrite` lets you change a value that is already set. The jsonpath query prints every annotation on the route.*

On an OpenShift 4 cluster the output looks like this; the order of keys can differ.

```plaintext
route.route.openshift.io/reports annotated
{"haproxy.router.openshift.io/timeout":"120s","openshift.io/host.generated":"false"}
```

Timeout values accept the units HAProxy understands: `us`, `ms`, `s`, `m`, `h` and `d`. A number with no unit is read as milliseconds, which is a classic surprise when someone writes `"120"` and gets a 120 millisecond timeout.

WebSocket connections need a different annotation. Once a connection is upgraded it becomes a tunnel, and `haproxy.router.openshift.io/timeout-tunnel` controls how long an idle tunnel stays open. The same annotation also governs passthrough and other tunnel style traffic. A chat or live quiz feature that drops every few minutes is often missing this one.

---

## 4. Traffic Control Annotations

The next group changes how the router spreads requests across pods and protects them. The full route for Myra's report service looks like this.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: reports
  namespace: lms
  annotations:
    haproxy.router.openshift.io/timeout: "120s"
    haproxy.router.openshift.io/balance: "roundrobin"
    haproxy.router.openshift.io/disable_cookies: "true"
    haproxy.router.openshift.io/hsts_header: "max-age=31536000;includeSubDomains"
    haproxy.router.openshift.io/rate-limit-connections: "true"
    haproxy.router.openshift.io/rate-limit-connections.concurrent-tcp: "20"
spec:
  host: reports.apps.example.in
  to:
    kind: Service
    name: reports
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*reports-route.yaml: every annotation value is a quoted string, including numbers and true.*

- **timeout:** waits up to 120 seconds for a report pod to respond on this route only.
- **balance:** picks the load balancing algorithm. The options are `random`, `roundrobin`, `leastconn` and `source`. In OpenShift 4 the default is `random` for most routes and `source` for passthrough routes.
- **disable_cookies:** stops the router from setting its sticky session cookie, so each request can go to any pod. Use `router.openshift.io/cookie_name` instead when you want stickiness with a cookie name you choose.
- **hsts_header:** adds a Strict-Transport-Security header so browsers use HTTPS only. It works on edge and re-encrypt routes, where the router handles TLS.
- **rate-limit-connections:** switches on per source IP limits. The `.concurrent-tcp` suffix caps open connections from one IP; `.rate-http` and `.rate-tcp` cap how fast one IP can send requests or open connections.

```bash
oc apply -f reports-route.yaml
oc -n lms describe route reports | head -12
```

*Apply the file, then check what the cluster stored.*

```plaintext
route.route.openshift.io/reports configured
Name:			reports
Namespace:		lms
Created:		3 weeks ago
Labels:			app=reports
Annotations:		haproxy.router.openshift.io/balance=roundrobin
			haproxy.router.openshift.io/disable_cookies=true
			haproxy.router.openshift.io/hsts_header=max-age=31536000;includeSubDomains
			haproxy.router.openshift.io/rate-limit-connections=true
			haproxy.router.openshift.io/rate-limit-connections.concurrent-tcp=20
			haproxy.router.openshift.io/timeout=120s
Requested Host:		reports.apps.example.in
```

---

## 5. Security Annotations: Allowlists and Headers

Myra also had an admin page under `/admin` that only the office network should reach. Rather than build IP checks into the app, Myra created a second route for that path and limited it with an allowlist annotation. The router picks the route with the longest matching path, so `/admin` requests hit this route while everything else uses the main one.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: reports-admin
  namespace: lms
  annotations:
    haproxy.router.openshift.io/ip_allowlist: "203.0.113.0/24 198.51.100.7"
spec:
  host: reports.apps.example.in
  path: /admin
  to:
    kind: Service
    name: reports
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*reports-admin-route.yaml: only the office range and one VPN address may reach /admin.*

The value is a space separated list of IP addresses and CIDR ranges. Requests from any other address are rejected by HAProxy before they reach a pod. Recent OpenShift releases use the name `ip_allowlist`. Older 4.x clusters only understand the original name, `haproxy.router.openshift.io/ip_whitelist`, and newer releases still accept it, so check the docs for your version.

> **Note**
> 
> An allowlist only works if HAProxy sees the real client address. If a cloud load balancer or a WAF sits in front and the router only sees that device's IPs, every user looks the same. Confirm how client IPs reach your router, for example through PROXY protocol, before you rely on allowlists or rate limits.

---

## 6. Reference Table of Common Annotations

These are the annotations you will meet most often on real clusters. All values are strings.

| Annotation | What it changes | Example value |
|---|---|---|
| haproxy.router.openshift.io/timeout | How long the router waits for the pod to respond | "120s" |
| haproxy.router.openshift.io/timeout-tunnel | Idle time allowed on WebSocket and tunnel connections | "1h" |
| haproxy.router.openshift.io/balance | Load balancing algorithm for the route | "roundrobin" |
| haproxy.router.openshift.io/disable_cookies | Turns off the sticky session cookie | "true" |
| router.openshift.io/cookie_name | Sets your own name for the sticky cookie | "reports_sticky" |
| haproxy.router.openshift.io/rate-limit-connections | Enables per client IP limits | "true" |
| haproxy.router.openshift.io/ip_allowlist | Allows only listed IPs and CIDRs | "203.0.113.0/24" |
| haproxy.router.openshift.io/hsts_header | Adds Strict-Transport-Security on TLS routes | "max-age=31536000" |
| haproxy.router.openshift.io/rewrite-target | Rewrites the route path before it reaches the pod | "/" |
| router.openshift.io/haproxy.health.check.interval | How often the router checks pod health | "5s" |

![Path of one request through the router in two rows. First row: a client request for reports.apps.example.in, then the allowlist check using ip_allowlist, then the rate limit check using rate-limit-connections, both highlighted in yellow. Second row: the router picks a pod using balance and cookies, waits for the pod up to the timeout, highlighted in yellow, and the final black node is the response plus the HSTS header.](../images/openshift-route-annotations/1796025193026-379621688.png)

*Each annotation acts at a different point on the request's path through HAProxy.*

---

## 7. Myra's Report Day, Replayed Properly

Here is how Myra fixed the problem the next month, and how anyone should approach a route behaviour change.

1. **Prove where the time goes:** `curl -w` showed 504 at 30.04 seconds every time, which matches the router default, not an app crash.
2. **Scope the change:** annotate only the `reports` route with `timeout=120s`, leaving the other 60 apps on 30 seconds.
3. **Keep it in Git:** put the annotation in `reports-route.yaml` so the next deployment does not wipe a hand typed change.
4. **Verify in HAProxy:** a cluster admin checks the rendered backend in a router pod.
5. **Fix the root cause too:** the app team moved reports for schools above 5,000 students to a background job that emails a download link.

```bash
oc -n openshift-ingress get pods -l ingresscontroller.operator.openshift.io/deployment-ingresscontroller=default -o name
oc -n openshift-ingress exec router-default-7c9d8f6b5d-qx2lm -- grep -A 8 'backend be_edge_http:lms:reports$' /var/lib/haproxy/conf/haproxy.config
```

*Needs cluster admin access. Edge routes get backends named be_edge_http:NAMESPACE:ROUTE.*

On an OpenShift 4 cluster the output looks roughly like this, trimmed; pod names and some lines will differ.

```plaintext
pod/router-default-7c9d8f6b5d-qx2lm
pod/router-default-7c9d8f6b5d-zt8wn
backend be_edge_http:lms:reports
  mode http
  option redispatch
  option forwardfor
  balance roundrobin

  timeout server  120s
  timeout check 5000ms
```

> 💡 **What changed**
> 
> Myra did not touch the cluster router, the app code or the load balancer on report day. One annotation, kept in Git, moved the timeout for one route from 30 to 120 seconds. The longer term fix, a background job for the biggest reports, meant the timeout never had to grow again.

The next report day had zero timeout tickets. The largest school's report arrived in 88 seconds, inside the new limit, and the two biggest districts got theirs by email.

---

## 8. Common Myths

**✅ Pros**

- Reality: annotations are scoped to one route, so you can tune one app without touching the rest.
- Reality: the API server accepts any key, so a typo is silently ignored and nothing changes.
- Reality: a long timeout hides slow code; fix slow endpoints and keep timeouts close to real needs.
- Reality: allowlists and rate limits depend on the router seeing real client IPs.

**❌ Cons**

- Myth: changing router behaviour always means editing the cluster IngressController.
- Myth: if oc annotate succeeds, the router must be using the new setting.
- Myth: setting every timeout to 10 minutes is the safe default.
- Myth: an IP allowlist works the same behind any load balancer.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing true or 20 without quotes in YAML | oc apply fails because annotation values must be strings | Quote every value, like "true" and "20" |
| Timeout value with no unit | "120" means 120 milliseconds, so every request fails fast | Always add a unit, like "120s" |
| Misspelling the key | The router ignores it and nothing changes | Copy keys from the docs and verify in haproxy.config |
| Annotating by hand only | The next oc apply from Git removes the change | Keep annotations in the route YAML in Git |
| Using timeout for WebSockets | Idle sockets still drop | Set timeout-tunnel for upgraded connections |
| Rate limiting behind a WAF | All users share one IP and get blocked together | Check client IP handling first |

---

## 10. Interview Questions on This Topic

Route annotations come up in OpenShift interviews whenever the conversation reaches 504 errors, WebSockets or sticky sessions.

| Question | What a strong answer includes |
|---|---|
| What are route annotations? | Metadata the HAProxy router reads to change behaviour per route |
| A route returns 504 after 30 seconds. Why? | Router default server timeout of 30s, fix with the timeout annotation |
| WebSockets drop when idle. What do you set? | timeout-tunnel, since upgraded connections are tunnels |
| How do you turn off sticky sessions? | disable_cookies set to "true", or choose a balance algorithm |
| How do you restrict a path to office IPs? | Separate path route with ip_allowlist, and real client IPs reaching the router |

#### A weak answer and a strong one

> I would increase the timeout on the router so the request does not fail.

> A 504 at exactly 30 seconds matches the OpenShift router's default server timeout. I would confirm the timing with curl, then add haproxy.router.openshift.io/timeout with a unit, like 120s, only on that route and keep it in the route YAML in Git. Then I would check the backend in haproxy.config and ask whether the slow endpoint should become a background job.

The strong answer explains the cause, keeps the change scoped to one route, mentions verification and questions the design. Interviewers look for all four.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local on your laptop. In about 15 minutes you will see a timeout annotation cause a 504 and then fix it.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc new-app --image=ghcr.io/mccutchen/go-httpbin --name=httpbin
oc create route edge httpbin --service=httpbin
oc annotate route httpbin haproxy.router.openshift.io/timeout=5s --overwrite
HOST=$(oc get route httpbin -o jsonpath='{.spec.host}')
sleep 10
curl -s -o /dev/null -w '%{http_code}\n' "https://$HOST/delay/8"
oc annotate route httpbin haproxy.router.openshift.io/timeout=15s --overwrite
sleep 10
curl -s -o /dev/null -w '%{http_code}\n' "https://$HOST/delay/8"
```

*go-httpbin's /delay/8 endpoint waits 8 seconds before replying. If the app gets no Service port, run oc expose deployment httpbin --port=8080 first.*

```plaintext
504
200
```

- **First curl:** the 5 second timeout is shorter than the 8 second delay, so the router returns 504.
- **Second curl:** the 15 second timeout is longer, so the response comes back with 200.
- **Then try:** `oc annotate route httpbin haproxy.router.openshift.io/timeout-` to remove the annotation and go back to the default.

---

## 12. Key Takeaways

- Route annotations change HAProxy behaviour for one route without touching the cluster router.
- The router renders annotations into haproxy.config and reloads, so changes apply in seconds.
- timeout fixes 504s from slow responses; timeout-tunnel is for WebSockets and tunnels.
- balance, disable_cookies, rate limits, ip_allowlist and hsts_header cover most other needs.
- Quote every value, always add a time unit, keep annotations in Git and verify them.
- Next up is **Custom domains**, which shows how to serve a route on your own domain name instead of the cluster's default apps domain.
