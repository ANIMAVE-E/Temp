# Permission-Based Access

*AI Engineer › FastAPI › Authorization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/permission-based-access

Role based access groups permissions loosely under a single label. Permission based access goes finer. It checks specific individual actions like orders:write directly.

This fits systems where access needs do not map cleanly onto a small handful of roles. It builds directly on the RequireRole dependency from the previous topic.

![A user with several permissions one specific permission required checked individually not by role](../images/permission-based-access/1786057711066-857538277.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An e-commerce team's three roles started straining. They needed one user who could view financial reports but not edit orders. Another needed to edit orders but never see financial data. The existing roles could not express these combinations cleanly. Moving to individual permissions let them grant exactly the access each person needed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A small fixed set of roles cannot express every real combination of access an organisation needs especially as it grows.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Permission based access checks specific individual actions directly. It offers finer control than a role alone can express.

---

## 2. Core Concepts

### 2.1 A permission as a specific action

A permission names one specific action. A common convention is resource:action such as orders:read orders:write or reports:read. This is different from a broad role label like editor.

### 2.2 Assigning permissions to a user

A user can hold any combination of permissions. They are not limited to whatever one fixed role would bundle together.

### 2.3 Roles as permission bundles

Roles and permissions are not mutually exclusive. A role can serve as a named bundle that grants several permissions at once. The user's effective permissions are the union of their roles' permissions plus any extra grants.

### 2.4 Checking a permission as a dependency

The same dependency pattern from role checking applies here. You check for a specific permission string instead of a role name.

| Approach | Granularity |
|---|---|
| Role-based | Coarse one label per user |
| Permission-based | Fine a specific list of allowed actions |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow enforcing permission-based access**
> 
> - Define specific meaningful permission strings for each distinct action.
> - Assign a combination of permissions to each user directly or through role bundles.
> - Build a dependency that checks for the required permissions.
> - Apply it to every endpoint that needs those exact permissions.

![A role being coarse one label per user a permission being fine a specific list of allowed actions](../images/permission-based-access/1786057713034-313649297.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A role can serve as a convenient bundle that grants several specific permissions together. It does not have to compete with permissions as a separate concept.

![An editor role granting a bundle of permissions articles write and articles read together](../images/permission-based-access/1786057714667-458271145.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint requiring the orders:write permission. As in the previous topic get_current_user is a small Bearer token stand in for the JWT verification you built in Module 17.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

app = FastAPI()
bearer_scheme = HTTPBearer()

fake_tokens = {"token-priya": "priya", "token-arjun": "arjun"}
fake_users = {
    "priya": {"permissions": {"orders:write", "orders:read", "reports:read"}},
    "arjun": {"permissions": {"orders:read"}},
}

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Not authenticated", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}

class RequirePermission:
    def __init__(self, permission: str):
        self.permission = permission

    def __call__(self, user: dict = Depends(get_current_user)) -> dict:
        if self.permission not in user["permissions"]:
            raise HTTPException(status_code=403, detail=f"Requires {self.permission} permission")
        return user

@app.post("/orders")
def create_order(user: dict = Depends(RequirePermission("orders:write"))):
    return {"message": f"Order created by {user['username']}"}

```

Calling POST slash orders with token-priya returns Order created by priya. With token-arjun it returns 403 Requires orders:write permission.

### 5.2 A slightly bigger example

Roles as bundles plus custom grants. Kavya works in support but has also been trusted with refunds. Her effective permissions combine the support bundle with one extra permission that no single role would give her.

```python
ROLE_PERMISSIONS = {
    "support": {"orders:read", "customers:read"},
    "finance": {"reports:read", "refunds:write"},
}

users = {
    "kavya": {"roles": ["support"], "extra_permissions": {"refunds:write"}},
    "rahul": {"roles": ["finance"], "extra_permissions": set()},
}

def effective_permissions(user: dict) -> set[str]:
    permissions = set(user["extra_permissions"])
    for role in user["roles"]:
        permissions |= ROLE_PERMISSIONS[role]
    return permissions

for name, user in users.items():
    print(name, sorted(effective_permissions(user)))

print("kavya can refund:", "refunds:write" in effective_permissions(users["kavya"]))
print("rahul can read orders:", "orders:read" in effective_permissions(users["rahul"]))

```

Output:

```text
kavya ['customers:read', 'orders:read', 'refunds:write']
rahul ['refunds:write', 'reports:read']
kavya can refund: True
rahul can read orders: False
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An enterprise platform modelled access entirely as individual permissions. Roles existed only as named bundles of them. Administrators could grant or revoke one specific permission for a user without touching anything else that user was allowed to do.

---

## 6. Code Implementation

A reusable RequirePermissions dependency that accepts one or more required permissions. The user must hold all of them. The error message names exactly which ones are missing which makes debugging much easier.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

app = FastAPI()
bearer_scheme = HTTPBearer()

fake_tokens = {"token-priya": "priya", "token-arjun": "arjun"}
fake_users = {
    "priya": {"permissions": {"orders:write", "orders:read", "reports:read"}},
    "arjun": {"permissions": {"orders:read"}},
}

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Not authenticated", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}

class RequirePermissions:
    def __init__(self, *required: str):
        self.required = set(required)

    def __call__(self, user: dict = Depends(get_current_user)) -> dict:
        missing = self.required - user["permissions"]
        if missing:
            raise HTTPException(status_code=403, detail=f"Missing permissions: {', '.join(sorted(missing))}")
        return user

@app.get("/orders")
def list_orders(user: dict = Depends(RequirePermissions("orders:read"))):
    return {"orders": [101, 102]}

@app.post("/orders")
def create_order(user: dict = Depends(RequirePermissions("orders:write"))):
    return {"message": f"Order created by {user['username']}"}

@app.get("/reports/orders")
def order_report(user: dict = Depends(RequirePermissions("orders:read", "reports:read"))):
    return {"report": "daily order totals"}

```

---

## 7. Libraries & Ecosystem

- FastAPI Depends is the same mechanism as role checking applied to permission strings.
- FastAPI also has built in OAuth2 scopes through Security and SecurityScopes. Scopes are permission strings carried in the token and shown in the docs Authorize dialog.
- Database models usually store permissions in a separate table linked to users and roles.
- Policy libraries such as Casbin and Oso help once rules depend on resource ownership or other attributes.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Expresses precise combinations of access that a fixed role set cannot capture.
- Individual permissions can be granted or revoked without disturbing everything else a user can do.
- Roles can still exist as convenient bundles without losing this finer control.

### 8.2 Limitations

- Managing many individual permissions adds more administrative work than a small role set.
- Without careful naming a large permission list becomes hard to reason about.
- Overly fine grained permissions add needless complexity to a simple application.

### 8.3 Alternatives to consider

For a simple application with only a handful of clear access levels role based access from the previous topic stays simpler and easier to manage.

---

## 9. Best Practices

- Name permissions consistently as resource:action.
- Use roles as convenient bundles of permissions rather than abandoning roles entirely.
- Load effective permissions once per request in get_current_user instead of querying per check.
- Move to permission based access once role based access stops fitting real needs.

---

## 10. Real Company Usage

AWS IAM is a well known example. Policies list individual actions such as s3:GetObject and are attached to users groups or roles.

Google Cloud IAM works the same way. Predefined roles are bundles of permissions such as storage.objects.get and you can create custom roles from individual permissions.

Many B2B SaaS products let customer admins build custom roles from a list of individual permissions.

---

## 11. Hands-on Project

Here is the full project with the RequirePermissions dependency from section 6 and a TestClient script that checks each user against each endpoint.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

app = FastAPI()
bearer_scheme = HTTPBearer()

fake_tokens = {"token-priya": "priya", "token-arjun": "arjun"}
fake_users = {
    "priya": {"permissions": {"orders:write", "orders:read", "reports:read"}},
    "arjun": {"permissions": {"orders:read"}},
}

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Not authenticated", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}

class RequirePermissions:
    def __init__(self, *required: str):
        self.required = set(required)

    def __call__(self, user: dict = Depends(get_current_user)) -> dict:
        missing = self.required - user["permissions"]
        if missing:
            raise HTTPException(status_code=403, detail=f"Missing permissions: {', '.join(sorted(missing))}")
        return user

@app.get("/orders")
def list_orders(user: dict = Depends(RequirePermissions("orders:read"))):
    return {"orders": [101, 102]}

@app.post("/orders")
def create_order(user: dict = Depends(RequirePermissions("orders:write"))):
    return {"message": f"Order created by {user['username']}"}

@app.get("/reports/orders")
def order_report(user: dict = Depends(RequirePermissions("orders:read", "reports:read"))):
    return {"report": "daily order totals"}

from fastapi.testclient import TestClient

client = TestClient(app)

def call(method: str, path: str, token: str):
    r = client.request(method, path, headers={"Authorization": f"Bearer {token}"})
    print(method, path, token, r.status_code, r.json())

call("GET", "/orders", "token-arjun")
call("POST", "/orders", "token-arjun")
call("GET", "/reports/orders", "token-arjun")
call("POST", "/orders", "token-priya")
call("GET", "/reports/orders", "token-priya")

```

Output:

```text
GET /orders token-arjun 200 {'orders': [101, 102]}
POST /orders token-arjun 403 {'detail': 'Missing permissions: orders:write'}
GET /reports/orders token-arjun 403 {'detail': 'Missing permissions: reports:read'}
POST /orders token-priya 200 {'message': 'Order created by priya'}
GET /reports/orders token-priya 200 {'report': 'daily order totals'}
```

Arjun can read orders but cannot create them or see the report that needs both orders:read and reports:read. Try adding reports:read to Arjun's permissions and run the script again.

---

## 12. Production Tips & Debugging

- If a user has unexpected access check their exact effective permission set and not just their assumed role.
- Keep permission names consistent across the codebase. A typo like order:write silently denies access.
- Audit permission assignments periodically especially where custom per user grants are allowed.

> **Common mistake**
> 
> Creating an ever growing list of narrow roles such as editor_without_delete to cover every combination instead of moving to permissions once roles stop scaling.

---

## 13. Summary

Permission based access checks specific individual actions directly. It offers finer control than role based access alone.

- Roles can still serve as bundles of permissions rather than competing with them.
- A reusable dependency that names missing permissions keeps checks consistent and easy to debug.
- The next topic covers Protected Routes which ties authentication and authorization together into a complete pattern.

