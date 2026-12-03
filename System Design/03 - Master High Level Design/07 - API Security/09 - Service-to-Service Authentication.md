# Service-to-Service Authentication

*Master High Level Design › API Security*

Source: https://algorithmxlr8.io/hld/service-to-service-authentication

A neobank in Bhopal runs about forty microservices. The payment service moves real money. The order service and the loan service and the bill payment service all call it. For years these calls ran inside the private network with no authentication at all. The thinking was simple. Only our own services can reach this network so every caller must be trusted.

Then a small reporting service was deployed with an old library that had a known flaw. An attacker took control of it through a public dashboard. From inside the network they called the payment service directly. Nothing asked who the caller was. They created refunds to their own account worth about ₹7 lakh before an alert on unusual refunds fired at night.

The team made every service prove who it is on every call. Every service now has its own identity in the form of a short lived certificate. Calls use **mutual TLS** so both sides prove who they are. The payment service checks a policy that lists which callers may create charges and refunds. A captured reporting service can no longer touch money because its identity is not on the list.

![The order service calls the payment service using mutual TLS with a certificate for order and the policy allows order to charge so a charge is created while the reporting service calls with a certificate for reporting and the policy denies reporting to charge so the call is refused with 403](../images/service-to-service-authentication/overview.png)

*Each caller proves its identity and a policy decides what it may do*

This topic explains **service to service authentication**. You will learn why the network is not a security boundary and what a workload identity is. You will also learn how mutual TLS and signed tokens work between services. Finally you will see how a service mesh and SPIFFE automate all of this and how to add authorization on top.

---

## 1. Why the Network Is Not Enough

Many systems trust any call that comes from inside the private network. This is called **perimeter security**. It fails in predictable ways.

| Weakness | Example |
|---|---|
| One weak service exposes all | A hacked reporting tool calls payments |
| Insiders and mistakes | A test script pointed at production deletes data |
| Shared networks | Many teams and vendors share the same cloud network |
| No audit trail | Logs show an IP address but not which service called |

Modern security assumes an attacker may already be inside. Every call must carry proof of who is calling. The **Zero Trust Architecture** topic explains this mindset.

> 💡 **Think of an Office Building With ID Cards**
> 
> In an old office anyone who got past the main gate could walk into the accounts room. One open window at the back and a stranger reached the cash box.
> 
> A better office gives every employee an ID card. The accounts room door checks the card and only lets accounts staff in. Even someone already inside the building cannot open that door without the right card.
> 
> **Workload identity gives every service an ID card and lets each sensitive service decide which cards it accepts.**

---

## 2. Workload Identity

A **workload identity** is a name for a running service that can be proved cryptographically. It belongs to the service and not to a person.

| Approach | Example Identity |
|---|---|
| SPIFFE ID | spiffe://bank.internal/ns/prod/sa/order |
| Kubernetes service account | Service account order in namespace prod |
| Cloud IAM role | An AWS role attached to the order service tasks |
| Certificate subject | A certificate whose name is order.prod.internal |

Good identities are issued automatically when a service starts and expire quickly. Nobody copies them by hand. That is what separates them from shared passwords or long lived API keys.

---

## 3. Mutual TLS

Normal TLS proves the server to the client. **Mutual TLS** also proves the client to the server.

![The order service says hello and shows its certificate signed by the internal CA and the payment service shows its own certificate signed by the same CA and each side checks the other certificate and its name before the order service sends an encrypted request to create a charge and receives an encrypted response](../images/service-to-service-authentication/mtls.png)

*Both sides show certificates from a trusted internal authority*

1. An internal certificate authority issues each service a certificate with its identity.
2. When the order service connects it presents its certificate and checks the payment service certificate.
3. The payment service checks the order service certificate the same way.
4. Both confirm the certificates come from the trusted authority and name the expected service.
5. All traffic on the connection is then encrypted.

Mutual TLS gives three things at once. Both sides are authenticated and traffic is encrypted and the identity is available to the application for authorization. The **Encryption at Rest and in Transit** topic covers TLS itself.

