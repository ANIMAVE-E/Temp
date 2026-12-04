# Error Handling

*AI Engineer › FastAPI › Best Practices* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/error-handling-2

This topic brings together every error handling piece from the course. HTTPException and Custom Exceptions and the Global Exception Handler came from the Exception Handling module. Error Logging came from the Logging module. The service layer from the previous topic raises domain exceptions. Here they become one strategy for the whole app.

The goal is consistency. Every error from every endpoint should have the same JSON shape and carry a request id and be logged once with full context. That holds for business errors and validation errors and 404s and crashes alike. A client developer should be able to write one error handler for your whole API.

![Custom exceptions caught by a global handler producing consistent safe error responses everywhere](../images/error-handling-2/1786062310527-981311330.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A fintech API team in Mumbai counted five different error shapes in their own API. Some endpoints returned a plain string. Others returned detail as a list from FastAPI validation. A few returned an error object with a code. Their mobile app had a separate error parser for each screen. They defined one error body with a code and a message and a request id and routed every exception through global handlers. The mobile team deleted most of its special cases and support could now find any failed request in the logs from the id the customer read out.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Inconsistent errors make an API hard to integrate with. Clients cannot show helpful messages because they cannot tell an out of stock error from a crash. Support teams cannot trace a complaint to a log line. Worse a careless 500 response can leak a stack trace or a SQL query to the outside world.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> One error contract plus a small set of global handlers fixes all of this in one place. Domain code raises meaningful exceptions. Handlers turn them into safe and consistent responses. Logging records the full detail that the client never sees.

---

## 2. Core Concepts

### 2.1 One consistent error response shape

Pick one body and use it everywhere. A common choice is an error object with a stable machine readable code such as OUT_OF_STOCK and a human message and a request_id. Validation errors add a details list with one entry per bad field. Clients switch on the code and never parse the message text. An established alternative is RFC 9457 Problem Details which uses the application/problem+json media type with fields like type and title and status and detail.

### 2.2 Custom exceptions for domain errors

Business errors are raised as custom exceptions from the service layer and never as HTTPException. A base AppError class can carry the status code and the error code as class attributes. Subclasses such as OutOfStock or InsufficientBalance just override them. Adding a new error type is then one tiny class.

### 2.3 Global handlers for every kind of error

FastAPI needs a handler for each source of errors. One handles AppError for business errors. One handles Starlette's HTTPException so 404 and 405 responses and any HTTPException you raise use the same shape. One handles RequestValidationError so bad input also fits the contract. A final handler for Exception catches crashes and returns a safe 500 response.

### 2.4 Logging paired with every error

Expected business errors are logged at WARNING with the error code and path. Unexpected errors are logged at ERROR with the full traceback using logger.exception. Every log line and every error response carries the same request id. The client gets a safe message and the request id. The logs get everything else.

| Piece | Where it came from in the course | Role in the strategy |
|---|---|---|
| HTTPException | Exception Handling module | Framework errors such as 404 that still need the common shape |
| Custom exceptions | Exception Handling module | Business errors raised from the service layer |
| Global exception handler | Exception Handling module | Turns every exception into the one error body |
| Error logging | Logging module | Records full detail and the request id on the server |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a consistent error strategy**
> 
> - Write down the error body and the list of error codes in your API docs.
> - Create a base AppError and one subclass per business error.
> - Add middleware that gives every request an id.
> - Register handlers for AppError and HTTPException and RequestValidationError and Exception.
> - Log warnings for expected errors and full tracebacks for unexpected ones.
> - Add tests that check the shape of every kind of error response.

![A service raising a custom exception the global handler catching it the client getting a clean consistent response](../images/error-handling-2/1786062312658-335880639.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A request enters through the request id middleware and reaches the router. The router calls the service. If the service raises OutOfStock the exception travels up past the router to FastAPI's exception handling. The AppError handler logs it and builds the error body. If something crashes the Exception handler builds a safe 500 response instead. No endpoint contains try and except blocks just for formatting errors.

![Every endpoint sharing the same error shape and the same logging behavior](../images/error-handling-2/1786062314373-524675627.png)

Keep one detail in mind. The handler for Exception runs in Starlette's outermost error middleware. After it sends the 500 response Starlette raises the exception again so the server can log it. That is why TestClient raises the error in tests unless you create it with raise_server_exceptions set to False.

---

## 5. Examples

### 5.1 A simple example

A base class with class attributes keeps every business error small. Each subclass sets its own status code and error code.

```python
class AppError(Exception):
    status_code = 400
    error_code = "BAD_REQUEST"

    def __init__(self, message: str):
        super().__init__(message)
        self.message = message


class OutOfStock(AppError):
    status_code = 409
    error_code = "OUT_OF_STOCK"


class InsufficientBalance(AppError):
    status_code = 402
    error_code = "INSUFFICIENT_BALANCE"


for err in (OutOfStock("Masala Dosa is sold out"), InsufficientBalance("Wallet balance is too low")):
    print(err.status_code, err.error_code, err.message)
```

Output:

```text
409 OUT_OF_STOCK Masala Dosa is sold out
402 INSUFFICIENT_BALANCE Wallet balance is too low
```

### 5.2 A slightly bigger example

This is the error contract that the code in section 6 produces. Publish it in your API docs so client teams can rely on it. The details list appears only for validation errors.

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Request is invalid",
    "request_id": "req-42",
    "details": [
      {"field": "body.quantity", "message": "Input should be greater than 0"}
    ]
  }
}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Stripe's public API is a well known example of a consistent error contract. Every error response has an error object with a type and a code and a human message so client libraries can handle all errors in one place. Every response also carries a Request-Id header that Stripe support asks for when you report a problem. The design in this lesson follows the same idea.

