# API gateways

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-gateways

Harsh is a platform engineer at a logistics startup in Gurugram that delivers parcels for 220 online sellers. The sellers' systems call a tracking API thousands of times an hour, and 40,000 delivery riders use an Android app. Everything runs on OpenShift, and until last spring every service had its own Route: `shipments`, `billing`, `riders`, `pickups` and seven more.

Then the shipments team cleaned up their code. They moved `/api/shipment/{id}` to `/internal/v2/shipments/{id}` and redeployed on a Tuesday afternoon. Their own apps were updated the same day. The partners were not. For five hours, 38 seller integrations got 404 errors, around 11,000 tracking calls failed, and the support team handled 600 angry tickets.

The riders had a different pain. The app's home screen made seven separate API calls to four services, and on a patchy 4G network it took 2.9 seconds to load. Harsh's fix for both problems was the same idea: put one API gateway in front, give outsiders a public contract that never changes by accident, and let the gateway translate it to whatever the services use inside.

![Map of this topic. A black header node, API gateways, points to six parts in two rows. What a gateway is, one front door for APIs. Rewrites and headers, a stable public contract. What belongs in it, edge jobs and no business logic. Checking it works, with status, pods and curl. Gateway patterns, edge, BFF and internal. Interview questions, what they really ask.](../images/openshift-api-gateways/1796031595560-85261097.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an API Gateway Is

> 💡 **In one line**
> 
> An API gateway is a single entry point that sits between clients and your services, receives every API call, applies shared rules such as routing, rewriting, authentication and rate limits, and forwards the call to the right service inside the cluster.

Without a gateway, every client must know where every service lives and what its paths look like. That couples your partners to your internal design. With a gateway, clients see one hostname and a set of public paths. Behind it you can split, merge, rename or move services, and only the gateway's routing rules change.

In API management, the gateway is the part that sits on the request path and enforces things. People call it the **data plane**. The part where you define APIs, plans and policies is the **control plane**. Later topics in this module cover security, rate limits and versioning; here the focus is on the gateway itself.

---

## 2. What Belongs in a Gateway and What Does Not

The most common gateway mistake is putting too much in it. A useful rule: the gateway handles concerns that are the same for many APIs, and services handle anything that needs business knowledge.

| Job | Gateway | Service | Why |
|---|---|---|---|
| Routing by host and path | Yes | No | Clients should not know internal service names |
| Path rewrites and redirects | Yes | No | Keeps the public contract stable while internals change |
| TLS termination | Yes | Sometimes, for re-encryption | One place to manage public certificates |
| Token validation and rate limits | Yes | Still check permissions | Cheap checks belong at the edge |
| Combining several calls into one | No, use a BFF service | Yes | Aggregation needs code and knowledge of the data |
| Pricing, discounts, delivery rules | No | Yes | Business logic in a gateway is hard to test and own |

> **Note**
> 
> A gateway that grows business rules turns into a hidden monolith that every team must change. Keep it thin and boring.

---

## 3. Gateway Patterns

There is more than one way to place gateways. Most companies end up with a mix of these three.

- **Edge gateway:** one front door for all external traffic, such as `api.dakroute.in`. The simplest and most common start.
- **Backend for frontend (BFF):** a small service per client type that turns many backend calls into one response shaped for that screen. The gateway routes to it; the BFF does the combining.
- **Internal gateway:** a gateway for traffic between departments or domains inside the company. Inside one team, a service mesh usually handles service to service calls instead.

![Architecture from top to bottom. Three clients in a row: the driver app on Android with 40,000 riders, the merchant portal web dashboard, and partner systems for 220 online sellers. All of them call one API gateway at api.dakroute.in, in black. The gateway routes to three backends: driver-bff in yellow, which makes one call per screen, shipments for tracking and status, and billing for invoices and cash on delivery.](../images/openshift-api-gateways/1796031597217-136856812.png)

*Every client knows one hostname. The gateway decides which service gets each call.*

Here is a minimal BFF for the rider home screen. It calls three services in parallel and returns one response. This is ordinary application code, which is exactly why it lives in a service and not in the gateway.

```python
import asyncio

import httpx
from fastapi import FastAPI

app = FastAPI()
BASE = "http://{name}.dakroute.svc:8080"


async def fetch(client, name, path):
    r = await client.get(BASE.format(name=name) + path, timeout=2.0)
    r.raise_for_status()
    return r.json()


@app.get("/driver/v1/home/{rider_id}")
async def home(rider_id: str):
    async with httpx.AsyncClient() as client:
        trips, wallet, alerts = await asyncio.gather(
            fetch(client, "pickups", f"/internal/riders/{rider_id}/today"),
            fetch(client, "billing", f"/internal/riders/{rider_id}/wallet"),
            fetch(client, "riders", f"/internal/riders/{rider_id}/alerts"),
        )
    return {"trips": trips, "wallet": wallet, "alerts": alerts}
```

*bff.py: three internal calls in parallel inside the cluster, one response to the phone.*

---

## 4. Gateways You Can Run on OpenShift

| Option | What it gives you | Good fit |
|---|---|---|
| OpenShift Route | Host and path routing through the HAProxy router, TLS, a few annotations | A handful of services with no shared API rules |
| Gateway API on OpenShift | Gateway and HTTPRoute objects with rewrites, header changes, redirects and weights, on an Envoy based implementation | A standard, YAML first front door |
| Red Hat Connectivity Link | Policies such as AuthPolicy and RateLimitPolicy attached to Gateway API objects | Teams that want auth and limits as YAML |
| Red Hat 3scale API Management | APIcast gateways plus application keys, plans, a developer portal and analytics | Publishing APIs to partners as a product |
| Self managed gateways | Kong, Apache APISIX and others running as pods | Teams that already run one and accept owning it |

Harsh chose Gateway API because the problems were routing and contracts, not billing partners. On OpenShift 4.19 and later, the Ingress Operator manages Gateway API, and a cluster admin creates the `openshift-default` GatewayClass and a Gateway in the `openshift-ingress` namespace.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: dakroute-gw
  namespace: openshift-ingress
spec:
  gatewayClassName: openshift-default
  listeners:
    - name: https
      hostname: api.dakroute.in
      port: 443
      protocol: HTTPS
      tls:
        mode: Terminate
        certificateRefs:
          - name: api-dakroute-tls
      allowedRoutes:
        namespaces:
          from: Selector
          selector:
            matchLabels:
              dakroute.in/public-api: "true"
```

*gateway.yaml: only namespaces carrying the public-api label can attach routes, so a stray project cannot publish itself.*

---

## 5. Rewrites and Headers: A Stable Public Contract

![Path of one request through the gateway. Top row: the request arrives over HTTPS on port 443. The listener ends TLS and checks the host. The HTTPRoute match, in yellow, looks at path and headers. Bottom row: filters, in yellow, rewrite the path and set headers. The backend pod gets the internal path. The response, in black, has its headers tidied and is sent back.](../images/openshift-api-gateways/1796031602921-914906127.png)

*Clients only ever see the public path. The rewrite happens inside the gateway.*

The partner contract is `/track/v1/{id}`. The shipments service uses `/internal/v2/shipments/{id}`. An HTTPRoute joins the two with a `URLRewrite` filter, tags the call with a header, and sends the old v0 path to v1 with a permanent redirect.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: partner-track
  namespace: shipments
spec:
  parentRefs:
    - name: dakroute-gw
      namespace: openshift-ingress
  hostnames:
    - api.dakroute.in
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /track/v1
      filters:
        - type: URLRewrite
          urlRewrite:
            path:
              type: ReplacePrefixMatch
              replacePrefixMatch: /internal/v2/shipments
        - type: RequestHeaderModifier
          requestHeaderModifier:
            set:
              - name: X-Client-Type
                value: partner
        - type: ResponseHeaderModifier
          responseHeaderModifier:
            add:
              - name: X-Api-Version
                value: track-v1
      backendRefs:
        - name: shipments
          port: 8080
    - matches:
        - path:
            type: PathPrefix
            value: /track/v0
      filters:
        - type: RequestRedirect
          requestRedirect:
            path:
              type: ReplacePrefixMatch
              replacePrefixMatch: /track/v1
            statusCode: 301
```

*httproute.yaml: public path in, internal path out, plus a redirect for the old version.*

- **URLRewrite:** replaces the matched prefix before the call leaves the gateway. The client never sees the internal path.
- **RequestHeaderModifier:** sets a header the service can use for logging and per client behaviour.
- **ResponseHeaderModifier:** adds or removes headers on the way back to the client.
- **RequestRedirect:** answers the client directly with a redirect; the backend is never called.

If the shipments team renames their paths again, only `replacePrefixMatch` changes. All 220 partners keep calling the same URL.

---

## 6. Checking the Gateway Works

Three checks tell you almost everything: did the route attach, are the gateway pods running, and does a real call behave.

```bash
oc get httproute partner-track -n shipments -o jsonpath='{range .status.parents[0].conditions[*]}{.type}={.status}{"\n"}{end}'
oc get pods -n openshift-ingress -l gateway.networking.k8s.io/gateway-name=dakroute-gw
curl -s -D - -o /dev/null https://api.dakroute.in/track/v1/DR7719402
curl -s -D - -o /dev/null https://api.dakroute.in/track/v0/DR7719402
```

*Route status conditions, the Envoy pods that serve this Gateway, and two real calls.*

On an OpenShift 4.19 cluster the output looks like this; pod names and dates will differ.

```plaintext
Accepted=True
ResolvedRefs=True
NAME                                            READY   STATUS    RESTARTS   AGE
dakroute-gw-openshift-default-6f8d9c5b7-2xkqp   1/1     Running   0          3d4h
dakroute-gw-openshift-default-6f8d9c5b7-wm9ht   1/1     Running   0          3d4h
HTTP/2 200
content-type: application/json
x-api-version: track-v1
date: Mon, 30 Nov 2026 06:12:41 GMT

HTTP/2 301
location: https://api.dakroute.in/track/v1/DR7719402
date: Mon, 30 Nov 2026 06:12:42 GMT
```

`Accepted=True` means the Gateway allowed the route to attach. `ResolvedRefs=True` means the backend Service exists. If you see `ResolvedRefs=False`, the Service name or port is wrong, or a cross namespace reference is missing a `ReferenceGrant`.

---

## 7. Harsh's Gateway, Step by Step

1. **Write the contract:** listed every path partners and apps call and chose public names for each one.
2. **Create the Gateway:** one hostname, one certificate, and a namespace label that decides who can attach routes.
3. **Add routes with rewrites:** public paths mapped to whatever each service uses inside.
4. **Build the BFF:** `driver-bff` replaced seven calls with one for the home screen.
5. **Move clients over:** partners got the new base URL with 60 days' notice; old Routes stayed until traffic on them dropped to zero.
6. **Delete the old Routes:** services now have no public entry except the gateway.

In October the shipments team rewrote their service and changed every internal path again. This time the change was one line in the HTTPRoute, reviewed in the same pull request. Not one partner noticed. The rider home screen now loads in 1.1 seconds on the same 4G network, because the phone makes one call and the BFF does the fan out inside the cluster where calls take a few milliseconds.

> 💡 **What changed**
> 
> The services kept changing as fast as before. What changed was that outsiders stopped depending on internal paths. The gateway became the one place where the public promise and the internal reality meet.

---

## 8. Common Myths

**✅ Pros**

- Reality: a well run gateway adds very little latency, usually far less than the extra network calls it saves.
- Reality: aggregation belongs in a BFF service; the gateway just routes to it.
- Reality: gateway pods run as several replicas behind a load balancer.
- Reality: a mesh handles calls between services; a gateway handles calls coming in from clients.

**❌ Cons**

- Myth: an API gateway always makes APIs noticeably slower.
- Myth: the gateway should merge responses from many services.
- Myth: a gateway is a single point of failure by design.
- Myth: with a service mesh you no longer need an API gateway.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Exposing internal paths as the public API | Every internal refactor breaks partners | Publish public paths and rewrite to internal ones |
| Leaving old Routes after adding a gateway | Clients bypass the gateway and its rules | Delete per service Routes once traffic moves |
| Allowing routes from all namespaces | Any project can publish an API on your hostname | Use a namespace selector on the listener |
| Business logic in gateway config | Nobody owns it and nobody can test it | Keep rules generic and push logic into services or a BFF |
| Ignoring route status | A typo in a Service name silently returns errors | Check Accepted and ResolvedRefs after every change |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an API gateway? | Single entry point that routes and applies shared rules before forwarding to services |
| Gateway vs ingress vs mesh? | Ingress routes; a gateway adds API rules; a mesh manages service to service calls |
| What is a BFF? | A service per client type that aggregates calls; the gateway routes to it |
| What should not go in a gateway? | Business logic, data aggregation, anything needing domain knowledge |
| How do you change internal APIs safely? | Stable public paths with rewrites, redirects for old versions, route status checks |

#### A weak answer and a strong one

> An API gateway is a load balancer for APIs that handles security.

> An API gateway is the one front door for API calls. It routes by host and path, ends TLS, and applies shared rules like rewrites, token checks and rate limits, while business logic stays in services. On OpenShift I used Gateway API with an HTTPRoute that rewrote a public /track/v1 path to the service's internal path, so when the team changed internal paths, 220 partners noticed nothing.

The strong answer explains what belongs in the gateway, what does not, and backs it with a real change that did not break anyone.

---

## 11. Try This Today

Build a tiny gateway with a path rewrite on your laptop, for free, in about 40 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name gw`.
- **Add Gateway API and Istio:** apply the Gateway API standard install file from the project's GitHub releases page, then run `istioctl install --set profile=minimal -y`. Istio provides the `istio` GatewayClass.
- **Deploy a backend:** from the Istio download folder apply `samples/httpbin/httpbin.yaml`.
- **Write the gateway:** create a Gateway with `gatewayClassName: istio` and an HTTPRoute that rewrites `/public` to `/anything`.
- **Test it:** port forward to the gateway Service and call `/public/hello`. httpbin echoes the path it received, so you can see the rewrite happen.

---

## 12. Key Takeaways

- An API gateway is one entry point that routes calls and applies shared rules before services see them.
- Keep it thin: routing, rewrites, TLS, tokens and limits belong there; business logic does not.
- A BFF service combines calls for one client type; the gateway only routes to it.
- On OpenShift, Gateway API gives you Gateways and HTTPRoutes with rewrites, header changes and redirects.
- Public paths with rewrites let services change inside without breaking partners.
- Check Accepted and ResolvedRefs after every route change.
- Next up is **API security**, which covers the most common ways APIs get attacked and how to defend each layer on OpenShift.
