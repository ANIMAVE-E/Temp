# Route load balancing

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-route-load-balancing

Atharv ran the platform team at an edtech company in Pune that hosts entrance exam results for coaching institutes. On results day the `results` app on OpenShift had 8 pods behind one route, and the team expected about 40,000 students in the first hour. At 10:02 AM the Grafana board told a strange story. Two pods sat at 96% CPU and answered in 4 seconds, while the other six idled at 7%. Students refreshed, the two busy pods got slower, and the support inbox filled with 600 angry emails in twenty minutes.

Scaling to 16 pods changed nothing. The new pods stayed idle too. Atharv opened the route YAML and found one line added by a teammate two years earlier: `haproxy.router.openshift.io/balance: source`. All student traffic reached the cluster through the company's WAF, which forwarded requests from only two IP addresses. The router hashed those two addresses and sent every student to the same two pods. This lesson is about how the OpenShift router really spreads traffic, so you never meet results day the way Atharv did.

![Map of this topic. A black header node, Route load balancing, points to six parts. How the router balances, HAProxy to pod IPs. Weighted backends, split by weight. The four algorithms, random and three more. Checking the spread, curl and the HAProxy config. Sticky sessions, cookies on or off. Interview questions, what they really ask.](../images/openshift-route-load-balancing/1796024900947-625062647.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Route Load Balancing Means

> 💡 **In one line**
> 
> Route load balancing is how the OpenShift router, an HAProxy based Ingress Controller, chooses which ready pod gets each request for a route, controlled by the balance algorithm, sticky cookies and the weights of the services behind that route.

A **Route** gives an app a host name like `results.apps.example.in`. The **router** pods in the `openshift-ingress` namespace run HAProxy and turn every route into an HAProxy backend. Each pod behind the route becomes a *server* line in that backend. Load balancing is simply the rule HAProxy uses to pick one server for a new connection or request.

You control that rule mostly through annotations on the route, not through the Service. That surprises engineers who come from plain Kubernetes.

> The Service decides which pods exist. The route annotations decide how traffic is shared between them.

---

## 2. How the Router Picks a Pod

The router does not send traffic to the Service ClusterIP. It watches EndpointSlices and writes the pod IPs directly into its HAProxy configuration, so kube-proxy is not in the path at all. Only pods that pass their readiness probe appear in the EndpointSlice, which is why a good readiness probe matters for load balancing as much as for deployments.

![Request path through the OpenShift router from top to bottom. Users send HTTPS to results.apps.example.in. The router pod, HAProxy in the openshift-ingress namespace, highlighted in yellow, receives it. It hands the request to the route backend, which applies the balance algorithm plus the sticky cookie, also yellow. The backend sends traffic to three pods side by side: Pod 1 at 10.128.2.15 port 8080, Pod 2 at 10.129.0.22 port 8080 and Pod 3 at 10.131.1.9 port 8080. A black EndpointSlices node, listing only ready pod IPs, feeds the route backend with a dotted line.](../images/openshift-route-load-balancing/1796024902267-761799309.png)

*The router balances across pod IPs it reads from EndpointSlices. The Service ClusterIP is skipped.*

- **Router pod:** an HAProxy process, usually two or more replicas of `router-default`, behind a cloud load balancer or on infra nodes.
- **Backend:** one per route, named like `be_edge_http:exam:results` for an edge route in namespace `exam`.
- **Server lines:** one per ready pod, with a weight and a cookie value.
- **Reloads:** when pods come and go, the router rewrites its config and reloads HAProxy without dropping existing connections.

---

## 3. The Four Balance Algorithms

You pick the algorithm per route with the `haproxy.router.openshift.io/balance` annotation. On OpenShift 4 the default is `random` for most routes and `source` for passthrough routes, because the router cannot read cookies inside traffic it does not decrypt.

| Algorithm | How it chooses a pod | Good for | Watch out for |
|---|---|---|---|
| random | Random pick, weighted by server weight | Default for HTTP, edge and reencrypt routes | Small request counts can look uneven |
| roundrobin | Each pod in turn, respecting weights | Short, similar requests; weighted backends | Ignores how busy a pod already is |
| leastconn | Pod with the fewest open connections | WebSockets, long polling, slow downloads | Not useful for very short requests |
| source | Hash of the client IP address | Passthrough routes that need stickiness | Clients behind one NAT or WAF all hit one pod |

Atharv's bug sits in the last row. Source hashing is fair only when clients have many different IP addresses. Behind a WAF, a CDN or a corporate proxy, thousands of users share a handful of addresses, and the hash sends them all to the same few pods.

---

## 4. Setting the Algorithm and Other Annotations

Annotations can be added with `oc annotate` or kept in the route YAML in Git. The router notices the change within seconds and reloads.

```bash
oc -n exam annotate route results haproxy.router.openshift.io/balance=roundrobin --overwrite
oc -n exam annotate route results haproxy.router.openshift.io/timeout=30s --overwrite
oc -n exam get route results -o jsonpath='{.metadata.annotations}{"\n"}'
```

*Set round robin, raise the server timeout to 30 seconds, then print the annotations to confirm.*

```plaintext
route.route.openshift.io/results annotated
route.route.openshift.io/results annotated
{"haproxy.router.openshift.io/balance":"roundrobin","haproxy.router.openshift.io/timeout":"30s"}
```

Other annotations worth knowing for load balancing:

- **haproxy.router.openshift.io/disable_cookies:** set to `"true"` to stop the router from setting a sticky cookie.
- **router.openshift.io/cookie_name:** gives the sticky cookie a fixed name, handy when an app or test tool needs to read it.
- **router.openshift.io/haproxy.health.check.interval:** how often HAProxy checks each pod, for example `2s`. Checks run only when a backend has more than one pod.
- **haproxy.router.openshift.io/rate-limit-connections:** set to `"true"`, together with values like `rate-limit-connections.rate-http`, to cap requests per client IP.

---

## 5. Sticky Sessions and Cookies

For HTTP, edge and reencrypt routes the router adds a cookie on the first response. The browser sends it back, and HAProxy sends that user to the same pod again, whatever the algorithm says. This keeps old style apps working when they store login sessions in pod memory.

![Decision flow for one request in two rows. First row: the request arrives at the route, then a yellow decision asks whether it carries a valid sticky cookie. If yes, it goes to the same pod as last time, shown in black. Second row, the no path: pick a service by route weight, for example 90 or 10, then pick a pod by the balance algorithm, highlighted in yellow, then set the cookie and forward the request, shown in black.](../images/openshift-route-load-balancing/1796024903225-47684006.png)

*A valid cookie wins over the algorithm. The algorithm only runs for new clients or when the old pod is gone.*

Stickiness has a cost. Load tests from one machine with a cookie jar hit one pod. Mobile apps that keep cookies for weeks stay pinned to whichever pod they met first. If your app keeps sessions in Redis or uses tokens, switch the cookie off:

```bash
oc -n exam annotate route results haproxy.router.openshift.io/disable_cookies=true --overwrite
```

*Without the cookie, every request goes through the balance algorithm.*

> **Note**
> 
> For a passthrough route the router only sees encrypted TCP, so cookies are impossible. That is the one place where `source` is the sensible default, and the reason Atharv's teammate copied it to an edge route by mistake.

---

## 6. Weighted Backends: Splitting Traffic Across Services

One route can point to up to four services: the main one in `spec.to` and up to three in `spec.alternateBackends`. Each gets a weight from 0 to 256, default 100. A weight of 0 sends no new requests to that service. This is how teams run a canary or an A/B test without a service mesh.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: results
  namespace: exam
  annotations:
    haproxy.router.openshift.io/balance: roundrobin
    haproxy.router.openshift.io/disable_cookies: "true"
    haproxy.router.openshift.io/timeout: 30s
spec:
  host: results.apps.example.in
  to:
    kind: Service
    name: results-v1
    weight: 90
  alternateBackends:
    - kind: Service
      name: results-v2
      weight: 10
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*About 90% of requests go to results-v1 and 10% to the new results-v2.*

Red Hat recommends `roundrobin` with weighted backends so the split follows the weights closely. The weight of each service is shared across its pods, so a service with 2 pods and weight 10 gives each pod a small HAProxy weight. You can change weights without editing YAML:

```bash
oc -n exam set route-backends results results-v1=75 results-v2=25
oc -n exam set route-backends results
```

*The first command sets new weights. The second prints the current split.*

```plaintext
route.route.openshift.io/results backends updated
NAME            KIND     TO          WEIGHT
routes/results  Service  results-v1  75 (75%)
routes/results  Service  results-v2  25 (25%)
```

---

## 7. Checking How Traffic Is Really Spread

Never trust the annotation alone. Measure. If the app returns its pod name on a `/whoami` path, a short loop shows the spread. This output is from a lab cluster with three pods; your names will differ.

```bash
for _ in $(seq 1 30); do curl -s https://results.apps.example.in/whoami; echo; done | sort | uniq -c
```

*curl does not keep cookies between runs, so each request is treated as a new client.*

```plaintext
     10 results-v1-6c9f7d8b4-7xq2m
     10 results-v1-6c9f7d8b4-k9wzp
     10 results-v1-6c9f7d8b4-tr5lc
```

To see exactly what the router built, read its HAProxy config. You need cluster admin rights for this.

```bash
oc -n openshift-ingress rsh deploy/router-default grep -A14 'backend be_edge_http:exam:results' /var/lib/haproxy/conf/haproxy.config
```

*Prints the backend block for the results route from one router pod.*

```plaintext
backend be_edge_http:exam:results
  mode http
  option redispatch
  option forwardfor
  balance roundrobin
  timeout server  30s
  timeout check 5000ms
  http-request add-header X-Forwarded-Host %[req.hdr(host)]
  http-request add-header X-Forwarded-Port %[dst_port]
  http-request add-header X-Forwarded-Proto https if { ssl_fc }
  server pod:results-v1-6c9f7d8b4-7xq2m:results-v1:http:10.128.2.15:8080 10.128.2.15:8080 weight 256 check inter 5000ms
  server pod:results-v1-6c9f7d8b4-k9wzp:results-v1:http:10.129.0.22:8080 10.129.0.22:8080 weight 256 check inter 5000ms
  server pod:results-v1-6c9f7d8b4-tr5lc:results-v1:http:10.131.1.9:8080 10.131.1.9:8080 weight 256 check inter 5000ms
```

Read three things here: the `balance` line, whether a `cookie` line exists, and whether every ready pod has a `server` line. Your exact lines vary with OpenShift version and route settings.

---

## 8. Atharv's Results Day, Fixed Properly

With the basics clear, Atharv's fix took eleven minutes, and the next results day ran without a single complaint.

1. **Confirm the symptom:** `oc adm top pods -n exam` showed two pods near 1900m CPU and six near 120m.
2. **Find the cause:** `oc get route results -o yaml` showed `balance: source` on an edge route behind a WAF with two egress IPs.
3. **Check sessions:** the app already stored sessions in Redis, so stickiness was not needed.
4. **Change the rule:** set `balance=roundrobin` and `disable_cookies=true` in the route YAML in Git, and let the GitOps sync apply it.
5. **Verify:** the curl loop and Grafana both showed all 8 pods between 38% and 46% CPU within two minutes.
6. **Guard it:** a policy check in the pipeline now flags `balance: source` on any route that is not passthrough.

> 💡 **What changed**
> 
> Atharv did not add pods, buy a bigger cluster or touch the app. One annotation decided where 40,000 students went. Load balancing problems usually look like capacity problems, so check how traffic is shared before you scale.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: the router sends traffic straight to pod IPs from EndpointSlices; the Service only selects pods.
- Reality: more pods help only if the algorithm actually sends traffic to them.
- Reality: sticky cookies override the algorithm for returning clients.
- Reality: weights are relative numbers from 0 to 256, not exact percentages per request.

**❌ Cons**

- Myth: the route sends traffic to the Service ClusterIP and kube-proxy balances it.
- Myth: if pods are uneven, scaling out always fixes it.
- Myth: setting roundrobin guarantees every browser rotates across pods.
- Myth: a 90 and 10 split means request number 10 always goes to the canary.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using source balance behind a WAF or CDN | Few client IPs, so a few pods take all load | Use random or roundrobin, with cookies if needed |
| Load testing with one cookie jar | Every virtual user lands on one pod | Disable cookies in the tool or on the route |
| No readiness probe | Router sends traffic to pods still starting | Add a readiness probe on a real health path |
| Weighted split with the random default | Split drifts from the weights you set | Set balance to roundrobin with alternateBackends |
| Long lived WebSockets with roundrobin | Old pods hold thousands of connections | Use leastconn for connection heavy apps |

---

## 10. Interview Questions on This Topic

Route load balancing comes up in OpenShift admin and platform engineer interviews, often as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| How does the router choose a pod? | HAProxy backend per route, pod IPs from EndpointSlices, balance algorithm, sticky cookie |
| What is the default algorithm? | random for most routes, source for passthrough routes |
| How do you split traffic between two versions? | alternateBackends with weights, oc set route-backends, roundrobin |
| Why might one pod get most traffic? | source hashing behind NAT, sticky cookies, readiness issues, long connections |
| Why no cookies on passthrough routes? | The router never decrypts the traffic, so it cannot read or set HTTP headers |

#### A weak answer and a strong one

> The route uses the Service, and the Service load balances across the pods.

> The router is HAProxy. It reads ready pod IPs from EndpointSlices and builds one backend per route, so the Service ClusterIP is skipped. I choose the algorithm with the balance annotation: random by default, roundrobin for weighted canaries, leastconn for WebSockets, and source only for passthrough. Once I found two pods taking all traffic because source hashing sat behind a WAF with two IPs, and switching to roundrobin fixed it in minutes.

The strong answer explains the mechanism, names real annotations and ends with a real debugging story that invites good follow up questions.

---

## 11. Try This Today

You can practise on the free Developer Sandbox for Red Hat OpenShift, or on OpenShift Local on your laptop.

- **Deploy:** `oc new-app httpd~https://github.com/sclorg/httpd-ex --name hello`, wait for the build, then `oc scale deploy/hello --replicas=3`.
- **Expose:** `oc create route edge hello --service=hello` and note the host from `oc get route hello`.
- **Send traffic:** run `curl -s -o /dev/null` against the route 30 times in a loop, exactly like section 7.
- **Measure:** the httpd image logs each request to stdout, so count the hits per pod with the script below.
- **Experiment:** annotate the route with `balance=source`, clear the counts by restarting the pods, send traffic again and watch one pod take every request. Then switch to `roundrobin` and compare.

```bash
for pod in $(oc get pods -l deployment=hello -o name); do
  echo "$pod $(oc logs "$pod" | grep -c 'GET /')"
done
```

*Prints each pod name with the number of GET requests it served.*

---

## 12. Key Takeaways

- The OpenShift router is HAProxy, and it balances across ready pod IPs taken from EndpointSlices.
- The balance annotation picks random, roundrobin, leastconn or source; random is the default except for passthrough routes.
- Sticky cookies send returning clients to the same pod; turn them off when sessions live outside the pod.
- alternateBackends with weights and oc set route-backends give you canary and A/B splits.
- Uneven pods are often a balancing problem, not a capacity problem. Measure before you scale.
- Next up is **Route troubleshooting**, which walks through the 503, 502 and wrong host errors you will meet on routes and how to trace each one.
