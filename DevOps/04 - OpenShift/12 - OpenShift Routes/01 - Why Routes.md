# Why Routes

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-why-routes

Sia joined an edtech startup in Hyderabad as its first DevOps engineer. The company ran a self managed OpenShift cluster on AWS for its live class platform: a student app, a teacher dashboard, a payments callback, video signalling and ten smaller services. Before Sia arrived, a contractor had exposed every one of those 14 services with a Service of `type: LoadBalancer`, because that is what the Kubernetes tutorials showed.

The first AWS bill Sia reviewed had 14 separate load balancers on it, roughly ₹26,000 a month before any data charges. Each one had its own long AWS hostname, so someone had created 14 DNS records by hand. Each app also loaded its own TLS certificate, and two had expired on the same weekend, taking the teacher dashboard down for 3 hours during exam week. Sia knew OpenShift had a built in answer to all of this. It is called a Route, and this lesson explains why it exists.

![Map of this topic. A black header node reads Why Routes and points to six parts. The exposure problem, getting traffic into pods. Options compared, NodePort, LoadBalancer and Ingress. Your first Route with oc expose and YAML. Beyond Ingress, covering TLS modes, weights and hostname ownership. Sia's migration from 14 load balancers to one. And interview questions, what they really ask.](../images/openshift-why-routes/1796025535869-375157658.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Route Is

> 💡 **In one line**
> 
> A Route is an OpenShift object that gives a Service a public hostname, so traffic from outside the cluster reaches it through the shared router, with optional TLS, path matching and traffic splitting.

Inside the cluster, pods talk to each other through Services with private IPs from the service network. Those IPs mean nothing to a student's phone on Jio 4G. Something has to sit at the edge of the cluster, accept HTTP and HTTPS requests for many hostnames, and forward each one to the right Service. In OpenShift that something is the **router**, a set of HAProxy pods managed by the Ingress Operator, and a Route is how you tell the router about your app.

Routes belong to the API group `route.openshift.io/v1`. They are namespaced, so each team creates and owns the Routes for its own apps without needing cluster admin rights.

> One router, one load balancer, one wildcard DNS record, and as many apps as you like behind it.

---

## 2. The Problem Routes Solve

There are several ways to let outside traffic in. Each one works, but they cost and scale very differently.

| Option | How traffic gets in | Good for | Pain point |
|---|---|---|---|
| ClusterIP Service | It does not, it is internal only | Pod to pod calls | No outside access |
| NodePort Service | Any node IP on a port from 30000 to 32767 | Labs and quick tests | Odd ports, node IPs change, no TLS help |
| LoadBalancer Service | A cloud load balancer per Service | Non HTTP traffic such as raw TCP | One paid load balancer per app |
| Kubernetes Ingress | A shared controller reads Ingress rules | Portable manifests | TLS options and extras depend on annotations |
| OpenShift Route | The shared router reads Route objects | HTTP, HTTPS, WebSockets and TLS passthrough | OpenShift specific API |

Sia's 14 load balancers were the third row, used for apps that only ever spoke HTTP and HTTPS. A shared router is the natural fit for that traffic.

---

## 3. How a Route Gets Traffic In

When OpenShift is installed, it creates a default router and a wildcard DNS record for the apps domain, something like `*.apps.prod.learnhub.in`. On a cloud platform the router sits behind a single cloud load balancer.

![Path of an outside request. First row: a user browser requests https://learn.learnhub.in, wildcard DNS for *.apps points to one load balancer, and the cloud load balancer serves the whole cluster. Second row: router pods, highlighted in yellow, run HAProxy and read every Route, then forward the request to the app pods, shown in black, chosen by host and path.](../images/openshift-why-routes/1796025536638-449525392.png)

*Every app shares the same entry point. The router decides where each request goes by looking at the hostname.*

- **Wildcard DNS:** any name under the apps domain resolves to the router, so new apps need no new DNS records.
- **Router pods:** HAProxy pods in `openshift-ingress`, usually two or more replicas, that watch Route objects through the API.
- **Host based routing:** the router reads the HTTP `Host` header, or the TLS SNI name, and picks the matching Route.
- **App pods:** the router forwards straight to the ready pods behind the Service named in the Route.

---

## 4. Your First Route

The quickest way to create a Route is `oc expose`. The outputs below are from an OpenShift 4.16 cluster; your names and domain will differ.

```bash
oc expose service/frontend -n learnhub
oc get route frontend -n learnhub
```

*With no hostname given, OpenShift builds one from the Route name, the project and the apps domain.*

```plaintext
route.route.openshift.io/frontend exposed
NAME       HOST/PORT                                  PATH   SERVICES   PORT       TERMINATION   WILDCARD
frontend   frontend-learnhub.apps.prod.learnhub.in           frontend   8080-tcp                 None
```

That Route serves plain HTTP. For real users you want HTTPS with your own hostname. Here is the same Route written as YAML, which is what you keep in Git.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: frontend
  namespace: learnhub
spec:
  host: learn.learnhub.in
  to:
    kind: Service
    name: frontend
    weight: 100
  port:
    targetPort: 8080-tcp
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
  wildcardPolicy: None
```

*An edge Route: the router handles TLS and sends plain HTTP to the pods inside the cluster.*

- **spec.host:** the public hostname. If you leave it out, OpenShift generates one under the apps domain.
- **spec.to:** the Service that receives traffic, with a weight used when traffic is split.
- **spec.port.targetPort:** the named or numbered Service port to use.
- **tls.termination:** where TLS ends: `edge`, `passthrough` or `reencrypt`.
- **insecureEdgeTerminationPolicy:** `Redirect` sends plain HTTP users to HTTPS automatically.

```bash
oc apply -f frontend-route.yaml
curl -sI https://learn.learnhub.in | head -1
```

```plaintext
route.route.openshift.io/frontend configured
HTTP/1.1 200 OK
```

> **Note**
> 
> For a custom hostname like `learn.learnhub.in`, you still need a DNS CNAME pointing it at the router's load balancer or at a name under the apps domain. The wildcard record only covers names under the apps domain.

---

## 5. What Routes Give You Beyond Ingress

Routes arrived with OpenShift 3 in 2015, before the Kubernetes Ingress API was stable. They still carry features that plain Ingress needs controller specific annotations for.

| Feature | With a Route | Why it matters |
|---|---|---|
| Three TLS modes | `edge`, `passthrough`, `reencrypt` as first class fields | Choose where encryption ends without annotations |
| Traffic splitting | `alternateBackends` with weights | Canary and blue green releases with one object |
| Hostname ownership | First namespace to claim a host keeps it by default | Another team cannot hijack your hostname |
| Generated hostnames | Name, project and apps domain | Every app gets a working URL instantly |
| Wildcard Routes | `wildcardPolicy: Subdomain` when the admin allows it | One Route for many tenant subdomains |

Here is a canary release that sends 10% of students to a new version of the frontend.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: frontend
  namespace: learnhub
spec:
  host: learn.learnhub.in
  to:
    kind: Service
    name: frontend
    weight: 90
  alternateBackends:
    - kind: Service
      name: frontend-v2
      weight: 10
  port:
    targetPort: 8080-tcp
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*Weights are relative. Changing 90 and 10 to 0 and 100 completes the switch without touching DNS.*

OpenShift also accepts standard Kubernetes Ingress objects and creates matching Routes from them, so Helm charts written for plain Kubernetes still work. Recent releases support the Kubernetes Gateway API too, but Routes remain the everyday way most OpenShift teams expose apps.

> 💡 **The real reason Routes exist**
> 
> Routes are not just another way to open a port. They move hostnames, TLS and traffic splitting out of each app and into one shared, managed layer that the platform team runs and every app team can use safely.

---

## 6. Sia's Migration, Replayed Properly

![Before and after. First row: before, 14 LoadBalancer Services in grey, leading to 14 cloud load balancers costing about 26,000 rupees a month, leading to 14 DNS records with certificates inside each app. An arrow labelled moved to Routes leads to the second row: after, 14 Routes and one router, highlighted in yellow, leading to one wildcard record with TLS at the router, shown in black.](../images/openshift-why-routes/1796025537328-623622602.png)

*Same apps, same users. The difference is one shared entry point instead of fourteen.*

1. **List what is exposed:** `oc get svc -A | grep LoadBalancer` shows all 14 Services.
2. **Separate HTTP from the rest:** 13 speak HTTP or HTTPS. The video signalling service needs raw TCP and UDP, so it keeps its load balancer.
3. **Create Routes:** one edge Route per app with `insecureEdgeTerminationPolicy: Redirect`, stored in Git.
4. **Move TLS to the router:** one wildcard certificate on the default router, so apps stop loading their own certs.
5. **Point DNS:** custom hostnames become CNAMEs to the apps domain, tested with `curl -sI` before the switch.
6. **Switch Services back:** change each Service to `ClusterIP`, which deletes its cloud load balancer.

The next AWS bill showed 2 load balancers instead of 14, saving a little over ₹22,000 a month. More importantly, certificate renewals now happened in one place, and nobody lost a weekend to an expired cert again.

---

## 7. Common Myths

**✅ Pros**

- Reality: Routes and Ingress both work on OpenShift, and Ingress objects are turned into Routes for you.
- Reality: Routes handle HTTP, HTTPS, WebSockets and TLS passthrough; raw TCP and UDP still need a LoadBalancer or NodePort.
- Reality: one shared router can serve hundreds of apps, and admins can add more router replicas or shards.
- Reality: app teams create Routes in their own namespaces without cluster admin rights.

**❌ Cons**

- Myth: you must rewrite all Kubernetes Ingress manifests before moving to OpenShift.
- Myth: a Route can expose any protocol, including database ports.
- Myth: a shared router becomes a bottleneck as soon as you have many apps.
- Myth: only cluster admins can create Routes.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A LoadBalancer Service for every web app | Cloud bill grows with every new app | Use Routes for HTTP and HTTPS traffic |
| Exposing a plain HTTP Route to users | Logins and tokens travel unencrypted | Use an edge Route with Redirect at minimum |
| Forgetting DNS for a custom host | The Route is admitted but nobody can reach it | Add a CNAME to the apps domain |
| Trying to route a database through a Route | Non HTTP protocols fail without TLS SNI | Keep databases internal, or use a LoadBalancer |
| Claiming a hostname another namespace owns | The Route is rejected as already claimed | Agree host ownership per team |

---

## 9. Interview Questions on This Topic

Routes come up in nearly every OpenShift interview because they are one of the clearest differences from plain Kubernetes.

| Question | What a strong answer includes |
|---|---|
| Why does OpenShift have Routes? | Shared HAProxy router, wildcard DNS, hostnames, TLS and splitting without a load balancer per app |
| Route vs Ingress? | Routes predate stable Ingress, have native TLS modes and weights; Ingress objects are converted to Routes |
| Route vs LoadBalancer Service? | Route shares one entry point for HTTP; LoadBalancer gives each Service its own, needed for raw TCP or UDP |
| What TLS termination types exist? | Edge, passthrough and reencrypt, and where encryption ends in each |
| How would you do a canary with a Route? | alternateBackends with weights, then shift the weights |

#### A weak answer and a strong one

> Routes are the OpenShift version of Ingress, they are used to expose services.

> A Route gives a Service a public hostname through the shared HAProxy router, which sits behind one load balancer and a wildcard DNS record. That means no load balancer per app, TLS handled in one place with edge, passthrough or reencrypt, and canary releases with weighted backends. I moved 13 web apps from LoadBalancer Services to Routes and cut 12 cloud load balancers.

The strong answer explains the mechanism, names concrete features and closes with a measurable result.

---

## 10. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 15 minutes.

- **Deploy an app:** `oc new-app --name=hello registry.access.redhat.com/ubi9/httpd-24`.
- **Expose it:** `oc expose service/hello`, then `oc get route hello` and open the URL in a browser.
- **Add TLS:** `oc delete route hello`, then `oc create route edge hello --service=hello --insecure-policy=Redirect`, and check that http redirects to https.
- **Look closer:** run `oc get route hello -o yaml` and find the `status.ingress` section that shows which router admitted it.

---

## 11. Key Takeaways

- A Route gives a Service a public hostname through OpenShift's shared HAProxy router.
- One router, one load balancer and one wildcard DNS record can serve every web app in the cluster.
- Routes have native TLS modes, weighted backends and hostname ownership.
- Use LoadBalancer Services only for traffic a Route cannot carry, such as raw TCP or UDP.
- Ingress objects still work on OpenShift and are converted into Routes.
- Next up is **Route architecture**, which opens up the Ingress Operator, the IngressController and the router pods to show exactly how a Route becomes live traffic.
