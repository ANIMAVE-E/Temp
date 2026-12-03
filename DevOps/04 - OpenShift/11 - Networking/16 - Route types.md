# Route types

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-route-types

Shanaya was the SRE at a telemedicine startup in Hyderabad. Doctors used the platform for video consults, and about 2.3 lakh patient records sat behind its APIs. A large hospital chain wanted to partner, but first its security team audited the OpenShift cluster. Ten days later the report came back with three red items, and the partnership was on hold until they were fixed.

The admin panel was served over plain HTTP. The patient records API used edge TLS, so records travelled unencrypted between the router and the pods. And the lab integration, which needed hospital systems to present client certificates, simply did not work because the router was ending TLS before the app could check them. Every service had been exposed with the same `oc expose` command. Shanaya had 10 days, and the fix was to pick the right route type for each service.

![Map of this topic. A black header node, Route types, points to six parts. Two axes, TLS and host shape. Host shapes, custom, path and wildcard. Plain and edge, where TLS ends at the router. Route types at work, Shanaya's audit. Passthrough and reencrypt, where TLS reaches the pod. Interview questions, what they really ask.](../images/openshift-route-types/1796025710328-784415850.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What "Route Type" Means

> 💡 **In one line**
> 
> An OpenShift Route type is the combination of how TLS is handled (plain HTTP, edge, passthrough or reencrypt) and how the host is matched (generated, custom, path based or wildcard), and together they decide who can read the traffic and which requests the Route catches.

When people say route type they usually mean the TLS part, because that is what `oc create route edge`, `passthrough` and `reencrypt` choose. But the host shape matters just as much in real clusters, so this lesson covers both.

| Type | Where TLS ends | Router can read HTTP? | Certificate lives on |
|---|---|---|---|
| Plain HTTP | No TLS at all | Yes | Nothing |
| Edge | At the router | Yes | The Route or the router default |
| Passthrough | At the pod | No, only the SNI host name | The pod |
| Reencrypt | At the router, then again at the pod | Yes | Both the Route and the pod |

This topic gives you the map. The next topics in this module, TLS routes, edge termination, passthrough termination and re-encryption, go deep into each one.

![Decision flow from top to bottom. First question, is HTTPS needed, almost always yes. If no, only for a local test, use a plain HTTP route with oc expose, shown in grey. If yes, the next question, highlighted in yellow, is must the pod end TLS itself, because it has its own certificate or checks client certificates. If yes, use passthrough, where the router never decrypts. If no, ask whether traffic must be encrypted inside the cluster because policy or an audit says so. If yes, use reencrypt, which decrypts and encrypts again. If no, use edge, where TLS ends at the router. The three final answers are black boxes.](../images/openshift-route-types/1796025711222-433794158.png)

*Three questions pick the TLS type for almost any service.*

---

## 2. Plain HTTP and Edge Routes

#### Plain HTTP

A Route with no `tls` section serves plain HTTP on port 80. `oc expose service/name` creates exactly this. It is fine for a quick test in a lab namespace and almost nothing else. Shanaya's admin panel was one of these, so passwords crossed the internet in clear text.

#### Edge

An **edge** Route ends TLS at the router. The browser talks HTTPS to HAProxy, and HAProxy talks plain HTTP to the pod. If you give no certificate, the router uses its default wildcard certificate for the apps domain, which is fine for hosts under that domain. For a custom domain, pass your own.

```bash
oc create route edge admin \
  --service=admin-panel \
  --hostname=admin.medilink.example.in \
  --cert=admin.crt --key=admin.key --ca-cert=ca-chain.crt \
  --insecure-policy=Redirect
```

*Edge TLS with a company certificate. HTTP requests are redirected to HTTPS.*

The `--insecure-policy` flag sets `insecureEdgeTerminationPolicy`, which decides what happens to plain HTTP requests:

- **None:** plain HTTP is refused for this host. This is the default if you set nothing.
- **Allow:** plain HTTP is served as well as HTTPS. Not allowed on passthrough Routes.
- **Redirect:** plain HTTP gets a redirect to HTTPS. The usual choice for anything a browser opens.

---

## 3. Passthrough Routes

A **passthrough** Route does not decrypt anything. HAProxy reads only the host name the client sends in the TLS handshake, called SNI, picks the backend and forwards the encrypted bytes to the pod. The pod holds the certificate and ends TLS itself.

```bash
oc create route passthrough lab-gateway \
  --service=lab-gateway \
  --hostname=lab.medilink.example.in \
  --port=https
```

*The pod presents the certificate for lab.medilink.example.in and checks the hospital's client certificates itself.*

This is the right type when the application must see the original TLS session, for example to check client certificates in mutual TLS, as Shanaya's lab integration did. The price is that the router is blind to everything inside:

- No `path`; the whole host goes to one Service.
- No sticky session cookies; balancing falls back to the client's source address.
- No header based annotations such as HSTS, because the router never sees HTTP headers.
- `insecureEdgeTerminationPolicy` can only be `None` or `Redirect`.

> **Note**
> 
> If a client does not send SNI, the router cannot tell which passthrough Route it wants. Very old Java clients and some embedded devices still skip SNI, so test with the real client before choosing passthrough.

---

## 4. Reencrypt Routes

A **reencrypt** Route ends the browser's TLS at the router, so HAProxy can still read paths, set cookies and add headers, and then opens a new TLS connection to the pod. Traffic is encrypted on every hop.

![Reencrypt flow in two rows. First row: the browser connects with HTTPS using a public certificate. The router decrypts and reads the path and cookies, highlighted in yellow. The router opens a new TLS session that trusts the service CA, also yellow. Second row: the pod decrypts using its serving certificate secret, and the records API, a black box, has traffic encrypted on every hop.](../images/openshift-route-types/1796025712092-566647316.png)

*Two TLS sessions: browser to router, then router to pod.*

The router must trust the pod's certificate. The easiest way is the OpenShift **service CA**: annotate the Service and OpenShift writes a certificate for `records-api.care.svc` into a secret, which the pod mounts. When a reencrypt Route has no `destinationCACertificate`, the router trusts the service CA automatically.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: records-api
  namespace: care
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: records-api-tls
spec:
  selector:
    app: records-api
  ports:
    - name: https
      port: 8443
      targetPort: 8443
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: records-api
  namespace: care
spec:
  host: records.apps.ocp.medilink.example.in
  to:
    kind: Service
    name: records-api
  port:
    targetPort: https
  tls:
    termination: reencrypt
    insecureEdgeTerminationPolicy: Redirect
```

*The Service gets a serving certificate from the service CA, and the Route reencrypts to it.*

Once applied, the secret appears within seconds. On Shanaya's cluster the check looked like this; your ages will differ.

```bash
oc get secret records-api-tls -n care
oc get route -n care
```

```plaintext
NAME              TYPE                DATA   AGE
records-api-tls   kubernetes.io/tls   2      14s

NAME          HOST/PORT                              PATH   SERVICES      PORT    TERMINATION          WILDCARD
records-api   records.apps.ocp.medilink.example.in          records-api   https   reencrypt/Redirect   None
```

If the pod uses a certificate from a company CA instead, put that CA in `destinationCACertificate` or use `oc create route reencrypt --dest-ca-cert=ca.crt`.

---

## 5. Host Shapes: Generated, Custom, Path Based and Wildcard

| Host shape | Example | How you get it | Watch out for |
|---|---|---|---|
| Generated | records-care.apps.ocp.medilink.example.in | Leave `host` empty | Long names that leak namespace names |
| Custom | admin.medilink.example.in | Set `host` and a DNS CNAME | Needs a matching certificate |
| Path based | portal.medilink.example.in/api | Set `path` | Not possible with passthrough |
| Wildcard | *.clinics.medilink.example.in | `wildcardPolicy: Subdomain` | Must be allowed on the IngressController |

Wildcard Routes catch every host in a subdomain with one Route, which Shanaya's team used for clinic microsites such as `banjara-hills.clinics.medilink.example.in`. The router replaces the first label of `host` with a wildcard.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: clinic-sites
  namespace: clinics
spec:
  host: www.clinics.medilink.example.in
  wildcardPolicy: Subdomain
  to:
    kind: Service
    name: clinic-web
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*One Route serves every host under clinics.medilink.example.in.*

Wildcards are off by default because one namespace could otherwise catch traffic meant for others. A cluster admin enables them on the IngressController:

```bash
oc patch ingresscontroller/default -n openshift-ingress-operator \
  --type=merge -p '{"spec":{"routeAdmission":{"wildcardPolicy":"WildcardsAllowed"}}}'
```

Until then, the Route stays unadmitted and `oc describe route` shows that wildcard routes are not allowed.

---

## 6. Shanaya's Audit Fix

With the decision flow in hand, Shanaya mapped every service in one afternoon and spent the rest of the week testing.

1. **Admin panel:** replaced the plain Route with an edge Route, company certificate and `Redirect`, plus an IP allowlist annotation for the office range.
2. **Patient records API:** annotated the Service for a service CA certificate, switched the app to listen on 8443 with it, and changed the Route to `reencrypt`.
3. **Lab integration:** moved to `passthrough` so the app could check hospital client certificates itself, and confirmed the hospital's clients send SNI.
4. **Marketing site:** kept edge with `Redirect`; nothing sensitive, and the router can add HSTS.
5. **Clinic microsites:** one wildcard edge Route instead of 40 separate ones, after the admin allowed wildcards.
6. **Proof for the auditor:** exported `oc get route -A` showing the TERMINATION column for every Route.

> 💡 **What changed**
> 
> The apps did not change much. What changed was that each Route now matched what the data needed: encryption all the way for patient records, client certificates checked by the app that needed them, and no plain HTTP anywhere. The hospital's second audit passed in one round.

---

## 7. Common Myths

**✅ Pros**

- Reality: edge is often enough, but reencrypt exists for when policy needs encryption inside the cluster.
- Reality: passthrough hides paths, cookies and headers from the router.
- Reality: reencrypt keeps router features and still encrypts to the pod.
- Reality: wildcard Routes must be enabled on the IngressController first.

**❌ Cons**

- Myth: once the browser sees a padlock, the data is encrypted end to end.
- Myth: passthrough is simply the most secure choice for everything.
- Myth: you must choose between router features and encryption to the pod.
- Myth: any namespace can create a wildcard Route out of the box.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding a `path` to a passthrough Route | The Route is rejected | Use reencrypt if you need paths |
| Reencrypt to a pod serving plain HTTP | Router gets a handshake failure and returns 503 | Make the pod serve TLS on the target port |
| Edge with `Allow` on a login page | Credentials can travel over plain HTTP | Use `Redirect` |
| Custom host with no certificate | Browser shows a certificate mismatch | Attach a certificate for that host |
| Passthrough for clients without SNI | Router cannot pick the backend | Test the real client or use reencrypt |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the Route TLS types. | Edge, passthrough, reencrypt, plus plain HTTP with no TLS |
| Edge versus reencrypt? | Both end TLS at the router; reencrypt opens new TLS to the pod |
| When would you use passthrough? | Pod must own TLS, such as mutual TLS; no paths or cookies |
| What does insecureEdgeTerminationPolicy do? | None, Allow or Redirect for plain HTTP requests |
| How does the router trust a reencrypt backend? | destinationCACertificate, or the service CA by default |

#### A weak answer and a strong one

> There are secure and insecure routes. Secure ones use HTTPS.

> TLS can end at the router with edge, pass straight to the pod with passthrough, or end at the router and start again with reencrypt. Edge and reencrypt let HAProxy read paths and set cookies; passthrough only sees SNI, so no path routing. For a records API under a health audit I used reencrypt with a service CA certificate, and for a lab integration that checked client certificates I used passthrough. I always set Redirect for browser traffic.

---

## 10. Try This Today

On the free Developer Sandbox for Red Hat OpenShift, in about 30 minutes:

- **Deploy:** `oc new-app --name hello --image=quay.io/openshift/origin-hello-openshift`.
- **Plain and edge:** `oc expose service/hello --name=plain` and `oc create route edge secure --service=hello --insecure-policy=Redirect`. Compare `curl -I` on both hosts.
- **Service CA:** `oc annotate service hello service.beta.openshift.io/serving-cert-secret-name=hello-tls`, then `oc get secret hello-tls`.
- **Read the columns:** `oc get route` and explain the TERMINATION value of each Route.

---

## 11. Key Takeaways

- A route type combines TLS handling with host shape.
- Edge ends TLS at the router, passthrough ends it at the pod, and reencrypt does both.
- Passthrough means no paths, cookies or header features, because the router only sees SNI.
- The service CA gives reencrypt backends a trusted certificate with one Service annotation.
- Use Redirect for browser traffic and enable wildcards only when a team really needs them.
- Next up is **TLS routes**, which covers certificates on Routes in depth: where keys live, default certificates and how to rotate them safely.
