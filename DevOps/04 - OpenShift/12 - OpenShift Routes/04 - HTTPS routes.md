# HTTPS routes

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-https-routes

Aarav ran the platform team at an insurance company in Kochi. About 2,300 field agents used an internal portal on their phones to file claims, upload photos of damaged vehicles and check payouts. The portal lived on OpenShift behind a plain HTTP route, `http://agents.apps.prod.example.in`, because it had started as a quick pilot two years earlier and nobody had come back to it.

Then three things landed in the same week. An external security audit flagged that agent passwords crossed mobile networks in plain text. The new Android app build could not talk to the portal at all, because Android blocks cleartext HTTP by default for apps that target modern API levels. And Chrome started showing *Not secure* next to the login box, which made 40 agents call the helpdesk in two days asking if they had been hacked. Aarav had five working days to move every agent to HTTPS without breaking the old bookmarks printed on training cards.

![Map of this topic. A black header node, HTTPS routes, points to six parts. Three terminations: edge, passthrough and re-encrypt. Which certificate, the default one or one per route. Creating the route with oc and YAML. Port 80 policy: None, Allow or Redirect. HSTS and TLS profiles for hardening the router. And interview questions, what they really ask.](../images/openshift-https-routes/1796025509202-635699510.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an HTTPS Route Is

> 💡 **In one line**
> 
> An HTTPS route, also called a secured route, is an OpenShift Route with a `tls` section, which tells the router to accept TLS on port 443 for that host and says where the TLS session ends: at the router (edge), at the pod (passthrough), or at the router and again at the pod (re-encrypt).

In the previous topic you saw that a route is a contract between a host name, an optional path and a Service. An HTTPS route keeps that contract and adds two decisions. First, **where does TLS end**? That is `spec.tls.termination`. Second, **what happens to someone who still types http://**? That is `spec.tls.insecureEdgeTerminationPolicy`.

Everything else, the host, the path, the Service, the annotations for timeouts and balancing, works the same way it did on a plain HTTP route. This is why it is easy to move an existing route to HTTPS with almost no change to the app.

> The tls block answers two questions: where the encryption stops, and what to do with plain HTTP.

---

## 2. The Three Terminations

All three are served by the same router pods on port 443. The router decides how to treat each connection by the host name the client asks for.

![Three side by side columns showing where TLS ends, each topped by a black header node. Edge: client to router is encrypted, in yellow, and router to pod is plain HTTP, in white. Passthrough: client to router is encrypted and not opened, and router to pod carries the same TLS session, both yellow. Re-encrypt: client to router is encrypted, and router to pod uses a new TLS session, both yellow.](../images/openshift-https-routes/1796025510815-734565165.png)

*Yellow means encrypted. Only edge sends plain HTTP inside the cluster.*

|  | Edge | Passthrough | Re-encrypt |
|---|---|---|---|
| Where TLS ends | Router | Pod | Router, then a new TLS session to the pod |
| Certificate needed on | Route, or router default | Pod only | Route or default, plus the pod |
| Router can read HTTP | Yes | No | Yes |
| Paths, cookies, X-Forwarded headers | Yes | No | Yes |
| Pod listens on | Plain HTTP, often 8080 | TLS, often 8443 | TLS, often 8443 |
| Typical use | Most web apps and APIs | Mutual TLS at the app | Encryption required inside the cluster |

Edge is the default choice for most teams, and the next topic covers it in depth. Passthrough and re-encrypt each get their own topic after that. Here the goal is to understand the shared pieces every secured route uses.

---

## 3. Which Certificate the Client Sees

For edge and re-encrypt routes the router must present a certificate. It picks one in this order.

- **Certificate on the route:** if `spec.tls.certificate` and `spec.tls.key` are set, the router serves that certificate for the route's host. `caCertificate` can hold the intermediate chain.
- **External certificate:** recent OpenShift 4 releases also let a route point at a `kubernetes.io/tls` secret through `spec.tls.externalCertificate`, so the key does not sit inside the Route object. The router's service account needs permission to read that secret. Check that your cluster version supports it before relying on it.
- **The router's default certificate:** if the route has no certificate, the router serves the Ingress Controller's default certificate. On a new cluster that is a wildcard for `*.apps.<cluster domain>` signed by a CA the ingress operator generated, which browsers and phones do not trust.

That last point explained part of Aarav's problem. A quick edge route would have worked, but every agent's phone would have shown a certificate warning. The fix was to replace the default certificate with a trusted wildcard certificate for `*.apps.prod.example.in`, so every route on that domain gets a trusted certificate for free.

```bash
oc create secret tls apps-wildcard \
  --cert=wildcard-apps-prod.crt \
  --key=wildcard-apps-prod.key \
  -n openshift-ingress
oc patch ingresscontroller.operator default \
  --type=merge \
  -p '{"spec":{"defaultCertificate":{"name":"apps-wildcard"}}}' \
  -n openshift-ingress-operator
```

*The secret must be in openshift-ingress. The .crt file holds the wildcard certificate followed by the intermediate chain.*

```plaintext
secret/apps-wildcard created
ingresscontroller.operator.openshift.io/default patched
```

The ingress operator then rolls out new router pods with the new certificate, one at a time, so traffic keeps flowing. Watch it with `oc get pods -n openshift-ingress -w`.

---

## 4. Creating an HTTPS Route

Aarav used an edge route, because the portal pod served plain HTTP on 8080 and the audit only asked for encryption on the network the agents used. With the trusted default certificate in place, the route needed no certificate fields at all.

```bash
oc delete route agent-portal -n claims-prod
oc create route edge agent-portal \
  --service=agent-portal \
  --port=http \
  --hostname=agents.apps.prod.example.in \
  --insecure-policy=Redirect \
  -n claims-prod
oc get route agent-portal -n claims-prod
```

*The old plain HTTP route is replaced by an edge route on the same host.*

On an OpenShift 4.18 cluster the output looks like this:

```plaintext
route.route.openshift.io "agent-portal" deleted
route.route.openshift.io/agent-portal created
NAME           HOST/PORT                     PATH   SERVICES       PORT   TERMINATION     WILDCARD
agent-portal   agents.apps.prod.example.in          agent-portal   http   edge/Redirect   None
```

The same route in YAML, ready for Git:

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: agent-portal
  namespace: claims-prod
  annotations:
    haproxy.router.openshift.io/hsts_header: max-age=31536000;includeSubDomains;preload
spec:
  host: agents.apps.prod.example.in
  to:
    kind: Service
    name: agent-portal
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
  wildcardPolicy: None
```

*agent-portal-route.yaml*

The `TERMINATION` column now reads `edge/Redirect`: the termination type, then the port 80 policy. That single column tells you most of what you need during an incident.

---

## 5. The Port 80 Policy

`insecureEdgeTerminationPolicy` decides what the router does when a client connects on plain HTTP to a secured route's host. This is how Aarav kept the printed bookmarks working.

| Value | What a client on http:// gets | When to use it |
|---|---|---|
| None | No HTTP route for the host, so the router's 503 page | APIs where clients must always use HTTPS |
| Redirect | 302 Found with a Location header pointing at https:// | Anything people type into a browser |
| Allow | The app over plain HTTP as well as HTTPS | Rare; temporary migrations only |

Passthrough routes accept only `None` or `Redirect`, because the router cannot serve a TLS only backend over plain HTTP.

![Flow of an old bookmark from top to bottom. The agent's phone opens the http URL for agents dot apps. The router on port 80, in yellow, sees that the policy is Redirect. It answers 302 Found with a Location header pointing to the https URL. The phone connects to the router on port 443, in yellow, which sends the certificate and decrypts the traffic. The agent-portal pod, in black, receives plain HTTP on port 8080.](../images/openshift-https-routes/1796025510012-155281838.png)

*With Redirect, old http:// bookmarks keep working and land on HTTPS.*

```bash
curl -sI http://agents.apps.prod.example.in/login
```

```plaintext
HTTP/1.1 302 Found
content-length: 0
location: https://agents.apps.prod.example.in/login
cache-control: no-cache
```

---

## 6. HSTS and the Router's TLS Profile

A redirect still leaves the very first request in plain text. **HSTS**, HTTP Strict Transport Security, fixes that for returning visitors: the browser remembers to use HTTPS for the host and never tries HTTP again until `max-age` runs out. The annotation in the YAML above makes the router add the header on edge and re-encrypt routes. It cannot be added on passthrough routes, because the router never sees the HTTP response.

```bash
curl -sI https://agents.apps.prod.example.in/login | grep -i strict
```

```plaintext
strict-transport-security: max-age=31536000;includeSubDomains;preload
```

> **Note**
> 
> Start HSTS with a short max-age such as 300 seconds, confirm nothing on the domain still needs HTTP, then raise it. Browsers cache HSTS, so a mistake with a one year max-age cannot be undone from the server side.

The router also has a **TLS security profile** on the IngressController, under `spec.tlsSecurityProfile`. The default is `Intermediate`, which allows TLS 1.2 and 1.3. `Modern` allows only TLS 1.3, which some older Android phones and Java 8 clients cannot use. Aarav checked the agents' device list before touching it and left it on `Intermediate`.

---

## 7. Testing an HTTPS Route Properly

A browser padlock is not proof. Check the certificate the router actually serves, with SNI, from outside the cluster.

```bash
openssl s_client -connect agents.apps.prod.example.in:443 \
  -servername agents.apps.prod.example.in </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -enddate
```

From a RHEL 9 jump host with OpenSSL 3 the output looks like this; your issuer and dates will differ.

```plaintext
subject=CN=*.apps.prod.example.in
issuer=C=US, O=Let's Encrypt, CN=R11
notAfter=Feb 26 08:14:52 2027 GMT
```

- **Subject:** must cover the host. A wildcard covers one level only: `agents.apps.prod.example.in` yes, `v2.agents.apps.prod.example.in` no.
- **Issuer:** if it shows something like `CN=ingress-operator@1729500000`, the router is still serving the self signed default.
- **notAfter:** put this date into monitoring. An expired default certificate breaks every route that relies on it at the same moment.

---

## 8. Aarav's Rollout, Step by Step

1. **Get a trusted wildcard:** issued a certificate for `*.apps.prod.example.in` with the full intermediate chain.
2. **Replace the default certificate:** created `apps-wildcard` in `openshift-ingress` and patched the default IngressController.
3. **Verify with openssl:** confirmed the new issuer on an existing test route before touching the portal.
4. **Swap the route:** replaced the HTTP route with the edge route using `Redirect`, from YAML in Git.
5. **Fix app redirects:** made the app trust `X-Forwarded-Proto` so its own login redirects used https.
6. **Add HSTS slowly:** started at 300 seconds, raised to one year after a week with no issues.

The change went out on a Tuesday evening in about 25 minutes. The new Android build connected on its first try, the printed bookmarks landed on the HTTPS login page, and the audit finding was closed the next week. Helpdesk calls about *Not secure* dropped to zero.

> 💡 **What changed**
> 
> The portal code hardly changed. Aarav fixed the one shared piece every secured route depends on, the router's default certificate, and then added a tls block with a Redirect policy. One cluster level change plus one route change moved 2,300 users to HTTPS.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: an edge route with no certificate fields works; it uses the router's default certificate.
- Reality: HTTPS routes use the same router pods as HTTP routes, just on port 443.
- Reality: Redirect keeps old http:// links working while moving users to HTTPS.
- Reality: re-encrypt or passthrough are needed when traffic must stay encrypted inside the cluster.

**❌ Cons**

- Myth: every HTTPS route needs its own certificate pasted into it.
- Myth: HTTPS needs a separate load balancer per app.
- Myth: switching to HTTPS will break every old bookmark.
- Myth: an edge route encrypts traffic all the way to the pod.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the self signed default certificate | Every phone and browser shows a warning | Replace it with a trusted wildcard |
| Missing intermediate certificates | Some Android and Java clients fail the handshake | Put the full chain in the certificate file |
| Using Allow for public apps | Logins still work over plain HTTP | Use Redirect |
| One year HSTS on day one | A host that still needs HTTP is locked out for a year | Start with a short max-age |
| App ignores X-Forwarded-Proto | App redirects send users back to http:// | Trust the router's forwarded headers |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes a route secure? | A tls section with a termination type; served on port 443 |
| Compare edge, passthrough and re-encrypt. | Where TLS ends, who holds certificates, what the router can read |
| What does insecureEdgeTerminationPolicy do? | None, Allow or Redirect for plain HTTP clients; Allow not on passthrough |
| Which certificate does an edge route serve with no cert fields? | The IngressController default certificate |
| How do you add HSTS? | hsts_header annotation on edge or re-encrypt routes, start with a short max-age |

#### A weak answer and a strong one

> To make a route HTTPS you add a certificate to it and it becomes secure.

> A secured route adds a tls block with a termination type: edge ends TLS at the router, passthrough at the pod, re-encrypt at both. If an edge route has no certificate, the router serves the IngressController's default, so on one cluster we replaced that with a trusted wildcard and every app on the apps domain got HTTPS. We used Redirect so old links kept working and added HSTS with a short max-age first.

The strong answer covers the mechanism, the certificate fallback and a safe rollout. Interviewers notice when you mention the default certificate and the redirect policy without being asked.

---

## 11. Try This Today

You can practise on the free Developer Sandbox for Red Hat OpenShift or on OpenShift Local (CRC).

- **Deploy an app:** run `oc new-app --name=web registry.access.redhat.com/ubi9/httpd-24`.
- **Create an edge route:** run `oc create route edge web --service=web --port=8080-tcp --insecure-policy=Redirect`.
- **Check the redirect:** run `curl -sI http://HOST/` and find the `302` and `location` lines.
- **Inspect the certificate:** run the `openssl s_client` command from section 7 and note the issuer of the default certificate.
- **Try the policies:** edit the route to `None` and then `Allow`, and compare what `http://` returns each time.

---

## 12. Key Takeaways

- An HTTPS route is a Route with a tls block; the termination says where TLS ends.
- Edge ends at the router, passthrough at the pod, re-encrypt at the router and again at the pod.
- With no certificate on the route, the router serves the IngressController's default certificate.
- insecureEdgeTerminationPolicy handles plain HTTP: None, Allow or Redirect.
- Add HSTS through an annotation, starting with a short max-age.
- Next up is **Edge termination**, which goes deep on the most common secured route: custom certificates, chains, forwarded headers and renewals.
