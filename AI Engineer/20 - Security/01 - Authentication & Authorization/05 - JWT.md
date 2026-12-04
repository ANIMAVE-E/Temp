# JWT

*AI Engineer › Security › Authentication & Authorization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/jwt

OAuth in the previous lesson showed how an app gets an access token on behalf of a user. This lesson covers JWT or JSON Web Token which is the most common format for such tokens. A JWT carries claims such as the user id and role and expiry inside the token and is signed so any service holding the right key can check it without calling a central session store.

![A user logs in once and receives a compact signed token back JWT letting every later request prove identity using just that token fast stateless verification on every single request afterward](../images/jwt/1785975615568-415546021.png)

*This is exactly what a JWT provides: a compact signed token proving identity on every request without a server-side session lookup.*

---

## 1. Introduction

### 1.1 What is it?

A JWT is a string made of three base64url encoded parts joined by dots: header.payload.signature. The header names the signing algorithm such as HS256 or RS256. The payload holds claims. The signature is computed over the first two parts with a secret or a private key. JWT is defined in RFC 7519 and the signing format comes from JWS in RFC 7515.

A signed JWT is not encrypted. Anyone who has the token can decode the payload and read every claim. The signature only proves that the claims were issued by someone with the key and have not been changed since.

### 1.2 Why does it exist?

With classic server sessions the server stores session data and looks it up on every request. That works well for one web app but becomes awkward when many services and many servers must all check who the caller is. A JWT carries the facts the services need and each service verifies the signature locally. No shared session database is needed for every request.

JWTs also travel well between systems. OAuth 2.0 and OpenID Connect providers use them for ID tokens and very often for access tokens. Google and Microsoft Entra ID and AWS Cognito and Auth0 and Firebase and Supabase all issue JWTs.

### 1.3 Why should you learn it?

Almost every AI API you build will sit behind a login. Your FastAPI backend will receive JWTs from a frontend or an identity provider and must verify them correctly. Remote MCP servers and agent tool APIs also receive bearer tokens and must check who the token was issued for. Most real JWT bugs come from skipping one check such as expiry or audience or allowed algorithm. Knowing exactly what to verify keeps your AI features from being opened to anyone.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A concert wristband is put on at the gate after your ticket is checked. Staff inside do not phone the gate to ask about you. They look at the wristband colour and the tamper proof clasp. The wristband also has a date so yesterday's band does not work today.
> 
> A JWT works the same way. The login server checks your password once and gives you a signed token with an expiry. Every API checks the signature and expiry and reads your claims without calling the login server.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI startup in Bengaluru splits its product into a chat API and a document upload API and a billing API. At first every request calls the auth service to check a session id. On launch day the auth service becomes the bottleneck and every other service slows down with it.
> 
> They switch to short lived JWT access tokens. Each service verifies the signature with the public key of the auth service and reads the user id and plan from the claims. The auth service now handles only logins and token refreshes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Authentication proves who the user is and Authorization decides what they may do. OAuth gets a token to the client. JWT is the format that carries the result of authentication to every service in a way they can verify. The next lesson RBAC uses a role claim from such a token to make access decisions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Claims | Key value facts in the payload such as sub and role and exp |
| Registered claims | Standard claims from RFC 7519: iss issuer and sub subject and aud audience and exp expiry and nbf not before and iat issued at and jti token id |
| HS256 | HMAC with SHA 256 using one shared secret to sign and verify |
| RS256 and ES256 | Signatures with a private key that only the issuer holds and a public key that any service can use to verify |
| JWKS | A JSON Web Key Set published at a URL so services can fetch the issuer's public keys and pick one by its kid header |
| Access token | A short lived token sent with each API call usually in the Authorization: Bearer header |
| Refresh token | A longer lived credential used only to get new access tokens and stored more carefully |

### 3.2 Fundamental principles

Sessions keep the truth on the server and give the client a random id. JWTs put signed claims in the client's hands. That changes the rules.

- Verify before you trust. Decode only after the signature and algorithm and expiry and issuer and audience checks pass.
- Keep tokens short lived. A token cannot easily be taken back once issued so expiry is your main control.
- Put no secrets in the payload. It is readable by anyone who has the token.
- Fix the algorithm on the server side. Never let the token header choose how it is verified.

![Traditional session cookies where the server stores session state and looks it up on every request compared with JWT where the token itself carries signed identity with no server-side session lookup needed](../images/jwt/1785975617646-431866218.png)

