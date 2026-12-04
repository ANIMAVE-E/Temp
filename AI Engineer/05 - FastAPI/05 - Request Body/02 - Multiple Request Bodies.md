# Multiple Request Bodies

*AI Engineer › FastAPI › Request Body* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/multiple-request-bodies

The previous topic covered a single JSON request body. This topic covers using more than one Pydantic model as parameters on the same endpoint and how FastAPI structures the body when you do.

This comes up whenever a single request needs two separate distinct pieces of data together like an item and the customer placing it.

![Item and customer both nested under their own key in one JSON body](../images/multiple-request-bodies/1786052929018-566329721.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an order endpoint needed both item details and customer details in the same request but these were two separate unrelated concepts not one combined model. Declaring both as separate parameters let FastAPI automatically nest them under their own keys in the incoming JSON item and customer each validated against its own model without the team needing to build one large awkward combined model just to satisfy a single endpoint.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some requests need two or more distinct pieces of structured data at once. Forcing them into one combined model can feel unnatural when the concepts are separate.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FastAPI lets you declare more than one Pydantic model as a parameter. It automatically nests each one under its own key in the expected JSON body.

---

## 2. Core Concepts

### 2.1 One model a direct body

With a single Pydantic model parameter the entire request body is that model no extra nesting.

### 2.2 Two or more models automatic nesting

Add a second model parameter and FastAPI expects the body to nest both under their own parameter names as keys.

### 2.3 Mixing a model with a scalar value

A plain scalar parameter like quantity: int is not read from the body. FastAPI treats any simple type without a marker as a query parameter even when a model sits beside it. To put the scalar inside the JSON body you declare it with Body as in quantity: Annotated[int, Body()]. FastAPI then nests it under its own key next to the model.

### 2.4 This changes the expected JSON shape

Adding a second body parameter changes the shape of JSON a client must send. The old flat body no longer matches so this is not backward compatible with a single model body. If you want a single model wrapped under its name from day one you can declare it with Body(embed=True).

| Parameters | Expected Body Shape |
|---|---|
| item: Item | {"name": ..., "price": ...} |
| item: Item and customer: Customer | {"item": {...}, "customer": {...}} |
| item: Item and quantity: Annotated[int, Body()] | {"item": {...}, "quantity": 3} |
| item: Item and quantity: int | Body is the flat item and quantity becomes a query parameter |
| item: Annotated[Item, Body(embed=True)] | {"item": {...}} |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using multiple body parameters**
> 
> - Define two or more separate Pydantic models for the distinct pieces of data.
> - Add both as parameters on your path operation function.
> - A client sends one JSON body nesting each piece under its parameter name.
> - FastAPI validates each nested part against its own model.

![A single model parameter meaning the body is that model directly two model parameters meaning the body nests both under their names](../images/multiple-request-bodies/1786052931284-267191124.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A scalar declared with Body sits inside the same JSON body under its own key the way a second model would. Without Body the same scalar would move to the query string instead.

![An item model and a scalar quantity value both nested under their own key in one JSON body](../images/multiple-request-bodies/1786052933107-299023937.png)

---

## 5. Examples

### 5.1 A simple example

An order endpoint accepting an item model and a separate quantity value together.

```python
from typing import Annotated
from fastapi import Body, FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

@app.post("/orders")
def create_order(item: Item, quantity: Annotated[int, Body()]):
    return {"item": item.name, "total": item.price * quantity}

client = TestClient(app)
body = {"item": {"name": "Pen", "price": 10}, "quantity": 3}
print(client.post("/orders", json=body).json())
# {'item': 'Pen', 'total': 30.0}
```

The quantity is declared with Body so it travels inside the JSON next to the item. Leave out Body and FastAPI would expect quantity in the URL as ?quantity=3 instead and this same request would fail.

### 5.2 A slightly bigger example

A checkout endpoint accepting an item model a customer model and a shipping address model three distinct pieces nested together.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

class Customer(BaseModel):
    name: str
    email: str

class ShippingAddress(BaseModel):
    city: str
    pincode: str

@app.post("/checkout")
def checkout(item: Item, customer: Customer, address: ShippingAddress):
    return {"message": f"{item.name} for {customer.name} ships to {address.city}"}

client = TestClient(app)
body = {
    "item": {"name": "Notebook", "price": 5.0},
    "customer": {"name": "Priya", "email": "priya@example.com"},
    "address": {"city": "Pune", "pincode": "411001"},
}
print(client.post("/checkout", json=body).json())
# {'message': 'Notebook for Priya ships to Pune'}
```

Three models give three top level keys in the body. Each part is validated against its own model and a mistake in the address is reported under address without touching the item or customer checks.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A booking platform accepts a trip model and a passenger model as two separate parameters on the same endpoint. Each one is validated against its own rules and the resulting JSON stays organized with trip details and passenger details clearly separated under their own keys.

---

## 6. Code Implementation

An endpoint combining two separate models in one request. Each model becomes a top level key named after its parameter.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

class Customer(BaseModel):
    name: str
    email: str

@app.post("/orders")
def create_order(item: Item, customer: Customer):
    return {"item": item, "customer": customer}

# Expected body:
# {
#   "item": {"name": "Notebook", "price": 5.0},
#   "customer": {"name": "Priya", "email": "priya@example.com"}
# }
```

---

## 7. Libraries & Ecosystem

- Pydantic handling the nested validation for each individual model.
- The automatically generated docs showing the exact nested shape a client should send.
- Body from fastapi which moves a scalar value into the JSON body and with embed=True wraps even a single model under its own key.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps distinct concepts as separate focused models instead of one large combined one.
- Each nested part is validated independently with clear specific error messages.
- The automatically generated docs reflect the real nested shape accurately.

### 8.2 Limitations

- The expected JSON shape changes the moment you add a second body parameter a genuine breaking change for existing clients.
- Deeply nested bodies with many parameters can become harder to read at a glance.
- Clients need clear documentation of this nested shape since it is less obvious than a flat single model body.

### 8.3 Alternatives to consider

If the pieces are not separate concepts a single combined model or nested models within one model covered in the next topic may be simpler and clearer.

---

## 9. Best Practices

- Use multiple body parameters only when the pieces are distinct separate concepts.
- Document the resulting nested shape clearly since it changes the moment a second model is added.
- Prefer a single model with nested models covered next when the pieces belong together.

---

## 10. Real Company Usage

The FastAPI documentation itself teaches this pattern with an item model and a user model sent together plus an extra importance value declared with Body. Reading that page alongside this topic is worthwhile.

Some public APIs wrap the payload under a named key so that more keys can be added later without breaking existing clients. Body(embed=True) gives a single model exactly that wrapped shape.

Checkout flows on e-commerce platforms often send item customer and shipping details as separate parts of one request so each part can be validated and reused on its own.

---

## 11. Hands-on Project

Here is the order endpoint with two models plus a second endpoint that wraps a single model using Body(embed=True). TestClient from fastapi.testclient calls the app directly so you can run the file and see real responses without starting a server.

```python
from typing import Annotated
from fastapi import Body, FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

class Customer(BaseModel):
    name: str
    email: str

@app.post("/orders")
def create_order(item: Item, customer: Customer):
    return {"item": item, "customer": customer}

@app.post("/wrapped")
def create_wrapped(item: Annotated[Item, Body(embed=True)]):
    return item

client = TestClient(app)

nested = {
    "item": {"name": "Notebook", "price": 5.0},
    "customer": {"name": "Priya", "email": "priya@example.com"},
}
print(client.post("/orders", json=nested).json())
# {'item': {'name': 'Notebook', 'price': 5.0}, 'customer': {'name': 'Priya', 'email': 'priya@example.com'}}

flat = {"name": "Notebook", "price": 5.0}
r = client.post("/orders", json=flat)
print(r.status_code, [e["loc"] for e in r.json()["detail"]])
# 422 [['body', 'item'], ['body', 'customer']]

print(client.post("/wrapped", json={"item": flat}).json())
# {'name': 'Notebook', 'price': 5.0}
```

The nested body works and both parts come back. The old flat shape is rejected with a 422 error and the loc values show FastAPI expected item and customer keys inside the body. The wrapped endpoint expects its single model under the item key. Open slash docs as well and compare the request body schema of the two endpoints.

---

## 12. Production Tips & Debugging

- If a request body fails validation unexpectedly after adding a second parameter check whether the client is still sending the old flat shape instead of the new nested one.
- Use the automatically generated docs to confirm the exact expected nesting before debugging further.
- Communicate a body shape change like this clearly to any existing client since it is a genuine breaking change.

> **Common mistake**
> 
> Adding a second model parameter to an existing endpoint without realizing this changes the expected request body shape breaking every existing client still sending the old flat structure.

---

## 13. Summary

Declaring more than one Pydantic model as a parameter tells FastAPI to expect a JSON body with each one nested under its own key.

- A scalar value joins the body only when it is declared with Body. A plain int or str stays a query parameter.
- This changes the expected body shape a genuine consideration for existing clients.
- The next topic covers nested models embedding one model inside another for related data.

