# Traffic splitting

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-traffic-splitting

Yuvan was the platform engineer on call at a food delivery startup in Hyderabad. Their apps ran on Red Hat OpenShift Service on AWS, and the checkout service had 12 pods handling about 900 orders a minute at dinner time. On a Friday the team shipped checkout v2 with a new payment SDK. The rollout was a normal rolling update, so within four minutes all 12 pods were on v2.

At 8:15 PM the alerts started. UPI payments from one large bank were failing, about 7% of all checkouts. Finding the cause and rolling back took 25 minutes. In that time roughly 4,200 orders failed, close to ₹19 lakh of food that never left the restaurants, and the support team spent the weekend answering angry tweets. In the review, the CTO asked one question: why did every single customer get the new code at the same moment?

The cluster already had OpenShift Service Mesh installed for mTLS. Yuvan realised the same mesh could have sent just 5% of checkouts to v2 first. This lesson is how that works.

![Map of this topic. A black header node, Traffic splitting, points to six parts. The idea, weights, not pods. Subsets, versions by label. Weighted routes, VirtualService weights. Header routing, testers go first. Edge splits, Route backends. Interview questions, what they really ask.](../images/openshift-traffic-splitting/1796031334136-209243655.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Traffic Splitting Means

> 💡 **In one line**
> 
> Traffic splitting is sending a chosen percentage of requests for one service to different versions of it, for example 90% to v1 and 10% to v2, controlled by routing rules instead of by how many pods each version has.

In OpenShift Service Mesh 3, which is built on upstream Istio, you split traffic with two resources. A **DestinationRule** gives each version a name, called a *subset*, using pod labels. A **VirtualService** then says what share of requests each subset gets. Change a number and within seconds every sidecar follows the new split.

Traffic splitting is the mechanism. Canary releases, blue green switches and A/B tests are strategies built on top of it.

---

## 2. How the Mesh Splits a Request

Without a mesh, a Kubernetes Service spreads requests across all matching pods roughly evenly. For 10% on v2 you run 9 pods of v1 and 1 of v2. That is coarse, and 1% would need 99 pods of v1.

|  | Split by replica count | Split by mesh weights |
|---|---|---|
| How you set 10% | Run 9 v1 pods and 1 v2 pod | Set weight 90 and weight 10 |
| Smallest useful step | Depends on total pods | 1% or less |
| Scaling v2 changes the split | Yes, more pods means more traffic | No, weights stay fixed |
| Route by header or user | Not possible | Yes, with match rules |
| Rollback speed | Scale down or redeploy, minutes | Change one number, seconds |

The split happens on the **client side**. When the frontend pod calls `checkout:8080`, the request goes through the Envoy sidecar inside the frontend pod. That sidecar already holds the routing table that **istiod** pushed to it, so it picks v1 or v2 for each request and opens the connection straight to a pod of that version.

![How one request is split. At the top, the frontend pod calls checkout on port 8080, and istiod, shown in grey, pushes routes to every proxy. Both point to the Envoy sidecar in the frontend pod, highlighted in yellow, which picks a version for each request. From the sidecar, 90 percent of requests go to checkout v1 pods with the label version v1, and 10 percent go to checkout v2 pods with the label version v2, shown in black.](../images/openshift-traffic-splitting/1796031334990-912038168.png)

*The caller's sidecar makes the choice, so the split applies to every request that passes through a mesh proxy.*

> **Note**
> 
> Because the caller's proxy decides, a pod without a sidecar ignores your VirtualService completely. If a namespace is not part of the mesh, its calls to checkout are spread by the plain Service, whatever weights you set.

---

## 3. Step One: Label Versions and Define Subsets

Both versions run as separate Deployments behind one Service. The Service selects only `app: checkout`, so it matches both. The `version` label is what tells them apart.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-v2
  namespace: shop
spec:
  replicas: 2
  selector:
    matchLabels:
      app: checkout
      version: v2
  template:
    metadata:
      labels:
        app: checkout
        version: v2
    spec:
      containers:
        - name: checkout
          image: quay.io/feastly/checkout:2.0.0
          ports:
            - containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: checkout
  namespace: shop
spec:
  selector:
    app: checkout
  ports:
    - name: http
      port: 8080
      targetPort: 8080
```

*checkout-v2 runs beside the existing checkout-v1 Deployment. The Service selects app: checkout, so it covers both versions.*

Now name the versions with a DestinationRule. Each subset is just a label selector inside the service's pods.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: checkout
  namespace: shop
spec:
  host: checkout.shop.svc.cluster.local
  subsets:
    - name: v1
      labels:
        version: v1
    - name: v2
      labels:
        version: v2
```

*Two subsets, v1 and v2, chosen by the version label. The host uses the full service name so it never resolves to the wrong namespace.*

The namespace must be in the mesh. With the default revision in Service Mesh 3, the label below turns on sidecar injection for new pods, so restart existing Deployments.

```bash
oc label namespace shop istio-injection=enabled
oc -n shop rollout restart deployment/checkout-v1 deployment/frontend
oc -n shop apply -f checkout-v2.yaml -f checkout-dr.yaml
oc -n shop get pods -l app=checkout
```

*Enable injection, restart pods so they get sidecars, deploy v2 and the DestinationRule, then check the pods.*

```plaintext
namespace/shop labeled
deployment.apps/checkout-v1 restarted
deployment.apps/frontend restarted
deployment.apps/checkout-v2 created
service/checkout unchanged
destinationrule.networking.istio.io/checkout created
NAME                           READY   STATUS    RESTARTS   AGE
checkout-v1-6c9f7d8b54-2xkqp   2/2     Running   0          48s
checkout-v1-6c9f7d8b54-h7wzn   2/2     Running   0          45s
checkout-v2-7d4b9c6f85-mq2tl   2/2     Running   0          21s
checkout-v2-7d4b9c6f85-vx8rd   2/2     Running   0          21s
```

This is what a cluster with Service Mesh 3 prints; your pod names will differ. **READY 2/2** is the thing to check: one container is the app and the other is the Envoy sidecar.

---

## 4. Step Two: Weighted Routes With a VirtualService

This VirtualService sends 90% of checkout requests to v1 and 10% to v2.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: checkout
  namespace: shop
spec:
  hosts:
    - checkout.shop.svc.cluster.local
  http:
    - route:
        - destination:
            host: checkout.shop.svc.cluster.local
            subset: v1
          weight: 90
        - destination:
            host: checkout.shop.svc.cluster.local
            subset: v2
          weight: 10
```

*Every request to the checkout host goes through this one route, and the weights decide which subset gets it.*

- **hosts:** the service this rule applies to. Use the full name, `checkout.shop.svc.cluster.local`.
- **destination.subset:** must match a subset name in the DestinationRule. A typo here sends requests nowhere and callers get 503 errors.
- **weight:** the share of requests for that destination. Istio treats weights as relative shares, but keep them adding up to 100 so anyone reading the file sees plain percentages.

```bash
oc -n shop apply -f checkout-vs.yaml
oc -n shop get virtualservice checkout
```

```plaintext
virtualservice.networking.istio.io/checkout created
NAME       GATEWAYS   HOSTS                                 AGE
checkout              ["checkout.shop.svc.cluster.local"]   6s
```

Never trust a split you have not measured. This small script runs 200 requests from a curl pod inside the mesh and counts which version answered. It assumes the checkout app exposes a `/version` endpoint that returns v1 or v2.

```bash
#!/usr/bin/env bash
set -euo pipefail
NS="shop"
COUNT="${1:-200}"
oc -n "$NS" exec deploy/curl -c curl -- \
  sh -c "for i in \$(seq 1 $COUNT); do curl -s http://checkout:8080/version; echo; done" \
  | sort | uniq -c
```

*verify-split.sh: the requests start inside a meshed pod, so they pass through a sidecar and follow the VirtualService.*

```plaintext
    181 v1
     19 v2
```

This is a typical result from a Linux workstation. The split is random per request, so 200 requests give close to 90 and 10, not exactly. Kiali, the mesh console, shows the same split as percentages on its graph.

---

## 5. Header Based Routing and Mirroring

Before any real customer touches v2, you usually want your own testers on it. Add a match rule above the weighted route. Rules are checked from top to bottom and the first match wins.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: checkout
  namespace: shop
spec:
  hosts:
    - checkout.shop.svc.cluster.local
  http:
    - name: testers-first
      match:
        - headers:
            x-canary:
              exact: "true"
      route:
        - destination:
            host: checkout.shop.svc.cluster.local
            subset: v2
    - name: everyone-else
      route:
        - destination:
            host: checkout.shop.svc.cluster.local
            subset: v1
          weight: 95
        - destination:
            host: checkout.shop.svc.cluster.local
            subset: v2
          weight: 5
```

*Requests carrying the header x-canary: true always reach v2. Everything else is split 95 and 5.*

The header has to reach checkout, so the frontend code must pass it on when it calls checkout, or the rule never matches.

#### Mirroring: copy traffic without risk to users

Sometimes you want v2 to see real traffic while users only ever get v1 answers. That is **mirroring**, also called shadowing. The proxy sends a copy of the request to v2 and throws its response away.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: catalog
  namespace: shop
spec:
  hosts:
    - catalog.shop.svc.cluster.local
  http:
    - route:
        - destination:
            host: catalog.shop.svc.cluster.local
            subset: v1
          weight: 100
      mirror:
        host: catalog.shop.svc.cluster.local
        subset: v2
      mirrorPercentage:
        value: 20.0
```

*Users always get answers from catalog v1. A copy of 20% of requests also goes to v2, and those responses are discarded.*

Mirror only read only services like a catalog or search. A mirrored checkout request would hit the payment gateway a second time, and a customer could be charged twice.

---

## 6. Splitting at the Edge: Route Backends and Gateway API

OpenShift can also split traffic before it enters the cluster. An OpenShift Route can send traffic to up to four Services with weights, and this works with or without a mesh. It needs one Service per version, for example `checkout-v1` and `checkout-v2`.

```bash
oc -n shop set route-backends checkout checkout-v1=90 checkout-v2=10
oc -n shop set route-backends checkout
```

*The first command sets weights. Running it with only the route name prints the current split.*

```plaintext
route.route.openshift.io/checkout backends updated
NAME             KIND     TO           WEIGHT
routes/checkout  Service  checkout-v1  90 (90%)
routes/checkout  Service  checkout-v2  10 (10%)
```

One catch: the OpenShift router sets a session cookie by default, so a browser that landed on v2 tends to stay on v2. That is often what you want for users. It also means a test with a browser looks wrong, while a test with curl, which sends no cookie, shows the real ratio.

| Method | Where it splits | Best for | Limits |
|---|---|---|---|
| Route alternate backends | OpenShift router at the edge | Simple external splits, no mesh | North south traffic only, up to four Services |
| Istio VirtualService weights | Caller's sidecar or the ingress gateway | Service to service splits, header rules | Callers must be in the mesh |
| Gateway API HTTPRoute weights | Gateway or mesh proxy | Portable config across implementations | One Service per version, newer API on many clusters |
| Replica counts | Plain Service load balancing | Quick tests in dev | Coarse, tied to capacity |

---

## 7. Yuvan's Release, Done Properly

Two weeks later the team shipped checkout v2 again, now with the fixed payment SDK as image 2.0.1. This time Yuvan wrote the release plan as a set of weights.

![A release done by weights, in two rows. First row: deploy v2 with weight 0 so only testers reach it, then shift 5 percent and watch 30 minutes, then check signals, highlighted in yellow: errors, p99 latency and UPI success. If healthy, the second row: shift 25 percent then 50 percent with the same checks, then 100 percent on v2, shown in black, and remove v1 later. If errors go up at the check, roll back by setting the v2 weight to 0, shown in grey.](../images/openshift-traffic-splitting/1796031335814-963864346.png)

*Each step changes one number, and every step has the same health check before the next.*

1. **Deploy beside v1:** `checkout-v2` runs with its own `version: v2` label, and the VirtualService gives it weight 0.
2. **Testers first:** the QA build sends `x-canary: true`, so 15 internal users place real orders on v2 for an afternoon.
3. **5% at 11 AM:** a quiet hour, about 40 orders a minute on v2. Yuvan watches error rate, p99 latency and UPI success in Grafana for 30 minutes.
4. **25%, then 50%:** each step held for an hour, with the same checks.
5. **100% before dinner:** v2 takes all traffic by 5 PM. The v1 Deployment stays scaled down for a day in case a late bug appears.
6. **Clean up:** remove the old subset from the DestinationRule and the zero weight route from the VirtualService.

At the 5% step, Grafana showed one bank's UPI callbacks timing out again, a config value the fix had missed. Yuvan set the v2 weight to 0 and applied the file. Rollback took 20 seconds, and only about 60 orders saw an error, all of them retried by the app.

> 💡 **What changed**
> 
> The code still had a bug. What changed was the blast radius. With traffic splitting, a bad release hits 5% of users for a few minutes instead of 100% of users for 25 minutes, and going back is a one line change.

---

## 8. Common Myths

**✅ Pros**

- Reality: weights are set in config, so 1% needs no extra pods of the old version.
- Reality: the caller's proxy decides, so pods outside the mesh skip your rules.
- Reality: every request is routed independently, so one user can hit both versions unless you route by header or cookie.
- Reality: Route backends split external traffic even on clusters without a mesh.

**❌ Cons**

- Myth: to send 1% to the new version you need 99 pods of the old one.
- Myth: once the VirtualService exists, every caller in the cluster follows it.
- Myth: a 90 and 10 split means each user always sees the same version.
- Myth: you cannot split traffic on OpenShift without installing a service mesh.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Subset name in VirtualService has no match in the DestinationRule | Callers get 503 errors for that share | Apply the DestinationRule first and keep names identical |
| Short host name like checkout in another namespace | The rule binds to the wrong service or none | Use the full name checkout.shop.svc.cluster.local |
| Testing the split from a laptop browser | The router cookie keeps you on one version | Count responses with curl from a meshed pod |
| Mirroring a service that writes data | Duplicate payments or orders | Mirror only read only endpoints |
| Jumping from 5% to 100% | A bug that shows at higher load hits everyone | Step through 25% and 50% with the same checks |

---

## 10. Interview Questions on This Topic

Traffic splitting comes up in service mesh and release engineering interviews, often as a scenario about a risky deployment.

| Question | What a strong answer includes |
|---|---|
| How do you send 10% of traffic to a new version? | DestinationRule subsets by label, VirtualService weights, verify by counting responses |
| Who actually makes the routing decision? | The client side Envoy proxy, using config pushed by istiod |
| Why not just scale replicas? | Coarse, tied to capacity, no header routing, slow rollback |
| Traffic splitting versus mirroring? | Split serves real users from both; mirror sends copies and discards v2 responses |
| How do you split without a mesh on OpenShift? | Route alternate backends with oc set route-backends, edge traffic only |

#### A weak answer and a strong one

> I would use Istio to send some traffic to the new version and check if it works.

> I label each version, define v1 and v2 subsets in a DestinationRule, and set weights like 95 and 5 in a VirtualService. The caller's sidecar applies the split, so I confirm all callers are in the mesh. I verify with a curl loop and Kiali, then step through 25 and 50 percent while watching errors and p99. In one release we caught a UPI timeout at 5% and rolled back by setting the weight to 0 in under a minute.

The strong answer names both resources, knows where the decision happens and ends with a real rollback story.

---

## 11. Try This Today

You can practise both kinds of splitting for free in about an hour.

- **Edge split on OpenShift:** in the free Developer Sandbox, deploy two small apps as Services `hello-v1` and `hello-v2`, expose one with `oc expose service hello-v1 --name=hello`, then run `oc set route-backends hello hello-v1=80 hello-v2=20`.
- **Measure it:** run `for i in $(seq 1 50); do curl -s http://YOUR_ROUTE_HOST; echo; done | sort | uniq -c` and compare the counts to 80 and 20.
- **Mesh split:** on a laptop, create a kind cluster, install upstream Istio with `istioctl install --set profile=demo`, and apply the DestinationRule and VirtualService from this lesson. The YAML is the same one Service Mesh 3 uses.
- **Break it on purpose:** rename a subset in the VirtualService only, run the count again and watch the 503 errors appear.

---

## 12. Key Takeaways

- Traffic splitting sends a set share of requests to each version using weights, not replica counts.
- A DestinationRule names versions as subsets by label, and a VirtualService sets the weights.
- The caller's Envoy sidecar makes the choice, so callers must be in the mesh.
- Header match rules let testers reach a new version first, and mirroring copies traffic without serving users from it.
- OpenShift Routes can split edge traffic across up to four Services even without a mesh.
- Next up is **Canary deployments**, which turns these weights into a full release strategy with health checks, step timing and automatic rollback.
