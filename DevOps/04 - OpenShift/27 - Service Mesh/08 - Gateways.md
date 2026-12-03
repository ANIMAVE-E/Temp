# Gateways

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-gateways

Vanya ran the platform team at a travel booking company in Gurugram. The hotel search service lived on OpenShift with Service Mesh, and the team had just built search v2 with a new pricing engine. The plan was careful: a VirtualService would send only 5% of traffic to v2 while the team watched error rates. Vanya applied the rule on a Tuesday evening and went home feeling good about it.

By Wednesday morning, the support inbox had 600 complaints about fares that changed at the payment page. Nearly half of all hotel searches had gone to v2, not 5%. Over 14 hours, about 40,000 users had seen the buggy prices. The cause was the way traffic entered the cluster. An OpenShift Route pointed straight at the search Service, so the router sent requests to whichever pods the Service selected, v1 and v2 alike. The router is not part of the mesh, so the VirtualService weights never applied to outside traffic. The mesh only controls what passes through an Envoy that reads its rules, and the front door had no such Envoy. The fix was a **gateway**.

![Map of this topic. A black header node reads Gateways and points to six parts in a dashed box. What a gateway is, Envoy at the edge. Deploying the gateway, gateway injection. Gateway and routes, the door then the paths. Exposing it, passthrough Route. Gateway API, the HTTPRoute option. And interview questions, what they really ask.](../images/openshift-gateways/1796031594083-510516450.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Gateway Is

> 💡 **In one line**
> 
> A gateway is a standalone Envoy proxy running at the edge of the service mesh, plus the configuration that tells it which ports, host names and TLS certificates to accept, so traffic entering or leaving the mesh gets the same routing, security and telemetry as traffic between services.

Inside the mesh, every pod has a sidecar Envoy. A gateway is an Envoy without an application next to it. An **ingress gateway** receives traffic from outside, and an **egress gateway** sends traffic from the mesh to the outside world through one controlled exit.

Istio splits gateway configuration into two jobs. The `Gateway` resource describes the door: port, protocol, host names and TLS. A `VirtualService` bound to that Gateway describes what happens after the door: paths, weights, retries and subsets. This split lets a platform team own the door while app teams own their routes.

> A Route gets traffic into the cluster. A gateway gets traffic into the mesh.

---

## 2. Why a Plain Route Was Not Enough

![Ingress path in two rows. Top row: a user browser opens hotel search, the OpenShift router passes the connection through a passthrough Route without decrypting it, and the ingress gateway Envoy ends TLS, highlighted in yellow. Bottom row: the VirtualService rules send 95% to v1 and 5% to v2, highlighted in yellow, and finally the request reaches the search pods through their sidecars, shown in black.](../images/openshift-gateways/1796031595968-833976496.png)

*The router still brings traffic into the cluster, but the gateway is what applies mesh rules to it.*

|  | Route straight to the app Service | Route to an ingress gateway |
|---|---|---|
| Who picks the pod | The router, using Service endpoints | Gateway Envoy, using VirtualService rules |
| Canary weights and header routing | Ignored for outside traffic | Applied to every request |
| Retries and timeouts from the mesh | Not applied at the edge | Applied at the edge |
| Works with STRICT mTLS | Router is not in the mesh, so it breaks | Gateway has a mesh identity, so it works |
| Where TLS certificates live | One per Route | In secrets next to the gateway |

In OpenShift Service Mesh 2, an optional feature could create Routes for gateways automatically. OpenShift Service Mesh 3, the current version built on the upstream Sail Operator, does not do that. You deploy the gateway yourself and create the Route or load balancer that points at it.

---

## 3. Deploying an Ingress Gateway

In OpenShift Service Mesh 3 the recommended way to run an Istio style gateway is **gateway injection**. You write a normal Deployment whose container image is the word `auto`, and the injection webhook fills in the real Envoy image and settings, exactly as it does for sidecars. First create a namespace and enable injection on it. The label below works when your `Istio` resource is named `default`; with a revision based setup you use `istio.io/rev` instead.

```bash
oc create namespace istio-ingress
oc label namespace istio-ingress istio-injection=enabled
```

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: istio-ingressgateway
  namespace: istio-ingress
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: istio-ingressgateway
  namespace: istio-ingress
spec:
  replicas: 2
  selector:
    matchLabels:
      istio: ingressgateway
  template:
    metadata:
      annotations:
        inject.istio.io/templates: gateway
      labels:
        istio: ingressgateway
        sidecar.istio.io/inject: "true"
    spec:
      serviceAccountName: istio-ingressgateway
      containers:
        - name: istio-proxy
          image: auto
---
apiVersion: v1
kind: Service
metadata:
  name: istio-ingressgateway
  namespace: istio-ingress
spec:
  type: ClusterIP
  selector:
    istio: ingressgateway
  ports:
    - name: http2
      port: 80
      targetPort: 8080
    - name: https
      port: 443
      targetPort: 8443
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: istio-ingressgateway-sds
  namespace: istio-ingress
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    verbs: ["get", "watch", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: istio-ingressgateway-sds
  namespace: istio-ingress
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: istio-ingressgateway-sds
subjects:
  - kind: ServiceAccount
    name: istio-ingressgateway
    namespace: istio-ingress
```

*`image: auto` plus the `gateway` injection template turns this Deployment into an Envoy gateway. The Role lets it read TLS secrets in its own namespace.*

- **Labels:** `istio: ingressgateway` is what Gateway resources select later. Keep it consistent.
- **Ports 8080 and 8443:** the gateway runs as a non root user under OpenShift's restricted security context, so it listens on high ports. The Service maps 80 and 443 to them.
- **Two replicas:** a gateway is the front door. Never run one copy in production; add a PodDisruptionBudget and an HPA as traffic grows.

```bash
oc apply -f ingress-gateway.yaml
oc get pods -n istio-ingress
```

```plaintext
NAME                                    READY   STATUS    RESTARTS   AGE
istio-ingressgateway-7d9f8c6b5d-qx2lp   1/1     Running   0          48s
istio-ingressgateway-7d9f8c6b5d-wm8tr   1/1     Running   0          48s
```

The output is from an OpenShift 4.18 lab cluster; names will differ. Note **1/1**: a gateway pod has only the Envoy container, unlike an app pod with a sidecar, which shows 2/2.

---

## 4. The Gateway Resource: Opening the Door

Now tell the gateway pods what to listen for. The TLS certificate goes in a secret in the *gateway's* namespace, not the app's.

```bash
oc create secret tls search-tls -n istio-ingress \
  --cert=search.travel.example.com.crt \
  --key=search.travel.example.com.key
```

```yaml
apiVersion: networking.istio.io/v1
kind: Gateway
metadata:
  name: travel-gateway
  namespace: istio-ingress
spec:
  selector:
    istio: ingressgateway
  servers:
    - port:
        number: 443
        name: https
        protocol: HTTPS
      hosts:
        - search.travel.example.com
      tls:
        mode: SIMPLE
        credentialName: search-tls
    - port:
        number: 80
        name: http
        protocol: HTTP
      hosts:
        - search.travel.example.com
      tls:
        httpsRedirect: true
```

*One HTTPS server ending TLS with the `search-tls` secret, and one HTTP server that redirects everything to HTTPS.*

| Gateway tls.mode | What the gateway does | Use it for |
|---|---|---|
| SIMPLE | Ends normal TLS with your certificate | Public websites and APIs |
| MUTUAL | Ends TLS and requires a client certificate | Partner APIs, B2B integrations |
| PASSTHROUGH | Routes by SNI without decrypting | Apps that must end TLS themselves |
| ISTIO_MUTUAL | mTLS with mesh certificates | Traffic from another mesh or cluster |

---

## 5. Binding a VirtualService to the Gateway

A Gateway alone sends nothing anywhere; a request to it returns 404 until a VirtualService claims the host. Vanya's team wrote this one in the app's own namespace.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: search-edge
  namespace: search
spec:
  hosts:
    - search.travel.example.com
  gateways:
    - istio-ingress/travel-gateway
  http:
    - route:
        - destination:
            host: search.search.svc.cluster.local
            subset: v1
            port:
              number: 8080
          weight: 95
        - destination:
            host: search.search.svc.cluster.local
            subset: v2
            port:
              number: 8080
          weight: 5
      retries:
        attempts: 2
        perTryTimeout: 2s
        retryOn: 5xx,reset,connect-failure
```

*The `gateways` field binds this VirtualService to the edge. Subsets v1 and v2 come from the DestinationRule you wrote in the last topic.*

The `gateways` field is the part people miss. When it is absent, a VirtualService applies only to sidecars inside the mesh, which is the reserved name `mesh`. When you list a gateway, it applies only there. If you want the same rules for both, list both: `istio-ingress/travel-gateway` and `mesh`.

![How configuration reaches the gateway, in two rows. Top row: the Gateway resource with port 443, host and TLS, and the VirtualService with its gateways field and routes, both highlighted in yellow, feed into istiod, which merges them into Envoy configuration. Bottom row: the gateway Envoy gets a listener on port 8443, and requests reach the right subset, shown in black.](../images/openshift-gateways/1796031597541-900311075.png)

*Two resources, owned by different teams, become one Envoy configuration.*

---

## 6. Exposing the Gateway on OpenShift

The gateway Service is ClusterIP, so the outside world still needs a way in. On OpenShift the usual choice is a **passthrough Route**: the router reads only the SNI host name and forwards the encrypted bytes, so TLS ends at the gateway where mesh rules apply. On a cloud cluster you can instead make the gateway Service a LoadBalancer.

```bash
oc create route passthrough search \
  --service=istio-ingressgateway --port=https \
  --hostname=search.travel.example.com -n istio-ingress
oc get route search -n istio-ingress
curl -sI https://search.travel.example.com/ | head -3
```

```plaintext
route.route.openshift.io/search created
NAME     HOST/PORT                   PATH   SERVICES               PORT    TERMINATION   WILDCARD
search   search.travel.example.com          istio-ingressgateway   https   passthrough   None
HTTP/2 200
content-type: text/html; charset=utf-8
server: istio-envoy
```

The `server: istio-envoy` header proves the request went through the gateway. To see what the gateway is actually listening on, ask it directly.

```bash
istioctl proxy-config listener deploy/istio-ingressgateway -n istio-ingress
```

```plaintext
ADDRESSES PORT  MATCH                              DESTINATION
0.0.0.0   8080  ALL                                Route: http.8080
0.0.0.0   8443  SNI: search.travel.example.com     Route: https.443.https.travel-gateway.istio-ingress
0.0.0.0   15021 ALL                                Inline Route: /healthz/ready*
0.0.0.0   15090 ALL                                Inline Route: /stats/prometheus*
```

> **Note**
> 
> Port 15021 is the gateway's health check and 15090 serves Prometheus metrics. If 8443 is missing from this list, the Gateway selector or the secret is wrong.

---

## 7. The Kubernetes Gateway API Option

OpenShift Service Mesh 3 also supports the Kubernetes **Gateway API**, the newer standard that Istio recommends for new setups. With it you do not write the Deployment yourself: you create a `Gateway` with `gatewayClassName: istio` and Istio deploys the Envoy pods and Service for you. Recent OpenShift releases ship the Gateway API CRDs; check with `oc get crd gateways.gateway.networking.k8s.io`.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: search-gw
  namespace: istio-ingress
spec:
  gatewayClassName: istio
  listeners:
    - name: https
      hostname: search.travel.example.com
      port: 443
      protocol: HTTPS
      tls:
        mode: Terminate
        certificateRefs:
          - name: search-tls
      allowedRoutes:
        namespaces:
          from: All
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: search
  namespace: search
spec:
  parentRefs:
    - name: search-gw
      namespace: istio-ingress
  hostnames:
    - search.travel.example.com
  rules:
    - backendRefs:
        - name: search-v1
          port: 8080
          weight: 95
        - name: search-v2
          port: 8080
          weight: 5
```

The ideas map one to one: Gateway listeners replace Gateway servers, and HTTPRoute replaces the VirtualService. One real difference: HTTPRoute weights point at Services, so you create a Service per version such as `search-v1` and `search-v2` instead of using subsets.

---

## 8. Common Myths and Mistakes

**✅ Pros**

- Reality: mesh rules apply only where an Envoy reads them, so outside traffic needs a gateway.
- Reality: the Gateway opens ports; a bound VirtualService or HTTPRoute does the routing.
- Reality: a passthrough Route keeps the OpenShift router and still ends TLS at the gateway.
- Reality: an egress gateway gives one audited exit for calls to outside APIs.

**❌ Cons**

- Myth: a VirtualService controls all traffic to a service, wherever it comes from.
- Myth: creating a Gateway resource is enough to receive traffic.
- Myth: using a gateway means you must stop using OpenShift Routes.
- Myth: gateways are only for incoming traffic.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| TLS secret created in the app namespace | Gateway cannot load the certificate, TLS fails | Create it in the gateway's namespace |
| Gateway selector does not match gateway pod labels | No listener appears, requests fail | Match istio: ingressgateway exactly |
| VirtualService without the gateways field | Rules apply only inside the mesh; edge returns 404 | List namespace/gateway-name, plus mesh if needed |
| Edge Route in front of a TLS gateway | Router decrypts, gateway gets the wrong protocol | Use a passthrough Route |
| Route straight to an app in a STRICT mTLS mesh | Router sends plain text and the sidecar rejects it | Send outside traffic through the gateway |
| One gateway replica | A node drain takes the whole site down | Two or more replicas and a PodDisruptionBudget |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Gateway vs VirtualService? | Gateway sets ports, hosts and TLS on edge Envoys; VirtualService bound to it sets routes |
| Why can canary weights fail for outside users? | Traffic that skips the gateway never passes an Envoy reading the VirtualService |
| How do you expose an Istio gateway on OpenShift? | Passthrough Route or LoadBalancer Service; OSSM 3 does not create Routes for you |
| What is an egress gateway for? | One controlled exit for outside calls, for policy, audit and fixed source IPs |
| Istio Gateway vs Kubernetes Gateway API? | Same idea; Gateway API is the standard, auto deploys pods, HTTPRoute weights target Services |

#### A weak answer and a strong one

> A gateway is how traffic comes into Istio, like an ingress controller.

> A gateway is a standalone Envoy at the mesh edge. The Gateway resource opens port 443 for a host with a TLS secret, and a VirtualService bound through its gateways field does the routing. On OpenShift we put a passthrough Route in front so TLS ends at the gateway. We learned this the hard way: our 5% canary sent half of outside users to v2 because the Route skipped the mesh.

The strong answer explains the two resources, the OpenShift specific piece and a real failure that proves the candidate understands why the gateway matters.

---

## 10. Vanya's Fix, Step by Step

1. **Deploy the gateway:** two replicas through gateway injection in `istio-ingress`, with the secret reading Role.
2. **Move the certificate:** create `search-tls` in `istio-ingress`.
3. **Open the door:** apply the Gateway with an HTTPS server and an HTTP redirect.
4. **Bind the routes:** add `gateways: [istio-ingress/travel-gateway]` to the search VirtualService with 95 and 5 weights.
5. **Switch the Route:** create the passthrough Route to the gateway, test it, then delete the old Route to the app Service.
6. **Verify:** check `proxy-config listener` and count v1 versus v2 requests in Kiali for an hour.

The next canary went out a week later. Kiali showed 5.1% of edge traffic on v2 over the first hour, which is as close to 5% as random selection gets. A small bug in v2 surfaced for a few hundred users instead of 40,000, and the team rolled back by changing one weight to zero. Vanya also moved the other 13 public services behind the same gateway, which cut 14 separate certificates in Routes down to secrets in one namespace.

> 💡 **The real lesson**
> 
> The mesh is not magic around your cluster. It is a set of Envoy proxies, and its rules work only on traffic that passes through one of them. Every request from outside should enter through a gateway, or the mesh cannot see it.

---

## 11. Try This Today

This runs free on a laptop with kind and upstream Istio, which uses the same Gateway and VirtualService APIs.

- **Set up:** create a kind cluster and run `istioctl install --set profile=demo -y`, which includes an ingress gateway.
- **Deploy:** apply the Bookinfo sample, then `samples/bookinfo/networking/bookinfo-gateway.yaml`, which has a Gateway and a bound VirtualService.
- **Reach it:** run `kubectl port-forward -n istio-system svc/istio-ingressgateway 8080:80` and open `localhost:8080/productpage`.
- **Break it:** remove the `gateways` field from the VirtualService and watch the page return 404, then put it back.
- **Inspect:** run `istioctl proxy-config listener` and `proxy-config route` on the gateway pod.

---

## 12. Key Takeaways

- A gateway is a standalone Envoy at the mesh edge; ingress gateways bring traffic in and egress gateways send it out.
- The Gateway resource sets ports, hosts and TLS; a VirtualService with a gateways field does the routing.
- In OpenShift Service Mesh 3 you deploy gateways with gateway injection or the Gateway API and expose them with a passthrough Route or LoadBalancer.
- TLS secrets live in the gateway's namespace, and the gateway needs permission to read them.
- Traffic that skips the gateway skips every mesh rule, including canary weights.
- Next up is **mTLS**, which explains how the mesh encrypts and authenticates every call between services with certificates it rotates for you.
