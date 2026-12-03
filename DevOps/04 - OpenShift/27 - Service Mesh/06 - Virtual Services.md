# Virtual Services

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-virtual-services

Harsh was a DevOps engineer at an edtech company in Noida that ran online fee collection for about 900 schools. Everything lived in one PHP monolith called `portal` on OpenShift. The team had just rebuilt fee payments as a separate `fees` service, and Harsh's job was to send `/api/fees/` traffic to it through the OpenShift Service Mesh ingress gateway, while everything else kept going to the monolith.

Harsh wrote a VirtualService on a Tuesday afternoon, tested the home page and went home. The home page was fine. But the new service expected paths like `/v1/pay`, and the gateway was passing `/api/fees/pay` through unchanged. Every fee payment returned 404. It was the last day for second term fees, and over 35 minutes about 2,300 parents saw an error page while trying to pay instalments averaging ₹17,000. The school helplines were jammed until the evening.

The fix was one line, a `rewrite`. But the review showed Harsh did not really know how a VirtualService reads its rules, and that is what this lesson is about.

![Map of this topic. A black header node, Virtual Services, points to six parts. The idea, routing rules for a host, in yellow. Anatomy, hosts, gateways and http. Match order, first match wins, in yellow. Gateway or mesh, where rules apply. Checking it, analyze and proxy-config. Interview questions, what they really ask, in grey.](../images/openshift-virtual-services/1796031948593-369676113.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a VirtualService Is

> 💡 **In one line**
> 
> A VirtualService is an Istio resource that holds an ordered list of routing rules for one or more hosts, telling the Envoy proxies how to match each request and where to send it, with optional rewrites, redirects, timeouts, retries and weights.

A Kubernetes Service says "these pods are behind this name". A VirtualService says "when a request for this name arrives, look at its path, headers or port, and decide what to do". The VirtualService does not replace the Service. It sits in front of it and adds rules.

In OpenShift Service Mesh 3, VirtualServices use `apiVersion: networking.istio.io/v1`, the same as upstream Istio. istiod turns each one into Envoy route configuration and pushes it to every proxy that needs it: the sidecars inside the mesh, the ingress gateway, or both.

---

## 2. Anatomy of a VirtualService

Here is the VirtualService Harsh ended up with. It handles all public traffic for `api.vidyakart.example.com` at the ingress gateway.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: api
  namespace: portal
spec:
  hosts:
    - api.vidyakart.example.com
  gateways:
    - edge/public-gw
  http:
    - name: fees
      match:
        - uri:
            prefix: /api/fees/
      rewrite:
        uri: /v1/
      timeout: 5s
      route:
        - destination:
            host: fees.payments.svc.cluster.local
            port:
              number: 8080
    - name: mobile-search
      match:
        - uri:
            prefix: /api/search
          headers:
            x-app-version:
              regex: '3\..*'
      route:
        - destination:
            host: search.portal.svc.cluster.local
            port:
              number: 8080
    - name: old-login
      match:
        - uri:
            exact: /login.php
      redirect:
        uri: /login
        redirectCode: 301
    - name: everything-else
      route:
        - destination:
            host: portal.portal.svc.cluster.local
            port:
              number: 8080
```

*api-vs.yaml: four named rules, checked from top to bottom.*

- **hosts:** the names this VirtualService applies to. For gateway traffic it is the public host name. For traffic inside the mesh, use the full Service name such as `fees.payments.svc.cluster.local`.
- **gateways:** where the rules apply. `edge/public-gw` means the Gateway named public-gw in the edge namespace. Leaving the field out means the reserved value `mesh`, which is all sidecars.
- **http:** an ordered list of HTTP rules. There are also `tcp` and `tls` lists for non HTTP traffic.
- **name:** an optional label for each rule. It shows up in proxy config and makes debugging much easier, so always set it.
- **route.destination:** a real Service host, with the port. A `subset` can be added here when a DestinationRule defines versions.

---

## 3. How Rules Are Matched

Envoy checks the `http` rules in the order you wrote them and uses the **first rule that matches**. A rule without a `match` block matches everything, so it must always be last.

![How one request is matched, top to bottom. The request, GET /api/fees/pay, shown in black, reaches rule 1, fees, in yellow, which asks whether the path has the prefix /api/fees/. If yes, the path is rewritten to /v1/pay and sent to the fees service. If no, the request goes to rule 2, mobile search, which checks the path and a header. If yes, it goes to the search service for app version 3.x. If no, it reaches the last rule with no match conditions, a catch all to portal, shown in grey.](../images/openshift-virtual-services/1796031949484-934920854.png)

*Rules are checked in order, and the first match wins. A catch all rule belongs at the bottom.*

Inside one rule, the logic works like this.

- **Inside one match entry:** all conditions must be true. In `mobile-search`, the path prefix *and* the header must both match.
- **Between match entries:** any entry can match. Two separate `- uri:` items in the same `match` list mean one *or* the other.

| Match field | Example | What it checks |
|---|---|---|
| uri.exact | exact: /login.php | The whole path, nothing more or less |
| uri.prefix | prefix: /api/fees/ | The path starts with this text |
| uri.regex | regex: '/api/v[0-9]+/.*' | An RE2 regular expression on the full path |
| headers | x-app-version with regex 3\..* | A request header, using exact, prefix or regex |
| queryParams | beta with exact: "true" | A query string parameter |
| method | exact: POST | The HTTP method |
| sourceLabels | app: frontend | Labels of the calling pod, for mesh traffic |

> **Note**
> 
> Prefix matching is plain text. `prefix: /api/fees` without the trailing slash also matches `/api/feesreport`. Add the slash when you mean a folder.

---

## 4. Rewrites, Redirects and Direct Responses

A rule can do more than pick a destination.

| Action | Field | What the client sees |
|---|---|---|
| Rewrite | rewrite.uri, rewrite.authority | Nothing. The proxy changes the path or host before forwarding |
| Redirect | redirect.uri, redirectCode | A 301 or 302 with a new Location |
| Direct response | directResponse.status, body | A fixed reply from the proxy, no backend called |
| Header changes | headers.request, headers.response | Headers set, added or removed on the way |
| Delegate | delegate.name, namespace | Nothing. Another team's VirtualService handles that path |

With a prefix match, `rewrite.uri` replaces only the matched prefix. So `/api/fees/pay?id=42` becomes `/v1/pay?id=42`. This was the one line Harsh's first version was missing.

A direct response is useful for planned holds. During result day, the team served a fixed message for an hour before results went live, without touching the app.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: results-hold
  namespace: portal
spec:
  hosts:
    - results.vidyakart.example.com
  gateways:
    - edge/public-gw
  http:
    - name: hold
      match:
        - uri:
            prefix: /
      directResponse:
        status: 503
        body:
          string: "Results will be published at 6 PM. Please check again then."
```

*The gateway answers every request for results.vidyakart.example.com with a 503 and a short message.*

---

## 5. Gateway Traffic and Mesh Traffic

The `gateways` field decides which proxies receive a VirtualService. This is the field people get wrong most often.

| gateways value | Applies to | Typical hosts |
|---|---|---|
| Not set | All sidecars in the mesh | fees.payments.svc.cluster.local |
| edge/public-gw | Only the ingress gateway behind that Gateway | api.vidyakart.example.com |
| edge/public-gw and mesh | The gateway and all sidecars | A host used from outside and inside |

Harsh's `api` VirtualService only affects the gateway. When the `portal` monolith calls `fees` from inside the cluster, those calls go through portal's sidecar, so they need their own rules.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: fees-internal
  namespace: payments
spec:
  hosts:
    - fees.payments.svc.cluster.local
  gateways:
    - mesh
  http:
    - name: default
      timeout: 5s
      route:
        - destination:
            host: fees.payments.svc.cluster.local
            port:
              number: 8080
```

*fees-internal.yaml: the same 5 second timeout for calls made inside the mesh.*

In Service Mesh 3 the ingress gateway is not created for you. You deploy it yourself with gateway injection or the Kubernetes Gateway API, and an OpenShift Route or a load balancer Service sends traffic to it. The Gateways lesson later in this module covers that.

---

## 6. Checking a VirtualService Works

Three checks catch nearly every mistake before users do. First, let istioctl look for broken references.

```bash
istioctl analyze -n portal
```

```plaintext
Error [IST0101] (VirtualService portal/api) Referenced host not found: "fees.payment.svc.cluster.local"
Error: Analyzers found issues when analyzing namespace: portal.
See https://istio.io/v1.26/docs/reference/config/analysis for more information about causes and resolutions.
```

This is the output for a typo in the namespace, payment instead of payments. After fixing it, the command prints a line saying no validation issues were found.

Second, ask the gateway proxy which routes it actually has. On a Service Mesh 3 cluster the output looks like this; names will differ.

```bash
istioctl proxy-config routes deploy/public-gw -n edge
```

```plaintext
NAME          VHOST NAME                       DOMAINS                       MATCH            VIRTUAL SERVICE
http.8080     api.vidyakart.example.com:80     api.vidyakart.example.com     /api/fees/*      api.portal
http.8080     api.vidyakart.example.com:80     api.vidyakart.example.com     /api/search*     api.portal
http.8080     api.vidyakart.example.com:80     api.vidyakart.example.com     /login.php       api.portal
http.8080     api.vidyakart.example.com:80     api.vidyakart.example.com     /*               api.portal
```

The rows appear in rule order, and the last one, `/*`, is the catch all. If your rule is missing here, the gateway never received it. Check the `gateways` field and the host.

Third, call every path from outside with a tiny smoke test.

```bash
#!/usr/bin/env bash
set -euo pipefail
BASE="${1:-https://api.vidyakart.example.com}"
for path in /api/fees/health /api/search/health /login.php /health; do
  code=$(curl -s -o /dev/null -w "%{http_code}" "$BASE$path")
  printf "%-22s %s\n" "$path" "$code"
done
```

*smoke.sh: prints the status code for each important path.*

```plaintext
/api/fees/health       200
/api/search/health     200
/login.php             301
/health                200
```

---

## 7. Harsh's Migration, Done Properly

Two weeks later the team moved fee receipts out of the monolith too. This time Harsh followed a checklist.

![The release flow in two rows. First row: write the rules, with rewrite and order. Then istioctl analyze with no errors. Then test in staging, in yellow, with curl on every path. Second row: apply at the gateway at 11 AM, a quiet hour. Then watch 404 and 5xx per route name, in yellow. Finally the monolith fees code is switched off, shown in black.](../images/openshift-virtual-services/1796031950590-845403958.png)

*Every route change goes through analyze, a staging smoke test and a watched rollout.*

1. **Write the rule:** a new `receipts` rule with prefix `/api/fees/receipts/` and rewrite `/v1/receipts/`, placed *above* the general `fees` rule so the longer prefix matches first.
2. **Analyze:** `istioctl analyze -n portal` in the pipeline, which fails the build on any error.
3. **Staging test:** the smoke script ran against staging with the new receipts path added. All codes matched.
4. **Apply at a quiet hour:** 11 AM, when about 40 payments a minute come in instead of 400 on deadline evenings.
5. **Watch:** Kiali and Grafana showed 404 and 5xx counts for the receipts route. Both stayed at zero for an hour.
6. **Clean up:** the receipts code was removed from the monolith a week later.

On the next fee deadline, 31,000 payments went through the new service with no routing errors.

> 💡 **What changed**
> 
> The YAML was not much longer. What changed was that Harsh treated route order and rewrites as code: named rules, specific prefixes above general ones, analyze in the pipeline and a smoke test for every path before real parents hit it.

---

## 8. Common Myths

**✅ Pros**

- Reality: Envoy uses the first matching rule in file order, not the most specific one.
- Reality: a VirtualService bound to a gateway does nothing for calls between pods in the mesh.
- Reality: a rewrite is invisible to the client; a redirect makes the client send a new request.
- Reality: the VirtualService adds rules in front of a Service; the Service is still needed.

**❌ Cons**

- Myth: Istio picks the most specific matching rule automatically.
- Myth: one VirtualService for a host covers gateway and internal traffic.
- Myth: rewrite and redirect are two names for the same thing.
- Myth: once you have a VirtualService you can delete the Kubernetes Service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Catch all rule placed first | Every request goes to the monolith | Keep the rule without match at the bottom |
| New service expects another path, no rewrite | 404 for every request on that route | Add rewrite.uri and test the real path |
| Prefix without a trailing slash | Matches paths you did not mean | Use /api/fees/ for a folder |
| Short host names in hosts | The rule binds to the wrong namespace or nothing | Use full names like fees.payments.svc.cluster.local |
| Two VirtualServices for the same host in the mesh | Only one takes effect, and it is unclear which | One VirtualService per host, or use delegate; run istioctl analyze |

---

## 10. Interview Questions on This Topic

VirtualService questions usually test rule order and where the rules apply.

| Question | What a strong answer includes |
|---|---|
| What is a VirtualService? | Ordered routing rules for hosts, turned into Envoy routes by istiod |
| How are rules evaluated? | Top to bottom, first match wins, AND inside a match entry, OR between entries |
| What does the gateways field do? | Binds rules to a Gateway, to mesh sidecars, or to both |
| Rewrite versus redirect? | Rewrite changes the request in the proxy; redirect returns 301 or 302 to the client |
| How do you debug a route that does not work? | istioctl analyze, proxy-config routes on the right proxy, curl each path |

#### A weak answer and a strong one

> A VirtualService routes traffic to services in Istio. You put the paths in it and Istio sends them to the right place.

> A VirtualService is an ordered list of rules for one or more hosts. Envoy uses the first matching rule, so I put specific prefixes first and the catch all last. The gateways field decides whether the rules run on the ingress gateway, on sidecars or both. When we split fees out of a monolith, a missing rewrite caused 404s, so now every change runs istioctl analyze in the pipeline and a curl smoke test on each path, and I check proxy-config routes on the gateway.

The strong answer covers order, scope and a real way to verify, and admits a real mistake.

---

## 11. Try This Today

You can practise every rule type on a laptop for free in about an hour.

- **Set up:** create a kind cluster, install upstream Istio with `istioctl install --set profile=demo -y` and deploy the Bookinfo sample with its gateway from the samples folder.
- **Route by header:** write a VirtualService that sends requests with header `end-user: jason` to reviews v2 and everyone else to v1, as in the Istio request routing task.
- **Break the order:** move the catch all rule to the top, apply it and watch the header rule stop working. Run `istioctl proxy-config routes` on productpage to see why.
- **Rewrite and redirect:** add a rule that redirects `/old` to `/productpage` with a 301, and check it with `curl -sI`.

---

## 12. Key Takeaways

- A VirtualService is an ordered list of routing rules for one or more hosts, enforced by Envoy proxies.
- Rules are checked top to bottom and the first match wins, so specific rules go first and the catch all goes last.
- The gateways field decides whether rules apply at the ingress gateway, on mesh sidecars or both.
- Rewrites change the request inside the proxy; redirects and direct responses answer the client directly.
- istioctl analyze, proxy-config routes and a curl smoke test catch most mistakes before users do.
- Next up is **Destination Rules**, which define subsets, load balancing, connection limits and TLS for the destinations your VirtualServices pick.