---

## 6. Code Implementation

Save this as errors_app.py. It has the request id middleware and the four global handlers and the custom exceptions from section 5.1.

```python
import logging
import uuid

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

logger = logging.getLogger("app.errors")
app = FastAPI()


class AppError(Exception):
    status_code = 400
    error_code = "BAD_REQUEST"

    def __init__(self, message: str):
        super().__init__(message)
        self.message = message


class OutOfStock(AppError):
    status_code = 409
    error_code = "OUT_OF_STOCK"


def error_response(request: Request, status_code: int, code: str, message: str, details=None):
    request_id = getattr(request.state, "request_id", "unknown")
    body = {"error": {"code": code, "message": message, "request_id": request_id}}
    if details:
        body["error"]["details"] = details
    return JSONResponse(status_code=status_code, content=body, headers={"X-Request-ID": request_id})


@app.middleware("http")
async def add_request_id(request: Request, call_next):
    request.state.request_id = request.headers.get("X-Request-ID") or uuid.uuid4().hex[:12]
    response = await call_next(request)
    response.headers["X-Request-ID"] = request.state.request_id
    return response


@app.exception_handler(AppError)
async def app_error_handler(request: Request, exc: AppError):
    logger.warning("%s on %s: %s", exc.error_code, request.url.path, exc.message)
    return error_response(request, exc.status_code, exc.error_code, exc.message)


@app.exception_handler(StarletteHTTPException)
async def http_error_handler(request: Request, exc: StarletteHTTPException):
    return error_response(request, exc.status_code, "HTTP_ERROR", str(exc.detail))


@app.exception_handler(RequestValidationError)
async def validation_error_handler(request: Request, exc: RequestValidationError):
    details = [
        {"field": ".".join(str(part) for part in err["loc"]), "message": err["msg"]}
        for err in exc.errors()
    ]
    return error_response(request, 422, "VALIDATION_ERROR", "Request is invalid", details)


@app.exception_handler(Exception)
async def unhandled_error_handler(request: Request, exc: Exception):
    logger.exception("Unhandled error on %s", request.url.path)
    return error_response(request, 500, "INTERNAL_ERROR", "Something went wrong. Quote the request id to support.")
```

The logger calls pass values as arguments instead of building f strings. The logging module then formats the message only if the level is enabled and log tools can group lines that share the same template.

---

## 7. Libraries & Ecosystem

- FastAPI exception_handler and RequestValidationError and Starlette's HTTPException class.
- Python logging from the Logging module. logger.exception records the full traceback.
- Error tracking services such as Sentry which group errors by type and path and show the request id you attach.
- RFC 9457 Problem Details if you prefer a published standard for the error body.
- TestClient for checking the shape of each error response in tests.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Clients handle every error with one parser and switch on a stable code.
- Endpoints stay clean with no try and except blocks just for formatting.
- Crashes never leak stack traces or SQL to clients.
- The request id links a customer complaint to the exact log lines.

