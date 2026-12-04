# API Authorization

*AI Engineer › Security › API Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/api-authorization

API Authentication covered in the previous lesson verified who the program calling the API actually is. This lesson covers API Authorization deciding what that verified program is actually allowed to do limiting it strictly to its own appropriate scope.

![A verified program requesting access to a specific API endpoint API authorization deciding exactly what that verified caller is actually allowed to do every program limited strictly to its own appropriate scope of access](../images/api-authorization/1785976900065-836452895.png)

*This is exactly what API authorization provides: deciding exactly what a verified program is actually allowed to do limited to its own appropriate scope.*

---

## 1. Introduction

### 1.1 What is it?

API Authorization is the check that decides what an already verified caller may do. Authentication answers who is calling. Authorization answers whether this caller may perform this action on this resource right now.

It works at three levels. Function level decides which endpoints or operations a caller may use. Object level decides which records the caller may touch. A user may read orders but only their own orders. Property level decides which fields of a record the caller may see or change. A user may update their address but not their account balance.

When the check fails the API returns 403 Forbidden. That is different from 401 Unauthorized which means the caller could not be identified at all.

### 1.2 Why does it exist?

API Authentication covered in the previous lesson proves identity. A valid identity says nothing about permissions. Without a separate authorization layer every logged in user and every partner key could call every endpoint and read every record.

This is the most common API weakness in practice. The OWASP API Security Top 10 2023 puts Broken Object Level Authorization at number one. Broken Object Property Level Authorization is API3 and Broken Function Level Authorization is API5. Three of the ten risks are authorization failures.

### 1.3 Why should you learn it?

AI products expose many APIs. There are inference endpoints that cost money per call. There are vector stores that hold private documents of many customers. There are agent tools that can send email or move money. A single missing ownership check lets one customer read another customer's chats or embeddings.

Authorization bugs are also hard to catch with normal tests. The happy path works perfectly. The bug only shows up when user A asks for user B's record. Learning to think in scopes and ownership checks is what prevents these silent leaks.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A verified delivery driver with a badge can enter a building's lobby but that same verified badge does not grant access to every private office inside. API authorization gives a verified program that same limited scoped access not unlimited entry everywhere.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A SaaS team gave every authenticated partner key full access to every endpoint. One partner's key leaked from a public repository and the attacker could read and change orders for every customer. In the same quarter a tester found that changing the order ID in `/orders/101` to `/orders/102` returned another customer's order. Both problems came from the same gap. The API checked who was calling but never checked what that caller was allowed to do.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Authentication alone gives an all or nothing world. Authorization gives each caller the smallest useful slice. A leaked read only key cannot cancel orders. A user token cannot read another user's records. An internal reporting service cannot call admin endpoints. The damage from any single mistake stays small.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Scope | A named permission attached to a token or key such as orders:read or orders:write |
| Least privilege | Give each caller only the scopes and data it needs for its job and nothing more |
| Function level authorization | Checking whether the caller may use this endpoint or operation at all |
| Object level authorization | Checking whether the caller may access this specific record such as order 102 |
| BOLA or IDOR | Broken Object Level Authorization. Also called Insecure Direct Object Reference. The API trusts an ID from the request without checking ownership |
| Deny by default | If no rule explicitly allows an action the answer is no |
| 401 vs 403 | 401 means the caller is not authenticated. 403 means the caller is known but not allowed |

### 3.2 Fundamental principles

Four principles cover most real systems.

- Deny by default. A new endpoint without a rule should be blocked and not open.
- Check on the server on every request. Hiding a button in the UI is not authorization.
- Check the object and not just the endpoint. Having orders:read does not mean every order.
- Keep the decision in one place. Scattered if statements drift apart and one gets forgotten.

![API Authentication covered in the previous lesson verifying who the program calling the API is compared with API Authorization deciding what that verified program is actually allowed to do](../images/api-authorization/1785976902080-314313943.png)

*This comparison shows exactly how API authorization builds on API authentication as a necessary second layer.*

### 3.3 Important components

