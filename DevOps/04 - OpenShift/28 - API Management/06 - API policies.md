# API policies

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-policies

Aarav was the platform engineer at a digital lending startup in Mumbai that gave small business loans to about 2 lakh shop owners. Fourteen APIs ran on OpenShift behind one Gateway at `api.udhaarbox.in`. Each team wrote its own security and rate limit settings, some in code, some as YAML, and a few not at all. Nobody had a single view of which API had which rules.

In March, the partnerships team launched `/v1/loan-status` so three banking partners could check application status. The route went live on a Friday evening without any authentication. By Monday morning, logs showed 41,000 calls from an IP nobody recognised, each one returning a shop owner's name, loan amount and status. The fix in code took an hour. The incident report, the partner calls and the compliance review took three weeks. Aarav was asked one question again and again: how do we make sure a new API can never go live without rules again?

![Map of this topic. A black header node, API policies, points to a dashed box with six parts in two rows. What a policy is, rules outside the code, in yellow. Defaults and overrides, who wins and when, in yellow. Kinds of policies, auth, limits, TLS and headers. Route policies, keys and limits per partner. Policy attachment, targetRef finds the target. Interview questions, what they really ask, in grey.](../images/openshift-api-policies/1796031203686-304953326.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an API Policy Is

> 💡 **In one line**
> 
> An API policy is a declarative rule, such as who may call, how often, over which TLS settings and with which headers, that the gateway enforces for an API without any change to the service code.

Think of a policy as a rule card clipped to a door. The service behind the door does its business work. The gateway reads the card and decides what to do before the request ever reaches the service: reject it, slow it down, add a header or let it through.

On OpenShift today, API policies usually come in one of two shapes. With **Red Hat Connectivity Link**, which is built on the Kuadrant project, policies are Kubernetes objects like `AuthPolicy` and `RateLimitPolicy` that attach to Gateway API resources. With **Red Hat 3scale API Management**, policies are steps in the APIcast gateway's policy chain, set per product. This lesson focuses on the first shape, because it is plain YAML that lives in Git next to your routes.

---

## 2. The Kinds of Policies You Will Meet

| Policy | What it decides | Where it lives on OpenShift |
|---|---|---|
| Authentication | Is this caller who they claim to be: API key, JWT, mTLS | AuthPolicy in Connectivity Link, handled by Authorino |
| Authorization | Is this caller allowed on this path and method | AuthPolicy authorization rules |
| Rate limiting | How many calls per window, per key or overall | RateLimitPolicy, counted by Limitador |
| TLS | Which certificates protect each listener | TLSPolicy, which works with cert-manager |
| DNS | Which DNS records point at the gateway | DNSPolicy for multi cluster setups |
| Headers and CORS | Add, remove or rewrite headers; allowed browser origins | HTTPRoute filters, or APIcast policies such as CORS Request Handling and Header Modification |
| IP allow lists | Only known networks may call | APIcast IP Check policy, or authorization rules on the source address |

Two rules of thumb help. First, a policy should be about the API, not the business: "partners get 100 calls a minute" is a policy, "loans above 5 lakh need manager approval" is business logic. Second, every API should get at least an authentication rule and a rate limit, even internal ones.

---

## 3. Policy Attachment: How a Policy Finds Its Target

Connectivity Link follows the Gateway API policy attachment pattern. A policy does not list paths itself. It points at a Gateway or an HTTPRoute through `spec.targetRef`, and the controller applies it to all traffic through that target.

```yaml
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: loan-status
```

*The three fields every attached policy needs: API group, kind and name of the target in the same namespace.*

Because targets form a tree, policies form one too. The platform team owns the Gateway and attaches broad rules there. Each app team owns its HTTPRoute and attaches its own rules there.

![Policy tree from top to bottom. Platform policies, deny all and 20 requests per 10 seconds, in black, attach to the Gateway api.udhaarbox.in, in yellow. Under the Gateway are two HTTPRoutes. HTTPRoute loan-status has its own Auth and RateLimit policy and leads to the loan-status Service, which accepts partner keys at 100 requests per minute. HTTPRoute kyc-check has no policy and gets the defaults, so the kyc-check Service, in grey, returns 403 until a policy exists.](../images/openshift-api-policies/1796031205079-676364317.png)

*Gateway policies cover every route. A route with its own policy replaces the default; a route without one stays locked.*

---

## 4. Defaults and Overrides at the Gateway

A policy on a Gateway can be written in two modes. **Defaults** apply to every route below that has no policy of its own. **Overrides** win over whatever the route teams write. Use defaults for a safe starting point and overrides only for rules that must never be weakened, such as a hard cap during a sale or an incident.

Aarav's first change was a deny all default. Any route without its own AuthPolicy now fails closed instead of open.

```yaml
apiVersion: kuadrant.io/v1
kind: AuthPolicy
metadata:
  name: gateway-deny-all
  namespace: api-gateway
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: Gateway
    name: udhaarbox-gw
  defaults:
    when:
      - predicate: "request.path != '/healthz'"
    rules:
      authorization:
        deny-all:
          opa:
            rego: "allow = false"
      response:
        unauthorized:
          headers:
            content-type:
              value: application/json
          body:
            value: |
              {"error": "Forbidden", "message": "This route has no AuthPolicy yet. Ask the platform team."}
```

*gateway-deny-all.yaml: every route without its own AuthPolicy returns 403, except the health check path.*

The second change was a low default rate limit, so a forgotten route cannot be hammered either.

```yaml
apiVersion: kuadrant.io/v1
kind: RateLimitPolicy
metadata:
  name: gateway-default-limit
  namespace: api-gateway
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: Gateway
    name: udhaarbox-gw
  defaults:
    limits:
      safety-net:
        rates:
          - limit: 20
            window: 10s
```

*gateway-default-limit.yaml: 20 requests in any 10 second window for routes that set no limit of their own.*

> **Note**
> 
> With the default atomic strategy, a route policy replaces the gateway default for that route as a whole. If the route team writes an AuthPolicy, the deny all rule no longer applies there, so their policy must really check something.

---

## 5. Route Policies Written by the App Team

The partnerships team now had to write real rules for `loan-status`. Each bank gets its own API key stored as a Secret. The labels tell Authorino which keys belong to this API, and the annotation names the partner.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: partner-bank-a-key
  namespace: kuadrant-system
  labels:
    authorino.kuadrant.io/managed-by: authorino
    app: loan-status
  annotations:
    secret.kuadrant.io/user-id: bank-a
stringData:
  api_key: replace-with-a-long-random-value
type: Opaque
```

*One Secret per partner. Generate the real value with a password generator and never commit it to Git.*

```yaml
apiVersion: kuadrant.io/v1
kind: AuthPolicy
metadata:
  name: loan-status-auth
  namespace: partner-apis
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: loan-status
  rules:
    authentication:
      partner-keys:
        apiKey:
          selector:
            matchLabels:
              app: loan-status
        credentials:
          authorizationHeader:
            prefix: APIKEY
    response:
      success:
        filters:
          identity:
            json:
              properties:
                userid:
                  selector: auth.identity.metadata.annotations.secret\.kuadrant\.io/user-id
---
apiVersion: kuadrant.io/v1
kind: RateLimitPolicy
metadata:
  name: loan-status-limits
  namespace: partner-apis
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: loan-status
  limits:
    per-partner:
      rates:
        - limit: 100
          window: 1m
      counters:
        - expression: auth.identity.userid
```

*loan-status-policies.yaml: the AuthPolicy checks the key and passes the partner name on; the RateLimitPolicy keeps a separate counter for each partner.*

#### Check that the policies are really enforced

A policy that is accepted but not enforced protects nothing. Read the status conditions after every apply.

```bash
oc apply -f loan-status-policies.yaml
oc get ratelimitpolicy loan-status-limits -n partner-apis \
  -o jsonpath='{range .status.conditions[*]}{.type}={.status} {.message}{"\n"}{end}'
```

On a cluster with Connectivity Link installed, a healthy policy shows both conditions as True:

```plaintext
authpolicy.kuadrant.io/loan-status-auth created
ratelimitpolicy.kuadrant.io/loan-status-limits created
Accepted=True RateLimitPolicy has been accepted
Enforced=True RateLimitPolicy has been successfully enforced
```

Then test from outside, first without a key, then with one in a loop of 110 calls.

```bash
curl -s -o /dev/null -w "%{http_code}\n" https://api.udhaarbox.in/v1/loan-status/LA-10422
for _ in $(seq 1 110); do
  curl -s -o /dev/null -w "%{http_code}\n" -H "Authorization: APIKEY $PARTNER_KEY" https://api.udhaarbox.in/v1/loan-status/LA-10422
done | sort | uniq -c
```

```plaintext
401
 100 200
  10 429
```

---

## 6. How One Request Passes the Policies

![Order of policy checks. Top row: the request arrives at the Gateway. The AuthPolicy, in yellow, has Authorino check the API key. With no key or a bad key, 401 or 403 is returned, in grey. Bottom row: the RateLimitPolicy, in yellow, has Limitador count requests per partner. Over the limit, 429 is returned, in grey. Within limits, the HTTPRoute sends the request to the pod, in black.](../images/openshift-api-policies/1796031217647-856292035.png)

*Authentication runs first, so the rate limit can count per partner instead of per IP.*

The order matters. Because the AuthPolicy runs before the RateLimitPolicy, the counter can use the partner name from `auth.identity.userid`. Counting per IP would put every caller behind one corporate proxy into the same bucket.

A quick way to find gaps is to list routes that have no AuthPolicy of their own. These are the routes still sitting on the deny all default.

```bash
#!/usr/bin/env bash
set -euo pipefail
routes=$(oc get httproute -A -o jsonpath='{range .items[*]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}')
covered=$(oc get authpolicy -A -o jsonpath='{range .items[?(@.spec.targetRef.kind=="HTTPRoute")]}{.metadata.namespace}/{.spec.targetRef.name}{"\n"}{end}')
comm -23 <(sort <<<"$routes") <(sort <<<"$covered")
```

*routes-without-auth.sh: prints namespace/name for every HTTPRoute with no route level AuthPolicy.*

```plaintext
partner-apis/kyc-check
```

| Mode | Applies when | Typical use |
|---|---|---|
| Policy on a route | Always, for that route | Team specific keys and limits |
| Gateway defaults | Only on routes with no policy of that kind | Deny all, safety net limits |
| Gateway overrides | Always, above anything on routes | Hard caps during a sale or incident |

---

## 7. Aarav's Fix, Step by Step

1. **Fail closed:** a deny all AuthPolicy as a default on the Gateway, with only `/healthz` left open.
2. **Safety net limit:** a default RateLimitPolicy of 20 requests per 10 seconds on the Gateway.
3. **Real rules per route:** each team adds an AuthPolicy and a RateLimitPolicy for its own HTTPRoute.
4. **Keys per partner:** one Secret per bank, so a leaked key can be revoked without touching the others.
5. **Policies in Git:** policy YAML sits next to the HTTPRoute and is reviewed in the same pull request.
6. **Weekly audit:** the routes without auth script runs in a pipeline and posts results to the team channel.

Two months later, the KYC team deployed a new `kyc-check` route and forgot the policy again. This time a partner tried it and got a clean 403 with a message pointing at the platform team. The team added a proper AuthPolicy within an hour, and no shop owner's data was ever exposed.

> 💡 **What changed**
> 
> The services were the same. What changed was the default: rules moved out of fourteen codebases into policies attached to the Gateway and routes, and a route without rules now fails closed instead of open.

---

## 8. Common Myths

**✅ Pros**

- Reality: policies cover edge rules like keys and limits; business rules stay in code.
- Reality: a route policy replaces the gateway default, so it must check something real.
- Reality: policies are YAML in Git and get reviewed like code.
- Reality: Accepted only means the YAML was understood; Enforced means it is active.

**❌ Cons**

- Myth: once you have a gateway, every rule belongs in a policy.
- Myth: gateway defaults keep protecting a route even after the team adds its own policy.
- Myth: policies are console settings that nobody needs to review.
- Myth: if oc apply succeeds, the policy is working.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No gateway default | A new route goes live wide open | Add a deny all default on the Gateway |
| Rate limiting per IP for partners | Partners behind one proxy share a bucket | Count per key with auth.identity |
| Using overrides for everyday rules | Teams cannot tune their own limits | Use defaults; keep overrides for hard caps |
| Committing API keys in Secret YAML | Keys leak through Git history | Create keys from a vault or sealed secrets |
| Not reading policy status | A policy with a wrong targetRef protects nothing | Check Accepted and Enforced after every apply |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an API policy? | A declarative rule the gateway enforces without code changes: auth, limits, TLS, headers |
| How does a policy find its target? | targetRef to a Gateway or HTTPRoute, the policy attachment pattern |
| Defaults versus overrides? | Defaults fill gaps on routes; overrides win over route policies |
| How do you rate limit per partner? | Authenticate first, then count by identity, not by IP |
| How do you stop a route going live without auth? | Deny all default on the Gateway plus an audit of uncovered routes |

#### A weak answer and a strong one

> API policies are security settings we configure on the gateway.

> An API policy is a rule like authentication or a rate limit that the gateway enforces outside the service code. On OpenShift we used Connectivity Link, where AuthPolicy and RateLimitPolicy attach to a Gateway or HTTPRoute through targetRef. The platform team set a deny all default and a safety net limit on the Gateway, and each team wrote route policies with API keys per partner and a per partner counter. After that, a new route without rules returned 403 instead of leaking data.

The strong answer names the real objects, explains how defaults protect new routes, and ends with a result an interviewer can probe.

---

## 11. Try This Today

You can try policy attachment for free on your laptop in about an hour.

- **Make a cluster:** create a kind cluster and follow the Kuadrant getting started guide, which installs Gateway API, a gateway provider and the Kuadrant operator.
- **Deploy a sample:** deploy the Toystore sample app from the Kuadrant docs with its Gateway and HTTPRoute.
- **Add a default:** attach a deny all AuthPolicy to the Gateway and confirm the route returns 403.
- **Add route rules:** write an API key AuthPolicy and a RateLimitPolicy of 5 per 10 seconds on the HTTPRoute, then count 200, 401 and 429 answers with the curl loop above.

---

## 12. Key Takeaways

- An API policy is a declarative rule, enforced by the gateway, that keeps edge concerns out of service code.
- In Connectivity Link, AuthPolicy and RateLimitPolicy attach to a Gateway or HTTPRoute through targetRef.
- Gateway defaults protect routes with no policy; overrides win over route policies and are for hard caps.
- Authenticate first, then rate limit per identity, so partners do not share one IP bucket.
- Always check the Accepted and Enforced conditions, and audit routes without an AuthPolicy.
- Next up is **API lifecycle**, which follows an API from its first design to its retirement and shows what changes at each stage.
