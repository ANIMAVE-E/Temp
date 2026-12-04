# Nested Dependencies

*AI Engineer › FastAPI › Dependency Injection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/nested-dependencies

A dependency can depend on another dependency and FastAPI resolves the whole chain automatically. This topic covers building and understanding these nested dependency chains which FastAPI docs call sub dependencies.

This is how a small focused dependency like reading a token builds up into a larger one like getting the current authenticated user.

![get_token feeding into get_current_user the endpoint receiving the fully resolved user](../images/nested-dependencies/1786055692357-668108637.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had one dependency reading a raw token from a header and a second dependency needing that same token to look up the actual user. Rather than duplicating the token-reading logic inside the user-lookup dependency they simply had get_current_user depend on get_token letting FastAPI resolve the whole chain automatically in the correct order for every request.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Building up a complex piece of logic like resolving the current user from smaller pieces benefits from composition rather than one large function trying to do everything at once.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Nested dependencies let you build complex layered logic from small focused pieces with FastAPI resolving the entire chain automatically.

---

## 2. Core Concepts

### 2.1 A dependency depending on another

A dependency function can itself declare a parameter using Depends wrapping yet another dependency. That inner one is called a sub dependency. There is no limit to how deep the chain can go.

### 2.2 FastAPI resolves the whole chain

FastAPI builds a tree of every dependency an endpoint needs when the app starts. On each request it solves that tree from the leaves up. The deepest dependency runs first and the endpoint runs last. If any layer raises an HTTPException the layers above it and the endpoint never run.

### 2.3 Dependencies used more than once are cached per request

If the same dependency is needed by two different parts of a chain FastAPI calls it only once per request and reuses the result. This cache lasts for one request only. Pass Depends(func, use_cache=False) if you really need a fresh call every time.

### 2.4 Keeping each layer focused

Each dependency in a chain should handle one clear step. Token reading then user lookup then permission checking are kept separate so each can be tested and reused on its own.

| Layer | Responsibility |
|---|---|
| get_token | Read the raw token from a header |
| get_current_user | Look up the user for that token |
| require_admin | Confirm that user has admin role |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building nested dependencies**
> 
> - Write the smallest most focused dependency first like reading a token.
> - Build the next layer depending on that first one via Depends.
> - Keep layering as needed with each one handling one clear step.
> - An endpoint just declares the top of the chain and FastAPI resolves everything beneath it.

![get_token feeding get_current_user that feeds require_admin a genuine layered chain](../images/nested-dependencies/1786055694767-496126512.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Even if two different parts of a chain both need the same dependency FastAPI calls it only once per request.

![The same dependency needed twice in a chain called only once per request by FastAPI](../images/nested-dependencies/1786055696532-43385848.png)

---

## 5. Examples

### 5.1 A simple example

get_current_user depends on get_token so user lookup is built from a smaller focused piece. The endpoint only declares get_current_user.

```python
from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

USERS = {"token-meera": {"username": "meera", "role": "admin"}}

def get_token(authorization: str = Header()):
    if not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Invalid authorization header")
    return authorization.removeprefix("Bearer ")

def get_current_user(token: str = Depends(get_token)):
    user = USERS.get(token)
    if user is None:
        raise HTTPException(status_code=401, detail="Invalid token")
    return user

@app.get("/me")
def read_me(user: dict = Depends(get_current_user)):
    return user

client = TestClient(app)
print(client.get("/me", headers={"Authorization": "Bearer token-meera"}).json())
print(client.get("/me", headers={"Authorization": "token-meera"}).json())
```

```text
{'username': 'meera', 'role': 'admin'}
{'detail': 'Invalid authorization header'}
```

### 5.2 A slightly bigger example

This example proves the per request cache. Both get_language and get_greeting need get_current_user and the endpoint asks for it again. A counter shows it still runs once.

```python
from fastapi import Depends, FastAPI, Header
from fastapi.testclient import TestClient

app = FastAPI()
calls = {"get_current_user": 0}

def get_current_user(x_user: str = Header()):
    calls["get_current_user"] += 1
    return {"username": x_user}

def get_language(user: dict = Depends(get_current_user)):
    return "hi" if user["username"] == "ravi" else "en"

def get_greeting(user: dict = Depends(get_current_user), lang: str = Depends(get_language)):
    word = "Namaste" if lang == "hi" else "Hello"
    return f"{word} {user['username']}"

@app.get("/home")
def home(greeting: str = Depends(get_greeting), user: dict = Depends(get_current_user)):
    return {"greeting": greeting, "user": user["username"]}

client = TestClient(app)
print(client.get("/home", headers={"X-User": "ravi"}).json())
print(calls)
```

```text
{'greeting': 'Namaste ravi', 'user': 'ravi'}
{'get_current_user': 1}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Multi tenant SaaS products often layer their dependencies as get_token then get_current_user then get_current_tenant since every request must be scoped to one customer account. Endpoints declare get_current_tenant and FastAPI resolves the whole chain underneath it. Each layer stays independently testable.

---

## 6. Code Implementation

A three level nested dependency chain resolving down to the current admin user.

```python
from fastapi import Depends, FastAPI, Header, HTTPException

app = FastAPI()

def get_token(authorization: str = Header()):
    if not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Invalid authorization header")
    return authorization.removeprefix("Bearer ")

def get_current_user(token: str = Depends(get_token)):
    if token != "valid-token":
        raise HTTPException(status_code=401, detail="Invalid token")
    return {"username": "priya", "role": "admin"}

def require_admin(user: dict = Depends(get_current_user)):
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="Admin role required")
    return user

@app.get("/admin/dashboard")
def admin_dashboard(user: dict = Depends(require_admin)):
    return {"message": f"Welcome {user['username']}"}
```

---

## 7. Libraries & Ecosystem

- FastAPI Depends supporting arbitrarily deep dependency chains natively.
- FastAPI itself solving the dependency tree per request. Starlette only handles routing and the request object and has no dependency system.
- app.dependency_overrides which lets tests replace any single layer in a chain such as get_current_user with a fake user.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Builds complex logic from small independently understandable and testable pieces.
- Avoids repeated work since a shared dependency in a chain is only called once per request.
- Keeps each layer focused on one clear responsibility easier to reason about.

### 8.2 Limitations

- A very deep chain can become harder to trace mentally without good naming.
- Debugging a failure requires knowing which layer in the chain raised it.
- Nesting logic that is simple enough to write directly adds unnecessary indirection.

### 8.3 Alternatives to consider

For simple single step logic one flat dependency is clearer than building a multi level chain.

---

## 9. Best Practices

- Keep each layer in a chain focused on exactly one clear step.
- Name each dependency clearly enough that the chain reads almost like a sentence.
- Test each layer independently since nested dependencies compose cleanly for unit testing.

---

## 10. Real Company Usage

The FastAPI security tutorial builds exactly this kind of chain. get_current_active_user depends on get_current_user which depends on oauth2_scheme to read the token.

Multi tenant platforms commonly extend the chain with a tenant resolution layer.

Teams with strong testing practices like nested dependencies because each layer can be overridden on its own with app.dependency_overrides.

---

## 11. Hands-on Project

Here is a small multi tenant project API. get_token feeds get_current_user. Both get_current_tenant and require_admin build on an Annotated alias called CurrentUser. TestClient runs five requests.

```python
from typing import Annotated

from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

USERS = {
    "token-priya": {"username": "priya", "role": "admin", "tenant_id": "acme"},
    "token-arjun": {"username": "arjun", "role": "member", "tenant_id": "acme"},
}
TENANTS = {"acme": {"id": "acme", "plan": "pro"}}

def get_token(authorization: Annotated[str, Header()]):
    if not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Invalid authorization header")
    return authorization.removeprefix("Bearer ")

def get_current_user(token: Annotated[str, Depends(get_token)]):
    user = USERS.get(token)
    if user is None:
        raise HTTPException(status_code=401, detail="Invalid token")
    return user

CurrentUser = Annotated[dict, Depends(get_current_user)]

def get_current_tenant(user: CurrentUser):
    return TENANTS[user["tenant_id"]]

def require_admin(user: CurrentUser):
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="Admin role required")
    return user