- Identity context. The verified caller ID plus its scopes or roles and tenant. Usually taken from a JWT or from the record linked to an API key.
- Policy. The rules that map caller and action and resource to allow or deny.
- Policy decision point. The code or service that evaluates the policy and returns allow or deny.
- Policy enforcement point. The place in the request path that calls the decision point and blocks the request on deny. Often a middleware or a FastAPI dependency or a gateway.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The request arrives and authentication has already produced a verified caller with its scopes.
> - The enforcement point checks whether the caller has the scope this endpoint needs. If not the API returns 403.
> - The handler loads the requested record and checks that the caller owns it or has an admin scope. If not the API returns 404 or 403.
> - Only allowed fields are returned or accepted. The decision is logged with caller and action and resource.

### 4.2 Internal processing

Inside the service the scope check is a cheap set lookup on data already in the token. The object check needs the record itself so it usually happens right after the database read. A safer pattern puts the owner into the query itself as in `WHERE id = :id AND owner_id = :caller`. A record the caller does not own is then never loaded at all.

![A verified program requests access to a specific API endpoint the system checking the program's assigned scope against the requested action checking if the program's scope actually includes permission for this specific action access getting granted strictly within the program's defined scope if yes access getting denied even though the program was successfully authenticated if no](../images/api-authorization/1785976903774-611480487.png)

*This flow is exactly the practical process behind deciding what a verified program is actually allowed to do.*

### 4.3 Data flow

Authorization data flows in from the identity layer. With OAuth 2.0 and JWT access tokens the scopes usually travel in a `scope` claim as a space separated string such as `orders:read orders:write`. The caller ID is in the `sub` claim. With API keys the server looks up the scopes stored against the key hash. The service never trusts a user ID or role sent in the request body because the client controls that.

The decision then flows out as an HTTP status and a log line. Denials feed monitoring so that a spike of 403 responses from one key can be spotted early.

![Why API authorization matters even after successful authentication including being verified as a known caller not automatically meaning unlimited access limiting the real damage a compromised or misbehaving program could ever cause and building on API Authentication covered in the previous lesson adding a necessary second layer](../images/api-authorization/1785976905464-751739031.png)

*Recognizing these benefits together is exactly why authorization matters as a distinct necessary layer beyond authentication alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Most production systems split the check into two layers. An API gateway does coarse checks such as whether this key may call the orders API at all. The service behind it does the fine checks such as whether this caller owns order 102. The gateway cannot do object checks because it does not know who owns which record.

![A verified authenticated program requesting a specific API action the system checking that program's assigned scope of permitted actions matching scope granting access strictly to that specific permitted action any action outside the defined scope getting denied regardless of successful authentication](../images/api-authorization/1785976907029-207471301.png)

*This end-to-end view is exactly how API authorization limits every verified caller strictly to its own defined scope.*

### 5.2 Component interaction

- API Authentication from the previous lesson produces the verified caller that authorization works on.
- JWT from Module 1 is the usual carrier for scopes and the caller ID.
- RBAC from Module 1 groups permissions into roles. Scopes and roles often work together. A role expands into a set of scopes.
- Secure File Uploads in the next lesson needs the same ownership checks so users cannot read or overwrite each other's files.

### 5.3 Scalability considerations

Scope checks need no network call because the scopes are already in the token. Object checks scale best when ownership is part of the database query. For complex rules such as sharing and teams and folders many companies use a central policy engine. Open Policy Agent can run as a sidecar next to each service so decisions stay local and fast. Relationship based systems such as OpenFGA and SpiceDB answer questions like can user X view document Y at very high request rates.

### 5.4 Where it fits in production

Authorization runs right after authentication on every request. The order is fixed. First identify the caller. Then check the endpoint scope. Then check the object. Then filter the fields in the response.

---

## 6. Examples

### 6.1 Beginner example

A function level check with scopes. Each partner key carries a set of scopes and the API checks the scope the action needs. An unknown caller gets an empty set so the default answer is no.

```python
SERVICE_SCOPES = {
    "partner_service_a": {"orders:read"},
    "partner_service_b": {"orders:read", "orders:write"},
}


def check_authorization(service_name, action):
    scope = SERVICE_SCOPES.get(service_name, set())
    return action in scope


if __name__ == "__main__":
    print("service_a orders:write:", check_authorization("partner_service_a", "orders:write"))
    print("service_b orders:write:", check_authorization("partner_service_b", "orders:write"))
    print("unknown orders:read:", check_authorization("unknown_service", "orders:read"))
```

```text
service_a orders:write: False
service_b orders:write: True
unknown orders:read: False
```

### 6.2 Intermediate example

An object level check. The unsafe version trusts the order ID from the URL. The safe version also checks that the caller owns the record. This one missing line is the BOLA bug at the top of the OWASP list.

```python
ORDERS = {
    101: {"owner": "asha", "item": "GPU credits", "amount": 4999},
    102: {"owner": "ravi", "item": "Vector DB plan", "amount": 1499},
}


def get_order_unsafe(user, order_id):
    return ORDERS.get(order_id)


def get_order_safe(user, order_id):
    order = ORDERS.get(order_id)
    if order is None or order["owner"] != user:
        return None
    return order


print("unsafe asha -> 102:", get_order_unsafe("asha", 102))
print("safe   asha -> 102:", get_order_safe("asha", 102))
print("safe   asha -> 101:", get_order_safe("asha", 101))
```

```text
unsafe asha -> 102: {'owner': 'ravi', 'item': 'Vector DB plan', 'amount': 1499}
safe   asha -> 102: None
safe   asha -> 101: {'owner': 'asha', 'item': 'GPU credits', 'amount': 4999}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An AI document assistant stores embeddings for many companies in one vector database. Every chunk is saved with a `tenant_id`. The retrieval API takes the tenant from the verified token and always adds it as a metadata filter. It never takes the tenant from the request body. A partner analytics key has only the `usage:read` scope so it can pull usage numbers but cannot run searches over customer documents. When that analytics key later leaked the attacker could see usage totals and nothing else.

---

## 7. Code Implementation

### 7.1 Complete implementation

A FastAPI service with both layers. `require_scope` is the function level check. `load_order_for` is the object level check. The ops bot has an admin scope that lets it read any order. TestClient runs the requests in process so you can see each decision.

```python
from typing import Annotated

from fastapi import Depends, FastAPI, Header, HTTPException, status
from fastapi.testclient import TestClient

TOKENS = {
    "tok-asha": {"sub": "asha", "scopes": {"orders:read"}},
    "tok-ravi": {"sub": "ravi", "scopes": {"orders:read", "orders:write"}},
    "tok-admin": {"sub": "ops-bot", "scopes": {"orders:read", "orders:admin"}},
}
ORDERS = {
    101: {"owner": "asha", "status": "paid"},
    102: {"owner": "ravi", "status": "pending"},
}


def current_caller(authorization: Annotated[str | None, Header()] = None) -> dict:
    token = (authorization or "").removeprefix("Bearer ")
    caller = TOKENS.get(token)
    if caller is None:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "not authenticated")
    return caller


def require_scope(scope: str):
    def checker(caller: Annotated[dict, Depends(current_caller)]) -> dict:
        if scope not in caller["scopes"]:
            raise HTTPException(status.HTTP_403_FORBIDDEN, f"missing scope {scope}")
        return caller
    return checker


def load_order_for(caller: dict, order_id: int) -> dict:
    order = ORDERS.get(order_id)
    is_admin = "orders:admin" in caller["scopes"]
    if order is None or (order["owner"] != caller["sub"] and not is_admin):
        raise HTTPException(status.HTTP_404_NOT_FOUND, "order not found")
    return order


app = FastAPI()


@app.get("/orders/{order_id}")
def read_order(order_id: int, caller: Annotated[dict, Depends(require_scope("orders:read"))]):
    return load_order_for(caller, order_id)


@app.post("/orders/{order_id}/cancel")
def cancel_order(order_id: int, caller: Annotated[dict, Depends(require_scope("orders:write"))]):
    order = load_order_for(caller, order_id)
    order["status"] = "cancelled"
    return order


client = TestClient(app)
checks = [
    ("no token", "get", "/orders/101", None),
    ("asha reads own", "get", "/orders/101", "tok-asha"),
    ("asha reads ravi", "get", "/orders/102", "tok-asha"),
    ("asha cancels own", "post", "/orders/101/cancel", "tok-asha"),
    ("ravi cancels own", "post", "/orders/102/cancel", "tok-ravi"),
    ("ravi cancels asha", "post", "/orders/101/cancel", "tok-ravi"),
    ("ops-bot reads any", "get", "/orders/102", "tok-admin"),
]
for label, method, url, token in checks:
    headers = {"Authorization": f"Bearer {token}"} if token else {}
    r = getattr(client, method)(url, headers=headers)
    print(f"{label:<18} {r.status_code} {r.json()}")
```

```text
no token           401 {'detail': 'not authenticated'}
asha reads own     200 {'owner': 'asha', 'status': 'paid'}
asha reads ravi    404 {'detail': 'order not found'}
asha cancels own   403 {'detail': 'missing scope orders:write'}
ravi cancels own   200 {'owner': 'ravi', 'status': 'cancelled'}
ravi cancels asha  404 {'detail': 'order not found'}
ops-bot reads any  200 {'owner': 'ravi', 'status': 'cancelled'}
```

### 7.2 Code explanation

- current_caller is the authentication step. In a real app it would verify a JWT or look up an API key hash. Here a small dictionary stands in for that.
- require_scope builds a dependency for one scope. A missing scope gives 403 because the caller is known but not allowed.
- load_order_for checks ownership. A record owned by someone else gives 404 so the API does not even confirm that the order exists.
- The cancel route needs both checks. Ravi has orders:write but still cannot cancel Asha's order.
- The last line shows the admin scope at work. The ops bot sees Ravi's order which Ravi cancelled two calls earlier.

### 7.3 Best coding practices

- Grant the minimum scope a caller needs and name scopes as resource:action so they are easy to read.
- Put the scope requirement on the route itself so a reviewer can see it at a glance.
- Load records through one helper that always checks ownership. Do not repeat the check by hand in every handler.
- Take the caller ID and tenant only from the verified token and never from the body or query string.
- Write tests where user A asks for user B's record. These are the tests that catch BOLA.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI dependencies and SecurityScopes let you declare required scopes per route.
- Casbin has a Python package pycasbin that evaluates ACL and RBAC and ABAC models from a policy file.
- Authlib helps build OAuth 2.0 servers and clients that issue and read scoped tokens.

### 8.2 Frameworks

OAuth 2.0 defines scopes as the standard way for a token to carry limited permissions. Google's Zanzibar paper from 2019 described relationship based access control and inspired open source systems such as OpenFGA and SpiceDB.

### 8.3 Tools

Open Policy Agent evaluates policies written in Rego and is a CNCF graduated project. Amazon Verified Permissions uses the Cedar policy language. API gateways such as Kong and AWS API Gateway with Lambda authorizers can enforce coarse scope checks before traffic reaches your service.

### 8.4 When to use each

Use plain scope checks in code for small services. Add RBAC when many users share the same permission sets. Move to a policy engine like OPA or Cedar when rules depend on many attributes. Use a relationship system like OpenFGA when access follows sharing such as folders and teams and documents.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A leaked key or token can only do what its scopes allow.
- Object checks stop one customer from reading another customer's data.
- Clear scopes make audits easy because you can list exactly what each partner can do.

### 9.2 Drawbacks

- Designing and maintaining precise scopes for every integration takes real ongoing effort.
- Overly narrow scopes can block a legitimate new use case until someone updates them.
- Object checks spread across many handlers are easy to forget on one new route.

### 9.3 Trade-offs

Fine grained authorization trades some design and maintenance effort for a much smaller blast radius. Coarse scopes are simple but give a leaked token more power. Most teams start with a few clear scopes plus strict ownership checks and add a policy engine only when rules grow complex.

### 9.4 Common mistakes

- Checking only the endpoint scope and trusting the record ID from the URL.
- Reading the user ID or role from the request body instead of the verified token.
- Returning 200 with an empty body or 500 for denials instead of a clear 403 or 404.
- Relying on the frontend to hide admin buttons while the admin API stays open.
- Giving every new key a broad default scope like all.

---

## 10. Best Practices

### 10.1 Industry standards

The OWASP API Security Top 10 and the OWASP Authorization Cheat Sheet both recommend deny by default and checks on every request and server side enforcement of ownership. OAuth 2.0 scopes are the common way to express what a token may do.

### 10.2 Optimization techniques

Use resource:action scope names. Group them into roles for humans. Prefer random or UUID IDs over sequential numbers. They do not replace ownership checks but they make guessing harder.

### 10.3 Performance recommendations

Keep scope checks in memory from the token. Filter by owner inside the database query with an index on the owner column. Cache policy engine decisions only for a short time so that revoked access takes effect quickly.

---

## 11. Real Company Usage

### 11.1 GitHub

GitHub fine grained personal access tokens can be limited to chosen repositories and to specific permissions such as read only access to contents. A leaked token then exposes only those repositories.

### 11.2 Stripe

Stripe offers restricted API keys. You choose None or Read or Write for each resource type so a reporting tool can read charges without being able to issue refunds.

### 11.3 Google Zanzibar

Google described Zanzibar in a 2019 paper as its global system for checking permissions across products such as Drive and YouTube. It stores relationships like user X is a viewer of document Y and answers checks at very large scale.

### 11.4 AWS IAM

AWS IAM denies every action by default. A request is allowed only when a policy allows it and an explicit deny always wins over an allow. This is deny by default and least privilege built into the platform.

### 11.5 Slack

Slack apps request OAuth scopes such as channels:read and chat:write. A workspace admin sees the exact list before installing so an app that only posts messages cannot read private channels.

### 11.6 OpenAI

OpenAI API keys belong to projects and can be given All or Restricted or Read Only permissions. A key used only for a dashboard can be kept from creating new model calls.

### 11.7 Production architecture

A typical setup puts an API gateway in front for authentication and coarse scope checks. Each service then runs its own object level checks against its database. A shared library or policy engine keeps the rules consistent and every decision is logged.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the FastAPI example into a small notes API for an AI assistant where each user can only see and edit their own notes and a support role can read but not edit any note.

### 12.2 Step-by-step implementation

1. Define scopes notes:read and notes:write and notes:support_read.
2. Create three tokens. Two normal users and one support agent.
3. Add GET and PUT routes that use require_scope plus an ownership helper.
4. Write tests where each user tries the other user's note and confirm 404.
5. Confirm the support token can read any note but gets 403 on PUT.
6. Log every decision with caller and route and note ID and result.

### 12.3 Production-ready approach

For production replace the token dictionary with real JWT verification. Store notes in a database and filter by owner inside the query. Move the rules into one policy module or an engine such as OPA when they grow. Review scopes for every partner key every quarter.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a new route that loads a record by ID and forgets the ownership check. Another is an admin endpoint protected only by being absent from the UI. A third is a bulk endpoint such as export or search that filters correctly for single records but not for lists.

### 13.2 Debugging techniques

Reproduce with two test accounts. Call every route as user A with user B's IDs. Compare the response to what user B gets. Check that the scopes in the decoded token match what you expect and that the code reads the caller from the token.

### 13.3 Monitoring

Track 403 and 404 rates per key. A sudden burst of 404s on sequential IDs from one caller often means someone is walking through IDs looking for a BOLA bug.

### 13.4 Logging

Log every decision with caller ID and scope and action and resource ID and result. Do not log tokens or full request bodies. These logs are what you need to answer who accessed this record during an incident.

### 13.5 Security

Return 404 instead of 403 for records the caller does not own when the existence of the record is itself sensitive. Rotate and revoke keys whose scopes are no longer needed. Treat every ID in a path or query or body as untrusted input until the ownership check passes.

### 13.6 Cost optimization

Tight scopes reduce the cost of incidents because a leaked key exposes less. Scopes on expensive endpoints such as model inference also stop a read only partner key from running up a large compute bill.

---

## 14. Summary

### 14.1 Key takeaways

- Authorization decides what a verified caller may do. Authentication only says who it is.
- Check at three levels. Function level and object level and property level.
- BOLA is the top API risk in the OWASP list. Always check ownership of the record.

### 14.2 Important points to remember

- Deny by default and grant the minimum scope.
- Take identity from the verified token only.
- 401 means unknown caller and 403 means known but not allowed.
- The next lesson covers Secure File Uploads which needs the same ownership checks for files.

### 14.3 Quick revision

API Authorization limits each verified caller to its own scopes and its own records. Scope checks guard endpoints and ownership checks guard objects. The next lesson covers Secure File Uploads.

