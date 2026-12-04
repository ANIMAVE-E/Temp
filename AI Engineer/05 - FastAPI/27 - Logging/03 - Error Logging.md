# Error Logging

*AI Engineer › FastAPI › Logging* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/error-logging

The Exception Handling module earlier in this course added a catch-all handler that returns a safe generic message when something unexpected breaks. That protects the client but on its own it hides the problem from you as well. This topic adds the missing half. The server log records the full traceback and the request details so the bug can be found and fixed.

One rule runs through the whole topic. The client and the log have different audiences. The client gets a short safe message and maybe an error ID. The log gets everything a developer needs such as the exception type, the traceback, the path and the request ID. This is the last topic of the Logging module and it uses the logger setup and request IDs from the previous two topics.

![An exception raised the global handler logging it a full traceback captured](../images/error-logging/1786060113435-326179265.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Think**
> 
> A team running a coaching institute's fee payment API had a catch-all handler that returned Something went wrong for every unexpected error. Students kept reporting failed payments but the logs had nothing. The handler returned the message and logged nothing at all. The team added logger.error with the exception and the full traceback inside the handler, and an error ID in the response. The next complaint came with an error ID from a screenshot. One search found a TypeError from a missing coupon record and the fix shipped the same day.

### 1.2 The business problem

> 💡 **Think**
> 
> Sending the real exception text to the client is dangerous. It can reveal table names, file paths, library versions or even data. Sending only a generic message without logging the real error is just as bad, because nobody can fix what nobody can see. You need both at once with each piece of information going to the right place.

### 1.3 Why this concept is needed

> 💡 **Think**
> 
> Error logging gives developers the full exception and its context while clients see only a safe message. An error ID ties the two together so a user report can be matched to the exact log entry.

---

## 2. Core Concepts

### 2.1 exc_info and logger.exception

A plain logger.error("failed: %s", e) records only the error text. It loses the traceback which shows the file and line where the error started. Passing exc_info=True adds the traceback of the exception currently being handled. Inside an except block logger.exception(...) does the same thing and logs at ERROR. You can also pass the exception object itself as exc_info=exc which works even outside an except block.

### 2.2 Logging inside the catch-all handler

@app.exception_handler(Exception) catches every exception that no other handler dealt with. It is the one place where every unexpected error passes, so it is the right place for error logging. Log the exception type, the method, the path and any request ID together with the traceback.

Starlette re-raises the exception after your handler sends its response. This lets the server log it too, so under Uvicorn you will also see an Exception in ASGI application traceback from the uvicorn.error logger. Many teams accept the duplicate. Others keep only one by filtering that logger. This is also why the test client in this lesson is created with raise_server_exceptions=False.

### 2.3 Client message versus log detail

The response should say what the user can do such as try again later and nothing about the cause. Never return str(exc) for unexpected errors and never run FastAPI(debug=True) in production because debug mode sends the full traceback to the client. Add an error_id to the response so support can find the matching log line.

### 2.4 Expected errors versus bugs

Not every error is a bug. A 404 for a missing order or a 422 for bad input is normal and should not be logged at ERROR. Too many ERROR lines hide the real ones. Log expected client errors at WARNING or INFO with a short message and no traceback. Keep ERROR with a full traceback for unexpected exceptions and failures of your own code or dependencies.

### 2.5 Error tracking services

Reading log files does not scale once errors are frequent. Services such as Sentry capture each exception, group identical ones together, show how often each happens and alert the team. The sentry-sdk package enables its FastAPI integration automatically once you call sentry_sdk.init with your project's DSN. It works alongside logging rather than replacing it.

| Situation | Log level | Traceback | Client sees |
|---|---|---|---|
| Bad input caught by validation | WARNING | No | 422 with field names |
| Resource not found | INFO or none | No | 404 Not found |
| Known dependency failure such as a payment gateway timeout | WARNING or ERROR | Usually no | 502 or 503 with a helpful message |
| Unexpected exception in your code | ERROR | Yes | 500 generic message with error_id |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Think**
> 
> - Register handlers for expected errors such as validation and domain errors that log at WARNING.
> - Register a catch-all handler for Exception.
> - In it create a short error_id.
> - Log at ERROR with the error_id, request details and exc_info=exc.
> - Return a 500 response with a generic message and the error_id.
> - Use the error_id from a user report to find the traceback and fix the cause.

![The global exception handler from the earlier module logging added every unexpected error genuinely captured](../images/error-logging/1786060115469-561363934.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows one exception splitting into two paths. One path goes to the client as a short safe JSON response. The other goes to the log with the full traceback and context. The error_id appears in both and is the only link between them.

In production the log path usually continues to a central log store and often to an error tracker that alerts the on call engineer. Keep the client path simple and stable. Frontends and mobile apps should be able to rely on the same error shape for every 500.

![A client response staying genuinely safe and generic a server log capturing the full detailed traceback](../images/error-logging/1786060117302-410634244.png)

---

## 5. Examples

### 5.1 A simple example

This app has a catch-all handler that logs the full traceback and returns a generic message. The endpoint divides by zero by mistake.

```python
import logging
import sys

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

logging.basicConfig(level=logging.WARNING, format="%(levelname)s %(name)s: %(message)s", stream=sys.stdout)
logger = logging.getLogger("app.errors")

app = FastAPI()


@app.exception_handler(Exception)
async def catch_all_handler(request: Request, exc: Exception):
    logger.error(
        "Unhandled %s on %s %s",
        type(exc).__name__, request.method, request.url.path,
        exc_info=exc,
    )
    return JSONResponse(
        status_code=500,
        content={"detail": "Something went wrong. Please try again later."},
    )


@app.get("/discount/{order_id}")
def discount(order_id: int):
    items = 0
    return {"per_item": 500 / items}


client = TestClient(app, raise_server_exceptions=False)
r = client.get("/discount/101")
print("client sees:", r.status_code, r.json())
```

Output with the framework frames trimmed:

```text
ERROR app.errors: Unhandled ZeroDivisionError on GET /discount/101
Traceback (most recent call last):
  ... Starlette and FastAPI frames trimmed ...
  File "/app/main.py", line 30, in discount
    return {"per_item": 500 / items}
                        ~~~~^~~~~~~
ZeroDivisionError: division by zero
client sees: 500 {'detail': 'Something went wrong. Please try again later.'}
```

The log shows the exception type, the method, the path and the exact line that failed. The client sees only the generic message. The real traceback also lists many Starlette and FastAPI frames above your code. They are trimmed here so the important part is easy to see.

### 5.2 A slightly bigger example

This script shows the difference between logging only the error text and logging the traceback.

```python
import logging
import sys

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s", stream=sys.stdout)
logger = logging.getLogger("app.payments")


def charge(amount: str) -> float:
    return float(amount) * 1.18


try:
    charge("1,499")
except ValueError as e:
    logger.error("Charge failed: %s", e)

try:
    charge("1,499")
except ValueError:
    logger.exception("Charge failed for amount %r", "1,499")
```

Output:

```text
ERROR app.payments: Charge failed: could not convert string to float: '1,499'
ERROR app.payments: Charge failed for amount '1,499'
Traceback (most recent call last):
  File "/app/main.py", line 18, in <module>
    charge("1,499")
  File "/app/main.py", line 9, in charge
    return float(amount) * 1.18
           ^^^^^^^^^^^^^
ValueError: could not convert string to float: '1,499'
```

The first line tells you what went wrong but not where. The second shows that charge was called from line 18 and failed on line 9 because the amount had an Indian style comma. In a large codebase the traceback is what saves time.

### 5.3 A real-world production example

> 💡 **Think**
> 
> A common production setup has the catch-all handler log every unexpected error at ERROR with an error_id while the Sentry SDK captures the same exception. Sentry groups repeated errors into one issue and alerts the team on Slack when a new kind of error appears or when one suddenly spikes. Support staff ask users for the error_id shown on the error screen and search the logs with it.

---

## 6. Code Implementation

Here is a catch-all handler ready for production use. It adds an error_id, includes the request ID from the previous topic and leaves expected 404 errors alone.

```python
import logging
import sys
import uuid

from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

logging.basicConfig(level=logging.WARNING, format="%(levelname)s %(name)s: %(message)s", stream=sys.stdout)
logger = logging.getLogger("app.errors")

app = FastAPI()

ORDERS = {101: {"items": 0, "total": 500.0}}


@app.exception_handler(Exception)
async def catch_all_handler(request: Request, exc: Exception):
    error_id = uuid.uuid4().hex[:8]
    logger.error(
        "error_id=%s request_id=%s method=%s path=%s unhandled %s: %s",
        error_id,
        request.headers.get("x-request-id", "-"),
        request.method,
        request.url.path,
        type(exc).__name__,
        exc,
        exc_info=exc,
    )
    return JSONResponse(
        status_code=500,
        content={"detail": "Something went wrong. Please try again later.", "error_id": error_id},
    )


@app.get("/orders/{order_id}/per-item")
def per_item_price(order_id: int):
    order = ORDERS.get(order_id)
    if order is None:
        raise HTTPException(status_code=404, detail="Order not found")
    return {"per_item": order["total"] / order["items"]}


client = TestClient(app, raise_server_exceptions=False)
r = client.get("/orders/999/per-item")
print("client sees:", r.status_code, r.json())
r = client.get("/orders/101/per-item", headers={"X-Request-ID": "mob-7f3a"})
print("client sees:", r.status_code, r.json())
```

Output with the framework frames trimmed:

```text
client sees: 404 {'detail': 'Order not found'}
ERROR app.errors: error_id=9733ef8e request_id=mob-7f3a method=GET path=/orders/101/per-item unhandled ZeroDivisionError: float division by zero
Traceback (most recent call last):
  ... Starlette and FastAPI frames trimmed ...
  File "/app/main.py", line 41, in per_item_price
    return {"per_item": order["total"] / order["items"]}
                        ~~~~~~~~~~~~~~~^~~~~~~~~~~~~~~~
ZeroDivisionError: float division by zero
client sees: 500 {'detail': 'Something went wrong. Please try again later.', 'error_id': '9733ef8e'}
```

The 404 was raised as an HTTPException so FastAPI's own handler answered it and nothing was logged as an error. The ZeroDivisionError reached the catch-all. The log and the response share the same error_id. Yours will be a different random value and so will the IDs in section 11. The exception message float division by zero appears in the log only.

---

## 7. Libraries & Ecosystem

- Python logging with logger.exception and exc_info for tracebacks.
- FastAPI exception_handler for Exception, RequestValidationError, HTTPException and your own exception classes.
- Uvicorn's uvicorn.error logger which also prints unhandled exceptions.
- sentry-sdk with its automatic FastAPI integration for grouping and alerting.
- OpenTelemetry which can record exceptions on traces so errors show up next to request timings.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Developers get the full traceback and context needed to fix the bug.
- Clients never see internal details such as file paths or SQL.
- One catch-all handler covers every endpoint including future ones.
- Error IDs turn a vague user complaint into an exact log search.

### 8.2 Limitations

- A traceback shows where the code failed but not always why. You may still need input values or state, logged with care.
- A burst of the same error can flood the logs. Error trackers group and rate limit this better.
- Exception messages can themselves contain personal data such as an email in a validation error.
- Without alerting on top, errors are logged but nobody notices them.

### 8.3 Alternatives to consider

For anything beyond a small project add an error tracking service such as Sentry, Rollbar or the error reporting in your cloud provider. Keep the logging as well since logs show what happened around the error. Teams using OpenTelemetry can record exceptions on spans and see them in their tracing tool.

---

## 9. Best Practices

- Log unexpected exceptions at ERROR with exc_info so the traceback is kept.
- Include method, path and request ID in the error log line.
- Return a generic message with an error_id and never return str(exc) for unexpected errors.
- Log expected client errors such as 404 and 422 at a lower level without tracebacks.
- Never enable debug=True in production.
- Alert on new or spiking errors rather than on every single one.

---

## 10. Real Company Usage

Sentry's Python SDK documents a FastAPI integration that is turned on automatically when sentry_sdk.init runs and FastAPI is installed. It captures unhandled exceptions with the request URL and method attached. Many startups and large companies use Sentry this way next to their normal logs.

Starlette's own source and documentation note that the server error middleware always re-raises the exception after the handler responds so that the server can log it. That is the reason for the duplicate Uvicorn traceback described in section 2.2. The OWASP Error Handling Cheat Sheet recommends a generic message for clients with details kept in server logs, which is exactly the split used here.

---

## 11. Hands-on Project

Build a payment endpoint with three levels of error handling. Validation errors log a WARNING with the bad field names. A custom PaymentGatewayError logs a WARNING and returns 502 with a helpful message. Any other exception logs an ERROR with a traceback and returns 500 with an error_id.

```python
import logging
import sys
import uuid

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

logging.basicConfig(level=logging.WARNING, format="%(levelname)s %(name)s: %(message)s", stream=sys.stdout)
logger = logging.getLogger("app.errors")


class PaymentGatewayError(Exception):
    def __init__(self, gateway: str, code: str):
        super().__init__(f"{gateway} returned {code}")
        self.gateway = gateway
        self.code = code


app = FastAPI()


@app.exception_handler(RequestValidationError)
async def validation_handler(request: Request, exc: RequestValidationError):
    fields = [".".join(str(p) for p in err["loc"]) for err in exc.errors()]
    logger.warning("validation failed path=%s fields=%s", request.url.path, fields)
    return JSONResponse(status_code=422, content={"detail": "Invalid input", "fields": fields})


@app.exception_handler(PaymentGatewayError)
async def payment_handler(request: Request, exc: PaymentGatewayError):
    logger.warning("payment gateway error path=%s gateway=%s code=%s", request.url.path, exc.gateway, exc.code)
    return JSONResponse(status_code=502, content={"detail": "Payment could not be completed. You have not been charged."})


@app.exception_handler(Exception)
async def catch_all_handler(request: Request, exc: Exception):
    error_id = uuid.uuid4().hex[:8]
    logger.error(
        "error_id=%s method=%s path=%s unhandled %s",
        error_id, request.method, request.url.path, type(exc).__name__,
        exc_info=exc,
    )
    return JSONResponse(status_code=500, content={"detail": "Something went wrong.", "error_id": error_id})


@app.post("/pay/{order_id}")
def pay(order_id: int, amount: float):
    if order_id == 7:
        raise PaymentGatewayError("razorpay", "GATEWAY_TIMEOUT")
    if order_id == 13:
        coupon = None
        return {"discount": coupon["value"]}
    return {"order_id": order_id, "paid": amount}


client = TestClient(app, raise_server_exceptions=False)
for url in ["/pay/1?amount=499", "/pay/abc?amount=ten", "/pay/7?amount=499", "/pay/13?amount=499"]:
    r = client.post(url)
    print(">>", url, r.status_code, r.json())
```

Output with the framework frames trimmed:

```text
>> /pay/1?amount=499 200 {'order_id': 1, 'paid': 499.0}
WARNING app.errors: validation failed path=/pay/abc fields=['path.order_id', 'query.amount']
>> /pay/abc?amount=ten 422 {'detail': 'Invalid input', 'fields': ['path.order_id', 'query.amount']}
WARNING app.errors: payment gateway error path=/pay/7 gateway=razorpay code=GATEWAY_TIMEOUT
>> /pay/7?amount=499 502 {'detail': 'Payment could not be completed. You have not been charged.'}
ERROR app.errors: error_id=c56fe4a5 method=POST path=/pay/13 unhandled TypeError
Traceback (most recent call last):
  ... Starlette and FastAPI frames trimmed ...
  File "/app/main.py", line 54, in pay
    return {"discount": coupon["value"]}
                        ~~~~~~^^^^^^^^^
TypeError: 'NoneType' object is not subscriptable
>> /pay/13?amount=499 500 {'detail': 'Something went wrong.', 'error_id': 'c56fe4a5'}
```

Each kind of failure gets the right level. Only the real bug on order 13 produced a traceback. The gateway timeout told the user they were not charged, which is the most important thing to say during a payment failure. The validation log lists the field names but not the values, which may be personal. Now try this yourself. Add the request ID header to every log line. Add a handler for a custom OutOfStockError that returns 409. Count errors by type in a dictionary and print the counts at the end.

---

## 12. Production Tips & Debugging

- If errors show only a message and no file or line number add exc_info=exc or use logger.exception.
- If every traceback appears twice remember that Uvicorn also logs it. Decide which one to keep.
- If clients see tracebacks check that debug is False and that no handler returns str(exc).
- Search for the error_id from a user's screenshot to jump straight to the right traceback.
- Review the top error groups every week. Most production errors come from a handful of causes.

> **Note**
> 
> Catching an exception and logging only logger.error("Something failed") with no exception details. The error is recorded but it tells nobody what failed or where. Always include the exception and its traceback.

---

## 13. Summary

Error logging records the full exception and traceback on the server while the client receives a safe generic message. An error_id links the two.

- Use logger.exception or exc_info=exc for unexpected errors.
- Log context such as method, path and request ID.
- Keep ERROR for real bugs and log expected client errors at lower levels.
- Add an error tracker such as Sentry for grouping and alerts.
- This completes the Logging module. The next module covers Caching starting with Redis as a fast shared cache.

