# Reusable Dependencies

*AI Engineer › FastAPI › Dependency Injection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/reusable-dependencies

The previous topic showed a dependency reused across two endpoints in one file. This topic covers organising dependencies so they stay reusable across a much larger codebase with many files and routers.

A dedicated dependencies module and configurable class based dependencies are the two main tools for this. Annotated aliases from the previous topic make the shared pieces short to use.

![A shared dependencies module reused across many routers one source of truth per rule](../images/reusable-dependencies/1786055639373-361665913.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A growing team found their authentication dependency defined separately in three different route files. Each copy had drifted slightly as different developers touched them. Moving it into one shared dependencies.py module imported everywhere fixed the drift for good. Every router now used the exact same function.

### 1.2 The business problem

> 💡 **The business problem**
> 
> As a codebase grows across many files dependencies defined locally in each one tend to drift apart even when they were meant to represent the exact same rule.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A dedicated shared location for dependencies keeps them reusable and consistent across an entire growing codebase.

---

## 2. Core Concepts

### 2.1 A shared dependencies module

Placing dependency functions in their own file like dependencies.py gives every router a single consistent place to import them from. The FastAPI bigger applications tutorial uses exactly this layout with an app package that holds dependencies.py and a routers folder.

### 2.2 Class-based dependencies

Depends accepts any callable. An instance of a class that defines a __call__ method is callable so it works as a dependency. FastAPI reads the parameters of __call__ such as a Header or Query and fills them from each request. The __init__ method is where you pass configuration once when you create the instance.

### 2.3 Configuring a dependency instance

The same class can be instantiated many times with different arguments. RoleChecker({"admin"}) and RoleChecker({"admin", "editor"}) are two separate pre configured dependencies built from one tested implementation.

### 2.4 Organizing by domain

Larger codebases commonly split dependencies by domain auth-related pagination-related and so on rather than one enormous shared file.

| Pattern | Fits |
|---|---|
| Plain function dependency | Simple fixed logic |
| Class with __call__ used as an instance | Same logic needing configuration per use |
| Annotated alias like CurrentUsername | A dependency used in many places with the same type |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow organising reusable dependencies**
> 
> - Spot a dependency needed across multiple files or routers.
> - Move it into a shared well named dependencies module.
> - Export an Annotated alias for it and import that everywhere.
> - Use a class based dependency if it needs per use configuration.

![A shared dependencies module imported by router one and router two keeping both consistent](../images/reusable-dependencies/1786055643302-593699679.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A class based dependency created once with its settings and passed to Depends gives you a reusable but configurable building block.

![A class with a call method wrapped in Depends as an instance a configurable and reusable dependency](../images/reusable-dependencies/1786055641581-78436226.png)

---

## 5. Examples

### 5.1 A simple example

A shared token dependency lives in app/dependencies.py. Two routers in separate files import the same Annotated alias. The layout looks like this.

```text
app/
  __init__.py
  dependencies.py
  main.py
  routers/
    __init__.py
    orders.py
    profile.py
```

app/dependencies.py holds the shared rule and an alias for it.

```python
from typing import Annotated

from fastapi import Depends, Header, HTTPException

TOKENS = {"token-asha": "asha", "token-vikram": "vikram"}

def get_username(x_token: str = Header()):
    if x_token not in TOKENS:
        raise HTTPException(status_code=401, detail="Invalid token")
    return TOKENS[x_token]

CurrentUsername = Annotated[str, Depends(get_username)]
```

app/routers/orders.py imports the alias. app/routers/profile.py does the same with its own endpoint.

```python
from fastapi import APIRouter

from app.dependencies import CurrentUsername

router = APIRouter(prefix="/orders")

@router.get("/")
def my_orders(username: CurrentUsername):
    return {"user": username, "orders": []}
```

app/main.py only wires the routers together.

```python
from fastapi import FastAPI

from app.routers import orders, profile

app = FastAPI()
app.include_router(orders.router)
app.include_router(profile.router)
```

Calling /orders/ with X-Token token-asha returns {'user': 'asha', 'orders': []}. A wrong token on either router returns the same 401 because both use one function.

### 5.2 A slightly bigger example

A class based RoleChecker takes a set of allowed roles. One instance allows only admins to delete articles. Another lets admins and editors edit them.

```python
from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

class RoleChecker:
    def __init__(self, allowed_roles: set[str]):
        self.allowed_roles = allowed_roles

    def __call__(self, x_user_role: str = Header()):
        if x_user_role not in self.allowed_roles:
            raise HTTPException(status_code=403, detail=f"Role {x_user_role} is not allowed")
        return x_user_role

admin_only = RoleChecker({"admin"})
staff = RoleChecker({"admin", "editor"})

@app.delete("/articles/{article_id}")
def delete_article(article_id: int, role: str = Depends(admin_only)):
    return {"deleted": article_id, "by": role}

@app.put("/articles/{article_id}")
def edit_article(article_id: int, role: str = Depends(staff)):
    return {"edited": article_id, "by": role}

client = TestClient(app)
print(client.put("/articles/7", headers={"X-User-Role": "editor"}).json())
r = client.delete("/articles/7", headers={"X-User-Role": "editor"})
print(r.status_code, r.json())
print(client.delete("/articles/7", headers={"X-User-Role": "admin"}).json())
```

```text
{'edited': 7, 'by': 'editor'}
403 {'detail': 'Role editor is not allowed'}
{'deleted': 7, 'by': 'admin'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common pattern is a PermissionChecker class created with a permission string such as orders:write or orders:read for each endpoint. One well tested class then covers every distinct permission check across the API instead of a new function for each one. FastAPI also has a built in variant of this idea with Security and OAuth2 scopes.

---

## 6. Code Implementation

A class based configurable dependency for role checking. The role comes from an X-User-Role header to keep the example short.

```python
from fastapi import Depends, FastAPI, Header, HTTPException

app = FastAPI()

class RoleChecker:
    def __init__(self, required_role: str):
        self.required_role = required_role

    def __call__(self, x_user_role: str = Header()):
        if x_user_role != self.required_role:
            raise HTTPException(status_code=403, detail=f"Requires {self.required_role} role")
        return True

require_admin = RoleChecker("admin")

@app.get("/admin/dashboard")
def admin_dashboard(authorized: bool = Depends(require_admin)):
    return {"message": "Welcome admin"}
```

---

## 7. Libraries & Ecosystem

- FastAPI Depends working the same way whether given a plain function or a callable class instance.
- Python classes with a __call__ method as the mechanism behind configurable reusable dependencies.
- APIRouter and include_router for splitting endpoints into files that share one dependencies module.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps shared logic consistent across a large multi file codebase.
- Class based dependencies let one implementation cover many configured cases.
- Well organised dependencies make it easy for new team members to find and reuse existing logic.

### 8.2 Limitations

- A poorly organised dependencies module can still become a large file that is hard to navigate.
- Class based dependencies add a small amount of extra ceremony over a plain function.
- Splitting dependencies into too many tiny files makes them harder to discover which is the opposite problem.

### 8.3 Alternatives to consider

For a small application a single dependencies.py file is often enough. Split it by domain such as auth.py and pagination.py only once the codebase actually grows large.

---

## 9. Best Practices

- Extract shared dependencies into a dedicated module as soon as more than one file needs them.
- Export Annotated aliases so callers do not repeat Depends(...) and the type every time.
- Reach for a class based dependency when configuration per use case is needed.
- Organise dependencies by domain once a single shared file starts feeling too large.

---

## 10. Real Company Usage

The FastAPI documentation chapter on bigger applications recommends an app package with a dependencies module and a routers folder. Many open source FastAPI templates follow the same structure.

Role and permission checks are commonly written as class based dependencies so many configured variants come from one implementation.

Teams running several FastAPI services often move shared dependencies such as auth into a small internal Python package that every service installs.

---

## 11. Hands-on Project

Here is a support desk API with two routers. A configurable RoleChecker protects them and a configurable Paginator caps page size differently on each router. TestClient checks the result.

```python
from typing import Annotated

from fastapi import APIRouter, Depends, FastAPI, Header, HTTPException, Query
from fastapi.testclient import TestClient

class RoleChecker:
    def __init__(self, allowed_roles: set[str]):
        self.allowed_roles = allowed_roles

    def __call__(self, x_user_role: str = Header()):
        if x_user_role not in self.allowed_roles:
            raise HTTPException(status_code=403, detail=f"Role {x_user_role} is not allowed")
        return x_user_role

class Paginator:
    def __init__(self, max_limit: int):
        self.max_limit = max_limit

    def __call__(self, skip: int = 0, limit: Annotated[int, Query(ge=1)] = 10):
        return {"skip": skip, "limit": min(limit, self.max_limit)}

admin_only = RoleChecker({"admin"})
any_staff = RoleChecker({"admin", "support"})
small_pages = Paginator(max_limit=20)
large_pages = Paginator(max_limit=200)

tickets = APIRouter(prefix="/tickets")
audit = APIRouter(prefix="/audit")

@tickets.get("/")
def list_tickets(role: Annotated[str, Depends(any_staff)], page: Annotated[dict, Depends(small_pages)]):
    return {"role": role, "page": page}

@audit.get("/")
def list_audit_logs(role: Annotated[str, Depends(admin_only)], page: Annotated[dict, Depends(large_pages)]):
    return {"role": role, "page": page}

app = FastAPI()
app.include_router(tickets)
app.include_router(audit)

client = TestClient(app)
print(client.get("/tickets/?limit=100", headers={"X-User-Role": "support"}).json())
print(client.get("/audit/?limit=100", headers={"X-User-Role": "admin"}).json())
r = client.get("/audit/", headers={"X-User-Role": "support"})
print(r.status_code, r.json())
```

Running the file prints this. The tickets router caps limit at 20 while the audit router allows up to 200. A support user is blocked from the audit logs by the admin_only instance.

```text
{'role': 'support', 'page': {'skip': 0, 'limit': 20}}
{'role': 'admin', 'page': {'skip': 0, 'limit': 100}}
403 {'detail': 'Role support is not allowed'}
```

---

## 12. Production Tips & Debugging

- If the same dependency logic exists in slightly different forms in multiple files consolidate it into one shared module.
- Prefer class based dependencies over near duplicate functions when the only real difference is configuration.
- Never trust a role sent by the client in a real app. Read it from the verified user instead which the next topic builds with nested dependencies.
- Review a growing dependencies module now and then and split it by domain once it becomes unwieldy.

> **Common mistake**
> 
> Passing the class itself instead of an instance like Depends(RoleChecker). FastAPI then treats the __init__ parameters as request parameters and expects allowed_roles from the client. Create the instance first with RoleChecker({"admin"}) and pass that.

---

## 13. Summary

Organising dependencies into a shared module and using class based dependencies for configurable logic keeps them reusable across a growing codebase.

- A shared dependencies module prevents the same logic drifting apart across files.
- Class-based dependencies let one implementation cover many configured variants.
- The next topic covers Nested Dependencies dependencies that themselves depend on other dependencies.

