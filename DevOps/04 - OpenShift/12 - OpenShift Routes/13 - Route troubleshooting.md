# Route troubleshooting

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-route-troubleshooting

Kiara was the on call SRE at a food delivery startup in Hyderabad. On a Friday at 12:40 PM, right before the lunch rush, the team moved the `menu-api` service into a new OpenShift namespace called `food` as part of a cleanup. The pipeline went green. Two minutes later the mobile app showed empty menus, and the route returned a grey page that said *Application is not available*.

Lunch orders dropped from about 900 a minute to 40. Kiara restarted the pods, then the router pods, then rolled back the image, and each step took five minutes and fixed nothing. After 26 minutes and roughly 18,000 lost orders, a teammate noticed the Service had no endpoints. The new Deployment used a different label from the one the Service selected. The fix took ten seconds. Finding it took 26 minutes because Kiara guessed instead of walking the request path one hop at a time. This lesson teaches that walk.

![Map of this topic. A black header node, Route troubleshooting, points to six parts. Walk the path, DNS to router to pod. Reading router logs, NOSRV and timeouts. Route admission, is the host accepted. TLS and redirects, certs, loops and reencrypt. Service and endpoints, selector and port. Interview questions, what they really ask.](../images/openshift-route-troubleshooting/1796025241751-969578817.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Route Troubleshooting Really Is

> 💡 **In one line**
> 
> Route troubleshooting is checking each hop a request takes, DNS, the router, the route admission, the Service, its endpoints and finally the pod, in order, until you find the first hop that is broken.

A route failure looks the same to users whatever the cause: the site is down. But the cause sits in exactly one place. The trick is to stop restarting things and start asking yes or no questions in the same order the request travels. Each question has a command that answers it in seconds.

> Do not fix what you have not found. Find the first broken hop, fix only that, then test again.

---

## 2. Walk the Request Path

Every request to a route passes five checkpoints. If any one of them fails, the user sees an error.

![The request path in two rows. First row: 1, DNS, the host resolves to the ingress. 2, Router, the route is admitted, highlighted in yellow. 3, Service, the selector matches pods. Second row: 4, Endpoints, ready pod IPs are listed, highlighted in yellow. 5, Pod, it listens on the target port. Finally a black node, Response, 200 back to the user.](../images/openshift-route-troubleshooting/1796025243124-746663531.png)

*Check the hops in this order. The yellow ones cause most real incidents.*

| Hop | Question to ask | Command that answers it |
|---|---|---|
| DNS | Does the host resolve to the ingress address? | dig +short HOST |
| Router | Are router pods running and healthy? | oc get co ingress |
| Admission | Did the router accept this route? | oc describe route NAME |
| Service | Does the selector match the pod labels? | oc describe svc NAME |
| Endpoints | Are any ready pod IPs listed? | oc get endpointslices -l kubernetes.io/service-name=NAME |
| Pod | Does the app answer on the target port? | curl from a test pod to the Service |

---

## 3. DNS and Router Health

OpenShift uses a wildcard record like `*.apps.ocp.example.in` that points at the ingress load balancer. A route under that domain resolves automatically. A custom domain like `menu.example.in` needs its own DNS record, usually a CNAME to the apps domain.

```bash
dig +short menu-api-food.apps.ocp.example.in
oc get co ingress
oc -n openshift-ingress get pods -o wide
```

*Check that the host resolves, that the ingress cluster operator is healthy, and that router pods are running.*

```plaintext
203.0.113.40
NAME      VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
ingress   4.20.8    True        False         False      12d
NAME                              READY   STATUS    RESTARTS   AGE   IP           NODE
router-default-6b8f9c7d5d-4kxqv   1/1     Running   0          12d   10.0.12.21   infra-0
router-default-6b8f9c7d5d-wz7mn   1/1     Running   0          12d   10.0.12.22   infra-1
```

This output comes from a lab cluster; your names and versions will differ. If `dig` returns nothing, the problem is DNS and nothing inside the cluster will help. If the ingress operator shows `DEGRADED True`, every route is affected, not just yours.

---

## 4. Was the Route Admitted?

A route exists as an object even when the router refuses it. The most common reason is **HostAlreadyClaimed**: an older route in another namespace already uses the same host. The router keeps serving the older one.

```bash
oc -n food describe route menu-api
```

*The Requested Host section shows whether each router admitted the route.*

```plaintext
Name:            menu-api
Namespace:       food
Labels:          app.kubernetes.io/name=menu-api
Requested Host:  menu-api-food.apps.ocp.example.in
                    exposed on router default (host router-default.apps.ocp.example.in) 3 minutes ago
Path:            <none>
TLS Termination: edge
Insecure Policy: Redirect
Endpoint Port:   http

Service:    menu-api
Weight:     100 (100%)
Endpoints:  <none>
```

Two useful facts in one screen. The route is admitted, so DNS and the router are fine. And `Endpoints: <none>` tells you exactly where to look next. A rejected route instead shows a line like *rejected by router default: HostAlreadyClaimed*.

> **Note**
> 
> When you move an app between namespaces, delete the old route first or give the new one a different host. Otherwise the old, empty route keeps the host and the new one is rejected.

---

## 5. Service, Endpoints and the Pod

The router sends traffic only to pod IPs listed in the Service's EndpointSlices. A pod is listed only if its labels match the Service selector and its readiness probe passes.

```bash
oc -n food get endpointslices -l kubernetes.io/service-name=menu-api
oc -n food get svc menu-api -o jsonpath='{.spec.selector}{"\n"}'
oc -n food get pods --show-labels
```

*List endpoints, print the Service selector, then compare it with the real pod labels.*

```plaintext
NAME             ADDRESSTYPE   PORTS     ENDPOINTS   AGE
menu-api-7tqzk   IPv4          <unset>   <unset>     6m
{"app":"menu-api"}
NAME                        READY   STATUS    RESTARTS   AGE   LABELS
menu-api-5d7c9b8f6c-2hjlp   1/1     Running   0          6m    app.kubernetes.io/name=menu-api,pod-template-hash=5d7c9b8f6c
menu-api-5d7c9b8f6c-q8rvx   1/1     Running   0          6m    app.kubernetes.io/name=menu-api,pod-template-hash=5d7c9b8f6c
```

There it is. The Service selects `app=menu-api`, but the pods carry `app.kubernetes.io/name=menu-api`. Pods are healthy, the router is healthy, and still nothing connects them. Fix the selector in Git:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: menu-api
  namespace: food
spec:
  selector:
    app.kubernetes.io/name: menu-api
  ports:
    - name: http
      port: 8080
      targetPort: 8080
```

*The selector now matches the pod labels, and the port name matches the route's targetPort of http.*

If endpoints exist but the route still fails, test the Service from inside the cluster to skip the router completely:

```bash
oc -n food run tmp-curl --rm -i --restart=Never --image=registry.access.redhat.com/ubi9/ubi -- curl -s -o /dev/null -w '%{http_code}\n' http://menu-api.food.svc:8080/healthz
```

*A 200 here means the app and Service are fine, so the problem is at the route or router.*

---

## 6. Reading the Router's Own Logs

Router access logs are off by default. A cluster admin can turn them on for the default IngressController, which adds a `logs` sidecar container to each router pod.

```bash
oc -n openshift-ingress-operator patch ingresscontroller/default --type=merge -p '{"spec":{"logging":{"access":{"destination":{"type":"Container"}}}}}'
oc -n openshift-ingress logs deploy/router-default -c logs --tail=20 | grep menu-api
```

*Enable access logs, then read the latest lines for one route.*

```plaintext
10.0.12.5:51322 [14/Nov/2026:12:44:41.508] fe_sni~ be_edge_http:food:menu-api/<NOSRV> 0/-1/-1/-1/0 503 3324 - - SC-- 12/8/0/0/0 0/0 "GET /v2/menu HTTP/1.1"
```

This line is trimmed, and your fields may differ. Read it from left to right: the backend is `be_edge_http:food:menu-api`, the server is `<NOSRV>`, meaning HAProxy had no pod to send to, and the status is 503. A line ending in a 504 with a termination code like `sH--` means the pod accepted the request but did not answer before the timeout.

| Router status | Usual meaning | First thing to check |
|---|---|---|
| 503 with NOSRV | No ready endpoints for the route | Selector, readiness probe, pod crashes |
| 503 on every route | Router itself unhealthy or wrong shard | oc get co ingress, router pods |
| 502 | Pod closed the connection or sent a bad response | App logs, wrong port, TLS to a plain HTTP pod |
| 504 | Pod too slow, default server timeout is 30s | App latency, haproxy.router.openshift.io/timeout |
| Connection reset on passthrough | Pod is not serving TLS itself | App TLS config and certificate |

---

## 7. TLS, Redirects and NetworkPolicy

Three more causes show up often once the basics work.

#### Which certificate is being served?

```bash
openssl s_client -connect menu-api-food.apps.ocp.example.in:443 -servername menu-api-food.apps.ocp.example.in </dev/null 2>/dev/null | openssl x509 -noout -subject -issuer -enddate
```

*Shows the certificate the router presents for this host.*

```plaintext
subject=CN=*.apps.ocp.example.in
issuer=CN=ingress-operator@1761287712
notAfter=Oct 24 06:35:12 2028 GMT
```

An issuer of `ingress-operator` means the router is using the cluster's default wildcard certificate, not the custom one you expected. Check the `tls` section of the route.

- **Reencrypt routes:** the router opens a new TLS connection to the pod. If the pod's certificate is not trusted, the router returns 503. Use a service serving certificate or set `destinationCACertificate`.
- **Redirect loops:** with `insecureEdgeTerminationPolicy: Redirect`, the app sees plain HTTP from the router. If the app also forces HTTPS without reading `X-Forwarded-Proto`, the browser loops until it gives up.
- **NetworkPolicy:** a deny all policy in the namespace blocks the router too. Allow traffic from namespaces labelled `policy-group.network.openshift.io/ingress: ""`.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-openshift-ingress
  namespace: food
spec:
  podSelector: {}
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              policy-group.network.openshift.io/ingress: ""
```

*Lets router pods reach every pod in the food namespace while other policies stay in place.*

---

## 8. Kiara's Lunch Rush, Done Properly

The symptom tells Kiara where to start, and the checklist keeps the order honest.

![Decision tree starting from a black node, What does the user see. Three branches: 503 not available page, check admission, endpoints and network policy, highlighted in yellow. Cannot resolve host, check DNS and the wildcard record. 502 or 504, app crash or timeout. All three lead to a black node, Fix one hop, then retest with curl.](../images/openshift-route-troubleshooting/1796025244089-970234960.png)

*The symptom tells you which hop to start from. Most real outages are the yellow branch.*

1. **Reproduce:** `curl -sv https://HOST/path` and note the exact status and certificate.
2. **Check DNS:** `dig +short HOST` must return the ingress address.
3. **Check admission:** `oc describe route` must say exposed on router default.
4. **Check endpoints:** at least one ready pod IP, and the selector matching pod labels.
5. **Bypass the router:** curl the Service from a test pod to prove the app works.
6. **Check the edges:** TLS type, redirect policy, NetworkPolicy and timeout annotation.

A month later the same kind of failure hit the `offers-api` after another namespace move. This time Kiara opened a notebook and walked the path. `dig` resolved in one second. `oc describe route` showed the route admitted and `Endpoints: <none>`. The selector check showed `app=offers-api` against pods labelled `app.kubernetes.io/name=offers-api`. Kiara fixed the selector in Git, Argo CD synced, and the route returned 200 four minutes after the first alert. Orders never dropped below 850 a minute.

> 💡 **What changed**
> 
> Kiara did not learn a new tool. The commands were the same ones available during the first outage. What changed was the order: DNS, router, admission, endpoints, pod. Asking each question once, in sequence, turned a 26 minute guess into a 4 minute fix.

The team also added a pipeline check that fails any deploy where a Service selector matches zero pod labels in the rendered manifests.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the 503 page usually means the router has no ready pod, so look at endpoints first.
- Reality: a route object can exist and still be rejected; check its admission status.
- Reality: running pods mean nothing to the router unless the selector matches and readiness passes.
- Reality: a slow app gives 504 after the route timeout, which you can raise per route.

**❌ Cons**

- Myth: a 503 means the router is broken, so restart the router pods.
- Myth: if oc get route lists it, the route is working.
- Myth: if pods show Running, traffic must be reaching them.
- Myth: 504 errors mean the cluster network is down.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting router pods first | Every route blips and the real cause stays | Check endpoints and admission before touching routers |
| Route targetPort not matching a Service port | Router has no valid port, users get 503 | Use the Service port name, like http |
| Changing pod labels without the Service | Endpoints become empty after deploy | Change selector and labels together in Git |
| Reencrypt to a pod with an untrusted cert | 503 even though the pod is healthy | Use service serving certs or set the destination CA |
| Adding deny all NetworkPolicy alone | Router traffic is blocked | Add an allow rule for the ingress policy group |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A route shows Application is not available. What do you do? | Walk DNS, admission, selector, endpoints, readiness, then curl the Service |
| What does HostAlreadyClaimed mean? | An older route already owns the host, so the router rejects the newer one |
| 502 versus 503 versus 504 on a route? | Bad pod response, no server available, pod too slow for the timeout |
| How do you read router access logs? | Enable access logging on the IngressController, read the logs sidecar, look for NOSRV |
| Route works in one namespace but not another? | NetworkPolicy blocking the ingress policy group, or a host clash |

#### A weak answer and a strong one

> I would restart the pods and the router, and if that does not work I would redeploy the app.

> I walk the request path in order. dig to confirm DNS, oc describe route to see if it is admitted, then compare the Service selector with pod labels and check EndpointSlices for ready IPs. Then I curl the Service from a test pod to bypass the router. In one outage the endpoints were empty because the selector used app while pods used app.kubernetes.io/name, and fixing the selector brought the route back in minutes.

The strong answer shows a method, names exact commands and ends with a real cause, which is what interviewers listen for.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local, and break a route on purpose.

- **Deploy:** `oc new-app httpd~https://github.com/sclorg/httpd-ex --name web` and `oc create route edge web --service=web`.
- **Break it:** run `oc set selector svc/web app=wrong` and open the route. You should see the 503 page.
- **Diagnose:** run `oc describe route web` and the EndpointSlice command from section 5, and note what each shows.
- **Fix it:** run `oc set selector svc/web deployment=web`, then confirm the route returns 200 with `curl -s -o /dev/null -w '%{http_code}' https://HOST`.

---

## 12. Key Takeaways

- Walk the path in order: DNS, router health, route admission, Service selector, endpoints, pod.
- The 503 Application is not available page almost always means no ready endpoints for the route.
- oc describe route shows admission status and endpoints on one screen.
- Router access logs with NOSRV, and status codes 502 and 504, point at the exact hop.
- TLS type, redirect policy and NetworkPolicy are the next suspects once endpoints are fine.
- Next up is **Persistent Volumes**, which explains how OpenShift gives pods storage that survives restarts and rescheduling.
