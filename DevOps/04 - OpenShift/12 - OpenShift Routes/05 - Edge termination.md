# Edge termination

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-edge-termination-2

Diya was a DevOps engineer at a direct to consumer snacks brand in Bengaluru. The storefront ran on OpenShift at `order.example.in`, behind an edge route. During the Diwali sale the site was taking about 900 orders an hour, worth roughly ₹6 lakh. At 11:58 PM on the biggest night of the sale, checkout stopped. Browsers showed *Your connection is not private*, and the payment page would not load.

The cause took 18 minutes to find. A year earlier someone had pasted the certificate and key straight into the route by hand, and its `notAfter` time was 18:28 UTC on that exact day, which is 11:58 PM in India. Nobody had an alert. When Diya finally pasted a new certificate, a second problem showed up: some Android users still failed, because the intermediate certificate was missing. About ₹1.8 lakh of orders were lost that night. Diya's job the week after was to make sure edge certificates were checked, complete and renewed without anyone remembering a date.

![Map of this topic. A black header node, Edge termination, points to six parts. TLS ends at the router, with plain HTTP to the pod. Custom domain certificate, with certificate, key and chain. Checking a certificate with openssl before you paste it. Forwarded headers, what the app sees. Renewal and expiry, so it never breaks at midnight again. And interview questions, what they really ask.](../images/openshift-edge-termination-2/1796025664791-559986865.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Edge Termination Is

> 💡 **In one line**
> 
> Edge termination is a secured OpenShift route type, `tls.termination: edge`, where the router completes the TLS handshake with the client using the route's own certificate or the router's default one, decrypts the request, and sends it to the pod as plain HTTP.

Edge is the most common secured route because the app does not need to know anything about TLS. The pod keeps serving plain HTTP on a port like 8080, and all certificate handling sits in one place, the router. Since the router can read the decrypted HTTP request, every HTTP feature still works: path based routing, sticky cookies, timeouts, HSTS and forwarded headers.

The trade off is simple. Traffic between the router and the pod is not encrypted. Inside a cluster with network policies that is usually acceptable. When a compliance rule says traffic must stay encrypted all the way to the pod, you move to re-encrypt or passthrough instead.

> Edge termination puts the padlock at the front door of the cluster, not at every room inside it.

---

## 2. How an Edge Request Flows on a Custom Domain

A route on the cluster's apps domain can use the router's default wildcard certificate. A custom domain like `order.example.in` cannot, because the wildcard only covers `*.apps.<cluster domain>`. So two things are needed: DNS that sends the name to the router, and a certificate for that name on the route.

![Path of one edge request from top to bottom. A customer browser opens https order dot example dot in. A DNS CNAME points the name at router-default dot apps. The router on port 443, in yellow, picks the certificate by SNI. The router decrypts the request and adds X-Forwarded-Proto https, also yellow. The storefront pod, in black, receives plain HTTP on port 8080.](../images/openshift-edge-termination-2/1796025665431-122587996.png)

*The router picks the right certificate from the SNI host name, decrypts, and forwards plain HTTP.*

- **DNS:** create a CNAME from `order.example.in` to the router's canonical name, which `oc get route storefront -o jsonpath='{.status.ingress[0].routerCanonicalHostname}'` prints, for example `router-default.apps.prod.example.in`.
- **SNI:** the client sends the host name in its TLS ClientHello, and the router uses it to choose the certificate attached to the matching route.
- **Decryption:** the router finishes TLS, reads the HTTP request, applies the route's path and annotations, then forwards it.
- **Back to the pod:** the request reaches a pod IP from the Service endpoints, over plain HTTP.

---

## 3. Checking a Certificate Before You Paste It

Most edge outages come from a bad certificate, not a bad route. Diya made these three checks a rule before any certificate goes near the cluster. The outputs below are from OpenSSL 3 on a RHEL 9 jump host; your values will differ.

#### Does it cover the host, and when does it expire?

```bash
openssl x509 -in order.crt -noout -subject -enddate -ext subjectAltName
```

```plaintext
subject=CN=order.example.in
notAfter=Jan 18 23:59:59 2027 GMT
X509v3 Subject Alternative Name: 
    DNS:order.example.in, DNS:www.order.example.in
```

Browsers check the Subject Alternative Name list, not the CN. If your host is not in the SAN list, the certificate is wrong no matter what the subject says.

#### Does the key match the certificate?

```bash
openssl x509 -in order.crt -noout -pubkey | openssl sha256
openssl pkey -in order.key -pubout | openssl sha256
```

*Both commands print a hash of the public key. They must be identical. This works for RSA and EC keys.*

```plaintext
SHA2-256(stdin)= 4b1f0c9e7a2d63f58e01c4ab92d7e6f3150a8c4d2e9b7f61a03c5d8e2f4b9a17
SHA2-256(stdin)= 4b1f0c9e7a2d63f58e01c4ab92d7e6f3150a8c4d2e9b7f61a03c5d8e2f4b9a17
```

#### Is the chain complete?

```bash
openssl verify -untrusted chain.crt order.crt
```

```plaintext
order.crt: OK
```

If this prints an error such as *unable to get local issuer certificate*, the intermediate in `chain.crt` is missing or wrong. Desktop browsers often hide this by fetching the intermediate on their own; many Android apps and Java clients do not. That was exactly Diya's second failure.

---

## 4. Creating an Edge Route With Its Own Certificate

With the three checks passed, the route takes the certificate, the key and the chain as separate flags.

```bash
oc create route edge storefront \
  --service=storefront \
  --port=http \
  --hostname=order.example.in \
  --cert=order.crt \
  --key=order.key \
  --ca-cert=chain.crt \
  --insecure-policy=Redirect \
  -n shop-prod
oc get route storefront -n shop-prod
```

*`--ca-cert` carries the intermediate chain, which ends up in `spec.tls.caCertificate`.*

```plaintext
route.route.openshift.io/storefront created
NAME         HOST/PORT          PATH   SERVICES     PORT   TERMINATION     WILDCARD
storefront   order.example.in          storefront   http   edge/Redirect   None
```

In YAML the same route looks like this. The PEM blocks are shortened here; in a real file they hold the full certificate.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: storefront
  namespace: shop-prod
spec:
  host: order.example.in
  to:
    kind: Service
    name: storefront
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
    certificate: |
      -----BEGIN CERTIFICATE-----
      MIIFazCCBFOgAwIBAgISBshortenedForTheLesson
      -----END CERTIFICATE-----
    key: |
      -----BEGIN PRIVATE KEY-----
      MIIEvQIBADANBgkqhkiG9w0shortenedForTheLesson
      -----END PRIVATE KEY-----
    caCertificate: |
      -----BEGIN CERTIFICATE-----
      MIIFBjCCAu6gAwIBAgIRAIshortenedForTheLesson
      -----END CERTIFICATE-----
  wildcardPolicy: None
```

*storefront-route.yaml: never commit a real key to Git like this; section 6 shows the better way.*

- **certificate:** the server certificate for the host, in PEM.
- **key:** the matching private key. If it does not match, the router does not serve the route and the route status shows `ExtendedValidationFailed`.
- **caCertificate:** the intermediate chain sent along with the certificate.
- **destinationCACertificate:** not used with edge. It belongs to re-encrypt routes.

---

## 5. What the Pod Sees: Forwarded Headers

After decryption, the pod only sees plain HTTP from the router's IP. The router adds headers so the app can still learn what really happened at the front door.

| Header | Example value | Why the app needs it |
|---|---|---|
| X-Forwarded-Proto | https | Build https links and redirects, mark cookies Secure |
| X-Forwarded-Host | order.example.in | Generate absolute URLs with the public host |
| X-Forwarded-Port | 443 | Build URLs when the public port matters |
| X-Forwarded-For | 49.36.120.17 | Real client IP for logs, fraud checks and rate limits |
| Forwarded | for=49.36.120.17;host=order.example.in;proto=https | The standard form of the same information |

A Spring Boot app trusts these headers with `server.forward-headers-strategy=framework`; most frameworks have a similar switch. Without it, the app believes the request was plain HTTP and may redirect users to `http://` after login, which the route then redirects back, sometimes in a loop.

> **Note**
> 
> A few more edge details worth knowing: the router can apply HSTS through the `haproxy.router.openshift.io/hsts_header` annotation, path routing works because the router reads the URL, and when HTTP/2 is turned on for the Ingress Controller, the router negotiates it only for routes that carry their own certificate, not for routes using the default wildcard.

---

## 6. Renewal Without Remembering Dates

Pasting certificates by hand is what failed Diya's team. There are two better patterns, and Diya used both.

#### Automatic renewal with cert-manager

The cert-manager Operator for Red Hat OpenShift, together with the cert-manager *openshift-routes* add on, can watch Route annotations, get a certificate from an issuer such as Let's Encrypt, and write the certificate, key and chain into the route. It renews them before they expire.

![Automatic renewal loop in two rows. Top row, left to right: a route annotation names a ClusterIssuer, cert-manager in yellow orders the certificate, and the ACME issuer checks the domain and signs. Bottom row: the route is updated with certificate, key and chain, in yellow, the router reloads and serves the new certificate, in black, and before expiry cert-manager renews again, which repeats the loop.](../images/openshift-edge-termination-2/1796025666062-200952367.png)

*cert-manager keeps the route's certificate fresh; nobody pastes PEM blocks by hand.*

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: storefront
  namespace: shop-prod
  annotations:
    cert-manager.io/issuer-kind: ClusterIssuer
    cert-manager.io/issuer-name: letsencrypt-prod
spec:
  host: order.example.in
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

*The route in Git has no PEM blocks at all; cert-manager fills them in.*

#### An expiry report for routes managed by hand

Some certificates come from a corporate CA that cert-manager cannot reach. For those, Diya wrote a small script that lists every route with its own certificate and its expiry date, and ran it daily from a CI job with a read only service account.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get routes -A -o json \
  | jq -r '.items[] | select(.spec.tls.certificate != null) | [.metadata.namespace, .metadata.name] | @tsv' \
  | while IFS=$'\t' read -r ns name; do
      end=$(oc get route "$name" -n "$ns" -o jsonpath='{.spec.tls.certificate}' \
        | openssl x509 -noout -enddate | cut -d= -f2)
      printf '%s/%s expires %s\n' "$ns" "$name" "$end"
    done
```

*route-cert-expiry.sh: openssl reads the first certificate in the PEM, which is the server certificate.*

```plaintext
partners/b2b-portal expires Mar  3 09:41:10 2027 GMT
shop-prod/storefront expires Jan 18 23:59:59 2027 GMT
```

To rotate a hand managed certificate, Diya patches only the TLS fields so nothing else on the route changes.

```bash
#!/usr/bin/env bash
set -euo pipefail

patch=$(jq -n \
  --rawfile cert order.crt \
  --rawfile key order.key \
  --rawfile ca chain.crt \
  '{spec: {tls: {certificate: $cert, key: $key, caCertificate: $ca}}}')

oc patch route storefront -n shop-prod --type=merge -p "$patch"
```

*rotate-storefront-cert.sh: the router picks up the new certificate within seconds, with no pod restart.*

---

## 7. Edge Compared With the Other Secured Routes

|  | Edge | Re-encrypt | Passthrough |
|---|---|---|---|
| Where certificates live | Route or router default | Route plus pod | Pod only |
| Pod needs TLS code | No | Yes | Yes |
| Encrypted inside the cluster | No | Yes | Yes |
| HSTS, paths, cookies | Yes | Yes | No |
| Renewal effort | One place, easy to automate | Two certificates to manage | Inside every app |

---

## 8. Diya's Fix, Step by Step

1. **Patch the outage properly:** rotated to a certificate that passed all three openssl checks, including the chain.
2. **Install cert-manager:** added the cert-manager Operator from OperatorHub and the openshift-routes add on.
3. **Create a ClusterIssuer:** set up `letsencrypt-prod` with an HTTP01 solver through the router.
4. **Annotate the route:** removed the PEM blocks from Git and added the two cert-manager annotations.
5. **Fix the app:** turned on forwarded header support so login redirects stayed on https.
6. **Alert on the rest:** scheduled the expiry report and set an alert for anything under 21 days.

Three months later the storefront certificate renewed itself on a Tuesday afternoon, and the only sign was a line in the cert-manager logs. The next sale ran through midnight with zero checkout errors from TLS.

> 💡 **What changed**
> 
> The route type stayed edge. What changed was ownership of the certificate. It moved from a person with a calendar reminder to a controller that renews on time, with a daily report covering the few certificates it could not manage.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: edge is a strong default; TLS protects the public network, which is where most risk is.
- Reality: the router picks the certificate by SNI, so many custom domains share one router.
- Reality: the app still learns the real scheme and client IP from forwarded headers.
- Reality: certificate renewal can be fully automatic with cert-manager.

**❌ Cons**

- Myth: edge routes are insecure because the pod gets plain HTTP.
- Myth: each custom domain needs its own router or load balancer.
- Myth: behind an edge route the app cannot tell the user used HTTPS.
- Myth: someone must renew route certificates by hand every year.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Missing intermediate in caCertificate | Android and Java clients fail the handshake | Run openssl verify with the chain first |
| Key that does not match the certificate | Route shows ExtendedValidationFailed | Compare public key hashes before applying |
| Private keys committed in route YAML | Anyone with repo access holds your key | Let cert-manager fill the route |
| No expiry alert | The site breaks on the expiry date | Daily report and an alert under 21 days |
| App ignores X-Forwarded-Proto | Redirect loops between http and https | Turn on forwarded header support |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is edge termination? | Router finishes TLS, decrypts, sends plain HTTP to the pod |
| Which certificate fields does an edge route use? | certificate, key, caCertificate; not destinationCACertificate |
| How does the app know the user came over HTTPS? | X-Forwarded-Proto and Forwarded headers from the router |
| Desktop works but Android fails after a cert change. Why? | Missing intermediate chain; check with openssl verify |
| How do you avoid expiry outages? | cert-manager with route annotations, plus expiry alerts |

#### A weak answer and a strong one

> Edge termination means the route has HTTPS and the certificate is on the router.

> With edge termination the router finishes TLS using the route's certificate, or the default wildcard, decrypts, and sends plain HTTP to the pod with X-Forwarded-Proto set to https. I check the SAN list, the key hash and the chain with openssl before applying a certificate. After an expiry outage on a sale night, we moved route certificates to cert-manager annotations and added a daily expiry report for the rest.

The strong answer explains the mechanism, shows careful habits with certificates, and turns an outage into a lasting fix.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local (CRC).

- **Make a test certificate:** run `openssl req -x509 -newkey rsa:2048 -nodes -days 7 -subj "/CN=demo" -addext "subjectAltName=DNS:demo" -keyout tls.key -out tls.crt`.
- **Run the checks:** print the SAN and expiry, and compare the public key hashes of `tls.crt` and `tls.key`.
- **Create an edge route:** deploy any HTTP app and run `oc create route edge demo --service=demo --cert=tls.crt --key=tls.key`, letting OpenShift generate the host.
- **See the mismatch:** generate a second key and patch it into the route, then read the route status with `oc get route demo -o yaml`.
- **Read the headers:** deploy an echo server image and look at the `X-Forwarded-*` headers it receives.

---

## 12. Key Takeaways

- Edge termination ends TLS at the router and sends plain HTTP to the pod.
- A custom domain needs a CNAME to the router and its own certificate, key and chain on the route.
- Check SAN, key match and chain with openssl before any certificate reaches the cluster.
- The app learns the real scheme, host and client IP from forwarded headers.
- Automate renewal with cert-manager and alert on any certificate managed by hand.
- Next up is **Passthrough**, which moves TLS all the way into the pod so the router never decrypts anything.
