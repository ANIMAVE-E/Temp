# Edge termination

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-edge-termination

Jiya was a backend engineer at a travel booking startup in Gurugram. The team had just moved its Spring Boot booking app from two virtual machines running nginx onto OpenShift. On the old setup nginx handled the certificates. On OpenShift Jiya created an edge route for `book.example.com`, pasted in the certificate, and the site came up on https on the first try. Everyone went home happy.

Two days later the long weekend sale started at 10 AM. By 10:20 the support inbox had 2,300 complaints. Password logins worked, but every *Sign in with Google* click ended on a Google error page saying `redirect_uri_mismatch`, and about 41% of customers used Google to sign in. Jiya opened the browser network tab and saw the app asking Google to send users back to `http://book.example.com/login/oauth2/code/google`. Plain http, on a site that was clearly https. A senior suggested scrapping the edge route and putting certificates inside the pods. Jiya suspected the real problem was smaller than that.

![Map of this topic. A black header node reads Edge termination and points to six parts. How it works, TLS ends at the router. Redirects and HSTS, keep browsers on https. Creating edge routes, with oc and YAML. Certificate renewal, swap certs safely. Forwarded headers, telling the app it was https. And interview questions, what they really ask.](../images/openshift-edge-termination/1796025570972-101057379.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Edge Termination Is

> 💡 **In one line**
> 
> Edge termination means the OpenShift router decrypts HTTPS at the edge of the cluster using the route's certificate, then sends the request to the pod as plain HTTP over the cluster's pod network.

It is the most common TLS route type, and for good reason. Your application does not need any TLS code, keystores or certificates. The router, which runs HAProxy, does the expensive handshake work and holds the private key. Because the router sees the decrypted HTTP request, it can still do everything it does for plain routes: path based routing, sticky session cookies, timeouts, rate limits and header handling through annotations.

The trade off is simple. The hop from the router to the pod is not encrypted. That hop stays inside the cluster network, and for most web apps and APIs that is acceptable. When a policy says every hop must be encrypted, you use re-encrypt instead.

> Edge termination moves TLS out of the app and into the platform. The app gets simpler; the platform team owns the certificate.

---

## 2. How an Edge Request Flows

![Flow of an edge request in two rows. First row: the browser opens TLS to port 443, the router decrypts it using the route certificate and key, highlighted in yellow, and then adds headers such as X-Forwarded-Proto set to https, also highlighted in yellow. Second row: the request travels as plain HTTP over the pod network, reaches the pod on port 8080 which needs no TLS code, and the final black node shows the response going back to the browser encrypted.](../images/openshift-edge-termination/1796025571929-663980573.png)

*The router is the only component that handles TLS. The pod only ever sees plain HTTP.*

1. The browser connects to port 443 and sends the host name in SNI.
2. The router finds the edge route for that host and completes the TLS handshake with the route's certificate.
3. The router decrypts the request and adds forwarded headers that describe the original connection.
4. The request goes to one of the pod IPs behind the Service, as plain HTTP on the target port.
5. The pod replies in plain HTTP, and the router encrypts the reply before sending it back.

| Question | Edge | Passthrough | Re-encrypt |
|---|---|---|---|
| Who holds the public certificate | Router | Pod | Router, and the pod holds its own |
| Router can read paths and headers | Yes | No | Yes |
| App needs TLS setup | No | Yes | Yes |
| Hop to the pod encrypted | No | Yes | Yes |
| Good default for | Most web apps and APIs | Client certs, own keys | Strict compliance |

---

## 3. Creating an Edge Route

For a custom domain you need the certificate, the private key and the intermediate chain, all in PEM files.

```bash
oc create route edge booking --service=booking --port=http \
  --hostname=book.example.com \
  --cert=book.crt --key=book.key --ca-cert=chain.crt \
  --insecure-policy=Redirect -n travel

oc get route booking -n travel
```

On an OpenShift 4.16 cluster the result looks like this; your host will differ.

```plaintext
NAME      HOST/PORT          PATH   SERVICES   PORT   TERMINATION     WILDCARD
booking   book.example.com          booking    http   edge/Redirect   None
```

Here is the same route as YAML, with one extra annotation for HSTS that the next sections explain. The PEM text is shortened.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: booking
  namespace: travel
  annotations:
    haproxy.router.openshift.io/hsts_header: "max-age=31536000;includeSubDomains"
spec:
  host: book.example.com
  to:
    kind: Service
    name: booking
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
    certificate: |
      -----BEGIN CERTIFICATE-----
      MIIGcTCCBVmgAwIBAgIQB4...
      -----END CERTIFICATE-----
    key: |
      -----BEGIN PRIVATE KEY-----
      MIIEvgIBADANBgkqhkiG9w0B...
      -----END PRIVATE KEY-----
    caCertificate: |
      -----BEGIN CERTIFICATE-----
      MIIEyDCCA7CgAwIBAgIQDP...
      -----END CERTIFICATE-----
```

*An edge route with its own certificate, a redirect for plain HTTP and an HSTS header.*

- **port.targetPort:** the Service port name that serves plain HTTP. With edge, this is never the app's TLS port.
- **certificate and key:** optional. Leave both out and the route uses the default `*.apps` wildcard.
- **caCertificate:** the intermediate chain. Leave it out and some clients fail with an unknown issuer error.

---

## 4. Forwarded Headers: How the App Knows It Was HTTPS

Here is the catch that bit Jiya. From the pod's point of view, every request arrives over plain HTTP on port 8080. Any code that builds an absolute URL from the incoming request, such as a login redirect or an OAuth callback, will happily write `http://` unless it reads the headers the router adds.

This is what a pod receives behind an edge route. The output is from the go-httpbin `/headers` endpoint called with curl from a laptop; your addresses will differ.

```plaintext
{
  "headers": {
    "Accept": ["*/*"],
    "Forwarded": ["for=203.0.113.25;host=book.example.com;proto=https"],
    "Host": ["book.example.com"],
    "User-Agent": ["curl/8.5.0"],
    "X-Forwarded-For": ["203.0.113.25"],
    "X-Forwarded-Host": ["book.example.com"],
    "X-Forwarded-Port": ["443"],
    "X-Forwarded-Proto": ["https"]
  }
}
```

| Header | What it tells the app |
|---|---|
| X-Forwarded-Proto | The scheme the client used, https here |
| X-Forwarded-Host | The host name the client asked for |
| X-Forwarded-Port | The port the client connected to, 443 |
| X-Forwarded-For | The client IP, since the pod sees the router's IP |
| Forwarded | The same facts in the standard RFC 7239 format |

By default the router appends these headers. You can change that per route with the `haproxy.router.openshift.io/set-forwarded-headers` annotation, which accepts `append`, `replace`, `if-none` or `never`, or for the whole IngressController with `spec.httpHeaders.forwardedHeaderPolicy`.

Most frameworks ignore these headers until you tell them to trust the proxy. In Spring Boot the switch is one property, which you can set as an environment variable:

```bash
oc set env deployment/booking SERVER_FORWARD_HEADERS_STRATEGY=framework -n travel
oc rollout status deployment/booking -n travel
```

*Spring Boot's relaxed binding maps this variable to server.forward-headers-strategy.*

```plaintext
deployment.apps/booking updated
Waiting for deployment "booking" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "booking" rollout to finish: 2 of 3 updated replicas are available...
deployment "booking" successfully rolled out
```

> **Note**
> 
> Django has `SECURE_PROXY_SSL_HEADER`, Express has `app.set('trust proxy', ...)`, and ASP.NET Core has the Forwarded Headers middleware. Every framework has a switch like this; find yours before going live behind an edge route.

---

## 5. Redirects and HSTS

With `insecureEdgeTerminationPolicy: Redirect`, the router answers any plain HTTP request on port 80 with a 302 to the https URL. That protects people who type the address without a scheme, but the very first request still travels in plain text and could be intercepted.

HSTS closes that gap. The `haproxy.router.openshift.io/hsts_header` annotation makes the router add a `Strict-Transport-Security` header to every https response. After one visit, the browser refuses to use plain HTTP for that host until `max-age` runs out.

| Setting | Where | Effect |
|---|---|---|
| insecureEdgeTerminationPolicy: Redirect | Route spec | 302 from http to https |
| insecureEdgeTerminationPolicy: None | Route spec | No HTTP route, the router returns 503 |
| hsts_header annotation | Route metadata | Browsers remember to use https only |
| requiredHSTSPolicies | Cluster Ingress config | Admins can require HSTS on routes for chosen domains |

Start with a short `max-age` such as 300 seconds, check nothing breaks, then raise it to a year. Only add `includeSubDomains` when every subdomain really serves https, because the browser will enforce it for all of them.

---

## 6. Certificate Renewal Without Downtime

An edge route keeps the certificate inside the Route object, so renewal means updating the route. The router reloads HAProxy gracefully, so existing connections are not dropped. Jiya's route expired in nine days, so the team rehearsed this during the same week.

```bash
oc get route booking -n travel -o jsonpath='{.spec.tls.certificate}' \
  | openssl x509 -noout -subject -enddate

openssl x509 -noout -modulus -in book-2027.crt | sha256sum
openssl rsa -noout -modulus -in book-2027.key | sha256sum

oc create route edge booking --service=booking --port=http \
  --hostname=book.example.com \
  --cert=book-2027.crt --key=book-2027.key --ca-cert=chain.crt \
  --insecure-policy=Redirect -n travel --dry-run=client -o yaml \
  | oc apply -n travel -f -
```

*Check the current expiry, confirm the new key matches the new certificate, then apply the updated route.*

Run from a RHEL 9 bastion, the output looks like this; your dates and hashes will differ.

```plaintext
subject=CN = book.example.com
notAfter=Dec  9 23:59:59 2026 GMT
3f9c1e7a52d04b8e9a61c2f07d4e58b1a0c93e6f27b84d15c6a09e3b7f2d8c41  -
3f9c1e7a52d04b8e9a61c2f07d4e58b1a0c93e6f27b84d15c6a09e3b7f2d8c41  -
Warning: resource routes/booking is missing the kubectl.kubernetes.io/last-applied-configuration annotation which is required by oc apply. oc apply should only be used on resources created declaratively by either oc create --save-config or oc apply. The missing annotation will be patched automatically.
route.route.openshift.io/booking configured
```

The two hashes must be identical. If they differ, the key belongs to another certificate and the router would refuse the route with `ExtendedValidationFailed`. The warning from `oc apply` is expected the first time on a route that was created with `oc create`.

Doing this by hand every few months does not scale. Many teams run the cert-manager Operator for Red Hat OpenShift to issue and renew certificates into secrets, and then attach them to routes with `spec.tls.externalCertificate` on releases that support it, or with tooling that copies them into the route.

---

## 7. Jiya's Fix, Step by Step

![The fixed login flow in two rows. First row: the user clicks Sign in with Google, the app reads the X-Forwarded-Proto header, highlighted in yellow, and builds the callback URL as https://book.example.com, also highlighted in yellow. Second row: Google checks the registered redirect URI and it matches, the callback arrives through the edge route, and the final black node shows the user signed in with a session cookie set.](../images/openshift-edge-termination/1796025572778-227831428.png)

*Once the app trusts X-Forwarded-Proto, every URL it builds starts with https.*

1. **Confirm the cause:** a curl to a debug endpoint showed `X-Forwarded-Proto: https` arriving, so the router was doing its job.
2. **Trust the proxy:** Jiya set `SERVER_FORWARD_HEADERS_STRATEGY=framework` and rolled out the Deployment.
3. **Verify the callback:** the Google sign in URL now carried `redirect_uri=https://book.example.com/...`.
4. **Harden the route:** added the HSTS annotation with a 300 second `max-age`, later raised to a year.
5. **Fix renewal:** renewed the certificate with the matching key check and put the next expiry in the team calendar.

> 💡 **What changed**
> 
> No certificates moved into the pods and no route type changed. The router was already decrypting and telling the app the truth through headers. The app just had to listen. Google sign ins recovered within four minutes of the rollout, and the sale ran for the rest of the weekend without another login ticket.

---

## 8. Common Myths

**✅ Pros**

- Reality: traffic is encrypted across the internet, and the plain HTTP hop stays inside the cluster network.
- Reality: the app needs no certificate, but it must trust forwarded headers.
- Reality: renewing the route certificate reloads HAProxy gracefully, with no dropped connections.
- Reality: Redirect alone leaves the first request exposed; HSTS fixes that.

**❌ Cons**

- Myth: edge termination is insecure because the pod sees plain HTTP.
- Myth: with edge, the application does not need to know about TLS at all.
- Myth: changing a route certificate means downtime for users.
- Myth: a redirect from http to https is all the protection a site needs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| App ignores X-Forwarded-Proto | Redirects and OAuth callbacks use http | Enable the framework's trusted proxy setting |
| Pointing targetPort at the app's TLS port | Router sends HTTP to an HTTPS listener and gets errors | Use the plain HTTP port for edge |
| Long HSTS max-age on the first try | A mistake locks browsers out for a year | Start at 300 seconds, then raise it |
| Renewing with a mismatched key | Route rejected and traffic falls back | Compare modulus hashes before applying |
| Using Allow on a login page | Passwords can travel over plain HTTP | Use Redirect, plus HSTS |

---

## 10. Interview Questions on This Topic

Edge routes are the most common route type, so interviewers like to dig into the details.

| Question | What a strong answer includes |
|---|---|
| What is edge termination? | Router decrypts with the route cert, plain HTTP to the pod |
| How does the app know the client used https? | X-Forwarded-Proto and Forwarded headers, and trusting the proxy |
| Edge or re-encrypt for a payments API? | Depends on policy; re-encrypt if every hop must be encrypted |
| How do you renew an edge certificate? | Update the route, check key match, graceful HAProxy reload |
| What does HSTS add over Redirect? | Browser refuses http after the first visit, closing the first request gap |

#### A weak answer and a strong one

> Edge termination means SSL is done at the edge so the app does not need SSL.

> With edge termination the HAProxy router completes the TLS handshake using the route's certificate, adds X-Forwarded-Proto and Forwarded headers, and sends plain HTTP to the pod IPs. Because the router sees HTTP, path routing, cookies and annotations still work. The app must trust those headers, or it builds http URLs. I once fixed a Google sign in outage caused by exactly that, with one Spring Boot property.

The second answer explains the mechanism, names the headers and ends with a real problem the candidate solved.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. In about 15 minutes you will see the forwarded headers and the HSTS header with your own eyes.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc new-app --image=ghcr.io/mccutchen/go-httpbin --name=echo
oc create route edge echo --service=echo --insecure-policy=Redirect
oc annotate route echo haproxy.router.openshift.io/hsts_header="max-age=300" --overwrite
HOST=$(oc get route echo -o jsonpath='{.spec.host}')
sleep 15
curl -s "https://$HOST/headers"
curl -sI "https://$HOST/get" | grep -i strict-transport-security
```

*If the app has no Service port, run oc expose deployment echo --port=8080 before creating the route.*

- **First output:** the JSON shows `X-Forwarded-Proto` set to https even though the pod only speaks HTTP.
- **Second output:** a line like `strict-transport-security: max-age=300`.
- **Then try:** `oc annotate route echo haproxy.router.openshift.io/set-forwarded-headers=never` and call `/headers` again to see the forwarded headers disappear.

---

## 12. Key Takeaways

- Edge termination decrypts at the router with the route certificate and sends plain HTTP to the pod.
- The router can still route by path, set cookies and apply annotations, because it sees the HTTP request.
- Apps must trust X-Forwarded-Proto and related headers, or they build http URLs.
- Use Redirect for plain HTTP and add HSTS with a short max-age first.
- Renew by updating the route after checking that the key matches the certificate.
- Next up is **Passthrough termination**, which keeps the router out of the encryption entirely and lets the pod own its TLS.