### 8.2 Limitations

- The error body and the list of codes need design work up front.
- Changing an existing API to the new shape is a breaking change for clients and may need a new API version.
- Error codes become part of your public contract so renaming one later breaks clients.

### 8.3 Alternatives to consider

You can use RFC 9457 Problem Details instead of your own body. It is a published standard that some client libraries already understand. Google's AIP-193 and the Microsoft REST API Guidelines each describe another documented error format. The important choice is to pick one format and apply it everywhere.

---

## 9. Best Practices

- Define one error body and document every error code.
- Raise custom exceptions from the service layer and never HTTPException.
- Register handlers for AppError and HTTPException and RequestValidationError and Exception.
- Never put exception text from unexpected errors into the response. Log it instead.
- Attach a request id to every response and every log line.

---

## 10. Real Company Usage

Public API guidelines show how common this is. The Zalando RESTful API Guidelines require Problem JSON for errors. Google's AIP-193 defines a standard error model for Google APIs. The Microsoft REST API Guidelines define an error object with a code and a message.

Client SDKs generated from an OpenAPI schema rely on this consistency. When every error has the same shape the SDK can turn it into one typed exception class for every endpoint.

---

## 11. Hands-on Project

Add routes to the app from section 6 and check that every kind of error has the same shape. Save this next to errors_app.py and run it.

```python
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

from errors_app import OutOfStock, app


class OrderIn(BaseModel):
    item: str
    quantity: int = Field(gt=0)


@app.post("/orders")
def create_order(order: OrderIn):
    if order.item == "Masala Dosa":
        raise OutOfStock("Masala Dosa is sold out")
    return {"item": order.item, "quantity": order.quantity}


@app.get("/crash")
def crash():
    return 1 / 0


client = TestClient(app, raise_server_exceptions=False)
headers = {"X-Request-ID": "req-42"}
print(client.post("/orders", json={"item": "Masala Dosa", "quantity": 1}, headers=headers).json())
print(client.post("/orders", json={"item": "Idli", "quantity": 0}, headers=headers).json())
print(client.get("/missing", headers=headers).json())
response = client.get("/crash", headers=headers)
print(response.status_code, response.json()["error"]["code"])
```

Output:

```text
{'error': {'code': 'OUT_OF_STOCK', 'message': 'Masala Dosa is sold out', 'request_id': 'req-42'}}
{'error': {'code': 'VALIDATION_ERROR', 'message': 'Request is invalid', 'request_id': 'req-42', 'details': [{'field': 'body.quantity', 'message': 'Input should be greater than 0'}]}}
{'error': {'code': 'HTTP_ERROR', 'message': 'Not Found', 'request_id': 'req-42'}}
500 INTERNAL_ERROR
```

Four different failures and one shape. Now look at the rest of the terminal output. Python's default log handler prints warnings and errors to stderr so you will see the warning for the sold out item and the full traceback for the crash. The client only got a safe message. In production configure logging as shown in the Logging module so these lines go to your log system.

---

## 12. Production Tips & Debugging

- If some errors still come back as a plain detail field you are missing a handler. The usual gaps are HTTPException and RequestValidationError.
- If the request id is unknown in an error the exception happened before the middleware ran.
- If a test fails with ZeroDivisionError even though the 500 handler exists create TestClient with raise_server_exceptions set to False.
- Review ERROR level logs regularly. Every unexpected error is a bug to fix or a case to turn into a proper AppError.

> **Common mistake**
> 
> Returning str(exc) from the catch all handler to be helpful. For unexpected errors that text can include file paths and SQL and sometimes data from other users. Log the details and return only a generic message with the request id.

---

## 13. Summary

A consistent error strategy combines custom exceptions and global handlers and logging. Every error has one shape and a request id. Clients get a safe message and the logs get the full detail.

- Use one error body with a stable code for every endpoint.
- Handle AppError and HTTPException and RequestValidationError and Exception globally.
- Log expected errors as warnings and crashes with full tracebacks.
- The next topic covers Environment Management and brings together configuration practices from across this course.

