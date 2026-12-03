# Destination Rules

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-destination-rules

Samar was the platform engineer for an online grocery company in Pune, running 42 microservices on an OpenShift cluster with Service Mesh enabled. On the Sunday of the Diwali sale, the checkout service was scaled to six pods. At 11:40 AM one of those pods lost its connection to the payment database, and its pool never recovered. It stayed Ready, because its readiness probe only checked an HTTP endpoint, but every real checkout it handled came back as a 500.

The mesh kept doing its job a little too well. Envoy spread requests evenly, so roughly one checkout in six landed on the broken pod. For 25 minutes, about 16% of checkouts failed, close to 3,800 orders, and the support team counted refunds worth around ₹9 lakh by evening. Samar found the bad pod by grepping logs and deleted it by hand. In the review on Monday, the CTO asked a simple question: "Why did the mesh keep sending customers to a pod that failed every single request?" The answer was that nobody had written a **DestinationRule**.

![Map of this topic. A black header node reads Destination Rules and points to six parts in a dashed box. What it is, policy after routing. Subsets, versions by pod labels. Load balancing, least request and hashing. Connection pools, cap the pressure. Outlier detection, Samar's sale day fix. And interview questions, what they really ask.](../images/openshift-destination-rules/1796031421500-859242238.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Destination Rule Actually Is

> 💡 **In one line**
> 
> A DestinationRule is an Istio resource that tells every Envoy proxy how to treat traffic going to one service after routing has decided where it goes: which versions (subsets) exist, how to load balance, how many connections to allow, when to eject unhealthy pods and which TLS to use.

In OpenShift Service Mesh, which is Red Hat's supported build of Istio, traffic rules come in pairs. A **VirtualService**, which you met in the last topic, answers *where* a request should go: 90% to v1, 10% to v2, or everything with a header to the beta version. A **DestinationRule** answers *how* the request should be delivered once the destination is known.

The DestinationRule is applied on the client side. When the cart pod calls checkout, it is the cart pod's sidecar that reads the checkout DestinationRule and enforces it. The checkout pods themselves do nothing different. This matters when you debug, because the place to look is the caller's proxy.

> VirtualService picks the road. DestinationRule decides how you drive on it.

---

## 2. Where It Sits in the Request Path

Follow one request from the cart service to checkout and you can see both resources at work.

![Request path in two rows. Top row: the cart pod calls checkout on port 8080, the sidecar Envoy intercepts the call, and the VirtualService decides where it goes, subset v2, highlighted in yellow. Bottom row: the DestinationRule decides how, with connection pool, load balancing and TLS settings, highlighted in yellow, and finally only healthy v2 pods receive the traffic, shown in black.](../images/openshift-destination-rules/1796031422846-441635616.png)

*Routing chooses the subset. The DestinationRule shapes the connection to it.*

- **Host:** the service the rule applies to. Use the full name like `checkout.shop.svc.cluster.local` so there is no doubt about the namespace.
- **trafficPolicy:** load balancing, connection pool, outlier detection and TLS settings for the whole host.
- **subsets:** named groups of pods selected by labels, such as `version: v1`. Each subset can override the trafficPolicy.
- **exportTo:** which namespaces can see this rule. By default it is visible to the whole mesh.

---

## 3. Subsets: Naming Your Versions

A VirtualService cannot say "send 10% to v2" unless something has defined what v2 means. That is the job of subsets. Here is the rule Samar wrote for checkout. It uses the `networking.istio.io/v1` API, which is the stable version in the Istio releases that OpenShift Service Mesh 3 ships.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: checkout
  namespace: shop
spec:
  host: checkout.shop.svc.cluster.local
  trafficPolicy:
    loadBalancer:
      simple: LEAST_REQUEST
  subsets:
    - name: v1
      labels:
        version: v1
    - name: v2
      labels:
        version: v2
      trafficPolicy:
        loadBalancer:
          simple: ROUND_ROBIN
```

*Two subsets selected by the `version` label on the pods. The v2 subset overrides the load balancer for itself only.*

Subset labels are matched against pod labels, not Deployment labels. If the pods of the v2 Deployment do not carry `version: v2` in their template, the subset is empty and requests to it fail with 503 errors. Apply the rule and check that the proxy now knows about the subsets.

```bash
oc apply -f checkout-dr.yaml
oc get destinationrules -n shop
istioctl proxy-config cluster deploy/cart -n shop --fqdn checkout.shop.svc.cluster.local
```

*`dr` is the short name, so `oc get dr` also works. The last command asks the cart sidecar which clusters it has for checkout.*

```plaintext
NAME       HOST                              AGE
checkout   checkout.shop.svc.cluster.local   9s

SERVICE FQDN                        PORT     SUBSET     DIRECTION     TYPE     DESTINATION RULE
checkout.shop.svc.cluster.local     8080     -          outbound      EDS      checkout.shop
checkout.shop.svc.cluster.local     8080     v1         outbound      EDS      checkout.shop
checkout.shop.svc.cluster.local     8080     v2         outbound      EDS      checkout.shop
```

This output comes from an OpenShift 4.18 cluster running OpenShift Service Mesh 3; your ages and ports will differ. Each subset becomes its own Envoy cluster, which is why a VirtualService can route to `v2` by name.

---

## 4. Load Balancing Options

Inside one subset, Envoy still has to pick a pod for every request. Current Istio releases use least request by default, which sends each request to the less busy of two randomly picked pods. You only need to change it for a reason.

| Setting | How it picks a pod | When to use it |
|---|---|---|
| LEAST_REQUEST | Fewer active requests wins | Default; good for most HTTP services |
| ROUND_ROBIN | Each pod in turn | Pods with equal, predictable work |
| RANDOM | Any healthy pod at random | Very large pools where tracking is costly |
| PASSTHROUGH | Keeps the original destination IP | Rare; when Envoy should not choose |
| consistentHash | Same key goes to same pod | Session stickiness or local caches |

Consistent hashing is the one people ask about most. The key can be a header, a cookie, a query parameter or the source IP.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: cart
  namespace: shop
spec:
  host: cart.shop.svc.cluster.local
  trafficPolicy:
    loadBalancer:
      consistentHash:
        httpCookie:
          name: cart-session
          ttl: 3600s
```

*Requests with the same `cart-session` cookie keep reaching the same cart pod. Envoy creates the cookie if it is missing.*

> **Note**
> 
> Stickiness is soft. When a pod restarts or the pool size changes, some keys move to other pods. Never store something you cannot lose only in pod memory just because hashing is on.

---

## 5. Connection Pools: Protecting a Service From Its Callers

Load balancing decides which pod gets a request. Connection pool settings decide how much pressure a caller is allowed to put on the service at all. When a limit is reached, Envoy fails the extra requests fast with a 503 instead of letting them queue forever.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: payment-gateway
  namespace: shop
spec:
  host: payment-gateway.shop.svc.cluster.local
  trafficPolicy:
    connectionPool:
      tcp:
        maxConnections: 100
        connectTimeout: 2s
      http:
        http1MaxPendingRequests: 50
        http2MaxRequests: 200
        maxRequestsPerConnection: 100
        idleTimeout: 60s
```

- **maxConnections:** the most TCP connections each calling proxy opens to this host.
- **connectTimeout:** how long to wait for a TCP connection before giving up.
- **http1MaxPendingRequests:** how many requests may wait for a free connection.
- **http2MaxRequests:** the most requests in flight to the host at once. It applies to HTTP/1.1 too, despite the name.
- **maxRequestsPerConnection:** close and reopen a connection after this many requests, which helps spread load after scaling up.

These limits are counted per calling proxy, not across the mesh. If 20 cart pods each allow 100 connections, payment-gateway can still see 2,000. Size them from the callee's real capacity divided by the number of callers. Requests rejected this way show the response flag `UO`, upstream overflow, in the Envoy access log.

---

## 6. Outlier Detection: Ejecting the Bad Pod

This is the setting that would have saved Samar's sale. Outlier detection watches real responses from each pod. When one pod returns too many errors in a row, Envoy removes it from the pool for a while, even if Kubernetes still says it is Ready.

![Outlier detection in two rows. Top row: Envoy tracks each of the six checkout pods. One pod returns 5 errors in a row, shown in yellow. Envoy ejects that pod for 30 seconds times the number of times it has been ejected, also yellow. Bottom row: the five healthy pods take all the traffic. Then the ejection ends, shown in black, and the pod gets traffic again, with a longer ejection if it fails again.](../images/openshift-destination-rules/1796031423921-19011220.png)

*Each caller's Envoy tracks each pod on its own and ejects the ones that keep failing.*

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: checkout
  namespace: shop
spec:
  host: checkout.shop.svc.cluster.local
  trafficPolicy:
    loadBalancer:
      simple: LEAST_REQUEST
    outlierDetection:
      consecutive5xxErrors: 5
      interval: 10s
      baseEjectionTime: 30s
      maxEjectionPercent: 50
  subsets:
    - name: v1
      labels:
        version: v1
    - name: v2
      labels:
        version: v2
```

*The checkout rule after the incident review.*

| Field | Meaning | Default |
|---|---|---|
| consecutive5xxErrors | 5xx responses in a row before ejection | 5 |
| consecutiveGatewayErrors | Only 502, 503 and 504 count | Off |
| interval | How often Envoy runs the analysis | 10s |
| baseEjectionTime | Ejection time, multiplied by times ejected | 30s |
| maxEjectionPercent | Most of the pool that can be out at once | 10% |

The 10% default surprises people. With six pods, 10% is less than one pod, and Envoy will still eject at least one, but never two. If two pods go bad together, the second keeps getting traffic. Samar set 50% so up to three of six pods can be ejected while at least half stay in service. You can watch the result from the caller's side.

```bash
istioctl proxy-config endpoint deploy/cart -n shop \
  --cluster "outbound|8080|v1|checkout.shop.svc.cluster.local"
```

```plaintext
ENDPOINT             STATUS      OUTLIER CHECK     CLUSTER
10.128.2.41:8080     HEALTHY     OK                outbound|8080|v1|checkout.shop.svc.cluster.local
10.128.4.18:8080     HEALTHY     OK                outbound|8080|v1|checkout.shop.svc.cluster.local
10.129.0.77:8080     HEALTHY     FAILED            outbound|8080|v1|checkout.shop.svc.cluster.local
10.129.2.12:8080     HEALTHY     OK                outbound|8080|v1|checkout.shop.svc.cluster.local
10.130.0.35:8080     HEALTHY     OK                outbound|8080|v1|checkout.shop.svc.cluster.local
10.131.0.17:8080     HEALTHY     OK                outbound|8080|v1|checkout.shop.svc.cluster.local
```

The pod at 10.129.0.77 is still healthy as far as Kubernetes knows, but its outlier check has failed, so this cart sidecar has stopped sending it requests. This output is from a test run where one pod was made to return 500s on purpose.

---

## 7. TLS Settings and the Make Before Break Rule

A DestinationRule also controls how the caller's proxy speaks TLS to the destination. Inside the mesh you almost never set this, because Istio's auto mTLS already uses mutual TLS between sidecars. You set it for services outside the mesh.

| tls.mode | What the client proxy does | Typical use |
|---|---|---|
| ISTIO_MUTUAL | mTLS with mesh certificates | Mesh services; usually automatic |
| SIMPLE | Normal one way TLS | An external HTTPS API |
| MUTUAL | mTLS with certificates you provide | Partner APIs needing client certs |
| DISABLE | Plain text | Only when you really mean it |

The other rule to remember is order. When you add a new subset, apply the DestinationRule first, wait a few seconds for it to reach the proxies, and only then update the VirtualService that routes to it. When you remove a subset, do the opposite. If you get the order wrong, some proxies route to a subset they have never heard of. Run the analyzer before every change.

```bash
istioctl analyze -n shop
```

```plaintext
Error [IST0101] (VirtualService shop/checkout) Referenced host+subset in destinationrule not found: "checkout.shop.svc.cluster.local+v3"
Error: Analyzers found issues when analyzing namespace: shop.
See https://istio.io/v1.24/docs/reference/config/analysis for more information about causing any of the issues.
```

> 💡 **What the analyzer caught**
> 
> Someone had added a v3 route to the VirtualService before the DestinationRule had a v3 subset. Applied as it was, a slice of checkout traffic would have failed. The analyzer runs locally against the cluster and costs nothing, so put it in the pipeline.

---

## 8. Common Myths

**✅ Pros**

- Reality: a VirtualService that routes by subset needs a DestinationRule to define those subsets.
- Reality: Kubernetes readiness only checks a probe; outlier detection reacts to real traffic errors.
- Reality: connection pool limits are per calling proxy, so total load can be much higher.
- Reality: inside the mesh, auto mTLS handles TLS, so most rules leave tls unset.

**❌ Cons**

- Myth: DestinationRules are optional extras you can add later for any routing.
- Myth: if a pod is Ready, the mesh will never send it bad traffic for long anyway.
- Myth: maxConnections: 100 means the service never sees more than 100 connections.
- Myth: every DestinationRule must set ISTIO_MUTUAL or traffic goes in plain text.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| VirtualService routes to a subset before the rule exists | Requests to that subset fail with 503s | Apply the DestinationRule first, then the VirtualService |
| Subset labels do not match pod template labels | Subset has no endpoints, every request fails | Check labels with oc get pods --show-labels |
| Two DestinationRules for the same host | Settings conflict and behaviour is unpredictable | Keep one rule per host |
| Setting tls mode DISABLE inside a STRICT mesh | Connections are reset by the server sidecar | Leave tls unset or use ISTIO_MUTUAL |
| Keeping maxEjectionPercent at 10% on small pools | Only one bad pod can ever be ejected | Set it explicitly, often 30 to 50% |
| Short host names across namespaces | The rule applies to the wrong service | Use the full svc.cluster.local name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| VirtualService vs DestinationRule? | Where traffic goes versus how it is delivered; subsets link the two |
| Where is a DestinationRule enforced? | In the client side Envoy of the caller, not in the destination pod |
| How do you stop traffic to a failing pod that is still Ready? | outlierDetection with consecutive errors, ejection time and a sensible maxEjectionPercent |
| A new canary returns 503 for every request. What do you check? | Subset exists, labels match pods, istioctl analyze, proxy-config cluster and endpoint |
| How do you get sticky sessions in the mesh? | consistentHash on a cookie, header or source IP, and its limits |

#### A weak answer and a strong one

> A DestinationRule is used for load balancing in Istio.

> A VirtualService decides where a request goes and a DestinationRule decides how it is delivered: subsets by pod labels, load balancing, connection pool limits, outlier detection and TLS. The caller's sidecar enforces it. On a sale day we had one checkout pod returning 500s while still Ready. We added outlierDetection with five consecutive errors and maxEjectionPercent 50, and now Envoy ejects a pod like that within seconds.

The strong answer separates the two resources, knows where enforcement happens and ends with a real failure the candidate fixed.

---

## 11. Samar's Fix, Step by Step

1. **Label the pods:** make sure every checkout pod template carries a `version` label.
2. **Write one rule per host:** host, subsets and a trafficPolicy with outlierDetection and maxEjectionPercent 50.
3. **Analyze before applying:** `istioctl analyze -n shop` must come back clean.
4. **Apply the DestinationRule first:** then the VirtualService that uses its subsets.
5. **Prove it:** make one pod return 500s in staging and watch `proxy-config endpoint` mark it FAILED.
6. **Alert on ejections:** graph the Envoy outlier ejection metrics so the team knows when a pod is being ejected again and again.

Two weeks later, during the next weekend sale, a checkout pod hit the same database pool bug. This time Envoy ejected it after five failed requests. The error rate blipped for less than ten seconds, the ejection alert fired, and Samar replaced the pod calmly after lunch instead of in a panic.

---

## 12. Try This Today and Key Takeaways

You can practise all of this for free on a laptop with kind and upstream Istio, which uses the same DestinationRule API as OpenShift Service Mesh.

- **Set up:** create a kind cluster, run `istioctl install --set profile=demo -y` and label the default namespace with `istio-injection=enabled`.
- **Deploy:** apply `samples/bookinfo/platform/kube/bookinfo.yaml` from the Istio download, which has three versions of the reviews service.
- **Add rules:** apply `samples/bookinfo/networking/destination-rule-all.yaml` and run `istioctl proxy-config cluster` on the productpage pod to see the subsets.
- **Break it:** add a VirtualService routing to a subset v4 and run `istioctl analyze` to see IST0101.

#### Key Takeaways

- A VirtualService decides where traffic goes; a DestinationRule decides how it is delivered.
- Subsets map names like v1 and v2 to pod labels, and each becomes its own Envoy cluster.
- Connection pool limits are per calling proxy and fail extra requests fast with 503s.
- Outlier detection ejects pods that keep failing even when Kubernetes says they are Ready; set maxEjectionPercent yourself.
- Apply DestinationRules before the VirtualServices that use them, and run istioctl analyze every time.
- Next up is **Gateways**, which explains how traffic from outside the cluster enters the mesh through an Envoy at the edge.
