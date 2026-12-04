# Global Exception Handler

*AI Engineer › FastAPI › Exception Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/global-exception-handler

The previous topic ended with custom exceptions that still need something to turn them into an HTTP response. This topic covers exactly that. An exception handler is registered once and then works for the whole application.

An exception handler catches a specific exception type wherever it is raised across the entire app and builds one consistent response for it.

![A custom exception raised anywhere in the app caught by a registered exception_handler one consistent response built](../images/global-exception-handler/1786055403636-21679503.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team with dozens of endpoints was catching OutOfStock separately inside every single one. Each place converted it to a 409 response with slightly different wording. Registering one global exception_handler for OutOfStock removed all of that repeated code at once. Every endpoint raising it now got the exact same response automatically.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Catching and converting the same custom exception separately in every endpoint is repetitive and different developers handling it slightly differently leads to an inconsistent API.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A global exception handler catches a specific exception type anywhere it is raised converting it to a consistent response in exactly one place.

---

## 2. Core Concepts

### 2.1 Registering a handler

app.exception_handler used as a decorator registers a function for one exception class. The handler runs when that class or any subclass of it is raised and not caught inside the endpoint. The handler can be a normal def or an async def. FastAPI docs use async def since a handler usually just builds a response.

### 2.2 One handler every matching endpoint

A single registered handler applies across the entire application no need to repeat catching logic in every endpoint.

### 2.3 Building the response inside the handler

The handler receives two arguments. The first is the Request so you can read the path or headers. The second is the raised exception object so you can read the attributes you stored on it. It must return a Response such as JSONResponse with the status code and body you want.

### 2.4 Handling multiple exception types

Several handlers can be registered with one per exception type. When a raised exception matches more than one handler the most specific class wins. Starlette walks the class hierarchy of the exception and picks the first registered match. So a handler for OutOfStock beats a handler for its parent AppError.

### 2.5 Handlers versus try except

A try except inside an endpoint still works and runs first. Only an exception that escapes the endpoint reaches a global handler. This means a local try except is the way to override the global behaviour for one special endpoint.

| Without a global handler | With a global handler |
|---|---|
| Every endpoint catches and converts manually | One function handles it for the whole app |
| Inconsistent responses across endpoints | Guaranteed consistent response everywhere |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow registering an exception handler**
> 
> - Define the custom exception from the previous topic.
> - Write a handler function building the correct response for it.
> - Register it once with app.exception_handler.
> - Every endpoint raising that exception now gets the same handled response automatically.

![app.exception_handler registered once at startup applying to every matching endpoint across the app](../images/global-exception-handler/1786055405715-296268222.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Several distinct exception types and even a catch-all for the base Exception class can each have their own dedicated handler.

![OutOfStock InsufficientFunds and a generic Exception each with its own registered handler](../images/global-exception-handler/1786055407463-162716556.png)

---

## 5. Examples

### 5.1 A simple example

One handler converts OutOfStock into a 409 response. Two different endpoints raise it and both get the same body without any try except in either of them.

```python
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

app = FastAPI()

class OutOfStock(Exception):
    def __init__(self, item_name: str):
        self.item_name = item_name

@app.exception_handler(OutOfStock)
async def out_of_stock_handler(request: Request, exc: OutOfStock):
    return JSONResponse(status_code=409, content={"error": f"{exc.item_name} is out of stock"})

@app.get("/items/{name}/buy")
def buy(name: str):
    raise OutOfStock(name)

@app.get("/cart/{name}/add")
def add_to_cart(name: str):
    raise OutOfStock(name)

client = TestClient(app)
for url in ["/items/laptop/buy", "/cart/mouse/add"]:
    r = client.get(url)
    print(r.status_code, r.json())
```

```text
409 {'error': 'laptop is out of stock'}
409 {'error': 'mouse is out of stock'}
```

### 5.2 A slightly bigger example

A shared base class AppError carries the status code and an error code as class attributes. One handler registered for AppError then covers every subclass. Adding a new domain error now means writing a three line class and nothing else.

```python
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

app = FastAPI()

class AppError(Exception):
    status_code = 400
    code = "app_error"

    def __init__(self, message: str):
        self.message = message

class OutOfStock(AppError):
    status_code = 409
    code = "out_of_stock"

class InsufficientFunds(AppError):
    status_code = 402
    code = "insufficient_funds"

@app.exception_handler(AppError)
async def app_error_handler(request: Request, exc: AppError):
    return JSONResponse(
        status_code=exc.status_code,
        content={"code": exc.code, "message": exc.message, "path": request.url.path},
    )

@app.post("/orders")
def place_order(stock: int, price: float, balance: float):
    if stock <= 0:
        raise OutOfStock("Item is out of stock")
    if balance < price:
        raise InsufficientFunds(f"Need {price} but wallet has {balance}")
    return {"status": "order placed"}

client = TestClient(app)
print(client.post("/orders", params={"stock": 0, "price": 500, "balance": 1000}).json())
print(client.post("/orders", params={"stock": 3, "price": 500, "balance": 200}).json())
print(client.post("/orders", params={"stock": 3, "price": 500, "balance": 1000}).json())
```

```text
{'code': 'out_of_stock', 'message': 'Item is out of stock', 'path': '/orders'}
{'code': 'insufficient_funds', 'message': 'Need 500.0 but wallet has 200.0', 'path': '/orders'}
{'status': 'order placed'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common production layout keeps all domain errors under one base class in an errors.py file. One handler for that base class turns them into a fixed JSON shape with code and message fields. A second catch-all handler for Exception logs the full traceback on the server and sends only a generic message to the client. Frontend and mobile teams then parse a single error format for the whole API.

---

## 6. Code Implementation

Two custom exceptions each with their own globally registered handler. Neither endpoint code contains a try except.

```python
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

app = FastAPI()

class OutOfStock(Exception):
    def __init__(self, item_name: str):
        self.item_name = item_name

class InsufficientFunds(Exception):
    def __init__(self, needed: float, available: float):
        self.needed = needed
        self.available = available

@app.exception_handler(OutOfStock)
async def out_of_stock_handler(request: Request, exc: OutOfStock):
    return JSONResponse(status_code=409, content={"error": f"{exc.item_name} is out of stock"})

@app.exception_handler(InsufficientFunds)
async def insufficient_funds_handler(request: Request, exc: InsufficientFunds):
    return JSONResponse(status_code=402, content={"error": f"Need {exc.needed}, only have {exc.available}"})

@app.post("/orders")
def place_order(item_name: str, stock: int, price: float, balance: float):
    if stock <= 0:
        raise OutOfStock(item_name)
    if balance < price:
        raise InsufficientFunds(needed=price, available=balance)
    return {"status": "order placed"}
```

---

## 7. Libraries & Ecosystem

- FastAPI providing app.exception_handler and the add_exception_handler method as the registration mechanism.
- Starlette whose ExceptionMiddleware looks up the matching handler for a raised exception. A handler for the base Exception class is special. It runs in the outer ServerErrorMiddleware so other middleware has already been unwound when it runs.
- Error tracking tools such as Sentry whose FastAPI integration reports unhandled exceptions. They are usually paired with a catch-all handler that hides details from the client.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes repeated catching and converting logic from every individual endpoint.
- Guarantees a consistent response format for a given exception type across the whole app.
- Keeps the translation from domain exception to HTTP response in exactly one easy to find place.

### 8.2 Limitations

- A handler applies globally so an endpoint that needs different handling for the same exception needs its own local try except instead.
- Too many overly specific handlers become hard to track without a shared base class or a clear file layout.
- A custom exception with no registered handler falls through to a plain 500 Internal Server Error with no useful message for the client.
- A catch-all handler for Exception still lets the server log the error and the exception is raised again after the response. Do not expect it to silence errors in your logs.

### 8.3 Alternatives to consider

For an endpoint with a unique response need for one exception a local try except inside that specific endpoint can override the global behavior for just that case.

---

## 9. Best Practices

- Register a handler for every custom exception meant to reach the client with a specific clean response.
- Group domain errors under one base class so a single handler covers all of them.
- Add a catch-all handler for the base Exception class that logs details and returns a safe generic message.
- Keep handler functions focused on building the response and not on additional business logic.

---

## 10. Real Company Usage

FastAPI documentation itself shows this pattern with a custom UnicornException and its handler. Real FastAPI codebases follow the same idea and keep a small set of global handlers in one place.

Sentry ships an official FastAPI integration that captures unhandled exceptions. Teams pair it with a catch-all Exception handler so failures are recorded without exposing internal details to clients.

Many teams add a simple review rule. Every new exception that reaches the client must either subclass the shared base error or come with its own handler.

---

## 11. Hands-on Project

Here is a small order service that combines everything. A base class covers all domain errors with one handler. A catch-all handler protects the client from internal details. TestClient calls four cases and prints each response.

```python
import logging

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

logger = logging.getLogger("shop")
app = FastAPI()

class AppError(Exception):
    status_code = 400
    code = "app_error"

    def __init__(self, message: str):
        self.message = message

class OutOfStock(AppError):
    status_code = 409
    code = "out_of_stock"

class InsufficientFunds(AppError):
    status_code = 402
    code = "insufficient_funds"

@app.exception_handler(AppError)
async def app_error_handler(request: Request, exc: AppError):
    return JSONResponse(status_code=exc.status_code, content={"code": exc.code, "message": exc.message})

@app.exception_handler(Exception)
async def unexpected_error_handler(request: Request, exc: Exception):
    logger.exception("Unhandled error on %s", request.url.path)
    return JSONResponse(status_code=500, content={"code": "internal_error", "message": "Something went wrong"})

STOCK = {"pen": 5, "notebook": 0}

@app.post("/orders")
def place_order(item_name: str, price: float, balance: float):
    if item_name not in STOCK:
        raise KeyError(item_name)
    if STOCK[item_name] <= 0:
        raise OutOfStock(f"{item_name} is out of stock")
    if balance < price:
        raise InsufficientFunds(f"Need {price} but wallet has {balance}")
    return {"status": "order placed", "item": item_name}

client = TestClient(app, raise_server_exceptions=False)
cases = [
    {"item_name": "pen", "price": 20, "balance": 100},
    {"item_name": "notebook", "price": 50, "balance": 100},
    {"item_name": "pen", "price": 20, "balance": 10},
    {"item_name": "eraser", "price": 5, "balance": 100},
]
for params in cases:
    r = client.post("/orders", params=params)
    print(r.status_code, r.json())
```

TestClient is created with raise_server_exceptions=False. Without it the test client raises the KeyError again after the catch-all handler runs. That is the same behaviour that lets the server log unexpected errors. Running the file prints this output.

```text
200 {'status': 'order placed', 'item': 'pen'}
409 {'code': 'out_of_stock', 'message': 'notebook is out of stock'}
402 {'code': 'insufficient_funds', 'message': 'Need 20.0 but wallet has 10.0'}
500 {'code': 'internal_error', 'message': 'Something went wrong'}
```

Try removing the catch-all handler and run it again. The last case now returns a plain text Internal Server Error body instead of your JSON shape.

---

## 12. Production Tips & Debugging

- If a custom exception unexpectedly shows up as a generic 500 check whether a handler is registered for that exact type.
- Add a catch-all handler early so unexpected exceptions never leak internal details to clients.
- Keep the mapping from exception type to status code documented somewhere easy to find.

> **Common mistake**
> 
> Defining a new custom exception but forgetting to register a matching exception_handler for it causing it to fall through to a generic unhelpful 500 response.

---

## 13. Summary

A global exception handler catches a specific exception type anywhere it is raised across the app building one consistent response for it.

- This removes repeated catching logic from individual endpoints.
- A catch-all handler for the base Exception class protects against leaking details from truly unexpected failures.
- The next topic covers Validation Errors focusing specifically on customizing FastAPI automatic 422 responses.

