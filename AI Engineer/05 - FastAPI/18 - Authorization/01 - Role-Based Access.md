# Role-Based Access

*AI Engineer › FastAPI › Authorization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/role-based-access

Authentication covered in the previous module answers who is making a request. This module covers authorization which answers what that authenticated user is allowed to do. We start with role based access control often shortened to RBAC.

A role like admin editor or viewer groups permissions under one label. You check it with the same dependency patterns from the earlier Dependency Injection module.

![An authenticated user their role checked allowed or forbidden based on that role](../images/role-based-access/1786057658064-308648878.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a content management system for a news site needed editors to create and edit articles but only admins to delete them or manage users. They attached a role to each user and checked it with one reusable dependency. Every relevant endpoint enforced the rule the same way instead of each having its own slightly different if statement.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Being authenticated does not mean being allowed to do everything. Different users need different levels of access based on their job in the system.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Role based access checks a user's assigned role against what an endpoint requires. It controls access beyond simple authentication.

---

## 2. Core Concepts

### 2.1 Authentication versus authorization

Authentication answers who you are. Authorization answers what you are allowed to do. They are related but separate concerns. A failed authentication returns 401 Unauthorized. A failed authorization returns 403 Forbidden.

### 2.2 Assigning a role to a user

A role is stored with the user usually as a column in the users table. get_current_user loads it as part of the authenticated identity. Some systems also copy the role into the JWT as a claim to avoid a database read.

### 2.3 Checking a role as a dependency

A class based dependency from the earlier Dependency Injection module fits well. You configure it with the role an endpoint needs. It depends on get_current_user so authentication always runs first.

### 2.4 Role hierarchy considerations

Some systems treat roles as a hierarchy where an admin automatically has editor and viewer access. Others keep roles independent. Decide this deliberately and write it down because both approaches look the same until someone gets unexpected access.

| Role | Common Access Level |
|---|---|
| admin | Full access including user and permission management |
| editor | Create and edit content not user management |
| viewer | Read-only access |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow enforcing role-based access**
> 
> - Assign a meaningful role to each user at account creation or update.
> - Build a dependency that checks the current user's role against what is required.
> - Apply it to every endpoint that needs that role.
> - A user with the wrong role gets 403 before the endpoint logic runs.

![Authentication answering who you are authorization answering what you are allowed to do](../images/role-based-access/1786057660221-326495979.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

admin editor and viewer are three common roles. Each maps to a different level of access.

![Common roles admin with full access editor with limited access viewer with read only access](../images/role-based-access/1786057661906-986702785.png)

---

## 5. Examples

### 5.1 A simple example

All examples in this lesson use a small stand in for the authentication you built in Module 17. get_current_user reads a Bearer token and looks it up in a dictionary. In a real app this would be the JWT verification from the earlier topics. Here an endpoint requires exactly the admin role.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

app = FastAPI()
bearer_scheme = HTTPBearer()

fake_users = {"priya": {"role": "admin"}, "arjun": {"role": "editor"}, "meera": {"role": "viewer"}}
fake_tokens = {"token-priya": "priya", "token-arjun": "arjun", "token-meera": "meera"}

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Not authenticated", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}

class RequireRole:
    def __init__(self, role: str):
        self.role = role

    def __call__(self, user: dict = Depends(get_current_user)) -> dict:
        if user["role"] != self.role:
            raise HTTPException(status_code=403, detail=f"Requires {self.role} role")
        return user

require_admin = RequireRole("admin")

@app.delete("/users/{user_id}")
def delete_user(user_id: int, user: dict = Depends(require_admin)):
    return {"message": f"User {user_id} deleted by {user['username']}"}

```

Calling it with token-priya returns 200. token-arjun returns 403 Requires admin role. An unknown token returns 401 Not authenticated.

### 5.2 A slightly bigger example

Now a hierarchy. Each role gets a level number and RequireAtLeast lets any user at or above the required level through. Several endpoints share the same dependency class with different settings.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

app = FastAPI()
bearer_scheme = HTTPBearer()

fake_users = {"priya": {"role": "admin"}, "arjun": {"role": "editor"}, "meera": {"role": "viewer"}}
fake_tokens = {"token-priya": "priya", "token-arjun": "arjun", "token-meera": "meera"}

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Not authenticated", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}

ROLE_LEVEL = {"viewer": 1, "editor": 2, "admin": 3}

class RequireAtLeast:
    def __init__(self, role: str):
        self.min_level = ROLE_LEVEL[role]
        self.role = role

    def __call__(self, user: dict = Depends(get_current_user)) -> dict:
        if ROLE_LEVEL[user["role"]] < self.min_level:
            raise HTTPException(status_code=403, detail=f"Requires {self.role} role or higher")
        return user

@app.get("/articles")
def list_articles(user: dict = Depends(RequireAtLeast("viewer"))):
    return {"articles": ["Intro to FastAPI"]}

@app.post("/articles")
def create_article(user: dict = Depends(RequireAtLeast("editor"))):
    return {"message": f"Article created by {user['username']}"}

@app.delete("/articles/{article_id}")
def delete_article(article_id: int, user: dict = Depends(RequireAtLeast("admin"))):
    return {"message": f"Article {article_id} deleted"}

```

Expected results when called with each test token:

```text
GET /articles token-meera 200 {'articles': ['Intro to FastAPI']}
POST /articles token-meera 403 {'detail': 'Requires editor role or higher'}
POST /articles token-arjun 200 {'message': 'Article created by arjun'}
DELETE /articles/7 token-arjun 403 {'detail': 'Requires admin role or higher'}
DELETE /articles/7 token-priya 200 {'message': 'Article 7 deleted'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A project management tool gave each user one of three roles. These were owner member and viewer. Role checks were enforced through one dependency across every write endpoint. New features reused the same tested dependency so access rules stayed consistent as the product grew.

---

## 6. Code Implementation

A reusable RequireRole dependency that accepts a set of allowed roles. This avoids building a hierarchy when the rules are not strictly ordered. Three named instances make each endpoint's requirement easy to read.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

app = FastAPI()
bearer_scheme = HTTPBearer()

fake_users = {"priya": {"role": "admin"}, "arjun": {"role": "editor"}, "meera": {"role": "viewer"}}
fake_tokens = {"token-priya": "priya", "token-arjun": "arjun", "token-meera": "meera"}

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Not authenticated", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}

class RequireRole:
    def __init__(self, *allowed_roles: str):
        self.allowed_roles = set(allowed_roles)

    def __call__(self, user: dict = Depends(get_current_user)) -> dict:
        if user["role"] not in self.allowed_roles:
            allowed = " or ".join(sorted(self.allowed_roles))
            raise HTTPException(status_code=403, detail=f"Requires {allowed} role")
        return user

can_read = RequireRole("viewer", "editor", "admin")
can_edit = RequireRole("editor", "admin")
admin_only = RequireRole("admin")

@app.get("/articles")
def list_articles(user: dict = Depends(can_read)):
    return {"articles": ["Intro to FastAPI"]}

@app.put("/articles/{article_id}")
def edit_article(article_id: int, user: dict = Depends(can_edit)):
    return {"message": f"Article {article_id} updated by {user['username']}"}

@app.delete("/users/{user_id}")
def delete_user(user_id: int, user: dict = Depends(admin_only)):
    return {"message": f"User {user_id} deleted by {user['username']}"}

```

---

## 7. Libraries & Ecosystem

- FastAPI Depends is the mechanism that runs role checks before the endpoint.
- Database models usually store a role column on the user record.
- Class based dependencies from the earlier module are ideal for configurable per role checks.
- Libraries such as Casbin and Oso can express larger policy rules when hand written checks become hard to manage.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps role checking consistent and centralised rather than duplicated across endpoints.
- A simple mental model where each user has a role checked against endpoint requirements.
- Composes naturally with the dependency injection patterns already covered in this course.

### 8.2 Limitations

- A single role per user can be too coarse for fine grained access needs.
- A role hierarchy that is not decided deliberately leads to confusing and inconsistent rules.
- If the role is copied into a JWT a role change does not take effect until the token expires or is refreshed.

### 8.3 Alternatives to consider

For finer grained access beyond a single role use permission based access covered in the next topic.

---

## 9. Best Practices

- Keep the set of roles small and meaningful.
- Centralise role checking in one reusable dependency rather than inline checks.
- Return 401 for unknown users and 403 for known users with the wrong role.
- Decide the role hierarchy deliberately and document it.

---

## 10. Real Company Usage

GitHub organisations use roles such as owner and member and repositories add roles like read write and admin.

Kubernetes ships an RBAC authorisation mode with Role and ClusterRole objects bound to users through RoleBinding.

Most SaaS admin panels restrict sensitive operations such as billing and user management to an admin role.

---

## 11. Hands-on Project

Here is the full project. It uses the RequireRole dependency from section 6 and tests every role against every endpoint with TestClient.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

app = FastAPI()
bearer_scheme = HTTPBearer()

fake_users = {"priya": {"role": "admin"}, "arjun": {"role": "editor"}, "meera": {"role": "viewer"}}
fake_tokens = {"token-priya": "priya", "token-arjun": "arjun", "token-meera": "meera"}

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)) -> dict:
    username = fake_tokens.get(credentials.credentials)
    if username is None:
        raise HTTPException(status_code=401, detail="Not authenticated", headers={"WWW-Authenticate": "Bearer"})
    return {"username": username, **fake_users[username]}

