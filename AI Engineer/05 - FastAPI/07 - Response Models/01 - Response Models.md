# Response Models

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/response-models

Every topic so far focused on validating what comes in. This module flips to the other side controlling exactly what an endpoint sends back.

response_model lets you declare the exact output shape of an endpoint separate from whatever internal object your function actually works with.

![An internal User model response_model set to UserOut the public shape with no password field](../images/response-models/1786054048256-691470758.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team returning a full internal User object directly from a login endpoint discovered password_hash was visible in the response. Declaring response_model as a separate UserOut model containing only id username and email fixed this cleanly. FastAPI filtered the output down to that exact shape automatically no matter what the function actually returned internally.

### 1.2 The business problem

> 💡 **The business problem**
> 
> The internal shape of data your code works with often differs from what should be exposed to a client and returning internal objects directly risks leaking fields that were never meant to be public.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> response_model declares the guaranteed output shape of an endpoint filtering and validating the return value against it automatically.

---

## 2. Core Concepts

### 2.1 Declaring response_model

Passing response_model to a path operation decorator tells FastAPI exactly what shape the output should be.

### 2.2 Filtering not just documenting

response_model is not just documentation FastAPI filters the return value down to that model dropping any extra fields.

### 2.3 Return type hint as an alternative

Since FastAPI 0.89 a return type hint such as def get_user() -> UserOut also sets the response model. FastAPI filters and validates the return value against it in the same way. If you pass response_model as well then response_model wins. The hint style reads cleaner while response_model is handy when your function returns a dict or a different class than the one you want to document.

### 2.4 Response validation not just request validation

The return value is validated against response_model too. If your function forgets a required field FastAPI raises a ResponseValidationError and the client gets a 500 Internal Server Error. That is a bug in your endpoint not in the client request so it is reported as a server error rather than a 422.

| Without response_model | With response_model |
|---|---|
| Whatever the function returns as is | Filtered and validated against a declared shape |
| Internal fields can leak accidentally | Only declared fields ever reach the client |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using response_model**
> 
> - Define a model describing exactly what the client should see.
> - Pass it as response_model on the path operation.
> - Return your normal internal object or dict from the function.
> - FastAPI filters and validates it down to that declared shape.

![A function returning a full internal object response_model filtering it down to only the declared fields](../images/response-models/1786054050331-321503428.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

response_model also feeds directly into the generated docs showing API consumers exactly what shape to expect back.

![response_model feeding the generated docs showing the exact guaranteed output shape](../images/response-models/1786054051915-500370668.png)

---

## 5. Examples

### 5.1 A simple example

A UserOut model excluding password_hash used as response_model on a get-user endpoint.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class UserOut(BaseModel):
    id: int
    username: str

fake_db = {7: {"id": 7, "username": "rahul", "password_hash": "x9f2k1"}}

@app.get("/users/{user_id}", response_model=UserOut)
def get_user(user_id: int):
    return fake_db[user_id]

client = TestClient(app)
print(client.get("/users/7").json())
```

Output

```text
{'id': 7, 'username': 'rahul'}
```

The function returned a raw dict that still had password_hash in it. response_model kept only the declared fields so the hash never left the server. TestClient from fastapi.testclient calls the app in process without starting a server so you can see the response at once. The Testing module covers it fully.

### 5.2 A slightly bigger example

An endpoint returning a full internal Product object filtered by response_model down to only customer-facing fields.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class ProductOut(BaseModel):
    sku: str
    name: str
    price: float

class Product(ProductOut):
    cost_price: float
    supplier: str

catalog = [
    Product(sku="P1", name="Steel bottle", price=499, cost_price=210, supplier="Acme Traders"),
    Product(sku="P2", name="Lunch box", price=349, cost_price=150, supplier="Acme Traders"),
]

@app.get("/products")
def list_products() -> list[ProductOut]:
    return catalog

client = TestClient(app)
for item in client.get("/products").json():
    print(item)
```

Output

```text
{'sku': 'P1', 'name': 'Steel bottle', 'price': 499.0}
{'sku': 'P2', 'name': 'Lunch box', 'price': 349.0}
```

This version uses the return type hint instead of response_model. Product inherits from ProductOut so returning a list of Product objects is valid for a type checker. FastAPI still trims each item down to ProductOut so cost_price and supplier stay private.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team at a fintech company enforced response_model on every single public endpoint as a hard rule specifically to prevent a class of bugs where an internal field like an account risk score could accidentally leak through an endpoint that was never meant to expose it. This became their main safety net against accidental data exposure.

---

## 6. Code Implementation

A login endpoint returning a filtered UserOut shape instead of the full internal User object.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class User(BaseModel):
    id: int
    username: str
    email: str
    password_hash: str

class UserOut(BaseModel):
    id: int
    username: str
    email: str

@app.get("/users/{user_id}", response_model=UserOut)
def get_user(user_id: int):
    user = User(id=user_id, username="priya", email="priya@example.com", password_hash="secret")
    return user  # password_hash is filtered out automatically
```

---

## 7. Libraries & Ecosystem

- FastAPI providing response_model as a path operation option.
- Pydantic validating and filtering the return value against the declared model.
- The automatically generated docs rendering the response_model as the documented output shape.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Guards against accidentally leaking internal fields even if the function returns more data than it should.
- Documents the exact output shape clearly for anyone consuming the API.
- Catches a real bug where a function returns the wrong shape of data entirely.

### 8.2 Limitations

- Filtering the return value adds a small amount of overhead on every response.
- A missing field that response_model expects but the function forgot to provide causes a real server error.
- Maintaining separate internal and response models means keeping both in sync as fields evolve.

### 8.3 Alternatives to consider

For very simple internal endpoints where leaking data is not a real concern skipping response_model and returning a plain dict directly can be acceptable.

---

## 9. Best Practices

- Use response_model on every endpoint that returns data containing sensitive or internal fields.
- Keep response models named clearly distinct from their internal counterparts like UserOut versus User.
- Treat a response_model validation failure as a real bug in the endpoint not something to silence.

---

## 10. Real Company Usage

The official FastAPI tutorial teaches the separate input and output model pattern such as UserIn and UserOut as the standard way to keep passwords out of responses.

Teams that publish an API for outside developers lean on response models because the same model drives the OpenAPI schema that client code generators read.

Internal admin tools often keep one internal model and a few response models so each audience sees only the fields meant for it.

---

## 11. Hands-on Project

Here is a working endpoint demonstrating response_model filtering out a sensitive field.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class User(BaseModel):
    id: int
    username: str
    email: str
    password_hash: str

class UserOut(BaseModel):
    id: int
    username: str
    email: str

@app.get("/users/{user_id}", response_model=UserOut)
def get_user(user_id: int):
    user = User(id=user_id, username="priya", email="priya@example.com", password_hash="secret")
    return user

@app.get("/broken/{user_id}", response_model=UserOut)
def broken_user(user_id: int):
    return {"id": user_id, "username": "priya"}

client = TestClient(app, raise_server_exceptions=False)
print(client.get("/users/1").json())
print(client.get("/broken/1").status_code)
print(list(app.openapi()["components"]["schemas"]["UserOut"]["properties"]))
```

Output

```text
{'id': 1, 'username': 'priya', 'email': 'priya@example.com'}
500
['id', 'username', 'email']
```

The first call shows password_hash filtered out even though the function returned the full User object. The second call returns 500 because the function forgot email and response validation caught it. The last line shows that the generated docs list only the UserOut fields. Open /docs while the app runs with uvicorn to see the same schema in the browser.

---

## 12. Production Tips & Debugging

- If a response is unexpectedly missing a field check whether response_model actually declares it.
- If a response_model validation error shows up in logs that is a real bug the function is returning the wrong shape.
- Audit every endpoint returning sensitive internal models to confirm response_model is actually applied.

> **Common mistake**
> 
> Returning an internal model directly with no response_model set trusting that no one will notice extra fields leaking through the response.

---

## 13. Summary

response_model declares the guaranteed output shape of an endpoint filtering and validating the return value against it automatically.

- It protects against accidentally leaking internal or sensitive fields.
- It keeps the generated docs accurate about what a client will actually receive.
- The next topic covers Include Fields controlling response_model output at a finer level.

