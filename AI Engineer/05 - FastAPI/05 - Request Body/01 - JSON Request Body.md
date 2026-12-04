# JSON Request Body

*AI Engineer › FastAPI › Request Body* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/json-request-body

The last two modules covered path and query parameters both living in the URL. This module covers the request body where structured data lives when a URL alone is not enough.

A JSON request body is how a client sends real structured data to your API and FastAPI reads it directly into a validated Python object.

![Raw JSON in a request body read by a Pydantic model becoming a validated typed Python object](../images/json-request-body/1786052831570-919674539.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a signup form needed to send a name an email and a password together to the server in one request. None of these fit in a URL they are real data not identifiers or filters. Sending them as a JSON request body and declaring a matching Pydantic model in FastAPI meant the entire object arrived already validated. A missing email or an invalid type was rejected automatically before the signup logic ever ran.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A URL is a poor place for real structured data. It has length limits and it exposes everything in logs and browser history. Some operations need a proper separate place to send that data.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A JSON request body carries structured data separately from the URL. FastAPI reads it directly into a Pydantic model validating every field automatically before your function runs.

---

## 2. Core Concepts

### 2.1 What a request body is

The request body is a separate part of an HTTP request distinct from the URL and its headers that carries the actual data payload.

### 2.2 Declaring a body with Pydantic

You define a Pydantic model describing the shape of your data then use it as a function parameter. FastAPI reads the incoming JSON directly into it.

### 2.3 Automatic parsing and validation

FastAPI parses the raw JSON and checks every field against your model. Pydantic also converts compatible values where it safely can. A price sent as the number 5 or even the string "5" becomes the float 5.0 while a value like "five" is rejected. This is the same pattern already covered for path and query parameters.

### 2.4 Body versus path and query

A path parameter identifies a resource. A query parameter filters or refines a request. A body carries an actual structured payload usually for creating or updating something.

### 2.5 Which methods typically use a body

POST PUT and PATCH covered in an earlier module typically carry a request body. GET HEAD and DELETE generally do not.

| Location | Typical Use |
|---|---|
| Path parameter | Identifies a specific resource |
| Query parameter | Filters sorts or refines a request |
| Request body | Carries structured data to create or update something |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow reading a JSON request body**
> 
> - Define a Pydantic model describing the expected shape of the data.
> - Use that model as a parameter in your path operation function.
> - A client sends JSON in the request body matching that shape.
> - FastAPI parses and validates it then passes a real Python object into your function.

![A POST request with headers and a body the body carrying the actual JSON data](../images/json-request-body/1786052833914-281601553.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Pydantic checks every field in the incoming body against your model. If every field matches it builds the object. If one fails it rejects the request naming the exact field.

![Pydantic checking every field against the model creating the object if all match rejecting and naming the field if one fails](../images/json-request-body/1786052836061-736766472.png)

Path query and body each hold a different kind of data and choosing the right one for a given value is a real design decision.

![Path identifying a resource query filtering or refining body carrying a real structured payload](../images/json-request-body/1786052838261-995056634.png)

---

## 5. Examples

### 5.1 A simple example

A create item endpoint accepting a name and a price in the request body.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

@app.post("/items")
def create_item(item: Item):
    return {"name": item.name, "price_with_gst": round(item.price * 1.18, 2)}

client = TestClient(app)
print(client.post("/items", json={"name": "Notebook", "price": 100}).json())
# {'name': 'Notebook', 'price_with_gst': 118.0}
```

The client sends price as the whole number 100 and Pydantic turns it into the float 100.0. The function works with item.name and item.price as normal attributes and adds 18 percent GST.

### 5.2 A slightly bigger example

A create order endpoint accepting a customer id a list of items and a shipping address together.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Order(BaseModel):
    customer_id: int
    items: list[str]
    shipping_address: str

@app.post("/orders")
def create_order(order: Order):
    return {"customer_id": order.customer_id, "item_count": len(order.items)}

client = TestClient(app)
body = {
    "customer_id": "42",
    "items": ["Notebook", "Pen", "Stapler"],
    "shipping_address": "12 MG Road Pune",
}
print(client.post("/orders", json=body).json())
# {'customer_id': 42, 'item_count': 3}
```

The body carries three fields of different types. Notice that customer_id was sent as the string "42" and Pydantic converted it to the int 42. The shipping address is a single string here. The Nested Models topic later in this module shows how to give it its own fields.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A payment processing API accepts an amount a currency and a payment method as a JSON request body. Every field is validated before any actual payment logic runs so a malformed or missing field never reaches the part of the system that moves money.

---

## 6. Code Implementation

A create item endpoint reading a JSON body through a Pydantic model.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

@app.post("/items")
def create_item(item: Item):
    return {"message": "Item created", "item": item}

# POST /items with body {"name": "Notebook", "price": 5.0}  -> works
# POST /items with body {"name": "Notebook"}                 -> 422 error, price is missing
```

---

## 7. Libraries & Ecosystem

- Pydantic providing the BaseModel class and all the validation logic behind a request body.
- Starlette reading the raw bytes of the request body. FastAPI then decodes the JSON and hands it to Pydantic for validation.
- The automatically generated docs showing the exact expected shape of a request body.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A request body can carry large complex structured data that a URL simply cannot hold.
- Every field is validated automatically before your logic runs.
- The same model doubles as documentation since it defines exactly what a client should send.

### 8.2 Limitations

- Not every HTTP method supports a request body in a standard expected way.
- A body needs its own dedicated Pydantic model adding a small amount of upfront structure.
- Debugging a body validation error means reading the JSON payload carefully not just the URL.

### 8.3 Alternatives to consider

For small pieces of identifying or filtering data path and query parameters covered in the previous two modules remain the better fit.

---

## 9. Best Practices

- Use a request body for anything that creates or updates structured data.
- Define a dedicated Pydantic model for every distinct body shape rather than reusing one loosely across endpoints.
- Keep path and query parameters for identifying and filtering and reserve the body for the actual payload.

---

## 10. Real Company Usage

Razorpay's Orders API is a good Indian example. A server creates an order by sending a POST request whose JSON body carries the amount in paise the currency and a receipt id.

The OpenAI Chat Completions API takes a JSON body with the model name and a list of messages. The AI engineering parts of this course send exactly this kind of body many times.

Payment and signup APIs rely on strict body validation so that a malformed amount or a missing email is rejected before it reaches logic that moves money or creates an account.

---

## 11. Hands-on Project

Here is the create item endpoint again with three test requests. TestClient from fastapi.testclient calls the app directly in Python so you can run the file and see real responses without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

@app.post("/items")
def create_item(item: Item):
    return {"message": "Item created", "item": item}

client = TestClient(app)

ok = client.post("/items", json={"name": "Notebook", "price": 5.0})
print(ok.status_code, ok.json())
# 200 {'message': 'Item created', 'item': {'name': 'Notebook', 'price': 5.0}}

missing = client.post("/items", json={"name": "Notebook"})
error = missing.json()["detail"][0]
print(missing.status_code, error["type"], error["loc"])
# 422 missing ['body', 'price']

wrong = client.post("/items", json={"name": "Notebook", "price": "five"})
error = wrong.json()["detail"][0]
print(wrong.status_code, error["type"], error["loc"])
# 422 float_parsing ['body', 'price']
```

The first request is valid and the item comes back as JSON. The second leaves out price and gets a 422 error of type missing. The third sends text where a number belongs and gets float_parsing. In both errors loc says body then price so you know the problem is in the request body and exactly which field failed. Your function never runs for either bad request. You can try the same three requests by hand from slash docs.

---

## 12. Production Tips & Debugging

- If a request body seems to fail validation unexpectedly check the raw JSON being sent against your Pydantic model field by field.
- Use the automatically generated docs to confirm the exact shape a client should send.
- Keep body models focused on one specific operation rather than one giant model reused everywhere.

> **Common mistake**
> 
> Trying to send structured real data through query parameters instead of a request body running into URL length limits and messy hard to read requests for something a body would have handled cleanly.

---

## 13. Summary

A JSON request body carries structured data separately from the URL. FastAPI reads it into a Pydantic model validating every field automatically.

- POST PUT and PATCH typically carry a body while GET HEAD and DELETE generally do not.
- A dedicated model for each body shape keeps validation clear and specific.
- The next topic covers using multiple request bodies together on a single endpoint.

