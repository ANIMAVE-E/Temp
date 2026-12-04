# POST

*AI Engineer › FastAPI › API Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/post

The previous topic covered GET which is used to read data. This topic covers POST the HTTP method used to create new data. Along with GET it is one of the two methods you will write most often in any API.

POST behaves quite differently from GET. It carries a request body and it is not idempotent. Understanding both of these points is what lets you build a create endpoint that behaves correctly when real users click twice or a mobile network retries a request.

![A client sending a POST request with data a new record being created and the response confirming that creation](../images/post/1786049859516-712018709.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a signup form needed a way for new users to submit their name email and password and have a new account created on the server. A POST endpoint fit this perfectly. The form data travelled as a JSON request body and each successful submission created exactly one new user record. That is the create operation POST is built for.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An API needs a way to accept a structured chunk of data from a client and use it to create something new on the server. GET is meant for reading and does not carry a request body in normal use so it cannot do this job.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> POST is the standard method for creating new data. The data travels in the request body and FastAPI combined with Pydantic validates it automatically before your function runs. Pydantic models get a full module of their own later in this course.

---

## 2. Core Concepts

### 2.1 What POST is for

POST is used to create a new resource on the server like a new user a new order or a new comment.

### 2.2 Carrying a request body

Unlike GET a POST request carries a request body. This body holds the data needed to create the new resource and is usually sent as JSON. Request bodies are covered in full depth in the request body module later in this course.

### 2.3 Not idempotent

POST is not idempotent. Calling it once creates one new resource. Calling it again with the exact same data creates a second separate resource. GET is the opposite since reading the same item ten times changes nothing on the server.

### 2.4 Pairing with Pydantic for validation

A POST endpoint in FastAPI typically accepts a Pydantic model as its parameter. FastAPI reads the JSON body and checks it against the fields and types of that model. If a field is missing or has the wrong type the client gets a 422 error and your function never runs.

### 2.5 Defining a POST route in FastAPI

In FastAPI a POST route is defined using the app dot post decorator with the request body declared as a Pydantic model parameter. By default FastAPI answers with status 200. For a create endpoint it is better to pass status_code=201 to the decorator since 201 Created is the status HTTP defines for a new resource.

| Property | GET | POST |
|---|---|---|
| Purpose | Read data | Create new data |
| Request body | Not used | Carries the new data |
| Idempotent | Yes | No |
| Typical success status | 200 OK | 201 Created |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling a POST request in FastAPI**
> 
> - A client sends a POST request to a path like slash items with a JSON request body containing the new data.
> - FastAPI matches that path to the function decorated with app dot post for it.
> - The request body is validated against the declared Pydantic model. Invalid data gets a 422 response here.
> - The function creates the new resource and returns it usually with a 201 Created status.

![A POST request carrying a request body holding the actual data needed to create something new](../images/post/1786049861542-941866342.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Unlike GET calling POST once creates one new record and calling it again with the exact same data creates a separate second record. POST is not idempotent.

![Calling POST once creating one new record calling POST again creating a completely separate second record](../images/post/1786049863044-960106337.png)

The raw JSON in a POST request body is automatically converted into a validated typed Python object through a Pydantic model covered in depth in a later module.

![A raw JSON request body converted by a Pydantic model into a validated typed Python object](../images/post/1786049864735-614507031.png)

---

## 5. Examples

### 5.1 A simple example

A POST endpoint accepting a name and price and adding a new item to a list. FastAPI's TestClient lets you call it straight from Python without starting a server. The second call leaves out price so validation rejects it.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

items = []

@app.post("/items", status_code=201)
def create_item(item: Item):
    items.append(item)
    return item

client = TestClient(app)
r = client.post("/items", json={"name": "Notebook", "price": 49.5})
print(r.status_code, r.json())
r = client.post("/items", json={"name": "Pen"})
print(r.status_code, r.json()["detail"][0]["msg"], r.json()["detail"][0]["loc"])

# 201 {'name': 'Notebook', 'price': 49.5}
# 422 Field required ['body', 'price']
```

### 5.2 A slightly bigger example

A POST endpoint creating a new order. It accepts a customer id and a list of items and returns the new order with an id assigned by the server. Sending the same body twice creates two orders which shows non idempotency in action.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class OrderIn(BaseModel):
    customer_id: int
    items: list[str]

orders = {}
next_id = 1

@app.post("/orders", status_code=201)
def create_order(order: OrderIn):
    global next_id
    new_order = {"id": next_id, **order.model_dump()}
    orders[next_id] = new_order
    next_id += 1
    return new_order

client = TestClient(app)
body = {"customer_id": 7, "items": ["pen", "notebook"]}
print(client.post("/orders", json=body).json())
print(client.post("/orders", json=body).json())
print(len(orders))

# {'id': 1, 'customer_id': 7, 'items': ['pen', 'notebook']}
# {'id': 2, 'customer_id': 7, 'items': ['pen', 'notebook']}
# 2
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A checkout flow on an e-commerce platform uses a POST endpoint to place an order. The cart contents travel in the request body. The server creates a new order record and returns the order id to the customer. Because a retry on a flaky mobile network could place the same order twice such endpoints often accept an idempotency key header so the server can recognise a repeated request.

---

## 6. Code Implementation

A POST endpoint using a Pydantic model to validate the incoming request body and returning 201 Created on success.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

items = []

@app.post("/items", status_code=201)
def create_item(item: Item):
    items.append(item)
    return {"message": "Item created", "item": item}
```

---

## 7. Libraries & Ecosystem

- Pydantic providing the model classes used to declare and validate a POST request body.
- Starlette the toolkit underneath FastAPI that reads the raw request and its body.
- FastAPI's TestClient for calling POST endpoints from Python tests without running a server.
- Postman and curl for sending test POST requests by hand. For example curl -X POST with -H Content-Type application/json and a -d JSON body.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- POST supports a structured request body so you can send complex nested data.
- Combined with Pydantic the incoming data is validated automatically before your function runs.
- It clearly signals the intent to create something new which is different from the read intent of GET.

### 8.2 Limitations

- POST responses are generally not cached by browsers and proxies unlike GET.
- Because it is not idempotent an accidental duplicate request such as a double click can create two separate records.
- It needs a little more setup than a GET endpoint since you define a Pydantic model for the body.

### 8.3 Alternatives to consider

If you are updating an existing resource rather than creating a new one PUT or PATCH are the better fit. They are covered in the next two topics.

---

## 9. Best Practices

- Always use a Pydantic model to define and validate a POST request body rather than accepting raw unvalidated data.
- Return status 201 with the created resource including its new id so the client knows exactly what was stored.
- Use idempotency keys for critical POST operations like payments so an accidental duplicate request is handled safely.

---

## 10. Real Company Usage

Every signup form checkout flow and comment submission on the web relies on a POST endpoint to create that new data.

Stripe's public API is a well known example of idempotency keys. A client sends an Idempotency-Key header with a POST request and if the same key arrives again Stripe returns the first result instead of charging the customer twice.

The HTTP standard RFC 9110 defines POST as a method whose meaning depends on the target resource and REST style APIs use it as the standard way to create a new resource in a collection.

---

## 11. Hands-on Project

Here is a small items API built around POST. The TestClient loop at the bottom sends the same body three times.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

items = []

@app.post("/items", status_code=201)
def create_item(item: Item):
    items.append(item)
    return {"message": "Item created", "item": item, "total": len(items)}

client = TestClient(app)
for _ in range(3):
    r = client.post("/items", json={"name": "Notebook", "price": 49.5})
    print(r.status_code, r.json())

# 201 {'message': 'Item created', 'item': {'name': 'Notebook', 'price': 49.5}, 'total': 1}
# 201 {'message': 'Item created', 'item': {'name': 'Notebook', 'price': 49.5}, 'total': 2}
# 201 {'message': 'Item created', 'item': {'name': 'Notebook', 'price': 49.5}, 'total': 3}
```

Run the file and watch the total go up on every call. Three identical requests created three separate items not one. That is exactly what not idempotent means in practice. You can also run the app with fastapi dev and send the same body three times from the slash docs page to see the same result.

---

## 12. Production Tips & Debugging

- If a POST request fails with 422 read the detail list in the response. Its loc field points at the exact field such as body then price.
- Watch for accidental duplicate submissions like a form submitted twice. Disable the submit button after the first click and use idempotency keys for critical operations.
- Return the newly created resource with its id so the client does not need a second GET to find out what was stored.

> **Common mistake**
> 
> Using GET to create data because it felt simpler. GET requests can be cached prefetched or repeated by browsers and crawlers and they do not carry a request body in normal use. Creating data should always go through POST.

---

## 13. Summary

POST is the HTTP method used to create new data. It carries that data in a request body and unlike GET it is not idempotent.

- It pairs naturally with Pydantic models for automatic request body validation.
- It is defined in FastAPI using the app dot post decorator and should usually return status 201 Created.
- The next topic covers PUT the method used to fully replace an existing resource.

