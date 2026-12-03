# Certificate issues

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-certificate-issues

Samar ran the platform team at a logistics company in Chennai that tracked parcels for about 40 courier partners. Partners pushed status updates to `api.parcelhub.example`, an edge route on the company's OpenShift cluster. On a Monday at 9:05 AM the support channel lit up. Partner systems were rejecting every call, and 3,200 shipment updates were stuck in their queues.

The pods were healthy, the route existed and the logs showed nothing, because the failing calls never reached the app. It took the team 70 minutes to notice that the route's certificate had expired at midnight on Saturday. The renewal reminder had gone to an engineer who had left the company in August. The next day a new invoicing service failed with a completely different certificate error. Samar decided the team needed a method, not luck. The rest of this lesson is that method, and by the end of the week both problems were fixed for good.

![Map of this topic. A black header node, Certificate issues, points to six parts. Read a certificate: dates, issuer and names. Match the error: three families of x509 errors. Expired routes: find and renew. Unknown authority: trusting a private CA. Cluster certificates: pending CSRs and ingress. Interview questions, what they really ask.](../images/openshift-certificate-issues/1796029041903-977763368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Certificate Issues Look Like

> 💡 **In one line**
> 
> A certificate issue is a TLS handshake that fails because the certificate is outside its valid dates, was issued by an authority the client does not trust, or does not name the host the client asked for.

Almost every certificate problem in OpenShift falls into one of those three families. The error text tells you which one, if you read it exactly instead of skimming for the word "certificate".

Certificates show up in many places on a cluster: route certificates you own, the default ingress certificate for `*.apps`, the API server certificate, service serving certificates for internal TLS, and kubelet certificates on every node. Most cluster internal ones rotate automatically. The ones you bring yourself do not, unless you automate them.

> Certificates never fail gradually. They work perfectly until the second they expire.

---

## 2. Reading a Certificate in One Minute

One command shows everything you need from the certificate a server actually presents, not the one you think it presents.

```bash
openssl s_client -connect api.parcelhub.example:443 -servername api.parcelhub.example </dev/null 2>/dev/null |
  openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

*`-servername` sends SNI, which the OpenShift router needs to pick the right route certificate.*

On Samar's laptop with OpenSSL 3 on Monday morning, the output was:

```plaintext
subject=CN=api.parcelhub.example
issuer=C=GB, O=Sectigo Limited, CN=Sectigo RSA Domain Validation Secure Server CA
notBefore=Nov 22 00:00:00 2025 GMT
notAfter=Nov 22 23:59:59 2026 GMT
X509v3 Subject Alternative Name:
    DNS:api.parcelhub.example
```

- **notAfter:** the expiry. Here it was Saturday night, so every call since then failed.
- **issuer:** who signed it. If the client does not trust this issuer, or the intermediate is missing, you get unknown authority.
- **Subject Alternative Name:** the names the certificate is valid for. Modern clients check SANs, not the CN.

Without `-servername`, the router returns its default `*.apps` certificate instead of the route's own, and you end up debugging the wrong certificate.

---

## 3. Matching the Error to the Cause

![Decision flow. A black node, TLS call fails, read the exact error, branches into three yellow nodes. Expired or not yet valid leads to check notAfter and the node clock. Unknown authority leads to check the chain and the trust bundle. Valid for another name leads to check the SANs and the hostname used.](../images/openshift-certificate-issues/1796029042706-564415421.png)

*Three families of errors, three different places to look.*

| Error you see | Where it comes from | Family | First check |
|---|---|---|---|
| x509: certificate has expired or is not yet valid | Go clients such as oc and many operators | Dates | notAfter, and the clock on the client |
| curl: (60) SSL certificate problem: certificate has expired | curl | Dates | notAfter on the served certificate |
| x509: certificate signed by unknown authority | Go clients | Trust | Issuer, chain, CA bundle in the client |
| PKIX path building failed | Java clients | Trust | Java truststore and the intermediate chain |
| curl: (60) SSL certificate problem: unable to get local issuer certificate | curl | Trust | Missing intermediate on the server or CA on the client |
| x509: certificate is valid for *.apps.ocp.parcelhub.example, not api.parcelhub.example | Go clients | Name | SANs and which route answered |

Two traps catch people in the dates family. A node or laptop with a wrong clock reports *not yet valid* for a perfectly good certificate, so check `timedatectl` or `chronyc tracking` on the client. And a wildcard such as `*.apps.ocp.parcelhub.example` covers exactly one label, so it matches `shop.apps.ocp.parcelhub.example` but not `a.shop.apps.ocp.parcelhub.example`.

---

## 4. Expired Route Certificates: Find and Renew

Route certificates live inside the Route object in `spec.tls`. Nothing on the cluster warns you before they expire. Samar wrote a script to list every route with its own certificate and its expiry date.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get routes -A -o jsonpath='{range .items[?(@.spec.tls.certificate)]}{.metadata.namespace}{" "}{.metadata.name}{"\n"}{end}' |
  while read -r ns name; do
    end=$(oc get route "$name" -n "$ns" -o jsonpath='{.spec.tls.certificate}' | openssl x509 -noout -enddate | cut -d= -f2)
    printf '%-12s %-20s %s\n' "$ns" "$name" "$end"
  done
```

*route-expiry.sh: routes without their own certificate use the router's default one and are skipped.*

```plaintext
tracking     partner-api          Nov 22 23:59:59 2026 GMT
tracking     driver-app           Mar  4 23:59:59 2027 GMT
billing      invoices-portal      Dec 11 23:59:59 2026 GMT
ops          grafana-ext          Jan 19 23:59:59 2027 GMT
```

`partner-api` had expired, and `invoices-portal` had 11 days left. Once the new certificate files arrived from the CA, Samar patched the route in place instead of deleting and recreating it, so the hostname and settings stayed the same.

```bash
#!/usr/bin/env bash
set -euo pipefail

route="${1:?usage: renew-route.sh <route> <namespace>}"
ns="${2:?usage: renew-route.sh <route> <namespace>}"

openssl x509 -in tls.crt -noout -checkend 2592000
patch=$(jq -n --rawfile cert tls.crt --rawfile key tls.key --rawfile ca ca.crt \
  '{spec: {tls: {certificate: $cert, key: $key, caCertificate: $ca}}}')
oc patch route "$route" -n "$ns" --type merge -p "$patch"
```

*renew-route.sh: `-checkend 2592000` stops the script if the new certificate expires within 30 days, a cheap guard against pasting the old file.*

```plaintext
Certificate will not expire
route.route.openshift.io/partner-api patched
```

> **Note**
> 
> If the `*.apps` wildcard itself is the problem, the fix is the ingress controller's default certificate: create a TLS secret in `openshift-ingress` and set `spec.defaultCertificate.name` on the `default` IngressController in `openshift-ingress-operator`.

---

## 5. Unknown Authority: Trusting a Private CA

Tuesday's problem was different. The new `invoice-api` called a tax filing provider through the company's TLS inspecting proxy. The proxy re-signs traffic with the corporate root CA, which the container image had never heard of.

```plaintext
Post "https://gst-gateway.example/api/v1/invoices": tls: failed to verify certificate: x509: certificate signed by unknown authority
```

Copying the CA into every image is fragile. OpenShift has a supported path: add the CA to the cluster wide trust once, then let the platform inject the merged bundle into any namespace that asks for it.

![Trust flow in three rows. First row: the corporate root CA stored in a ConfigMap in openshift-config, then proxy/cluster with spec.trustedCA, highlighted yellow. Second row: a merged bundle of system CAs plus yours, then a labelled ConfigMap where the bundle is injected, highlighted yellow. Third row: the pod mounts the bundle as tls-ca-bundle.pem, then a black node, TLS call succeeds.](../images/openshift-certificate-issues/1796029043484-342332272.png)

*Add the CA once at cluster level; workloads opt in with one label.*

```bash
oc create configmap corp-ca -n openshift-config --from-file=ca-bundle.crt=corp-root-ca.pem
oc patch proxy/cluster --type merge -p '{"spec":{"trustedCA":{"name":"corp-ca"}}}'
```

*A cluster admin runs this once. The key must be named `ca-bundle.crt`.*

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: trusted-ca
  namespace: invoicing
  labels:
    config.openshift.io/inject-trusted-cabundle: "true"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-api
  namespace: invoicing
spec:
  replicas: 2
  selector:
    matchLabels:
      app: invoice-api
  template:
    metadata:
      labels:
        app: invoice-api
    spec:
      containers:
        - name: invoice-api
          image: image-registry.openshift-image-registry.svc:5000/invoicing/invoice-api:1.4.0
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: trusted-ca
              mountPath: /etc/pki/ca-trust/extracted/pem
              readOnly: true
      volumes:
        - name: trusted-ca
          configMap:
            name: trusted-ca
            items:
              - key: ca-bundle.crt
                path: tls-ca-bundle.pem
```

*The label tells OpenShift to fill the ConfigMap with the merged bundle. Mounting it at the RHEL trust path makes most tools in UBI based images trust it.*

Java apps often read their own truststore rather than the system bundle, so check how your base image builds it. Inside the cluster, for TLS between services, annotate a Service with `service.beta.openshift.io/serving-cert-secret-name` and the service CA issues and rotates a certificate for it automatically.

---

## 6. Cluster Internal Certificates

Most internal certificates rotate on their own, but two situations need a human. The first is a cluster that was shut down for a long time, such as a lab cluster switched off for three weeks. When it comes back, kubelets ask for new certificates through CertificateSigningRequests, and nodes stay `NotReady` until those are approved.

```bash
oc get csr | grep -c Pending
oc get csr -o go-template='{{range .items}}{{if not .status}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' | xargs --no-run-if-empty oc adm certificate approve
```

*Count pending requests, then approve every one with no status. Run it from a Linux bastion, since `--no-run-if-empty` is a GNU xargs flag. Approve only after you have confirmed the requests come from your own nodes.*

```plaintext
12
certificatesigningrequest.certificates.k8s.io/csr-4kq7d approved
certificatesigningrequest.certificates.k8s.io/csr-8mz2x approved
```

Approving client CSRs often triggers a second round of serving certificate CSRs a minute later, so check again. The second situation is an expired or wrong API server certificate you added yourself as a named certificate in `apiserver/cluster`; the fix is the same as for routes, renew the secret it points to in `openshift-config`.

> 💡 **Owned versus automatic**
> 
> Split certificates into two lists. Automatic ones (service CA, kubelet, internal operators) you only watch. Owned ones (routes, ingress default, API named certificates, partner mTLS) need an owner, an expiry check and ideally cert-manager. Samar's outage came from an owned certificate whose owner had left.

---

## 7. Samar's Week, Replayed Properly

1. **Read the error:** partners reported `certificate has expired`, which points straight at dates.
2. **Confirm:** `openssl s_client` with `-servername` showed notAfter as Saturday 23:59:59 GMT.
3. **Renew:** `renew-route.sh partner-api tracking` applied the new certificate in under a minute, and the 3,200 queued updates drained in 12 minutes.
4. **Look ahead:** `route-expiry.sh` found `invoices-portal` 11 days from expiry, renewed the same day.
5. **Fix trust:** the corporate CA went into `proxy/cluster`, and `invoice-api` mounted the injected bundle.
6. **Prevent:** owned certificates moved to cert-manager, and the expiry script ran weekly with output posted to the team channel instead of one person's inbox.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift rotates its internal certificates, but certificates you bring yourself expire unless you renew them.
- Reality: unknown authority is a trust problem on the client, so renewing the server certificate rarely fixes it.
- Reality: a wrong clock makes valid certificates look expired or not yet valid.
- Reality: the cluster wide trusted CA plus an injected bundle is the supported way to trust a private CA.

**❌ Cons**

- Myth: OpenShift handles every certificate automatically.
- Myth: any certificate error is fixed by getting a new certificate.
- Myth: if the certificate dates look fine, the clock cannot be the problem.
- Myth: you must bake the corporate CA into every container image.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing without -servername | You inspect the default *.apps certificate, not the route's | Always pass SNI to openssl s_client |
| Expiry reminders sent to one person | The reminder leaves with the person | Weekly expiry script and cert-manager for owned certificates |
| Disabling TLS verification to get unblocked | The fix stays forever and hides real attacks | Add the right CA to the trust bundle |
| Serving only the leaf certificate | Some clients fail with unable to get local issuer | Include the intermediate in the chain |
| Approving CSRs blindly | A rogue request could get a node identity | Check the requester and node names first |

---

## 10. Interview Questions on This Topic

Certificate questions test whether you read errors carefully and know where OpenShift keeps each certificate.

| Question | What a strong answer includes |
|---|---|
| A partner says your API certificate expired. Steps? | openssl s_client with SNI, check notAfter, patch the route, then add expiry monitoring |
| What causes x509: certificate signed by unknown authority? | Client does not trust the issuer or the chain is incomplete; fix trust, not the server |
| How do pods trust a corporate CA? | trustedCA on proxy/cluster, labelled ConfigMap with injected bundle, mounted in the pod |
| Nodes NotReady after a long shutdown? | Pending kubelet CSRs; verify and approve with oc adm certificate approve |
| How do you secure service to service TLS? | Service serving certificate annotation, service CA rotation, inject-cabundle for clients |

#### A weak answer and a strong one

> If there is a certificate error I generate a new certificate and update it on the route.

> First I read the exact x509 error, because it tells me the family: dates, trust or name. For dates I check notAfter with openssl s_client using SNI, and the client clock. For unknown authority I fix the client's trust, on OpenShift through proxy/cluster trustedCA and an injected bundle. For a name mismatch I compare the SANs with the hostname. After an expired route certificate at my last job, we moved owned certificates to cert-manager and added a weekly expiry report.

The strong answer classifies before acting and ends with prevention.

---

## 11. Try This Today

You need only a laptop with OpenSSL, and optionally the free Developer Sandbox for Red Hat OpenShift. About 30 minutes.

- **Read real certificates:** run the openssl command from section 2 against three public sites and note issuer, notAfter and SANs.
- **Make an expired one:** `openssl req -x509 -newkey rsa:2048 -nodes -keyout k.pem -out c.pem -days 1 -subj /CN=lab.local`, then run `openssl x509 -in c.pem -noout -checkend 172800` and read the result.
- **Break the name:** create an edge route in the sandbox with a custom hostname and call it with `curl -v` to see which certificate answers.
- **Run the script:** run `route-expiry.sh` from section 4 in your sandbox project.

---

## 12. Key Takeaways

- Every certificate error belongs to one of three families: dates, trust or name.
- openssl s_client with -servername shows the certificate the router really serves.
- Route certificates you own never renew themselves; list expiry dates and automate renewal.
- Trust a private CA through proxy/cluster trustedCA and an injected bundle, not by editing images.
- After a long shutdown, pending kubelet CSRs keep nodes NotReady until approved.
- Next up is **Authentication issues**, which covers failed logins, broken identity providers and expired tokens in OpenShift.
