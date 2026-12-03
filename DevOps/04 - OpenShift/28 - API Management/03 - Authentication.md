# Authentication

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-authentication-2

Vanya was a DevOps engineer at a logistics company in Ahmedabad that delivered parcels for about 300 online sellers. Sellers called a shipment tracking API on OpenShift to show delivery status on their own websites. To keep things simple at launch, every seller got the same API key. It sat in 300 codebases, in shared Postman collections and in a few support chat threads.

One Monday the team noticed traffic from IPs no seller used. A seller's intern had pushed a demo project to a public GitHub repository with the key inside it. Over two days someone had pulled about 9 lakh shipment records, with customer names, phone numbers and addresses. Vanya could not simply revoke the key, because that would break all 300 sellers at once. Rotating it took 11 days of emails and calls while the leak stayed open. The problem was never that the API had no authentication. The problem was that it could not tell its callers apart.

![Map of this topic. A black header node, API Authentication, points to a dashed box with six parts in two rows. What it proves, who is calling, in yellow. Gateway checks, AuthPolicy and 401, in yellow. Ways to prove it, keys, tokens and certificates. Per client API keys, revoke one, not all. How tokens work, Keycloak, JWT and JWKS. Interview questions, what they really ask, in grey.](../images/openshift-authentication-2/1796031881289-337776268.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What API Authentication Is

> 💡 **In one line**
> 
> API authentication is how an API checks who is calling, by verifying a credential such as an API key, a signed token or a client certificate on every request, and answering HTTP 401 Unauthorized when the credential is missing or invalid.

This is different from logging in to the OpenShift cluster with `oc login`, which an earlier topic covered. Here the callers are apps, partners and users of *your* API running on OpenShift. The question is the same, though: **who is this?**

A good answer has three properties. Every caller has its **own** credential. The credential can be **revoked** without touching anyone else. And it **expires or rotates** on a schedule, so a leak has a limited life. Vanya's shared key failed all three.

---

## 2. Ways an API Client Proves Who It Is

| Method | What the client sends | Good for | Watch out for |
|---|---|---|---|
| API key | A long random string, for example in the Authorization header | Server to server partners, simple integrations | Keys rarely expire; leaks last until someone revokes them |
| OAuth 2.0 client credentials | A short lived JWT fetched with a client id and secret | Partner servers and internal services | Clients must cache tokens and refresh before expiry |
| OpenID Connect user login | A user's access token from an authorization code flow with PKCE | Mobile apps and web frontends | Never use client secrets inside a mobile app |
| Mutual TLS | A client certificate during the TLS handshake | High trust partners, banks, service mesh traffic | Certificate issuing and rotation need tooling |
| Service account token | A Kubernetes projected token for a pod | Workloads calling the Kubernetes API or each other | Only makes sense inside the cluster |

Most real APIs support two or three of these at once. Vanya's final design used per seller API keys for small sellers, client credentials tokens for the 40 largest sellers with proper engineering teams, and user tokens for the company's own app.

---

## 3. How Token Authentication Works

With tokens, the gateway never stores passwords. An identity provider issues signed tokens, and the gateway only checks the signature. On OpenShift that provider is usually the **Red Hat build of Keycloak**, installed from OperatorHub.

![Token flow in two rows. Top row: a seller server with a client id and secret calls the Keycloak token endpoint, in yellow, and receives a signed JWT valid for 5 minutes. The JWT is sent in an Authorization Bearer header to the bottom row: the gateway, where Authorino checks the signature, in yellow, and then the tracking-api, in black, receives the forwarded request.](../images/openshift-authentication-2/1796031883473-54211799.png)

*Keycloak issues the token once. The gateway verifies it on every request using Keycloak's public keys.*

A large seller's server gets a token like this. The output below is what a Keycloak realm returns with its default 5 minute access token lifespan; your values will differ.

```bash
curl -s -X POST https://sso.dakroute.in/realms/dakroute/protocol/openid-connect/token \
  -d grant_type=client_credentials \
  -d client_id=seller-m2087 \
  -d "client_secret=$CLIENT_SECRET" | jq '{token_type, expires_in, scope}'
```

*The client credentials grant: no user is involved, the client authenticates as itself.*

```plaintext
{
  "token_type": "Bearer",
  "expires_in": 300,
  "scope": "profile email"
}
```

- **issuer:** the realm URL, which ends up in the token's `iss` claim and must match what the gateway expects.
- **JWKS:** Keycloak publishes its public signing keys at `/realms/dakroute/protocol/openid-connect/certs`. Gateways fetch them to verify signatures.
- **expiry:** the `exp` claim. After 300 seconds the token is useless, so a leaked token has a short life.

---

## 4. Checking Credentials at the Gateway

The tracking API sat behind a Gateway API `HTTPRoute` called `tracking-route`. With Red Hat Connectivity Link installed, Vanya attached an AuthPolicy that accepts either a seller API key or a Keycloak token.

```yaml
apiVersion: kuadrant.io/v1
kind: AuthPolicy
metadata:
  name: tracking-auth
  namespace: tracking
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: tracking-route
  rules:
    authentication:
      seller-api-key:
        apiKey:
          selector:
            matchLabels:
              app: seller-api
        credentials:
          authorizationHeader:
            prefix: APIKEY
      keycloak-tokens:
        jwt:
          issuerUrl: https://sso.dakroute.in/realms/dakroute
```

*Two identity sources. A request passes if either one succeeds.*

- **apiKey:** matches the sent key against Secrets carrying the label `app: seller-api`.
- **credentials:** where to look for the key; here the header `Authorization: APIKEY <key>`.
- **jwt.issuerUrl:** Authorino reads the realm's discovery document, fetches the JWKS and checks signature, expiry and issuer.

A request with no credential at all now stops at the gateway:

```bash
curl -s -i https://api.dakroute.in/v1/shipments/DR77120456 | head -5
```

```plaintext
HTTP/1.1 401 Unauthorized
www-authenticate: APIKEY realm="seller-api-key"
www-authenticate: Bearer realm="keycloak-tokens"
x-ext-auth-reason: {"keycloak-tokens":"credential not found","seller-api-key":"credential not found"}
content-length: 0
```

![Decision flow at the gateway. A request arrives at the gateway, in black. Is a credential found, APIKEY or Bearer? If no, 401 Unauthorized with credential not found, in grey. If yes, verify it, in yellow: a key match, or the signature, expiry and issuer for a token. If verification fails, 401 Unauthorized with the reason in a header, in grey. If it passes, the request is forwarded with the caller identity, in black.](../images/openshift-authentication-2/1796031884717-866488876.png)

*Every request goes through the same two checks: is there a credential, and is it genuine.*

---

## 5. One API Key per Seller

Authorino stores API keys as ordinary Kubernetes Secrets. Each seller gets their own, created in `kuadrant-system`, the namespace Kuadrant runs in by default. A label links it to the AuthPolicy and an annotation records which seller it belongs to.

```bash
oc create secret generic seller-m1042 -n kuadrant-system \
  --from-literal=api_key="$(openssl rand -hex 24)"
oc label secret seller-m1042 -n kuadrant-system \
  authorino.kuadrant.io/managed-by=authorino app=seller-api
oc annotate secret seller-m1042 -n kuadrant-system \
  secret.kuadrant.io/user-id=m1042
```

*A random 48 character key, the label Authorino watches, and the seller id for logs and limits.*

```plaintext
secret/seller-m1042 created
secret/seller-m1042 labeled
secret/seller-m1042 annotated
```

Revoking a leaked key is now one command, and only that seller is affected:

```bash
oc delete secret seller-m1042 -n kuadrant-system
```

```plaintext
secret "seller-m1042" deleted
```

> **Note**
> 
> Send keys and tokens only in headers over HTTPS. A key in a query string like ?key=abc ends up in access logs, browser history and proxy logs.

---

## 6. Token Checks Inside the Service Mesh

Some internal callers reach `tracking-api` directly through OpenShift Service Mesh, not through the gateway. For those, Istio's `RequestAuthentication` validates JWTs at the workload's proxy.

```yaml
apiVersion: security.istio.io/v1
kind: RequestAuthentication
metadata:
  name: tracking-jwt
  namespace: tracking
spec:
  selector:
    matchLabels:
      app: tracking-api
  jwtRules:
    - issuer: https://sso.dakroute.in/realms/dakroute
      jwksUri: https://sso.dakroute.in/realms/dakroute/protocol/openid-connect/certs
---
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: tracking-require-jwt
  namespace: tracking
spec:
  selector:
    matchLabels:
      app: tracking-api
  action: ALLOW
  rules:
    - from:
        - source:
            requestPrincipals: ["*"]
```

*The second resource is what makes a token mandatory.*

This pair catches many teams out. `RequestAuthentication` on its own rejects requests with an *invalid* token, but lets requests with *no* token straight through. The `AuthorizationPolicy` requiring `requestPrincipals` is what turns a missing token into a 403.

---

## 7. Vanya's Fix, Step by Step

1. **Contain:** block the scraper IPs at the edge and add a temporary second key for sellers who could switch the same day.
2. **Issue per seller keys:** a script created 260 Secrets like the one above and emailed each seller their own key through the seller portal.
3. **Move big sellers to tokens:** 40 sellers got Keycloak clients with the client credentials grant and 5 minute tokens.
4. **Attach the AuthPolicy:** accept seller keys or Keycloak tokens on `tracking-route`, and nothing else.
5. **Retire the shared key:** after a 21 day overlap, the old key stopped working, with only 3 sellers needing a reminder call.
6. **Scan for leaks:** turn on secret scanning in the company's GitHub organisation and ask sellers to do the same.

Four months later another seller leaked a key in a public repository. GitHub's alert reached Vanya within an hour, one `oc delete secret` revoked it, a new key went out in ten minutes, and the other 299 sellers never noticed. The logs showed 112 requests with the leaked key, all from before the revoke.

> 💡 **What changed**
> 
> The API still checked a credential on every call, just as before. The difference was that every caller now had its own credential, so one leak could be cut off in a minute instead of eleven days.

---

## 8. Common Myths

**✅ Pros**

- Reality: a single shared key cannot tell callers apart, so it cannot be revoked safely.
- Reality: hiding an endpoint URL is not authentication; scanners find it within days.
- Reality: JWTs are signed, not encrypted; anyone holding one can read its claims.
- Reality: authentication only proves identity; what the caller may do is a separate check.

**❌ Cons**

- Myth: one API key for all partners is fine if it is long enough.
- Myth: nobody will find our API if we do not publish the URL.
- Myth: a JWT hides its contents, so sensitive data is safe inside it.
- Myth: once a caller is authenticated, it may call anything.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharing one key across many clients | One leak forces everyone to rotate | One key or client per caller |
| Putting a client secret in a mobile app | Anyone can extract it from the app package | Use the authorization code flow with PKCE |
| Sending keys in the query string | Keys land in logs and browser history | Use the Authorization header over HTTPS |
| Only adding RequestAuthentication | Requests with no token still pass | Pair it with an AuthorizationPolicy requiring requestPrincipals |
| Very long token lifetimes | A stolen token works for days | Keep access tokens short and refresh them |

---

## 10. Interview Questions on This Topic

These come up in DevOps, platform and backend interviews whenever APIs or gateways are discussed.

| Question | What a strong answer includes |
|---|---|
| API key vs OAuth token? | Static key vs short lived signed token; revocation and expiry; when each fits |
| How does a gateway verify a JWT? | Signature with the issuer's JWKS public keys, then exp, iss and audience |
| What does 401 mean? | Missing or invalid credential; the WWW-Authenticate header says what is expected |
| Which flow for a mobile app? | Authorization code with PKCE, no client secret in the app |
| How do you handle a leaked API key? | Revoke that one key, issue a new one, check logs for use, add secret scanning |

#### A weak answer and a strong one

> Authentication is when we give the client an API key and check it in the code.

> Authentication proves who the caller is. For server partners I prefer OAuth client credentials tokens from Keycloak with 5 minute expiry, and for simple integrations one API key per client. On OpenShift I check both at the gateway with a Connectivity Link AuthPolicy, which verifies signatures through the realm's JWKS. After a shared key leaked at my last company, we moved to per seller keys, and the next leak was revoked in a minute without affecting anyone else.

The strong answer compares methods, says where the check runs, and shows what the design changed when something went wrong.

---

## 11. Try This Today

Get a real client credentials token on your laptop in about 30 minutes, for free.

- **Run Keycloak:** `podman run -p 8080:8080 -e KC_BOOTSTRAP_ADMIN_USERNAME=admin -e KC_BOOTSTRAP_ADMIN_PASSWORD=admin quay.io/keycloak/keycloak:26.0 start-dev`, or use docker.
- **Create a client:** make a realm called `lab`, add a client with client authentication on and service account roles enabled, and copy its secret from the Credentials tab.
- **Get a token:** run the curl command from section 3 against `http://localhost:8080/realms/lab/protocol/openid-connect/token`.
- **Look inside:** paste the token into a local JWT decoder or use jq, and find `iss`, `exp` and `azp`.
- **Break it:** wait 5 minutes and note how a gateway would now reject the same token.

---

## 12. Key Takeaways

- API authentication proves who is calling and answers 401 when the credential is missing or invalid.
- Give every caller its own credential so a leak can be revoked without breaking others.
- Keycloak issues short lived signed tokens; gateways verify them with the realm's JWKS public keys.
- A Connectivity Link AuthPolicy can accept API keys and JWTs together at the gateway.
- In the mesh, RequestAuthentication needs an AuthorizationPolicy with requestPrincipals to make tokens mandatory.
- Next up is **Authorization**, which decides what an authenticated caller is actually allowed to do.
