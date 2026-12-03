# Certificate Manager

*Google Cloud › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-certificate-manager

Kabir was a cloud engineer at a fashion marketplace in Gurugram that gave every seller a storefront like `jaipurprints.stylekart.in`. There were 180 seller subdomains, the main site and a checkout domain, all behind one Google Cloud load balancer. Certificates came from a certbot cron job on a small VM, which renewed them and uploaded them as classic SSL certificate resources.

On the Saturday of the winter sale the cron job had been failing quietly for three weeks because the VM's disk was full. At 10:42 AM the certificate for `checkout.stylekart.in` expired. Browsers showed a full page security warning, and for 47 minutes almost nobody could pay. The finance team later estimated about ₹6.5 lakh in lost orders. Kabir's manager asked for one thing: certificates that renew themselves and cannot be forgotten. That is Certificate Manager.

![Map of this topic. A black header node, Certificate Manager, points to six parts. What it manages, TLS certificates for load balancers. Certificate maps, one certificate per hostname. Certificate types, Google managed or uploaded. Kabir's sale day, no more expired certificates. DNS authorization, proving you own the domain. And interview questions, what they really ask.](../images/gcp-certificate-manager/1796027037675-569748327.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Certificate Manager Is

> 💡 **In one line**
> 
> Certificate Manager is a Google Cloud service that obtains, stores, renews and serves TLS certificates for Google Cloud load balancers, and decides which certificate to present for each hostname at very large scale.

When a browser connects over HTTPS, the load balancer must present a certificate that matches the hostname the browser asked for. Certificate Manager handles that whole lifecycle. It can ask a public certificate authority for a certificate, prove to the CA that you own the domain, renew the certificate well before it expires and attach it to the right load balancer, all without a server, cron job or person in the loop.

It works with the Application Load Balancers (global external, regional external, regional internal and cross region internal) and with proxy Network Load Balancers. It does not issue certificates you download and install on a VM; for that you would still use a CA directly or a tool like certbot.

---

## 2. Why Not Just Use Classic SSL Certificates?

Google Cloud has older *Compute Engine SSL certificate* resources, created with `gcloud compute ssl-certificates`. They still work, and many tutorials use them. Here is how they compare.

|  | Classic SSL certificate resources | Certificate Manager |
|---|---|---|
| Certificates per target proxy | Up to 15 | Thousands, through a certificate map |
| Wildcard Google managed certs | No | Yes, with DNS authorization |
| Get a cert before switching DNS | No, domain must point to the LB first | Yes, with DNS authorization |
| Hostname based selection | Basic SNI across a short list | Map entries per hostname plus a primary fallback |
| Private CA certificates | Upload only | Issued automatically through CA Service |

Kabir hit the 15 certificate limit months earlier, which is why the team had crammed many names into each certbot certificate. Certificate Manager removes that limit.

---

## 3. Certificate Types and Domain Authorization

- **Google managed public certificates:** Google requests them from a public CA, renews them automatically and never shows you the private key. Public certificate lifetimes are short and getting shorter, so automatic renewal matters.
- **Google managed private certificates:** issued by your own CA in Certificate Authority Service, through a *certificate issuance config*, for internal load balancers.
- **Self managed certificates:** you upload a certificate and private key you got elsewhere, such as an EV certificate from a commercial CA. You must renew and reupload them yourself.

Before a public CA issues a certificate, you must prove you control the domain. Certificate Manager offers two ways.

| Method | How it proves ownership | Wildcards | Use it when |
|---|---|---|---|
| DNS authorization | A CNAME record under _acme-challenge that you add once | Yes | Migrations, wildcards, issuing before cutover |
| Load balancer authorization | The CA reaches the domain through your load balancer | No | A simple new site already pointing at the LB |

> **Note**
> 
> The industry is cutting public certificate lifetimes in stages: to 200 days from March 2026 and down to 47 days by 2029, under a CA/Browser Forum decision. Anything renewed by hand will break more often. Automation is no longer optional.

---

## 4. Issuing a Wildcard Certificate with gcloud

Kabir started with a DNS authorization for `stylekart.in`. One authorization covers the apex domain and its wildcard.

```bash
gcloud services enable certificatemanager.googleapis.com

gcloud certificate-manager dns-authorizations create stylekart-auth \
  --domain="stylekart.in"

gcloud certificate-manager dns-authorizations describe stylekart-auth
```

```plaintext
createTime: '2026-11-20T06:02:11.524Z'
dnsResourceRecord:
  data: 6b1f0e4c-93a2-4d7e-b8c5-1a2f3e4d5c6b.4.authorize.certificatemanager.goog.
  name: _acme-challenge.stylekart.in.
  type: CNAME
domain: stylekart.in
name: projects/stylekart-prod/locations/global/dnsAuthorizations/stylekart-auth
updateTime: '2026-11-20T06:02:12.087Z'
```

*Output from Cloud Shell; the CNAME target is unique to your authorization.*

Add that CNAME in your DNS. If the zone is in Cloud DNS, it is one command. Then create the certificate for both the apex and the wildcard.

```bash
gcloud dns record-sets create _acme-challenge.stylekart.in. \
  --zone=stylekart-zone --type=CNAME --ttl=300 \
  --rrdatas="6b1f0e4c-93a2-4d7e-b8c5-1a2f3e4d5c6b.4.authorize.certificatemanager.goog."

gcloud certificate-manager certificates create stylekart-cert \
  --domains="stylekart.in,*.stylekart.in" \
  --dns-authorizations=stylekart-auth

gcloud certificate-manager certificates describe stylekart-cert \
  --format="yaml(managed.state,managed.domains,expireTime)"
```

```plaintext
expireTime: '2027-02-18T05:31:40Z'
managed:
  domains:
  - stylekart.in
  - '*.stylekart.in'
  state: ACTIVE
```

*State moves from PROVISIONING to ACTIVE once the CA has validated the CNAME, often within minutes and sometimes up to an hour.*

![Issuing a managed certificate with DNS authorization, in two rows. Top row from left to right: create a DNS authorization for stylekart.in. Add the CNAME record under _acme-challenge. Create the managed certificate for the apex and wildcard, highlighted yellow. Bottom row: the public CA validates by reading the CNAME. Finally, in black, the certificate state is ACTIVE and it is renewed automatically.](../images/gcp-certificate-manager/1796027039784-705431733.png)

*The CNAME stays in DNS, so every future renewal is validated without anyone touching it.*

---

## 5. Certificate Maps: Choosing a Certificate per Hostname

A global external load balancer does not get certificates directly. It gets a **certificate map**, and the map holds **entries** that say which certificate serves which hostname. The browser's SNI field, the hostname it sends during the TLS handshake, picks the entry.

![How a certificate is chosen. The browser sends a TLS hello with SNI shop.stylekart.in. The target HTTPS proxy of the global external Application Load Balancer passes it to the certificate map, stylekart-map, highlighted yellow. The map has three entries: an entry for stylekart.in with the apex certificate, an entry for star dot stylekart.in with the wildcard certificate, highlighted yellow, and a grey primary entry used as a fallback when no hostname matches.](../images/gcp-certificate-manager/1796027040798-471586986.png)

*An exact hostname entry beats a wildcard entry, and the primary entry catches everything else.*

```bash
gcloud certificate-manager maps create stylekart-map

gcloud certificate-manager maps entries create apex-entry \
  --map=stylekart-map --certificates=stylekart-cert \
  --hostname="stylekart.in"

gcloud certificate-manager maps entries create wildcard-entry \
  --map=stylekart-map --certificates=stylekart-cert \
  --hostname="*.stylekart.in"

gcloud certificate-manager maps entries create default-entry \
  --map=stylekart-map --certificates=stylekart-cert \
  --set-primary

gcloud compute target-https-proxies update stylekart-https-proxy \
  --certificate-map=stylekart-map --global
```

*The last command attaches the map to the existing load balancer. Once a map is attached, it takes precedence over any classic certificates still on the proxy.*

For regional load balancers and the cross region internal load balancer there are no maps. You attach Certificate Manager certificates directly to the target proxy with `--certificate-manager-certificates`.

#### The same setup in Terraform

```hcl
variable "url_map_id" {
  type = string
}

resource "google_certificate_manager_dns_authorization" "stylekart" {
  name   = "stylekart-auth"
  domain = "stylekart.in"
}

resource "google_certificate_manager_certificate" "stylekart" {
  name = "stylekart-cert"
  managed {
    domains            = ["stylekart.in", "*.stylekart.in"]
    dns_authorizations = [google_certificate_manager_dns_authorization.stylekart.id]
  }
}

resource "google_certificate_manager_certificate_map" "stylekart" {
  name = "stylekart-map"
}

resource "google_certificate_manager_certificate_map_entry" "wildcard" {
  name         = "wildcard-entry"
  map          = google_certificate_manager_certificate_map.stylekart.name
  certificates = [google_certificate_manager_certificate.stylekart.id]
  hostname     = "*.stylekart.in"
}

resource "google_compute_target_https_proxy" "stylekart" {
  name            = "stylekart-https-proxy"
  url_map         = var.url_map_id
  certificate_map = "//certificatemanager.googleapis.com/${google_certificate_manager_certificate_map.stylekart.id}"
}

```

*The certificate_map field on the proxy needs the full resource name with the certificatemanager prefix.*

---

## 6. Checking What Users Actually See

The console can say ACTIVE while users still get an old certificate, for example if DNS still points at an old load balancer. Always check from outside with `openssl`.

```bash
openssl s_client -connect checkout.stylekart.in:443 \
  -servername checkout.stylekart.in </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -enddate
```

```plaintext
subject=CN=stylekart.in
issuer=C=US, O=Google Trust Services, CN=WR1
notAfter=Feb 18 05:31:40 2027 GMT
```

*Run from any Linux or Mac terminal; your issuer and dates will differ.*

Kabir also added a Cloud Monitoring uptime check on the checkout URL. Uptime checks can alert when a certificate is close to expiry, which catches the self managed certificates that still exist for a couple of partner domains.

---

## 7. Kabir's Migration, Step by Step

The migration had to happen without a single second of certificate errors, because the site was live. DNS authorization made that possible.

1. **Authorize:** create DNS authorizations for `stylekart.in` and add the CNAME records.
2. **Issue first:** create the apex and wildcard managed certificate and wait for ACTIVE, while traffic still uses the old certbot certificates.
3. **Build the map:** add apex, wildcard and a few exact entries for seller custom domains, plus a primary entry.
4. **Attach:** update the target HTTPS proxy with `--certificate-map`.
5. **Verify:** run `openssl s_client` against checkout, the main site and five random seller subdomains.
6. **Retire:** delete the old classic SSL certificate resources and shut down the certbot VM.

The next sale ran through two renewals' worth of time without anyone opening a terminal. When 60 new sellers joined, their subdomains were covered by the wildcard on day one, with no change at all.

> 💡 **What changed**
> 
> The certificates themselves were similar. What changed was ownership of the boring part. Renewal moved from a fragile VM that one person remembered to a managed service that proves domain ownership through a permanent CNAME and renews on its own.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: DNS authorization lets you issue and test a certificate before any traffic moves.
- Reality: wildcard managed certificates work, but only with DNS authorization.
- Reality: Google managed certificates renew automatically well before expiry.
- Reality: classic certificates still work, but Certificate Manager scales far beyond 15 per proxy.

**❌ Cons**

- Myth: you must point DNS at the new load balancer before you can get a certificate.
- Myth: Google never issues wildcard certificates automatically.
- Myth: managed certificates still need a yearly calendar reminder.
- Myth: classic SSL certificate resources and Certificate Manager are the same thing.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting the _acme-challenge CNAME after issue | The next automatic renewal fails | Leave the CNAME in DNS for good |
| CAA record that blocks Google's CA | Certificate stays stuck in PROVISIONING | Allow the CA in your CAA records, or remove the restriction |
| No primary entry in the map | Clients without matching SNI get a handshake failure | Add a primary entry with a sensible default cert |
| Trusting the console only | Users still see an old cert through old DNS | Check with openssl s_client from outside |
| Using load balancer authorization for a wildcard | Wildcards are not supported that way | Use DNS authorization |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does Certificate Manager do? | Issues, renews and serves TLS certs for Google load balancers at scale |
| DNS vs load balancer authorization? | CNAME proves ownership in advance and allows wildcards; LB method needs traffic already on the LB |
| What is a certificate map? | Hostname entries plus a primary fallback, chosen by SNI on global external LBs |
| How do you migrate certs with zero downtime? | Issue with DNS authorization first, attach the map, verify with openssl, then retire old certs |
| Why automate renewal? | Short and shrinking lifetimes; manual renewals cause outages |

#### A weak answer and a strong one

> Certificate Manager gives you free SSL certificates on Google Cloud.

> Certificate Manager obtains and renews TLS certificates for Google load balancers. I use DNS authorization, so a permanent CNAME proves ownership, which lets me issue wildcards and get certificates before moving traffic. On the global load balancer a certificate map picks the certificate by SNI, with a primary entry as fallback. We moved 180 seller subdomains off a certbot VM this way and have not had an expired certificate since.

The strong answer explains how ownership is proved, how a certificate is chosen per request and why that removes outages, with a real migration as proof.

---

## 10. Try This Today

You need a domain you control. A cheap domain or a free subdomain from a DNS provider that lets you add CNAME records is enough. No load balancer is required for the first part.

- **Authorize:** create a DNS authorization for your domain and add the CNAME it gives you.
- **Issue:** create a managed certificate for the domain and its wildcard, then watch it move to ACTIVE with `gcloud certificate-manager certificates describe`.
- **Inspect:** use `dig CNAME _acme-challenge.yourdomain +short` to confirm the record from outside.
- **Optional:** attach it through a certificate map to a test global external Application Load Balancer in front of a Cloud Run service, check it with openssl, then delete the load balancer so it stops billing.

---

## 11. Key Takeaways

- Certificate Manager issues, renews and serves TLS certificates for Google Cloud load balancers.
- DNS authorization uses a permanent CNAME, supports wildcards and lets you issue before cutover.
- Global external load balancers use certificate maps; SNI picks an entry, and a primary entry is the fallback.
- Regional load balancers and the cross region internal load balancer take Certificate Manager certificates directly.
- Always confirm what users see with openssl, and never delete the _acme-challenge CNAME.
- Next up is **Cloud Armor**, which puts a web application firewall and DDoS protection in front of the same load balancers.
