# Custom domains

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-domains

Ayaan was a DevOps engineer at a direct to consumer clothing brand in Jaipur. The online store ran on OpenShift, and for months it lived at an address only engineers ever saw: `storefront-shop.apps.prod.ocp.example.com`. For the Diwali sale, marketing wanted the real brand address, `shop.example.com`, printed on every banner and sent in an email to 1.8 lakh customers at 8 PM.

At 7:50 PM someone in the marketing team added a DNS record pointing `shop.example.com` at the cluster. The email went out. Customers who clicked the link saw a grey page that said *Application is not available*. Those who got past that on another path saw a browser warning that the certificate was not valid for this site. For 42 minutes the store lost orders, roughly ₹3.5 lakh by the finance team's estimate, while Ayaan worked out that DNS was only one of three pieces a custom domain needs.

![Map of this topic. A black header node reads Custom domains and points to six parts. Default vs custom, the apps domain. TLS for your name, certs that match. DNS records, CNAME, ALIAS and apex. At work, Ayaan's sale launch. Route spec.host, claiming a host name. And interview questions, what they really ask.](../images/openshift-custom-domains/1796025439669-626788847.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom Domain Means in OpenShift

> 💡 **In one line**
> 
> A custom domain is a host name you own, like shop.example.com, that you put in a Route's spec.host, point at the cluster's router through DNS and protect with a TLS certificate for that exact name, so users never see the cluster's default apps domain.

Every OpenShift cluster has an **ingress domain**, usually something like `apps.prod.ocp.example.com`. When you create a route without a host, OpenShift generates one in the pattern `ROUTE-NAMESPACE.INGRESS_DOMAIN`. A wildcard DNS record for `*.apps.prod.ocp.example.com` already points at the router, and a wildcard certificate covers it, so generated hosts just work.

A custom domain sits outside that wildcard. The cluster does not own your DNS zone and does not have a certificate for your name. So three things must line up: the route must claim the host, DNS must send the name to the router, and TLS must present a certificate that matches the name.

```bash
oc get ingresses.config/cluster -o jsonpath='{.spec.domain}{"\n"}'
oc -n shop get route storefront -o jsonpath='{.spec.host}{"\n"}'
```

*The first command shows the cluster's ingress domain. The second shows the generated host of an existing route.*

On an OpenShift 4 cluster on AWS the output looks like this; your domain will differ.

```plaintext
apps.prod.ocp.example.com
storefront-shop.apps.prod.ocp.example.com
```

---

## 2. How a Request Finds Your Route

The router does not care how a request arrived. It only looks at the host name the client asked for: the HTTP `Host` header for plain HTTP, and the TLS SNI name for HTTPS. If any admitted route has that host, traffic goes there. If none does, the router returns its built in 503 page, which is exactly what Ayaan's customers saw.

![Request flow in two rows. First row: the browser asks for shop.example.com, your DNS, highlighted in yellow, has a CNAME to the router, and the cloud load balancer sits in front of the routers. Second row: the HAProxy router, highlighted in yellow, reads the Host header or SNI name, the Route whose spec.host matches is selected, and traffic reaches the Service and pods of the storefront app, shown in black.](../images/openshift-custom-domains/1796025440701-635761777.png)

*DNS only gets the request to the router. The route's host decides where it goes next.*

- **DNS:** turns `shop.example.com` into the address of the load balancer in front of the router pods.
- **Load balancer:** on cloud installs, a Service of type LoadBalancer named `router-default` in `openshift-ingress`.
- **Router:** matches the requested name against every admitted route's `spec.host`.
- **Route:** sends the request to its Service, which picks a ready pod.

---

## 3. Claiming the Host on a Route

Ayaan's first missing piece was the route itself. The only route for the store still had the generated host, so the router had no idea that `shop.example.com` belonged to it.

```bash
oc -n shop expose service storefront --name=storefront-www --hostname=shop.example.com
oc -n shop get route storefront-www
```

*Create a plain HTTP route with a custom host. Most production routes use TLS, shown in the next section.*

```plaintext
route.route.openshift.io/storefront-www exposed
NAME             HOST/PORT          PATH   SERVICES     PORT   TERMINATION   WILDCARD
storefront-www   shop.example.com          storefront   http                 None
```

Each host and path pair can belong to only one route in the cluster. If a route in another namespace already claimed `shop.example.com`, the older route wins and the new one is not admitted. You can see this in the route status.

```bash
oc -n shop-staging get route storefront-www -o jsonpath='{.status.ingress[0].conditions[0]}{"\n"}'
```

*Check whether the router admitted the route.*

```plaintext
{"lastTransitionTime":"2026-11-03T14:20:11Z","message":"route storefront-www already exposes shop.example.com and is older","reason":"HostAlreadyClaimed","status":"False","type":"Admitted"}
```

> **Note**
> 
> Setting your own host needs the routes/custom-host permission. The default admin and edit roles include it, but a restricted custom role might not, so a user can create routes with generated hosts and still be refused a custom one.

---

## 4. Pointing DNS at the Router

The second piece is DNS. The safest target is not an IP address, because cloud load balancer IPs can change. Each admitted route reports a stable name to point at, called `routerCanonicalHostname`.

```bash
oc -n shop get route storefront-www -o jsonpath='{.status.ingress[0].routerCanonicalHostname}{"\n"}'
oc -n openshift-ingress get service router-default -o jsonpath='{.status.loadBalancer.ingress[0].hostname}{"\n"}'
```

*The first name is the router's canonical host name. The second is the AWS load balancer behind it.*

```plaintext
router-default.apps.prod.ocp.example.com
a8f3c21d97b4e4c0f9d2e1b6a7c5d3e2-1534276890.ap-south-1.elb.amazonaws.com
```

In your DNS provider, create a CNAME record from `shop.example.com` to `router-default.apps.prod.ocp.example.com`. Because that name sits under the cluster's wildcard record, it follows the load balancer even if the load balancer changes. Then check it from your laptop.

```bash
dig +short shop.example.com
```

*dig follows the CNAME chain and prints each step.*

```plaintext
router-default.apps.prod.ocp.example.com.
a8f3c21d97b4e4c0f9d2e1b6a7c5d3e2-1534276890.ap-south-1.elb.amazonaws.com.
13.234.118.42
65.1.207.96
```

#### The apex domain problem

DNS rules do not allow a CNAME at the zone apex, the bare `example.com`, because the apex also holds SOA and NS records. Use your provider's alternative: an alias record in Amazon Route 53, an ALIAS or ANAME record at many providers, or CNAME flattening at Cloudflare. Many teams simply redirect the apex to `www` and put the route on `www.example.com`.

![Decision diagram. A yellow step asks: subdomain or apex? Look at the name. For a subdomain like shop.example.com, create a CNAME record to routerCanonicalHostname. For the apex example.com, use an ALIAS or ANAME record or CNAME flattening. Both paths lead to a yellow step, a TLS certificate for the exact name, and then to a black final node: route admitted, site live on your domain.](../images/openshift-custom-domains/1796025441546-571793266.png)

*Pick the DNS record type by the kind of name, then make sure TLS matches it.*

---

## 5. TLS for Your Own Name

The third piece, and the browser warning, came from TLS. The router's default certificate covers `*.apps.prod.ocp.example.com`. A browser asking for `shop.example.com` gets that certificate, sees the names do not match and stops the user. The route needs its own certificate for the custom name.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: storefront-custom
  namespace: shop
spec:
  host: shop.example.com
  to:
    kind: Service
    name: storefront
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
    certificate: |
      -----BEGIN CERTIFICATE-----
      REPLACE_WITH_CERTIFICATE
      -----END CERTIFICATE-----
    key: |
      -----BEGIN PRIVATE KEY-----
      REPLACE_WITH_PRIVATE_KEY
      -----END PRIVATE KEY-----
```

*storefront-custom.yaml: an edge route that serves its own certificate. In practice the PEM text comes from your certificate provider.*

```bash
oc -n shop create route edge storefront-custom \
  --service=storefront \
  --hostname=shop.example.com \
  --cert=shop.example.com.crt \
  --key=shop.example.com.key \
  --ca-cert=intermediate-ca.crt \
  --insecure-policy=Redirect
```

*The same route from the command line, reading certificate files from disk.*

```bash
curl -sI https://shop.example.com | head -3
openssl s_client -connect shop.example.com:443 -servername shop.example.com </dev/null 2>/dev/null | openssl x509 -noout -subject -ext subjectAltName
```

*Check the response and the certificate the router actually serves.*

Once the route serves the right certificate, the output looks like this; header values will differ.

```plaintext
HTTP/1.1 200 OK
content-type: text/html; charset=utf-8
set-cookie: 4f1c0d6a2b9e7f3a8c5d1e0b6a9f2c7d=7e3b1a9c0d2f5e8b4a6c1d9e3f7a2b5c; path=/; HttpOnly; Secure; SameSite=None
subject=CN=shop.example.com
X509v3 Subject Alternative Name: 
    DNS:shop.example.com
```

Pasting PEM text into YAML works, but certificates expire. The next topic shows how to issue and renew them automatically so nobody has to remember a date.

---

## 6. Default Host Versus Custom Domain

|  | Generated host | Custom domain |
|---|---|---|
| Example | storefront-shop.apps.prod.ocp.example.com | shop.example.com |
| DNS | Covered by the cluster's wildcard record | You add a CNAME or alias record |
| TLS certificate | Default wildcard certificate of the router | Your own certificate on the route or via automation |
| Who sets it | OpenShift, from route name and namespace | You, in spec.host, with routes/custom-host permission |
| Good for | Internal tools, test and staging apps | Customer facing apps and APIs |
| When the cluster is rebuilt | Names may change with the new domain | Names stay; only the DNS target moves |

---

## 7. Ayaan's Launch, Replayed Properly

For the New Year sale, Ayaan set up the next campaign domain a day early, in this order.

1. **Create the route first:** an edge route with `spec.host: sale.example.com` and a certificate for that name, kept in Git.
2. **Check admission:** the route status shows *Admitted: True* and the `routerCanonicalHostname`.
3. **Test before DNS:** `curl --resolve sale.example.com:443:13.234.118.42 https://sale.example.com/` sends the request straight to the load balancer IP with the right SNI and returns 200.
4. **Add DNS:** a CNAME to `router-default.apps.prod.ocp.example.com` with a low TTL such as 300 seconds.
5. **Verify from outside:** `dig +short` and a browser check from a phone on mobile data.
6. **Only then send the email.**

> 💡 **What changed**
> 
> DNS was never the whole job. A custom domain works only when the route claims the name, DNS points to the router's canonical name and the certificate matches. Testing with curl --resolve before touching DNS meant Ayaan saw any problem while customers could not.

The New Year email went to 2.1 lakh customers at 8 PM. Not one support ticket mentioned the site, and the sale page took its first order 40 seconds after the email landed.

---

## 8. Common Myths

**✅ Pros**

- Reality: DNS only gets traffic to the router; a route must also claim the host.
- Reality: the router's default certificate covers only the cluster's wildcard domain.
- Reality: point DNS at routerCanonicalHostname, not at load balancer IPs that can change.
- Reality: the apex needs an ALIAS, ANAME or flattened record, not a plain CNAME.

**❌ Cons**

- Myth: adding a DNS record is all a custom domain needs.
- Myth: OpenShift's HTTPS certificate will cover any name you point at it.
- Myth: an A record to the current load balancer IP is fine forever.
- Myth: you can CNAME example.com like any other name.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding DNS before the route | Users see the router's 503 page | Create and test the route first |
| No certificate for the custom name | Browsers show a name mismatch warning | Put a matching certificate on the route |
| A record to a load balancer IP | Site breaks when the cloud changes the IP | CNAME to routerCanonicalHostname |
| Same host on routes in two namespaces | The newer route shows HostAlreadyClaimed | Keep one owner per host and path |
| High TTL during a launch | A wrong record stays cached for hours | Use a low TTL, raise it once stable |

---

## 10. Interview Questions on This Topic

Custom domains come up in OpenShift and Kubernetes interviews as a practical "how would you go live" question.

| Question | What a strong answer includes |
|---|---|
| How do you serve an app on your own domain? | spec.host, DNS CNAME to the router, matching TLS certificate |
| What DNS target do you use? | routerCanonicalHostname, not load balancer IPs |
| Why might a browser warn on the custom domain? | Router served its default wildcard cert, which does not match |
| Why can't you CNAME the apex? | Apex holds SOA and NS; use ALIAS, ANAME or flattening |
| Route shows HostAlreadyClaimed. Why? | An older route in another namespace owns that host |

#### A weak answer and a strong one

> I would ask the DNS team to point our domain at the OpenShift cluster IP.

> I would create an edge route with spec.host set to our domain and a certificate for that name, confirm it is admitted, and test it with curl --resolve against the load balancer. Then I would add a CNAME to the route's routerCanonicalHostname with a low TTL. For the apex I would use an alias record or redirect it to www.

The strong answer covers all three pieces, uses a stable DNS target and tests before going live, which is exactly what interviewers want from someone who will touch production DNS.

---

## 11. Try This Today

Use OpenShift Local, free with a Red Hat developer account, or any lab cluster. You do not need to own a domain: the router only looks at the Host header, so you can fake one with curl.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc new-project domain-lab
oc new-app --image=ghcr.io/mccutchen/go-httpbin --name=httpbin
oc expose service httpbin
oc expose service httpbin --name=httpbin-custom --hostname=shop.example.test
ROUTER_HOST=$(oc get route httpbin -o jsonpath='{.spec.host}')
sleep 15
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: shop.example.test' "http://$ROUTER_HOST/get"
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: nothing.example.test' "http://$ROUTER_HOST/get"
```

*If the app gets no Service port, run oc expose deployment httpbin --port=8080 before the expose service lines.*

```plaintext
200
503
```

- **First curl:** reaches the router through the generated host, but asks for `shop.example.test`, which your custom route claims, so it gets 200.
- **Second curl:** asks for a name no route claims, so the router returns its 503 page.
- **Then try:** creating the same host in a second project and reading the HostAlreadyClaimed condition.

---

## 12. Key Takeaways

- A custom domain needs three pieces: spec.host on the route, DNS to the router and a matching certificate.
- The router picks a route by Host header or SNI name; unknown names get its 503 page.
- CNAME to routerCanonicalHostname; use ALIAS, ANAME or flattening at the apex.
- One host and path belongs to one route; the older route wins a conflict.
- Create and test the route with curl --resolve before changing DNS.
- Next up is **Certificates**, which covers how routes get, store and renew TLS certificates without manual work.
