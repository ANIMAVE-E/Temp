# TLS Certificates

*Azure › Secrets & Key Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-tls-certificates

Avni was the only cloud engineer at a health insurance startup in Pune. About 42,000 policyholders used its mobile app to download policy documents and raise claims, and every request went through an Azure Application Gateway in front of the API. The TLS certificate on that gateway had been bought a year earlier by a developer who had since left. It lived as a PFX file on that developer's old laptop, and the renewal reminder emails went to a mailbox nobody read.

At 11:58 PM on a Saturday the certificate expired. The Android and iOS apps refused to connect, because they verify certificates strictly, and every claim screen showed a vague network error. It took Avni 3 hours and 20 minutes to find the cause, buy a new certificate, export a PFX with the right password and upload it to the gateway. Customer care logged 1,900 complaints by Monday. The CTO asked one question in the review: "How do we make sure a certificate never expires on us again?" This topic is the answer Avni built.

![Map of this topic. A black header node labelled TLS Certificates points to a dashed box with six parts. What a certificate is, identity plus public key, in yellow. The TLS handshake, chain, name and dates. Where Azure uses them, App Service, Application Gateway and Front Door. Key Vault certificates, policy, issuer and versions, in yellow. Auto renewal, Avni's expiry fixed. And interview questions, what they really ask, in grey.](../images/azure-tls-certificates/1796039728538-636736818.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a TLS Certificate Actually Is

> 💡 **In one line**
> 
> A TLS certificate is a signed file that binds a hostname such as api.contoso.in to a public key, so a client can check it is talking to the real server and then set up an encrypted connection with it.

The certificate is the public half. It contains the subject name, the **Subject Alternative Names** (SANs) the certificate is valid for, the public key, a validity window (*notBefore* and *notAfter*), and a signature from a **certificate authority** (CA). The matching **private key** stays on the server and is never shared. Whoever holds the private key can prove they own the certificate.

Browsers and phones trust a small set of **root CAs**. Roots rarely sign server certificates directly. They sign **intermediate** certificates, and intermediates sign your **leaf** certificate. Your server must send the leaf plus the intermediate, called the **chain**, so the client can walk up to a root it already trusts.

- **PEM:** Base64 text with `-----BEGIN CERTIFICATE-----` lines. Common on Linux, nginx and Kubernetes.
- **PFX or PKCS#12:** one binary file holding the certificate, the chain and the private key, usually password protected. App Service and Application Gateway accept it.
- **CSR:** a certificate signing request. You generate a key pair, send the CSR to a CA, and the CA returns a signed certificate.

> Encryption is only half the job. The certificate proves who is on the other end, and that is why an expired one breaks everything.

---

## 2. How the TLS Handshake Uses the Certificate

Every HTTPS connection starts with a handshake. With TLS 1.3 it finishes in one round trip, and the certificate check sits right in the middle of it.

![TLS handshake in two rows. First row: the client sends ClientHello with supported TLS versions and the SNI hostname. The server sends its certificate chain, the leaf plus the intermediate, in yellow. The client verifies the chain up to a trusted root, checks the name and the dates, in yellow. Second row: the key exchange with ECDHE creates session keys. Finally encrypted traffic flows and HTTPS requests go through, in black.](../images/azure-tls-certificates/1796039729398-169139685.png)

*The client trusts the server only after the chain, the hostname and the dates all check out.*

- **SNI:** Server Name Indication. The client sends the hostname in the first message so one IP address can serve many certificates. App Service SNI bindings rely on it.
- **Chain check:** each certificate must be signed by the next one up, ending at a root in the client's trust store. A missing intermediate fails on many Android phones even when a desktop browser works.
- **Name check:** the hostname must match a SAN entry. A wildcard like `*.contoso.in` covers `api.contoso.in` but not `v2.api.contoso.in`.
- **Date check:** the current time must sit between notBefore and notAfter. One second past notAfter and strict clients refuse to connect.

Public certificate lifetimes are getting shorter. Under the CA/Browser Forum rules, public TLS certificates issued from March 2026 can be valid for at most 200 days, and the limit keeps dropping in steps to 47 days by 2029. Manual renewal once a year is already gone. Automation is the only sane way forward.

---

## 3. Where Certificates Live in Azure

Azure gives you several places to terminate TLS. Picking the right one decides how much renewal work you do.

| Option | What it gives you | Renewal | Good for |
|---|---|---|---|
| App Service managed certificate | Free certificate for a custom domain on your web app | Automatic | Simple sites on Basic tier or higher, no wildcard |
| Key Vault certificate | Central store with policy, versions and access control | Automatic with an integrated CA or self signed | Shared certificates used by many services |
| Application Gateway listener | TLS at the regional layer 7 load balancer | Picks up new Key Vault versions by itself | APIs behind a WAF in one region |
| Azure Front Door managed certificate | Free certificate on the global edge | Automatic | Global sites and CDN style traffic |
| AKS with cert-manager | Kubernetes issues and renews certificates as secrets | Automatic with ACME issuers like Let's Encrypt | Ingress controllers inside clusters |

Key Vault supports two integrated public CAs, **DigiCert** and **GlobalSign**. With either one, Key Vault can order, receive and renew certificates on its own. For any other CA you use the issuer name `Unknown`, create a CSR in Key Vault, get it signed outside, and merge the result back. The private key never leaves the vault in that flow.

> **Note**
> 
> A Key Vault certificate is really three objects with the same name: the certificate, a key holding the private key, and a secret holding the full PFX or PEM. Services such as Application Gateway and App Service read the **secret**, which is why they need secret read permission.

---

## 4. Inspecting a Certificate with openssl

Before changing anything, look at what the server is really sending. These commands work from any Linux machine or Azure Cloud Shell. The output below is from OpenSSL 3.0 on Ubuntu 24.04; your dates and issuer will differ.

```bash
openssl s_client -connect api.contoso.in:443 -servername api.contoso.in </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

*`-servername` sends SNI. The second openssl prints the subject, issuer, validity dates and SAN list.*

```plaintext
subject=CN = api.contoso.in
issuer=C = US, O = DigiCert Inc, CN = DigiCert Global G2 TLS RSA SHA256 2020 CA1
notBefore=Jun  2 00:00:00 2026 GMT
notAfter=Dec 18 23:59:59 2026 GMT
X509v3 Subject Alternative Name: 
    DNS:api.contoso.in, DNS:claims.contoso.in
```

#### Will it expire soon?

```bash
openssl s_client -connect api.contoso.in:443 -servername api.contoso.in </dev/null 2>/dev/null \
  | openssl x509 -noout -checkend 2592000
```

*`-checkend` takes seconds. 2592000 seconds is 30 days. Exit code 1 means it expires inside that window.*

```plaintext
Certificate will expire
```

#### Is the chain complete?

```bash
openssl s_client -connect api.contoso.in:443 -servername api.contoso.in -showcerts </dev/null 2>/dev/null \
  | grep -E '^ *[0-9] s:|^Verification'
```

```plaintext
 0 s:CN = api.contoso.in
 1 s:C = US, O = DigiCert Inc, CN = DigiCert Global G2 TLS RSA SHA256 2020 CA1
Verification: OK
```

Depth 0 is the leaf and depth 1 is the intermediate. If you only see depth 0 and a line like `Verification error: unable to verify the first certificate`, the server is not sending its intermediate, and many phones will fail even though a laptop browser may work.

---

## 5. Creating a Certificate in Azure Key Vault

Every Key Vault certificate is created from a **policy**. The policy says who issues it, the key type and size, the subject and SANs, how long it lives and what happens before it expires. Here is the policy Avni wrote for a lab certificate. It uses the `Self` issuer so it costs nothing; in production the issuer name would point to a DigiCert or GlobalSign issuer set up in the vault.

```json
{
  "issuerParameters": { "name": "Self" },
  "keyProperties": {
    "exportable": true,
    "keyType": "RSA",
    "keySize": 2048,
    "reuseKey": false
  },
  "secretProperties": { "contentType": "application/x-pkcs12" },
  "x509CertificateProperties": {
    "subject": "CN=api.contoso.in",
    "subjectAlternativeNames": { "dnsNames": ["api.contoso.in", "claims.contoso.in"] },
    "keyUsage": ["digitalSignature", "keyEncipherment"],
    "ekus": ["1.3.6.1.5.5.7.3.1"],
    "validityInMonths": 6
  },
  "lifetimeActions": [
    { "trigger": { "daysBeforeExpiry": 30 }, "action": { "actionType": "AutoRenew" } }
  ]
}
```

*policy.json. The EKU 1.3.6.1.5.5.7.3.1 means server authentication. reuseKey false gives every renewal a fresh key pair.*

```bash
az keyvault create --name kv-contoso-prod --resource-group rg-prod --location centralindia \
  --enable-rbac-authorization true
az keyvault certificate create --vault-name kv-contoso-prod --name api-cert --policy @policy.json
az keyvault certificate show --vault-name kv-contoso-prod --name api-cert \
  --query "{expires:attributes.expires, thumbprint:x509ThumbprintHex, secretId:sid}" -o json
```

*Create a vault with Azure RBAC, create the certificate from the policy, then read back its expiry, thumbprint and secret ID.*

```plaintext
{
  "expires": "2027-05-30T10:14:22+00:00",
  "secretId": "https://kv-contoso-prod.vault.azure.net/secrets/api-cert/6f1c2b9a4d8e4f0b9c7a3e5d2b1f8a60",
  "thumbprint": "8E4B2F7A91C35D0E6B4A2C9F7D1E3B5A0C8F6D24"
}
```

Look at the `secretId`. It ends with a version string. Every renewal creates a new version. If a service is pointed at that exact version, it will keep serving the old certificate forever. Point services at the **versionless** ID, which simply drops the last part: `https://kv-contoso-prod.vault.azure.net/secrets/api-cert`.

---

## 6. Auto Renewal and Binding to Azure Services

Auto renewal is a chain. The vault renews, the consuming services notice, and someone is told if anything breaks.

![Auto renewal flow in two rows. First row: the certificate policy with AutoRenew 30 days before expiry, in yellow. Key Vault renews and the CA issues a new version. An Event Grid event fires saying a new version was created. Second row: Application Gateway polls the versionless secret every 4 hours, in yellow. Users get the new certificate with no restart and no upload, in black.](../images/azure-tls-certificates/1796039730013-473580353.png)

*Once every link in this chain is set up, renewal is a non event.*

#### Application Gateway

Application Gateway v2 reads certificates straight from Key Vault through a **user assigned managed identity**. Give that identity the *Key Vault Secrets User* role on the vault, then reference the versionless secret ID. The gateway checks Key Vault every four hours and loads a renewed version on its own.

```bash
az identity create --name id-agw-prod --resource-group rg-prod
PRINCIPAL_ID=$(az identity show --name id-agw-prod --resource-group rg-prod --query principalId -o tsv)
KV_ID=$(az keyvault show --name kv-contoso-prod --query id -o tsv)
az role assignment create --assignee-object-id "$PRINCIPAL_ID" --assignee-principal-type ServicePrincipal \
  --role "Key Vault Secrets User" --scope "$KV_ID"
az network application-gateway identity assign --gateway-name agw-prod --resource-group rg-prod \
  --identity id-agw-prod
az network application-gateway ssl-cert create --gateway-name agw-prod --resource-group rg-prod \
  --name api-cert --key-vault-secret-id "https://kv-contoso-prod.vault.azure.net/secrets/api-cert"
```

*Identity, role, then a gateway certificate that points to the versionless secret.*

#### App Service

For a simple site, the free managed certificate is enough. For a shared or wildcard certificate, import it from Key Vault. App Service then syncs renewed versions by itself.

```bash
az webapp config ssl create --resource-group rg-prod --name app-portal --hostname portal.contoso.in
az webapp config ssl import --resource-group rg-prod --name app-portal \
  --key-vault kv-contoso-prod --key-vault-certificate-name api-cert
az webapp config ssl bind --resource-group rg-prod --name app-portal \
  --certificate-thumbprint 8E4B2F7A91C35D0E6B4A2C9F7D1E3B5A0C8F6D24 --ssl-type SNI
az webapp update --resource-group rg-prod --name app-portal --https-only true
az webapp config set --resource-group rg-prod --name app-portal --min-tls-version 1.2
```

*Use either the managed certificate or the Key Vault import for a hostname, then bind with SNI, force HTTPS and set TLS 1.2 as the floor.*

#### Alerts

Key Vault publishes events to **Event Grid**, including `Microsoft.KeyVault.CertificateNearExpiry`, `CertificateExpired` and `CertificateNewVersionCreated`. Route them to an Azure Monitor action group, a Logic App or a Teams channel. A renewal that fails because DNS validation broke will then reach a human weeks before users notice.

---

## 7. Avni's Fix, Step by Step

Here is what Avni shipped the week after the outage. None of it costs extra beyond the certificate itself.

1. **Inventory:** list every hostname and where its TLS ends: two Application Gateway listeners, one App Service, one Front Door endpoint.
2. **One vault:** create `kv-contoso-prod` with Azure RBAC and purge protection, so nobody can delete a certificate by mistake.
3. **Issuer:** connect the existing DigiCert account as a Key Vault issuer, and create `api-cert` with an AutoRenew action 30 days before expiry.
4. **Gateway:** give the gateway a managed identity with Key Vault Secrets User, and point both listeners to the versionless secret ID.
5. **Alerts:** send CertificateNearExpiry and CertificateExpired events from Event Grid to an action group that emails and pages the on call engineer.
6. **Probe:** add a weekly pipeline job that runs `openssl x509 -checkend` against every public hostname, as a second safety net.
7. **Delete the laptop copy:** no PFX files in mailboxes, laptops or Git, ever again.

> 💡 **What changed**
> 
> The certificate itself was never the problem. The problem was a manual process with one person and one laptop in it. After the fix, the vault renews, the gateway picks it up within four hours, and two separate alerts fire if anything in that chain stops working. The next renewal happened on a Tuesday and nobody noticed, which was exactly the point.

---

## 8. Common Myths

**✅ Pros**

- Reality: an expired certificate is a full outage for strict clients like mobile apps and APIs.
- Reality: Key Vault can renew automatically with DigiCert, GlobalSign or a self signed issuer.
- Reality: with a versionless secret ID, Application Gateway loads the renewed version by itself.
- Reality: a wildcard is one key on many hosts; a leak exposes all of them.

**❌ Cons**

- Myth: an expired certificate only shows a warning that users can click through.
- Myth: Key Vault just stores the PFX and someone still has to renew it.
- Myth: after renewal you must re-upload the certificate to every gateway.
- Myth: one wildcard certificate everywhere is always the simplest and safest choice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing a service at a versioned secret ID | Renewal happens but the old certificate keeps being served | Use the versionless secret ID |
| Uploading only the leaf certificate | Android phones and API clients fail the chain check | Include the intermediate in the PFX or PEM |
| Keeping PFX files on laptops or in Git | Private key leaks and nobody knows who has a copy | Create the key inside Key Vault and never export it |
| Gateway identity without secret access | Listener goes into a failed state after a change | Grant Key Vault Secrets User to the gateway identity |
| No expiry alerts | A failed renewal is found by customers | Route Key Vault Event Grid events to an action group |

---

## 10. Interview Questions on This Topic

Certificates come up in cloud, DevOps and SRE interviews, often as an outage story.

| Question | What a strong answer includes |
|---|---|
| What does a TLS certificate prove? | Hostname bound to a public key, signed by a trusted CA, private key stays on the server |
| What is a certificate chain? | Leaf, intermediate, root; server must send the intermediate |
| How do you automate renewal on Azure? | Key Vault policy with AutoRenew, integrated CA, versionless references, Event Grid alerts |
| What is SNI and why does it matter? | Hostname in ClientHello lets one IP serve many certificates |
| A certificate works in Chrome but fails on Android. Why? | Missing intermediate; check with openssl s_client -showcerts |

#### A weak answer and a strong one

> We buy an SSL certificate every year and upload it to the server, and the team gets a reminder email before it expires.

> We create certificates in Azure Key Vault with a DigiCert issuer and an AutoRenew action 30 days before expiry. Application Gateway and App Service read the versionless secret through managed identities, so renewals roll out without any upload. CertificateNearExpiry events go to our on call action group, and a weekly openssl check covers public endpoints. We set this up after an expired certificate took our mobile app down for three hours.

The strong answer names the actual mechanism, explains why renewals reach every service, includes monitoring, and ends with a real reason the team built it.

---

## 11. Try This Today

Create, inspect and auto renew a certificate on an Azure free account in about 30 minutes. A Standard Key Vault with one self signed certificate costs very little, as long as you delete it before any renewal runs.

- **Create:** a resource group and a Key Vault in Central India, then save the policy from section 5 with your own hostname in the subject and SANs.
- **Issue:** run `az keyvault certificate create` with that policy and check the expiry with `az keyvault certificate show`.
- **Download and inspect:** run `az keyvault certificate download --vault-name YOUR_VAULT --name api-cert --file cert.pem`, then `openssl x509 -in cert.pem -noout -subject -dates -ext subjectAltName`.
- **Check a real site:** point `openssl s_client -showcerts` at a site you use daily and read its chain.
- **Clean up:** delete the resource group when you are done.

---

## 12. Key Takeaways

- A TLS certificate binds a hostname to a public key, and the private key must stay on the server or in Key Vault.
- Clients check the chain, the hostname and the dates; failing any one of them breaks the connection.
- Key Vault certificates come from a policy with an issuer, key settings, validity and lifetime actions like AutoRenew.
- Point Application Gateway and App Service at the versionless secret ID so renewals roll out by themselves.
- Route Key Vault Event Grid events to alerts, because certificate lifetimes keep getting shorter.
- Next up is **Microservices Fundamentals**, which explains how to split an application into small services that each own their data and deploy on their own.