class RequireRole:
    def __init__(self, *allowed_roles: str):
        self.allowed_roles = set(allowed_roles)

    def __call__(self, user: dict = Depends(get_current_user)) -> dict:
        if user["role"] not in self.allowed_roles:
            allowed = " or ".join(sorted(self.allowed_roles))
            raise HTTPException(status_code=403, detail=f"Requires {allowed} role")
        return user

can_read = RequireRole("viewer", "editor", "admin")
can_edit = RequireRole("editor", "admin")
admin_only = RequireRole("admin")

@app.get("/articles")
def list_articles(user: dict = Depends(can_read)):
    return {"articles": ["Intro to FastAPI"]}

@app.put("/articles/{article_id}")
def edit_article(article_id: int, user: dict = Depends(can_edit)):
    return {"message": f"Article {article_id} updated by {user['username']}"}

@app.delete("/users/{user_id}")
def delete_user(user_id: int, user: dict = Depends(admin_only)):
    return {"message": f"User {user_id} deleted by {user['username']}"}

from fastapi.testclient import TestClient

client = TestClient(app)

def call(method: str, path: str, token: str):
    r = client.request(method, path, headers={"Authorization": f"Bearer {token}"})
    print(method, path, token, r.status_code, r.json())

call("GET", "/articles", "token-meera")
call("PUT", "/articles/3", "token-meera")
call("PUT", "/articles/3", "token-arjun")
call("DELETE", "/users/5", "token-arjun")
call("DELETE", "/users/5", "token-priya")
call("GET", "/articles", "stolen-or-made-up")

