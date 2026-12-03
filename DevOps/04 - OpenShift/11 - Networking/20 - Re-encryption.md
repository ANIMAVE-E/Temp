# Re-encryption

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-re-encryption

Charvi was a platform engineer at a health tech company in Hyderabad that ran a lab reports portal on OpenShift. About 2.4 lakh patients downloaded blood test and scan reports from it every month, and a large hospital chain paid roughly ₹1.8 crore a year to use it. In October the hospital's security auditors sent a finding with a 21 day deadline: patient data travelled in plain HTTP inside the cluster, between the OpenShift router and the `records` pods. The route was an edge route, so TLS ended at the router.

Charvi's first attempt was quick and wrong. At 7 PM on a weekday Charvi changed the route's termination to `reencrypt` and applied it. For the next 11 minutes every request to the portal returned `503 Service Unavailable`, and the support desk took 140 calls before the change was rolled back. The pods were still serving plain HTTP, and the router had no idea how to trust them even if they had served TLS. Re-encryption needs both halves set up properly, and this lesson walks through both.

![Map of this topic. A black header node, Re-encryption, points to six parts. Two TLS sessions, with the router in the middle. Service serving certs, free certificates from the cluster. Creating the route, with oc and YAML. Trusting the pod, the destination CA. Debugging 503s, Charvi's audit fix. And interview questions, what they really ask.](../images/openshift-re-encryption/1796025363035-812857001.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Re-encrypt Route Is

> 💡 **In one line**
> 
> A re-encrypt route is an OpenShift Route with `tls.termination: reencrypt`, where the router ends the client's TLS session with the route's certificate, reads the HTTP request, and then opens a brand new TLS session to the pod, checking the pod's certificate against a destination CA.

OpenShift has three secure route types. **Edge** ends TLS at the router and sends plain HTTP to the pod. **Passthrough** never decrypts at the router and lets the pod do the whole handshake. **Re-encrypt** sits in the middle: the router decrypts, so it can still do HTTP things, and then encrypts again before the traffic leaves the router.

That middle position is why re-encrypt is so common in banks, hospitals and government projects. Auditors get encryption on every network hop, and the platform team keeps path based routing, sticky cookies and the `X-Forwarded-For` header.

> Edge protects the internet hop. Re-encrypt protects the internet hop and the cluster hop.

---

## 2. Two TLS Sessions, One Request

It helps to picture the two sessions separately. Each has its own certificate, its own handshake and its own trust check.

![Path of a re-encrypt request from top to bottom. A browser or mobile app sends HTTPS to the records.apps host. The router pod, HAProxy, highlighted in yellow, uses the public certificate to end TLS session one. The router reads HTTP, so it sees paths, cookies and headers. It then opens a new TLS session, also yellow, and checks the pod against the destination CA. The records pod, in black, serves a service certificate on port 8443.](../images/openshift-re-encryption/1796025363950-615577693.png)

*The router decrypts in memory, makes its routing decision, and encrypts again before the request leaves the router pod.*

- **Session one:** between the client and the router. The router presents the certificate from the route, or the Ingress Controller's default wildcard certificate if the route has none.
- **Router work:** HAProxy reads the Host header, the path and the router's sticky cookie, and adds forwarded headers, exactly as it would for an edge route.
- **Session two:** between the router and the pod. The pod presents its own certificate, and the router verifies it against the `destinationCACertificate` on the route or, if that field is empty, against the cluster's service CA.
- **Failure mode:** if the second handshake fails, the router marks the pod as unavailable and the client sees a 503, not a certificate warning.

That last point confused Charvi on the first night. The browser showed a perfectly valid padlock, because session one was fine. The failure was entirely in session two, which the browser never sees.

---

## 3. Service Serving Certificates: The Easy Pod Side

The pod needs a certificate and key. You could request one from your company CA, but OpenShift can issue one for free. The **service CA operator** watches for a Service annotation and creates a TLS secret signed by the cluster's internal service CA.

```bash
oc annotate service records \
  service.beta.openshift.io/serving-cert-secret-name=records-tls \
  -n health-prod
oc get secret records-tls -n health-prod
```

*The annotation value is the name of the secret the operator creates in the same namespace.*

On an OpenShift 4.18 cluster the output looks like this; ages and names will differ.

```plaintext
service/records annotated
NAME          TYPE                DATA   AGE
records-tls   kubernetes.io/tls   2      4s
```

Look inside the certificate to see who it is for and who signed it.

```bash
oc get secret records-tls -n health-prod -o jsonpath='{.data.tls\.crt}' \
  | base64 -d | openssl x509 -noout -subject -issuer -ext subjectAltName
```

```plaintext
subject=CN=records.health-prod.svc
issuer=CN=openshift-service-serving-signer@1729500000
X509v3 Subject Alternative Name: 
    DNS:records.health-prod.svc, DNS:records.health-prod.svc.cluster.local
```

- **Names:** the certificate is valid for the Service's internal DNS names, which is exactly the name the router connects to.
- **Issuer:** the internal service serving signer. No browser trusts it, which is fine because only the router talks to the pod.
- **Rotation:** the operator renews the secret before it expires. Your app must reload the files or the pods must restart to pick up the new certificate.
- **Trust:** every pod gets the service CA bundle at `/var/run/secrets/kubernetes.io/serviceaccount/service-ca.crt`, and the router uses it automatically for re-encrypt routes with no destination CA.

---

## 4. Making the Pod Serve TLS

Now the app has to listen on TLS. Charvi's records service was a Node.js app, and its team added two environment variables that point at the certificate files. The Service port is renamed `https` and moved to 8443.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: records
  namespace: health-prod
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: records-tls
spec:
  selector:
    app: records
  ports:
    - name: https
      port: 8443
      targetPort: 8443
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: records
  namespace: health-prod
spec:
  replicas: 4
  selector:
    matchLabels:
      app: records
  template:
    metadata:
      labels:
        app: records
    spec:
      containers:
        - name: app
          image: quay.io/example/records:3.2.0
          ports:
            - name: https
              containerPort: 8443
          env:
            - name: TLS_CERT_FILE
              value: /etc/tls/tls.crt
            - name: TLS_KEY_FILE
              value: /etc/tls/tls.key
          volumeMounts:
            - name: tls
              mountPath: /etc/tls
              readOnly: true
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8443
              scheme: HTTPS
            periodSeconds: 10
      volumes:
        - name: tls
          secret:
            secretName: records-tls
```

*records-app.yaml: the annotation lives in Git with the Service, so a fresh namespace gets its certificate automatically.*

Notice `scheme: HTTPS` on the readiness probe. The kubelet does not verify the certificate for HTTPS probes, so the self signed looking service certificate is fine there. Without that line the probe would send plain HTTP to a TLS port and the pod would never become ready.

---

## 5. Creating the Re-encrypt Route

With the pod side ready, create the route. Charvi's team had a public certificate for `records.apps.prod.example.in` from their CA, so it goes on the route for session one.

```bash
oc create route reencrypt records \
  --service=records \
  --port=https \
  --hostname=records.apps.prod.example.in \
  --cert=records-public.crt \
  --key=records-public.key \
  --ca-cert=public-ca-chain.crt \
  --insecure-policy=Redirect \
  -n health-prod
oc get route records -n health-prod
```

*No `--dest-ca-cert` here, because the pod uses a service serving certificate and the router trusts the service CA by default.*

```plaintext
route.route.openshift.io/records created
NAME      HOST/PORT                      PATH   SERVICES   PORT    TERMINATION          WILDCARD
records   records.apps.prod.example.in          records    https   reencrypt/Redirect   None
```

The same route as YAML, which is what you keep in Git. The certificate fields are shortened here; in a real repo they come from a sealed or external secret process, never plain text.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: records
  namespace: health-prod
spec:
  host: records.apps.prod.example.in
  to:
    kind: Service
    name: records
    weight: 100
  port:
    targetPort: https
  tls:
    termination: reencrypt
    insecureEdgeTerminationPolicy: Redirect
    certificate: |
      -----BEGIN CERTIFICATE-----
      MIIF...public server certificate...
      -----END CERTIFICATE-----
    key: |
      -----BEGIN PRIVATE KEY-----
      MIIE...private key...
      -----END PRIVATE KEY-----
    caCertificate: |
      -----BEGIN CERTIFICATE-----
      MIIF...intermediate CA...
      -----END CERTIFICATE-----
  wildcardPolicy: None
```

*records-route.yaml*

- **certificate, key, caCertificate:** used for session one. Leave them out and the router serves the default wildcard certificate of the Ingress Controller.
- **destinationCACertificate:** used for session two. Leave it out only when the pod uses a service serving certificate.
- **insecureEdgeTerminationPolicy:** `None`, `Allow` or `Redirect`. For patient data, `Redirect` is the sensible choice.
- **spec.path:** allowed, because the router reads HTTP. You can send `/reports` and `/admin` to different services.

#### When the pod uses your own CA

Some teams must use the company CA for every certificate, even inside the cluster. Then the router cannot use the service CA, and you must hand it the CA that signed the pod's certificate.

```bash
oc create route reencrypt records \
  --service=records \
  --port=https \
  --hostname=records.apps.prod.example.in \
  --cert=records-public.crt \
  --key=records-public.key \
  --dest-ca-cert=internal-ca.crt \
  -n health-prod
```

*`--dest-ca-cert` fills `spec.tls.destinationCACertificate`, the CA the router uses to verify the pod.*

> **Note**
> 
> Give the pod's certificate the Service DNS names, such as records.health-prod.svc, as Subject Alternative Names. The router connects to the pod through the Service, so a certificate issued only for the public host name is a common reason for the second handshake to fail.

---

## 6. Edge, Re-encrypt and Passthrough Side by Side

| Feature | Edge | Re-encrypt | Passthrough |
|---|---|---|---|
| Where client TLS ends | Router | Router | Pod |
| Router to pod traffic | Plain HTTP | New TLS session | Original TLS stream |
| Certificates needed | Route or default | Route plus pod | Pod only |
| Path routing and sticky cookies | Yes | Yes | No |
| X-Forwarded-For header | Yes | Yes | No |
| Client certificate reaches the app | No | No | Yes |
| Extra CPU cost | Lowest | Two handshakes per new connection | Only at the pod |

Re-encrypt costs a little more CPU because there are two handshakes, but the router reuses backend connections where it can. For a reports portal like Charvi's the difference did not show up in response times.

---

## 7. Debugging a 503 After Switching to Re-encrypt

Most re-encrypt incidents look the same: the padlock is fine and the router serves its *Application is not available* page with a 503. Work through it in order.

![Troubleshooting flow for a 503. The black start node says the route returns 503 after the re-encrypt switch. First yellow question: does the target port actually speak TLS? If no, fix the Service port and point it at the TLS port. If yes, second yellow question: is the pod certificate signed by a CA the router trusts? If no, use a service certificate or set the destination CA. If yes, check readiness and the endpoints of the Service.](../images/openshift-re-encryption/1796025364645-482145811.png)

*Most re-encrypt 503s come from the second TLS session, which the browser never sees.*

The fastest test is to play the router yourself from a throwaway pod in the same namespace, using the same CA bundle the router trusts.

```bash
oc run tls-check --rm -it --restart=Never -n health-prod \
  --image=registry.access.redhat.com/ubi9/ubi -- \
  curl -s --cacert /var/run/secrets/kubernetes.io/serviceaccount/service-ca.crt \
  https://records.health-prod.svc:8443/healthz
```

*If this call fails, the router will fail too.*

```plaintext
{"status":"ok"}
pod "tls-check" deleted
```

On Charvi's first failed night the same check would have printed `curl: (35) OpenSSL/3.0.7: error:0A00010B:SSL routines::wrong version number`, which is what curl says when it speaks TLS to a port serving plain HTTP. One minute of checking would have saved 11 minutes of outage.

---

## 8. Charvi's Fix, Step by Step

1. **Annotate the Service** with `serving-cert-secret-name: records-tls` and wait for the secret.
2. **Ship the TLS build** of the records app listening on 8443, with the secret mounted and an HTTPS readiness probe.
3. **Test session two** from a throwaway UBI pod with the service CA bundle.
4. **Switch the route** to re-encrypt from Git, keeping the public certificate for session one.
5. **Check from outside** with `curl -I https://records.apps.prod.example.in/healthz` and confirm a 200.
6. **Add a NetworkPolicy** so only the router namespace can reach port 8443, and send the auditors the route YAML as evidence.

The second change window took 25 minutes with zero failed requests. The auditors closed the finding nine days before the deadline, and the hospital contract renewed in December.

> 💡 **What changed**
> 
> The route change itself was one line. What Charvi learned was that re-encrypt is two TLS sessions, and the second one needs a pod that really speaks TLS and a CA the router really trusts. Setting up and testing that half first turned a risky switch into a boring one.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the router decrypts briefly in memory, which is why it can still route by path and set cookies.
- Reality: service serving certificates are free and rotate automatically.
- Reality: a 503 usually means the second TLS session failed, not the public certificate.
- Reality: the client certificate stops at the router, so mutual TLS at the app needs passthrough.

**❌ Cons**

- Myth: re-encrypt means traffic is never decrypted anywhere in the middle.
- Myth: you must buy a second certificate for every pod.
- Myth: a valid padlock in the browser proves the route works.
- Myth: re-encrypt lets the app verify client certificates.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Switching the route before the pod serves TLS | Every request returns 503 | Ship and test the TLS pod first |
| Pod cert only has the public host name | Second handshake fails verification | Include the Service DNS names |
| Company CA cert without destination CA | Router does not trust the pod | Set destinationCACertificate |
| Readiness probe without scheme HTTPS | Pods never become ready | Set scheme: HTTPS on the probe |
| App never reloads rotated certificates | Pods break when the old cert expires | Reload on file change or restart on rotation |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a re-encrypt route? | Router ends client TLS, reads HTTP, opens a new TLS session to the pod |
| How does the router trust the pod? | destinationCACertificate, or the service CA when that field is empty |
| What are service serving certificates? | Service annotation, service CA operator, TLS secret for svc DNS names |
| Re-encrypt or passthrough for mutual TLS? | Passthrough, because the client certificate ends at the router in re-encrypt |
| Why would a re-encrypt route return 503? | Pod port is not TLS, or the pod certificate is not trusted |

#### A weak answer and a strong one

> Re-encrypt encrypts the traffic two times, so it is more secure than edge.

> With re-encrypt the router terminates the client TLS with the route certificate, so it can still do path routing and cookies, then opens a second TLS session to the pod and verifies it against the destination CA, or the service CA if none is set. I usually pair it with service serving certificates. When I moved a reports portal to it, I tested the pod side from a UBI pod with the service CA bundle before switching the route.

The strong answer explains both sessions, names how trust works and shows a safe rollout habit. That is what separates someone who has run it from someone who has read about it.

---

## 11. Try This Today

Practise on the free Developer Sandbox for Red Hat OpenShift or on OpenShift Local (CRC).

- **Get a certificate:** create a Service for any app and annotate it with `service.beta.openshift.io/serving-cert-secret-name`.
- **Serve TLS:** run an image that serves HTTPS on 8443 with the secret mounted at `/etc/tls`.
- **Expose it:** run `oc create route reencrypt demo --service=demo --port=https` and open the host in a browser.
- **Break it:** point the route at a plain HTTP port and watch the 503 appear, then fix it.

---

## 12. Key Takeaways

- A re-encrypt route has two TLS sessions: client to router and router to pod.
- The router reads HTTP in between, so paths, sticky cookies and forwarded headers keep working.
- Service serving certificates give pods free, auto rotated certificates that the router trusts by default.
- Use destinationCACertificate when the pod's certificate comes from your own CA.
- A 503 with a valid padlock almost always means the second session failed.
- Next up is **HTTP/2**, which shows how the router negotiates HTTP/2 with clients and pods, and why gRPC services need it end to end.
