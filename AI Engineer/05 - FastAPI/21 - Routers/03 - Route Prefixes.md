# Route Prefixes

*AI Engineer › FastAPI › Routers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/route-prefixes

The previous topic already used prefix without much explanation. This topic looks at it directly. A prefix sets a shared URL path segment once for an entire router.

Beyond removing repetition prefixes are also the most common way to run API versions such as /v1 and /v2 side by side in one application.

![A router with prefix slash users every route on it getting that prefix automatically](../images/route-prefixes/1786058528433-447826367.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a users router where every route is written by hand as /users /users/{user_id} and /users/{user_id}/addresses. A new developer adds one more route and types /user/{user_id}/orders by mistake. The endpoint works but sits at a different path from everything else and the mobile app team only notices weeks later. Setting prefix="/users" once on the router removes that whole class of typo because no route repeats the segment any more.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Repeating the same path segment on every route in a router is tedious. One small typo creates an endpoint at the wrong path. Renaming the segment later means editing every single route.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A prefix set once on a router is applied to every route on it. That removes repetition prevents typos and makes it easy to move a whole group of routes under a new path such as /v2.

---

## 2. Core Concepts

### 2.1 Setting prefix on a router

APIRouter(prefix="/users") joins /users in front of every route path defined on that router. A route written as /{user_id} is served at /users/{user_id}.

### 2.2 Prefixes should not end with a slash

FastAPI checks this when the router is created. APIRouter(prefix="/users/") raises AssertionError: A path prefix must not end with '/'. So the app fails to start instead of serving broken paths. Write the prefix as /users with a leading slash and no trailing slash.

```python
from fastapi import APIRouter, FastAPI

try:
    APIRouter(prefix="/users/")
except AssertionError as error:
    print(error)
# A path prefix must not end with '/', as the routes will start with '/'
```

### 2.3 Nesting prefixes across routers

A router can be included into another router and include_router itself also accepts a prefix argument. The prefixes join from outside in. app.include_router(v1_router, prefix="/api") on a v1 router with prefix /v1 holding a users router with prefix /users serves routes under /api/v1/users.

### 2.4 Using prefixes for API versioning

Including the same router or two separate routers under /v1 and /v2 lets old clients keep calling v1 while new clients move to v2. Both versions run from the same application.

| Without prefix | With prefix |
|---|---|
| /users repeated on every route | Set once and applied automatically |
| A typo creates a route at the wrong path | Every route shares the same start |
| Renaming means editing every route | Change one string to move the whole group |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using route prefixes**
> 
> - Group related routes into a router as in the APIRouter topic.
> - Set prefix once when creating the router or when including it.
> - Write each route path relative to that prefix without repeating the segment.
> - Check the final paths on the /docs page or in app.openapi().

![Repeating slash users on every route being tedious and error prone prefix set once being applied consistently everywhere](../images/route-prefixes/1786058530477-167976901.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

/v1 and /v2 prefixes on separate routers are a common way to support two API versions side by side. Each version can change its response shapes without breaking clients of the other.

![API versioning using prefix slash v1 and prefix slash v2 on separate routers](../images/route-prefixes/1786058532090-810971211.png)

---

## 5. Examples

### 5.1 A simple example

A users router with prefix /users. Note the list route is written as an empty string so the final path is exactly /users. The fixed path /me is declared before /{user_id} so it is matched first.

```python
from fastapi import APIRouter, FastAPI

router = APIRouter(prefix="/users")

@router.get("")
def list_users():
    return [{"id": 1, "name": "Kavya"}]

@router.get("/me")
def read_me():
    return {"id": 1, "name": "Kavya"}

@router.get("/{user_id}")
def get_user(user_id: int):
    return {"id": user_id}

app = FastAPI()
app.include_router(router)

print(list(app.openapi()["paths"]))
# ['/users', '/users/me', '/users/{user_id}']
```

### 5.2 A slightly bigger example

Two versions of an orders endpoint. v1 returns the amount in paise as a plain number. v2 returns an object with value and currency. The prefixes are given at include time so the same router code could be mounted anywhere.

```python
from fastapi import APIRouter, FastAPI

v1 = APIRouter()
v2 = APIRouter()

@v1.get("/orders/{order_id}")
def get_order_v1(order_id: int):
    return {"id": order_id, "amount": 49900}

@v2.get("/orders/{order_id}")
def get_order_v2(order_id: int):
    return {"id": order_id, "amount": {"value": 499.00, "currency": "INR"}}

app = FastAPI()
app.include_router(v1, prefix="/v1")
app.include_router(v2, prefix="/v2")

print(list(app.openapi()["paths"]))
# ['/v1/orders/{order_id}', '/v2/orders/{order_id}']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Stripe is a well known public example of URL path versioning. Every request goes to a path that starts with /v1 such as api.stripe.com/v1/charges. GitHub took a different route for its REST API and selects versions with an X-GitHub-Api-Version header instead. Both approaches work. A path prefix is easier to see in logs and to try in a browser.

---

## 6. Code Implementation

A users router with its own prefix nested inside a v1 router. Look closely at the list route. Because it is written as "/" the final path has a trailing slash.

```python
from fastapi import FastAPI, APIRouter

users_router = APIRouter(prefix="/users")

@users_router.get("/")
def list_users():
    return {"users": []}

@users_router.get("/{user_id}")
def get_user(user_id: int):
    return {"user_id": user_id}

v1_router = APIRouter(prefix="/v1")
v1_router.include_router(users_router)

app = FastAPI()
app.include_router(v1_router)

print(list(app.openapi()["paths"]))
# ['/v1/users/', '/v1/users/{user_id}']
```

---

## 7. Libraries & Ecosystem

- APIRouter and include_router from FastAPI which both accept a prefix argument.
- The OpenAPI schema at /openapi.json which lists every final path after all prefixes are joined.
- The /docs page which shows the same final paths so you can check them by eye.
- Reverse proxies such as Nginx which sometimes add their own path prefix in front of the whole app. That is covered in the Deployment module.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes repetitive and error prone path segments across many routes.
- Gives a clean and visible way to version an API with /v1 and /v2.
- Nested prefixes compose naturally for layered paths such as /api/v1/users.

### 8.2 Limitations

- The trailing slash rule surprises beginners. A prefix cannot end with / and a route written as / under a prefix produces a path that does end with /.
- Deeply nested prefixes across many routers are harder to trace by reading code.
- Running several API versions at once adds real maintenance work beyond the prefix itself.

### 8.3 Alternatives to consider

APIs can also be versioned with a request header or a query parameter instead of the path. GitHub uses a header for its REST API. Header versioning keeps URLs stable but is harder to test in a browser and to spot in logs. For most teams the URL prefix is the simpler choice.

---

## 9. Best Practices

- Write prefixes with a leading slash and no trailing slash such as /users.
- Under a prefix write the collection route as an empty string if you want the path to be exactly /users. Pick one style and use it everywhere.
- Use version prefixes only when you really need to support more than one version.
- Keep nesting shallow so the final path is easy to work out.

---

## 10. Real Company Usage

Stripe and many other public APIs put the version in the URL path such as /v1 which makes it visible in every request.

Large FastAPI codebases such as the full stack FastAPI template mount all API routers under one shared prefix like /api/v1 and give each domain router its own prefix like /users or /items.

During a migration two prefixed router sets often run side by side for a while. Old clients stay on v1 until they move to v2 and then v1 is retired.

---

## 11. Hands-on Project

This project nests three levels of prefix. A users router and an orders router sit inside a v1 router which is included under /api.

```python
from fastapi import APIRouter, FastAPI

users_router = APIRouter(prefix="/users")

@users_router.get("/")
def list_users():
    return {"users": []}

@users_router.get("/{user_id}")
def get_user(user_id: int):
    return {"user_id": user_id}

orders_router = APIRouter(prefix="/orders")

@orders_router.get("/{order_id}")
def get_order(order_id: int):
    return {"order_id": order_id}

v1_router = APIRouter(prefix="/v1")
v1_router.include_router(users_router)
v1_router.include_router(orders_router)

app = FastAPI()
app.include_router(v1_router, prefix="/api")

for path in app.openapi()["paths"]:
    print(path)
# /api/v1/users/
# /api/v1/users/{user_id}
# /api/v1/orders/{order_id}
```

Run it with fastapi dev hands.py and test the paths. GET /api/v1/orders/42 returns {"order_id": 42}. GET /api/v1/users/ returns {"users": []}. GET /api/v1/users without the slash returns a 307 redirect to /api/v1/users/ which browsers follow silently but some API clients do not. GET /v1/users/ returns 404 because the /api part is missing. Now change the list route to @users_router.get("") and confirm the path becomes /api/v1/users with no redirect.

---

## 12. Production Tips & Debugging

- If a route returns an unexpected 404 print app.openapi()["paths"] and compare the final path with what the client calls.
- If clients see a 307 redirect the route was probably written as / under a prefix and the client called it without the trailing slash.
- If the app fails at startup with A path prefix must not end with '/' remove the trailing slash from the prefix.
- Document your versioning plan when you run several prefixed versions at once.

> **Common mistake**
> 
> Writing APIRouter(prefix="/users/") with a trailing slash. FastAPI refuses it with an AssertionError when the module loads so the app does not start. The related mistake is writing the collection route as / under a prefix and then being surprised by 307 redirects from /users to /users/.

---

## 13. Summary

A prefix set once on a router applies to every route on it. It removes repetition and gives a clean way to version an API.

- Prefixes can be set on the router or at include time and they nest from outside in.
- A prefix must start with / and must not end with /.
- A route written as / under a prefix serves a path with a trailing slash so use an empty string if you want the exact path.
- The next topic covers Route Tags which organise the generated documentation.

