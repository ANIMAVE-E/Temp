# API Authentication

*AI Engineer › Security › API Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/api-authentication

Throttling in the previous lesson controlled how fast clients can call an API. This lesson covers API Authentication. It is how an API knows which program or service is calling. Authentication in Module 1 focused on people logging in. Here the caller is code such as a partner's server or your own worker or an AI agent.

![A program or service calling an API without any human ever typing a password API authentication verifying that caller's identity through an approach suited to programmatic access only genuinely authorized programs and services can successfully call the API](../images/api-authentication/1785976808815-773285291.png)

*This is exactly what API authentication provides: verifying the identity of a program or service suited specifically to programmatic access without a human typing a password.*

---

## 1. Introduction

### 1.1 What is it?

API Authentication verifies the identity of a program calling an API. The caller proves who it is with a credential sent on every request. Common credentials are API keys and OAuth access tokens from the client credentials flow and signed requests and client certificates in mutual TLS. The server checks the credential before any business logic runs.

### 1.2 Why does it exist?

A program cannot type a password or tap a phone for a one time code. It needs a credential it can store and send automatically. That credential is as powerful as a password so the API must issue it safely and store it safely and let it be revoked and rotated.

### 1.3 Why should you learn it?

As an AI engineer you sit on both sides. You call LLM and vector database APIs with keys. You also expose your own APIs to frontends and partners and agents. Weak API authentication is a top cause of API breaches and broken authentication appears as API2 in the OWASP API Security Top 10.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A delivery service driver carries an ID badge proving their identity to a building's security desk a different more suitable verification than the resident key fob used by a human tenant. API authentication gives a program that same badge-like suited verification method.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team let every partner use one shared API key. When data was scraped through the API they could not tell which partner's integration was responsible and rotating the key broke everyone at once. Moving to one key per client with a stored hash and a visible prefix made each caller traceable and each key revocable on its own.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Authentication in Module 1 verifies people through login flows and sessions. API Authentication is needed because machine callers have no browser and no human to complete a login. They need long lived or automatically refreshed credentials designed for code.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| API key | A long random secret string that identifies a client. Sent in a header such as X-API-Key or Authorization: Bearer |
| Client credentials flow | An OAuth 2.0 flow where a service swaps its client ID and secret for a short lived access token |
| Request signing | The client signs each request with HMAC using a shared secret so the server can detect tampering and replay |
| mTLS | Mutual TLS where the client proves its identity with its own certificate during the TLS handshake |
| Key prefix | A readable start such as sk_live_ that tells humans and secret scanners what kind of key it is |

### 3.2 Fundamental principles

Authentication in Module 1 verifies a human user's identity. API Authentication verifies a program's identity. Both answer the question who is calling. Deciding what that caller may do is authorization and comes in the next lesson.

![Authentication covered earlier in Module 1 verifying a human user's identity compared with API Authentication verifying a program or service's identity for programmatic access](../images/api-authentication/1785976810867-92025057.png)

*This comparison shows exactly how API authentication adapts the core identity verification concept for machine callers.*

### 3.3 Important components

- A credential type: API key or OAuth access token or signed request or client certificate.
- Safe issuing with enough randomness and showing the secret only once.
- Safe storage on the server as a hash and never in plain text.
- Revocation and rotation so a leaked credential can be killed quickly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client sends a request with a credential in a header. Never in the URL because URLs end up in logs and browser history.
> - The server looks up the credential such as by hashing the key and finding the hash.
> - It checks that the credential is known and not revoked or expired. For tokens it checks signature and audience and expiry.
> - Valid requests continue with the caller's identity attached. Invalid ones get 401 Unauthorized before any business logic runs.

### 4.2 Internal processing

API keys are high entropy random strings so a fast hash such as SHA-256 is enough for storage. Slow password hashes like bcrypt are needed for human passwords because people choose guessable ones. The server never needs the raw key again. It hashes what arrives and looks up the hash.

![A program or service sends a request to call an API the request including a credential like an API key or client certificate checking if the server verifies that credential as genuinely valid and authorized the API call proceeding trusting the verified programmatic caller if yes the API call getting rejected as unauthenticated if no](../images/api-authentication/1785976812436-785786522.png)

*This flow is exactly the practical process behind verifying a program or service's identity before allowing an API call.*

### 4.3 Data flow

Static API keys are simple but they live a long time and are sent on every call. Short lived tokens from the OAuth client credentials flow expire within minutes or hours so a leaked token is less useful. Request signing goes further. The secret never travels over the network and a captured request cannot be replayed or changed.

![Why API authentication matters distinctly from human user authentication including a program not being able to type a password or click through a login form the way a human can giving every automated programmatic caller its own verifiable identity and building on Authentication covered earlier in Module 1 adapted specifically for machine callers](../images/api-authentication/1785976814060-406922902.png)

*Recognizing these benefits together is exactly why API authentication needed its own adapted approach distinct from human login flows.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client is registered and gets a credential once. Every call carries that credential and the gateway or a shared dependency verifies it. Verified calls reach the app with the caller's identity attached. Missing or invalid credentials get 401 and never touch application logic.

![An external program registering to receive a unique API credential upfront every subsequent call including that credential for the server to verify verified credentials granting the program access as an authenticated caller invalid or missing credentials getting rejected automatically before reaching application logic](../images/api-authentication/1785976815814-20449476.png)

*This end-to-end view is exactly how API authentication verifies a program's identity consistently across every call.*

### 5.2 Component interaction

- The next lesson covers API Authorization which decides what an authenticated caller is allowed to do.
- It builds on Authentication and API Keys and OAuth and JWT from Module 1.
- Rate Limiting and Throttling earlier in this module use the authenticated identity to apply limits per client.

### 5.3 Scalability considerations

Hashed key lookups and local JWT signature checks are fast and need no extra network call. Token introspection or a database lookup per request adds latency so cache results briefly.

### 5.4 Where it fits in production

API authentication runs at the very front of the request pipeline. Often in an API gateway or a shared dependency so every route is covered and no endpoint forgets the check.

---

## 6. Examples

### 6.1 Beginner example

Issuing and checking API keys safely. The key has a readable prefix and 32 random bytes. Only its SHA-256 hash is stored.

```python
import hashlib
import secrets

KEY_STORE = {}


def issue_key(client_name):
    key = "axl_live_" + secrets.token_urlsafe(32)
    digest = hashlib.sha256(key.encode()).hexdigest()
    KEY_STORE[digest] = {"client": client_name, "prefix": key[:13]}
    return key


def authenticate(presented_key):
    digest = hashlib.sha256(presented_key.encode()).hexdigest()
    return KEY_STORE.get(digest)


key = issue_key("partner-order-sync")
print("key shown once to the client, length:", len(key))
print("stored:", [(f"sha256 {len(d)} hex chars", v["client"]) for d, v in KEY_STORE.items()])
print("valid key ->", authenticate(key)["client"])
print("wrong key ->", authenticate("axl_live_guess"))
print("raw key stored anywhere:", any(key in str(v) for v in KEY_STORE.values()) or key in KEY_STORE)
```

```text
key shown once to the client, length: 52
stored: [('sha256 64 hex chars', 'partner-order-sync')]
valid key -> partner-order-sync
wrong key -> None
raw key stored anywhere: False
```

secrets.token_urlsafe(32) gives 256 bits of randomness so guessing is hopeless. The client sees the full key once at creation. The server keeps only the hash and the client name. A database leak therefore does not give the attacker working keys. The axl_live_ prefix helps people and secret scanners recognise the key if it is ever pasted somewhere public.

### 6.2 Intermediate example

Signed requests with HMAC. The client signs the method and path and a timestamp and a nonce and a hash of the body. The server rebuilds the signature and rejects old or replayed or changed requests. Webhook signatures from payment providers work this way.

```python
import hashlib
import hmac
import time

SECRETS = {"client-42": b"shared-secret-from-key-vault"}
MAX_SKEW = 300
seen_nonces = set()


def sign(secret, method, path, body, timestamp, nonce):
    message = "\n".join([method, path, str(timestamp), nonce, hashlib.sha256(body).hexdigest()])
    return hmac.new(secret, message.encode(), hashlib.sha256).hexdigest()


def verify(client_id, method, path, body, timestamp, nonce, signature, now):
    secret = SECRETS.get(client_id)
    if secret is None:
        return "401 unknown client"
    if abs(now - timestamp) > MAX_SKEW:
        return "401 request too old"
    if nonce in seen_nonces:
        return "401 replayed request"
    expected = sign(secret, method, path, body, timestamp, nonce)
    if not hmac.compare_digest(expected, signature):
        return "401 bad signature"
    seen_nonces.add(nonce)
    return "200 ok"


now = int(time.time())
body = b'{"amount": 49900}'
sig = sign(SECRETS["client-42"], "POST", "/v1/payouts", body, now, "n-001")

print("genuine:", verify("client-42", "POST", "/v1/payouts", body, now, "n-001", sig, now))
print("replay:", verify("client-42", "POST", "/v1/payouts", body, now, "n-001", sig, now))
print("tampered body:", verify("client-42", "POST", "/v1/payouts", b'{"amount": 99900}', now, "n-002", sig, now))
print("old capture:", verify("client-42", "POST", "/v1/payouts", body, now - 3600, "n-003", sig, now))
```

```text
genuine: 200 ok
replay: 401 replayed request
tampered body: 401 bad signature
old capture: 401 request too old
```

The secret itself never travels with the request. Changing the amount breaks the signature. A copy of a genuine request is rejected the second time because its nonce was seen. A request captured an hour ago fails the five minute window. hmac.compare_digest compares in constant time so timing does not leak how many characters matched. In production keep seen nonces in Redis with an expiry equal to the time window.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company exposes an internal embedding API to several worker services and one external partner. Each caller gets its own key with a clear prefix and only the hash is stored. Partner keys can be revoked from an admin page. Internal workers move to short lived OAuth client credentials tokens so no long lived key sits in their environment. Logs record which client made each call.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation adds API key authentication to a FastAPI endpoint. It uses APIKeyHeader so the key is read only from a header. It stores key hashes and returns 401 with a WWW-Authenticate header for missing or invalid or revoked keys.

```python
import hashlib
import secrets
from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.security import APIKeyHeader
from fastapi.testclient import TestClient

api_key_header = APIKeyHeader(name="X-API-Key", auto_error=False)
KEYS: dict[str, dict] = {}


def issue_key(client: str, scopes: list[str]) -> str:
    key = "axl_live_" + secrets.token_urlsafe(32)
    KEYS[hashlib.sha256(key.encode()).hexdigest()] = {"client": client, "scopes": scopes, "revoked": False}
    return key


def current_client(api_key: Annotated[str | None, Depends(api_key_header)]) -> dict:
    record = KEYS.get(hashlib.sha256(api_key.encode()).hexdigest()) if api_key else None
    if record is None or record["revoked"]:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="missing or invalid API key",
            headers={"WWW-Authenticate": "ApiKey"},
        )
    return record


app = FastAPI()


@app.post("/v1/embeddings")
def embeddings(client: Annotated[dict, Depends(current_client)]):
    return {"client": client["client"], "vectors": 1}


key = issue_key("ingest-worker", ["embeddings:write"])
http = TestClient(app)

for label, headers in [
    ("no key", {}),
    ("wrong key", {"X-API-Key": "axl_live_nope"}),
    ("valid key", {"X-API-Key": key}),
    ("key in query string", None),
]:
    if headers is None:
        r = http.post(f"/v1/embeddings?api_key={key}")
    else:
        r = http.post("/v1/embeddings", headers=headers)
    print(f"{label:20} {r.status_code} {r.json()}")

next(iter(KEYS.values()))["revoked"] = True
r = http.post("/v1/embeddings", headers={"X-API-Key": key})
print(f"{'after revoke':20} {r.status_code} {r.json()}")
```

```text
no key               401 {'detail': 'missing or invalid API key'}
wrong key            401 {'detail': 'missing or invalid API key'}
valid key            200 {'client': 'ingest-worker', 'vectors': 1}
key in query string  401 {'detail': 'missing or invalid API key'}
after revoke         401 {'detail': 'missing or invalid API key'}
```

### 7.2 Code explanation

- APIKeyHeader reads the X-API-Key header and with auto_error=False lets current_client return a clear 401 message itself.
- current_client hashes the incoming key and looks up the hash so the raw key is never stored.
- A key in the query string is ignored. URLs land in access logs and proxies so keys must travel in headers.
- Revoking sets a flag and the very next request fails. Real systems store this in the database so all instances see it.
- Adding Depends(current_client) to a route is all it takes. Put it on a router or the whole app so no route is missed.

### 7.3 Best coding practices

- Issue one credential per client and never share a key between services.
- Generate keys with the secrets module and store only a hash.
- Send credentials in headers over HTTPS only.
- Support revocation and rotation. Allow two active keys per client during rotation so nothing breaks.
- Prefer short lived tokens or workload identity over long lived keys where possible.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- fastapi.security provides APIKeyHeader and HTTPBearer and OAuth2 helpers that also appear in the OpenAPI docs.
- PyJWT and Authlib verify JWT access tokens and implement OAuth 2.0 client flows.
- hmac and hashlib and secrets in the standard library cover key generation and hashing and request signing.

### 8.2 Frameworks

API gateways such as AWS API Gateway and Kong and Apigee check API keys and JWTs before traffic reaches your service. Identity providers such as Auth0 and Okta and Keycloak and Amazon Cognito issue client credentials tokens.

### 8.3 Tools

Secret scanners such as GitHub secret scanning and gitleaks catch keys committed to code. Postman and curl help you test each auth method and service meshes such as Istio enforce mTLS between services.

### 8.4 When to use each

Use API keys for simple server to server access and developer APIs. Use OAuth client credentials when an identity provider already exists or tokens must be short lived. Use request signing for webhooks and high value calls. Use mTLS between internal services.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every caller has a verifiable identity so calls can be traced and limited.
- Hashed storage means a database leak does not leak working keys.
- Per client keys can be revoked without affecting other clients.

### 9.2 Drawbacks

- Long lived keys stay useful to an attacker until someone notices and revokes them.
- Issuing and rotating many credentials adds operational work.
- Request signing and mTLS are harder for client developers to set up.

### 9.3 Trade-offs

Simple API keys are easy for clients but risky if leaked. Short lived tokens and signing and mTLS reduce that risk at the cost of more setup. Pick the strongest method your callers can realistically use.

### 9.4 Common mistakes

- Sharing one key across many services so nobody knows who made a call.
- Storing keys in plain text in the database or in code.
- Accepting keys in query strings where they leak into logs.
- Comparing secrets with == instead of a constant time compare when checking signatures.
- Mixing up 401 and 403. 401 means not authenticated and 403 means authenticated but not allowed.

---

## 10. Best Practices

### 10.1 Industry standards

The OWASP API Security Top 10 lists broken authentication as API2. Common guidance is to use standard mechanisms such as OAuth 2.0 and to keep credentials out of URLs and to rate limit authentication attempts.

### 10.2 Optimization techniques

Use OAuth 2.0 client credentials for machine to machine calls when you have an identity provider. Cloud platforms offer workload identity such as IAM roles for AWS services and Workload Identity Federation on Google Cloud so services need no stored keys at all.

### 10.3 Performance recommendations

Keep verification local where possible. Hash lookups with a cache and JWT checks with cached public keys avoid a network round trip on every request.

---

## 11. Real Company Usage

### 11.1 Stripe

Stripe uses secret keys with prefixes such as sk_live_ and sk_test_ and offers restricted keys with limited permissions. Its webhooks are signed with HMAC-SHA256 over a timestamp and the payload so receivers can reject forged or replayed events.

### 11.2 AWS Signature Version 4

Every AWS API request is signed with Signature Version 4. The client signs the request with HMAC-SHA256 using a key derived from its secret so the secret itself is never sent.

### 11.3 GitHub tokens

GitHub changed its token formats in 2021 to use prefixes such as ghp_ for personal access tokens. The prefix makes leaked tokens easy to detect and its secret scanning finds them in public code.

### 11.4 Razorpay

Razorpay's API uses a key ID and key secret pair sent with HTTP Basic authentication. Separate test and live keys keep development traffic away from real payments.

### 11.5 OpenAI and Anthropic

LLM provider APIs authenticate with secret API keys sent in a request header. Both let you create separate keys per project or workspace so one leaked key can be revoked without affecting others.

### 11.6 Google Cloud workload identity

Google Cloud recommends Workload Identity Federation over downloaded service account keys. Workloads get short lived tokens from their platform identity so there is no long lived key to leak.

### 11.7 Production architecture

A typical production setup verifies credentials at the gateway or in one shared dependency. External clients use per client hashed API keys or OAuth tokens. Internal services use workload identity or mTLS. Every call is logged with the caller's ID.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an API key system for a small FastAPI service that partners will call.

### 12.2 Step-by-step implementation

1. Add an admin endpoint that issues a key with a prefix and shows it once and stores only its hash.
2. Protect all partner routes with a shared dependency like current_client.
3. Add revocation and allow two active keys per partner for rotation.
4. Add HMAC signed webhooks from your service to partners using the pattern in section 6.2.
5. Write tests for missing and wrong and revoked keys and keys in the query string.

### 12.3 Production-ready approach

A production ready approach gives each client its own credential and stores only hashes. It verifies at one central point and supports rotation and revocation and moves internal services to short lived tokens or workload identity.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is one route that was added without the auth dependency. Another is a key that is logged in full by request logging. A third is a revoked key that still works because each instance caches the key list for too long.

### 13.2 Debugging techniques

When suspicious API activity appears look up which client ID made the calls. Per client keys make this a single query. Then revoke that key and check logs for where it may have leaked.

### 13.3 Monitoring

Monitor authentication failures per client and per IP address. A spike from one address often means key guessing or a client with a stale key.

### 13.4 Logging

Log the client ID and key prefix for every call and every failure. Never log the full key or token.

### 13.5 Security

API Authentication connects to Authentication and API Keys and OAuth and JWT in Module 1 and to Secrets Management which covers how clients should store their keys.

### 13.6 Cost optimization

Per client credentials make incidents cheap to contain because one key can be revoked. A shared key forces you to rotate every client at once.

---

## 14. Summary

### 14.1 Key takeaways

- API Authentication verifies which program is calling an API.
- Use per client credentials sent in headers over HTTPS.
- Store only hashes of API keys and support revocation and rotation.
- Prefer short lived tokens or signing or mTLS when callers can support them.

### 14.2 Important points to remember

- Never share one key across clients.
- Never put keys in URLs or logs.
- The next lesson covers API Authorization which decides what an authenticated caller may do.

### 14.3 Quick revision

API Authentication verifies which program is calling with API keys or OAuth tokens or signed requests or mTLS. The next lesson covers API Authorization which decides what an authenticated caller is allowed to do.

