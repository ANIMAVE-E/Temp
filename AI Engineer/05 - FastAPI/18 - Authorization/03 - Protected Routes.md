# Protected Routes

*AI Engineer › FastAPI › Authorization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/protected-routes

Module 17 covered authentication which finds out who is calling. The previous two topics covered roles and permissions which decide what that caller may do. This topic puts the two layers together into one pattern that protects whole groups of routes at once.

The key tool is a router level dependency from the Global Dependencies topic. When the check sits on the router every route registered on it is protected including routes someone adds next month.

![get_current_user feeding into require_permission protecting the endpoint fully](../images/protected-routes/1786057766117-622145069.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an internal admin panel for a food delivery app wrote correct login and role checks but added them by hand to each endpoint. A new developer added `GET /admin/payouts/export` and forgot the role check. For two weeks any logged in delivery partner could download every restaurant payout file. After the incident they moved the admin check onto the admin router itself. Now any endpoint on that router is protected whether or not its author remembers.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Relying on every developer to add both checks to every new endpoint is fragile. One missed line exposes data. Broken access control is ranked first in the OWASP Top 10 list of web application risks because this kind of mistake is so common.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Putting authentication and authorization into one dependency chain on the router makes protection the default. Developers have to do something deliberate to make a route public instead of something deliberate to make it safe.

---

## 2. Core Concepts

### 2.1 Layering authentication then authorization

A nested dependency chain from the Dependency Injection module expresses the order naturally. `get_current_user` reads and checks the token and returns the user. `require_admin` depends on `get_current_user` and checks the role. FastAPI always resolves the inner dependency first so authorization never runs without a known user.

### 2.2 Router level protection

`APIRouter(prefix="/admin", dependencies=[Depends(require_admin)])` runs the check before every route on that router. A common layout has three routers. A public router with no checks and a user router that needs a valid login and an admin router that needs the admin role. If an endpoint also needs the user object it can declare `Depends(get_current_user)` again. FastAPI caches a dependency within one request so the token is still checked only once.

### 2.3 Consistent error responses

Return 401 Unauthorized when the caller is not logged in or the token is invalid and include the header `WWW-Authenticate: Bearer`. Return 403 Forbidden when the caller is known but lacks the role or permission. Clients act on the difference. A 401 means log in again and a 403 means asking again will not help.

### 2.4 Auditing protected routes

With protection on routers you can review security by reading a handful of router definitions. FastAPI also records every security scheme a route uses in its OpenAPI schema. A short script can read `app.openapi()` and list every route that has no security at all which the hands-on project builds.

| Layer | Failure Response |
|---|---|
| Authentication | 401 with WWW-Authenticate when there is no token or the token is invalid |
| Authorization | 403 when the user is known but lacks the role or permission |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a protected route pattern**
> 
> - Build `get_current_user` that validates the token and returns the user or raises 401.
> - Build role or permission checks that depend on `get_current_user` and raise 403.
> - Create separate routers for public and logged in and admin routes.
> - Attach the right check to each router with `dependencies=[...]`.
> - Add extra per route checks only where one endpoint needs more than its router.

![Authenticated checked first then authorized only then the endpoint logic running](../images/protected-routes/1786057768237-876166378.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A router with a shared dependency protects every route registered on it with no extra code per endpoint.

![A router with a shared dependency every route protected automatically](../images/protected-routes/1786057769923-634728654.png)

In bigger apps each router lives in its own file such as `routers/admin.py`. The protection is visible in one line at the top of that file. Code reviewers then mainly need to check one thing for a new endpoint. They check which router it was added to.

---

## 5. Examples

### 5.1 A simple example

A single endpoint protected by the full chain. The test calls it with no token and with a bad token and with an editor token and with an admin token.

```python
from fastapi import Depends, FastAPI, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from fastapi.testclient import TestClient

app = FastAPI()
bearer_scheme = HTTPBearer()

fake_tokens = {"token-priya": "priya", "token-arjun": "arjun"}
fake_users = {"priya": {"role": "admin"}, "arjun": {"role": "editor"}}


def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Invalid token", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}


def require_admin(user: dict = Depends(get_current_user)) -> dict:
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="Admin role required")
    return user


@app.get("/admin/stats")
def admin_stats(user: dict = Depends(require_admin)):
    return {"signups_today": 42, "viewer": user["username"]}


client = TestClient(app)
print(client.get("/admin/stats").status_code)
print(client.get("/admin/stats", headers={"Authorization": "Bearer wrong"}).status_code)
print(client.get("/admin/stats", headers={"Authorization": "Bearer token-arjun"}).json())
print(client.get("/admin/stats", headers={"Authorization": "Bearer token-priya"}).json())

```

Output:

```text
401
401
{'detail': 'Admin role required'}
{'signups_today': 42, 'viewer': 'priya'}
```

### 5.2 A slightly bigger example

Three routers with different levels of protection plus one admin route that needs an extra permission on top of the admin role.

```python
from fastapi import APIRouter, Depends, FastAPI, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from fastapi.testclient import TestClient

bearer_scheme = HTTPBearer()
fake_tokens = {"token-priya": "priya", "token-arjun": "arjun"}
fake_users = {
    "priya": {"role": "admin", "permissions": {"refunds:write"}},
    "arjun": {"role": "editor", "permissions": set()},
}


def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Invalid token", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}


def require_admin(user: dict = Depends(get_current_user)) -> dict:
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="Admin role required")
    return user


def require_permission(permission: str):
    def checker(user: dict = Depends(get_current_user)) -> dict:
        if permission not in user["permissions"]:
            raise HTTPException(status_code=403, detail=f"Requires {permission}")
        return user
    return checker


public_router = APIRouter(prefix="/public")
user_router = APIRouter(prefix="/me", dependencies=[Depends(get_current_user)])
admin_router = APIRouter(prefix="/admin", dependencies=[Depends(require_admin)])


@public_router.get("/health")
def health():
    return {"status": "ok"}


@user_router.get("/profile")
def profile(user: dict = Depends(get_current_user)):
    return {"username": user["username"], "role": user["role"]}


@admin_router.get("/users")
def list_users():
    return {"users": list(fake_users)}


@admin_router.post("/refunds", dependencies=[Depends(require_permission("refunds:write"))])
def issue_refund():
    return {"refund": "queued"}


app = FastAPI()
app.include_router(public_router)
app.include_router(user_router)
app.include_router(admin_router)

client = TestClient(app)
arjun = {"Authorization": "Bearer token-arjun"}
priya = {"Authorization": "Bearer token-priya"}
print("GET  /public/health no token", client.get("/public/health").status_code)
print("GET  /me/profile    no token", client.get("/me/profile").status_code)
print("GET  /me/profile    arjun   ", client.get("/me/profile", headers=arjun).json())
print("GET  /admin/users   arjun   ", client.get("/admin/users", headers=arjun).status_code)
print("GET  /admin/users   priya   ", client.get("/admin/users", headers=priya).status_code)
print("POST /admin/refunds priya   ", client.post("/admin/refunds", headers=priya).json())

```

Output:

```text
GET  /public/health no token 200
GET  /me/profile    no token 401
GET  /me/profile    arjun    {'username': 'arjun', 'role': 'editor'}
GET  /admin/users   arjun    403
GET  /admin/users   priya    200
POST /admin/refunds priya    {'refund': 'queued'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The OWASP Top 10 for 2021 moved Broken Access Control to the number one position after it was found in a large share of tested applications. A common fix that security reviewers recommend is deny by default. Every route is protected unless it is explicitly listed as public. Router level dependencies give FastAPI projects exactly that structure.

---

## 6. Code Implementation

An admin router protected by a real JWT check using PyJWT as covered in the JWT Authentication topic. Every route on the router needs a valid token for a user with the admin role.

```python
from datetime import datetime, timedelta, timezone

import jwt
from fastapi import APIRouter, Depends, FastAPI, HTTPException
from fastapi.security import OAuth2PasswordBearer

SECRET_KEY = "change-me-and-load-from-env-in-production"
ALGORITHM = "HS256"

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/token")
fake_users = {"priya": {"role": "admin"}, "arjun": {"role": "editor"}}


def create_access_token(username: str) -> str:
    expire = datetime.now(timezone.utc) + timedelta(minutes=30)
    return jwt.encode({"sub": username, "exp": expire}, SECRET_KEY, algorithm=ALGORITHM)


def get_current_user(token: str = Depends(oauth2_scheme)) -> dict:
    unauthorized = HTTPException(
        status_code=401,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except jwt.InvalidTokenError:
        raise unauthorized
    user = fake_users.get(payload.get("sub"))
    if user is None:
        raise unauthorized
    return {"username": payload["sub"], **user}


def require_admin(user: dict = Depends(get_current_user)) -> dict:
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="Admin role required")
    return user


admin_router = APIRouter(prefix="/admin", dependencies=[Depends(require_admin)])


@admin_router.get("/users")
def list_users():
    return {"users": list(fake_users)}


@admin_router.delete("/users/{username}")
def delete_user(username: str):
    return {"message": f"{username} deleted"}


app = FastAPI()
app.include_router(admin_router)

```

`create_access_token` would normally be called by the login endpoint from the OAuth2 Password Flow topic. Load `SECRET_KEY` from an environment variable in real projects and never commit it.

---

## 7. Libraries & Ecosystem

- FastAPI APIRouter with its dependencies argument for router level protection.
- FastAPI security classes OAuth2PasswordBearer and HTTPBearer which read the token and mark routes as secured in the OpenAPI docs.
- PyJWT for creating and verifying JSON Web Tokens.
- Policy engines such as Casbin or Open Policy Agent for very complex authorization rules.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Every route on a protected router is covered without per endpoint discipline.
- Security review becomes reading a few router definitions instead of every endpoint.
- 401 and 403 responses stay consistent across the whole protected surface.

### 8.2 Limitations

- An endpoint that needs a stricter check still needs its own extra dependency.
- Moving an existing app to this structure takes careful migration and testing.
- A route added to the wrong router is still exposed so reviews and tests are still needed.
- Role checks do not cover ownership rules such as a user editing only their own orders. Those need checks inside the endpoint.

### 8.3 Alternatives to consider

When routes need very different permissions keep only authentication at the router level and put the specific permission check on each endpoint. You can also add `dependencies=[Depends(get_current_user)]` to `FastAPI()` itself so the whole app requires login and then mount public routes on a separate app or handle them explicitly.

---

## 9. Best Practices

- Make protection the default by putting checks on routers or the app.
- Keep public routes in a clearly named public router so they are easy to review.
- Return 401 with WWW-Authenticate for login problems and 403 for permission problems.
- Add a test that lists every route without security and fails if it is not on an approved public list.
- Check object ownership inside the endpoint as well when users may only access their own data.

---

## 10. Real Company Usage

OWASP lists Broken Access Control as the top web application risk and recommends deny by default access control.

Admin panels in most production apps sit under one prefix with one shared protection rule which makes them easy to audit.

Many teams add an automated test that walks the OpenAPI schema and fails the build when an unapproved public route appears.

---

## 11. Hands-on Project

Build an app with three routers and then write a small audit that lists each route as protected or PUBLIC. One endpoint `/reports/export` was added straight to the app by mistake. The audit catches it.

```python
from fastapi import APIRouter, Depends, FastAPI, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

bearer_scheme = HTTPBearer()
fake_tokens = {"token-priya": "priya", "token-arjun": "arjun"}
fake_users = {"priya": {"role": "admin"}, "arjun": {"role": "editor"}}


def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Invalid token", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}


def require_admin(user: dict = Depends(get_current_user)) -> dict:
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="Admin role required")
    return user


public_router = APIRouter(prefix="/public")
user_router = APIRouter(prefix="/me", dependencies=[Depends(get_current_user)])
admin_router = APIRouter(prefix="/admin", dependencies=[Depends(require_admin)])


@public_router.get("/health")
def health():
    return {"status": "ok"}


@user_router.get("/profile")
def profile(user: dict = Depends(get_current_user)):
    return {"username": user["username"], "role": user["role"]}


@admin_router.get("/users")
def list_users():
    return {"users": list(fake_users)}


app = FastAPI()
app.include_router(public_router)
app.include_router(user_router)
app.include_router(admin_router)


@app.get("/reports/export")
def export_reports():
    return {"rows": 5000}


def audit_routes(app: FastAPI) -> None:
    for path, operations in app.openapi()["paths"].items():
        for method, operation in operations.items():
            status = "protected" if operation.get("security") else "PUBLIC"
            print(f"{method.upper():6} {path:16} {status}")


audit_routes(app)

```

Output:

```text
GET    /public/health   PUBLIC
GET    /me/profile      protected
GET    /admin/users     protected
GET    /reports/export  PUBLIC
```

Now fix the bug by moving `export_reports` onto `admin_router` and run the audit again. Then turn the audit into a pytest test that fails whenever a PUBLIC route is not in an allow list such as `{"/public/health"}`.

---

## 12. Production Tips & Debugging

- If a new endpoint is unexpectedly open check which router it is registered on.
- If every protected route returns 401 check that the client sends `Authorization: Bearer <token>` with exactly one space.
- If a route shows no lock icon in /docs it has no security dependency and is probably public.
- Run the route audit in CI so an unprotected route cannot reach production unnoticed.

> **Common mistake**
> 
> Adding a new admin endpoint with `@app.get` instead of `@admin_router.get`. It is not on the protected router so it ships without any authentication or role check.

---

## 13. Summary

Protected routes combine authentication and authorization in one dependency chain and apply it at the router level so protection is the default.

- get_current_user returns 401 and role or permission checks return 403.
- Public and user and admin routers make the access level of each route obvious.
- An OpenAPI based audit catches routes that were left public by mistake.
- This completes Module 18. The next module covers Async Programming and starts with the async keyword.

