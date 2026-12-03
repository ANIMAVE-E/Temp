# Wildcard routes

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-wildcard-routes

Reyansh was the only platform engineer at a SaaS startup in Jaipur that builds online stores for small sellers: handloom weavers, pickle makers, jewellery shops. Each seller got an address like `ravi-handloom.shops.example.in`. All 1,200 stores were served by the same `storefront` app on OpenShift, but every store had its own Route, created by hand from a ticket.

The sales team was signing up about 40 sellers a day, and each new seller waited around 6 hours for the route. Twice a month someone made a typo in a host name, and a seller's launch post on Instagram pointed to an error page. The router was carrying 1,214 nearly identical routes, and every new one meant another config change and reload. Reyansh wanted a setup where a new seller's store worked the moment the signup form was submitted, with zero tickets. The answer was a single **wildcard route**.

![Map of this topic. A black header node, Wildcard routes, points to six parts. One route, many hosts, using wildcardPolicy Subdomain. Turning wildcards on, an Ingress Controller setting. DNS and certificate, a wildcard record and certificate. Matching rules, exact wins and one level only. Namespace ownership, who owns the subdomain. And interview questions, what they really ask.](../images/openshift-wildcard-routes/1796025559384-907435709.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Wildcard Route Is

> 💡 **In one line**
> 
> A wildcard route is an OpenShift Route with `wildcardPolicy: Subdomain`, which makes the router send every host one level under the route's domain, such as `*.shops.example.in`, to the same Service, while keeping the original Host header so the app can tell the hosts apart.

A normal route matches exactly one host name. A wildcard route takes the host you give it, for example `wildcard.shops.example.in`, drops the first label, and claims the whole subdomain `shops.example.in`. The first label is just a placeholder. Many teams literally use the word `wildcard` there so nobody mistakes it for a real store.

Wildcard routes suit multi tenant SaaS, preview environments like `pr-482.preview.example.in`, and any case where new host names appear faster than humans can create routes.

> One route, one certificate, one DNS record, and every new tenant works on day zero.

---

## 2. How a Request Finds the Right Store

![Request path for a wildcard route from top to bottom. A shopper's browser opens a seller store address such as ravi-handloom.shops.example.in. A wildcard DNS record for *.shops points to the router. The router, in yellow, finds no exact route but the wildcard matches. It sends the request to the storefront Service, one set of pods. The app, in black, reads the Host header and loads the right seller.](../images/openshift-wildcard-routes/1796025560307-300830611.png)

*The router only picks the Service. Picking the seller is the app's job, based on the Host header.*

- **DNS:** a single wildcard record sends every name under `shops.example.in` to the router's load balancer.
- **Router:** HAProxy checks exact host routes first. If none matches, it checks wildcard routes for the parent domain.
- **Host header:** the router passes the original `Host` unchanged, so the pod sees `ravi-handloom.shops.example.in`.
- **App:** the storefront code looks up the seller by host name and renders that store. Unknown hosts should get a friendly 404 page from the app.

A wildcard route does not help when a seller brings a completely different domain, such as `www.ravihandloom.in`. That host is not under `shops.example.in`, so it still needs its own exact route, its own certificate and a DNS record that the seller controls. Reyansh planned for both: the wildcard handles the thousands of free subdomains, and the few premium sellers with their own domains get exact routes created by the signup automation.

---

## 3. Turning Wildcards On in the Ingress Controller

Wildcard routes are off by default. The default Ingress Controller has `routeAdmission.wildcardPolicy: WildcardsDisallowed`, so if a developer creates a wildcard route, the API accepts the object but the router refuses to serve it. Reyansh saw this first.

```bash
oc get route storefront -n storefront-prod \
  -o jsonpath='{.status.ingress[0].conditions[0].reason}{": "}{.status.ingress[0].conditions[0].message}{"\n"}'
```

```plaintext
RouteNotAdmitted: wildcard routes are not allowed
```

A cluster administrator has to allow them. This is a cluster wide decision, because it applies to every namespace served by that Ingress Controller.

```bash
oc patch ingresscontroller/default -n openshift-ingress-operator \
  --type=merge \
  -p '{"spec":{"routeAdmission":{"wildcardPolicy":"WildcardsAllowed"}}}'
oc get ingresscontroller/default -n openshift-ingress-operator \
  -o jsonpath='{.spec.routeAdmission}{"\n"}'
```

*Needs cluster admin rights. The ingress operator rolls out new router pods with the change.*

```plaintext
ingresscontroller.operator.openshift.io/default patched
{"wildcardPolicy":"WildcardsAllowed"}
```

> **Note**
> 
> Some teams keep the default Ingress Controller strict and create a separate Ingress Controller just for tenant domains, with wildcards allowed only there. That limits who can claim a whole subdomain.

---

## 4. Creating the Wildcard Route

The storefront app serves HTTP on port 8080 behind a Service port named `http`, so Reyansh used an edge route with a wildcard certificate for `*.shops.example.in`.

```bash
oc create route edge storefront \
  --service=storefront \
  --port=http \
  --hostname=wildcard.shops.example.in \
  --wildcard-policy=Subdomain \
  --cert=shops-wildcard.crt \
  --key=shops-wildcard.key \
  --insecure-policy=Redirect \
  -n storefront-prod
oc get route storefront -n storefront-prod
```

*`--wildcard-policy=Subdomain` is the only flag that makes this different from a normal edge route.*

On an OpenShift 4.18 cluster the output looks like this:

```plaintext
route.route.openshift.io/storefront created
NAME         HOST/PORT                   PATH   SERVICES     PORT   TERMINATION     WILDCARD
storefront   wildcard.shops.example.in          storefront   http   edge/Redirect   Subdomain
```

In Git, the route looks like this. The `certificate` and `key` fields under `tls` hold PEM text and are left out here for space; keep private keys out of Git and fill them from a secret store or your certificate tooling.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: storefront
  namespace: storefront-prod
spec:
  host: wildcard.shops.example.in
  wildcardPolicy: Subdomain
  to:
    kind: Service
    name: storefront
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*storefront-route.yaml*

---

## 5. DNS and the Wildcard Certificate

The router can only match hosts that reach it. That needs one wildcard DNS record pointing at the router's load balancer. On AWS, find the load balancer name first.

```bash
oc get svc router-default -n openshift-ingress \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}{"\n"}'
```

```plaintext
a3f9c1d27b8e44a6b0d5e2c91f7a6b30-1849203376.ap-south-1.elb.amazonaws.com
```

Reyansh created a CNAME record for `*.shops.example.in` pointing at that name, then checked a random seller name from a laptop.

```bash
dig +short any-new-seller.shops.example.in
```

```plaintext
a3f9c1d27b8e44a6b0d5e2c91f7a6b30-1849203376.ap-south-1.elb.amazonaws.com.
13.234.118.42
3.110.57.201
```

The certificate must also be a wildcard, `*.shops.example.in`. Let's Encrypt issues wildcard certificates only through the DNS-01 challenge, so automation such as cert-manager needs API access to your DNS provider. A wildcard certificate covers exactly one level, the same rule the router follows.

---

## 6. Matching Rules You Must Know

![How the router picks a route for an incoming host, from top to bottom. First question, in yellow: is there an exact route for this host? If yes, use that route, because exact always wins. If no, second question in yellow: is the host one label under a wildcard subdomain? If yes, use the wildcard route, shown in black, with the Host header kept. If no, there is no match and the router returns 503, shown in grey.](../images/openshift-wildcard-routes/1796025561087-199407766.png)

*Exact routes beat wildcard routes, and a wildcard only covers one level.*

| Request host | Served by | Why |
|---|---|---|
| ravi-handloom.shops.example.in | Wildcard route storefront | One label under shops.example.in |
| api.shops.example.in (with its own route) | The exact api route | Exact host routes always win |
| shops.example.in | Not the wildcard | The bare domain is not under itself |
| a.b.shops.example.in | No route, 503 | Two labels deep; the wildcard covers one level only |
| wildcard.shops.example.in | Wildcard route storefront | Just another host one level under |

Look closely at the two level row. A DNS wildcard record does answer for `a.b.shops.example.in`, so the request reaches the router, but the router has no route for it and returns its standard 503 page. The certificate would not match either.

```bash
curl -sk -o /dev/null -w '%{http_code}\n' https://a.b.shops.example.in/
```

```plaintext
503
```

---

## 7. Namespace Ownership: Who Owns the Subdomain

A wildcard route claims a whole subdomain, so OpenShift guards it. The Ingress Controller setting `routeAdmission.namespaceOwnership` controls this.

- **Strict (default):** the namespace that holds the wildcard route owns the subdomain. Routes from other namespaces for hosts inside `shops.example.in` are rejected, and when two namespaces compete, the oldest claim wins.
- **InterNamespaceAllowed:** other namespaces may create specific host routes inside a subdomain that a wildcard in another namespace already covers.

Reyansh kept Strict. When a developer later tried to add `offers.shops.example.in` from a different namespace, the route was not admitted, and the team moved it into `storefront-prod` instead. That is exactly the protection you want, because otherwise any project could quietly take over a tenant's host name.

---

## 8. Reyansh's Fix, Step by Step

1. **Ask for wildcards:** the cluster admin patched the default Ingress Controller to `WildcardsAllowed`.
2. **Get the certificate:** issued `*.shops.example.in` through DNS-01 validation.
3. **Add DNS:** created one CNAME for `*.shops.example.in` to the router load balancer.
4. **Create the route:** added the edge wildcard route with `--wildcard-policy=Subdomain`.
5. **Teach the app:** the storefront already looked up sellers by Host header, so only an unknown host 404 page was added.
6. **Test and clean up:** checked several sellers with a script, then deleted the old per seller routes in batches.

```bash
#!/usr/bin/env bash
set -euo pipefail
for seller in ravi-handloom meera-pickles test-seller; do
  code=$(curl -s -o /dev/null -w '%{http_code}' "https://${seller}.shops.example.in/healthz")
  printf '%-16s %s\n' "$seller" "$code"
done
```

*check-sellers.sh: checks that a few store hosts all reach the app.*

```plaintext
ravi-handloom    200
meera-pickles    200
test-seller      200
```

Route count dropped from 1,214 to 3. A seller who signed up at 4:12 PM shared a working store link at 4:13 PM, and the route tickets stopped completely.

> 💡 **What changed**
> 
> Reyansh moved the knowledge of which store is which out of the router and into the app, where the seller data already lived. The router only needed to know that every host under one domain belongs to one Service.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the API accepts the route, but the router serves it only if the Ingress Controller allows wildcards.
- Reality: exact host routes still win, so special hosts can get their own route.
- Reality: it covers exactly one level, like a wildcard certificate.
- Reality: Strict namespace ownership stops other projects from claiming hosts in the subdomain.

**❌ Cons**

- Myth: creating the route object is enough.
- Myth: a wildcard route swallows every host in the domain.
- Myth: *.shops also covers a.b.shops.
- Myth: any namespace can grab a tenant's host name.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the Ingress Controller setting | Route shows RouteNotAdmitted | Set wildcardPolicy WildcardsAllowed first |
| Using a single host certificate | Browsers warn on every other tenant host | Use a *.subdomain certificate |
| No wildcard DNS record | New hosts do not resolve at all | Add one wildcard record to the router |
| App ignores the Host header | Every tenant sees the same store | Look up the tenant by host in the app |
| Expecting two level names to work | Router returns 503 | Keep tenant names one label deep |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a wildcard route? | wildcardPolicy Subdomain, one route serving all hosts one level under a domain |
| Why is my wildcard route not working? | Ingress Controller WildcardsDisallowed by default, RouteNotAdmitted status |
| Exact route and wildcard both match. Which wins? | The exact host route |
| What else do you need besides the route? | Wildcard DNS record and a wildcard certificate |
| How do you stop teams claiming each other's hosts? | Strict namespace ownership, or a separate Ingress Controller |

#### A weak answer and a strong one

> A wildcard route lets you use a star in the host name so all subdomains work.

> You set wildcardPolicy to Subdomain on a route like wildcard.shops.example.in, and the router serves every host one level under shops.example.in. It only works if the Ingress Controller allows wildcards, and it needs a wildcard DNS record and a wildcard certificate. Exact routes still win, and Strict namespace ownership keeps the subdomain with one namespace. I used it to replace about 1,200 per tenant routes with one.

The strong answer covers the field, the cluster setting, the supporting DNS and TLS, and the matching rules, then ends with real impact.

---

## 11. Try This Today

Use OpenShift Local (CRC), which is free and gives you cluster admin rights. Shared sandboxes do not let you change the Ingress Controller.

- **Allow wildcards:** run the `oc patch ingresscontroller/default` command from section 3 as `kubeadmin`.
- **Deploy an app:** `oc new-app --name=hello registry.access.redhat.com/ubi9/httpd-24`.
- **Create the route:** `oc expose service hello --hostname=wildcard.demo.apps-crc.testing --wildcard-policy=Subdomain`.
- **Test hosts:** curl `http://one.demo.apps-crc.testing` and `http://two.demo.apps-crc.testing`; both reach the app. Then try `http://a.b.demo.apps-crc.testing` and watch it fail.
- **Undo:** set the policy back to `WildcardsDisallowed` and check the route status again.

---

## 12. Key Takeaways

- A wildcard route uses wildcardPolicy Subdomain to serve every host one level under a domain.
- The default Ingress Controller disallows wildcards; a cluster admin must set WildcardsAllowed.
- You also need a wildcard DNS record and a wildcard certificate.
- Exact host routes beat wildcard routes, and a wildcard covers only one level.
- Strict namespace ownership keeps a subdomain inside one namespace.
- Next up is **Route annotations**, which shows how annotations tune timeouts, load balancing, rate limits and headers on each route.
