# Routes

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-routes

Pranav was the only DevOps engineer at a direct to consumer fashion brand in Chennai. The shop ran on an OpenShift cluster on AWS, but old habits remained. Every new service needed a ticket to the network team for a DNS name and a load balancer, and each ticket took about two days. With the Diwali sale three weeks away, 11 services were waiting for a public URL.

The second worry was bigger. During the last sale, a new checkout version went live for everyone at once, had a bug in the UPI flow and failed payments for 18 minutes. Finance estimated about ₹6 lakh in lost orders. This time the CTO wanted the new checkout tested on a small slice of real shoppers first, without buying a new tool. Pranav solved both problems with one OpenShift object: the Route.

![Map of this topic. A black header node, Routes, points to six parts. What a Route is, a host to Service mapping. Weighted backends, canary without new tools. oc expose, a route in one command. Routes at work, Pranav's Diwali sale. The Route YAML, host, path, to and port. Interview questions, what they really ask.](../images/openshift-routes/1796025559650-108467709.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Route Is

> 💡 **In one line**
> 
> A Route is an OpenShift resource that gives a Service an external host name and optional path, so the cluster's HAProxy routers send matching HTTP, HTTPS or TLS traffic to that Service's pods.

You met cluster ingress in the previous topic: the Ingress Operator runs router pods, and wildcard DNS for the apps domain points at them. A **Route** is the instruction those routers follow. It lives in your namespace, in the API group `route.openshift.io/v1`, and says three things: which host (and path) to listen for, which Service to send it to, and how to handle TLS.

Routes existed in OpenShift before Kubernetes Ingress was stable, which is why OpenShift still has its own object. Today Ingress objects are converted into Routes, but writing a Route directly gives you features Ingress does not, such as weighted backends and the full set of TLS termination options.

---

## 2. How a Route Reaches the Routers

![Route flow in two rows. First row: you create a Route with a host and a Service. The router admits it if the host is not already claimed, highlighted in yellow. HAProxy config gets a new backend for the host, also yellow. Second row: the router reads the Service endpoints, a list of pod IPs, and the pods serve the request, shown in black.](../images/openshift-routes/1796025560475-45999512.png)

*Every router pod watches Routes and rebuilds its HAProxy configuration when one changes.*

- **Admission:** each router checks the Route before using it. If another Route already owns the same host and path, the newer one is rejected with `HostAlreadyClaimed`. The oldest Route wins.
- **Configuration:** the router writes a backend for the host and reloads HAProxy without dropping open connections.
- **Endpoints:** the router sends traffic to pod IPs from the Service's endpoints directly, not through the ClusterIP.

By default, Routes in different namespaces cannot share a host name. Within one namespace, two Routes can share a host if their paths differ, which is how one domain can serve `/` from one Service and `/checkout` from another.

---

## 3. The Quick Way: oc expose

Pranav's first win was cutting two day tickets down to one command. If the Service already exists, `oc expose` creates a Route for it. The outputs below are from an OpenShift 4.x cluster; your apps domain will differ.

```bash
oc project shop
oc expose service/storefront
oc get route storefront
```

*With no host given, OpenShift builds one from the route name, the namespace and the apps domain.*

```plaintext
route.route.openshift.io/storefront exposed
NAME         HOST/PORT                                         PATH   SERVICES     PORT   TERMINATION   WILDCARD
storefront   storefront-shop.apps.prod.styleloom.example.in           storefront   http                 None
```

The generated host follows the pattern `<route name>-<namespace>.<apps domain>`. Wildcard DNS already covers it, so the URL works within seconds. No ticket, no new load balancer.

#### Useful variations

```bash
oc expose service/storefront --hostname=storefront.apps.prod.styleloom.example.in
oc expose service/catalog --path=/api/catalog --name=catalog-api --hostname=storefront.apps.prod.styleloom.example.in
oc create route edge storefront-secure --service=storefront --insecure-policy=Redirect
```

*Pick your own host, serve a Service under a path, or create a TLS route that terminates HTTPS at the router.*

#### Is the Route admitted?

```bash
oc get route storefront -o jsonpath='{.status.ingress[0].conditions[0].type}={.status.ingress[0].conditions[0].status}{"\n"}'
```

```plaintext
Admitted=True
```

#### One host, several paths

Pranav wanted the shop domain to serve the storefront at `/` and the catalog API at `/api/catalog`, without a second domain. Two Routes in the same namespace can share a host when their paths differ, and the router always picks the longest matching path.

```bash
oc get route -n shop -o custom-columns=NAME:.metadata.name,HOST:.spec.host,PATH:.spec.path,SERVICE:.spec.to.name
```

```plaintext
NAME          HOST                                        PATH           SERVICE
catalog-api   storefront.apps.prod.styleloom.example.in   /api/catalog   catalog
storefront    storefront.apps.prod.styleloom.example.in   /              storefront
```

A request for `/api/catalog/items` goes to the catalog Service, and everything else goes to the storefront. The path is not stripped, so the catalog app must expect requests that start with `/api/catalog`.

If a Route is not admitted, `oc describe route` shows the reason, and `oc get route` prints it in the HOST/PORT column, such as `HostAlreadyClaimed`.

---

## 4. The Route YAML, Field by Field

For anything you keep in Git, write the Route as YAML. This is the storefront Route Pranav committed to the shop repository.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: storefront
  namespace: shop
  labels:
    app: storefront
spec:
  host: storefront.apps.prod.styleloom.example.in
  path: /
  to:
    kind: Service
    name: storefront
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
  wildcardPolicy: None
```

*A Route for the storefront with HTTPS at the router and HTTP redirected to HTTPS.*

| Field | What it does | Notes |
|---|---|---|
| `spec.host` | Host name the router matches | Generated if empty; must resolve to the routers |
| `spec.path` | Path prefix to match | Not allowed with passthrough TLS |
| `spec.to` | The main Service and its weight | Kind is always Service |
| `spec.alternateBackends` | Extra Services with weights | Up to three, for canary or blue green |
| `spec.port.targetPort` | Which Service port to use | Port name is safer than a number |
| `spec.tls` | TLS termination and certificates | edge, passthrough or reencrypt |
| `spec.wildcardPolicy` | None or Subdomain | Subdomain only if the router allows wildcards |

Two details trip people up. First, `targetPort` refers to the Service's port name or target port, so if the Service calls its port `http`, use `http`. Second, an edge Route with no certificate uses the router's default wildcard certificate, which only matches hosts under the apps domain. For a custom domain like `www.styleloom.example.in` you must supply a matching certificate, a topic covered properly in TLS routes.

```bash
oc apply -f storefront-route.yaml
curl -sI http://storefront.apps.prod.styleloom.example.in/ | head -2
```

```plaintext
HTTP/1.1 302 Found
location: https://storefront.apps.prod.styleloom.example.in/
```

The 302 is the `Redirect` policy at work: plain HTTP is sent to HTTPS by the router before the request ever reaches a pod.

---

## 5. Weighted Backends: A Canary With No New Tools

This was the feature that solved Pranav's second problem. A Route can send traffic to up to four Services, one in `to` and up to three in `alternateBackends`, each with a weight from 0 to 256. The share each Service gets is its weight divided by the total.

![Canary flow from top to bottom. A shopper request for /checkout reaches the Route checkout, highlighted in yellow, with weights 90 and 10. It splits into two Services: checkout-v1, a white box receiving 90 percent of sessions, and checkout-v2, a black box receiving 10 percent of sessions.](../images/openshift-routes/1796025561234-461871910.png)

*Weights are relative. 90 and 10 give the same split as 9 and 1.*

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: checkout
  namespace: shop
spec:
  host: storefront.apps.prod.styleloom.example.in
  path: /checkout
  to:
    kind: Service
    name: checkout-v1
    weight: 90
  alternateBackends:
    - kind: Service
      name: checkout-v2
      weight: 10
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*The checkout path on the shop domain, split 90 to 10 between the old and new versions.*

You can change weights without editing YAML. This is how Pranav moved traffic during the sale:

```bash
oc set route-backends checkout checkout-v1=90 checkout-v2=10
oc set route-backends checkout
```

```plaintext
route.route.openshift.io/checkout backends updated
NAME             KIND     TO           WEIGHT
routes/checkout  Service  checkout-v1  90 (90%)
routes/checkout  Service  checkout-v2  10 (10%)
```

> **Note**
> 
> The router sets a sticky session cookie by default, so a returning browser keeps reaching the same pod and therefore the same version. The split happens per new session rather than per request, which is usually what you want for a checkout flow.

#### Pranav's sale, done properly

1. **Self service URLs:** all 11 services got Routes from `oc expose` on day one, then the YAML went into Git.
2. **Deploy side by side:** `checkout-v2` ran as its own Deployment and Service with the same port name `http`.
3. **Start small:** weights 99 and 1 for two hours, watching payment success rate on the dashboard.
4. **Grow in steps:** 90 and 10, then 50 and 50, each held for an hour with no rise in failed UPI payments.
5. **Finish:** `oc set route-backends checkout checkout-v2=100`, and two days later the old Service was removed.
6. **Keep the escape hatch:** the rollback command, `checkout-v1=100 checkout-v2=0`, was pinned in the on call channel.

> 💡 **What changed**
> 
> Pranav did not buy a service mesh or a new load balancer. The same Route that gave the shop its URL also controlled who saw the new checkout. A bad release would have hit 1 percent of sessions for minutes, not every shopper for 18 minutes.

---

## 6. Route Compared With Other Ways In

|  | Route | Service type LoadBalancer | Service type NodePort |
|---|---|---|---|
| Layer | HTTP and TLS (layer 7, plus TLS passthrough) | TCP or UDP (layer 4) | TCP or UDP (layer 4) |
| Cost | Shares the existing routers | One cloud load balancer per Service | No extra cost |
| Host and path routing | Yes | No | No |
| Weighted traffic | Yes, alternate backends | No | No |
| Non HTTP protocols | Only TLS with SNI through passthrough | Yes, databases, MQTT, gRPC over TCP | Yes |
| Typical use | Web apps and APIs | Raw TCP services needing a stable IP | Labs and special network setups |

---

## 7. Common Myths

**✅ Pros**

- Reality: a Route uses routers that already exist, so it costs nothing extra.
- Reality: Routes can split traffic across up to four Services by weight.
- Reality: Routes support edge, passthrough and reencrypt TLS.
- Reality: the oldest Route for a host wins; newer ones are not admitted.

**❌ Cons**

- Myth: every exposed app needs its own cloud load balancer.
- Myth: canary releases need a service mesh.
- Myth: Routes only handle plain HTTP.
- Myth: the most recent Route for a host takes over automatically.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrong `targetPort` | Router returns 503 because no backend port matches | Use the Service's port name |
| Custom domain on edge with no cert | Browsers warn about a certificate mismatch | Supply a certificate for that host |
| Same host in two namespaces | Second Route shows HostAlreadyClaimed | Use one namespace per host or different hosts |
| Canary Services with different port names | One backend gets no traffic | Give both Services the same port name |
| Creating Routes only by hand | Clusters drift and rebuilds lose URLs | Keep Route YAML in Git with the app |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an OpenShift Route? | Maps host and path to a Service, read by HAProxy routers, lives in route.openshift.io/v1 |
| Route versus Ingress? | Ingress is converted into Routes; Routes add weights and full TLS options |
| How is the default host built? | route name, namespace and the apps domain |
| How do you do a canary with Routes? | alternateBackends with weights, oc set route-backends, watch metrics |
| A Route shows HostAlreadyClaimed. Why? | An older Route owns the host, often in another namespace |

#### A weak answer and a strong one

> A Route is how you expose an app in OpenShift, you run oc expose.

> A Route maps a host and optional path to a Service. The HAProxy routers admit it, add a backend and send traffic straight to the pod endpoints. oc expose is the quick way, but I keep the YAML in Git with the host, targetPort by name and TLS policy. For releases I use alternateBackends: last Diwali I moved a new checkout from 1 to 100 percent with oc set route-backends while watching payment success.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift. It takes about 25 minutes.

- **Two versions:** `oc new-app --name v1 --image=quay.io/openshift/origin-hello-openshift`, then the same with `--name v2` and `-e RESPONSE="Hello from v2"`.
- **Expose:** `oc expose service/v1 --name=hello` and open the host from `oc get route hello`.
- **Split:** `oc set route-backends hello v1=50 v2=50`, then run `curl` ten times. Without cookies, curl should show both responses.
- **Read the YAML:** `oc get route hello -o yaml` and find `to`, `alternateBackends` and `status.ingress`.

---

## 11. Key Takeaways

- A Route maps a host and optional path to a Service, and the HAProxy routers act on it.
- `oc expose` creates one in seconds with a host built from route name, namespace and apps domain.
- Keep Route YAML in Git and set `targetPort` by the Service port name.
- Weighted backends give you canary and blue green releases with no extra tools.
- The oldest Route for a host wins; newer clashes show HostAlreadyClaimed.
- Next up is **Route types**, which compares plain, edge, passthrough, reencrypt, path based and wildcard Routes and when to use each.
