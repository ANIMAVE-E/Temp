# TLS

*Kubernetes › Ingress*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-tls

Aarav was a DevOps engineer at a lending app startup in Gurugram with about 60,000 daily users. The API ran on Amazon EKS behind an Ingress, and its HTTPS certificate had been bought for a year at around ₹6,500 and loaded into a Kubernetes Secret by an engineer who had since left. Nobody had set a reminder.

At 11:58 PM on a Sunday the certificate expired. The Android app refused to talk to the API, every request failed with a certificate error, and the support inbox filled with screenshots. Aarav was woken at 12:40 AM, spent an hour finding where the certificate even lived, and only had a new one in place at 3:10 AM. Around 4,200 EMI payments failed overnight and had to be retried the next day.

The certificate itself was fine for a year. The real failure was a manual process with no owner. This lesson shows how TLS works on a Kubernetes Ingress and how Aarav made sure it could never expire quietly again.

![Map of this topic. At the top is the TLS header. Below it are six parts: where TLS ends, at the Ingress controller. The TLS Secret, holding tls.crt and tls.key. The tls block, with hosts and secretName. cert-manager, for certificates that renew. Aarav's expired certificate, a Sunday night outage. And interview questions, what they really ask.](../images/kubernetes-tls/1796029034447-901881884.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What TLS on an Ingress Is

> 💡 **In one line**
> 
> TLS on an Ingress means the controller holds a certificate and private key from a Kubernetes Secret and uses them to serve HTTPS for the hosts you list, decrypting traffic at the edge so the apps behind it can stay on plain HTTP.

TLS, Transport Layer Security, is the protocol behind the padlock in the browser. It encrypts traffic and proves to the client that the server really owns the domain. On an Ingress you turn it on with a `tls` list in the spec. Each entry names some hosts and a Secret that holds the certificate for them.

This keeps certificate handling in one place. Your Java or Node app does not load any certificate files, and when a certificate changes, only the Secret changes.

> Certificates rarely break because of cryptography. They break because nobody renewed them.

---

## 2. Where Encryption Starts and Ends

![TLS flow from top to bottom. A mobile app or browser connects over HTTPS and sends SNI api.example.com. A Network Load Balancer passes TCP port 443 straight through. The Ingress controller, highlighted in yellow, picks the certificate by SNI and decrypts the traffic. A dotted line shows the Secret shop-tls, in black, holding tls.crt and tls.key, feeding the controller. The controller forwards to api-svc over plain HTTP inside the cluster, and the API Pod never sees the certificate.](../images/kubernetes-tls/1796029035214-217476570.png)

*The controller terminates TLS. Inside the cluster the request continues as plain HTTP by default.*

During the handshake the client sends the domain name in **SNI**, Server Name Indication. That is how one controller with one IP can serve the right certificate for dozens of hosts. There are three common patterns.

| Pattern | Where TLS ends | When to use it | How to set it up |
|---|---|---|---|
| Edge termination | At the Ingress controller | Most apps, the default | tls block plus a Secret |
| Re encryption | Controller decrypts, then opens new TLS to the Pod | Compliance needs encryption inside the cluster | tls block plus a controller specific backend HTTPS setting |
| Passthrough | At the Pod itself | App must hold its own key, or mutual TLS end to end | Controller specific TCP or passthrough feature |
| Load balancer termination | At a cloud load balancer such as an AWS ALB | Certificates managed in AWS Certificate Manager | Controller annotations, no Secret needed |

This lesson focuses on edge termination, because it is what the Ingress API itself defines.

---

## 3. The TLS Secret

The controller reads certificates only from a Secret of type `kubernetes.io/tls`. It must hold two keys, `tls.crt` for the certificate chain and `tls.key` for the private key, and it must live in the same namespace as the Ingress.

For a test environment you can make a self signed certificate with OpenSSL 1.1.1 or newer and load it.

```bash
openssl req -x509 -nodes -newkey rsa:2048 -days 30 \
  -keyout tls.key -out tls.crt \
  -subj "/CN=app.example.com" \
  -addext "subjectAltName=DNS:app.example.com,DNS:api.example.com"
kubectl create secret tls shop-tls --cert=tls.crt --key=tls.key -n prod
kubectl get secret shop-tls -n prod
```

*Browsers check the subjectAltName list, not the CN, so every host must be in it.*

```plaintext
secret/shop-tls created
NAME       TYPE                DATA   AGE
shop-tls   kubernetes.io/tls   2      4s
```

> **Note**
> 
> Secret values are only base64 encoded, not encrypted. Anyone who can read Secrets in the namespace can copy the private key, so limit Secret access with RBAC.

---

## 4. The tls Block and Checking What Clients See

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
  namespace: prod
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-prod
spec:
  ingressClassName: nginx
  tls:
    - hosts:
        - app.example.com
        - api.example.com
      secretName: shop-tls
  rules:
    - host: app.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: app-svc
                port:
                  number: 80
    - host: api.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: api-svc
                port:
                  number: 8080
```

*The hosts under tls must match hosts in the rules. The annotation is used by cert-manager in Section 5 and is harmless without it.*

- **tls.hosts:** the names this certificate should be served for. Each must be covered by the certificate's subjectAltName list.
- **tls.secretName:** the Secret in the same namespace. If it is missing, most controllers fall back to a built in self signed default certificate, which clients reject.
- **Redirect:** the F5 NGINX Ingress Controller that Aarav's cluster runs redirects HTTP to HTTPS for TLS hosts by default. Other controllers may need a setting.

```bash
kubectl describe ingress shop -n prod | sed -n '/^TLS/,/^Rules/p'
```

```plaintext
TLS:
  shop-tls terminates app.example.com,api.example.com
Rules:
```

#### Look at the certificate from outside

Never trust only the cluster. Check what a real client receives, including the expiry date.

```bash
openssl s_client -connect api.example.com:443 -servername api.example.com </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates
```

*-servername sets SNI, just like a browser does.*

Against a Let's Encrypt certificate the output looks like this; your dates will differ.

```plaintext
subject=CN=app.example.com
issuer=C=US, O=Let's Encrypt, CN=R12
notBefore=Nov 18 04:12:09 2026 GMT
notAfter=Feb 16 04:12:08 2027 GMT
```

---

## 5. Automating Certificates With cert-manager

cert-manager is a CNCF project that runs in the cluster, requests certificates from an issuer such as Let's Encrypt, writes them into Secrets and renews them before they expire. Install it with Helm.

```bash
helm repo add jetstack https://charts.jetstack.io
helm repo update
helm install cert-manager jetstack/cert-manager \
  --namespace cert-manager --create-namespace \
  --set crds.enabled=true
```

*crds.enabled installs the Certificate, Issuer and ClusterIssuer custom resources.*

Next, a ClusterIssuer tells cert-manager how to prove domain ownership. Aarav's DNS lives in Route 53, so the issuer uses the DNS-01 challenge. cert-manager gets AWS permissions through IAM Roles for Service Accounts or EKS Pod Identity on its service account, so no keys sit in YAML.

```yaml
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    privateKeySecretRef:
      name: letsencrypt-prod-account
    solvers:
      - dns01:
          route53:
            region: ap-south-1
            hostedZoneID: Z0123456789ABCDEFGHIJ
```

*issuer.yaml: one ClusterIssuer serves Ingresses in every namespace.*

Now the `cert-manager.io/cluster-issuer` annotation on the Ingress does the rest. cert-manager sees it, creates a Certificate named after `secretName`, and fills the Secret.

![cert-manager flow in two rows. First row, left to right: an Ingress with the issuer annotation. cert-manager, highlighted in yellow, creates a Certificate. Let's Encrypt starts an ACME order. Second row, left to right: a Route 53 TXT record proves domain control. The Secret is written and the controller loads it, highlighted in yellow. Renewal happens at two thirds of the certificate lifetime, shown in black.](../images/kubernetes-tls/1796029035821-846038107.png)

*From annotation to a renewed certificate with no human in the loop.*

```bash
kubectl get certificate -n prod
kubectl describe certificate shop-tls -n prod | tail -11
```

```plaintext
NAME       READY   SECRET     AGE
shop-tls   True    shop-tls   3m
  Not After:     2027-02-16T04:12:08Z
  Not Before:    2026-11-18T04:12:09Z
  Renewal Time:  2027-01-17T04:12:08Z
  Revision:      1
Events:
  Type    Reason     Age   From                                       Message
  ----    ------     ----  ----                                       -------
  Normal  Issuing    3m    cert-manager-certificates-trigger          Issuing certificate as Secret does not exist
  Normal  Generated  3m    cert-manager-certificates-key-manager      Stored new private key in temporary Secret resource "shop-tls-8x2kq"
  Normal  Requested  3m    cert-manager-certificates-request-manager  Created new CertificateRequest resource "shop-tls-1"
  Normal  Issuing    71s   cert-manager-certificates-issuing          The certificate has been successfully issued
```

Renewal Time sits 60 days into a 90 day certificate, because cert-manager renews at two thirds of the lifetime by default.

> 💡 **Why automation is no longer optional**
> 
> Under CA/Browser Forum rules, public certificates issued from March 2026 can last at most 200 days, and the limit keeps shrinking to 47 days by 2029. A once a year manual renewal is already impossible, so every team needs a renewal process that runs without a person remembering it.

---

## 6. HTTP-01 or DNS-01

|  | HTTP-01 | DNS-01 |
|---|---|---|
| How ownership is proved | Serves a token at /.well-known/acme-challenge/ on port 80 | Creates a TXT record under _acme-challenge |
| Wildcard certificates | Not allowed | Allowed, for example *.example.com |
| Needs public port 80 | Yes | No, works for internal hosts too |
| Needs DNS API access | No | Yes, such as Route 53, Cloudflare or Azure DNS |
| Common gotcha | Controller redirects or host clashes with the solver Ingress | Wrong IAM permissions or hosted zone |

Start with the Let's Encrypt staging server, `https://acme-staging-v02.api.letsencrypt.org/directory`, while testing. Production has rate limits, and a broken setup retrying in a loop can hit them.

---

## 7. Aarav's Fix, Done Properly

1. **Stop the bleeding:** that night, a new certificate was loaded with `kubectl create secret tls` and checked with openssl s_client.
2. **Install cert-manager:** through Helm, with its chart pinned in the GitOps repository.
3. **Prove it on staging:** a staging ClusterIssuer issued a test certificate before the production issuer was added.
4. **Annotate the Ingress:** the existing `shop-tls` Secret was taken over by a cert-manager Certificate.
5. **Alert on expiry:** a Prometheus rule fires when `certmanager_certificate_expiration_timestamp_seconds` is less than 14 days away.
6. **Write it down:** a short runbook names the issuer, the Secret and the commands above.

Two months later the certificate renewed itself on a Tuesday afternoon. Aarav only knew because a Slack message from the team's Kubernetes event exporter said so. The yearly ₹6,500 purchase was gone too.

---

## 8. Common Myths

**✅ Pros**

- Reality: encryption usually ends at the controller, and the Pod gets plain HTTP unless you configure re encryption.
- Reality: base64 in a Secret is encoding, so RBAC is what protects the private key.
- Reality: free Let's Encrypt certificates are trusted by all major browsers and phones.
- Reality: one certificate can cover many hosts through its subjectAltName list.

**❌ Cons**

- Myth: once the Ingress has TLS, traffic is encrypted all the way to the Pod.
- Myth: Secrets are encrypted, so the private key is safe anywhere.
- Myth: free certificates are less secure than paid ones.
- Myth: every host needs its own certificate and Secret.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Secret in a different namespace | Controller serves its default self signed certificate | Create the Secret next to the Ingress |
| tls.crt without the intermediate chain | Browsers work, Android and curl fail | Put the full chain in tls.crt |
| Host missing from subjectAltName | Name mismatch error for that host | List every host in the certificate |
| Testing on Let's Encrypt production | Rate limits block real issuance | Use the staging server first |
| No expiry monitoring | A silent renewal failure becomes an outage | Alert on the expiry metric or an external check |

---

## 10. Interview Questions on This Topic

TLS questions test whether you have run HTTPS in production, so concrete commands score well.

| Question | What a strong answer includes |
|---|---|
| Where does TLS terminate with an Ingress? | At the controller by default, with re encryption or passthrough as options |
| What does a TLS Secret contain? | Type kubernetes.io/tls with tls.crt and tls.key, same namespace |
| How does one IP serve many certificates? | SNI in the TLS handshake |
| How do you automate renewals? | cert-manager, an Issuer or ClusterIssuer, ACME HTTP-01 or DNS-01 |
| When must you use DNS-01? | Wildcard certificates or hosts not reachable on port 80 |

#### A weak answer and a strong one

> You put the certificate in a Secret and add it to the Ingress, and then HTTPS works.

> The Ingress tls block lists hosts and a kubernetes.io/tls Secret in the same namespace, and the controller picks the certificate by SNI and terminates TLS. I never manage those Secrets by hand: cert-manager with a Let's Encrypt ClusterIssuer on DNS-01 issues and renews them at two thirds of the lifetime, and an alert fires if any certificate is under 14 days from expiry. That came from an expired certificate that cost us three hours one night.

The strong answer covers the mechanism, the automation and the monitoring, and it shows the lesson came from real pain.

---

## 11. Try This Today

Serve HTTPS from a free local cluster in about 30 minutes with k3d and its built in Traefik controller.

- **Create a cluster:** `k3d cluster create lab -p "8443:443@loadbalancer"`.
- **Run an app:** `kubectl create deployment web --image=nginx` and `kubectl expose deployment web --port=80`.
- **Make a certificate:** run the openssl command from Section 3 with `shop.localtest.me` as the name, then `kubectl create secret tls web-tls --cert=tls.crt --key=tls.key`.
- **Add the Ingress:** host `shop.localtest.me`, `ingressClassName: traefik`, and a tls entry for that host with `secretName: web-tls`.
- **Test:** `curl --cacert tls.crt https://shop.localtest.me:8443/` should return the nginx welcome page, and the openssl s_client command with port 8443 shows your certificate's dates.
- **Clean up:** `k3d cluster delete lab`.

---

## 12. Key Takeaways

- The Ingress tls block lists hosts and a kubernetes.io/tls Secret with tls.crt and tls.key in the same namespace.
- The controller picks the certificate by SNI and terminates TLS, so Pods get plain HTTP unless you set up re encryption.
- Check certificates from outside with openssl s_client, not only from inside the cluster.
- cert-manager with Let's Encrypt issues and renews certificates automatically, and DNS-01 is needed for wildcards.
- Always alert on certificate expiry, because shorter lifetimes make manual renewal impossible.
- Next up is **Default Backend**, which decides what users see when a request matches no host or path rule at all.
