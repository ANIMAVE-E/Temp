# OAuth2 Password Flow

*AI Engineer › FastAPI › Authentication* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/oauth2-password-flow

The OAuth2 Password Flow is the login pattern FastAPI's security tools are built around. The client sends a username and password once to a token endpoint and gets back an access token. It pairs naturally with the JWT tokens from the previous topic.

Beyond the login logic it also plugs into the generated docs at slash docs. You get a working Authorize button that lets you log in and test protected endpoints straight from the browser.

![A username and password submitted through OAuth2PasswordRequestForm an access token issued](../images/oauth2-password-flow/1786057507372-716532914.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an internal reporting API wanted every developer to log in and try protected endpoints from slash docs without writing a separate test script. Using OAuth2PasswordBearer and OAuth2PasswordRequestForm in the standard FastAPI pattern gave them an Authorize button in the docs that worked out of the box.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Testing a protected API becomes tedious without an easy way to authenticate from the documentation. Developers end up copying tokens by hand into curl or Postman for every check.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> OAuth2PasswordRequestForm and OAuth2PasswordBearer implement the standard password flow that FastAPI and the Swagger UI docs understand directly.

---

## 2. Core Concepts

### 2.1 OAuth2PasswordRequestForm

A ready made dependency that reads username and password from a form submission. The OAuth2 specification requires these as form fields named username and password sent as application/x-www-form-urlencoded not as JSON. FastAPI needs the python-multipart package installed to parse forms.

### 2.2 OAuth2PasswordBearer

OAuth2PasswordBearer(tokenUrl="token") reads the token from the Authorization header as Bearer followed by the token. If the header is missing it returns 401 with WWW-Authenticate Bearer for you. The tokenUrl tells the docs where to send the login form. It does not create that endpoint.

### 2.3 The full login and verification chain

Login issues a token which is usually a JWT. A get_current_user dependency then verifies it on every protected endpoint. This is the nested dependency pattern from the earlier Dependency Injection module.

### 2.4 Why this is the FastAPI-recommended pattern

The official FastAPI security tutorial and the generated docs are built around this flow. That makes it the most naturally supported choice for a first party login in FastAPI.

| Component | Role |
|---|---|
| OAuth2PasswordRequestForm | Reads login credentials from a standard form |
| OAuth2PasswordBearer | Declares the token source powers docs integration |
| get_current_user | Verifies the token on protected endpoints |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using OAuth2 password flow**
> 
> - A client posts username and password as form fields to the token endpoint.
> - The server checks the password against a stored hash and issues an access token usually a JWT.
> - The response is JSON with access_token and token_type set to bearer.
> - The client sends that token as a Bearer token on later requests and get_current_user built on OAuth2PasswordBearer verifies it on every protected endpoint.

![get_current_user reused as a dependency across every protected endpoint](../images/oauth2-password-flow/1786057516747-960211368.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

This pattern is what powers the Authorize button in the generated documentation. FastAPI writes an oauth2 security scheme with a password flow into the OpenAPI schema and Swagger UI reads it.

![OAuth2PasswordBearer powering the generated docs Authorize button directly](../images/oauth2-password-flow/1786057514518-503944769.png)

---

## 5. Examples

### 5.1 A simple example

A login endpoint using OAuth2PasswordRequestForm. The token here is a placeholder string so you can focus on the form handling. Notice that sending the same fields as JSON fails because the spec requires form data.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import OAuth2PasswordRequestForm
from fastapi.testclient import TestClient

app = FastAPI()

@app.post("/token")
def login(form_data: OAuth2PasswordRequestForm = Depends()):
    if form_data.username != "priya" or form_data.password != "secret":
        raise HTTPException(status_code=401, detail="Incorrect username or password")
    return {"access_token": f"demo-token-for-{form_data.username}", "token_type": "bearer"}

client = TestClient(app)
print(client.post("/token", data={"username": "priya", "password": "secret"}).json())
print(client.post("/token", json={"username": "priya", "password": "secret"}).status_code)

```

Output:

```text
{'access_token': 'demo-token-for-priya', 'token_type': 'bearer'}
422
```

### 5.2 A slightly bigger example

One get_current_user dependency protecting two endpoints. Printing the OpenAPI schema shows exactly what the docs read to draw the Authorize button and the lock icon on each route.

```python
from fastapi import FastAPI, Depends
from fastapi.security import OAuth2PasswordBearer

app = FastAPI()
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="token")

def get_current_user(token: str = Depends(oauth2_scheme)) -> str:
    return token.removeprefix("demo-token-for-")

@app.get("/profile")
def profile(username: str = Depends(get_current_user)):
    return {"username": username}

@app.get("/orders")
def orders(username: str = Depends(get_current_user)):
    return {"owner": username, "orders": []}

print(app.openapi()["components"]["securitySchemes"])
print(app.openapi()["paths"]["/orders"]["get"]["security"])

```

Output:

```text
{'OAuth2PasswordBearer': {'type': 'oauth2', 'flows': {'password': {'scopes': {}, 'tokenUrl': 'token'}}}}
[{'OAuth2PasswordBearer': []}]
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team building internal developer tooling used the standard password flow so every engineer could test protected endpoints from the auto generated docs during development. Nobody needed a separate frontend or had to paste tokens into curl by hand.

---

## 6. Code Implementation

A complete password flow from login to a protected endpoint. Passwords are stored as bcrypt hashes and never as plain text. Every authentication failure returns 401 with the WWW-Authenticate Bearer header as the spec expects.

```python
import os
from datetime import datetime, timedelta, timezone

import bcrypt
import jwt
from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm

app = FastAPI()
SECRET_KEY = os.getenv("JWT_SECRET", "dev-only-secret-replace-with-32-plus-bytes")
ALGORITHM = "HS256"
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="token")

fake_users_db = {
    "priya": {"username": "priya", "hashed_password": bcrypt.hashpw(b"secret", bcrypt.gensalt())},
}

credentials_error = HTTPException(
    status_code=status.HTTP_401_UNAUTHORIZED,
    detail="Could not validate credentials",
    headers={"WWW-Authenticate": "Bearer"},
)

def authenticate(username: str, password: str):
    user = fake_users_db.get(username)
    if user is None or not bcrypt.checkpw(password.encode("utf8"), user["hashed_password"]):
        return None
    return user

@app.post("/token")
def login(form_data: OAuth2PasswordRequestForm = Depends()):
    user = authenticate(form_data.username, form_data.password)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    expire = datetime.now(timezone.utc) + timedelta(minutes=15)
    token = jwt.encode({"sub": user["username"], "exp": expire}, SECRET_KEY, algorithm=ALGORITHM)
    return {"access_token": token, "token_type": "bearer"}

def get_current_user(token: str = Depends(oauth2_scheme)) -> str:
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except jwt.InvalidTokenError:
        raise credentials_error
    username = payload.get("sub")
    if username not in fake_users_db:
        raise credentials_error
    return username

@app.get("/profile")
def get_profile(username: str = Depends(get_current_user)):
    return {"username": username}

```

---

## 7. Libraries & Ecosystem

- fastapi.security provides OAuth2PasswordBearer and OAuth2PasswordRequestForm.
- python-multipart is required for FastAPI to read the login form.
- PyJWT handles the actual token encoding and decoding.
- A password hashing library such as bcrypt or pwdlib with Argon2. The current FastAPI tutorial uses pwdlib. Older tutorials used passlib which is no longer actively maintained.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Integrates directly with the generated docs which is convenient for testing during development.
- Follows a widely recognised standard that developers who used OAuth2 elsewhere already know.
- Composes naturally with the dependency injection patterns covered earlier in the course.

### 8.2 Limitations

- The client application sees the user's raw password. The OAuth 2.0 Security Best Current Practice (RFC 9700) says the password grant must not be used and OAuth 2.1 drops it. It is acceptable only for first party clients you fully control.
- It does not support third party login or single sign on by itself.
- You still need careful token expiry and refresh handling as covered in the JWT topic.

### 8.3 Alternatives to consider

For third party applications or social login use the authorization code flow with PKCE. FastAPI ships OAuth2AuthorizationCodeBearer to read the resulting tokens but the redirect and consent flow itself comes from an identity provider such as Keycloak Auth0 or Google.

---

## 9. Best Practices

- Reserve the password flow for first party trusted applications that you control.
- Store only password hashes using bcrypt or Argon2. Never store or log plain passwords.
- Return the same Incorrect username or password message for unknown users and wrong passwords so attackers cannot discover valid usernames.
- Keep token issuance and verification consistent with the JWT best practices from the previous topic.

---

## 10. Real Company Usage

The official FastAPI security tutorial and most FastAPI starter projects including the full stack FastAPI template use this password flow pattern.

First party mobile and web applications where the same company controls both client and server can use this flow.

Larger products usually move login to an identity provider with the authorization code flow and keep only token verification inside FastAPI.

---

## 11. Hands-on Project

Here is the full project with a test script. It checks a missing token then a wrong password then a successful login then a protected call and a fake token.

```python
import os
from datetime import datetime, timedelta, timezone

import bcrypt
import jwt
from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm

app = FastAPI()
SECRET_KEY = os.getenv("JWT_SECRET", "dev-only-secret-replace-with-32-plus-bytes")
ALGORITHM = "HS256"
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="token")

fake_users_db = {
    "priya": {"username": "priya", "hashed_password": bcrypt.hashpw(b"secret", bcrypt.gensalt())},
}

credentials_error = HTTPException(
    status_code=status.HTTP_401_UNAUTHORIZED,
    detail="Could not validate credentials",
    headers={"WWW-Authenticate": "Bearer"},
)

def authenticate(username: str, password: str):
    user = fake_users_db.get(username)
    if user is None or not bcrypt.checkpw(password.encode("utf8"), user["hashed_password"]):
        return None
    return user

@app.post("/token")
def login(form_data: OAuth2PasswordRequestForm = Depends()):
    user = authenticate(form_data.username, form_data.password)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    expire = datetime.now(timezone.utc) + timedelta(minutes=15)
    token = jwt.encode({"sub": user["username"], "exp": expire}, SECRET_KEY, algorithm=ALGORITHM)
    return {"access_token": token, "token_type": "bearer"}

def get_current_user(token: str = Depends(oauth2_scheme)) -> str:
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except jwt.InvalidTokenError:
        raise credentials_error
    username = payload.get("sub")
    if username not in fake_users_db:
        raise credentials_error
    return username

@app.get("/profile")
def get_profile(username: str = Depends(get_current_user)):
    return {"username": username}

from fastapi.testclient import TestClient

client = TestClient(app)

r = client.get("/profile")
print(r.status_code, r.json(), r.headers["www-authenticate"])

r = client.post("/token", data={"username": "priya", "password": "wrong"})
print(r.status_code, r.json())

r = client.post("/token", data={"username": "priya", "password": "secret"})
token = r.json()["access_token"]
print(r.status_code, r.json()["token_type"])

r = client.get("/profile", headers={"Authorization": f"Bearer {token}"})
print(r.status_code, r.json())

r = client.get("/profile", headers={"Authorization": "Bearer not-a-real-token"})
print(r.status_code, r.json())

```

Output:

```text
401 {'detail': 'Not authenticated'} Bearer
401 {'detail': 'Incorrect username or password'}
200 bearer
200 {'username': 'priya'}
401 {'detail': 'Could not validate credentials'}
```

Now run the app with uvicorn and open slash docs. Click Authorize and log in with priya and secret. Then call the profile endpoint straight from the docs and see that the token is attached for you.

---

## 12. Production Tips & Debugging

- If the Authorize login fails with 404 check that tokenUrl matches the real login endpoint path.
- If the login endpoint raises an error about forms install python-multipart.
- Treat the password flow as appropriate only for first party clients you control.
- Reuse the JWT best practices from the previous topic such as short expiry and secure secret storage.

> **Common mistake**
> 
> Using the password flow for a third party integration. A third party app should never see a user's raw password. Use the authorization code flow through an identity provider instead.

---

## 13. Summary

The OAuth2 Password Flow is the standard pattern FastAPI security tooling is built around. It plugs directly into the generated docs for convenient testing.

- It fits first party trusted applications and not third party integrations.
- It pairs naturally with JWT as the token format and bcrypt or Argon2 for stored passwords.
- The next topic covers the Bearer Token format itself and the more generic HTTPBearer tool.

