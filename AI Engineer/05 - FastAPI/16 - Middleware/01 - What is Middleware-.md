# What is Middleware?

*AI Engineer › FastAPI › Middleware* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/what-is-middleware

This module covers middleware. Middleware is code that wraps around every request and response that passes through an application and not just one endpoint.

In the earlier Dependencies module a dependency ran before one endpoint and handed it a value. Middleware works at a different level. It runs for every route and it sees both the request coming in and the finished response going back out.

![A request arriving middleware running the endpoint running then the response passing back through middleware](../images/what-is-middleware/1786056976289-661366910.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team wanted to log the total processing time of every request across their whole application and not just a handful of endpoints. A dependency can run code before the endpoint and even clean up after it but it never gets the finished response object so it cannot attach the timing to that response. Middleware solved this cleanly. It wrapped the whole request and response cycle and timed it from before the endpoint started to after the response was built.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some concerns cut across every endpoint. Timing logging adding a header to every response and tagging each request with an ID are examples. Writing that code inside each endpoint means repeating it many times and forgetting it somewhere.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Middleware wraps the entire request-response cycle letting you act before the endpoint runs and after the response is built.

---

## 2. Core Concepts

### 2.1 Middleware wraps every request

Once registered middleware runs for every request the application handles. That includes requests that end in a 404 or a 422 validation error because those responses are also produced inside the layers middleware wraps.

### 2.2 Code before and after call_next

Middleware is an async function that receives the request and a function called call_next. Code before await call_next(request) runs before the endpoint. call_next passes the request on and returns the response. Code after it runs once the response is ready and can read or change it.

### 2.3 Middleware versus dependencies

A dependency is attached to specific endpoints (or to a router or the whole app with dependencies=[...]). It can read the request and return values for the endpoint but it never sees the final response. Middleware is attached to the application. It wraps every request and can touch both the request and the finished response. It runs before routing so it does not know path parameters or which endpoint will match.

### 2.4 Order matters

Several middleware layers wrap each other like layers of an onion. In FastAPI the middleware added last becomes the outermost layer. It runs first on the way in and last on the way out. The hands-on project prints this order.

| Mechanism | Runs for | Sees |
|---|---|---|
| Dependency | The endpoints it is attached to | The request and any values it returns to the endpoint |
| Middleware | Every request including 404 and 422 | The request on the way in and the finished response on the way out |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow understanding middleware flow**
> 
> - A request arrives at the application.
> - Each registered middleware runs its code before call_next starting from the outermost layer.
> - FastAPI routes the request and the matching endpoint function runs.
> - Each middleware runs its code after call_next in reverse order and then the response is sent.

![Middleware running around every request and touching the response too a dependency running only before one specific endpoint](../images/what-is-middleware/1786056980322-262137619.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Once registered middleware wraps every request automatically with no code needed on individual endpoints.

![Middleware wrapping every single request no per-endpoint code needed](../images/what-is-middleware/1786056978649-316801182.png)

---

## 5. Examples

### 5.1 A simple example

A timing middleware that measures how long every request takes and adds the result as a response header. It uses time.perf_counter() which is the right clock for measuring short durations.

```python
import time
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()

@app.middleware("http")
async def add_timing_header(request: Request, call_next):
    start = time.perf_counter()
    response = await call_next(request)
    duration_ms = (time.perf_counter() - start) * 1000
    response.headers["X-Process-Time-Ms"] = f"{duration_ms:.2f}"
    return response

@app.get("/items")
def list_items():
    return {"items": []}

@app.get("/orders")
def list_orders():
    return {"orders": []}

client = TestClient(app)
for path in ["/items", "/orders"]:
    r = client.get(path)
    print(path, r.status_code, "X-Process-Time-Ms" in r.headers)
```

Output:

```text
/items 200 True
/orders 200 True
```

Neither endpoint contains any timing code yet both responses carry the header.

### 5.2 A slightly bigger example

A logging middleware that records the method path and status code for every request. It also logs the 422 from a bad path parameter and the 404 for an unknown route.

```python
import logging
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

logger = logging.getLogger("access")
logger.setLevel(logging.INFO)
handler = logging.StreamHandler()
handler.setFormatter(logging.Formatter("%(name)s %(message)s"))
logger.addHandler(handler)

app = FastAPI()

@app.middleware("http")
async def log_requests(request: Request, call_next):
    response = await call_next(request)
    logger.info("%s %s -> %s", request.method, request.url.path, response.status_code)
    return response

@app.get("/items/{item_id}")
def get_item(item_id: int):
    return {"item_id": item_id}

client = TestClient(app)
client.get("/items/7")
client.get("/items/abc")
client.get("/missing")
```

Output:

```text
access GET /items/7 -> 200
access GET /items/abc -> 422
access GET /missing -> 404
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team added one timing middleware and immediately saw which endpoints were slow across the whole service without touching existing endpoint code. They then sent the header value to their monitoring dashboard and set an alert on requests slower than 500 ms. Uvicorn's own access log does not include request duration so this small middleware filled a real gap.

---

## 6. Code Implementation

A minimal timing middleware. time.perf_counter() is used instead of time.time() because it is a monotonic clock that does not jump when the system clock changes.

```python
import time
from fastapi import FastAPI, Request

app = FastAPI()

@app.middleware("http")
async def add_timing_header(request: Request, call_next):
    start = time.perf_counter()
    response = await call_next(request)
    duration_ms = (time.perf_counter() - start) * 1000
    response.headers["X-Process-Time-Ms"] = f"{duration_ms:.2f}"
    return response

@app.get("/items")
def list_items():
    return {"items": []}
```

---

## 7. Libraries & Ecosystem

- Starlette which provides the underlying ASGI middleware system that FastAPI builds on.
- FastAPI's @app.middleware("http") decorator which is a short way to register HTTP middleware. app.add_middleware() registers middleware classes such as the built in ones in the next topics.
- Observability tools such as OpenTelemetry whose FastAPI instrumentation wraps the app in middleware to record timing and traces for every request.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Applies automatically to every request with no per endpoint setup.
- Sees both the request and the response which enables timing and response headers.
- Keeps cross cutting concerns like logging separate from business logic.

### 8.2 Limitations

- It runs before routing so path parameters and the matched route are not available yet.
- An HTTPException raised inside middleware is not turned into a clean error response by FastAPI's exception handlers. Return a response from the middleware instead.
- Every middleware layer adds a little work to every request so slow code here slows the whole API.

### 8.3 Alternatives to consider

For logic that belongs to specific endpoints a dependency from the earlier module is the more targeted tool. It can also read path parameters and the validated request data that middleware cannot see.

---

## 9. Best Practices

- Keep middleware logic focused and fast since it runs on every request.
- Use middleware only for concerns that apply to the whole application. Keep endpoint specific logic in dependencies.
- Register middleware in a deliberate order and remember that the last one added runs first.

---

## 10. Real Company Usage

FastAPI's own documentation uses a timing middleware that adds an X-Process-Time header as its first middleware example.

OpenTelemetry's FastAPI instrumentation and error trackers such as Sentry hook into FastAPI through middleware so one integration covers every endpoint.

Request ID propagation is another common use. Each request gets an ID in a header so log lines from different services can be matched. The custom middleware topic at the end of this module builds one.

---

## 11. Hands-on Project

Here is a small app with two middleware layers. Each one records when it runs so you can see the onion order for yourself.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()
trace: list[str] = []

@app.middleware("http")
async def inner(request: Request, call_next):
    trace.append("inner before")
    response = await call_next(request)
    trace.append("inner after")
    return response

@app.middleware("http")
async def outer(request: Request, call_next):
    trace.append("outer before")
    response = await call_next(request)
    trace.append("outer after")
    response.headers["X-Handled-By"] = "outer"
    return response

@app.get("/orders")
def list_orders():
    trace.append("endpoint")
    return {"orders": []}

client = TestClient(app)
r = client.get("/orders")
print(r.json(), r.headers["X-Handled-By"])
print(" -> ".join(trace))
```

The outer middleware was registered last so it runs first on the way in and last on the way out. Expected output:

```text
{'orders': []} outer
outer before -> inner before -> endpoint -> inner after -> outer after
```

Swap the two decorated functions in the file and run it again. The order of the trace flips.

---

## 12. Production Tips & Debugging

- If every response carries an unexpected header or delay look for a middleware layer that adds it.
- Keep middleware logic lightweight since it adds latency to every request.
- Wrap risky middleware code in try and except and log the error with the request path. Errors raised here surface as a plain 500 that is harder to trace.

> **Common mistake**
> 
> Copying the same timing or logging code into a dependency on every endpoint for a concern that applies to the whole application. Middleware covers every endpoint at once with far less repeated code.

---

## 13. Summary

Middleware wraps the entire request and response cycle. It runs before every endpoint and again after every response is built.

- It differs from a dependency by seeing both sides of the cycle and applying to the whole application.
- It fits cross cutting concerns like timing logging and response headers.
- The next topic covers CORS Middleware which is a very commonly needed built in middleware.