### 3.1 What the Receiver Checks

- The certificate chains up to the internal certificate authority.
- The certificate has not expired and has not been revoked.
- The identity inside it such as a SPIFFE ID names a known service.
- That identity is on the allow list for the endpoint being called.

Skipping the last two checks is a common mistake. A valid certificate only proves the caller belongs to your system and not that it may call this endpoint.

### 3.2 Short Lived Certificates

Certificates that live for a year are hard to revoke when stolen. Modern systems issue certificates that live for hours and rotate them automatically. A stolen certificate becomes useless before an attacker can do much with it. Doing this by hand is impossible so it needs automation.

---

## 4. Signed Tokens Between Services

Some systems cannot use mutual TLS everywhere. For example calls may pass through proxies that end TLS. Signed tokens are the common alternative.

![The order service sends client credentials to the token service and receives a short JWT with audience payment then sends its request with the token to the payment service which verifies the signature and audience and expiry using the token service public keys](../images/service-to-service-authentication/token.png)

*A short token names the caller and the intended receiver*

- **OAuth client credentials:** the calling service gets an access token from a token service using its own credentials.
- **Audience:** the token names the payment service so it cannot be replayed against another service.
- **Short expiry:** five to fifteen minutes.
- **Local verification:** the receiver checks the signature with cached public keys and needs no network call.
- **Cloud native tokens:** Kubernetes projected service account tokens and cloud IAM tokens work the same way.

### 4.1 Carrying the End User

Often a service acts for a customer. The original user token should not be passed along unchanged to every service because it may carry broad permissions. OAuth token exchange from RFC 8693 lets a service swap it for a narrower token meant only for the next service. The next service then knows both the calling service and the customer.

The **JWT** and **OAuth / OAuth2** topics explain the token format and the client credentials grant.

---

## 5. Comparing the Options

Each method fits different situations.

| Method | Strengths | Weaknesses |
|---|---|---|
| Shared secret or API key | Simple to start | Hard to rotate and easy to leak |
| Mutual TLS | Strong identity and encryption together | Needs certificate automation |
| Signed tokens | Works through proxies and carries claims | Needs a token service and key rotation |
| Cloud IAM signing | No secrets to manage inside one cloud | Tied to one provider |

Many teams use mutual TLS for every hop and a signed token to carry the original user's identity. The token answers on whose behalf and the certificate answers which service is calling. The **API Keys** topic explains why static keys are a weak choice inside a system.

---

## 6. Service Mesh and SPIFFE

Running certificates for forty services by hand is a full time job. Tools take this over.

| Tool | What It Does |
|---|---|
| SPIFFE | A standard for workload identity names and identity documents |
| SPIRE | Issues and rotates SPIFFE identities for each workload |
| Istio and Linkerd | Sidecar proxies that do mutual TLS for every call automatically |
| Cloud service meshes | Managed versions offered by cloud providers |
| cert-manager | Issues and renews certificates inside Kubernetes |

SPIFFE calls its identity documents SVIDs. They come either as X.509 certificates for mutual TLS or as JWTs for token based calls. One identity can therefore serve both styles.

With a mesh the application code often does not change. The sidecar proxy beside each service handles the handshake and passes the verified caller identity to the app in a header. Linkerd turns on mutual TLS by default for meshed traffic. The **Service Mesh** and **Sidecar Pattern** topics explain the proxy model.

---

## 7. Authorization After Authentication

Knowing who is calling is only half the job. The receiving service must also decide whether that caller may do this action.

- **Allow lists per endpoint:** only order and bills may call create charge.
- **Least privilege:** reporting may read summaries but never create refunds.
- **Policy engines:** tools such as Open Policy Agent keep these rules outside the code.
- **Mesh policies:** Istio authorization policies allow or deny by caller identity.
- **User context:** pass the end user identity so the service can check both.

The **Principle of Least Privilege** topic and the **Authentication vs Authorization** topic cover these ideas in more depth.

---

## 8. Rolling It Out

Switching a live system to authenticated calls needs care.

