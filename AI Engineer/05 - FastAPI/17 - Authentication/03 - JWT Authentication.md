# JWT Authentication

*AI Engineer › FastAPI › Authentication* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/jwt-authentication

JWT stands for JSON Web Token. It is a widely used self contained token format. After login the server issues a signed token and can later verify it without a database lookup because the token carries its own cryptographic signature.

This makes JWT popular for APIs that need fast stateless authentication checks on every request. It also comes with tradeoffs around revocation and secret handling that you should understand before using it.

![A successful login issuing a signed JWT sent on every future request](../images/jwt-authentication/1786057433227-43833776.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team running a high traffic food delivery API checked a database session table on every single request. At peak dinner hours this added measurable latency and load on the session store. Switching to JWT let each API server verify the token signature locally in memory. The database was no longer touched just to answer who is calling.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A database lookup on every authenticated request adds latency and load especially at scale. Much of that check can be done with cryptography instead.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> JWT lets a server verify that a token is authentic through its signature alone. No shared session store is needed for that check.

---

## 2. Core Concepts

### 2.1 Header payload and signature

A JWT has three Base64URL encoded parts joined by dots. The header names the signing algorithm such as HS256. The payload carries claims. The signature proves that the header and payload were not changed after signing.

### 2.2 Claims in the payload

Claims are key value pairs. Standard ones include sub for the subject or user id and exp for the expiry time as a Unix timestamp. You can add your own claims like a role. Anyone holding the token can read them but nobody can change them without the signing key.

### 2.3 Signing and verifying

With HS256 the server signs the token using a shared secret key when it is issued. On every request it recomputes the signature with the same key and compares. Any change to the header or payload makes the signature check fail. Libraries such as PyJWT also reject the token automatically once exp has passed.

### 2.4 Not encrypted by default

A standard signed JWT is not encrypted. Its payload is only Base64URL encoded and anyone can decode it in a few lines of code. Never put passwords card numbers or other secrets in it.

| Part | Purpose |
|---|---|
| Header | Describes the signing algorithm |
| Payload | Carries claims like user id and expiration |
| Signature | Proves the token was not tampered with |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using JWT authentication**
> 
> - A user logs in successfully with their credentials.
> - The server issues a signed JWT carrying the user id in sub and an expiry in exp.
> - The client sends that token in the Authorization header as Bearer followed by the token on every later request.
> - The server verifies the signature and expiry locally with no database lookup needed for that check.

![A JWT header payload and signature joined by dots into one token string](../images/jwt-authentication/1786057435667-280364485.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Signature verification without a database lookup is the core performance advantage JWT offers. The tradeoff is that the server cannot easily cancel a token before it expires.

![A received token its signature verified no database lookup needed for that check](../images/jwt-authentication/1786057437518-394576927.png)

---

## 5. Examples

### 5.1 A simple example

This script issues a token with a fixed expiry far in the future. It then shows two things. Anyone can read the payload by simply decoding it. Only the holder of the secret can verify it.

```python
import base64
import json
import jwt

SECRET_KEY = "dev-only-secret-replace-with-32-plus-bytes"

token = jwt.encode({"sub": "priya", "role": "editor", "exp": 1893456000}, SECRET_KEY, algorithm="HS256")
header, payload, signature = token.split(".")
print("parts:", len(token.split(".")))

padded = payload + "=" * (-len(payload) % 4)
print("anyone can read:", json.loads(base64.urlsafe_b64decode(padded)))

print("verified:", jwt.decode(token, SECRET_KEY, algorithms=["HS256"]))

```

Output:

```text
parts: 3
anyone can read: {'sub': 'priya', 'role': 'editor', 'exp': 1893456000}
verified: {'sub': 'priya', 'role': 'editor', 'exp': 1893456000}
```

Use a secret of at least 32 bytes for HS256. Recent PyJWT versions print an InsecureKeyLengthWarning for shorter keys. You can generate a strong one with python -c "import secrets; print(secrets.token_hex(32))".

### 5.2 A slightly bigger example

Now the rejection side. A valid token passes. An expired token raises ExpiredSignatureError. A token signed with a different key and a string that is not a JWT at all are both caught by the parent class InvalidTokenError.

```python
from datetime import datetime, timedelta, timezone
import jwt

SECRET_KEY = "dev-only-secret-replace-with-32-plus-bytes"

def check(token: str) -> str:
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=["HS256"])
        return f"valid for {payload['sub']}"
    except jwt.ExpiredSignatureError:
        return "rejected: token expired"
    except jwt.InvalidTokenError as error:
        return f"rejected: {type(error).__name__}"

now = datetime.now(timezone.utc)
good = jwt.encode({"sub": "priya", "exp": now + timedelta(minutes=15)}, SECRET_KEY, algorithm="HS256")
expired = jwt.encode({"sub": "priya", "exp": now - timedelta(minutes=1)}, SECRET_KEY, algorithm="HS256")
forged = jwt.encode({"sub": "admin", "exp": now + timedelta(minutes=15)}, "an-attacker-guessing-the-secret-key", algorithm="HS256")

print(check(good))
print(check(expired))
print(check(forged))
print(check("not.a.jwt"))

```

Output:

```text
valid for priya
rejected: token expired
rejected: InvalidSignatureError
rejected: DecodeError
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A mobile app backend issued short lived JWTs that expired after fifteen minutes. It paired them with a separate longer lived refresh token stored on the server side for getting new ones. If a JWT was ever stolen the damage window was limited because it would expire soon anyway. Revoking the refresh token stopped new JWTs from being issued.

---

## 6. Code Implementation

A login endpoint that issues a JWT and a protected profile endpoint that verifies it. Credentials arrive in a JSON body rather than query parameters so the password never appears in URLs or access logs.

```python
import os
from datetime import datetime, timedelta, timezone

import jwt
from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel

app = FastAPI()
SECRET_KEY = os.getenv("JWT_SECRET", "dev-only-secret-replace-with-32-plus-bytes")
ALGORITHM = "HS256"

class LoginRequest(BaseModel):
    username: str
    password: str

@app.post("/login")
def login(body: LoginRequest):
    if body.username != "priya" or body.password != "secret":
        raise HTTPException(status_code=401, detail="Invalid credentials")
    expire = datetime.now(timezone.utc) + timedelta(minutes=15)
    token = jwt.encode({"sub": body.username, "exp": expire}, SECRET_KEY, algorithm=ALGORITHM)
    return {"access_token": token, "token_type": "bearer"}

@app.get("/profile")
def get_profile(authorization: str = Header()):
    scheme, _, token = authorization.partition(" ")
    if scheme.lower() != "bearer" or not token:
        raise HTTPException(status_code=401, detail="Expected a Bearer token")
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Token expired")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token")
    return {"username": payload["sub"]}

```

---

## 7. Libraries & Ecosystem

- PyJWT is the widely used Python library for encoding and decoding JWTs. The official FastAPI tutorial uses it.
- python-jose was used in older FastAPI tutorials but it is barely maintained now. Prefer PyJWT or joserfc for new code.
- OAuth2 flows covered in the next topic commonly issue JWTs as their access token format.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fast stateless verification with no database lookup needed for the check itself.
- A widely supported open standard (RFC 7519) with mature libraries in nearly every language.
- Claims can carry useful non sensitive context such as a user id or role directly in the token.

### 8.2 Limitations

- A token cannot be revoked before it expires without extra infrastructure such as a blocklist.
- The payload is readable by anyone holding the token.
- A leaked signing secret lets an attacker forge valid tokens for any user until the secret is rotated.

### 8.3 Alternatives to consider

If you need instant revocation use a database backed session token checked on every request. It costs an extra lookup but gives control that JWT alone does not.

---

## 9. Best Practices

- Keep access token lifetimes short such as 15 minutes and pair them with a refresh token for longer sessions.
- Always pass an explicit algorithms list to jwt.decode so an attacker cannot pick a weaker algorithm.
- Never put sensitive data in the payload because it is readable.
- Store the signing secret in an environment variable or secrets manager and have a plan for rotating it.

---

## 10. Real Company Usage

Identity providers such as Auth0 Okta Firebase Authentication and Amazon Cognito issue JWTs as their access or ID tokens. Their documentation publishes the keys used to verify them.

Microservice architectures commonly use JWT to pass verified identity between services without a shared session store.

Many platforms pair short lived JWTs with a longer lived refresh token to balance security and convenience.

---

## 11. Hands-on Project

Here is the full project with the app from section 6 and a test script using FastAPI's TestClient. It logs in then calls the profile endpoint then tampers with the token and finally sends no header at all.

```python
import os
from datetime import datetime, timedelta, timezone

import jwt
from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel

app = FastAPI()
SECRET_KEY = os.getenv("JWT_SECRET", "dev-only-secret-replace-with-32-plus-bytes")
ALGORITHM = "HS256"

class LoginRequest(BaseModel):
    username: str
    password: str

@app.post("/login")
def login(body: LoginRequest):
    if body.username != "priya" or body.password != "secret":
        raise HTTPException(status_code=401, detail="Invalid credentials")
    expire = datetime.now(timezone.utc) + timedelta(minutes=15)
    token = jwt.encode({"sub": body.username, "exp": expire}, SECRET_KEY, algorithm=ALGORITHM)
    return {"access_token": token, "token_type": "bearer"}

@app.get("/profile")
def get_profile(authorization: str = Header()):
    scheme, _, token = authorization.partition(" ")
    if scheme.lower() != "bearer" or not token:
        raise HTTPException(status_code=401, detail="Expected a Bearer token")
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Token expired")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token")
    return {"username": payload["sub"]}

