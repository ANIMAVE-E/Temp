# oc expose

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-expose

Tara was a backend developer at an edtech startup in Kolkata that ran online mock exams for about 2 lakh students. Board results were due on a Monday, and the team had built a small `results-api` service to show each student a score card. On Friday evening Tara deployed it to the company's OpenShift 4.16 cluster. The pods came up green: three replicas, all `Running`, all `Ready`.

Then nothing could reach it. The mobile team kept asking for a URL. Tara created a Service, copied its IP, `172.30.84.19`, into a browser and got a timeout. Two hours went into an Ingress file copied from a Kubernetes blog. When a URL finally worked it was plain HTTP, and the mobile app refused to call it. On Monday morning the PDF score cards took about 40 seconds to build, and students saw a 504 error page. Every one of those problems has a one line answer, and most of them start with `oc expose`.

![Map of this topic. A black header node reads oc expose and points to six parts. What oc expose makes, Services and Routes. How traffic arrives, router, Route, Service and pod. Deployment to Service, ports and selectors. HTTPS and timeouts, what expose leaves out. Service to Route, a public hostname. Interview questions, what they really ask.](../images/openshift-oc-expose/1796027359948-720875801.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc expose Makes

> 💡 **In one line**
> 
> `oc expose` creates a networking object for something that already exists: point it at a Deployment or pod and it creates a **Service**, point it at a Service and it creates a **Route** with a public hostname.

Pods get new IP addresses every time they restart, so nothing should talk to them directly. A **Service** gives a group of pods one stable name and virtual IP inside the cluster. A **Route** is OpenShift's own object for letting traffic in from outside: it gives the Service a hostname that the cluster's router answers for.

`oc expose` builds both by reading what is already there. From a Deployment it copies the selector labels and the container port into a new Service. From a Service it copies the name and labels into a new Route. That is why it saves so much typing, and why it fails when the information it needs is missing.

> Service for inside the cluster, Route for outside. oc expose builds one from the other.

---

## 2. How a Request Reaches Your Pod

![Path of an outside request from top to bottom. The student's browser calls the results-api hostname under apps.ocp4. Wildcard DNS points every name under apps to the router. The Ingress router, made of HAProxy pods, highlighted in yellow. The Route, also yellow, matches the host and picks a Service. The Service results-api selects pods labelled app=results-api. Finally, shown in black, the pods on port 8080 answer the request.](../images/openshift-oc-expose/1796027361039-381429181.png)

*A Route only works because the router and wildcard DNS are already in place on every OpenShift cluster.*

- **Wildcard DNS:** each cluster has an apps domain such as `*.apps.ocp4.example.in` that points to the router's load balancer.
- **Ingress router:** the default Ingress Controller runs HAProxy pods in the `openshift-ingress` namespace and watches every Route.
- **Route:** matches the incoming host name and path, then forwards to the pods behind the named Service.
- **Service:** selects pods by label. If no pod is ready, the router serves its *Application is not available* page.

This explains Tara's Friday. `172.30.84.19` is a ClusterIP from the internal Service network. It exists only inside the cluster, so a laptop on home Wi Fi will never reach it.

---

## 3. Step One: Deployment to Service

The outputs below are from an OpenShift 4.16 cluster; your names and IPs will differ.

```bash
oc expose deployment results-api --port=8080 --target-port=8080 -n results-prod
oc get service results-api -n results-prod
```

*`--port` is the port the Service listens on. `--target-port` is the container port the traffic goes to.*

```plaintext
service/results-api exposed
NAME          TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)    AGE
results-api   ClusterIP   172.30.84.19   <none>        8080/TCP   4s
```

The new Service uses the Deployment's selector, here `app=results-api`, so it picks up the same pods. Always confirm the Service actually found them:

```bash
oc get endpoints results-api -n results-prod
```

```plaintext
NAME          ENDPOINTS                                                  AGE
results-api   10.128.2.37:8080,10.129.0.52:8080,10.131.1.14:8080       12s
```

Three pod IPs mean three healthy pods behind the Service. An empty `ENDPOINTS` column means the selector or the readiness probe is wrong.

> **Note**
> 
> If the container does not declare a port and you leave out `--port`, the command stops with `error: couldn't find port via --port flag or introspection`. Either pass `--port` or add `ports` to the container in the Deployment.

---

## 4. Step Two: Service to Route

```bash
oc expose service results-api -n results-prod
oc get route results-api -n results-prod
```

*Creates a Route with the same name as the Service.*

```plaintext
route.route.openshift.io/results-api exposed
NAME          HOST/PORT                                           PATH   SERVICES      PORT   TERMINATION   WILDCARD
results-api   results-api-results-prod.apps.ocp4.example.in             results-api   8080                 None
```

With no `--hostname`, OpenShift builds the host as `ROUTE-NAME-PROJECT.APPS-DOMAIN`. You can test it straight away from any machine that resolves the apps domain:

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://results-api-results-prod.apps.ocp4.example.in/healthz
```

```plaintext
200
```

![Two steps of oc expose in two rows. First row: a Deployment with pods on port 8080 leads to a ClusterIP Service made by oc expose deployment, highlighted in yellow. Second row: the Service leads to a Route with a public host made by oc expose service, also yellow, which gives a reachable URL that is http by default, shown in black.](../images/openshift-oc-expose/1796027362070-823531633.png)

*Two commands take a running Deployment to a working URL.*

---

## 5. The Flags You Will Actually Use

| Flag | Works on | What it does |
|---|---|---|
| --port | Deployment, pod, Service | Service port, or for a Route the target port name or number |
| --target-port | Deployment, pod | Container port the Service forwards to |
| --name | Any | Name of the new Service or Route instead of the source name |
| --hostname | Service | Custom host such as results.example.in instead of the generated one |
| --path | Service | Only route requests under a path such as /api |
| --type | Deployment, pod | Service type such as ClusterIP (default) or NodePort |
| -l / --labels | Any | Labels for the new object |
| --dry-run=client -o yaml | Any | Prints the object instead of creating it |

```bash
oc expose service results-api --name=results-public --hostname=results.example.in --path=/api -n results-prod
```

*A custom hostname needs a DNS CNAME from `results.example.in` to the router's load balancer before it works from outside.*

If a Service has more than one port, pass `--port` on the Route too, for example `--port=8080` or a port name like `8080-tcp`. Otherwise traffic may go to a port that is not serving HTTP.

---

## 6. What oc expose Leaves Out: HTTPS and Timeouts

A Route from `oc expose service` is plain HTTP. That is fine for a quick test and wrong for almost anything real. Mobile apps, browsers and payment providers all expect HTTPS. Create a TLS Route with `oc create route` instead:

```bash
oc delete route results-api -n results-prod
oc create route edge results-api --service=results-api --port=8080 --insecure-policy=Redirect -n results-prod
```

***Edge** means TLS ends at the router, which uses the cluster's default wildcard certificate. `--insecure-policy=Redirect` sends any http request to https.*

```plaintext
route.route.openshift.io "results-api" deleted
route.route.openshift.io/results-api created
```

| Termination | Where TLS ends | Typical use |
|---|---|---|
| None (oc expose default) | No TLS at all | Quick tests and internal tools only |
| edge | At the router | Most web apps and APIs |
| passthrough | At the pod; router does not decrypt | Apps that must hold their own certificate |
| reencrypt | At the router, then new TLS to the pod | Encryption required all the way to the pod |

The router also gives up on a backend that takes longer than 30 seconds, the default server timeout, and returns a 504. Tara's 40 second PDFs hit exactly that. Raise it per Route with an annotation:

```bash
oc annotate route results-api haproxy.router.openshift.io/timeout=60s --overwrite -n results-prod
```

```plaintext
route.route.openshift.io/results-api annotated
```

> 💡 **Expose is a generator**
> 
> Treat `oc expose` as a fast way to generate a Service or Route, not as the final word. Once it works, save the result with `--dry-run=client -o yaml`, add TLS and annotations, and keep that file in Git so every environment gets the same Route.

---

## 7. Keeping the Route in Git

This is the Route Tara's team now keeps in the repository, trimmed from `oc get route results-api -o yaml`:

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: results-api
  namespace: results-prod
  labels:
    app: results-api
  annotations:
    haproxy.router.openshift.io/timeout: 60s
spec:
  to:
    kind: Service
    name: results-api
    weight: 100
  port:
    targetPort: 8080
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
  wildcardPolicy: None
```

*With `host` left out, OpenShift generates the same name pattern as `oc expose` did.*

Apply it with `oc apply -f route.yaml` like any other manifest. OpenShift also accepts standard Kubernetes Ingress objects and creates matching Routes from them, which helps when a Helm chart ships an Ingress, but for clusters you own the Route is the more direct and more featureful choice.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a Service of type ClusterIP is reachable only inside the cluster.
- Reality: a Route from oc expose service is plain HTTP until you add TLS.
- Reality: Routes are native on OpenShift; Ingress objects are converted into Routes.
- Reality: the router times out slow backends after 30 seconds unless you raise it.

**❌ Cons**

- Myth: once a Service exists, the app is on the internet.
- Myth: every Route is HTTPS by default.
- Myth: you must write an Ingress to get traffic into OpenShift.
- Myth: slow requests will simply wait as long as they need.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the ClusterIP from a laptop | Connection times out | Expose the Service as a Route |
| Exposing a Deployment with no ports | couldn't find port error | Pass --port or declare container ports |
| Leaving the Route on plain HTTP | Apps and browsers reject or warn | Use oc create route edge with Redirect |
| Wrong --target-port | Route returns 503 or connection refused | Match the port the app listens on |
| Custom --hostname without DNS | Name does not resolve outside | Add a CNAME to the router load balancer |
| Never checking endpoints | Route shows Application is not available | Run oc get endpoints after exposing |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does oc expose create? | A Service from a Deployment or pod, a Route from a Service |
| Route vs Service vs Ingress? | Service is internal, Route is OpenShift's external entry, Ingress is converted to Routes |
| How do you make an exposed Route HTTPS? | oc create route edge, passthrough or reencrypt, with an insecure policy |
| Your Route returns 503. Where do you look? | Endpoints, pod readiness, Service selector and target port |
| Requests over 30 seconds fail with 504. Why? | Router default timeout; raise it with the haproxy timeout annotation |

#### A weak answer and a strong one

> oc expose is used to expose an application so users can access it.

> oc expose builds networking objects from existing ones: on a Deployment it creates a ClusterIP Service using the Deployment's selector and port, and on a Service it creates a Route under the cluster's apps domain. That Route is plain HTTP, so for real traffic I create an edge Route with a Redirect policy and keep its YAML in Git. If it returns 503 I check oc get endpoints first. We once hit 504s on a 40 second report, which was the router's 30 second default, and fixed it with the timeout annotation.

The strong answer separates the two uses, names what expose leaves out and backs it with a real debugging story.

---

## 10. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 15 minutes.

1. Create an app: `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --port=8080`.
2. Run `oc expose deployment web --port=8080` and check `oc get endpoints web`.
3. Run `oc expose service web` and open the host from `oc get route web` in a browser.
4. Delete that Route and create an edge Route with `oc create route edge web --service=web --insecure-policy=Redirect`, then open the https URL.
5. Scale to zero with `oc scale deployment web --replicas=0`, reload, and read the router's error page.
6. Save the Route with `oc get route web -o yaml` and trim it to the fields shown in section 7.

---

## 11. Tara's Monday, Replayed Properly

With these commands, Tara's whole Friday evening takes about three minutes: `oc expose deployment`, a check of the endpoints, an edge Route with Redirect, and a 60 second timeout annotation. The Route YAML went into Git that weekend, so the staging and production clusters got identical settings.

On results day the team watched about 1.8 lakh students load score cards in the first two hours. The slow PDFs still took around 40 seconds at the peak, but they finished instead of failing, and later that month the team moved PDF building to a background job so the page could load in under a second.

---

## 12. Key Takeaways

- `oc expose deployment` creates a ClusterIP Service; `oc expose service` creates a Route with a public hostname.
- A ClusterIP works only inside the cluster; outside traffic arrives through the router and a Route.
- Check `oc get endpoints` after exposing to confirm the Service found ready pods.
- Routes from `oc expose` are plain HTTP; use `oc create route edge` with Redirect for real traffic.
- The router's default timeout is 30 seconds; raise it with the `haproxy.router.openshift.io/timeout` annotation.
- Next up is **oc logs**, which shows how to read what your pods print, follow them live and find the logs of a container that already crashed.
