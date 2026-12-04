# Bearer Token

*AI Engineer › FastAPI › Authentication* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/bearer-token

Every scheme in this module so far has used the Authorization header in some form. This topic looks at the Bearer token format itself and at HTTPBearer which is a more generic tool than OAuth2PasswordBearer.

Understanding this format helps when your API must accept tokens issued by someone else such as Auth0 Keycloak Amazon Cognito or your company's own identity service.

![An Authorization header carrying a Bearer token extracted through HTTPBearer for verification](../images/bearer-token/1786057567829-591210981.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team built an orders microservice that accepted tokens issued by a separate identity provider. The service had no login endpoint of its own so OAuth2PasswordBearer and its tokenUrl made no sense. HTTPBearer fitted exactly. It pulled the token out of the header and the team verified it against the provider's public keys.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Not every API runs its own login. Often the token comes from elsewhere and the API only needs a generic way to extract and verify it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> HTTPBearer extracts a Bearer token from the Authorization header without tying your code to any specific OAuth2 flow.

---

## 2. Core Concepts

### 2.1 The Bearer token format

The Authorization header carries the word Bearer then a space then the token value. For example Authorization: Bearer eyJhbGciOi... This format is defined in RFC 6750 and is understood by almost every HTTP client and API gateway.

### 2.2 HTTPBearer versus OAuth2PasswordBearer

HTTPBearer is generic. It extracts any Bearer token and returns HTTPAuthorizationCredentials with scheme and credentials fields. OAuth2PasswordBearer also reads a Bearer token but it describes the OAuth2 password flow in OpenAPI so the docs can show a username and password login form.

### 2.3 What bearer means

Whoever holds or bears this token can use it. There is no extra proof of identity beyond possessing the token. That is why bearer tokens must only travel over HTTPS and must expire.

### 2.4 Choosing between them

Use OAuth2PasswordBearer when your own API issues tokens through a login endpoint. Use HTTPBearer when tokens come from elsewhere or you are building a custom scheme. Both return 401 with WWW-Authenticate Bearer when the header is missing.

| Tool | Fits |
|---|---|
| OAuth2PasswordBearer | Your own login flow with docs Authorize button |
| HTTPBearer | Verifying tokens from an external source or a custom scheme |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using HTTPBearer**
> 
> - A client sends Authorization: Bearer followed by the token.
> - HTTPBearer checks the scheme and extracts the token portion. A missing header or another scheme such as Basic gets a 401.
> - Your own verification logic checks the token. For a JWT that means signature expiry issuer and audience.
> - The endpoint runs only if verification passes.

![The Authorization header carrying the literal word Bearer followed by the token value](../images/bearer-token/1786057572725-394971680.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

HTTPBearer stays generic while OAuth2PasswordBearer is tied to the OAuth2 password flow and its login form in the docs.

![HTTPBearer being generic for any bearer token OAuth2PasswordBearer specific to the OAuth2 flow with docs integration](../images/bearer-token/1786057570522-395137097.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint using HTTPBearer to extract a token and check it against a static set of known values. The test calls show what HTTPBearer itself rejects before your code even runs.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from fastapi.testclient import TestClient

app = FastAPI()
bearer_scheme = HTTPBearer()

VALID_TOKENS = {"external-token-abc123"}

def verify_bearer_token(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> str:
    if credentials.credentials not in VALID_TOKENS:
        raise HTTPException(status_code=401, detail="Invalid or unrecognised token", headers={"WWW-Authenticate": "Bearer"})
    return credentials.credentials

@app.get("/internal-data")
def get_internal_data(token: str = Depends(verify_bearer_token)):
    return {"data": "some internal value"}

client = TestClient(app)
print(client.get("/internal-data", headers={"Authorization": "Bearer external-token-abc123"}).json())
print(client.get("/internal-data", headers={"Authorization": "Bearer wrong"}).json())
print(client.get("/internal-data", headers={"Authorization": "Basic abc"}).json())
print(client.get("/internal-data").status_code)

```

Output:

```text
{'data': 'some internal value'}
{'detail': 'Invalid or unrecognised token'}
{'detail': 'Not authenticated'}
401
```

### 5.2 A slightly bigger example

External identity providers usually sign tokens with RS256. The provider keeps the private key and your API needs only the public key to verify. This script plays both roles locally. It also shows why you must check the audience. A token meant for a different API is rejected.

```python
from datetime import datetime, timedelta, timezone

import jwt
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa

private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
public_pem = private_key.public_key().public_bytes(
    serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo
)

claims = {
    "sub": "user-42",
    "iss": "https://auth.example.com/",
    "aud": "orders-api",
    "exp": datetime.now(timezone.utc) + timedelta(minutes=10),
}
token = jwt.encode(claims, private_key, algorithm="RS256")

payload = jwt.decode(
    token,
    public_pem,
    algorithms=["RS256"],
    audience="orders-api",
    issuer="https://auth.example.com/",
)
print("accepted:", payload["sub"])

try:
    jwt.decode(token, public_pem, algorithms=["RS256"], audience="billing-api", issuer="https://auth.example.com/")
except jwt.InvalidAudienceError as error:
    print("rejected:", error)

```

Output:

```text
accepted: user-42
rejected: Audience doesn't match
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company ran a central identity service that handled all logins. Each microservice used HTTPBearer only for extraction. It then verified tokens with the identity service's published public keys. Token issuance lived in one place and every service could verify on its own without calling the identity service per request.

---

## 6. Code Implementation

The production shape for verifying tokens from an identity provider. PyJWKClient downloads the provider's JSON Web Key Set from its well known URL and caches it. It picks the right public key using the kid in the token header. Replace the issuer and audience with your provider's real values.

```python
import os

import jwt
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

ISSUER = os.getenv("AUTH_ISSUER", "https://auth.example.com/")
AUDIENCE = os.getenv("AUTH_AUDIENCE", "orders-api")
jwks_client = jwt.PyJWKClient(f"{ISSUER}.well-known/jwks.json")

app = FastAPI()
bearer_scheme = HTTPBearer()

def verify_bearer_token(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    token = credentials.credentials
    try:
        signing_key = jwks_client.get_signing_key_from_jwt(token)
        return jwt.decode(token, signing_key.key, algorithms=["RS256"], audience=AUDIENCE, issuer=ISSUER)
    except (jwt.PyJWKClientError, jwt.InvalidTokenError):
        raise HTTPException(status_code=401, detail="Invalid token", headers={"WWW-Authenticate": "Bearer"})

@app.get("/orders")
def list_orders(claims: dict = Depends(verify_bearer_token)):
    return {"owner": claims["sub"], "orders": []}

```

---

## 7. Libraries & Ecosystem

- fastapi.security provides HTTPBearer and HTTPAuthorizationCredentials. HTTPBearer(auto_error=False) returns None instead of 401 for routes where login is optional.
- PyJWT with PyJWKClient verifies RS256 tokens using a provider's published JWKS. RS256 support needs the cryptography package.
- Identity providers such as Auth0 Okta Keycloak Amazon Cognito and Google publish JWKS endpoints for exactly this purpose.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Generic and works with tokens from any source.
- A focused responsibility. It only extracts. Verification stays fully in your control.
- Shows up in the docs Authorize dialog as a simple field where you paste a token.

### 8.2 Limitations

- The docs Authorize dialog only lets you paste a token. It cannot log in with a username and password the way the OAuth2PasswordBearer form can.
- It does no verification itself. That logic is entirely your responsibility.
- A stolen bearer token works for anyone holding it until it expires.

### 8.3 Alternatives to consider

For your own self contained login flow with a username and password form in the docs OAuth2PasswordBearer from the previous topic remains the more convenient choice. For tokens that must be bound to a client look at mutual TLS or DPoP which go beyond plain bearer tokens.

---

## 9. Best Practices

- Use HTTPBearer when tokens come from outside your own login flow.
- Always verify issuer audience and expiry for JWTs from a provider not just the signature.
- Keep verification logic in its own dependency separate from extraction.
- Treat every bearer token as sensitive since possession alone grants access.

---

## 10. Real Company Usage

Microservice architectures with a central identity provider commonly extract tokens with a generic bearer scheme and verify them against the provider's JWKS.

Auth0 Okta and Amazon Cognito all document verifying their access tokens on your API by checking the signature with their published keys plus the issuer audience and expiry claims.

API gateways such as Kong and AWS API Gateway can verify bearer JWTs before a request even reaches your FastAPI service.

---

## 11. Hands-on Project

Here is the full project you can run offline. A local RSA key pair stands in for the identity provider. The API verifies tokens with only the public key. The TestClient calls cover a valid token then a token for the wrong audience and a missing header.

```python
from datetime import datetime, timedelta, timezone

import jwt
from cryptography.hazmat.primitives.asymmetric import rsa
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from fastapi.testclient import TestClient

ISSUER = "https://auth.example.com/"
AUDIENCE = "orders-api"

provider_private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
provider_public_key = provider_private_key.public_key()

def provider_issue_token(user_id: str, audience: str = AUDIENCE) -> str:
    claims = {"sub": user_id, "iss": ISSUER, "aud": audience, "exp": datetime.now(timezone.utc) + timedelta(minutes=10)}
    return jwt.encode(claims, provider_private_key, algorithm="RS256")

app = FastAPI()
bearer_scheme = HTTPBearer()

def verify_bearer_token(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    try:
        return jwt.decode(credentials.credentials, provider_public_key, algorithms=["RS256"], audience=AUDIENCE, issuer=ISSUER)
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token", headers={"WWW-Authenticate": "Bearer"})

@app.get("/orders")
def list_orders(claims: dict = Depends(verify_bearer_token)):
    return {"owner": claims["sub"], "orders": []}

client = TestClient(app)

good = provider_issue_token("user-42")
r = client.get("/orders", headers={"Authorization": f"Bearer {good}"})
print(r.status_code, r.json())

wrong_audience = provider_issue_token("user-42", audience="billing-api")
r = client.get("/orders", headers={"Authorization": f"Bearer {wrong_audience}"})
print(r.status_code, r.json())

r = client.get("/orders")
print(r.status_code, r.json(), r.headers["www-authenticate"])

```

Output:

```text
200 {'owner': 'user-42', 'orders': []}
401 {'detail': 'Invalid token'}
401 {'detail': 'Not authenticated'} Bearer
```

Run the app with uvicorn and open slash docs. Click Authorize and you will see an HTTPBearer field. Paste a token printed by provider_issue_token and call slash orders from the docs.

---

## 12. Production Tips & Debugging

- If a valid external token is rejected decode it in development and compare its iss and aud claims with what your code expects.
- Trailing slashes matter. An issuer of https://auth.example.com and https://auth.example.com/ do not match.
- Keep HTTPBearer limited to extraction and put verification in your own dependency.
- Treat any leaked bearer token as fully compromised since possession alone grants access.

> **Common mistake**
> 
> Reaching for OAuth2PasswordBearer when tokens come from an external identity provider. It adds a tokenUrl for a login endpoint that does not exist in your API and the docs show a login form that cannot work. HTTPBearer fits better.

---

## 13. Summary

HTTPBearer extracts a Bearer token from the Authorization header independent of any specific OAuth2 flow.

- It fits verifying tokens from external sources or building a custom scheme.
- Verification remains your responsibility and for JWTs must include issuer audience and expiry.
- This completes Module 17. The next module covers Authorization which controls what an authenticated user is permitted to do.

