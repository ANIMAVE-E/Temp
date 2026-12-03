# TLS/SSL Basics

*Security (DevSecOps) › Infrastructure Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-tlsssl-basics

Aarav was an SRE at an online grocery company in Hyderabad. The Diwali sale was planned for 6:00 AM, and the team had spent three weeks load testing for 40,000 orders an hour. At 5:58 AM the mobile app started showing "Something went wrong" to every user. The servers were healthy, CPU was at 20%, and the database was idle. Nobody could place an order because the TLS certificate on `api` had expired at 05:30 IST, which is exactly midnight GMT.

The certificate had been bought by hand two years earlier by an engineer who had since left. Renewal emails went to that old inbox. Aarav issued a new certificate with certbot in ten minutes, and the website came back. The Android app did not. It took another 22 minutes to find that the server was sending only the leaf certificate, without the intermediate. In all, checkout was down for 47 minutes, about 11,000 orders failed, and the company lost close to ₹38 lakh in sales on its biggest day. Both problems were TLS basics.

![Map of this topic. A black header node, TLS/SSL Basics, points to six parts. What TLS is, and why we say SSL. Renewal on autopilot, certbot and cert-manager. The handshake, one round trip. Server config and common errors. Chain of trust, root, intermediate and leaf. Interview questions, what they really ask.](../images/security-devsecops-tlsssl-basics/1796024775563-888402963.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What TLS Is, and Why We Still Say SSL

> 💡 **In one line**
> 
> TLS (Transport Layer Security) is the protocol that encrypts a connection, proves the server's identity with a certificate, and detects tampering; SSL is the name of its older, now broken, predecessor.

SSL was created at Netscape in the 1990s. Every SSL version has since been broken, and TLS replaced it. People still say "SSL certificate" out of habit, but every secure site today speaks TLS. The certificate is the same kind of file either way.

| Version | Year | Status today |
|---|---|---|
| SSL 2.0 and 3.0 | 1995, 1996 | Broken, never enable (SSL 3.0 fell to POODLE in 2014) |
| TLS 1.0 and 1.1 | 1999, 2006 | Formally deprecated by RFC 8996 in 2021 |
| TLS 1.2 | 2008 | Still widely used and safe with modern ciphers |
| TLS 1.3 | 2018 | Current version, faster and simpler, prefer it |

TLS sits between TCP and your application. HTTPS is HTTP over TLS, and the same TLS also protects database connections, SMTP, gRPC and Kubernetes API calls.

> TLS does three jobs at once: keep the data secret, keep it unchanged, and prove who is on the other end.

---

## 2. The TLS 1.3 Handshake

Before any app data moves, client and server agree on keys. In TLS 1.3 this takes one round trip; TLS 1.2 needed two.

![TLS 1.3 handshake in two rows. First row: the ClientHello carries a key share and the SNI host name. The ServerHello picks a cipher. Both sides derive session keys via ECDHE, highlighted in yellow, without sending any secret. Second row: the server sends its certificate with a signed proof. The client verifies the root, the name and the dates. Finally app data flows encrypted with AES-GCM or ChaCha20, shown in black.](../images/security-devsecops-tlsssl-basics/1796024776279-114031678.png)

*One round trip, and everything after the ServerHello is encrypted.*

- **SNI:** the host name the client wants, sent in the ClientHello so one IP can serve many certificates.
- **Key share and ECDHE:** both sides combine their key shares to compute the same secret. An eavesdropper sees the shares but cannot compute it. A fresh secret per session gives *forward secrecy*: stealing the server's private key later does not unlock old traffic.
- **Certificate and signature:** the server signs the handshake with its private key, proving it owns the certificate.
- **Symmetric cipher:** bulk data uses fast symmetric encryption. TLS 1.3 has only five cipher suites, and the three you will see are `TLS_AES_128_GCM_SHA256`, `TLS_AES_256_GCM_SHA384` and `TLS_CHACHA20_POLY1305_SHA256`.

> **Note**
> 
> Asymmetric crypto (public and private keys) is used only during the handshake. Everything after that uses symmetric keys, which is why TLS is cheap on modern CPUs.

---

## 3. Certificates and the Chain of Trust

A certificate binds a public key to a name, and a Certificate Authority (CA) signs it. Your phone does not trust the leaf directly. It trusts a small set of root CAs in its trust store, and the server must send whatever links its leaf to one of them.

![The chain of trust from top to bottom. The root CA, in black, sits in the device trust store. It signs the intermediate CA, highlighted yellow. The intermediate signs the leaf certificate for api.example.com, valid 90 days. The server sends the leaf plus the intermediate. The client builds the path from the leaf up to a trusted root.](../images/security-devsecops-tlsssl-basics/1796024776944-402568173.png)

*If the server forgets the intermediate, the client cannot complete the path.*

That missing middle link was Aarav's second outage. Desktop Chrome can often fetch a missing intermediate on its own, so the website looked fine. Android apps do not, and failed with `Trust anchor for certification path not found`.

`openssl` shows you all of this. The outputs below are from a lab server running Ubuntu 24.04 with OpenSSL 3; your names and dates will differ.

```bash
echo | openssl s_client -connect api.example.com:443 -servername api.example.com -brief
```

*Connect, complete a handshake and print a short summary. The echo closes the session straight away.*

```plaintext
CONNECTION ESTABLISHED
Protocol version: TLSv1.3
Ciphersuite: TLS_AES_256_GCM_SHA384
Peer certificate: CN = api.example.com
Hash used: SHA256
Signature type: RSA-PSS
Verification: OK
Server Temp Key: X25519, 253 bits
```

```bash
echo | openssl s_client -connect api.example.com:443 -servername api.example.com 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

*Pull the leaf certificate and print who it is for, who signed it, and when it expires.*

```plaintext
subject=CN = api.example.com
issuer=C = US, O = Let's Encrypt, CN = R11
notBefore=Nov  2 04:11:53 2026 GMT
notAfter=Jan 31 04:11:52 2027 GMT
X509v3 Subject Alternative Name:
    DNS:api.example.com
```

Clients match the host name against the **Subject Alternative Name** (SAN) list, not the old Common Name. When the intermediate is missing, the full `s_client` output ends like this instead.

```plaintext
verify error:num=20:unable to get local issuer certificate
verify error:num=21:unable to verify the first certificate
...
Verify return code: 21 (unable to verify the first certificate)
```

---

## 4. Creating a Key and a Certificate

For a public site, you create a private key and a Certificate Signing Request (CSR) and send the CSR to a CA. The private key never leaves your server.

```bash
openssl req -new -newkey rsa:2048 -nodes \
  -keyout api.key -out api.csr \
  -subj "/CN=api.example.com" \
  -addext "subjectAltName=DNS:api.example.com"
```

*`-nodes` leaves the key unencrypted so nginx can start without a passphrase. Protect the file with chmod 600.*

For a lab or an internal test, a self signed certificate is enough. Browsers will warn because no trusted CA signed it.

```bash
openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
  -keyout lab.key -out lab.crt \
  -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost"
```

Certificate lifetimes are getting shorter on purpose. Under a CA/Browser Forum decision, the maximum life of a public TLS certificate dropped to 200 days in March 2026, and it falls to 100 days in 2027 and 47 days in 2029. Let's Encrypt certificates already last 90 days. The message is clear: renewal by hand does not scale, so automate it.

---

## 5. Renewal on Autopilot

On a VM with nginx, **certbot** from the EFF gets a free certificate from Let's Encrypt using the ACME protocol, edits the nginx config, and installs a timer that renews it.

```bash
sudo certbot --nginx -d api.example.com
sudo certbot renew --dry-run
systemctl list-timers | grep -i certbot
```

```plaintext
Processing /etc/letsencrypt/renewal/api.example.com.conf
Simulating renewal of an existing certificate for api.example.com
Congratulations, all simulated renewals succeeded:
  /etc/letsencrypt/live/api.example.com/fullchain.pem (success)
Mon 2026-11-30 21:47:00 IST 9h left  Mon 2026-11-30 09:12:04 IST 3h ago  snap.certbot.renew.timer  snap.certbot.renew.service
```

In Kubernetes, **cert-manager** does the same job. You describe an issuer once and ask for certificates as YAML. It stores them in Secrets and renews them before they expire.

```yaml
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: sre@example.com
    privateKeySecretRef:
      name: letsencrypt-prod-account
    solvers:
      - http01:
          ingress:
            ingressClassName: nginx
---
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: api-tls
  namespace: shop
spec:
  secretName: api-tls
  dnsNames:
    - api.example.com
  issuerRef:
    name: letsencrypt-prod
    kind: ClusterIssuer
```

*A ClusterIssuer for Let's Encrypt and a Certificate that lands in the api-tls Secret. A team inbox, not a personal one, gets the ACME emails.*

Automation can still fail silently, so watch expiry from outside too. This script is the kind Aarav now runs every morning from a CI job.

```bash
#!/usr/bin/env bash
set -euo pipefail

hosts=("api.example.com" "pay.example.com" "www.example.com")
limit_days=21
limit_seconds=$((limit_days * 86400))
status=0

for host in "${hosts[@]}"; do
  if ! cert=$(echo | openssl s_client -connect "${host}:443" -servername "${host}" 2>/dev/null | openssl x509); then
    echo "FAIL ${host}: could not fetch certificate"
    status=1
    continue
  fi
  expiry=$(echo "${cert}" | openssl x509 -noout -enddate | cut -d= -f2)
  if echo "${cert}" | openssl x509 -noout -checkend "${limit_seconds}" >/dev/null; then
    echo "OK   ${host} expires ${expiry}"
  else
    echo "WARN ${host} expires ${expiry}, less than ${limit_days} days left"
    status=1
  fi
done

exit "${status}"
```

*check-certs.sh: `-checkend` fails when the certificate expires within the given seconds, so no date maths is needed.*

```plaintext
OK   api.example.com expires Jan 31 04:11:52 2027 GMT
WARN pay.example.com expires Dec 12 23:59:59 2026 GMT, less than 21 days left
OK   www.example.com expires Feb 14 09:30:10 2027 GMT
```

---

## 6. Server Config and Common Errors

A sensible nginx server block for TLS looks like this. It follows the Mozilla *intermediate* profile, which suits most public sites.

```plaintext
server {
    listen 443 ssl;
    listen [::]:443 ssl;
    http2 on;
    server_name api.example.com;

    ssl_certificate     /etc/letsencrypt/live/api.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.example.com/privkey.pem;
    ssl_protocols       TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers off;
    ssl_session_timeout 1d;

    add_header Strict-Transport-Security "max-age=63072000" always;

    location / {
        proxy_pass http://127.0.0.1:8080;
    }
}
```

*nginx config. Note fullchain.pem, which holds the leaf and the intermediate. Pointing at cert.pem alone was Aarav's Android bug.*

Run `sudo nginx -t` before every reload. These are the errors you will meet most often and what they really mean.

| Error you see | What it usually means | First fix |
|---|---|---|
| certificate has expired | notAfter is in the past | Renew, then automate renewal |
| unable to get local issuer certificate | Intermediate missing from the server | Serve fullchain.pem |
| Hostname mismatch | Name not in the SAN list | Reissue with the right DNS names |
| self signed certificate in certificate chain | Private CA the client does not trust | Add the CA to the client trust store |
| handshake failure or protocol version | Client and server share no version or cipher | Allow TLS 1.2 and 1.3; upgrade the old client |

---

## 7. Aarav's Fix, Step by Step

1. **Inventory:** list every public and internal host name with its certificate, issuer and expiry date.
2. **Automate VMs:** certbot with the nginx plugin on each server, and `certbot renew --dry-run` tested.
3. **Automate Kubernetes:** cert-manager with a ClusterIssuer and one Certificate per host.
4. **Serve the full chain:** every server points at fullchain.pem, checked with `openssl s_client`.
5. **Drop old versions:** only TLS 1.2 and 1.3 allowed.
6. **Watch from outside:** check-certs.sh in a daily CI job, alerting the on call channel at 21 days.

Three months later, the Republic Day sale ran with 14 certificates renewed automatically in the weeks before it. Nobody had to remember a single date.

> 💡 **What changed**
> 
> Aarav stopped treating certificates as a yearly purchase and started treating them as short lived files that machines renew and monitors check. Understanding the chain of trust turned a 22 minute mystery into a one line config check.

---

## 8. Common Myths

**✅ Pros**

- Reality: SSL is dead; every secure connection today uses TLS, even if the product page says SSL.
- Reality: a free Let's Encrypt certificate gives the same encryption as a paid DV certificate.
- Reality: HTTPS proves you reached the named domain, not that the site is honest.
- Reality: a working website does not prove the chain is complete for apps.

**❌ Cons**

- Myth: we use SSL, so we are on the latest protocol.
- Myth: paid certificates encrypt more strongly than free ones.
- Myth: the padlock means the site is safe to trust.
- Myth: if Chrome shows the padlock, every client will connect.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renewing certificates by hand | Someone forgets and production goes down | Use certbot, cert-manager or ACM |
| Serving cert.pem instead of fullchain.pem | Apps fail with chain errors | Always serve the full chain |
| Using a personal email for CA notices | Warnings go to someone who left | Use a team alias |
| Leaving TLS 1.0 enabled for one old client | Weak protocol stays open to everyone | Upgrade the client, allow 1.2 and 1.3 |
| Committing private keys to Git | Anyone with repo access can impersonate you | Keep keys in a secrets store, revoke if leaked |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| SSL vs TLS? | SSL is the broken predecessor; use TLS 1.2 and 1.3 |
| Walk me through a TLS handshake | ClientHello, ServerHello, ECDHE key share, certificate, verification, symmetric data |
| What is a chain of trust? | Root in trust store, intermediate, leaf, server sends leaf plus intermediate |
| What is forward secrecy? | Fresh ephemeral keys per session, so a stolen private key cannot decrypt old traffic |
| How do you prevent expiry outages? | ACME automation, inventory, external expiry monitoring with alerts |

#### A weak answer and a strong one

> TLS encrypts data using the SSL certificate so hackers cannot read it.

> TLS 1.3 agrees on keys in one round trip using ECDHE, so each session has fresh keys and forward secrecy. The server proves its identity with a certificate that chains through an intermediate to a root the client trusts, and then data uses a symmetric cipher like AES-GCM. In practice I automate certificates with cert-manager and alert on expiry 21 days ahead.

The strong answer explains the handshake, trust and forward secrecy in plain words, then shows how the candidate keeps certificates healthy in real life.

---

## 11. Try This Today

About 20 minutes on any Linux machine, WSL or a free tier VM. No accounts needed.

- **Inspect a real site:** run `echo | openssl s_client -connect example.com:443 -servername example.com -brief` and note the version and cipher.
- **Read the certificate:** pipe the same command into `openssl x509 -noout -subject -issuer -dates -ext subjectAltName`.
- **See a broken chain:** visit `incomplete-chain.badssl.com` with `openssl s_client` and read the verify error.
- **Make your own:** create a self signed certificate with the `openssl req -x509` command above and serve it with `openssl s_server -accept 8443 -cert lab.crt -key lab.key -www`.
- **Automate the check:** save check-certs.sh, put three of your favourite sites in it, and run it.

---

## 12. Key Takeaways

- TLS replaced SSL; allow only TLS 1.2 and 1.3.
- The TLS 1.3 handshake takes one round trip and uses ECDHE for forward secrecy.
- Clients trust roots; servers must send the leaf plus the intermediate, which is fullchain.pem.
- Certificate lifetimes are shrinking, so renewal must be automated with ACME tools like certbot and cert-manager.
- Monitor expiry from outside with openssl x509 -checkend and alert weeks ahead.
- Next up is **Security Logging**, which starts Module 8 and covers what to log, where to send it and how to spot an attack in it.