@app.get("/projects")
def list_projects(user: CurrentUser, tenant: Annotated[dict, Depends(get_current_tenant)]):
    return {"user": user["username"], "tenant": tenant["id"], "projects": []}

@app.delete("/projects/{project_id}")
def delete_project(project_id: int, admin: Annotated[dict, Depends(require_admin)], tenant: Annotated[dict, Depends(get_current_tenant)]):
    return {"deleted": project_id, "tenant": tenant["id"], "by": admin["username"]}

client = TestClient(app)
cases = [
    ("GET", "/projects", {}),
    ("GET", "/projects", {"Authorization": "token-priya"}),
    ("GET", "/projects", {"Authorization": "Bearer token-arjun"}),
    ("DELETE", "/projects/3", {"Authorization": "Bearer token-arjun"}),
    ("DELETE", "/projects/3", {"Authorization": "Bearer token-priya"}),
]
for method, url, headers in cases:
    r = client.request(method, url, headers=headers)
    body = r.json()
    print(r.status_code, body if r.status_code != 422 else body["detail"][0]["type"])
```

Running the file prints this. The first request has no Authorization header at all so FastAPI rejects it with a 422 missing error before get_token runs. The second has the header but no Bearer prefix and gets the 401 from get_token. Arjun can list projects but the 403 from require_admin stops him deleting one.

```text
422 missing
401 {'detail': 'Invalid authorization header'}
200 {'user': 'arjun', 'tenant': 'acme', 'projects': []}
403 {'detail': 'Admin role required'}
200 {'deleted': 3, 'tenant': 'acme', 'by': 'priya'}
```

---

## 12. Production Tips & Debugging

- When debugging a failure in a nested chain read the error detail first since it usually names the exact layer that raised it.
- A missing required header gives a 422 not a 401. Use Header(default=None) and raise your own 401 inside the dependency if clients expect 401 in that case.
- Keep layer names descriptive. get_token get_current_user require_admin read clearly on their own.
- Test each layer of a chain in isolation rather than only testing the full endpoint end to end.

> **Common mistake**
> 
> Building one large dependency function trying to read the token look up the user and check permissions all in one step instead of layering three small independently testable dependencies.

---

## 13. Summary

A dependency can depend on other dependencies with FastAPI resolving the entire chain automatically for every request.

- This builds complex logic from small focused independently testable pieces.
- A dependency shared across a chain is called only once per request unless use_cache=False is set.
- The next topic covers Yield Dependencies for dependencies needing cleanup after a request finishes.

