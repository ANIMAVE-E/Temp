# Identity-Aware Proxy (IAP)

*Google Cloud › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-identity-aware-proxy-iap

Aadhya was the senior SRE at a logistics company in Gurugram that moved about 80,000 parcels a day. Two things kept Aadhya awake. The first was the ops console, an internal web app where the support team could reroute shipments and refund customers. It sat on a public IP, protected only by a shared username and password that had been passed around on WhatsApp for three years. The second was SSH: 14 Compute Engine VMs had port 22 open to the whole internet, and the logs showed around 9,000 failed login attempts every day.

Then a former contractor's laptop was stolen. Nobody could say for sure whether the shared ops console password was saved on it. The team rotated the password that night, which locked out 40 support agents for half a day and cost an estimated ₹6 lakh in delayed deliveries. The CTO asked Aadhya for a plan by Monday: no shared passwords, no open SSH ports and no expensive VPN. The answer was a Google Cloud service the company had never switched on.

![Map of this topic. A black header node, Identity-Aware Proxy (IAP), points to six parts. What IAP is, a login gate per request. How a request flows, sign in, check and forward. What it protects, web apps, SSH and RDP. Web apps behind IAP, with gcloud, Terraform and headers. SSH without public IPs, using IAP TCP forwarding. And interview questions, what they really ask.](../images/gcp-identity-aware-proxy-iap/1796027083044-684602503.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Identity-Aware Proxy Actually Is

> 💡 **In one line**
> 
> Identity-Aware Proxy (IAP) is a Google Cloud service that sits in front of your apps and VMs and lets a request through only after it has checked who the user is and whether IAM allows that user, so access depends on identity instead of on network location or a shared password.

The old model was a castle with a moat. Anyone inside the office network or the VPN was trusted, and anyone outside was not. IAP follows the **zero trust** idea that Google described in its BeyondCorp work: no network is trusted by default, and every single request must prove who is making it.

With IAP turned on, a person opening the ops console first signs in with their Google work account. IAP then checks IAM. Only if the user has the right role on that specific app does the request reach your backend. There is no shared password to leak, and removing someone from a Google group removes their access everywhere at once.

---

## 2. How a Request Passes Through IAP

For web apps, IAP is built into Google Cloud's load balancing path. Your app does not need to change to be protected, although it should verify what IAP sends it.

![Request flow in two rows. Top row from left to right: the user opens ops.shipfast.in, then signs in with Google using a work account and 2-step verification, then IAP checks the IAM role and context, highlighted in yellow. This leads to the bottom row: the load balancer forwards the request and adds a signed JWT header, then the app verifies the JWT audience and issuer, highlighted in yellow, and the black final node, the page is served to the right person.](../images/gcp-identity-aware-proxy-iap/1796027084135-274119456.png)

*IAP decides before your backend ever sees the request, then tells the backend who the user is in a signed header.*

- **Authentication:** the user signs in with a Google identity, such as a Google Workspace or Cloud Identity account. IAP can also use external identities through Identity Platform.
- **Authorization:** IAP checks whether the user holds `roles/iap.httpsResourceAccessor` (IAP-secured Web App User) on the project or on that backend.
- **Context:** optionally, IAM conditions with access levels can also require a corporate IP range or a managed device.
- **Signed identity:** allowed requests carry an `x-goog-iap-jwt-assertion` header, a JWT signed by Google that names the user.

---

## 3. What IAP Can Protect

| What you protect | How IAP sits in front | IAM role users need |
|---|---|---|
| Apps on Compute Engine or GKE | Backend service of an Application Load Balancer | roles/iap.httpsResourceAccessor |
| App Engine apps | Built in, switched on per app | roles/iap.httpsResourceAccessor |
| Cloud Run services | Directly on the service or behind a load balancer | roles/iap.httpsResourceAccessor |
| SSH and RDP to VMs | TCP forwarding through an IAP tunnel | roles/iap.tunnelResourceAccessor |
| Any TCP port, such as a database | gcloud compute start-iap-tunnel | roles/iap.tunnelResourceAccessor |

IAP's core features have no separate charge; you pay for the load balancer and normal traffic. Advanced device based rules come from Chrome Enterprise Premium, which is licensed separately.

---

## 4. Putting IAP in Front of a Web App

The ops console ran on a managed instance group behind a global external Application Load Balancer, with a backend service called `ops-console-backend`. Aadhya enabled IAP on that backend and granted access to a group, not to individuals.

```bash
gcloud services enable iap.googleapis.com

gcloud iap web enable \
  --resource-type=backend-services \
  --service=ops-console-backend

gcloud iap web add-iam-policy-binding \
  --resource-type=backend-services \
  --service=ops-console-backend \
  --member="group:support-agents@shipfast.in" \
  --role="roles/iap.httpsResourceAccessor"
```

*Granting on the backend service means the role opens only this app, not every IAP protected app in the project.*

IAP only protects traffic that goes through the load balancer. If the VMs still accept traffic from anywhere, a user could skip IAP by hitting a VM directly. So the firewall must allow the app port only from Google's load balancer and health check ranges.

```bash
gcloud compute firewall-rules create allow-lb-to-ops-console \
  --network=prod-vpc \
  --direction=INGRESS \
  --action=allow \
  --rules=tcp:8080 \
  --source-ranges=130.211.0.0/22,35.191.0.0/16 \
  --target-tags=ops-console
```

*Then remove the external IPs from the VMs and delete any older rule that allowed 0.0.0.0/0.*

The team kept everything in Terraform, so the same setup also went into code. On the backend service, the `iap` block switches IAP on.

```hcl
resource "google_compute_health_check" "ops_console" {
  name = "ops-console-hc"

  http_health_check {
    port         = 8080
    request_path = "/healthz"
  }
}

resource "google_compute_backend_service" "ops_console" {
  name                  = "ops-console-backend"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  health_checks         = [google_compute_health_check.ops_console.id]

  backend {
    group = var.ops_console_instance_group
  }

  iap {
    enabled = true
  }
}

resource "google_iap_web_backend_service_iam_member" "support_agents" {
  project             = var.project_id
  web_backend_service = google_compute_backend_service.ops_console.name
  role                = "roles/iap.httpsResourceAccessor"
  member              = "group:support-agents@shipfast.in"
}
```

*The instance group and project ID come from variables defined elsewhere in the module.*

> **Note**
> 
> The first time IAP is used in a project, Google Cloud may ask you to configure the OAuth consent screen (the Google Auth Platform branding page). For users inside your own organization this is a short one time step.

---

## 5. Trust but Verify: The Signed Header

IAP adds `x-goog-iap-jwt-assertion` to every request it lets through. Your app should verify that JWT instead of trusting a plain email header, because a plain header can be faked by anything that reaches the app without going through IAP.

```python
from google.auth.transport import requests
from google.oauth2 import id_token

EXPECTED_AUDIENCE = "/projects/482915736104/global/backendServices/7310955624158230145"


def verify_iap_jwt(iap_jwt: str) -> str:
    decoded = id_token.verify_token(
        iap_jwt,
        requests.Request(),
        audience=EXPECTED_AUDIENCE,
        certs_url="https://www.gstatic.com/iap/verify/public_key",
    )
    if decoded["iss"] != "https://cloud.google.com/iap":
        raise ValueError("token was not issued by IAP")
    return decoded["email"]

```

*The audience is the project number plus the numeric backend service ID. A token meant for another app fails this check.*

A verified token for a support agent decodes to claims like these; the values will differ for you.

```plaintext
{
  "aud": "/projects/482915736104/global/backendServices/7310955624158230145",
  "email": "neha.r@shipfast.in",
  "exp": 1764494400,
  "hd": "shipfast.in",
  "iat": 1764493800,
  "iss": "https://cloud.google.com/iap",
  "sub": "accounts.google.com:104839201746581930123"
}
```

The ops console now logged every refund with the verified email of the agent who made it. The shared account, and the question of who used it, disappeared.

---

## 6. SSH and RDP Without Public IPs

IAP TCP forwarding wraps SSH, RDP or any TCP connection inside an HTTPS tunnel to Google. The VM needs no external IP. It only has to accept the port from IAP's fixed source range, `35.235.240.0/20`.

![IAP TCP forwarding as a top to bottom chain. The engineer's laptop runs gcloud compute ssh. IAP checks that the user has the tunnel user role, highlighted in yellow. Traffic then comes from the IAP range 35.235.240.0/20. A firewall rule allows port 22 only from that range. The final black node is the VM with no public IP, where the SSH session opens.](../images/gcp-identity-aware-proxy-iap/1796027084950-87411999.png)

*The VM never faces the internet. Only IAP, after an IAM check, can reach port 22.*

```bash
gcloud compute firewall-rules create allow-ssh-from-iap \
  --network=prod-vpc \
  --direction=INGRESS \
  --action=allow \
  --rules=tcp:22 \
  --source-ranges=35.235.240.0/20 \
  --target-tags=iap-ssh

gcloud projects add-iam-policy-binding shipfast-prod \
  --member="group:sre@shipfast.in" \
  --role="roles/iap.tunnelResourceAccessor"

gcloud compute ssh dispatch-worker-3 \
  --zone=asia-south1-a \
  --tunnel-through-iap
```

*With OS Login, users also need roles/compute.osLogin (or osAdminLogin for sudo) to log in to the VM itself.*

On an Ubuntu 24.04 VM in Mumbai the session starts like a normal SSH login; your kernel version will differ.

```plaintext
Welcome to Ubuntu 24.04.1 LTS (GNU/Linux 6.8.0-1015-gcp x86_64)

 * Documentation:  https://help.ubuntu.com

Last login: Sat Nov 29 22:41:07 2026 from 35.235.244.18
aadhya_shipfast_in@dispatch-worker-3:~$
```

Notice the last login source: an address inside 35.235.240.0/20, not the engineer's home IP. The same tunnel works for other ports. To reach a private PostgreSQL proxy VM from a laptop:

```bash
gcloud compute start-iap-tunnel reports-db-proxy 5432 \
  --local-host-port=localhost:5432 \
  --zone=asia-south1-a
```

```plaintext
Testing if tunnel connection works.
Listening on port [5432].
```

---

## 7. Aadhya's Lockdown, Done Properly

1. **Groups first:** created `support-agents@` and `sre@` groups and moved all 40 agents and 9 SREs into them.
2. **Web app:** enabled IAP on `ops-console-backend` and granted the agents group the web app user role.
3. **No bypass:** removed the VMs' external IPs and allowed port 8080 only from the load balancer ranges.
4. **App change:** the console now verifies the IAP JWT and records the agent's email on every refund.
5. **SSH:** deleted the 0.0.0.0/0 rule, added the 35.235.240.0/20 rule and granted the tunnel role to SREs only.
6. **Offboarding:** removing a person from a group now cuts web and SSH access within minutes, with no password rotation.

> 💡 **What actually changed**
> 
> The network stopped being the gate. Before, being able to reach port 22 or knowing one password was enough. After, every request carries a verified Google identity and passes an IAM check, so a stolen laptop without the person's Google login and second factor is just a laptop.

The failed SSH attempts dropped from 9,000 a day to zero, because there was no longer anything to attack. The ₹6 lakh night of password rotation never had to happen again, and the planned VPN purchase was cancelled.

---

## 8. Common Myths

**✅ Pros**

- Reality: IAP checks identity and IAM on every request, so it replaces the VPN for many internal apps.
- Reality: IAP only guards the load balancer path; firewall rules must block direct access.
- Reality: apps should verify the signed JWT, not trust a plain email header.
- Reality: IAP TCP forwarding gives SSH and RDP to VMs that have no public IP at all.

**❌ Cons**

- Myth: you still need a VPN in front of IAP to be safe.
- Myth: once IAP is on, the backend VMs are safe whatever the firewall says.
- Myth: the user's email header is enough proof of identity.
- Myth: you need a bastion host with a public IP to SSH into private VMs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving 0.0.0.0/0 on the app port | Users can bypass IAP by hitting VMs directly | Allow only 130.211.0.0/22 and 35.191.0.0/16 |
| Granting the role on the whole project | One grant opens every IAP app in the project | Grant on the specific backend service |
| Granting roles to individual emails | Offboarding misses someone | Grant to Google groups |
| Forgetting the 35.235.240.0/20 rule | IAP SSH fails with a connection error | Allow port 22 from the IAP range only |
| Trusting x-goog-authenticated-user-email | A request that skips IAP can fake it | Verify x-goog-iap-jwt-assertion |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is IAP? | Identity and IAM check per request in front of apps and VMs, the zero trust model |
| How does IAP compare to a VPN? | VPN trusts the network; IAP trusts verified identity per app, no client needed for web apps |
| How do you SSH to a VM with no public IP? | IAP TCP forwarding, tunnelResourceAccessor role, firewall from 35.235.240.0/20 |
| How does the app know who the user is? | Verify the signed x-goog-iap-jwt-assertion JWT, audience and issuer |
| How can IAP be bypassed? | Direct access to backends; fix with firewall rules and JWT checks |

#### A weak answer and a strong one

> IAP is a Google login page that you put in front of an application for security.

> IAP is Google Cloud's zero trust gate. On every request it checks the user's Google identity and an IAM role such as IAP-secured Web App User, optionally with access levels like device or IP. Allowed requests reach the backend with a signed JWT header that the app verifies. For VMs I use IAP TCP forwarding, so SSH works with no public IP and a firewall rule only for 35.235.240.0/20. I also lock backend firewalls to the load balancer ranges so nobody can bypass it.

---

## 11. Try This Today

- **Make a private VM:** create an `e2-micro` VM in `us-central1` (free tier) with `--no-address` so it has no external IP.
- **Open the IAP path:** add a firewall rule for tcp:22 from `35.235.240.0/20` and make sure your account has the tunnel user role.
- **Connect:** run `gcloud compute ssh` with `--tunnel-through-iap` and look at where `last` says the login came from.
- **Break it on purpose:** delete the firewall rule, try again, read the error, then put it back. Delete the VM when you finish.

---

## 12. Key Takeaways

- IAP checks identity and IAM on every request, so access depends on who you are, not where you connect from.
- Web apps behind an Application Load Balancer, App Engine and Cloud Run use the IAP-secured Web App User role.
- Lock backend firewalls to the load balancer ranges and verify the signed JWT so IAP cannot be bypassed.
- IAP TCP forwarding gives SSH, RDP and other TCP access to VMs without public IPs, through 35.235.240.0/20.
- Grant IAP roles to Google groups on specific resources to make offboarding instant.
- Next up is **Cloud Identity**, which manages the users, groups and devices that IAP and IAM rely on.
