# API Gateway

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-gateway

Veer led the backend team at an edtech company in Pune that sold coaching courses to about 3 lakh students. The product ran as seven microservices on OpenShift, and each one had its own Route: `catalog.learnhub.in`, `enrol.learnhub.in`, `pay.learnhub.in` and four more. The Android app had seven base URLs hardcoded in it. Every service checked login tokens in its own way, and two of them had quietly stopped checking token expiry.

On exam results day, a scraper started hitting the course search endpoint at about 400 requests per second from a handful of IPs. Search ran heavy queries on the catalog database, its CPU sat at 100%, and for 25 minutes about 60,000 students saw spinning loaders on every page that touched courses. There was no single place to block the scraper, no shared rate limit, and no way to change a URL without shipping a new app build. Veer's fix was to put one front door in front of everything: an API gateway.

![Map of this topic. A black header node, API Gateway, points to a dashed box with six parts in two rows. What a gateway does, one front door for APIs, in yellow. Gateway API, Gateway and HTTPRoute, in yellow. OpenShift choices, Routes, policies and 3scale. Auth and rate limits, 401 and 429 at the edge. Request flow, checks before the service. Interview questions, what they really ask, in grey.](../images/openshift-api-gateway/1796022708495-245597617.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an API Gateway Is

> 💡 **In one line**
> 
> An API gateway is a single entry point that sits in front of your microservices, receives every external API call, applies shared rules like TLS, authentication, rate limits and timeouts, and then routes the request to the right backend service.

Without a gateway, every client must know every service address, and every service must repeat the same edge logic. With a gateway, clients talk to one hostname such as `api.learnhub.in`, and the paths decide where the call goes. Services behind it stay internal as plain ClusterIP Services and focus on business logic.

A gateway is not a replacement for the service code. It should not hold business rules like "students in batch B get a 10% discount". It handles cross cutting concerns that are the same for every API.

---

## 2. What a Gateway Handles for You

| Job | What it means | Why it belongs at the edge |
|---|---|---|
| Routing | Send /v1/courses to catalog and /v1/enrol to enrolment | Clients see one hostname; services can move freely |
| TLS termination | Decrypt HTTPS once at the front door | Certificates live in one place |
| Authentication | Reject requests with missing or expired tokens | Bad traffic never reaches a service |
| Rate limiting | Cap requests per client or per route | One noisy client cannot drown everyone |
| Timeouts | Give up on slow backends after a set time | Protects the gateway and the client |
| Traffic splitting | Send 10% of traffic to a new version | Canary releases without changing clients |
| Observability | Access logs, request IDs, latency metrics per route | One view of all API traffic |

---

## 3. Gateway Choices on OpenShift

OpenShift gives you several ways to build this front door. They are not mutually exclusive, and many teams start with the first one and move down the table as needs grow.

| Option | What it is | Good fit |
|---|---|---|
| OpenShift Routes | The built in HAProxy based router with path routing and annotations for timeouts and basic connection limits | Few services, simple routing, no per client policies |
| Gateway API on OpenShift | The Kubernetes Gateway, GatewayClass and HTTPRoute resources, supported in recent OpenShift 4 releases with an Envoy based implementation | Path, header and weighted routing as standard Kubernetes objects |
| Red Hat Connectivity Link | Based on the Kuadrant project; adds AuthPolicy and RateLimitPolicy objects on top of Gateway API | Token checks and rate limits written as YAML next to the routes |
| Red Hat 3scale API Management | Full API management with application keys, plans, a developer portal and analytics | Selling or sharing APIs with external partners |
| Self managed gateways | Projects such as Kong, Apache APISIX or Spring Cloud Gateway run as pods | Teams that already know one and accept running it themselves |

> **Note**
> 
> A plain OpenShift Route is an ingress, not a full API gateway. It routes by host and path very well, but it does not validate tokens or keep per client quotas. That gap is exactly what bit Veer.

---

## 4. How One Request Moves Through the Gateway

![Architecture from top to bottom. Clients, Android, iOS, web and partners, in black, all call one API gateway at api.learnhub.in, in yellow. The gateway sends paths starting with /v1/courses to the catalog service for search and course pages, /v1/enrol to the enrolment service that joins students to batches, and /v1/payments to the payments service for fees and refunds.](../images/openshift-api-gateway/1796022709249-132806372.png)

*Clients know one hostname. Paths decide which internal service gets the call.*

Inside the gateway, the cheap checks run before the expensive work. A request with a bad token is rejected before it ever reaches the catalog database.

![Order of checks for one request. Top row: the request arrives over HTTPS on port 443. TLS is terminated at the Gateway. The token is checked and a bad JWT gets 401, in yellow. Bottom row: the rate limit is checked and a client over the limit gets 429, in yellow. The HTTPRoute is matched and the path picks the Service. The backend pod, in black, does the real work.](../images/openshift-api-gateway/1796022709999-766638023.png)

*Reject early and cheaply. Only valid, allowed requests reach the backend.*

---

## 5. Building the Gateway With Gateway API

On OpenShift 4.19 and later, the Ingress Operator can manage Gateway API resources. A cluster admin creates a GatewayClass that points to the OpenShift controller, and then a Gateway that owns the hostname and certificate.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: openshift-default
spec:
  controllerName: openshift.io/gateway-controller/v1
---
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: learnhub-gw
  namespace: openshift-ingress
spec:
  gatewayClassName: openshift-default
  listeners:
    - name: https
      hostname: api.learnhub.in
      port: 443
      protocol: HTTPS
      tls:
        mode: Terminate
        certificateRefs:
          - name: api-learnhub-tls
      allowedRoutes:
        namespaces:
          from: All
```

*gateway.yaml: the admin owns the Gateway, its TLS secret and which namespaces may attach routes.*

The application team then writes an HTTPRoute in its own project. It attaches to the Gateway and maps paths to Services.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: learnhub-api
  namespace: learnhub
spec:
  parentRefs:
    - name: learnhub-gw
      namespace: openshift-ingress
  hostnames:
    - api.learnhub.in
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /v1/courses
      backendRefs:
        - name: catalog
          port: 8080
          weight: 90
        - name: catalog-v2
          port: 8080
          weight: 10
      timeouts:
        request: 10s
    - matches:
        - path:
            type: PathPrefix
            value: /v1/enrol
      backendRefs:
        - name: enrolment
          port: 8080
    - matches:
        - path:
            type: PathPrefix
            value: /v1/payments
      backendRefs:
        - name: payments
          port: 8080
```

*httproute.yaml: three path rules, a 90 to 10 canary for catalog, and a 10 second request timeout on course calls.*

```bash
oc get gatewayclass
oc get gateway -n openshift-ingress
oc get httproute -n learnhub
```

On an OpenShift cluster running on AWS the output looks like this; your load balancer hostname will differ.

```plaintext
NAME                CONTROLLER                           ACCEPTED   AGE
openshift-default   openshift.io/gateway-controller/v1   True       14m
NAME          CLASS               ADDRESS                                                                   PROGRAMMED   AGE
learnhub-gw   openshift-default   a3f9c1d27e8b44c1a6f0e2b9d7c5a812-1349876520.ap-south-1.elb.amazonaws.com   True         11m
NAME           HOSTNAMES             AGE
learnhub-api   ["api.learnhub.in"]   6m
```

`ACCEPTED True` means the controller owns the class, and `PROGRAMMED True` means the Gateway is configured and has an address. Point a DNS record for `api.learnhub.in` at that address.

---

## 6. Authentication and Rate Limits at the Front Door

Gateway API itself only routes. With Red Hat Connectivity Link installed, Veer attached two policies. The first rejects any request without a valid token from the company's Keycloak realm.

```yaml
apiVersion: kuadrant.io/v1
kind: AuthPolicy
metadata:
  name: learnhub-jwt
  namespace: openshift-ingress
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: Gateway
    name: learnhub-gw
  rules:
    authentication:
      keycloak-users:
        jwt:
          issuerUrl: https://sso.learnhub.in/realms/learnhub
```

*Attached to the Gateway, so every route behind it gets the same token check.*

The second policy protects search. Veer moved `/v1/courses/search` into its own HTTPRoute called `course-search` so it could get a stricter limit than the rest of the catalog.

```yaml
apiVersion: kuadrant.io/v1
kind: RateLimitPolicy
metadata:
  name: search-limit
  namespace: learnhub
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: course-search
  limits:
    search:
      rates:
        - limit: 20
          window: 10s
```

*At most 20 search requests in any 10 second window through this route; extra requests get HTTP 429.*

A quick loop shows both policies working. `TOKEN` holds a valid access token from Keycloak.

```bash
curl -s -o /dev/null -w "%{http_code}\n" "https://api.learnhub.in/v1/courses/search?q=java"
for _ in $(seq 1 30); do
  curl -s -o /dev/null -w "%{http_code}\n" -H "Authorization: Bearer $TOKEN" "https://api.learnhub.in/v1/courses/search?q=java"
done | sort | uniq -c
```

The first call has no token. In the loop, the first 20 calls pass and the rest are limited. The output looks like this:

```plaintext
401
  20 200
  10 429
```

#### The simpler option with plain Routes

If you only use Routes, the OpenShift router still supports a few edge settings through annotations. They limit by source IP, which is weaker when traffic arrives through a CDN or a shared office network.

```bash
oc annotate route catalog haproxy.router.openshift.io/timeout=10s
oc annotate route catalog haproxy.router.openshift.io/rate-limit-connections=true
oc annotate route catalog haproxy.router.openshift.io/rate-limit-connections.rate-http=100
```

---

## 7. Veer's Fix, Step by Step

1. **One hostname:** created the Gateway for `api.learnhub.in` and moved each service to a path under it.
2. **Remove public Routes:** deleted the seven per service Routes once traffic moved, so services are reachable only through the gateway.
3. **One token check:** an AuthPolicy on the Gateway, so no service can forget expiry checks again.
4. **Protect search:** a separate route for search with a RateLimitPolicy.
5. **Timeouts:** a 10 second request timeout on catalog calls.
6. **Ship one app update:** the Android and iOS apps now use a single base URL, so later moves need no new build.

Two months later, a bot hit search at 600 requests per second during the next results day. The gateway answered almost all of it with 429 in under a millisecond, the catalog database stayed near 35% CPU, and students never noticed. The on call engineer found out from a dashboard, not from angry tweets.

> 💡 **What changed**
> 
> The services did not change at all. What changed was where the shared rules live: one gateway in front, written as YAML, instead of seven copies of the same logic scattered across seven codebases.

---

## 8. Common Myths

**✅ Pros**

- Reality: a gateway handles edge concerns; business rules stay in the services.
- Reality: a plain Route routes well but does not validate tokens or keep per client quotas.
- Reality: services still need their own timeouts and authorisation checks inside.
- Reality: a gateway runs as several replicas behind a load balancer, so it is not a single point of failure.

**❌ Cons**

- Myth: put all business logic in the gateway so services stay thin.
- Myth: OpenShift Routes are already a full API gateway.
- Myth: with a gateway in front, services can trust every request blindly.
- Myth: an API gateway is always a single point of failure.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping old per service Routes | Attackers skip the gateway and its rate limits | Remove public Routes once traffic moves |
| Business logic in gateway config | Every feature change needs a gateway change | Keep the gateway to routing and shared policies |
| Rate limiting by IP behind a CDN | All users share the CDN's IPs and get blocked together | Limit by token or API key |
| No timeouts on routes | Slow backends tie up gateway connections | Set a request timeout per route |
| Running one gateway replica | One pod restart takes down every API | Run at least two replicas across nodes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use an API gateway with microservices? | One entry point, shared TLS, auth, rate limits, timeouts, routing |
| Ingress or Route versus API gateway? | Routes do host and path routing; gateways add policies per client and per API |
| What is Gateway API? | Kubernetes standard with GatewayClass, Gateway and HTTPRoute, split by role |
| Where should authentication happen? | Token validation at the gateway, fine grained authorisation in the service |
| How do you do a canary at the gateway? | Weighted backendRefs on an HTTPRoute, watch errors, then shift weights |

#### A weak answer and a strong one

> An API gateway is like a load balancer that sends requests to microservices.

> An API gateway is the single front door for external API calls. It terminates TLS, validates tokens, applies rate limits and timeouts, then routes by path to internal services. On OpenShift we used Gateway API with an HTTPRoute per team and Connectivity Link policies for JWT checks and limits. When a scraper hit search at 600 requests per second, the gateway returned 429s and the database never noticed.

The strong answer separates routing from policy, names real OpenShift objects, and ends with a measurable result.

---

## 11. Try This Today

You can practise both styles for free in about an hour.

- **Routes on Developer Sandbox:** in the free Red Hat Developer Sandbox, deploy two small HTTP apps, expose them with two Routes on the same host with different `path` values, and add the `haproxy.router.openshift.io/timeout` annotation.
- **Gateway API on your laptop:** create a kind cluster, install Envoy Gateway from its quickstart, and apply a Gateway and an HTTPRoute that routes `/a` and `/b` to two Services.
- **Try a canary:** add two `backendRefs` with weights 90 and 10, send 100 requests with curl, and count which version answered.
- **Read the status:** run `kubectl get httproute -o yaml` and find the `Accepted` and `ResolvedRefs` conditions.

---

## 12. Key Takeaways

- An API gateway is one front door that applies TLS, auth, rate limits and timeouts before routing to services.
- OpenShift Routes are an ingress; Gateway API, Connectivity Link and 3scale add real gateway features.
- Gateway API splits roles: admins own the GatewayClass and Gateway, app teams own HTTPRoutes.
- Reject bad requests early and cheaply with 401 and 429, so backends only see valid traffic.
- Remove old public Routes so nobody can go around the gateway.
- Next up is **Kafka + OpenShift**, which shows how to run Kafka on the cluster with an operator so services can talk through events instead of direct calls.