```

Output:

```text
GET /articles token-meera 200 {'articles': ['Intro to FastAPI']}
PUT /articles/3 token-meera 403 {'detail': 'Requires admin or editor role'}
PUT /articles/3 token-arjun 200 {'message': 'Article 3 updated by arjun'}
DELETE /users/5 token-arjun 403 {'detail': 'Requires admin role'}
DELETE /users/5 token-priya 200 {'message': 'User 5 deleted by priya'}
GET /articles stolen-or-made-up 401 {'detail': 'Not authenticated'}
```

Notice how the unknown token fails with 401 before the role check even runs while known users with the wrong role get 403. Add a new role such as moderator to fake_users and decide which RequireRole instances should allow it.

---

## 12. Production Tips & Debugging

- If a user seems to have the wrong access check both their stored role and any role cached in a token.
- Keep role checks centralised in one dependency.
- Test every role against every relevant endpoint and not just the happy path.

> **Common mistake**
> 
> Checking a role with an inline if statement copied across several endpoints instead of one reusable dependency. The copies drift apart as the codebase grows and one of them eventually allows the wrong role.

---

## 13. Summary

Role based access checks a user's assigned role against what an endpoint requires. It is separate from authentication and returns 403 when the role does not match.

- A reusable dependency based role check keeps enforcement consistent across an application.
- Keep the role set small and decide the hierarchy deliberately.
- The next topic covers Permission Based Access for finer grained control beyond a single role.

