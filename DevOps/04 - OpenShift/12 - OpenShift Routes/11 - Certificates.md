# Certificates

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-certificates

Saanvi was a site reliability engineer at a digital lending company in Hyderabad. Borrowers paid their EMIs through `pay.example.com`, an edge route on OpenShift. At 12:00 AM on a Sunday the route's certificate expired. The Android app refused the connection, browsers showed a full page warning, and auto debit callbacks from the payment partner failed their TLS checks.

By the time Saanvi was paged at 2:40 AM, 11,200 EMI payments had failed. The certificate had been bought a year earlier and pasted straight into the route YAML. The renewal reminder email went to an engineer who had left in March. Getting a new certificate, pasting it into the route and checking it took until 5:10 AM. On Monday the head of engineering asked a simple question: how many other routes have a date bomb like this one? Nobody knew.

![Map of this topic. A black header node reads Certificates and points to six parts. Where certs live, router, route and secret. Default certificate, the apps wildcard. Route certificates, edge and reencrypt. Automatic renewal, cert-manager. At work, Saanvi's expired cert. And interview questions, what they really ask.](../images/openshift-certificates/1796025641629-740555208.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Certificates Do for Routes

> 💡 **In one line**
> 
> A TLS certificate proves to the client that it is talking to the real owner of a host name, and in OpenShift the router presents either its default wildcard certificate or a certificate attached to the route, so every HTTPS route depends on a valid, matching, unexpired certificate.

A certificate binds a host name to a public key and is signed by a certificate authority, or CA, that the client trusts. Browsers and phones trust a list of public CAs. When the router answers a request for `pay.example.com`, the client checks three things: the name matches, a trusted CA signed it, and today's date is between `notBefore` and `notAfter`. Fail any one and the connection stops.

On OpenShift you deal with certificates in three places: the router's default certificate for the cluster's apps domain, certificates attached to individual routes, and certificates that pods use behind re-encrypt routes. Each one expires on its own schedule.

---

## 2. Where Certificates Live in OpenShift

| Certificate | Where it lives | Who renews it | Use it for |
|---|---|---|---|
| Router default certificate | Secret router-certs-default in openshift-ingress | Ingress Operator, signed by its own CA | Generated hosts on labs and test clusters |
| Custom default certificate | Your Secret in openshift-ingress, named on the IngressController | You, or your automation | Generated hosts on production clusters |
| Certificate pasted in the route | spec.tls.certificate and spec.tls.key | You, by hand | Quick setups only |
| Secret referenced by the route | kubernetes.io/tls Secret, via spec.tls.externalCertificate | cert-manager or another tool | Custom domains in production |
| Service serving certificate | Secret created by the service CA for a Service | Service CA Operator, automatically | The pod side of re-encrypt routes |

If a route has no certificate of its own, the router falls back to the default one. That is fine for `*.apps` names and wrong for every custom domain.

---

## 3. The Router's Default Certificate

A fresh cluster's router uses a wildcard certificate that the Ingress Operator signs with its own CA. Browsers do not trust that CA, which is why new clusters show warnings. Production clusters usually replace it with a wildcard certificate from a trusted CA.

```bash
oc -n openshift-ingress-operator get ingresscontroller default -o jsonpath='{.spec.defaultCertificate.name}{"\n"}'
echo | openssl s_client -connect console-openshift-console.apps.prod.ocp.example.com:443 -servername console-openshift-console.apps.prod.ocp.example.com 2>/dev/null | openssl x509 -noout -subject -issuer -enddate
```

*An empty first line means the operator's own certificate is in use. The openssl line shows what the router really serves.*

On a cluster that still uses the operator's certificate the output looks like this; names and dates will differ.

```plaintext

subject=CN=*.apps.prod.ocp.example.com
issuer=CN=ingress-operator@1761904387
notAfter=Oct 31 09:53:09 2028 GMT
```

#### Replacing it with a trusted wildcard

```bash
oc -n openshift-ingress create secret tls custom-apps-cert --cert=wildcard-apps-fullchain.crt --key=wildcard-apps.key
oc -n openshift-ingress-operator patch ingresscontroller/default --type=merge -p '{"spec":{"defaultCertificate":{"name":"custom-apps-cert"}}}'
```

*The Secret must be in openshift-ingress. The certificate file should hold the full chain, server certificate first.*

```plaintext
secret/custom-apps-cert created
ingresscontroller.operator.openshift.io/default patched
```

The operator then rolls out new router pods with the new certificate. When this wildcard is renewed, you update the same Secret and the routers pick it up.

---

## 4. Certificates on Edge and Re-encrypt Routes

A route with its own certificate overrides the default for its host. The older way puts PEM text right into the route: `certificate`, `key` and optionally `caCertificate` for the intermediate chain. That is what Saanvi's team did, and it has two problems. The private key sits in plain sight in the Route object, and nothing renews it.

Recent OpenShift 4 releases let a route point at a normal TLS Secret instead, using `spec.tls.externalCertificate`. The router reads the Secret through its own service account, so you grant it read access to that one Secret. Check your cluster version's documentation, because this field arrived later than the rest of the route API.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: router-read-pay-tls
  namespace: payments
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    resourceNames: ["pay-example-com-tls"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: router-read-pay-tls
  namespace: payments
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: router-read-pay-tls
subjects:
  - kind: ServiceAccount
    name: router
    namespace: openshift-ingress
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: pay
  namespace: payments
spec:
  host: pay.example.com
  to:
    kind: Service
    name: pay
  port:
    targetPort: https
  tls:
    termination: reencrypt
    insecureEdgeTerminationPolicy: Redirect
    externalCertificate:
      name: pay-example-com-tls
```

*pay-route.yaml: a Role that lets the router read one Secret, the binding to the router service account, and a re-encrypt route that uses the Secret.*

#### The pod side of re-encrypt

With `reencrypt`, the router opens a second TLS connection to the pod, so the pod needs a certificate too. OpenShift can create one for any Service through an annotation. The service CA signs it for `pay.payments.svc`, and the router trusts that CA automatically when the route leaves `destinationCACertificate` empty.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: pay
  namespace: payments
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: pay-serving-tls
spec:
  selector:
    app: pay
  ports:
    - name: https
      port: 8443
      targetPort: 8443
```

*pay-service.yaml: the annotation asks the service CA to create the Secret pay-serving-tls with tls.crt and tls.key for the pod to mount.*

![Two TLS hops on a re-encrypt route, top to bottom. The browser, which trusts public CAs, connects over TLS 1, signed by a public CA, to the router, highlighted in yellow, which serves the route certificate for pay.example.com. The router opens TLS 2, checked against the service CA, to reach the pod, highlighted in yellow, which presents its service serving certificate. The final black node says the traffic is encrypted on both hops and each certificate renews alone.](../images/openshift-certificates/1796025643044-821962675.png)

*A re-encrypt route uses two different certificates, signed by two different CAs.*

---

## 5. Automatic Renewal With cert-manager

The real fix for Saanvi's problem is to stop handling certificates by hand. The **cert-manager Operator for Red Hat OpenShift**, installed from OperatorHub, requests certificates from an issuer, stores them in Secrets and renews them before they expire. By default it renews when two thirds of a certificate's life has passed.

![cert-manager flow in two rows. First row: a Certificate resource for pay.example.com goes to cert-manager, highlighted in yellow, which asks the issuer, Let's Encrypt, using an HTTP-01 challenge. Second row: the result is a TLS Secret named pay-example-com-tls, highlighted in yellow, which the Route references through externalCertificate, and the router serves it, renewed before expiry, shown in black.](../images/openshift-certificates/1796025642351-765677877.png)

*cert-manager keeps the Secret fresh. The route only points at it.*

```yaml
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: platform@example.com
    privateKeySecretRef:
      name: letsencrypt-prod-account
    solvers:
      - http01:
          ingress:
            ingressClassName: openshift-default
```

*cluster-issuer.yaml: a Let's Encrypt issuer that answers HTTP-01 challenges through OpenShift's default ingress class.*

```yaml
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: pay-example-com
  namespace: payments
spec:
  secretName: pay-example-com-tls
  dnsNames:
    - pay.example.com
  issuerRef:
    name: letsencrypt-prod
    kind: ClusterIssuer
```

*pay-certificate.yaml: cert-manager will create and renew the Secret pay-example-com-tls.*

```bash
oc apply -f cluster-issuer.yaml -f pay-certificate.yaml
oc -n payments get certificate pay-example-com
oc -n payments get secret pay-example-com-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -subject -issuer -enddate
```

*Apply both, wait for READY to turn True, then read the issued certificate's dates.*

A few minutes after applying, on a cluster with the operator installed, the output looks like this; dates and the issuer name will differ.

```plaintext
clusterissuer.cert-manager.io/letsencrypt-prod created
certificate.cert-manager.io/pay-example-com created
NAME              READY   SECRET                AGE
pay-example-com   True    pay-example-com-tls   3m12s
subject=CN=pay.example.com
issuer=C=US, O=Let's Encrypt, CN=R12
notAfter=Feb 27 06:14:51 2027 GMT
```

> **Note**
> 
> HTTP-01 only works when Let's Encrypt can reach http://pay.example.com/.well-known/acme-challenge/ from the internet. For private clusters or wildcard names, use a DNS-01 solver with your DNS provider instead.

---

## 6. Saanvi's Monday, Replayed Properly

Saanvi answered the head of engineering's question first, then removed the problem for good.

1. **Find every date bomb:** run an audit script over all routes that carry a pasted certificate.
2. **Install the operator:** cert-manager Operator for Red Hat OpenShift from OperatorHub, plus one ClusterIssuer.
3. **Move routes one by one:** create a Certificate per host, wait for READY True, then switch the route to `externalCertificate` and remove the pasted PEM.
4. **Fix the inside hop:** annotate re-encrypt Services so pods get service serving certificates.
5. **Alert on expiry:** cert-manager exposes Prometheus metrics, so an alert fires if any certificate is within 14 days of expiry and not renewed.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get routes -A -o json \
  | jq -r '.items[] | select(.spec.tls.certificate != null) | [.metadata.namespace, .metadata.name] | @tsv' \
  | while IFS=$'\t' read -r ns name; do
      end=$(oc -n "$ns" get route "$name" -o jsonpath='{.spec.tls.certificate}' | openssl x509 -noout -enddate | cut -d= -f2)
      printf '%-12s %-16s %s\n' "$ns" "$name" "$end"
    done
```

*audit-route-certs.sh: lists every route with a pasted certificate and its expiry date. Needs cluster wide read access and jq.*

On Saanvi's cluster the output looked like this, which made the Monday meeting much shorter.

```plaintext
payments     pay              Nov 29 23:59:59 2027 GMT
loans        apply            Dec  4 23:59:59 2026 GMT
kyc          upload           Jan 11 23:59:59 2027 GMT
admin        backoffice       Dec 19 23:59:59 2026 GMT
```

> 💡 **What changed**
> 
> The certificates themselves were never the issue. A human memory and an old email address were the renewal system. Moving every route to cert-manager made renewal a controller's job, and the expiry alert covers the rare case where it fails.

Four months later Saanvi checked the dashboard: 23 certificates, all renewed at least once, and not a single person had touched one.

---

## 7. Common Myths

**✅ Pros**

- Reality: every certificate expires, so renewal has to be automated or monitored.
- Reality: the router's default certificate only covers the cluster's apps wildcard.
- Reality: re-encrypt needs a second certificate on the pod, and the service CA can provide it.
- Reality: a key pasted into a Route is readable by anyone who can read the Route.

**❌ Cons**

- Myth: a certificate bought for a year can be forgotten until next year.
- Myth: OpenShift's built in certificate covers any host you put on a route.
- Myth: re-encrypt routes need only the public certificate on the router.
- Myth: storing the key in route YAML is as safe as a Secret.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Server certificate without the intermediate | Phones and some clients fail chain checks | Serve the full chain, server certificate first |
| Renewal reminders sent to one person | Expiry turns into an outage when they leave | Automate with cert-manager and alert on expiry |
| Secret created in the wrong namespace | The default certificate patch has no effect | Put it in openshift-ingress |
| externalCertificate without router RBAC | The route is rejected because the router cannot read the Secret | Grant get, list, watch on that Secret to the router account |
| HTTP-01 on a private cluster | The certificate stays READY False | Use a DNS-01 solver |

---

## 9. Interview Questions on This Topic

Certificate questions show up in almost every OpenShift and platform interview, often framed around an outage.

| Question | What a strong answer includes |
|---|---|
| Which certificate does a route use if none is set? | The IngressController default wildcard, which only fits apps domain names |
| How do you replace the default certificate? | TLS Secret in openshift-ingress, then patch defaultCertificate on the IngressController |
| How do you avoid expiry outages? | cert-manager with an issuer, Secrets referenced by routes, expiry alerts |
| What certificate does the pod need on re-encrypt? | A serving cert, often from the service CA via the Service annotation |
| How do you check a live certificate's expiry? | openssl s_client with servername, piped to openssl x509 -enddate |

#### A weak answer and a strong one

> I would set a calendar reminder a month before expiry and renew the certificate manually.

> I would install the cert-manager Operator, create an issuer, and give each host a Certificate so its Secret is renewed automatically. Routes would reference those Secrets with externalCertificate, with read access granted only to the router. Re-encrypt Services get service serving certificates. Finally I would alert on certificates close to expiry, because automation can fail too.

The strong answer replaces human memory with a controller, keeps keys in Secrets, covers both TLS hops and still plans for failure.

---

## 10. Try This Today

On OpenShift Local or any lab cluster, create a short lived certificate, attach it to a route and read its expiry back from the cluster. It takes about 15 minutes and costs nothing.

```bash
#!/usr/bin/env bash
set -euo pipefail
openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
  -keyout lab.key -out lab.crt \
  -subj "/CN=lab.example.test" \
  -addext "subjectAltName=DNS:lab.example.test"
openssl x509 -in lab.crt -noout -subject -enddate -ext subjectAltName
oc new-app --image=ghcr.io/mccutchen/go-httpbin --name=httpbin
oc create route edge httpbin-tls --service=httpbin \
  --hostname=lab.example.test --cert=lab.crt --key=lab.key
oc get route httpbin-tls -o jsonpath='{.spec.tls.certificate}' | openssl x509 -noout -enddate
```

*Creates a 30 day self signed certificate for lab.example.test and an edge route that serves it. The output below is trimmed to the certificate lines.*

```plaintext
subject=CN=lab.example.test
notAfter=Dec 30 10:12:44 2026 GMT
X509v3 Subject Alternative Name: 
    DNS:lab.example.test
notAfter=Dec 30 10:12:44 2026 GMT
```

- **Then try:** `curl -kv --resolve lab.example.test:443:ROUTER_IP https://lab.example.test/get` and find the certificate subject in the TLS handshake lines.
- **Stretch goal:** install the cert-manager Operator on the lab cluster and issue a self signed certificate with a SelfSigned ClusterIssuer.

---

## 11. Key Takeaways

- Every HTTPS route needs a certificate that matches the name, chains to a trusted CA and has not expired.
- Routes without their own certificate use the router's default wildcard for the apps domain.
- Replace the default certificate with a Secret in openshift-ingress and a patch to the IngressController.
- Use cert-manager and externalCertificate so certificates renew themselves, and alert on expiry anyway.
- Re-encrypt routes need a pod certificate too; the service CA can create one for any Service.
- Next up is **Route load balancing**, which shows how the router spreads requests across pods and when to change its algorithm.