*This comparison shows exactly why JWT scales more easily than traditional session-based authentication.*

### 3.3 Important components

- The issuer which signs tokens after login and publishes its public keys if it uses RS256 or ES256.
- The token with its header and payload and signature.
- The client which stores the token and sends it with requests.
- The resource server or API which verifies every token before using its claims.
- A refresh flow which issues new access tokens and can be revoked.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The user logs in with a password or a provider such as Google through OAuth and OpenID Connect.
> - The issuer creates claims such as sub and role and aud and exp and signs them.
> - The client sends the token on each request in the header Authorization: Bearer <token>.
> - The API checks the algorithm against its allow list and verifies the signature and then checks exp and nbf and iss and aud.
> - Only then does the API read sub and role and apply authorization rules.
> - When the access token expires the client uses its refresh token to get a new one.

### 4.2 Internal processing

Signing takes the exact bytes base64url(header) + "." + base64url(payload) and computes the signature. For HS256 that is an HMAC with the shared secret. For RS256 it is an RSA signature with the private key. Verifying repeats the computation on the received bytes. If even one character of the payload changes the signature no longer matches.

Two classic attacks target lazy verifiers. In the alg none attack the attacker sets the header to "none" and drops the signature. In algorithm confusion the attacker signs an HS256 token using the public RSA key as if it were a shared secret and a careless library accepts it. Both fail if the server passes a fixed list of allowed algorithms when verifying.

