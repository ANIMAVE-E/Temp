# TLS secrets

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-tls-secrets

Trisha was a platform engineer at a mid sized insurance company in Pune. The claims portal ran on an OpenShift cluster, and about 18,000 policy holders used it every day to upload hospital bills. One Monday at 9:05 AM the support queue exploded. Every browser showed a full red warning page: *Your connection is not private*. The certificate on the portal had expired at midnight.

Nobody had touched it in a year. The certificate and key had been pasted straight into the Route YAML by a contractor who had since left, and the only reminder was an email to a mailbox nobody read. It took Trisha three hours to find who owned the domain, get a new certificate from the certificate authority, and work out which of four Routes needed it. Around 2,400 claims were not filed that morning. That evening Trisha opened a document titled *Never again* and started learning how OpenShift really handles TLS secrets.

![Map of this topic. A black header node reads TLS secrets and points to six parts. What a TLS secret is, tls.crt and tls.key. Service serving certs, OpenShift signs for you. Creating one with oc, openssl then oc create. Expiry and rotation, Trisha's renewal night. Routes and termination, edge, reencrypt and passthrough. And interview questions, what they really ask.](../images/openshift-tls-secrets/1796023767947-410160609.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a TLS Secret Is

> 💡 **In one line**
> 
> A TLS secret is a Kubernetes Secret of type `kubernetes.io/tls` that holds exactly two keys, `tls.crt` for the certificate chain and `tls.key` for the private key, so routers, operators and pods in OpenShift can serve HTTPS without the key living in your image or your Git repository.

A normal Opaque secret can hold anything. A TLS secret is stricter. The API server checks that both keys are present, and every tool in the platform knows where to look: the ingress controller, cert-manager, Routes that reference a secret, and your own pods when you mount it as a volume.

Inside the secret the values are base64 encoded, not encrypted. Base64 only makes binary data safe to store in YAML. Anyone who can `oc get secret` in that project can read the private key, so access to secrets is controlled with RBAC like any other sensitive resource.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: portal-tls
  namespace: claims-prod
type: kubernetes.io/tls
data:
  tls.crt: LS0tLS1CRUdJTi...
  tls.key: LS0tLS1CRUdJTi...
```

*The shape of every TLS secret. The data values are shortened here; real ones are a few kilobytes of base64.*

> A certificate proves who you are. The private key proves you are allowed to say so. Lose the first and browsers complain. Leak the second and someone else can be you.

---

## 2. Creating a TLS Secret With oc

In real work the certificate comes from a certificate authority such as Let's Encrypt, DigiCert or your company's internal CA. For practice you can make a self signed one with `openssl`, then load it into OpenShift.

```bash
openssl req -x509 -newkey rsa:2048 -nodes \
  -keyout tls.key -out tls.crt -days 365 \
  -subj "/CN=portal.apps.prod.example.in" \
  -addext "subjectAltName=DNS:portal.apps.prod.example.in"

oc create secret tls portal-tls \
  --cert=tls.crt --key=tls.key -n claims-prod
```

*`-nodes` leaves the key unencrypted, which OpenShift needs. `-addext` adds the SAN that modern browsers check. `oc create secret tls` builds the correct type and key names for you.*

```plaintext
secret/portal-tls created
```

Now check what landed in the cluster. The output below is from an OpenShift 4.18 cluster; byte counts depend on your certificate chain.

```bash
oc describe secret portal-tls -n claims-prod
```

```plaintext
Name:         portal-tls
Namespace:    claims-prod
Labels:       <none>
Annotations:  <none>

Type:  kubernetes.io/tls

Data
====
tls.crt:  3826 bytes
tls.key:  1704 bytes
```

When the CA gives you a server certificate plus an intermediate certificate, put them in one file with the server certificate first and the intermediate after it, then pass that file to `--cert`. A missing intermediate is the most common reason a site works in Chrome on a laptop but fails on Android phones and in `curl`.

> **Note**
> 
> Never commit tls.key to Git, not even to a private repository. Create the secret from the files, delete the local copy, or let a tool like cert-manager or an external secrets manager create it for you.

---

## 3. Where TLS Secrets Are Used in OpenShift

One secret type, four very different jobs. Knowing which one you are dealing with saves a lot of guessing during an incident.

| Where | How the secret is used | Who reads it |
|---|---|---|
| Default ingress certificate | Wildcard cert for *.apps.cluster in openshift-ingress, set on the IngressController | The router pods |
| Route with externalCertificate | Route points to a TLS secret by name instead of pasting PEM text | The router, through RBAC you grant |
| Service serving certificate | OpenShift creates and rotates the secret for an annotated Service | Your pod, mounted as a volume |
| Passthrough or app level TLS | Pod mounts the secret and terminates TLS itself | Your application only |
| cert-manager Certificate | Operator requests a cert from an issuer and writes the secret | Whatever references the secret |

Trisha's portal used the most secure common pattern, a **reencrypt** Route. The router shows the public certificate to browsers, decrypts, then opens a fresh TLS connection to the pod, which has its own internal certificate.

![Request flow for a reencrypt route from top to bottom. The customer browser opens https to the portal host. The OpenShift router, highlighted in yellow, presents the public certificate from the portal-tls secret. Traffic goes to the Service named portal on port 8443. Then to the portal pod, highlighted in yellow, which presents its internal certificate mounted at /etc/tls. The black final node says the traffic is encrypted end to end through a reencrypt route.](../images/openshift-tls-secrets/1796023773360-983581814.png)

*Two certificates, two TLS secrets: one public for browsers, one internal between the router and the pod.*

---

## 4. Routes and TLS Termination

A Route decides where TLS ends. There are three choices, and each one needs certificates in a different place.

- **edge:** TLS ends at the router. Traffic from router to pod is plain HTTP inside the cluster. Simple and common for internal tools.
- **reencrypt:** TLS ends at the router, then the router opens a new TLS connection to the pod. Needed when policy says data must stay encrypted inside the cluster.
- **passthrough:** The router does not decrypt at all; it forwards the encrypted stream using SNI. The pod owns the certificate. Needed for mutual TLS done by the app itself.

For years the only way to give a Route a custom certificate was to paste the PEM text into `spec.tls.certificate` and `spec.tls.key`. That is exactly what bit Trisha: the key sat in plain YAML, and renewing meant editing every Route by hand. Newer OpenShift 4 releases let a Route reference a TLS secret instead with `externalCertificate`. The feature arrived as Technology Preview in 4.16 and is generally available in later 4.x releases, so check your cluster version first.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: portal
  namespace: claims-prod
spec:
  host: portal.apps.prod.example.in
  to:
    kind: Service
    name: portal
  port:
    targetPort: 8443
  tls:
    termination: reencrypt
    insecureEdgeTerminationPolicy: Redirect
    externalCertificate:
      name: portal-tls
```

*The Route only names the secret. Renewing the certificate now means updating one secret, and the router picks it up. `Redirect` sends plain HTTP visitors to HTTPS.*

There is no `destinationCACertificate` here because the pod uses a service serving certificate (next section), and the router already trusts the service CA. The router also needs permission to read the secret, because it runs in a different namespace:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: router-reads-portal-tls
  namespace: claims-prod
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    resourceNames: ["portal-tls"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: router-reads-portal-tls
  namespace: claims-prod
subjects:
  - kind: ServiceAccount
    name: router
    namespace: openshift-ingress
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: router-reads-portal-tls
```

*The Role is limited to one secret by name. The router service account in openshift-ingress gets read access to that secret and nothing else.*

---

## 5. Service Serving Certificates

The internal certificate between router and pod is where OpenShift shines. You do not buy it or renew it. You add one annotation to the Service, and the **service CA operator** creates a TLS secret signed by the cluster's own service CA, for the name `portal.claims-prod.svc`.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: portal
  namespace: claims-prod
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: portal-internal-tls
spec:
  selector:
    app: portal
  ports:
    - name: https
      port: 8443
      targetPort: 8443
```

*The annotation value is the name of the secret OpenShift will create in the same project.*

Then mount the secret into the pod, and point your web server at the files:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: portal
  namespace: claims-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: portal
  template:
    metadata:
      labels:
        app: portal
    spec:
      containers:
        - name: portal
          image: quay.io/acme/portal:2.4.1
          ports:
            - containerPort: 8443
          volumeMounts:
            - name: tls
              mountPath: /etc/tls
              readOnly: true
      volumes:
        - name: tls
          secret:
            secretName: portal-internal-tls
```

*The app reads /etc/tls/tls.crt and /etc/tls/tls.key at startup.*

![Service serving certificate flow in two rows. First row: you annotate the Service, then the service CA operator, highlighted in yellow, signs a certificate, then a TLS secret named portal-internal-tls is created. Second row: the pod mounts it at /etc/tls/tls.crt, then the black final node says auto rotation happens before it expires.](../images/openshift-tls-secrets/1796023775621-163255301.png)

*One annotation gives you an internal certificate that renews itself.*

Other pods that call this service over HTTPS need to trust the service CA. Create an empty ConfigMap and add the annotation `service.beta.openshift.io/inject-cabundle: "true"`; OpenShift fills in a `service-ca.crt` key with the CA bundle, which the client can mount.

> 💡 **Why this matters**
> 
> Public certificates are for strangers on the internet, so a public CA must vouch for them. Traffic inside the cluster only needs to trust the cluster. Letting OpenShift sign and rotate internal certificates removes a whole class of expiry outages, and leaves you only the public ones to watch.

---

## 6. Checking Expiry and Automating Renewal

Trisha's outage was not a crypto problem. It was a calendar problem. The fix has two parts: see expiry dates before they hurt, and stop renewing by hand.

#### Read the dates from a secret

```bash
oc get secret portal-tls -n claims-prod \
  -o jsonpath='{.data.tls\.crt}' | base64 -d \
  | openssl x509 -noout -subject -issuer -enddate
```

*The backslash before the dot in `tls\.crt` is needed because jsonpath treats a plain dot as a path separator.*

```plaintext
subject=CN=portal.apps.prod.example.in
issuer=C=US, O=Let's Encrypt, CN=R11
notAfter=Feb 25 09:14:02 2027 GMT
```

That output is from OpenSSL 3 on a RHEL 9 bastion; the issuer and date will match your own certificate. To check every TLS secret in the cluster at once, this script flags anything that expires in the next 30 days (2,592,000 seconds):

```bash
#!/usr/bin/env bash
set -euo pipefail
for s in $(oc get secrets -A --field-selector type=kubernetes.io/tls -o jsonpath='{range .items[*]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}'); do
  ns="${s%%/*}"
  name="${s##*/}"
  if ! oc get secret "$name" -n "$ns" -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -checkend 2592000 >/dev/null; then
    echo "EXPIRES WITHIN 30 DAYS: $ns/$name"
  fi
done
```

*`openssl x509 -checkend` exits non zero when the certificate expires within the given seconds.*

#### Let cert-manager renew public certificates

The **cert-manager Operator for Red Hat OpenShift** installs from OperatorHub. You describe the certificate you want, and it keeps the TLS secret valid by renewing it before expiry, for example from Let's Encrypt through an ACME ClusterIssuer.

```yaml
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: portal-public
  namespace: claims-prod
spec:
  secretName: portal-tls
  dnsNames:
    - portal.apps.prod.example.in
  duration: 2160h
  renewBefore: 720h
  privateKey:
    algorithm: RSA
    size: 2048
    rotationPolicy: Always
  issuerRef:
    name: letsencrypt-prod
    kind: ClusterIssuer
```

*A 90 day certificate renewed 30 days before expiry, with a fresh private key every time. cert-manager writes the result into portal-tls, the same secret the Route already references.*

---

## 7. Trisha's Renewal Night, Done Properly

Three months later the same certificate was due again. This time Trisha had a plan, and the whole change took one evening with zero customer impact.

1. **Inventory:** ran the expiry script and found 11 TLS secrets, two of them due within 30 days.
2. **Internal traffic:** annotated the portal Service for a service serving certificate and mounted `portal-internal-tls` in the Deployment.
3. **Public certificate:** installed the cert-manager operator, created a Let's Encrypt ClusterIssuer and a Certificate writing into `portal-tls`.
4. **Route:** replaced the pasted PEM blocks with `externalCertificate: portal-tls` on a reencrypt Route, plus the Role and RoleBinding for the router.
5. **Verify:** `curl -vI https://portal.apps.prod.example.in` showed the new issuer and a valid chain.
6. **Alert:** added the expiry script to a nightly CronJob that posts to the team's Slack channel.

```plaintext
* Server certificate:
*  subject: CN=portal.apps.prod.example.in
*  start date: Nov 27 09:14:03 2026 GMT
*  expire date: Feb 25 09:14:02 2027 GMT
*  issuer: C=US; O=Let's Encrypt; CN=R11
*  SSL certificate verify ok.
< HTTP/2 200
```

*Trimmed curl -vI output from a laptop. The dates and issuer will be your own.*

When February came, cert-manager renewed the certificate in late January on its own, and the router served the new one without a single Route edit. The *Never again* document got one final line: done.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is only encoding. Protect TLS secrets with RBAC and etcd encryption.
- Reality: inside the cluster, service serving certificates are free and renew themselves.
- Reality: a reencrypt Route keeps data encrypted all the way to the pod.
- Reality: with externalCertificate or cert-manager, renewal touches one secret, not every Route.

**❌ Cons**

- Myth: secrets are encrypted, so anyone can see the YAML safely.
- Myth: every internal service needs a certificate bought from a public CA.
- Myth: HTTPS on the Route means traffic is encrypted all the way to the app.
- Myth: renewing a certificate always means editing YAML by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out the intermediate certificate | Browsers on some phones and curl fail with an unknown issuer error | Put server cert then intermediate in tls.crt |
| Using a passphrase protected key | Router or pod cannot load the key and TLS fails | Create the key with -nodes or decrypt it first |
| Pasting certs into Route YAML in Git | Private key leaks and renewal means editing many files | Reference a TLS secret or let cert-manager manage it |
| No expiry monitoring | Outage at midnight on the expiry date | Nightly checkend script or cert-manager metrics alerts |
| Forgetting jsonpath escaping | oc prints nothing for tls.crt | Write tls\.crt in the jsonpath |

---

## 10. Interview Questions on This Topic

TLS questions come up in almost every OpenShift interview, often as a real incident story.

| Question | What a strong answer includes |
|---|---|
| What is in a TLS secret? | Type kubernetes.io/tls, keys tls.crt and tls.key, base64 not encryption |
| Edge vs reencrypt vs passthrough? | Where TLS ends, which component owns which certificate |
| What is a service serving certificate? | Annotation on the Service, service CA operator signs and rotates it |
| How do you avoid expiry outages? | Inventory, checkend monitoring, cert-manager auto renewal |
| How do you replace the default *.apps certificate? | TLS secret in openshift-ingress, patch IngressController defaultCertificate |

#### A weak answer and a strong one

> I create a secret with the certificate and put it in the Route, and HTTPS starts working.

> A TLS secret has type kubernetes.io/tls with tls.crt and tls.key, and the values are only base64, so access is limited with RBAC. For a public app I use a reencrypt Route that references the secret with externalCertificate, and a service serving certificate for the router to pod hop, which OpenShift rotates itself. Public certs come from cert-manager with renewBefore set, and a nightly checkend job alerts us 30 days ahead. We moved to this after an expired certificate took our claims portal down for three hours.

The strong answer explains what the secret is, picks a termination type with a reason, covers renewal, and ends with a real incident. Interviewers remember the story.

---

## 11. Try This Today

You can practise all of this for free in the Red Hat Developer Sandbox, or on your laptop with OpenShift Local.

- **Create:** generate a self signed certificate with the openssl command from section 2, then run `oc create secret tls demo-tls --cert=tls.crt --key=tls.key`.
- **Inspect:** run `oc describe secret demo-tls`, then read the expiry with the jsonpath and `openssl x509 -enddate` pipeline.
- **Serving cert:** deploy any HTTP app, annotate its Service with `service.beta.openshift.io/serving-cert-secret-name`, and watch a new TLS secret appear with `oc get secrets -w`.
- **Route:** run `oc create route edge demo --service=YOUR_SERVICE --cert=tls.crt --key=tls.key` and open it in a browser to see the self signed warning.

---

## 12. Key Takeaways

- A TLS secret has type kubernetes.io/tls and exactly two keys, tls.crt and tls.key.
- Base64 is not encryption, so guard TLS secrets with RBAC and keep keys out of Git.
- Edge, reencrypt and passthrough Routes put certificates in different places; reencrypt keeps traffic encrypted to the pod.
- Service serving certificates give pods internal certificates that OpenShift signs and rotates for you.
- Monitor expiry with openssl checkend and let cert-manager renew public certificates.
- Next up is **Docker registry secrets**, which shows how OpenShift stores registry credentials so pods and builds can pull and push private images.
