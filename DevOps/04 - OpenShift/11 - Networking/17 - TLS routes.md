# TLS routes

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-tls-routes

Siddhant was a platform engineer at a health insurance company in Hyderabad. Over three months the team had moved nine applications from old virtual machines to an OpenShift 4.16 cluster, and every app worked. Then the external penetration test report arrived. Four routes, including the policyholder portal used by about 38,000 people a month, were serving their login pages over plain HTTP on port 80. The auditor gave the team seven days to fix it before the report went to the board.

The same week a second problem landed. Partner hospitals called the claims API at `claims.example.com` for cashless approvals. Someone had pointed that custom domain at the cluster, but the route was serving the default `*.apps.ocp4.example.com` certificate. The hospital systems rejected it with a name mismatch, and by Thursday 1,200 claim requests were stuck in a retry queue. Siddhant realised both problems had the same root: nobody on the team really understood how OpenShift routes handle TLS.

![Map of this topic. A black header node reads TLS routes and points to six parts. Where TLS ends, edge, passthrough and re-encrypt. Certificates, default wildcard or your own. The spec.tls block, every field explained. Plain HTTP, None, Allow and Redirect. oc create route, commands and checks. And interview questions, what they really ask.](../images/openshift-tls-routes/1796025419082-244683759.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a TLS Route Is

> 💡 **In one line**
> 
> A TLS route is an OpenShift Route with a `spec.tls` block, which tells the cluster router to accept HTTPS on port 443 for that host name and decides where the encryption ends: at the router, at the pod, or at both.

A Route is the OpenShift object that exposes a Service outside the cluster under a host name. The default IngressController runs HAProxy in router pods in the `openshift-ingress` namespace, and those pods read every Route. A route without `spec.tls` is plain HTTP on port 80. Add a `tls` block and the same route starts answering on port 443 with a certificate.

The most important field in that block is `termination`. It has exactly three values: `edge`, `passthrough` and `reencrypt`. Each one moves the point where TLS is decrypted, and that changes which certificate the client sees, what the router can do with the request and what the pod has to handle.

> A TLS route answers two questions: which certificate does the client see, and who holds the private key that decrypts the traffic.

---

## 2. Where TLS Ends: Edge, Passthrough and Re-encrypt

Every HTTPS connection to the cluster takes the same first steps. The difference is what the router does once it knows which route the client wants.

![Path of an HTTPS request in two rows. First row: the client opens an https URL, the connection on port 443 reaches a router pod, and the router, highlighted in yellow, reads the SNI host name to find the Route. Second row: the termination type, highlighted in yellow, decides whether to decrypt or forward, the router sends traffic to the endpoints, meaning pod IPs directly and not the ClusterIP, and the final black node shows the pod answering over HTTP or HTTPS.](../images/openshift-tls-routes/1796025419867-368171266.png)

*The router picks the route from the SNI host name, then the termination type decides what happens next.*

SNI (Server Name Indication) is the host name the client sends in plain text at the start of the TLS handshake. It lets one router on one IP address serve thousands of HTTPS host names. Here is how the three types compare.

|  | Edge | Passthrough | Re-encrypt |
|---|---|---|---|
| Where TLS is decrypted | At the router | At the pod | At the router, then encrypted again to the pod |
| Certificate the client sees | Route cert or the default wildcard | The pod's own cert | Route cert or the default wildcard |
| Router to pod traffic | Plain HTTP | The original encrypted stream | New TLS connection |
| Path based routing and cookies | Yes | No, the router cannot read HTTP | Yes |
| Pod must serve TLS | No | Yes | Yes |
| Typical use | Most web apps and APIs | Client certificates, own key custody | Encryption required on every hop |

The next three topics cover each type in depth. In this one, focus on the shared parts: the `tls` fields, the certificates and what happens to plain HTTP.

---

## 3. The spec.tls Block, Field by Field

Here is a complete edge route for the claims API with its own certificate. The PEM text is shortened here; in a real file each block runs to many lines.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: claims
  namespace: insure
spec:
  host: claims.example.com
  to:
    kind: Service
    name: claims
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
    certificate: |
      -----BEGIN CERTIFICATE-----
      MIIGbzCCBVegAwIBAgIQDq...
      -----END CERTIFICATE-----
    key: |
      -----BEGIN PRIVATE KEY-----
      MIIEvQIBADANBgkqhkiG9w0B...
      -----END PRIVATE KEY-----
    caCertificate: |
      -----BEGIN CERTIFICATE-----
      MIIEyDCCA7CgAwIBAgIQDP...
      -----END CERTIFICATE-----
```

*An edge route for a custom domain with its own certificate, private key and CA chain.*

| Field | Used by | What it holds |
|---|---|---|
| termination | All | edge, passthrough or reencrypt |
| certificate | Edge, re-encrypt | The server certificate in PEM, for the route's host |
| key | Edge, re-encrypt | The matching private key in PEM |
| caCertificate | Edge, re-encrypt | The intermediate chain that signed the certificate |
| destinationCACertificate | Re-encrypt only | The CA the router trusts for the pod's certificate |
| insecureEdgeTerminationPolicy | All | What to do with plain HTTP: None, Allow or Redirect |
| externalCertificate | Edge, re-encrypt | A TLS secret name instead of pasted PEM, on newer releases |

If you leave `certificate` and `key` out of an edge or re-encrypt route, the router serves the IngressController's default certificate. A passthrough route ignores these fields completely, because the router never decrypts anything.

> **Note**
> 
> A Route with a pasted private key is a secret in disguise. Anyone with read access to Routes in that namespace can see the key, so never commit these YAML files to Git as plain text. Recent OpenShift 4 releases let `spec.tls.externalCertificate` point at a `kubernetes.io/tls` secret in the same namespace instead; the router's service account then needs permission to read that secret.

---

## 4. Creating TLS Routes With oc

You rarely write that YAML by hand for a first route. The `oc create route` command has one subcommand per termination type.

```bash
oc create route edge portal --service=portal --insecure-policy=Redirect

oc create route edge claims --service=claims \
  --hostname=claims.example.com \
  --cert=claims.crt --key=claims.key --ca-cert=digicert-chain.crt \
  --insecure-policy=Redirect

oc create route passthrough hospital-api --service=hospital-api --port=https

oc create route reencrypt documents --service=documents --port=https

oc get routes -n insure
```

*One edge route with the default certificate, one with a custom certificate, one passthrough and one re-encrypt.*

- **--insecure-policy:** sets `insecureEdgeTerminationPolicy`.
- **--hostname:** sets a custom host. Without it, the host becomes `route-namespace.apps-domain`.
- **--cert, --key, --ca-cert:** read PEM files from your laptop and paste them into the route.
- **--port:** picks the Service port by name. Passthrough and re-encrypt need the port where the pod serves TLS.

On an OpenShift 4.16 cluster the route list looks like this; your hosts will differ.

```plaintext
NAME           HOST/PORT                                   PATH   SERVICES       PORT    TERMINATION            WILDCARD
claims         claims.example.com                                 claims         http    edge/Redirect          None
documents      documents-insure.apps.ocp4.example.com             documents      https   reencrypt              None
hospital-api   hospital-api-insure.apps.ocp4.example.com          hospital-api   https   passthrough            None
portal         portal-insure.apps.ocp4.example.com                portal         http    edge/Redirect          None
```

The `TERMINATION` column shows the type and, after the slash, the insecure policy when one is set. If a custom certificate is broken, the router refuses to admit the route instead of serving it. Check the route status:

```bash
oc get route claims -n insure \
  -o jsonpath='{range .status.ingress[*].conditions[*]}{.type}={.status} {.reason}{"\n"}{.message}{"\n"}{end}'
```

```plaintext
Admitted=False ExtendedValidationFailed
spec.tls.key: Invalid value: "redacted key data": tls: private key does not match public key
```

That one usually means someone pasted the key from last year's certificate next to this year's certificate.

---

## 5. Default Certificate or Your Own

Every cluster has a default certificate for `*.apps.cluster-domain`. A fresh installation signs it with a CA created by the ingress operator, which browsers do not trust. Most teams replace it with a real wildcard certificate, which needs a secret in `openshift-ingress` and one patch to the IngressController.

```bash
oc create secret tls custom-default-cert \
  --cert=wildcard-apps.crt --key=wildcard-apps.key -n openshift-ingress

oc patch ingresscontroller.operator default -n openshift-ingress-operator \
  --type=merge -p '{"spec":{"defaultCertificate":{"name":"custom-default-cert"}}}'
```

*After the patch, the router pods roll out and every route without its own certificate serves the new wildcard.*

A wildcard covers exactly one label. `*.apps.ocp4.example.com` matches `portal-insure.apps.ocp4.example.com` but not `claims.example.com`. That was the hospital problem: a custom domain always needs its own certificate on the route, or a certificate on a load balancer in front of the cluster.

To see what a client actually receives, ask the server directly. This was run from an Ubuntu 24.04 laptop with OpenSSL 3.0; your dates and names will differ.

```bash
openssl s_client -connect claims.example.com:443 -servername claims.example.com </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -enddate
```

```plaintext
subject=CN = claims.example.com
issuer=C = US, O = DigiCert Inc, CN = DigiCert Global G2 TLS RSA SHA256 2020 CA1
notAfter=Jun  2 23:59:59 2027 GMT
```

Always pass `-servername`. Without SNI the router cannot tell which route you mean and shows the default certificate, which makes a correct setup look broken.

---

## 6. What Happens to Plain HTTP

A TLS route still has to decide what to do when someone types the address without `https://`. That is the job of `insecureEdgeTerminationPolicy`.

| Value | What the router does on port 80 | Allowed for |
|---|---|---|
| None (or unset) | No HTTP route exists, so the request gets the router's 503 page | All three types |
| Allow | Serves the app over plain HTTP as well as HTTPS | Edge and re-encrypt |
| Redirect | Replies with a 302 to the same URL on https | All three types |

```bash
curl -sI http://portal-insure.apps.ocp4.example.com/login
```

```plaintext
HTTP/1.1 302 Found
content-length: 0
location: https://portal-insure.apps.ocp4.example.com/login
cache-control: no-cache
```

`Redirect` is the right default for anything a human opens in a browser. For an API used only by machines, `None` is often better, because a client that accidentally sends credentials over HTTP gets an error instead of silently leaking them before the redirect.

---

## 7. Siddhant's Fix, Step by Step

Siddhant did not pick one termination type for everything. Each app got the type that matched what it actually needed.

![Decision flow for choosing a termination type. The first yellow question asks whether the pod must see the raw TLS, for example client certificates or its own keys. If yes, the black outcome is passthrough, where the pod terminates TLS. If no, a second yellow question asks whether the hop to the pod must be encrypted for policy or compliance. If yes, the outcome is re-encrypt, where the router decrypts and encrypts again. If no, the outcome is edge, where the router terminates TLS and traffic inside is plain HTTP.](../images/openshift-tls-routes/1796025420582-888714613.png)

*Two questions pick the termination type for almost every app.*

1. **List every route:** `oc get routes -A` showed the four routes with an empty TERMINATION column.
2. **Replace the default certificate:** the security team issued a real `*.apps` wildcard, and Siddhant patched the IngressController with it.
3. **Convert the web apps:** the portal and two internal tools became edge routes with `Redirect`.
4. **Fix the custom domain:** the claims route got its own certificate for `claims.example.com` with the full CA chain.
5. **Respect the policy:** the document service handled medical records, and company policy required encryption on every hop, so it became a re-encrypt route.
6. **Verify from outside:** `curl -sI http://...` returned 302 on every web route and `openssl s_client` showed the right names.

> 💡 **What changed**
> 
> The apps did not change at all. The same pods, Services and host names stayed in place. Siddhant changed only the `tls` block on each Route, and the retry queue of 1,200 hospital claims drained within ten minutes of the claims route being admitted with the right certificate.

---

## 8. Common Myths

**✅ Pros**

- Reality: edge routes are encrypted from the client to the router, which is the hop that crosses the internet.
- Reality: passthrough removes path routing, cookies and header handling at the router.
- Reality: the default wildcard covers one label under apps only, never your own domain.
- Reality: the router rejects a route with a broken certificate and reports why in its status.

**❌ Cons**

- Myth: an edge route is not really secure.
- Myth: passthrough is always the safest choice, so use it everywhere.
- Myth: the cluster certificate works for any host name you point at it.
- Myth: a wrong certificate just shows a browser warning.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out caCertificate | Browsers cope, but Java and curl clients fail with unknown issuer | Always include the intermediate chain |
| Testing with openssl but no -servername | You see the default cert and chase a ghost | Always pass the host name for SNI |
| Committing Route YAML with a private key | The key leaks to everyone with repo access | Use externalCertificate or a secrets tool |
| Using Allow on a login page | Passwords can still travel over plain HTTP | Use Redirect for anything humans open |
| Passthrough to a pod that serves HTTP | The handshake fails and clients see a reset | Point passthrough only at a TLS port |

---

## 10. Interview Questions on This Topic

Routes and TLS come up in almost every OpenShift interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| What termination types does a Route support? | Edge, passthrough, re-encrypt, and where TLS is decrypted in each |
| How does one router serve many HTTPS hosts? | SNI in the TLS handshake selects the route |
| What certificate does an edge route use with no cert set? | The IngressController default certificate for the apps wildcard |
| What does insecureEdgeTerminationPolicy do? | None, Allow, Redirect, and that Allow is not valid for passthrough |
| A custom domain shows a name mismatch. Why? | The route serves the wildcard; add a certificate for that host |

#### A weak answer and a strong one

> TLS routes make the app use HTTPS. You add a certificate and it becomes secure.

> A Route gets a tls block with a termination type. Edge decrypts at the HAProxy router, passthrough sends the encrypted stream to the pod using SNI, and re-encrypt decrypts and opens a new TLS connection to the pod. Without a certificate on the route the router uses the default wildcard. I fixed a partner integration once where a custom domain was served the apps wildcard; the route needed its own certificate and chain.

The second answer names all three types, explains SNI and the default certificate, and ends with a real failure the candidate understood.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local on your laptop. In about 15 minutes you will create an edge route and check both the redirect and the certificate.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc new-app --image=ghcr.io/mccutchen/go-httpbin --name=web
oc create route edge web --service=web --insecure-policy=Redirect
HOST=$(oc get route web -o jsonpath='{.spec.host}')
sleep 15
curl -sI "http://$HOST/get" | head -3
openssl s_client -connect "$HOST:443" -servername "$HOST" </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -enddate
```

*If the app has no Service port, run oc expose deployment web --port=8080 before creating the route.*

- **First check:** the curl output starts with `HTTP/1.1 302 Found` and a `location` on https.
- **Second check:** the subject is the cluster wildcard for the apps domain.
- **Then try:** `oc patch route web --type=merge -p '{"spec":{"tls":{"insecureEdgeTerminationPolicy":"None"}}}'` and run the curl again to see the 503.

---

## 12. Key Takeaways

- A TLS route is a Route with a `spec.tls` block, served by the HAProxy router on port 443.
- termination decides where TLS is decrypted: edge at the router, passthrough at the pod, re-encrypt at both.
- Routes without their own certificate use the IngressController default wildcard, which never covers custom domains.
- insecureEdgeTerminationPolicy controls plain HTTP: None, Allow or Redirect.
- Check routes from outside with openssl and `-servername`, and read the route status when a certificate is rejected.
- Next up is **Edge termination**, which goes deep into the most common type, including forwarded headers, HSTS and certificate renewal.
