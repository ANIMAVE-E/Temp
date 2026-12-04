# Nested Models

*AI Engineer › FastAPI › Request Body* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/nested-models

The previous topic covered sending separate models as separate parameters. This topic covers something different. It puts one model inside another as a field.

This is for data that belongs together as one thing like an order that always has an address not two unrelated pieces sent side by side.

![An order model with an address model nested inside it as a field validated together as one shape](../images/nested-models/1786053117731-823789645.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A shipping team modeled orders where every order always has exactly one delivery address attached to it. Rather than sending address as a separate disconnected parameter they declared an Address model and nested it as a field inside the Order model. FastAPI validated the whole nested structure automatically rejecting an order the moment its address was missing a required field without any manual checking code.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some data has a natural fixed relationship like an order always having one address. Keeping that relationship explicit in the model rather than as two separate parameters keeps the code closer to how the real data actually works.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Pydantic models can contain other Pydantic models as fields. FastAPI validates the entire nested structure the same way it validates a flat one.

---

## 2. Core Concepts

### 2.1 A model as a field type

Declare a field with another model as its type and that field becomes a validated nested object not a plain dictionary. Inside your function you reach its values with dot access like order.address.city.

### 2.2 A list of nested models

A field can be a list of a model too. A type hint like list[Item] fits a list of items inside one order and Pydantic validates every element of the list against Item.

### 2.3 Deep nesting

Models can nest inside models that nest inside other models. FastAPI validates every level though very deep nesting can get harder to read.

### 2.4 Nested models versus multiple parameters

Nested models are for data that belongs together as one shape. Multiple parameters from the previous topic are for separate distinct pieces.

| Approach | When It Fits |
|---|---|
| Nested model (field) | Data always belongs together like order and address |
| Multiple parameters | Data is separate like item and an unrelated customer |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using nested models**
> 
> - Define the inner model first with its own fields and types.
> - Add a field on the outer model whose type is that inner model.
> - A client sends nested JSON matching that same shape.
> - FastAPI validates the outer model then the nested inner model field by field.

![Incoming JSON checked at the outer model level first then the inner nested model checked field by field](../images/nested-models/1786053121363-541710850.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Nesting is not limited to one model inside another. A field can be a list of models and in rare cases even a list of a list.

![One model nested inside another a list of models as a field and deeper nesting when genuinely needed](../images/nested-models/1786053119752-686890773.png)

---

## 5. Examples

### 5.1 A simple example

An Address model nested as a single field inside an Order model.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Address(BaseModel):
    city: str
    pincode: str

class Order(BaseModel):
    customer_name: str
    address: Address

@app.post("/orders")
def create_order(order: Order):
    return {
        "city": order.address.city,
        "address_type": type(order.address).__name__,
    }

client = TestClient(app)
body = {"customer_name": "Priya", "address": {"city": "Pune", "pincode": "411001"}}
print(client.post("/orders", json=body).json())
# {'city': 'Pune', 'address_type': 'Address'}
```

The address arrives as a real Address object not a dict. That is why order.address.city works with plain dot access.

### 5.2 A slightly bigger example

An Order model with a list of Item models nested inside it each item validated individually.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    quantity: int

class Order(BaseModel):
    customer_name: str
    items: list[Item]

@app.post("/orders")
def create_order(order: Order):
    return {"total_quantity": sum(item.quantity for item in order.items)}

client = TestClient(app)
good = {"customer_name": "Priya", "items": [{"name": "Pen", "quantity": 3}, {"name": "Notebook", "quantity": 2}]}
print(client.post("/orders", json=good).json())
# {'total_quantity': 5}

bad = {"customer_name": "Priya", "items": [{"name": "Pen", "quantity": 3}, {"name": "Notebook"}]}
print(client.post("/orders", json=bad).json()["detail"][0]["loc"])
# ['body', 'items', 1, 'quantity']
```

Each item in the list is validated on its own. When the second item misses quantity the error loc is body then items then 1 then quantity. The 1 is the list index so the error points to the second item exactly.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A travel booking system models a Booking with a nested Passenger model and a nested list of Segment models for each leg of the trip. Every level gets validated on arrival catching a malformed segment before it ever reaches booking logic without writing separate validation code for each nested piece.

---

## 6. Code Implementation

An order with a nested address and a nested list of items.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Address(BaseModel):
    street: str
    city: str
    zip_code: str

class Item(BaseModel):
    name: str
    quantity: int

class Order(BaseModel):
    customer_name: str
    address: Address
    items: list[Item]

@app.post("/orders")
def create_order(order: Order):
    return order

# Expected body:
# {
#   "customer_name": "Priya",
#   "address": {"street": "MG Road", "city": "Pune", "zip_code": "411001"},
#   "items": [{"name": "Notebook", "quantity": 2}]
# }
```

---

## 7. Libraries & Ecosystem

- Pydantic handling nested validation at every level automatically.
- The automatically generated docs expanding nested models into their full real shape.
- Python type hints like list[Item] describing the nested list shape directly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps data that belongs together as one cohesive shape instead of scattered parameters.
- Every level of nesting gets validated automatically with clear errors pointing to the exact nested field.
- The generated docs show the true real nested structure a client must send.

### 8.2 Limitations

- Very deep nesting can make both the model code and the JSON harder to read.
- A single invalid field deep inside a nested list still rejects the whole request.
- Renaming a nested model field is a genuine breaking change for every client sending it.

### 8.3 Alternatives to consider

If the pieces are unrelated separate parameters from the previous topic keep them cleanly independent instead of forcing a nested relationship.

---

## 9. Best Practices

- Nest models only where the real-world relationship is fixed like an order and its one address.
- Keep nesting to a reasonable depth splitting into separate endpoints if a shape grows too complex.
- Name nested models clearly since the generated docs show these names directly to API consumers.

---

## 10. Real Company Usage

The OpenAI Chat Completions API takes a request body with a messages field that is a list of objects each with its own role and content. That is a list of nested models in exactly the form shown in this topic.

GitHub webhook payloads nest full objects such as repository and sender inside one JSON body. A FastAPI service receiving them can mirror that structure with nested models.

E-commerce order systems commonly nest an address and a list of line items inside one order. HR systems do the same with an address and an emergency contact inside one employee record.

---

## 11. Hands-on Project

Here is the order endpoint with a nested address and a nested list of items tested with a correct body and with the common flat address mistake. TestClient from fastapi.testclient calls the app directly so you can run the file without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Address(BaseModel):
    street: str
    city: str
    zip_code: str

class Item(BaseModel):
    name: str
    quantity: int

class Order(BaseModel):
    customer_name: str
    address: Address
    items: list[Item]

@app.post("/orders")
def create_order(order: Order):
    return order

client = TestClient(app)

good = {
    "customer_name": "Priya",
    "address": {"street": "MG Road", "city": "Pune", "zip_code": "411001"},
    "items": [{"name": "Notebook", "quantity": 2}],
}
print(client.post("/orders", json=good).status_code)
# 200

flat = {
    "customer_name": "Priya",
    "street": "MG Road",
    "city": "Pune",
    "zip_code": "411001",
    "items": [{"name": "Notebook", "quantity": 2}],
}
r = client.post("/orders", json=flat)
print(r.status_code, [e["loc"] for e in r.json()["detail"]])
# 422 [['body', 'address']]
```

The correct body is accepted. The flat body fails with a single error at body then address because the address key is missing. Notice that street city and zip_code at the top level are not reported. Pydantic ignores unknown keys by default so they are dropped silently. Open slash docs as well and expand the Order schema to see Address and Item as their own nested shapes.

---

## 12. Production Tips & Debugging

- When a validation error mentions a deeply nested field path read it literally it names the exact broken field.
- Keep nested models in their own reusable classes so the same Address model can be reused across multiple outer models.
- Watch for a flat JSON body when the model expects a nested one. Pydantic ignores the unknown top level keys by default so the only error you see is the missing nested key.

> **Common mistake**
> 
> Sending address fields flat at the top level of the JSON body when the model actually expects them nested under an address key causing a confusing missing field error.

---

## 13. Summary

Nesting one Pydantic model inside another keeps data that belongs together as one validated shape.

- A field can be a single nested model a list of models or occasionally deeper still.
- FastAPI validates every level automatically with errors pointing to the exact nested field.
- The next topic covers optional fields for data that is not always required.

