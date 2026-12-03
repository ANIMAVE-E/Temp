# Load balancing

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-load-balancing

Charvi was the DevOps engineer at an edtech company in Bengaluru that ran live evening classes for engineering students. The platform ran on Azure Red Hat OpenShift in the Central India region, and the busiest service was `class-api`, which handled joins, chat and quiz answers for every live class.

One evening a popular mock interview session pulled in 40,000 students at 7 PM sharp. The HorizontalPodAutoscaler did its job and scaled `class-api` from 3 pods to 6 within two minutes. Yet the dashboard stayed red. Three pods sat at 92% CPU while the three new ones idled at 4%, and p95 latency climbed to 3.8 seconds. Students who had joined early were glued to the old pods, and the new pods got almost nothing. Adding capacity had not helped because traffic was not being shared. That evening taught Charvi that in OpenShift, load balancing is not one switch but a few layers, each with its own settings.

![Map of this topic. A black header node reads Load balancing and points to six parts. Three layers, cloud load balancer, router and service. Router algorithms, random, leastconn and more. Service level, OVN spreads connections. Sticky sessions, cookies and source. Weighted backends, canary with routes. Interview questions, what they really ask.](../images/openshift-load-balancing/1796029271432-940947635.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Load Balancing Means in OpenShift

> 💡 **In one line**
> 
> Load balancing in OpenShift is the chain of components, from a cloud or hardware load balancer to the HAProxy based router to the Service, that shares incoming requests across the healthy pods of an app.

Each layer makes its own decision. The outer load balancer picks a router pod. The router picks an application pod using the rules on the Route. Traffic inside the cluster that goes to a Service, from one app to another, is spread by the cluster network. Most surprises, like Charvi's, come from not knowing which layer made the decision.

Only pods that pass their **readiness probe** are added to the endpoints that the router and the Service use. A pod that is Running but not Ready gets no traffic, which is exactly what you want during start up.

---

## 2. The Three Layers

![Request path in two rows. Top row from left to right: the student browser resolves DNS to the ingress IP. The cloud load balancer, an Azure Load Balancer on ports 80 and 443. Router pods running HAProxy with 2 replicas, highlighted in yellow. Bottom row from left to right: route rules such as balance mode and cookies, also yellow. Ready endpoints, pod IPs only. The class-api pods serve the request, shown in black.](../images/openshift-load-balancing/1796029272281-621161210.png)

*Outside traffic passes the cloud load balancer, then the router, then lands on a ready pod.*

| Layer | What it is | What it balances |
|---|---|---|
| External load balancer | Cloud LB (AWS ELB, Azure Load Balancer, Google Cloud LB) or your own F5 or HAProxy on premises | Connections across router pods on the ingress nodes |
| Ingress Controller (router) | HAProxy pods in the openshift-ingress namespace, managed by the Ingress Operator | HTTP and TLS requests across pod endpoints of each Route |
| Service | ClusterIP virtual IP handled by OVN-Kubernetes | Pod to pod traffic inside the cluster |

On ARO, ROSA and other cloud installs, the default Ingress Controller publishes the router through a Service of type LoadBalancer, and the cloud creates the outer load balancer for you. On vSphere and bare metal installer provisioned clusters, OpenShift runs keepalived to float the API and ingress virtual IPs. On user provisioned installs you bring your own load balancer for ports 6443 and 22623 (API and machine config) and 80 and 443 (ingress).

```bash
oc get svc -n openshift-ingress
oc get pods -n openshift-ingress -o wide
```

On an ARO cluster the output looks like this; IPs, names and ages will differ.

```plaintext
NAME                      TYPE           CLUSTER-IP      EXTERNAL-IP    PORT(S)                      AGE
router-default            LoadBalancer   172.30.84.112   20.204.61.17   80:31508/TCP,443:30917/TCP   301d
router-internal-default   ClusterIP      172.30.12.209   <none>         80/TCP,443/TCP,1936/TCP      301d
NAME                              READY   STATUS    RESTARTS   AGE   IP            NODE                              NOMINATED NODE   READINESS GATES
router-default-7f6d8b9c54-hx4zq   1/1     Running   0          18d   10.129.2.14   aro-edu-worker-centralindia1-9x   <none>           <none>
router-default-7f6d8b9c54-pl2nw   1/1     Running   0          18d   10.131.0.22   aro-edu-worker-centralindia2-4k   <none>           <none>
```

Two router replicas on two different workers is the default on a highly available cluster, so losing one node does not take ingress down.

---

## 3. Router Algorithms

The router picks a pod for each new connection using the algorithm set on the Route. You change it with one annotation.

| Value of haproxy.router.openshift.io/balance | How it picks a pod | Good for |
|---|---|---|
| random | Picks a pod at random, smoothed by HAProxy | Default for most routes, spreads well when pods scale |
| roundrobin | Takes turns through the pods | Short requests of similar cost |
| leastconn | Sends to the pod with fewest open connections | WebSockets, long polling, slow requests |
| source | Hashes the client IP to a pod | Default for passthrough routes, simple stickiness |

![Decision diagram. A black header node asks which balance mode, look at the traffic. Below it, three options side by side. random or roundrobin, for short requests, in white. leastconn, for long connections, highlighted in yellow. source or cookies, when a client needs the same pod each time, in grey.](../images/openshift-load-balancing/1796029273078-122923545.png)

*Pick the mode from the shape of the traffic, not from habit.*

```bash
oc annotate route class-api -n live-class haproxy.router.openshift.io/balance=leastconn --overwrite
oc get route class-api -n live-class -o jsonpath='{.metadata.annotations}{"\n"}'
```

```plaintext
route.route.openshift.io/class-api annotated
{"haproxy.router.openshift.io/balance":"leastconn"}
```

The router notices the change within seconds and reloads its HAProxy configuration without dropping existing connections.

---

## 4. Sticky Sessions

This was the real cause of Charvi's bad evening. For HTTP, edge and re-encrypt routes, the router sets a cookie on the first response. The browser sends it back, and the router keeps that browser on the same pod. That helps apps that keep session data in pod memory. It hurts apps like `class-api`, which kept no session state because it used JWT tokens.

When the autoscaler added three pods, every student who had already joined carried a cookie pointing at an old pod. Only brand new visitors could reach the new pods. The fix was to turn cookies off and use leastconn for the long lived chat connections.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: class-api
  namespace: live-class
  annotations:
    haproxy.router.openshift.io/balance: leastconn
    haproxy.router.openshift.io/disable_cookies: "true"
    haproxy.router.openshift.io/timeout: 60s
spec:
  host: class-api.apps.ocp.example.com
  to:
    kind: Service
    name: class-api
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*A stateless API: no sticky cookie, fewest connections wins, 60 second server timeout.*

- **disable_cookies:** stops the router from setting the affinity cookie. The value must be the string "true".
- **balance: leastconn:** sends each new connection to the least busy pod, so new pods fill up quickly.
- **timeout: 60s:** gives slow quiz submissions a minute before HAProxy gives up. The default is 30 seconds.
- **router.openshift.io/cookie_name:** the opposite case: if you do want stickiness, this names the cookie so your app or tests can see it.

```bash
for _ in 1 2 3 4 5 6; do curl -s -w '\n' https://class-api.apps.ocp.example.com/hostname; done
```

*Six requests without a cookie jar. The /hostname endpoint returns the pod name.*

```plaintext
class-api-5d7b9c6f8d-4kq2m
class-api-5d7b9c6f8d-x8r7t
class-api-5d7b9c6f8d-jz9wd
class-api-5d7b9c6f8d-m2v6p
class-api-5d7b9c6f8d-4kq2m
class-api-5d7b9c6f8d-c7hnb
```

---

## 5. Weighted Backends for Canary Releases

A Route can send traffic to up to four Services, each with a weight from 0 to 256. This is load balancing between versions, and it is how many OpenShift teams run a simple canary.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: class-api
  namespace: live-class
spec:
  host: class-api.apps.ocp.example.com
  to:
    kind: Service
    name: class-api-v1
    weight: 90
  alternateBackends:
    - kind: Service
      name: class-api-v2
      weight: 10
  port:
    targetPort: http
  tls:
    termination: edge
```

*About 10% of new connections go to version 2.*

```bash
oc set route-backends class-api class-api-v1=90 class-api-v2=10 -n live-class
oc set route-backends class-api -n live-class
```

```plaintext
route.route.openshift.io/class-api backends updated
NAME              KIND     TO            WEIGHT
routes/class-api  Service  class-api-v1  90 (90%)
routes/class-api  Service  class-api-v2  10 (10%)
```

Weights split connections between Services, not users. With sticky cookies on, a returning browser stays where it landed, so check cookie settings before trusting a canary percentage.

---

## 6. Load Balancing Inside the Cluster

When one app calls another through its Service name, for example `http://class-api.live-class.svc:8080`, the router is not involved. OVN-Kubernetes, the default network plugin on OpenShift 4, programs load balancer rules in Open vSwitch on every node and spreads new connections across the ready endpoints of the Service.

Services can also be sticky. `sessionAffinity: ClientIP` keeps each client pod on the same backend for a timeout, three hours by default.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: class-api
  namespace: live-class
spec:
  selector:
    app: class-api
  ports:
    - name: http
      port: 8080
      targetPort: 8080
  sessionAffinity: ClientIP
  sessionAffinityConfig:
    clientIP:
      timeoutSeconds: 1800
```

*Client IP stickiness for 30 minutes. Use it only when the app truly needs it.*

> 💡 **Connections, not requests**
> 
> Every layer here balances connections. A client that opens one HTTP/2 or gRPC connection and sends thousands of requests over it will keep hitting one pod. If load looks uneven, check how many connections each client keeps open before blaming the algorithm.

---

## 7. Charvi's Evening, Replayed Properly

The next big session drew 46,000 students. This time the six pods stayed between 55% and 64% CPU and p95 latency held at 280 ms.

1. **Measure first:** `oc adm top pods -n live-class -l app=class-api` to see whether load is uneven across pods.
2. **Confirm the cause:** check the response headers for a `Set-Cookie` from the router.
3. **Match the app:** class-api keeps no session in memory, so cookies came off.
4. **Pick the algorithm:** leastconn, because chat used long lived WebSocket connections.
5. **Raise timeouts where needed:** 60 seconds for slow quiz submissions.
6. **Test a scale up:** scale from 3 to 6 pods during a load test and watch the new pods pick up work within a minute.

```plaintext
NAME                         CPU(cores)   MEMORY(bytes)
class-api-5d7b9c6f8d-4kq2m   1196m        598Mi
class-api-5d7b9c6f8d-c7hnb   1104m        571Mi
class-api-5d7b9c6f8d-jz9wd   1251m        603Mi
class-api-5d7b9c6f8d-m2v6p   1138m        588Mi
class-api-5d7b9c6f8d-x8r7t   1279m        612Mi
class-api-5d7b9c6f8d-zq4fd   1167m        580Mi
```

> **Note**
> 
> Each pod had a CPU limit of 2 cores, so 1100m to 1280m is roughly 55% to 64%. Even numbers across pods are the sign that balancing works.

---

## 8. Common Myths

**✅ Pros**

- Reality: scaling only helps if traffic actually reaches the new pods.
- Reality: router cookies are on by default for HTTP, edge and re-encrypt routes.
- Reality: load balancers share connections, so one busy HTTP/2 client stays on one pod.
- Reality: Route traffic goes straight from the router to pod IPs, not through the Service IP.

**❌ Cons**

- Myth: more pods always means lower latency.
- Myth: OpenShift routes are never sticky unless you ask.
- Myth: every single request is balanced separately.
- Myth: the router sends traffic to the ClusterIP of the Service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving cookies on for a stateless API | New pods get little traffic after a scale up | Set disable_cookies to "true" |
| roundrobin for WebSocket traffic | Some pods collect many long connections | Use leastconn |
| No readiness probe | Pods get traffic before the app has started | Add a readiness probe on a real health path |
| Single router replica | One node failure takes all ingress down | Keep at least 2 router replicas on different nodes |
| Trusting canary weights with sticky sessions | Real split differs from the configured weights | Disable cookies or measure by connections |

---

## 10. Interview Questions on This Topic

Expect these when the interviewer asks how traffic reaches a pod on OpenShift.

| Question | What a strong answer includes |
|---|---|
| How does external traffic reach a pod? | DNS, cloud or own LB, HAProxy router pods, Route, ready endpoints |
| How do you change the algorithm for one Route? | haproxy.router.openshift.io/balance with random, roundrobin, leastconn or source |
| Why is load uneven after a scale up? | Sticky cookies, long lived connections, missing readiness probes |
| How do you run a canary with routes? | alternateBackends with weights, oc set route-backends |
| How does Service load balancing work? | ClusterIP handled by OVN-Kubernetes, sessionAffinity ClientIP option |

#### A weak answer and a strong one

> OpenShift has a load balancer built in, so traffic is automatically shared across all pods.

> Outside traffic hits a cloud or on premises load balancer, which spreads connections across the HAProxy router pods. The router uses the Route's balance annotation, random by default, and sets a sticky cookie for HTTP and edge routes. Inside the cluster, OVN-Kubernetes balances Service traffic. Once a scale up did not help because every existing user had a router cookie, so I disabled cookies for that stateless API and switched to leastconn for its WebSockets.

The strong answer walks each layer in order, names the real settings and ends with a problem the candidate traced to one layer.

---

## 11. Try This Today

The free Red Hat Developer Sandbox gives you a project with routes on a real OpenShift cluster. Plan for about 25 minutes.

- **Deploy:** `oc create deployment hello --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=3`, then `oc expose deployment hello --port=8080`.
- **Expose:** `oc expose service/hello` and note the host from `oc get route hello`.
- **See the cookie:** run `curl -sI http://HOST` and find the `Set-Cookie` header that the router adds.
- **Turn it off:** `oc annotate route hello haproxy.router.openshift.io/disable_cookies=true`, then run curl again and confirm the header is gone.
- **Change the algorithm:** set `haproxy.router.openshift.io/balance=roundrobin` and read it back with `oc describe route hello`.

---

## 12. Key Takeaways

- OpenShift load balancing has three layers: the external load balancer, the HAProxy router and the Service.
- Set the router algorithm per Route with haproxy.router.openshift.io/balance; random is the default for most routes.
- Router cookies make HTTP, edge and re-encrypt routes sticky by default; disable them for stateless apps.
- Weighted alternateBackends give you simple canary releases on a single Route.
- Every layer balances connections, and only ready pods receive traffic.
- Next up is **Failure domains**, which looks at the nodes, racks and zones these layers must survive losing.
