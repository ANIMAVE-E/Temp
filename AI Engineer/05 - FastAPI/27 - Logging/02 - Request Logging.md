# Request Logging

*AI Engineer › FastAPI › Logging* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/request-logging

The Middleware module earlier in this course showed code that wraps every request. This topic uses that same pattern for logging. One middleware records the method, path, status code and time taken for every request, so no endpoint needs its own logging code.

It builds directly on the previous topic. The logger, levels and handlers from Python Logging decide where these lines go. Here you decide what each request line should contain, what must never be in it and how to make one request easy to trace across many log lines.

![A request arriving middleware logging it method path status and duration recorded](../images/request-logging/1786060060162-918945790.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Think**
> 
> A team running a college admissions API saw error alerts climb on result day. Their logs only had messages written inside a few endpoints, so they could not tell which endpoints were failing or how slow they were. They added one request logging middleware that wrote method, path, status and duration for every call. Within minutes the logs showed that only the /results/{roll_no} endpoint was returning 500 and taking over four seconds. The fix went to the right place on the first try.

### 1.2 The business problem

> 💡 **Think**
> 
> Without request logs you can see that something is wrong but not where. Support teams cannot match a user's complaint to a real request. Slow endpoints go unnoticed until users leave. Adding a log line to every endpoint by hand is repetitive and somebody always forgets one.

### 1.3 Why this concept is needed

> 💡 **Think**
> 
> A middleware sees every request and every response in one place. It gives the same log line for every endpoint, including ones added later, and gives one place to remove sensitive data before it is written.

---

## 2. Core Concepts

### 2.1 Reusing the middleware pattern

A function decorated with @app.middleware("http") receives the request and a call_next function. Code before await call_next(request) runs before the endpoint. Code after it runs once the response is ready. Request logging records the start time before and writes one log line after.

### 2.2 What to log per request

The core fields are method, path, status code and duration in milliseconds. Useful extras are a request ID, the client IP, the user ID once authentication is known and a few safe query parameters. Measure duration with time.perf_counter() rather than time.time(). perf_counter is a monotonic clock meant for measuring intervals and it is not affected by system clock changes.

### 2.3 Request IDs

A request ID is a short unique string attached to one request. The middleware reads it from an incoming X-Request-ID header when a load balancer or mobile app already set one or creates a new one. It is added to every log line and returned in the response header. When a user reports a problem support can ask for that ID and find every line about that one request.

### 2.4 Failed requests and redaction

If the endpoint raises an unhandled exception, call_next raises too and any log call after it is skipped. That hides exactly the requests you care about most. Put the log call in a finally block with the status defaulting to 500. Before writing anything remove secrets. Authorization, Cookie and API key headers must never be logged and neither should tokens or OTPs that some apps send in query strings.

### 2.5 Structured versus plain text logs

A plain line like GET /items 200 12ms is easy to read but hard to query. A JSON line such as {"path": "/items", "status": 200, "duration_ms": 12} lets a log tool filter on status >= 500 or sort by duration. Most teams start with key=value text and move to JSON once logs go to a central tool.

| Field | Example | Why it helps |
|---|---|---|
| method and path | GET /orders/101 | Shows which endpoint was called |
| status | 500 | Separates successes from client and server errors |
| duration_ms | 254 | Finds slow endpoints |
| request_id | mob-7f3a | Links all lines for one request and matches user reports |
| client | 49.36.x.x | Helps spot abuse from one address |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Think**
> 
> - Register a middleware with @app.middleware("http").
> - Skip noisy paths such as /health.
> - Read or create a request ID and record the start time with perf_counter.
> - Call call_next inside try and keep the status code, defaulting to 500.
> - Add X-Request-ID to the response headers.
> - In finally compute the duration, redact sensitive values and write one log line.

![The middleware pattern from the earlier module logging added every request genuinely logged automatically](../images/request-logging/1786060062982-885954654.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows the middleware sitting between the incoming request and the endpoint, with redaction happening before anything reaches the log output. The Authorization header is replaced with a placeholder so the token never lands in log storage where many more people can read it than can read the database.

Uvicorn already prints its own access log line for each request through the uvicorn.access logger. Once you have your own middleware you usually turn that off with the --no-access-log option so each request is not logged twice. The middleware version is better because you control the fields.

![An Authorization header genuinely redacted before logging](../images/request-logging/1786060064623-715678065.png)

---

## 5. Examples

### 5.1 A simple example

This is the smallest useful request logger. It configures the app.requests logger at INFO and logs three requests through the FastAPI test client.

```python
import logging
import sys
import time

from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

logging.basicConfig(level=logging.WARNING, format="%(levelname)s %(name)s: %(message)s", stream=sys.stdout)
logger = logging.getLogger("app.requests")
logger.setLevel(logging.INFO)

app = FastAPI()


@app.middleware("http")
async def log_requests(request: Request, call_next):
    start = time.perf_counter()
    response = await call_next(request)
    duration_ms = (time.perf_counter() - start) * 1000
    logger.info(
        "%s %s status=%s duration_ms=%.1f",
        request.method, request.url.path, response.status_code, duration_ms,
    )
    return response


@app.get("/items")
def list_items():
    return {"items": ["kurta", "bottle"]}


@app.post("/items")
def create_item(item: dict):
    return item


client = TestClient(app)
client.get("/items")
client.post("/items", json={"name": "bat"})
client.get("/missing")
```

Output:

```text
INFO app.requests: GET /items status=200 duration_ms=1.2
INFO app.requests: POST /items status=200 duration_ms=1.0
INFO app.requests: GET /missing status=404 duration_ms=0.3
```

Your durations will be slightly different. The 404 for /missing is still logged because the router produced a normal response. The root logger is left at WARNING so other libraries stay quiet while app.requests logs at INFO.

### 5.2 A slightly bigger example

Redaction is easiest to test as plain functions. These two helpers replace sensitive header and query parameter values before they are logged.

```python
SENSITIVE_HEADERS = {"authorization", "cookie", "x-api-key"}
SENSITIVE_PARAMS = {"token", "otp", "password"}


def redact_headers(headers: dict[str, str]) -> dict[str, str]:
    return {
        k: "[REDACTED]" if k.lower() in SENSITIVE_HEADERS else v
        for k, v in headers.items()
    }


def redact_params(params: dict[str, str]) -> dict[str, str]:
    return {
        k: "[REDACTED]" if k.lower() in SENSITIVE_PARAMS else v
        for k, v in params.items()
    }


print(redact_headers({
    "User-Agent": "okhttp/4.12",
    "Authorization": "Bearer eyJhbGciOi...",
    "Cookie": "session=abc123",
    "Accept": "application/json",
}))
print(redact_params({"page": "2", "token": "reset-9f8e7d", "q": "laptop"}))
```

Output:

```text
{'User-Agent': 'okhttp/4.12', 'Authorization': '[REDACTED]', 'Cookie': '[REDACTED]', 'Accept': 'application/json'}
{'page': '2', 'token': '[REDACTED]', 'q': 'laptop'}
```

Matching is done in lower case because HTTP header names are case insensitive. Keeping the key but hiding the value is better than dropping it. You can still see that a token was sent without seeing the token.

### 5.3 A real-world production example

> 💡 **Think**
> 
> Platform teams in larger companies often publish one shared request logging middleware that every service installs. Every service then writes the same field names such as request_id, path, status and duration_ms. Dashboards and alerts like error rate above two percent for any path work across all services without per team changes.

---

## 6. Code Implementation

Here is a middleware ready for real use. It skips the health check, uses or creates a request ID, returns it in the response and still logs requests that crash with an exception.

```python
import logging
import sys
import time
import uuid

from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

logging.basicConfig(level=logging.WARNING, format="%(levelname)s %(name)s: %(message)s", stream=sys.stdout)
logger = logging.getLogger("app.requests")
logger.setLevel(logging.INFO)

SKIP_PATHS = {"/health"}

app = FastAPI()


@app.middleware("http")
async def log_requests(request: Request, call_next):
    if request.url.path in SKIP_PATHS:
        return await call_next(request)

    request_id = request.headers.get("x-request-id") or uuid.uuid4().hex[:12]
    request.state.request_id = request_id
    client_ip = request.client.host if request.client else "-"
    start = time.perf_counter()
    status_code = 500
    try:
        response = await call_next(request)
        status_code = response.status_code
        response.headers["X-Request-ID"] = request_id
        return response
    finally:
        duration_ms = (time.perf_counter() - start) * 1000
        logger.info(
            "request_id=%s method=%s path=%s status=%s duration_ms=%.0f client=%s",
            request_id, request.method, request.url.path, status_code, duration_ms, client_ip,
        )


@app.get("/health")
def health():
    return {"ok": True}


@app.get("/orders/{order_id}")
def get_order(order_id: int):
    return {"id": order_id, "status": "shipped"}


@app.get("/reports")
def build_report():
    raise RuntimeError("report service is down")


client = TestClient(app, raise_server_exceptions=False)
client.get("/health")
r = client.get("/orders/101", headers={"X-Request-ID": "mob-7f3a"})
print("response header:", r.headers["x-request-id"])
r = client.get("/reports", headers={"X-Request-ID": "web-19c2"})
print("reports status:", r.status_code)
```

Output:

```text
INFO app.requests: request_id=mob-7f3a method=GET path=/orders/101 status=200 duration_ms=1 client=testclient
response header: mob-7f3a
INFO app.requests: request_id=web-19c2 method=GET path=/reports status=500 duration_ms=1 client=testclient
reports status: 500
```

The /health call produced no line. The X-Request-ID sent by the client came back in the response header. The /reports endpoint raised an error but the finally block still logged it as status 500. Without try and finally that request would be missing from the logs. Your durations will differ.

---

## 7. Libraries & Ecosystem

- FastAPI and Starlette middleware. @app.middleware("http") is a shortcut for Starlette's BaseHTTPMiddleware.
- Python's logging module from the previous topic for levels, handlers and formatters.
- asgi-correlation-id which handles X-Request-ID headers and adds the ID to log records.
- structlog and python-json-logger for JSON log output.
- OpenTelemetry instrumentation for FastAPI which records request traces and timings for tracing tools.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Every endpoint is logged the same way without changing endpoint code.
- Duration data shows slow endpoints directly from the logs.
- Request IDs connect a user complaint to the exact log lines.
- Redaction lives in one place instead of in every endpoint.

### 8.2 Limitations

- High traffic services produce a very large number of lines and log storage costs money.
- The middleware cannot see the response body cheaply. Reading it means buffering the whole response.
- BaseHTTPMiddleware adds a little overhead per request. Very high throughput apps sometimes write a pure ASGI middleware instead.
- Any new sensitive header or parameter must be added to the redaction list or it will leak.

### 8.3 Alternatives to consider

For very high traffic log only a sample of successful requests and all errors and slow requests. Some teams rely on the access logs of a load balancer or API gateway such as Nginx or AWS ALB instead of the app. For a full view of time spent inside each request use distributed tracing through OpenTelemetry alongside the request log.

---

## 9. Best Practices

- Log method, path, status, duration and request ID for every request.
- Log inside finally so failed requests are never missed.
- Return the request ID in an X-Request-ID response header.
- Redact Authorization, Cookie, API keys, tokens and OTPs before logging.
- Skip health checks and other very frequent probes.
- Raise the level to WARNING for slow requests and 4xx and to ERROR for 5xx so alerts can filter on level.

---

## 10. Real Company Usage

Heroku's router writes a log line for every request with fields such as method, path, status, connect and service time and a request_id. Heroku also passes that ID to the app in an X-Request-ID header so app logs can be matched to router logs. Nginx and AWS Application Load Balancer access logs work on the same idea with configurable fields.

The OWASP Logging Cheat Sheet lists session IDs, access tokens, passwords and other secrets as data that should not be recorded directly in logs and suggests masking or removing it. The redaction in this lesson follows that advice.

---

## 11. Hands-on Project

Build a JSON request logger. It redacts sensitive query parameters, flags slow requests, and picks the log level from the outcome. INFO is for normal requests, WARNING for 4xx and slow requests, and ERROR for 5xx.

```python
import json
import logging
import sys
import time
import uuid

from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

SLOW_MS = 200
SENSITIVE_PARAMS = {"token", "otp", "password"}
SKIP_PATHS = {"/health"}


class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        entry = {"level": record.levelname, "logger": record.name, "msg": record.getMessage()}
        entry.update(getattr(record, "fields", {}))
        return json.dumps(entry)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
logger = logging.getLogger("app.requests")
logger.setLevel(logging.INFO)
logger.addHandler(handler)
logger.propagate = False

app = FastAPI()


def safe_query(request: Request) -> dict[str, str]:
    return {
        k: "[REDACTED]" if k.lower() in SENSITIVE_PARAMS else v
        for k, v in request.query_params.items()
    }


@app.middleware("http")
async def log_requests(request: Request, call_next):
    if request.url.path in SKIP_PATHS:
        return await call_next(request)
    request_id = request.headers.get("x-request-id") or uuid.uuid4().hex[:12]
    start = time.perf_counter()
    status_code = 500
    try:
        response = await call_next(request)
        status_code = response.status_code
        response.headers["X-Request-ID"] = request_id
        return response
    finally:
        duration_ms = round((time.perf_counter() - start) * 1000)
        fields = {
            "request_id": request_id,
            "method": request.method,
            "path": request.url.path,
            "query": safe_query(request),
            "status": status_code,
            "duration_ms": duration_ms,
            "slow": duration_ms >= SLOW_MS,
        }
        if status_code >= 500:
            level = logging.ERROR
        elif fields["slow"] or status_code >= 400:
            level = logging.WARNING
        else:
            level = logging.INFO
        logger.log(level, "request finished", extra={"fields": fields})


@app.get("/health")
def health():
    return {"ok": True}


@app.get("/search")
def search(q: str):
    return {"q": q, "results": []}


@app.get("/reset-password")
def reset_password(token: str):
    return {"valid": token.startswith("reset-")}


@app.get("/reports/monthly")
def monthly_report():
    time.sleep(0.25)
    return {"rows": 120}


@app.get("/crash")
def crash():
    raise RuntimeError("database connection lost")


client = TestClient(app, raise_server_exceptions=False)
calls = [
    ("/health", "a1"),
    ("/search?q=laptop&page=2", "a2"),
    ("/reset-password?token=reset-9f8e7d", "a3"),
    ("/reports/monthly", "a4"),
    ("/crash", "a5"),
    ("/orders", "a6"),
]
for url, rid in calls:
    client.get(url, headers={"X-Request-ID": rid})
```

Output:

```text
{"level": "INFO", "logger": "app.requests", "msg": "request finished", "request_id": "a2", "method": "GET", "path": "/search", "query": {"q": "laptop", "page": "2"}, "status": 200, "duration_ms": 1, "slow": false}
{"level": "INFO", "logger": "app.requests", "msg": "request finished", "request_id": "a3", "method": "GET", "path": "/reset-password", "query": {"token": "[REDACTED]"}, "status": 200, "duration_ms": 1, "slow": false}
{"level": "WARNING", "logger": "app.requests", "msg": "request finished", "request_id": "a4", "method": "GET", "path": "/reports/monthly", "query": {}, "status": 200, "duration_ms": 254, "slow": true}
{"level": "ERROR", "logger": "app.requests", "msg": "request finished", "request_id": "a5", "method": "GET", "path": "/crash", "query": {}, "status": 500, "duration_ms": 1, "slow": false}
{"level": "WARNING", "logger": "app.requests", "msg": "request finished", "request_id": "a6", "method": "GET", "path": "/orders", "query": {}, "status": 404, "duration_ms": 0, "slow": false}
```

Each request is one JSON line that a log tool can filter on. The token is redacted. The monthly report crossed the 200 ms threshold so it is a WARNING with slow set to true. The crash is an ERROR with status 500 and the unknown /orders path is a WARNING with 404. Your durations will differ. Now try this yourself. Add the client IP and user agent to the fields. Log only one in ten successful requests but every slow or failed one. Send an Authorization header and confirm it never appears.

---

## 12. Production Tips & Debugging

- If requests that crash are missing from the logs move the log call into a finally block.
- If every request appears twice turn off Uvicorn's access log with --no-access-log or remove its handler.
- Search the logs now and then for words like Bearer, password and token to catch leaks.
- Use the request ID from a user's error screen to pull every line for that request.
- Watch the p95 and p99 duration per path rather than the average. A few slow requests hide inside a good average.

> **Note**
> 
> Logging the full request headers or body with a line like logger.info("%s", dict(request.headers)). It feels helpful while debugging but it writes Bearer tokens and session cookies into log storage that many people and tools can read. Log selected fields and redact the rest.

---

## 13. Summary

Request logging middleware writes one consistent line for every request with its method, path, status, duration and request ID. It removes secrets before writing and still logs requests that fail.

- Use perf_counter for timing and log inside finally.
- Attach a request ID and return it in the response.
- Redact sensitive headers and query parameters.
- Prefer structured JSON once logs go to a central tool.
- The next topic covers Error Logging which records full exception details and tracebacks so failures can be debugged.