![A user logs in successfully with valid credentials the server creating and signing a JWT containing the user's identity claims checking if every later request includes this signed token in its header the server verifying the signature and trusting the claims instantly if yes the request getting rejected as unauthenticated if no or invalid](../images/jwt/1785975619370-510528389.png)

*This flow is exactly the practical process behind issuing and verifying a JWT on every request.*

### 4.3 Data flow

The token moves from the issuer to the client and then on every request to the API gateway and services. With HS256 every verifier holds the same secret so any of them could also mint tokens. With RS256 or ES256 only the issuer holds the private key and verifiers fetch the public keys from the JWKS URL and cache them. That is why identity providers and larger systems prefer asymmetric keys.

![Why JWT matters for fast scalable authentication including no server-side session storage being needed every server verifying independently scaling naturally across many servers without shared session state and building directly on Authentication and Authorization both covered earlier](../images/jwt/1785975621132-819891482.png)

*Recognizing these benefits together is exactly why JWT became the standard approach for modern scalable API authentication.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client logs in at the identity provider and receives an access token and a refresh token. It calls the API gateway with the access token. The gateway or each service verifies the token with cached public keys from the JWKS endpoint and passes the verified user id and role downstream. Expired tokens are renewed through the refresh endpoint which can refuse revoked sessions.

![A client authenticating once and receiving a signed JWT back every subsequent request attaching the JWT in the Authorization header any server verifying the signature locally without contacting a central session store verified claims granting access to the requested resource directly](../images/jwt/1785975622642-178065240.png)

*This end-to-end view is exactly how JWT lets any server verify identity independently without a shared session store.*

### 5.2 Component interaction

- OAuth in the previous lesson is the usual way a client obtains the token.
- RBAC in the next lesson reads a role claim from a verified token to decide what the user may do.
- Secrets Management in the Deployment & LLMOps course is where HS256 secrets and private keys belong. Secret Rotation later in this course covers changing them safely.
- API Authentication in Module 5 of this course builds full API login flows on top of JWT.
- Session Security in Module 2 compares cookie sessions and tokens for browser apps.

### 5.3 Scalability considerations

Verification is a fast local crypto operation so it scales with your services. Cache the JWKS and refresh it when an unknown kid appears so key rotation does not cause failures. Keep tokens small because they travel on every request. A token packed with dozens of permissions can grow past header size limits on some proxies.

### 5.4 Where it fits in production

Most teams use a managed identity provider such as Auth0 or AWS Cognito or Microsoft Entra ID or Firebase or Supabase Auth to issue tokens and verify them in the API gateway or in each service. Building your own issuer is fine for learning but in production a provider handles key rotation and multi factor login and account recovery for you.

---

## 6. Examples

### 6.1 Beginner example

Paste a JWT from a test app into a JWT debugger and look at the decoded header and payload. You will see sub and exp and iat in plain JSON. This shows why secrets never belong in claims. Use only test tokens for this because a real token pasted into a website could be misused.

### 6.2 Intermediate example

A FastAPI RAG service uses a dependency that reads the Bearer token and verifies it with PyJWT against the provider's JWKS with a fixed algorithm list and the expected audience. The verified sub is used to filter retrieval so each user only sees chunks from their own documents.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> When a user signs in with Google the app receives an ID token which is a JWT signed by Google. Google's documentation tells developers to verify the signature with Google's published public keys and to check that iss is Google and aud is the app's own client id and exp has not passed. Skipping the aud check would let a token issued to some other app log users into yours.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first program builds and verifies an HS256 JWT with only the standard library so you can see every step. It then tries four attacks: changing the role claim and sending an alg none token and using an expired token and sending the token to the wrong API. All timestamps are fixed so the output is the same every run.

```python
import base64
import hashlib
import hmac
import json

SECRET = b"demo-secret-use-32-plus-random-bytes-in-prod"


def b64url_encode(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def b64url_decode(text):
    return base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))


def sign(claims):
    header = {"alg": "HS256", "typ": "JWT"}
    head = b64url_encode(json.dumps(header, separators=(",", ":")).encode())
    body = b64url_encode(json.dumps(claims, separators=(",", ":")).encode())
    signing_input = f"{head}.{body}".encode()
    sig = hmac.new(SECRET, signing_input, hashlib.sha256).digest()
    return f"{head}.{body}.{b64url_encode(sig)}"


def verify(token, now, audience):
    try:
        head, body, sig = token.split(".")
    except ValueError:
        return "rejected: not three parts"
    header = json.loads(b64url_decode(head))
    if header.get("alg") != "HS256":
        return f"rejected: alg {header.get('alg')} not allowed"
    expected = hmac.new(SECRET, f"{head}.{body}".encode(), hashlib.sha256).digest()
    if not hmac.compare_digest(expected, b64url_decode(sig)):
        return "rejected: bad signature"
    claims = json.loads(b64url_decode(body))
    if claims["exp"] <= now:
        return "rejected: expired"
    if claims["aud"] != audience:
        return "rejected: wrong audience"
    return f"accepted: user {claims['sub']} role {claims['role']}"


if __name__ == "__main__":
    issued_at = 1_780_000_000
    claims = {"sub": "u_42", "role": "analyst", "aud": "rag-api", "iat": issued_at, "exp": issued_at + 900}
    token = sign(claims)
    head, body, sig = token.split(".")
    print("payload anyone can read:", b64url_decode(body).decode())
    print("valid token        ->", verify(token, issued_at + 60, "rag-api"))
    forged_body = b64url_encode(json.dumps({**claims, "role": "admin"}, separators=(",", ":")).encode())
    print("role changed       ->", verify(f"{head}.{forged_body}.{sig}", issued_at + 60, "rag-api"))
    none_head = b64url_encode(b'{"alg":"none","typ":"JWT"}')
    print("alg none attack    ->", verify(f"{none_head}.{body}.", issued_at + 60, "rag-api"))
    print("after 15 minutes   ->", verify(token, issued_at + 901, "rag-api"))
    print("sent to other API  ->", verify(token, issued_at + 60, "billing-api"))
```

Output:

```text
payload anyone can read: {"sub":"u_42","role":"analyst","aud":"rag-api","iat":1780000000,"exp":1780000900}
valid token        -> accepted: user u_42 role analyst
role changed       -> rejected: bad signature
alg none attack    -> rejected: alg none not allowed
after 15 minutes   -> rejected: expired
sent to other API  -> rejected: wrong audience
```

In real projects use a maintained library instead of hand written crypto. The second program does the same job with PyJWT and passes every check explicitly.

```python
from datetime import datetime, timedelta, timezone

import jwt

SECRET = "load-this-from-a-secrets-manager-at-least-32-bytes"


def issue_access_token(user_id, role):
    now = datetime.now(timezone.utc)
    claims = {
        "iss": "https://auth.example.in",
        "aud": "rag-api",
        "sub": user_id,
        "role": role,
        "iat": now,
        "exp": now + timedelta(minutes=15),
    }
    return jwt.encode(claims, SECRET, algorithm="HS256")


def read_access_token(token):
    return jwt.decode(
        token,
        SECRET,
        algorithms=["HS256"],
        audience="rag-api",
        issuer="https://auth.example.in",
        options={"require": ["exp", "iat", "sub", "aud", "iss"]},
        leeway=30,
    )


if __name__ == "__main__":
    token = issue_access_token("u_42", "analyst")
    claims = read_access_token(token)
    print(claims["sub"], claims["role"])
    try:
        jwt.decode(token, SECRET, algorithms=["HS256"], audience="billing-api")
    except jwt.InvalidAudienceError as err:
        print("rejected:", err)
```

Output:

```text
u_42 analyst
rejected: Audience doesn't match
```

### 7.2 Code explanation

- b64url_encode removes padding because JWT uses unpadded base64url. That is why the payload is readable by anyone.
- verify checks the algorithm first and never trusts the header to choose it. This blocks alg none and algorithm confusion.
- hmac.compare_digest compares signatures in constant time so an attacker cannot learn the right signature from timing.
- Changing role to admin breaks the signature because the signature covers the exact payload bytes.
- In PyJWT the algorithms list and audience and issuer and required claims are passed every time. leeway allows a few seconds of clock difference between servers.
- jwt.decode raises specific errors such as ExpiredSignatureError and InvalidAudienceError. Map all of them to a 401 response.

### 7.3 Best coding practices

- Always pass algorithms explicitly when verifying.
- Check exp and aud and iss every time and require them to be present.
- Use a random secret of at least 32 bytes for HS256 and load it from a secrets manager. Prefer RS256 or ES256 when more than one service verifies tokens.
- Keep access tokens short lived such as 5 to 15 minutes and use refresh tokens for longer sessions.
- Never log full tokens. Log the jti or a hash if you need to trace one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyJWT is the most widely used Python library. Its PyJWKClient fetches and caches keys from a JWKS URL.
- Authlib supports JWT and JWS and JWE and full OAuth and OpenID Connect flows.
- jose for Node.js and java-jwt or Nimbus JOSE for Java are common in other stacks.
- python-jose is still seen in older FastAPI tutorials but it has been poorly maintained so prefer PyJWT or Authlib for new code.

### 8.2 Frameworks

FastAPI provides OAuth2PasswordBearer and HTTPBearer to read the token from the header. You add the verification inside a dependency. Django REST Framework uses the SimpleJWT package. Most API gateways such as Kong and AWS API Gateway and Envoy can verify JWTs before traffic reaches your code.

### 8.3 Tools

jwt.io decodes tokens for debugging and links to libraries for every language. Identity providers publish an OpenID Connect discovery document at /.well-known/openid-configuration which gives the issuer and the JWKS URL. Burp Suite and similar tools test APIs for JWT weaknesses during security reviews.

### 8.4 When to use each

Use classic server sessions for a single web app that renders pages because revocation is instant and simple. Use JWT access tokens for APIs consumed by mobile apps and single page apps and other services. Use opaque tokens with introspection when you need instant revocation and can afford a lookup on each call.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Services verify locally without a shared session store.
- A standard format understood by every major language and gateway and identity provider.
- Claims let services make decisions without extra database calls.
- Asymmetric keys let many services verify while only one can issue.

### 9.2 Drawbacks

- A token stays valid until it expires unless you add a denylist or check a session version which brings back a lookup.
- Claims can go stale. A user demoted from admin keeps the admin claim until the token expires.
- The payload is readable so it cannot hold sensitive data unless you also encrypt it with JWE.
- Many verification options means many ways to misconfigure.

### 9.3 Trade-offs

Short expiry limits damage from a stolen token and stale claims but means more refresh calls. Long expiry is convenient but risky. Most systems pick access tokens of minutes and refresh tokens of days that are rotated on use and can be revoked on the server.

### 9.4 Common mistakes

- Calling decode with verification turned off and trusting the claims.
- Not fixing the algorithm which allows alg none or algorithm confusion.
- Skipping the aud check so a token meant for another service is accepted.
- Storing PAN or Aadhaar numbers or other personal data in claims.
- Issuing access tokens that last for weeks.
- Keeping tokens in localStorage where any injected script can read them.

---

## 10. Best Practices

### 10.1 Industry standards

RFC 7519 defines JWT and RFC 8725 gives JWT best current practices including explicit algorithm checks and audience validation. The OWASP JSON Web Token Cheat Sheet lists practical defences. OAuth 2.0 Security Best Current Practice published as RFC 9700 covers refresh token rotation and sender constrained tokens.

### 10.2 Optimization techniques

Keep claims to what services really need such as sub and role and tenant. Cache JWKS keys in memory. Verify once at the gateway and pass a trusted internal identity header to services inside the private network if your architecture allows it.

### 10.3 Performance recommendations

HS256 is the fastest to verify. ES256 gives small signatures and fast verification with asymmetric keys. Either is fine for normal API traffic. Avoid fetching keys on every request which is a common cause of slow APIs.

---

## 11. Real Company Usage

### 11.1 Google

Google Sign In returns ID tokens as JWTs and Google documents how to verify them against its published keys.

### 11.2 Microsoft Entra ID

Microsoft Entra ID formerly Azure AD issues access tokens and ID tokens as JWTs signed with keys published through OpenID Connect metadata.

### 11.3 AWS Cognito

Amazon Cognito user pools issue ID and access tokens as JWTs. AWS documents verifying them with the user pool JWKS.

### 11.4 Firebase

Firebase Authentication gives clients ID tokens that are JWTs. Backends verify them with the Firebase Admin SDK.

### 11.5 Supabase

Supabase Auth issues JWTs and its database uses the claims in Postgres row level security policies so each user only reads their own rows.

### 11.6 Production architecture

A typical production setup uses a managed identity provider that signs short lived access tokens with ES256 or RS256. The API gateway verifies them against cached JWKS keys and checks aud and iss and exp. Refresh tokens rotate on every use and are stored server side so they can be revoked on logout or password change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Protect a FastAPI chat endpoint with JWT. Users log in and get a 15 minute access token. The chat endpoint rejects missing or bad tokens and stores conversations under the verified user id.

### 12.2 Step-by-step implementation

1. Create a /login route that checks a hashed password and returns an access token signed with PyJWT.
2. Write a get_current_user dependency that reads the Bearer token and calls jwt.decode with algorithms and audience and issuer.
3. Return 401 for any PyJWT error and add a WWW-Authenticate header.
4. Use the verified sub to save and load chat history.
5. Write tests for a valid token and an expired token and a tampered token and an alg none token and a token with the wrong audience.
6. Add a refresh route and store refresh tokens in a table so they can be revoked.

### 12.3 Production-ready approach

In production replace your /login with a managed provider. Verify tokens with PyJWKClient against the provider's JWKS. Keep the expected issuer and audience in configuration. Log verification failures by reason. Rotate keys on a schedule and test that rotation works without downtime.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Frequent bugs are using decode with verify_signature set to False during development and forgetting to remove it and comparing exp against local time on a server whose clock is wrong and sending the ID token to an API that expects an access token.

### 13.2 Debugging techniques

Decode the header and payload without trusting them to see kid and aud and iss and exp. Compare them with your configured values. Check server time with NTP. If verification fails right after a key rotation check that your JWKS cache refreshes when it sees a new kid.

### 13.3 Monitoring

Track counts of verification failures by reason such as expired or bad signature or wrong audience. A spike in bad signatures can mean an attack or a broken key rotation. A spike in expired tokens often means a broken refresh flow in a new app release.

### 13.4 Logging

Log the reason for rejection and the sub and jti when known. Never log the full token or the Authorization header because anyone reading the logs could replay it.

### 13.5 Security

Keep signing keys in a secrets manager and rotate them. In browsers prefer HttpOnly secure cookies or keep access tokens in memory instead of localStorage. Revoke refresh tokens on logout and password change. Treat any leaked token as live until it expires.

### 13.6 Cost optimization

Local verification removes a database or cache lookup on every request which lowers latency and infrastructure cost at scale. A managed identity provider costs money per active user but usually less than building and securing your own.

---

## 14. Summary

### 14.1 Key takeaways

- A JWT is header.payload.signature with signed claims that anyone holding the token can read.
- Services verify the signature locally so no shared session store is needed.
- Always fix the algorithm and check exp and iss and aud.
- Short lived access tokens plus revocable refresh tokens balance safety and convenience.

### 14.2 Important points to remember

- Signed does not mean encrypted. No secrets in claims.
- Use PyJWT or another maintained library and never decode without verification.
- Prefer RS256 or ES256 with JWKS when many services verify.
- The next lesson covers RBAC which uses a verified role claim to decide what a user may do.

### 14.3 Quick revision

JWT is a compact signed token that carries claims such as user id and role and expiry. Any service with the key can verify it without a session lookup. Safe use means a fixed algorithm and checks on expiry and issuer and audience and short lifetimes with refresh tokens. The next lesson covers RBAC which turns the verified role into access decisions.

