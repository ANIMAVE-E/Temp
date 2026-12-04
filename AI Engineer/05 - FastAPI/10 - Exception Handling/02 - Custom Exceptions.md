# Custom Exceptions

*AI Engineer › FastAPI › Exception Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/custom-exceptions

HTTPException works well inside an endpoint. Business logic deeper in a codebase usually should not know about HTTP status codes at all. Custom exceptions solve that. Domain code raises errors with business meaning and the API layer turns them into HTTP responses.

Exception classes such as OutOfStock or InsufficientFunds keep business rules in the language of the business instead of HTTP terms.

![A custom OutOfStock exception raised in business logic converted into a clean response](../images/custom-exceptions/1786055350167-104772867.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's order processing function raised HTTPException directly. That was fine until they called the same function from a nightly background job. The job now had to import FastAPI and catch an HTTP error with a 409 status that meant nothing outside a web request. They switched to a custom OutOfStock exception and translated it to HTTP only at the API layer. The same business logic then worked cleanly in both places.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Business logic tied to HTTPException is awkward to reuse outside a web request. Background jobs CLI scripts and tests all end up importing FastAPI and reasoning about status codes they do not need.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Custom exceptions let business logic express meaningful domain errors no matter how those errors are later shown over HTTP.

---

## 2. Core Concepts

### 2.1 Defining a custom exception

A custom exception is a plain Python class that inherits from Exception. It stores the data relevant to the error as attributes. It should also call super().__init__ with a readable message so str(error) and logs show something useful.

### 2.2 Raising it deep in business logic

Business logic raises the custom exception directly. It needs no knowledge of HTTP status codes or web concepts.

### 2.3 Translating it at the API boundary

The endpoint is the boundary. The simplest translation is a try block in the endpoint that catches each custom exception and raises the matching HTTPException. The next topic replaces these try blocks with one exception handler registered for the whole app. If nothing translates a custom exception the client gets a plain 500.

### 2.4 Reuse outside of HTTP contexts

Because the business logic has no HTTP dependency it works the same way in a background job a script or a unit test. A shared base class such as DomainError lets callers catch every business error in one except clause.

| Approach | Coupling |
|---|---|
| raise HTTPException in business logic | Tied to HTTP and awkward to reuse elsewhere |
| raise a custom exception | Reusable and translated to HTTP only at the boundary |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using custom exceptions**
> 
> - Define a custom exception class for each distinct business error under a shared base class.
> - Raise it inside business logic with no HTTP awareness.
> - At the API boundary map each exception to the right HTTP status. For now that is a try block in the endpoint and the next topic shows a global handler.
> - The same business logic now works inside and outside a request.

![A business logic layer raising domain exceptions with no HTTP knowledge needed there](../images/custom-exceptions/1786055352248-774463493.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Several custom exceptions can each map to their own HTTP status and all of that mapping lives in one place.

![OutOfStock and InsufficientFunds two custom exceptions each mapped to its own status code by an exception handler](../images/custom-exceptions/1786055353885-590770637.png)

---

## 5. Examples

### 5.1 A simple example

A custom OutOfStock exception raised by an inventory function and caught in plain Python with no web framework involved.

```python
class OutOfStock(Exception):
    def __init__(self, item_name: str):
        self.item_name = item_name
        super().__init__(f"{item_name} is out of stock")


def reserve(item_name: str, stock: int) -> int:
    if stock <= 0:
        raise OutOfStock(item_name)
    return stock - 1


print(reserve("Masala Chai", 3))
try:
    reserve("Filter Coffee", 0)
except OutOfStock as error:
    print(type(error).__name__, error.item_name, str(error))
```

Output:

```text
2
OutOfStock Filter Coffee Filter Coffee is out of stock
```

### 5.2 A slightly bigger example

Two custom exceptions under one DomainError base class raised from the same order function. One except DomainError clause catches both.

```python
class DomainError(Exception):
    pass


class OutOfStock(DomainError):
    def __init__(self, item_name: str):
        self.item_name = item_name
        super().__init__(f"{item_name} is out of stock")


class InsufficientFunds(DomainError):
    def __init__(self, needed: float, available: float):
        self.needed = needed
        self.available = available
        super().__init__(f"Need {needed} but only {available} is available")


def process_order(item_name: str, stock: int, price: float, balance: float) -> dict:
    if stock <= 0:
        raise OutOfStock(item_name)
    if balance < price:
        raise InsufficientFunds(needed=price, available=balance)
    return {"status": "order placed", "item": item_name}


orders = [("Kurta", 2, 799.0, 1000.0), ("Saree", 0, 2499.0, 5000.0), ("Lehenga", 1, 8999.0, 3000.0)]
for item_name, stock, price, balance in orders:
    try:
        print(process_order(item_name, stock, price, balance))
    except DomainError as error:
        print(type(error).__name__, "->", error)
```

Output:

```text
{'status': 'order placed', 'item': 'Kurta'}
OutOfStock -> Saree is out of stock
InsufficientFunds -> Need 8999.0 but only 3000.0 is available
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common design in payment and banking code is a small hierarchy of exceptions under one base class such as DomainError. The same functions run behind a REST API a gRPC service and a batch job. Each entry point translates the exceptions in its own way. The REST layer maps them to status codes and the batch job writes them to a report. Python itself works this way. Its standard library groups errors in hierarchies such as OSError with FileNotFoundError and PermissionError under it.

---

## 6. Code Implementation

Custom exceptions under a shared base class raised in business logic with no HTTP concepts at all. Each one carries its data and a readable message.

```python
class DomainError(Exception):
    pass


class OutOfStock(DomainError):
    def __init__(self, item_name: str):
        self.item_name = item_name
        super().__init__(f"{item_name} is out of stock")


class InsufficientFunds(DomainError):
    def __init__(self, needed: float, available: float):
        self.needed = needed
        self.available = available
        super().__init__(f"Need {needed} but only {available} is available")


def process_order(item_name: str, stock: int, price: float, balance: float) -> dict:
    if stock <= 0:
        raise OutOfStock(item_name)
    if balance < price:
        raise InsufficientFunds(needed=price, available=balance)
    return {"status": "order placed", "item": item_name}
```

---

## 7. Libraries & Ecosystem

- Plain Python since a custom exception is just a class that inherits from Exception.
- FastAPI HTTPException used at the endpoint to translate a domain error into an HTTP response.
- FastAPI exception handlers covered in the next topic which register that translation once for the whole app.
- pytest whose pytest.raises lets you assert that business logic raised a custom exception without any HTTP request.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps business logic reusable outside of HTTP request contexts.
- Expresses errors in clear domain language instead of generic HTTP terms.
- Makes unit testing simpler because tests assert on a raised exception directly.

### 8.2 Limitations

- Each custom exception must be translated somewhere or the client gets a plain 500.
- Adds a translation layer compared with raising HTTPException directly.
- Too many narrow exception classes add clutter if they are not organised under a base class.

### 8.3 Alternatives to consider

For an endpoint with simple one off error logic that is never reused raising HTTPException directly is simpler than defining a custom exception.

---

## 9. Best Practices

- Define custom exceptions for business rules reused across several contexts not for every single error.
- Keep custom exceptions free of HTTP concepts such as status codes so they read as pure business language.
- Group related exceptions under a shared base class and always pass a readable message to super().__init__.
- Catch the specific exceptions you can translate. Do not wrap everything in except Exception.

---

## 10. Real Company Usage

Python's standard library is the best known example. It uses exception hierarchies such as LookupError with KeyError and IndexError so callers can catch a whole family at once.

Libraries such as requests and httpx follow the same idea. httpx raises its own exception classes such as TimeoutException and ConnectError and they all share a base class httpx.HTTPError.

Codebases with both an API and background workers use custom exceptions so the same business functions run in both places and are easy to unit test.

---

## 11. Hands-on Project

This project defines the business logic once. An endpoint translates OutOfStock into 409 and InsufficientFunds into 402 Payment Required with a structured detail. The last part calls the same function the way a background job would with no HTTP involved.

```python
from fastapi import FastAPI, HTTPException, status
from fastapi.testclient import TestClient
from pydantic import BaseModel


class DomainError(Exception):
    pass


class OutOfStock(DomainError):
    def __init__(self, item_name: str):
        self.item_name = item_name
        super().__init__(f"{item_name} is out of stock")


class InsufficientFunds(DomainError):
    def __init__(self, needed: float, available: float):
        self.needed = needed
        self.available = available
        super().__init__(f"Need {needed} but only {available} is available")


def process_order(item_name: str, stock: int, price: float, balance: float) -> dict:
    if stock <= 0:
        raise OutOfStock(item_name)
    if balance < price:
        raise InsufficientFunds(needed=price, available=balance)
    return {"status": "order placed", "item": item_name}


app = FastAPI()


class OrderIn(BaseModel):
    item_name: str
    stock: int
    price: float
    balance: float


@app.post("/orders", status_code=status.HTTP_201_CREATED)
def create_order(order: OrderIn):
    try:
        return process_order(order.item_name, order.stock, order.price, order.balance)
    except OutOfStock as error:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail=str(error))
    except InsufficientFunds as error:
        raise HTTPException(
            status_code=status.HTTP_402_PAYMENT_REQUIRED,
            detail={"message": str(error), "needed": error.needed, "available": error.available},
        )


client = TestClient(app)
print(client.post("/orders", json={"item_name": "Kurta", "stock": 2, "price": 799, "balance": 1000}).json())
sold_out = client.post("/orders", json={"item_name": "Saree", "stock": 0, "price": 2499, "balance": 5000})
print(sold_out.status_code, sold_out.json())
short = client.post("/orders", json={"item_name": "Lehenga", "stock": 1, "price": 8999, "balance": 3000})
print(short.status_code, short.json())

try:
    process_order("Dupatta", 0, 299.0, 500.0)
except OutOfStock as error:
    print("background job saw:", error)
```

Expected output. The first three lines come through the API and the last line comes from plain Python:

```text
{'status': 'order placed', 'item': 'Kurta'}
409 {'detail': 'Saree is out of stock'}
402 {'detail': {'message': 'Need 8999.0 but only 3000.0 is available', 'needed': 8999.0, 'available': 3000.0}}
background job saw: Dupatta is out of stock
```

---

## 12. Production Tips & Debugging

- If a custom exception reaches the client as a plain 500 check that something translates it.
- Store useful data such as item_name on the exception so the API layer can build a specific message.
- Write unit tests that assert on raised custom exceptions with pytest.raises independent of any HTTP layer.
- Log the exception class name. It tells you at a glance which business rule failed.

> **Common mistake**
> 
> Raising HTTPException inside a business function that later runs in a background job. The job then has to import FastAPI and handle HTTP status codes that mean nothing there.

---

## 13. Summary

Custom exceptions let business logic express meaningful domain errors without depending on HTTP. That keeps the logic reusable and testable everywhere.

- Each custom exception needs a translation to an HTTP response at the API boundary.
- A shared base class lets callers catch every business error at once.
- The next topic covers Global Exception Handler which registers that translation once for the whole app.

