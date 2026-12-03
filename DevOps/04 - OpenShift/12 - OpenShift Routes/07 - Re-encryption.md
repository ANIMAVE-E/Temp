# Re-encryption

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-re-encryption-2

Anika was a DevOps engineer at a health insurance claims processor in Chennai. The customer portal on OpenShift had two parts behind one host name: `/claims` for uploading hospital bills and `/policy` for policy details. About 25,000 customers used it every day, and some of those bills carried diagnosis details. Then an external security audit came back with a high severity finding: traffic from the OpenShift router to the pods travelled as plain HTTP over the cluster network. The team had 30 days to fix it.

A colleague suggested passthrough routes, and on a Friday evening the team tried it in staging. Encryption to the pods worked, but the router could no longer split `/claims` and `/policy` by path, and the fraud team's rules, which depended on the `X-Forwarded-For` header to see the customer's IP, went blind. Staging was rolled back within an hour. Anika needed the router to read HTTP and still keep every byte encrypted on the way to the pod. That combination is called **re-encryption**.

![Map of this topic. A black header node, Re-encryption, points to six parts. Two TLS legs, client to router and router to pod. The two certificates, front and destination. Service serving certs, free certificates from OpenShift. Creating the route with oc and YAML with paths. When it breaks, 503 and trust errors. And interview questions, what they really ask.](../images/openshift-re-encryption-2/1796025391063-639788686.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Re-encryption Is

> 💡 **In one line**
> 
> A re-encrypt route is an OpenShift Route with `tls.termination: reencrypt`, where the router terminates the client's TLS, reads and routes the HTTP request, then opens a brand new TLS connection to the pod and verifies the pod's certificate before sending the request.

Think of it as edge termination plus a second, private TLS connection. The router still sees plain HTTP for a brief moment in its own memory, which is what lets it route by path, add headers and set sticky cookies. But nothing ever crosses the network unencrypted: not between the user and the router, and not between the router and the pod.

That is why re-encrypt is the usual answer when a security team says "encrypt in transit everywhere" and the application team still needs the router's HTTP features.

> Edge protects the internet leg. Re-encrypt protects both legs and keeps the router useful.

---

## 2. How a Request Flows Through a Re-encrypt Route

![Path of a request through a re-encrypt route from top to bottom. The browser sends HTTPS to the portal.apps host. The router, in yellow, decrypts using the front certificate and reads the path. The router adds headers such as X-Forwarded-For and the sticky cookie. The router, in yellow, opens a new TLS connection to the pod and verifies it against the destination CA. The claims pod, in black, serves TLS on port 8443.](../images/openshift-re-encryption-2/1796025391804-669490293.png)

*Two separate TLS connections. The router is the only place the request is ever plain text.*

- **Front leg:** the browser does a TLS handshake with the router. The router presents the route's certificate, or the Ingress Controller's default wildcard certificate if the route has none.
- **Inside the router:** HAProxy decrypts, matches host and path, adds `X-Forwarded-For`, `X-Forwarded-Proto` and `Forwarded` headers, and handles the sticky cookie.
- **Back leg:** the router connects to a pod IP over TLS. It refuses the connection if the pod's certificate does not chain to the trusted destination CA.
- **Backend name:** re-encrypt routes appear in the router's HAProxy config as backends named like `be_secure:claims-prod:claims`.

---

## 3. The Two Certificates and Where They Come From

Most confusion about re-encrypt comes from mixing up the two certificates. Each leg has its own.

|  | Front leg (client to router) | Back leg (router to pod) |
|---|---|---|
| Who presents the certificate | The router | The pod |
| Who must trust it | Browsers and API clients | Only the router |
| Name on the certificate | The public host, for example portal.apps.prod.example.in | Usually the service name, for example claims.claims-prod.svc |
| Route fields | certificate, key, caCertificate | destinationCACertificate |
| If you leave the fields empty | Router uses the Ingress Controller default certificate | Router trusts the OpenShift service CA |
| Typical source | Public CA, company CA or cert-manager | Service serving certificate or company CA |

The last two rows are the shortcut. For a host under the cluster's `*.apps` domain with service serving certificates on the pods, you can create a re-encrypt route with no certificate fields at all, and both legs still work.

---

## 4. Service Serving Certificates: Free Certificates for Pods

OpenShift runs a **service-ca operator**. Annotate a Service, and it creates a TLS secret for that Service, signed by the cluster's service CA, and rotates it automatically before it expires.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: claims
  namespace: claims-prod
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: claims-tls
spec:
  selector:
    app: claims
  ports:
    - name: https
      port: 8443
      targetPort: 8443
```

*claims-service.yaml: the annotation asks for a secret named claims-tls.*

![How the pod gets a trusted certificate, in two rows. First row: annotate the Service with serving-cert-secret-name. The service-ca operator, in yellow, signs a certificate. A secret named claims-tls is created with tls.crt and tls.key. Second row: the pod mounts the secret and serves TLS on 8443. The router, in black, trusts it because it uses the service CA by default.](../images/openshift-re-encryption-2/1796025392620-991016740.png)

*One annotation gives the pod a certificate the router already trusts.*

Check what the operator created. On an OpenShift 4.18 cluster the output looks like this; the timestamp in the issuer will differ on yours.

```bash
oc get secret claims-tls -n claims-prod -o jsonpath='{.data.tls\.crt}' \
  | base64 -d \
  | openssl x509 -noout -subject -issuer -ext subjectAltName
```

```plaintext
subject=CN=claims.claims-prod.svc
issuer=CN=openshift-service-serving-signer@1729500000
X509v3 Subject Alternative Name: 
    DNS:claims.claims-prod.svc, DNS:claims.claims-prod.svc.cluster.local
```

> **Note**
> 
> Service serving certificates are only trusted inside the cluster. Never put them on the front leg, because browsers do not know the service CA.

---

## 5. Making the Pod Speak TLS

The claims app is a Python service run by gunicorn. Gunicorn can serve TLS directly with two flags, using the files from the mounted secret.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims
  namespace: claims-prod
spec:
  replicas: 4
  selector:
    matchLabels:
      app: claims
  template:
    metadata:
      labels:
        app: claims
    spec:
      containers:
        - name: app
          image: quay.io/example/claims:5.2.0
          command: ["gunicorn"]
          args:
            - --bind=0.0.0.0:8443
            - --certfile=/etc/tls/tls.crt
            - --keyfile=/etc/tls/tls.key
            - --workers=3
            - claims.wsgi:app
          ports:
            - containerPort: 8443
              name: https
          readinessProbe:
            httpGet:
              path: /claims/health
              port: 8443
              scheme: HTTPS
          volumeMounts:
            - name: tls
              mountPath: /etc/tls
              readOnly: true
      volumes:
        - name: tls
          secret:
            secretName: claims-tls
```

*claims-deployment.yaml*

Note `scheme: HTTPS` on the readiness probe. Without it the kubelet sends plain HTTP to a TLS port, the probe fails, and the pod never becomes ready. The kubelet does not verify the certificate on HTTPS probes, so the service CA is fine here.

---

## 6. Creating the Re-encrypt Routes

Anika needed two routes on the same host, split by path. Here is the claims route as YAML.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: claims
  namespace: claims-prod
  annotations:
    haproxy.router.openshift.io/hsts_header: max-age=31536000;includeSubDomains
spec:
  host: portal.apps.prod.example.in
  path: /claims
  to:
    kind: Service
    name: claims
  port:
    targetPort: https
  tls:
    termination: reencrypt
    insecureEdgeTerminationPolicy: Redirect
```

*claims-route.yaml: no certificate fields, so the default certificate and the service CA are used.*

The policy service was older and used a certificate from the company's internal CA, not a service serving certificate. For that route Anika passed the company CA as the destination CA, so the router would trust it.

```bash
oc create route reencrypt policy \
  --service=policy \
  --port=https \
  --hostname=portal.apps.prod.example.in \
  --path=/policy \
  --dest-ca-cert=company-root-ca.pem \
  --insecure-policy=Redirect \
  -n claims-prod
oc get routes -n claims-prod
```

*`--dest-ca-cert` fills `destinationCACertificate`. Add `--cert`, `--key` and `--ca-cert` only for a custom front certificate.*

```plaintext
route.route.openshift.io/policy created
NAME     HOST/PORT                     PATH      SERVICES   PORT    TERMINATION          WILDCARD
claims   portal.apps.prod.example.in   /claims   claims     https   reencrypt/Redirect   None
policy   portal.apps.prod.example.in   /policy   policy     https   reencrypt/Redirect   None
```

Both routes share one host, which passthrough could never do. Each path goes to its own Service, and both back legs are encrypted.

---

## 7. When Re-encrypt Breaks

The most common failure is the router refusing the back leg. Users then see the router's standard *Application is not available* page with a 503 status, even though the pods are running and ready.

```bash
curl -sk -o /dev/null -w '%{http_code}\n' https://portal.apps.prod.example.in/policy/health
```

```plaintext
503
```

| Symptom | Likely cause | Fix |
|---|---|---|
| 503 on every request | Pod serves plain HTTP on the target port | Serve TLS in the pod, or use an edge route |
| 503 after switching certificates | Pod certificate not signed by the destination CA | Set destinationCACertificate to the right CA, or use a service serving cert |
| Browser warning about the certificate | Front leg uses the default cert on a custom host | Add certificate, key and caCertificate to the route |
| Pod never ready | Readiness probe uses HTTP on a TLS port | Set scheme: HTTPS on the probe |

A quick check from inside the cluster tells you which side is wrong. If `oc exec deploy/claims -- curl -sk https://localhost:8443/claims/health` works but the route returns 503, the problem is trust between router and pod, not the app.

---

## 8. Anika's Fix, Step by Step

1. **Annotate the Service:** added `serving-cert-secret-name: claims-tls` and changed the port to 8443 named `https`.
2. **Serve TLS in the pod:** mounted the secret and started gunicorn with `--certfile` and `--keyfile`, with an HTTPS readiness probe.
3. **Switch the routes:** changed `termination` from `edge` to `reencrypt` on `/claims`, and added the company CA as the destination CA on `/policy`.
4. **Turn on HSTS:** added the `hsts_header` annotation so browsers always use HTTPS.
5. **Test both legs:** checked the public certificate with `openssl s_client`, confirmed 200 responses on both paths and confirmed the fraud rules still saw `X-Forwarded-For`.
6. **Show the auditors:** shared the route YAML, the service CA certificate details and a packet capture showing only TLS on the pod network.

The whole change went out in one release, 9 days before the audit deadline. The finding was closed, path routing kept working, and the fraud team never noticed anything had changed.

> 💡 **What changed**
> 
> Anika did not give up any router feature to get encryption. Re-encrypt kept the router as the place that reads HTTP, and simply added a second TLS connection behind it. Service serving certificates made the back leg almost free to set up.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the back leg is a real TLS connection, so traffic on the pod network is encrypted.
- Reality: for apps domain hosts you can often leave every certificate field empty.
- Reality: the extra handshake costs some router CPU, and keep alive connections reduce it.
- Reality: the router must decrypt to route by path, which is exactly what re-encrypt allows.

**❌ Cons**

- Myth: re-encrypt is just edge with a different name.
- Myth: re-encrypt always needs four certificates pasted into the route.
- Myth: double TLS makes the app noticeably slow for users.
- Myth: you can route by path without decrypting.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a service serving cert on the front leg | Browsers reject the internal CA | Use a public or company cert for the public host |
| Forgetting destinationCACertificate for a custom CA | Router distrusts the pod and returns 503 | Pass --dest-ca-cert with the CA that signed the pod cert |
| Keeping the readiness probe on HTTP | Pods never become ready | Use scheme: HTTPS |
| Pointing targetPort at the old HTTP port | Router speaks TLS to a plain HTTP server | Target the TLS port by name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a re-encrypt route? | Router terminates TLS, routes HTTP, opens new TLS to the pod |
| Edge vs re-encrypt vs passthrough? | Where TLS ends, which router features remain, who holds certs |
| What is destinationCACertificate for? | The CA the router uses to verify the pod's certificate |
| What if you leave it empty? | Router trusts the OpenShift service CA, which fits service serving certs |
| Re-encrypt route returns 503, pods are ready. Next step? | Check the pod serves TLS on targetPort and its cert chains to the destination CA |

#### A weak answer and a strong one

> Re-encrypt means the traffic is encrypted twice, so it is more secure.

> Re-encrypt has two TLS legs. The router terminates the client's TLS with the route or default certificate, routes by host and path and adds forwarded headers, then opens new TLS to the pod and checks the pod's certificate against destinationCACertificate, or the service CA if that is empty. I used it with service serving certificates to close an audit finding without losing path routing.

The strong answer separates the two legs, names the field that controls trust and ties it to a real reason.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local (CRC).

- **Deploy a TLS app:** create a Service with the `serving-cert-secret-name` annotation and a Deployment that serves HTTPS on 8443 using that secret. The image `registry.access.redhat.com/ubi9/python-312` plus a tiny Flask app with gunicorn works.
- **Expose it:** run `oc create route reencrypt demo --service=demo --port=https` with no certificate flags.
- **Test it:** `curl -sI https://HOST/` should return 200.
- **Break it:** add `--dest-ca-cert` with some unrelated CA file and watch the route return 503. Then remove it and watch it recover.

---

## 12. Key Takeaways

- Re-encrypt has two TLS legs: client to router and router to pod.
- The router can still route by path, add X-Forwarded-For and set sticky cookies.
- Front certificate fields are for clients; destinationCACertificate is for trusting the pod.
- Empty destination CA means the router trusts the service CA, which pairs with service serving certificates.
- A 503 with ready pods usually means a TLS or trust problem on the back leg.
- Next up is **Wildcard routes**, which shows how one route can serve every subdomain of a domain, such as a separate host for each customer.