1. Give every service an identity first without enforcing anything.
2. Turn on mutual TLS in permissive mode so both plain and encrypted calls work.
3. Log every caller identity and build a map of who calls whom.
4. Write allow lists from that map.
5. Switch to strict mode one service at a time starting with the most sensitive.

This order avoids outages. Strict mode on day one breaks every caller that has not been upgraded yet.

After rollout keep watching. Alert on a sudden rise in refused calls because it may mean an attack or a broken deploy. Alert when certificate rotation fails because expired certificates stop all traffic between two services at once.

---

## 9. A Worked Example

Here is the Bhopal neobank after the change.

> 💡 **Dry Run**
> 
> - **Services:** about 40 in Kubernetes across 3 namespaces.
> - **Before:** no service authentication. One hacked service created refunds worth about ₹7 lakh.
> - **Identity:** SPIFFE IDs issued by SPIRE with certificates that live for 1 hour and rotate automatically.
> - **Transport:** mutual TLS through Istio sidecars in strict mode for the payment and ledger services first.
> - **Rollout:** four weeks in permissive mode built a call map of 112 service pairs.
> - **Policy:** only order and loans and bills may call create charge. Only the refunds service may create refunds.
> - **User context:** a signed token with the customer id travels with each call.
> - **Cost:** the mTLS handshake is reused across requests so added latency is under 1 ms per call.
> - **Result:** a later test that ran attack scripts from the reporting service was refused with 403 on every payment endpoint.

| Measure | Trusted Network | Authenticated Services |
|---|---|---|
| Proof of caller | IP address only | Certificate per service |
| Traffic inside the network | Plain text | Encrypted |
| Reporting calling refunds | Allowed | Refused |
| Audit logs | IP addresses | Service names |

---

## 10. Real World Examples

Large companies built these ideas years ago.

| Example | Practice |
|---|---|
| Google BeyondProd | Mutual authentication and authorization between all production services |
| Netflix | Built internal tooling to issue identities to services |
| Uber | Uses SPIFFE and SPIRE for workload identity |
| Kubernetes users with Istio or Linkerd | Mutual TLS between pods with little code change |
| AWS | Signs service requests with IAM credentials using Signature Version 4 |

---

## 11. Common Mistakes

These mistakes leave internal calls open.

- **Trusting the private network:** one captured service reaches everything.
- **Shared secrets across services:** one leak exposes every caller.
- **Long lived certificates:** stolen ones stay useful for months.
- **Authentication without authorization:** every known service can call every endpoint.
- **Strict mode on day one:** unupgraded callers break in production.
- **Tokens without audience:** a token for one service works on all of them.
- **Dropping user context:** services cannot check whose data is being touched.

---

## 12. Questions Interviewers Ask

These questions come up in microservices security discussions.

- **Why authenticate internal calls?** An attacker inside the network should not reach sensitive services.
- **What is a workload identity?** A provable name for a running service such as a SPIFFE ID.
- **What is mutual TLS?** TLS where both client and server present certificates.
- **Why short lived certificates?** Stolen ones expire before they cause much harm.
- **When use tokens instead of mTLS?** When proxies end TLS or claims must travel with the call.
- **What does a service mesh add?** Automatic certificates and mTLS and identity based policies.
- **Is authentication enough?** No. Each service must also authorize callers per action.
- **How do you roll it out safely?** Permissive mode first then a call map then strict mode service by service.

> **Golden Rule**
> 
> Give every service its own short lived identity and make every call prove it. Then let sensitive services accept only the callers that truly need them.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | Trusted networks let one breach reach all |
| Identity | Provable name per service |
| SPIFFE | Standard workload identity |
| Mutual TLS | Both sides show certificates |
| Certificates | Short lived and rotated automatically |
| Tokens | Client credentials with audience and short expiry |
| Mesh | Sidecars do mTLS without code changes |
| Authorization | Allow lists per caller and action |
| User context | Signed token alongside service identity |
| Rollout | Permissive then map then strict |
| Avoid | Shared secrets and long lived certs |
| Audit | Logs show service names |