from fastapi.testclient import TestClient

client = TestClient(app)

r = client.post("/login", json={"username": "priya", "password": "wrong"})
print(r.status_code, r.json())

r = client.post("/login", json={"username": "priya", "password": "secret"})
token = r.json()["access_token"]
print(r.status_code, r.json()["token_type"])

r = client.get("/profile", headers={"Authorization": f"Bearer {token}"})
print(r.status_code, r.json())

tampered = token[:-2] + ("AA" if token[-2:] != "AA" else "BB")
r = client.get("/profile", headers={"Authorization": f"Bearer {tampered}"})
print(r.status_code, r.json())

r = client.get("/profile")
print(r.status_code, r.json()["detail"][0]["type"])

```

Output:

```text
401 {'detail': 'Invalid credentials'}
200 bearer
200 {'username': 'priya'}
401 {'detail': 'Invalid token'}
422 missing
```

Look at the last line. With a plain Header parameter a missing Authorization header becomes a 422 validation error instead of a clean 401. The next topic fixes this with OAuth2PasswordBearer which returns 401 with a WWW-Authenticate header. Try also changing timedelta(minutes=15) to timedelta(seconds=1) and add time.sleep(2) before the profile call to see Token expired.

---

## 12. Production Tips & Debugging

- If a valid looking token is rejected first check whether it has expired. That is the most common cause.
- Paste a token into a decoder such as jwt.io only in development. Never paste production tokens into third party sites.
- Never log full JWT values. Anyone who copies one from a log can use it until it expires.
- Keep the signing secret out of source code in a secrets manager or environment variable.

> **Common mistake**
> 
> Putting sensitive data like a password or a full card number in the JWT payload. The payload is only encoded and anyone holding the token can read it.

---

## 13. Summary

JWT provides fast stateless authentication through a signed self contained token that the server verifies without a database lookup.

- Keep lifetimes short and never put sensitive data in the payload.
- It lacks instant revocation without extra infrastructure. That is the price of its speed.
- The next topic covers the OAuth2 Password Flow the standard flow FastAPI security tools are built around.

