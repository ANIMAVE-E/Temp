# Depends()

*AI Engineer › FastAPI › Dependency Injection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/depends

This module covers dependency injection which is one of the most useful ideas in FastAPI. It starts with the core building block called Depends.

A dependency is just a function. Depends tells FastAPI to call that function for you and hand its result straight to your endpoint. Dependency injection simply means the endpoint receives what it needs from outside instead of creating it itself.

![A dependency function wrapped in Depends its result injected directly into the endpoint](../images/depends/1786055545859-109958131.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had the same pagination parsing logic for skip and limit copy pasted across a dozen endpoints. Extracting it into one function and injecting it with Depends removed all that duplication. Every endpoint needing pagination now declared one parameter and got the parsed and validated result automatically.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Shared logic needed across many endpoints like reading common query parameters or checking an API key is repetitive to write and maintain separately in each one. Copies also drift apart when one is fixed and the others are not.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Depends lets FastAPI call a shared function for you automatically injecting its result directly into any endpoint that declares it.

---

## 2. Core Concepts

### 2.1 A dependency is just a function

Any regular Python function or other callable with normal parameters and type hints qualifies as a dependency. It can be def or async def. You pass the function itself to Depends without calling it so write Depends(pagination_params) and not Depends(pagination_params()).

### 2.2 Declaring it with Depends

A parameter whose default is Depends wrapping the dependency function tells FastAPI to call that function and inject its return value. The modern style recommended in FastAPI docs puts it inside Annotated like this. pagination: Annotated[dict, Depends(pagination_params)]. Both styles behave the same.

### 2.3 When a dependency runs

FastAPI calls a dependency on every request before your endpoint function runs and passes the result in as a parameter. If the same dependency appears more than once in one request FastAPI calls it once and reuses the value. The next topics on nested dependencies explain this cache in more detail.

### 2.4 Dependencies can use FastAPI features too

A dependency function can accept Query Path Header Cookie or a Pydantic body just like an endpoint. FastAPI reads and validates those values from the request before calling it. They also appear in the generated docs for every endpoint that uses the dependency.

| Without Depends | With Depends |
|---|---|
| Shared logic copy-pasted per endpoint | Shared logic written once reused everywhere |
| Manual parsing inside every function | FastAPI calls the function and injects the result |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using Depends**
> 
> - Write the shared logic as a plain function.
> - Add a parameter to your endpoint typed with Depends wrapping that function.
> - A request arrives FastAPI calls the dependency function first.
> - Its return value is injected directly into your endpoint parameter.

![A request arriving the dependency running its result passed straight to the endpoint function](../images/depends/1786055549735-989643935.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The value of Depends becomes clear once the same logic is needed in more than one place. One shared function means one place to fix a bug.

![Logic copy-pasted per endpoint repetitive and prone to drifting versus logic as a shared dependency called once per request](../images/depends/1786055547886-900042711.png)

---

## 5. Examples

### 5.1 A simple example

A pagination dependency reading skip and limit reused across two different list endpoints. TestClient calls both endpoints to show the injected values.

```python
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

def pagination_params(skip: int = 0, limit: int = 10):
    return {"skip": skip, "limit": limit}

@app.get("/items")
def list_items(pagination: dict = Depends(pagination_params)):
    return {"pagination": pagination, "items": []}

@app.get("/orders")
def list_orders(pagination: dict = Depends(pagination_params)):
    return {"pagination": pagination, "orders": []}

client = TestClient(app)
print(client.get("/items").json())
print(client.get("/orders?skip=20&limit=5").json())
```

```text
{'pagination': {'skip': 0, 'limit': 10}, 'items': []}
{'pagination': {'skip': 20, 'limit': 5}, 'orders': []}
```

### 5.2 A slightly bigger example

A dependency reading and checking an API key from a header and returning the name of the calling service. Two protected endpoints reuse it.

```python
from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

VALID_KEYS = {"key-123": "billing-service", "key-456": "reports-service"}

def get_client_name(x_api_key: str = Header()):
    if x_api_key not in VALID_KEYS:
        raise HTTPException(status_code=401, detail="Invalid API key")
    return VALID_KEYS[x_api_key]

@app.get("/invoices")
def list_invoices(client_name: str = Depends(get_client_name)):
    return {"caller": client_name, "invoices": []}

@app.get("/reports")
def list_reports(client_name: str = Depends(get_client_name)):
    return {"caller": client_name, "reports": []}

client = TestClient(app)
print(client.get("/invoices", headers={"X-API-Key": "key-123"}).json())
print(client.get("/reports", headers={"X-API-Key": "wrong"}).status_code)
print(client.get("/reports").status_code)
```

```text
{'caller': 'billing-service', 'invoices': []}
401
422
```

Notice the last line. A request with no X-API-Key header never reaches the function body. The header is required so FastAPI rejects it with a 422 validation error. Only a wrong key reaches the check and gets the 401.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The FastAPI security tutorial builds a get_current_user dependency that reads a token and returns a user object. Real projects follow the same idea. Every endpoint that needs the logged in user declares this one dependency instead of repeating token parsing and lookup logic.

---

## 6. Code Implementation

A shared pagination dependency reused across two endpoints.

```python
from fastapi import FastAPI, Depends

app = FastAPI()

def pagination_params(skip: int = 0, limit: int = 10):
    return {"skip": skip, "limit": limit}

@app.get("/items")
def list_items(pagination: dict = Depends(pagination_params)):
    return {"pagination": pagination, "items": []}

@app.get("/orders")
def list_orders(pagination: dict = Depends(pagination_params)):
    return {"pagination": pagination, "orders": []}
```

---

## 7. Libraries & Ecosystem

- FastAPI providing Depends as its core dependency injection mechanism. The dependency system is part of FastAPI itself and not Starlette.
- typing.Annotated which lets you store a dependency declaration in a reusable type alias.
- The generated OpenAPI docs which show query and header parameters from dependencies the same way they show direct ones.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes duplicated logic across endpoints that share the same needs.
- Keeps endpoint functions focused with shared concerns extracted cleanly elsewhere.
- Composes naturally since a dependency can use other FastAPI parameters and even other dependencies.
- Makes testing easier because app.dependency_overrides can swap a dependency for a fake one in tests.

### 8.2 Limitations

- Overusing dependencies for simple one off logic adds unnecessary indirection.
- Tracing what a dependency does requires jumping to a separate function definition.
- Dependencies with side effects need careful thought about when they run relative to the endpoint.

### 8.3 Alternatives to consider

For logic used in only one endpoint writing it directly inline stays simpler than extracting a dependency just for that.

---

## 9. Best Practices

- Extract a dependency once logic is shared across two or more endpoints.
- Keep dependency functions focused on one clear responsibility.
- Name dependencies clearly since their name is what shows up wherever they are reused.
- Use Annotated aliases such as PageDep so the full Depends declaration is written once.

---

## 10. Real Company Usage

The official FastAPI tutorial implements authentication with dependencies such as get_current_user and OAuth2PasswordBearer. Most FastAPI codebases follow this approach.

Pagination filtering and sorting parameters are commonly extracted into shared dependencies across list endpoints.

Database session handling is one of the most common uses of Depends in real applications. Yield Dependencies later in this module shows how it works.

---

## 11. Hands-on Project

Here is a slightly bigger version for a product catalogue. The pagination dependency validates its own inputs with Query limits. It returns a small Page object. An Annotated alias called PageDep lets both endpoints reuse it in one short line.

```python
from typing import Annotated

from fastapi import Depends, FastAPI, Query
from fastapi.testclient import TestClient

app = FastAPI()

PRODUCTS = [
    {"id": i, "name": f"Product {i}", "price": 100 * i} for i in range(1, 26)
]

class Page:
    def __init__(self, skip: int, limit: int):
        self.skip = skip
        self.limit = limit

def page_params(
    skip: Annotated[int, Query(ge=0)] = 0,
    limit: Annotated[int, Query(ge=1, le=50)] = 10,
) -> Page:
    return Page(skip, limit)

PageDep = Annotated[Page, Depends(page_params)]

@app.get("/products")
def list_products(page: PageDep, max_price: int | None = None):
    rows = [p for p in PRODUCTS if max_price is None or p["price"] <= max_price]
    return {"total": len(rows), "items": [p["id"] for p in rows[page.skip : page.skip + page.limit]]}

@app.get("/orders")
def list_orders(page: PageDep):
    return {"skip": page.skip, "limit": page.limit, "orders": []}

client = TestClient(app)
print(client.get("/products").json())
print(client.get("/products?skip=5&limit=3&max_price=1000").json())
print(client.get("/orders?limit=2").json())
r = client.get("/products?limit=500")
print(r.status_code, r.json()["detail"][0]["msg"])
```

Running the file prints this. The last request asks for 500 rows and is rejected with a 422 by the dependency before list_products even runs.

```text
{'total': 25, 'items': [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]}
{'total': 10, 'items': [6, 7, 8]}
{'skip': 0, 'limit': 2, 'orders': []}
422 Input should be less than or equal to 50
```

---

## 12. Production Tips & Debugging

- If the same logic appears in three or more endpoints that is a strong signal to extract it as a dependency.
- Keep dependency functions simple enough to unit test independently of any actual HTTP request.
- Use clear descriptive names for dependency functions since they read almost like documentation at the call site.

> **Common mistake**
> 
> Calling the function inside Depends like Depends(pagination_params()). That passes the result of one call made at import time instead of the function itself and FastAPI cannot inject it per request.

---

## 13. Summary

Depends lets FastAPI call a shared function for you injecting its result directly into any endpoint declaring it.

- A dependency is just a plain function that FastAPI calls for you.
- It removes duplicated logic across endpoints sharing the same needs.
- Annotated aliases keep dependency declarations short and consistent.
- The next topic covers Reusable Dependencies going deeper into organising dependencies for reuse across a larger codebase.

