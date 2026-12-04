# Custom Middleware

*AI Engineer › FastAPI › Middleware* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/custom-middleware

The earlier topics in this module used ready made middleware for CORS and GZip and HTTPS redirects and trusted hosts. This topic shows how to write your own middleware for logic that is specific to your application and must run on every request.

The pattern is the one shown briefly in What is Middleware. You write an async function that receives the request and a function called `call_next`. Code before `await call_next(request)` runs before the endpoint and code after it runs once the response is ready.

![A custom async function registered with app.middleware application-specific logic running on every request](../images/custom-middleware/1786057235161-980092995.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A payments team in Bengaluru ran five FastAPI services. When a customer complained that a payment failed the engineers had to search five different log streams and guess which lines belonged to that one request. They wrote a 15 line middleware that gives every request an ID and writes it into every log line and the `X-Request-ID` response header. Services pass the same ID to each other. Support can now ask the customer for the ID shown on the error page and find every related log line in one search.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some logic must run for every request such as request IDs and access logs and timing and audit records. Copying it into each endpoint is easy to forget and hard to keep consistent. Built in middleware covers only common needs like CORS and compression.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Custom middleware lets you write cross cutting logic once and have it applied to every route automatically including routes added later by other developers.

---

## 2. Core Concepts

### 2.1 The basic pattern

Decorate an async function with `@app.middleware("http")`. It receives `request` and `call_next`. Calling `await call_next(request)` runs the rest of the app including the endpoint and returns the response. The function must return a response which is usually the one it got back.

### 2.2 Working on the request before the endpoint

Code before `call_next` can read headers and the path and attach data to `request.state`. Anything stored on `request.state` such as a request ID is available inside the endpoint through the same request object. It can also return a response early without calling `call_next` for example to block a request.

### 2.3 Working on the response after the endpoint

Code after `call_next` can add response headers and log the status code and measure how long the request took. It cannot easily change the body because the response may be streamed.

### 2.4 Stacking multiple middleware

Every middleware wraps everything added before it. So the middleware added last is the outermost layer and runs first on the way in and last on the way out. The example below proves this.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()


@app.middleware("http")
async def first_added(request: Request, call_next):
    print("first_added before")
    response = await call_next(request)
    print("first_added after")
    return response


@app.middleware("http")
async def second_added(request: Request, call_next):
    print("second_added before")
    response = await call_next(request)
    print("second_added after")
    return response


@app.get("/")
def home():
    print("endpoint runs")
    return {"ok": True}


TestClient(app).get("/")

```

Output:

```text
second_added before
first_added before
endpoint runs
first_added after
second_added after
```

### 2.5 Function style and class style

The decorator style is built on Starlette BaseHTTPMiddleware. It is easy to read and good for most needs. For middleware you want to configure and reuse or that must not add overhead to streaming responses you can write a pure ASGI class and register it with `app.add_middleware`.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from starlette.datastructures import MutableHeaders


class AppVersionMiddleware:
    def __init__(self, app, version: str):
        self.app = app
        self.version = version

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        async def send_with_header(message):
            if message["type"] == "http.response.start":
                headers = MutableHeaders(scope=message)
                headers["X-App-Version"] = self.version
            await send(message)

        await self.app(scope, receive, send_with_header)


app = FastAPI()
app.add_middleware(AppVersionMiddleware, version="2.4.1")


@app.get("/")
def home():
    return {"ok": True}


print(TestClient(app).get("/").headers["x-app-version"])

```

Output:

```text
2.4.1
```

| Phase | What Runs |
|---|---|
| Before call_next | Code that reads or tags the incoming request or returns early |
| call_next | Inner middleware then routing then the endpoint |
| After call_next | Code that adds headers or logs or times the outgoing response |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing custom middleware**
> 
> - Pick a concern that really must run on every request.
> - Write an async function that accepts request and call_next.
> - Add the before logic then `response = await call_next(request)` then the after logic.
> - Return the response.
> - Register it with `@app.middleware("http")` and remember the last one added runs first.

![Middleware one wrapping middleware two that wraps the endpoint a deterministic stacking order](../images/custom-middleware/1786057237654-106141121.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Request ID propagation and structured request logging are the two most common reasons to write custom middleware.

![Custom middleware used for request ID propagation and structured request logging](../images/custom-middleware/1786057239272-772225635.png)

In a system with several services the first service creates the ID or reuses one sent by the client or gateway. Every outgoing call to another service sends the same ID in its headers. Every log line includes it. This is the simple version of distributed tracing. Tools such as OpenTelemetry do the same thing with standard trace headers.

---

## 5. Examples

### 5.1 A simple example

A request ID middleware. It reuses an incoming `X-Request-ID` if another service already sent one and creates a fresh UUID otherwise.

```python
import uuid

from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()


@app.middleware("http")
async def add_request_id(request: Request, call_next):
    request_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())
    request.state.request_id = request_id
    response = await call_next(request)
    response.headers["X-Request-ID"] = request_id
    return response


@app.get("/items")
def list_items(request: Request):
    return {"items": [], "request_id": request.state.request_id}


client = TestClient(app)
r1 = client.get("/items")
r2 = client.get("/items")
print(r1.headers["x-request-id"] == r1.json()["request_id"])
print(r1.headers["x-request-id"] != r2.headers["x-request-id"])

r3 = client.get("/items", headers={"X-Request-ID": "order-service-42"})
print(r3.headers["x-request-id"], r3.json())

```

Output:

```text
True
True
order-service-42 {'items': [], 'request_id': 'order-service-42'}
```

### 5.2 A slightly bigger example

A structured logging middleware that records method and path and status code and duration for every request in one key value format. It also logs 404 responses for routes that do not exist because middleware runs before routing.

```python
import logging
import sys
import time

from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

logger = logging.getLogger("access")
logger.setLevel(logging.INFO)
logger.addHandler(logging.StreamHandler(sys.stdout))

app = FastAPI()


@app.middleware("http")
async def log_requests(request: Request, call_next):
    start = time.perf_counter()
    response = await call_next(request)
    duration_ms = (time.perf_counter() - start) * 1000
    logger.info(
        "method=%s path=%s status=%d duration_ms=%.1f",
        request.method,
        request.url.path,
        response.status_code,
        duration_ms,
    )
    return response


@app.get("/slow")
def slow():
    time.sleep(0.2)
    return {"done": True}


client = TestClient(app)
client.get("/slow")
client.get("/does-not-exist")

```

Output (durations will differ slightly on your machine):

```text
method=GET path=/slow status=200 duration_ms=204.5
method=GET path=/does-not-exist status=404 duration_ms=0.3
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Public APIs often return a request ID header on every response. Stripe returns a `Request-Id` header and asks developers to quote it when they contact support. The same idea in FastAPI is a request ID middleware plus logs that always include that ID.

---

## 6. Code Implementation

A custom middleware that creates or reuses a request ID and makes it available to the endpoint and the client.

```python
import uuid

from fastapi import FastAPI, Request

app = FastAPI()


@app.middleware("http")
async def add_request_id(request: Request, call_next):
    request_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())
    request.state.request_id = request_id
    response = await call_next(request)
    response.headers["X-Request-ID"] = request_id
    return response


@app.get("/items")
def list_items(request: Request):
    return {"items": [], "request_id": request.state.request_id}

```

Reusing the incoming header keeps one ID across services. In a public API you may want to accept it only from your own gateway so clients cannot inject confusing values into your logs.

---

## 7. Libraries & Ecosystem

- Starlette provides BaseHTTPMiddleware which `@app.middleware("http")` uses and the ASGI interface for class based middleware.
- `request.state` holds per request data passed from middleware to endpoints.
- The Python `uuid` module creates unique request IDs.
- asgi-correlation-id is a ready made package for request IDs and OpenTelemetry instrumentation for FastAPI adds tracing without custom code.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Covers application specific cross cutting needs that no built in middleware addresses.
- Written once and applied to every route automatically.
- request.state gives a clean way to pass data from middleware down to endpoints.

### 8.2 Limitations

- A bug in middleware affects every single request so it needs careful testing.
- Many stacked layers make the request flow harder to follow.
- Slow logic in middleware adds latency to every request.
- An unhandled exception in the endpoint passes through call_next so the after logic is skipped unless you catch it.

### 8.3 Alternatives to consider

For logic that only some endpoints need a dependency is the better tool. It can be attached to one route or one router and it can return values to the endpoint. For error formatting an exception handler registered with `@app.exception_handler` is cleaner than catching errors in middleware.

---

## 9. Best Practices

- Keep each middleware small and fast and focused on one concern.
- Use request.state to pass data to endpoints instead of global variables.
- Test middleware with TestClient including error responses and unknown routes.
- Wrap call_next in try and except when after logic such as logging must always run.
- Remember that the last middleware added is the outermost one.

---

## 10. Real Company Usage

Request ID headers are standard on large public APIs. Stripe and GitHub both return a request ID header with each response so support teams can find the exact request.

Structured access logging middleware is one of the first custom additions in most production FastAPI projects.

Teams with compliance or audit needs write middleware that records who called which endpoint and when.

---

## 11. Hands-on Project

Build one request context middleware that does three jobs. It sets a request ID and measures processing time and turns any unhandled error into a clean JSON 500 response that still carries the request ID. The test sends one good request and one that crashes.

```python
import logging
import sys
import time
import uuid

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

logger = logging.getLogger("access")
logger.setLevel(logging.INFO)
logger.addHandler(logging.StreamHandler(sys.stdout))

app = FastAPI()


@app.middleware("http")
async def request_context(request: Request, call_next):
    request_id = request.headers.get("X-Request-ID") or uuid.uuid4().hex[:12]
    request.state.request_id = request_id
    start = time.perf_counter()
    try:
        response = await call_next(request)
    except Exception as exc:
        logger.error("request_id=%s unhandled error: %r", request_id, exc)
        response = JSONResponse(
            status_code=500,
            content={"detail": "Internal server error", "request_id": request_id},
        )
    duration_ms = (time.perf_counter() - start) * 1000
    response.headers["X-Request-ID"] = request_id
    response.headers["X-Process-Time-Ms"] = f"{duration_ms:.1f}"
    logger.info(
        "request_id=%s method=%s path=%s status=%d",
        request_id,
        request.method,
        request.url.path,
        response.status_code,
    )
    return response


@app.get("/orders/{order_id}")
def get_order(order_id: int, request: Request):
    if order_id == 0:
        raise RuntimeError("database connection lost")
    return {"order_id": order_id, "request_id": request.state.request_id}


client = TestClient(app)

ok = client.get("/orders/7", headers={"X-Request-ID": "abc123"})
print(ok.status_code, ok.json(), ok.headers["x-request-id"])

broken = client.get("/orders/0", headers={"X-Request-ID": "def456"})
print(broken.status_code, broken.json(), broken.headers["x-request-id"])
print("X-Process-Time-Ms" in broken.headers)

```

Output:

```text
request_id=abc123 method=GET path=/orders/7 status=200
200 {'order_id': 7, 'request_id': 'abc123'} abc123
request_id=def456 unhandled error: RuntimeError('database connection lost')
request_id=def456 method=GET path=/orders/0 status=500
500 {'detail': 'Internal server error', 'request_id': 'def456'} def456
True
```

In a real app use `logger.exception` instead of `logger.error` so the full traceback is saved. Then run it with uvicorn and call `/orders/0` from the browser to see the clean 500 body.

---

## 12. Production Tips & Debugging

- If request.state data is missing in an endpoint check that the middleware set it before calling call_next.
- If a header from middleware is missing on error responses the endpoint probably raised an exception that skipped the after logic.
- If the order of effects looks wrong remember the last added middleware runs first.
- Keep middleware logic minimal since it runs on every request including health checks.

> **Common mistake**
> 
> Putting slow work such as database queries or external API calls inside middleware. That cost is paid by every request in the app including static files and health checks.

---

## 13. Summary

Custom middleware wraps call_next with your own before and after logic and applies it to every request.

- request.state passes data from middleware down to endpoints.
- The last middleware added is the outermost and runs first.
- Catch exceptions around call_next when the after logic must always run.
- This completes Module 16. The next module covers Authentication which checks who is making a request.

