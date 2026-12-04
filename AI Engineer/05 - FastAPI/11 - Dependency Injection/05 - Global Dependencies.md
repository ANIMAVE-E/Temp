# Global Dependencies

*AI Engineer › FastAPI › Dependency Injection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/global-dependencies

Every dependency so far was declared as a parameter on each endpoint. This topic covers applying a dependency to a whole router or the whole application in one place.

This fits rules that apply everywhere like an API key check on every route. You no longer repeat Depends on each endpoint one by one.

![A dependency listed once applied automatically to every route no need to repeat it per endpoint](../images/global-dependencies/1786055799832-943497125.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team required every endpoint in their internal API to check for a valid internal service token. They had been adding Depends(verify_token) to dozens of endpoints by hand and it was easy to forget on a new one. Moving it to a global dependency on the app meant every route present and future enforced the check automatically.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A rule meant to apply everywhere like a mandatory security check is risky to enforce by remembering to add it to every single endpoint by hand.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Global dependencies apply automatically to every route in a router or app guaranteeing a rule cannot be accidentally skipped on a new endpoint.

---

## 2. Core Concepts

### 2.1 App-level dependencies

Passing dependencies=[Depends(verify_api_key)] to the FastAPI constructor applies that dependency to every path operation in the application including routes added later through include_router. The built in /docs and /openapi.json pages are not path operations so they stay reachable.

### 2.2 Router-level dependencies

Passing dependencies to an APIRouter applies it to every route registered on that router. You can also pass dependencies to include_router or to a single route decorator such as @app.get("/x", dependencies=[...]). The order is app first then router then the route itself.

### 2.3 Global dependencies run but do not inject a value

A dependency listed this way still runs for every request. Its return value is not injected into any parameter so it is used only for its side effect such as raising an error or logging. Yield dependencies work here too so a global dependency can also run cleanup after each request.

### 2.4 Choosing the right scope

App level fits rules that apply to every route. Router level fits rules scoped to one group of related endpoints. There is no way for a single route to opt out of an app level dependency so routes that must stay public need a different design.

| Scope | Applies To |
|---|---|
| Per endpoint parameter Depends | Just that one endpoint and the value is injected |
| Route decorator dependencies | Just that endpoint with no injected value |
| Router or include_router dependencies | Every route on that router |
| App dependencies | Every route in the entire application |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow applying a global dependency**
> 
> - Identify a rule that should apply to many or all endpoints.
> - Decide if it belongs at the app level or a specific router level.
> - Pass it in the dependencies list at that level.
> - Every matching route now enforces it automatically with nothing to remember per endpoint.

![Dependency scope choices a single endpoint a whole router or the whole app](../images/global-dependencies/1786055802117-648243233.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Since a global dependency return value is not injected it fits rules enforced purely through side effects like raising an error or logging.

![A global dependency running but not injecting its return value used purely for side effects like logging or verification](../images/global-dependencies/1786055804008-373446351.png)

---

## 5. Examples

### 5.1 A simple example

An API key check applied at the app level protects every route automatically. TestClient tries a good key a wrong key no key and the docs page.

```python
from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient

def verify_api_key(x_api_key: str = Header()):
    if x_api_key != "internal-secret-key":
        raise HTTPException(status_code=401, detail="Invalid API key")

app = FastAPI(dependencies=[Depends(verify_api_key)])

@app.get("/items")
def list_items():
    return {"items": []}

@app.get("/orders")
def list_orders():
    return {"orders": []}

client = TestClient(app)
print(client.get("/items", headers={"X-API-Key": "internal-secret-key"}).json())
print(client.get("/orders", headers={"X-API-Key": "wrong"}).status_code)
print(client.get("/orders").status_code)
print(client.get("/docs").status_code)
```

```text
{'items': []}
401
422
200
```

A wrong key reaches the check and gets the 401. A request with no X-API-Key header fails validation first and gets a 422. The /docs page still returns 200.

### 5.2 A slightly bigger example

An admin check scoped to one APIRouter. Only routes registered on admin_router require it while the public products route stays open.

```python
from fastapi import APIRouter, Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient

def require_admin(x_role: str = Header()):
    if x_role != "admin":
        raise HTTPException(status_code=403, detail="Admins only")

admin_router = APIRouter(prefix="/admin", dependencies=[Depends(require_admin)])

@admin_router.get("/users")
def all_users():
    return {"users": ["asha", "ravi"]}

@admin_router.delete("/cache")
def clear_cache():
    return {"cache": "cleared"}

app = FastAPI()
app.include_router(admin_router)

@app.get("/products")
def products():
    return {"products": ["pen"]}

client = TestClient(app)
print(client.get("/products").json())
print(client.get("/admin/users", headers={"X-Role": "admin"}).json())
r = client.delete("/admin/cache", headers={"X-Role": "user"})
print(r.status_code, r.json())
```

```text
{'products': ['pen']}
{'users': ['asha', 'ravi']}
403 {'detail': 'Admins only'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Internal platforms often require every service to service call to carry a service token. Enforcing it as a router or app level dependency means a new engineer adding an endpoint inherits the check automatically. There is no extra line to forget when a new route ships.

---

## 6. Code Implementation

An app-level global dependency enforcing an API key on every route.

```python
from fastapi import FastAPI, Depends, Header, HTTPException

def verify_api_key(x_api_key: str = Header(...)):
    if x_api_key != "internal-secret-key":
        raise HTTPException(status_code=401, detail="Invalid API key")

app = FastAPI(dependencies=[Depends(verify_api_key)])

@app.get("/items")
def list_items():
    return {"items": []}

@app.get("/orders")
def list_orders():
    return {"orders": []}

# Every route above requires a valid x-api-key header, with no per-endpoint code needed.
```

---

## 7. Libraries & Ecosystem

- FastAPI supporting dependencies at the app router include_router and route decorator levels.
- APIRouter for grouping related routes with their own shared dependencies.
- FastAPI itself running these dependencies before each path operation. Starlette has no dependency system and only provides routing and the request object.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Guarantees a rule applies to every route present and future with no chance of forgetting it.
- Removes repeated Depends declarations across dozens of endpoints.
- Scoping at the router level keeps a rule targeted to related endpoints only.

### 8.2 Limitations

- An app level dependency cannot be skipped for one route. A public route like a health check has to live outside it which usually means moving the rule down to routers.
- Debugging why a specific route behaves a certain way is less obvious when the rule lives at the app or router level and not on the endpoint.
- Overusing app level dependencies for rules that apply to only some routes creates confusing workarounds.

### 8.3 Alternatives to consider

For a rule needed on most but not all routes a router scoped dependency with the public routes on a separate router is usually cleaner than an app level one.

---

## 9. Best Practices

- Use app level dependencies only for rules that are truly universal such as request logging.
- Use router level dependencies for rules scoped to a related group of endpoints such as authentication on /api.
- Keep public endpoints like health checks on a separate router without the security dependency.

---

## 10. Real Company Usage

The FastAPI documentation has a page on global dependencies and its bigger applications chapter shows dependencies passed to APIRouter and include_router.

Admin panels frequently scope authentication and authorisation checks at the router level covering only admin routes.

Request logging and request ID tagging are common app level dependencies because they truly apply to every route.

---

## 11. Hands-on Project

Here is a small service with three routers. A logging dependency runs on every route from the app level. The /api router needs an API key. The /admin router needs the key and an admin role. The health route stays public.

```python
from fastapi import APIRouter, Depends, FastAPI, Header, HTTPException, Request
from fastapi.testclient import TestClient

request_log = []

def log_request(request: Request):
    try:
        yield
    finally:
        request_log.append(f"{request.method} {request.url.path}")

def verify_api_key(x_api_key: str = Header()):
    if x_api_key != "internal-secret-key":
        raise HTTPException(status_code=401, detail="Invalid API key")

def require_admin(x_role: str = Header()):
    if x_role != "admin":
        raise HTTPException(status_code=403, detail="Admins only")

public = APIRouter()
api = APIRouter(prefix="/api", dependencies=[Depends(verify_api_key)])
admin = APIRouter(prefix="/admin", dependencies=[Depends(verify_api_key), Depends(require_admin)])

@public.get("/health")
def health():
    return {"status": "ok"}

@api.get("/orders")
def list_orders():
    return {"orders": []}

@admin.post("/reindex")
def reindex():
    return {"reindex": "started"}

app = FastAPI(dependencies=[Depends(log_request)])
app.include_router(public)
app.include_router(api)
app.include_router(admin)

client = TestClient(app)
key = {"X-API-Key": "internal-secret-key"}
print(client.get("/health").json())
print(client.get("/api/orders", headers=key).json())
print(client.get("/api/orders", headers={"X-API-Key": "nope"}).status_code)
print(client.post("/admin/reindex", headers=key).status_code)
print(client.post("/admin/reindex", headers={**key, "X-Role": "admin"}).json())
print(request_log)
```

Running the file prints this. The missing X-Role header gives a 422 because the header is required. The log shows that the app level dependency ran for all five requests including the failed ones since its cleanup sits in a finally block.

```text
{'status': 'ok'}
{'orders': []}
401
422
{'reindex': 'started'}
['GET /health', 'GET /api/orders', 'GET /api/orders', 'POST /admin/reindex', 'POST /admin/reindex']
```

---

## 12. Production Tips & Debugging

- If an endpoint unexpectedly requires something not declared on it directly check for an app router or include_router level dependency.
- A missing required header in a global dependency gives a 422 and not your custom 401. Use Header(default=None) and raise the 401 yourself if clients expect it.
- Keep truly public routes like health checks on a separate router without the security dependency.
- Document global dependencies clearly since their effect is not visible on individual endpoints.

> **Common mistake**
> 
> Putting an authentication check at the app level and then finding the health check used by the load balancer is blocked too. App level dependencies have no per route opt out so put the check on the protected routers instead.

---

## 13. Summary

Global dependencies applied at the app or router level enforce a rule across many routes automatically with nothing to remember per endpoint.

- App level dependencies fit truly universal rules and router level fits a specific related group.
- Their return value is not injected and they run for their side effects like validation or logging.
- This completes Module 11. The next module covers Request and Response going deeper into raw request and response objects.

