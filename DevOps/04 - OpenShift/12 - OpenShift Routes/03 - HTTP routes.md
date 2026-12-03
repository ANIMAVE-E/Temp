# HTTP routes

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-http-routes

Amaira was the only DevOps engineer at an edtech startup in Jaipur that ran mock tests for about 60,000 engineering aspirants. A new quiz app had just moved to the company's OpenShift cluster, and 14 testers needed to try it on the staging project every day. There was no URL. Each tester asked a developer to run `oc port-forward` on a laptop and share a tunnel, and the tunnels died whenever a laptop slept. The team lost about 40 minutes every morning just getting testers connected.

There was a second problem. The quiz frontend and the quiz API were two separate services, so the browser called the API on a different host, and half the test runs failed with CORS errors. On top of that, the "export results" report took around 45 seconds to build, and every export ended in a `504 Gateway Timeout` once it was reachable at all. Amaira did not need certificates or a public launch yet. The staging app sat behind the office VPN. What the team needed was a stable HTTP address, one host for both services, and a sane timeout. A plain HTTP route gives all three.

![Map of this topic. A black header node, HTTP routes, points to six parts. Plain HTTP on port 80, with no TLS anywhere. oc expose, a route in one command. The Route YAML, with host, path and port. Path based routing, one host for many services. Timeouts and cookies, the annotations that matter. And interview questions, what they really ask.](../images/openshift-http-routes/1796025349952-880773696.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an HTTP Route Is

> 💡 **In one line**
> 
> An HTTP route, also called an unsecured route, is an OpenShift Route with no `tls` section, so the router accepts plain HTTP on port 80 for a host name and forwards each request to the pods behind a Service.

A **Route** is an OpenShift resource in the `route.openshift.io/v1` API group. It tells the cluster's router, an HAProxy based Ingress Controller, that requests for a certain host name, and optionally a certain path, belong to a certain Service. When the route has no `tls` block at all, it is an HTTP route. Nothing is encrypted between the browser and the router, or between the router and the pod.

That sounds risky, and on the public internet it is. But plain HTTP routes are still common in real clusters: internal staging apps behind a VPN, quick demos, health endpoints that a monitoring tool polls, and apps that sit behind another proxy which already handles TLS. You also need to understand HTTP routes well, because edge and re-encrypt routes behave exactly the same way once the router has decrypted the traffic.

> An HTTP route is the simplest contract in OpenShift: this host name and this path go to this Service.

---

## 2. How a Request Travels Through an HTTP Route

Every OpenShift cluster has an ingress domain such as `apps.ocp4.example.in`. A wildcard DNS record, `*.apps.ocp4.example.in`, points at a load balancer in front of the router pods, which usually run on infra or worker nodes in the `openshift-ingress` namespace.

![Path of one HTTP request from top to bottom. The tester's browser opens an http URL on the quiz-web host. Wildcard DNS resolves star dot apps to the load balancer. The load balancer sends port 80 to the router pods. The router pod, HAProxy, highlighted in yellow, matches the Host header and the path. The router then sends the request straight to the Service endpoint pod IPs, also yellow. Finally the quiz-web pod, in black, answers on port 8080.](../images/openshift-http-routes/1796025351790-186196621.png)

*The router reads the Host header and path, then talks to pod IPs directly.*

- **Host header:** HTTP/1.1 clients always send a `Host` header. The router uses it to pick the route, so many apps can share the same router on port 80.
- **Endpoints, not the Service IP:** the router watches the Service's endpoints and adds each ready pod IP as a server in its HAProxy backend. The Service only acts as a label selector here.
- **Readiness:** a pod that fails its readiness probe is removed from the endpoints, so the router stops sending it traffic within a few seconds.
- **No ready pods:** the router returns its own `503 Service Unavailable` page that says *Application is not available*.

---

## 3. Creating an HTTP Route With oc expose

The fastest way to get a route is `oc expose` on an existing Service. Amaira started with the frontend.

```bash
oc project quiz-staging
oc expose service/quiz-web --port=http
oc get route quiz-web
```

*`oc expose service` creates an unsecured route. `--port` picks the Service port by name when the Service has more than one.*

On an OpenShift 4.18 cluster the output looks like this; your host names will differ.

```plaintext
Now using project "quiz-staging" on server "https://api.ocp4.example.in:6443".
route.route.openshift.io/quiz-web exposed
NAME       HOST/PORT                                    PATH   SERVICES   PORT   TERMINATION   WILDCARD
quiz-web   quiz-web-quiz-staging.apps.ocp4.example.in          quiz-web   http                 None
```

Notice the generated host: `<route name>-<project>.<ingress domain>`. The empty `TERMINATION` column tells you this is a plain HTTP route. A quick check from a laptop on the VPN:

```bash
curl -sI http://quiz-web-quiz-staging.apps.ocp4.example.in/
```

```plaintext
HTTP/1.1 200 OK
server: nginx/1.24.0
content-type: text/html
content-length: 1843
set-cookie: 8d2f1c7a4b6e9d03a5c1f7e2b4d6a8c0=a91c3e57d2b40f6e8c1a7d93b5e2f046; path=/; HttpOnly
cache-control: private
```

The `set-cookie` line was not added by nginx. The router adds it on HTTP routes so a browser keeps going to the same pod. You will see more about that in section 6.

---

## 4. The Route YAML, Field by Field

For anything beyond a quick test, keep the route as YAML in Git. This is the frontend route Amaira committed, with a custom host so testers get one short, stable address.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: quiz-web
  namespace: quiz-staging
  labels:
    app: quiz
spec:
  host: quiz-staging.apps.ocp4.example.in
  to:
    kind: Service
    name: quiz-web
    weight: 100
  port:
    targetPort: http
  wildcardPolicy: None
```

*quiz-web-route.yaml*

- **spec.host:** the name clients use. Leave it out and OpenShift generates one. A custom host must resolve to the router, which any name under the wildcard `*.apps` domain already does.
- **spec.to:** the Service that receives traffic. `weight` matters only when you add `alternateBackends` for A/B or canary splits.
- **spec.port.targetPort:** the Service port name or number. Use the name, so a port number change in the Service does not break the route.
- **spec.path:** optional. When set, only requests whose path starts with it match this route.
- **No tls block:** this is what makes it an HTTP route. Add `tls` and it becomes an edge, passthrough or re-encrypt route.

```bash
oc delete route quiz-web
oc apply -f quiz-web-route.yaml
oc describe route quiz-web | head -8
```

*The generated route is replaced by the one from Git, so Git stays the only source of truth.*

```plaintext
route.route.openshift.io "quiz-web" deleted
route.route.openshift.io/quiz-web created
Name:			quiz-web
Namespace:		quiz-staging
Created:		3 seconds ago
Labels:			app=quiz
Annotations:		<none>
Requested Host:		quiz-staging.apps.ocp4.example.in
			   exposed on router default (host router-default.apps.ocp4.example.in) 3 seconds ago
```

The *exposed on router default* line is the one to look for. If it says *rejected* instead, the host is usually already claimed by another route, often in another project.

---

## 5. Path Based Routing: One Host, Two Services

This fixed the CORS problem. Amaira kept the frontend on `quiz-staging.apps.ocp4.example.in` and added a second route on the *same host* with `path: /api` pointing at the API service. Now the browser calls `/api/...` on the same origin, so there is no cross origin request at all.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: quiz-api
  namespace: quiz-staging
  labels:
    app: quiz
  annotations:
    haproxy.router.openshift.io/timeout: 90s
spec:
  host: quiz-staging.apps.ocp4.example.in
  path: /api
  to:
    kind: Service
    name: quiz-api
    weight: 100
  port:
    targetPort: http
  wildcardPolicy: None
```

*quiz-api-route.yaml: same host, a path, and a longer timeout for the slow export.*

![How the router picks a route for one host. A white node: the router receives a request with Host quiz-staging dot apps. A yellow decision: does the path start with /api? If yes, the request goes to route quiz-api, shown in black, with path /api and service quiz-api. If no, it goes to route quiz-web, with no path and service quiz-web.](../images/openshift-http-routes/1796025352626-593185943.png)

*For the same host, the route with the longest matching path wins.*

- **Longest match wins:** for one host the router tries the most specific path first, so `/api` beats the route with no path.
- **Prefix, not exact:** `/api` matches `/api`, `/api/results` and so on. The full path is passed to the pod unchanged, so the API must serve under `/api`.
- **No rewriting by default:** if the pod expects `/results` instead of `/api/results`, the `haproxy.router.openshift.io/rewrite-target` annotation can strip the prefix, set to `/`.
- **HTTP only:** path routing works on HTTP, edge and re-encrypt routes. Passthrough routes cannot use it because the router cannot read the encrypted path.

```bash
curl -s http://quiz-staging.apps.ocp4.example.in/api/health
curl -s -o /dev/null -w '%{http_code}\n' http://quiz-staging.apps.ocp4.example.in/
```

```plaintext
{"status":"UP","service":"quiz-api"}
200
```

---

## 6. Timeouts, Cookies and Headers

Most day to day route tuning happens through annotations. These are the ones Amaira actually needed, and they apply to HTTP, edge and re-encrypt routes alike.

| Annotation or behaviour | Default | Why you change it |
|---|---|---|
| haproxy.router.openshift.io/timeout | 30s server timeout | Slow reports or uploads end in 504 Gateway Timeout |
| haproxy.router.openshift.io/balance | random for HTTP based routes | leastconn suits long requests; source keeps clients on one pod |
| haproxy.router.openshift.io/disable_cookies | Cookies on | Stateless APIs and load tests want even spread |
| router.openshift.io/cookie_name | A generated hash | A readable name like quiz_sticky in browser tools |
| Forwarded and X-Forwarded-For | Added by the router | The app needs the real client IP for logs or rate limits |
| X-Forwarded-Proto | http on an HTTP route | Apps use it to build correct redirect URLs |

```bash
oc annotate route quiz-api haproxy.router.openshift.io/timeout=90s --overwrite
oc annotate route quiz-api haproxy.router.openshift.io/disable_cookies=true --overwrite
```

*Annotations apply within seconds; there is no need to restart the router or the pods.*

> **Note**
> 
> Raise timeouts only on the route that needs it. A 90 second timeout on the API route is fine. Setting 10 minutes on every route hides real problems and keeps dead connections open on the router.

---

## 7. HTTP Routes Compared With the Other Options

|  | HTTP route | Edge route | NodePort Service | oc port-forward |
|---|---|---|---|---|
| Port users hit | 80 | 443, optional 80 redirect | 30000 to 32767 on every node | Any local port |
| Encryption | None | TLS to the router | Whatever the app does | Tunnel through the API server |
| Host and path routing | Yes | Yes | No | No |
| Good for | Internal or trusted networks | Anything users touch | Non HTTP traffic in labs | One developer debugging |
| Survives a laptop going to sleep | Yes | Yes | Yes | No |

The port-forward habit was the root of Amaira's morning chaos. It is a debugging tool for one person, not a way to share an app with 14 testers.

---

## 8. Amaira's Fix, Step by Step

1. **Name the Service ports:** set the port name to `http` on both `quiz-web` and `quiz-api` so routes can refer to it.
2. **Create the frontend route:** applied `quiz-web-route.yaml` with the short host `quiz-staging.apps.ocp4.example.in`.
3. **Add the API path route:** applied `quiz-api-route.yaml` on the same host with `path: /api`.
4. **Point the frontend at a relative URL:** changed the API base URL from a full host to `/api` and redeployed.
5. **Fix the export timeout:** set `timeout: 90s` on the API route only.
6. **Check it end to end:** ran the two `curl` commands, then one full export from a browser on the VPN.

The next morning all 14 testers opened the same bookmark. The CORS failures disappeared, the export finished in 46 seconds with a `200`, and the 40 minutes of tunnel juggling was gone.

> 💡 **What changed**
> 
> The app code barely changed. Amaira gave the router a clear contract: one host, a path for the API, and a timeout that matched how slow the export really was. The router did the rest, for every tester, without anyone's laptop in the path.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: many apps share one router on port 80 because the router routes by Host header.
- Reality: the router sends traffic straight to pod IPs from the Service's endpoints.
- Reality: HTTP routes are fine on trusted networks, but anything public should use TLS.
- Reality: annotations change router behaviour within seconds, with no restart.

**❌ Cons**

- Myth: every app needs its own load balancer to get a URL.
- Myth: the router sends traffic to the Service ClusterIP.
- Myth: HTTP routes are always wrong and should never exist.
- Myth: changing a route timeout needs a router restart.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Exposing a login page on an HTTP route | Passwords travel in plain text | Use an edge route with Redirect for anything public |
| Two projects claiming one host | The newer route is rejected with HostAlreadyClaimed | Agree host names per team, or use paths in one project |
| Path route to an app that serves on / | Every /api request returns 404 from the pod | Serve under /api or set the rewrite-target annotation |
| Raising the timeout on every route | Hung requests pile up on the router | Raise it only on the slow route |
| Using port-forward to share an app | Tunnels die and only one laptop can reach it | Create a route |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes a route an HTTP route? | No tls section; plain HTTP on port 80 from client to router to pod |
| How does one router serve many apps on port 80? | It matches the Host header, then the longest path |
| Where does the router send traffic? | Directly to ready pod IPs from the Service endpoints |
| A slow request returns 504 after 30 seconds. Why? | Default route timeout; set haproxy.router.openshift.io/timeout on that route |
| Why did my route get rejected? | Host already claimed by an older route, often in another project |

#### A weak answer and a strong one

> An HTTP route exposes a service to the outside using oc expose.

> An HTTP route is a Route with no tls block. The HAProxy router matches the Host header and the longest path prefix, then sends the request straight to ready pod IPs. I used one host with a /api path route to remove CORS problems on a staging app, and raised the timeout to 90 seconds on just the API route because a report took 45 seconds. For anything public I switch to an edge route with Redirect.

The strong answer explains how routing actually works, shows a real use of paths and annotations, and knows when plain HTTP is not good enough.

---

## 11. Try This Today

You can do this for free on the Developer Sandbox for Red Hat OpenShift or on OpenShift Local (CRC).

- **Deploy two apps:** run `oc new-app --name=web registry.access.redhat.com/ubi9/httpd-24` and the same with `--name=api`.
- **Expose the first:** run `oc expose service/web --port=8080-tcp` and open the generated host with `curl -sI`. Spot the router's cookie.
- **Add a path route:** run `oc expose service/api --port=8080-tcp --path=/api --hostname=` followed by the web route's host, then request `/api` and `/`. A 404 from the api pod proves the full path reached it unchanged.
- **Watch a 503:** scale `web` to zero with `oc scale deploy/web --replicas=0` and curl the host again.
- **Try an annotation:** add `haproxy.router.openshift.io/timeout=5s` and note how the route description changes.

---

## 12. Key Takeaways

- An HTTP route is a Route with no tls section: plain HTTP on port 80 all the way to the pod.
- The router picks a route by Host header, then by the longest matching path prefix.
- The router sends requests straight to ready pod IPs from the Service endpoints.
- Annotations control timeouts, balancing and cookies per route, with no restart.
- Use HTTP routes on trusted networks only; anything public needs TLS.
- Next up is **HTTPS routes**, which adds TLS to the same contract and explains the three ways OpenShift can terminate it.
