# Request Object

*AI Engineer › FastAPI › Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/request-object

Typed parameters like Query Path Header and Body cover most needs. Sometimes an endpoint needs raw access to the incoming request itself. The Request object provides exactly that.

Declaring a parameter typed as Request gives you direct access to the URL headers query string client address and raw body all in one object. It is the Request class from Starlette which FastAPI re exports as fastapi.Request.

![A Request parameter giving raw access to everything about the incoming request headers URL client info](../images/request-object/1786055882792-263408352.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an audit trail for money transfers needed the method the path every relevant header and the client IP together for each write. Declaring a dozen separate Header parameters on every endpoint was not practical. One small dependency that took a Request parameter collected all of it in one place.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some low level needs like logging every header reading the raw URL or verifying a webhook signature on the exact body bytes do not fit neatly into individually typed parameters.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The Request object gives direct raw access to everything about the incoming request for cases typed parameters alone do not cover well.

---

## 2. Core Concepts

### 2.1 Declaring a Request parameter

Adding a parameter typed as Request to an endpoint or a dependency gives you that object automatically with no Depends needed. FastAPI recognises the type hint. Request parameters do not appear in the generated docs because they are not read from the client as a value.

### 2.2 Common attributes

request.url gives the full URL and request.url.path just the path. request.headers is a case insensitive mapping. request.query_params and request.path_params hold raw string values. request.client holds the client host and port and can be None. request.cookies and request.method are also there.

### 2.3 When to prefer typed parameters instead

For a specific known value Query Header or Path stays cleaner and more self documenting than reading it manually off Request. Typed parameters are validated and converted for you. Values read from Request are raw strings.

### 2.4 Request in dependencies and middleware

Request is also used inside dependencies as you saw in the previous module and inside middleware which a later topic covers. Reading the body needs await because it is streamed so use await request.json() or await request.body() in an async def endpoint.

| Need | Approach |
|---|---|
| One specific known header | Header() typed parameter |
| All headers or raw access | Request object directly |
| Exact body bytes for a signature check | await request.body() |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using the Request object**
> 
> - Decide the need is low level and beyond a single typed parameter.
> - Add a parameter typed as Request to the endpoint or dependency.
> - Read the attribute you need like headers url or client.
> - Use await for body reads and treat every value as a raw string.

![Typed parameters being enough calling for Query Header Body needing raw access calling for Request directly](../images/request-object/1786055885586-646577553.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

url headers and client are three of the most frequently accessed attributes on the Request object.

![The Request object exposing url headers and client as commonly used attributes](../images/request-object/1786055887431-515333461.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint reading URL parts from the Request object next to a normal typed path parameter. Notice that path_params keeps the raw string while the typed parameter is converted to an int.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/shops/{shop_id}/search")
def search(shop_id: int, request: Request):
    return {
        "full_url": str(request.url),
        "path": request.url.path,
        "query": dict(request.query_params),
        "path_params": request.path_params,
        "typed_shop_id": shop_id,
    }

client = TestClient(app)
print(client.get("/shops/42/search?q=rice&page=2").json())
```

```text
{'full_url': 'http://testserver/shops/42/search?q=rice&page=2', 'path': '/shops/42/search', 'query': {'q': 'rice', 'page': '2'}, 'path_params': {'shop_id': '42'}, 'typed_shop_id': 42}
```

### 5.2 A slightly bigger example

A webhook endpoint reading headers the client IP and the raw body. It is async def because reading the body needs await. The raw bytes are what a payment gateway signature check is computed over.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()

@app.post("/webhook")
async def webhook(request: Request):
    raw = await request.body()
    data = await request.json()
    return {
        "content_type": request.headers.get("content-type"),
        "user_agent": request.headers.get("user-agent"),
        "client_ip": request.client.host if request.client else None,
        "raw_bytes": len(raw),
        "event": data["event"],
    }

client = TestClient(app)
print(client.post("/webhook", json={"event": "payment.captured"}, headers={"User-Agent": "razorpay-test"}).json())
```

```text
{'content_type': 'application/json', 'user_agent': 'razorpay-test', 'client_ip': 'testclient', 'raw_bytes': 28, 'event': 'payment.captured'}
```

TestClient reports its client host as testclient. Under a real server you would see an IP address here.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Payment gateways such as Razorpay and Stripe sign each webhook over the exact raw request body. Their docs ask you to verify the signature before trusting the payload. In FastAPI that means reading await request.body() from the Request object since a parsed Pydantic model no longer has the original bytes.

---

## 6. Code Implementation

An endpoint using Request directly to access URL headers and client info together.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/debug")
def debug_info(request: Request):
    return {
        "url": str(request.url),
        "method": request.method,
        "headers": dict(request.headers),
        "client": request.client.host if request.client else None,
    }

client = TestClient(app)
print(client.get("/debug?x=1", headers={"X-Trace": "abc"}).json())
```

```text
{'url': 'http://testserver/debug?x=1', 'method': 'GET', 'headers': {'host': 'testserver', 'accept': '*/*', 'accept-encoding': 'gzip, deflate', 'connection': 'keep-alive', 'user-agent': 'testclient', 'x-trace': 'abc'}, 'client': 'testclient'}
```

Header names come back in lower case because HTTP headers are case insensitive and Starlette normalises them. Never ship an endpoint like this publicly since it would echo cookies and tokens back.

---

## 7. Libraries & Ecosystem

- Starlette providing the Request class that FastAPI builds on and re exports.
- FastAPI injecting a Request parameter automatically into endpoints and dependencies with no Depends needed.
- Uvicorn whose --proxy-headers and --forwarded-allow-ips options decide whether request.client shows the real user IP behind a proxy.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives complete raw access to the incoming request in one place.
- Fits low level needs like logging and signature checks that typed parameters cannot cover cleanly.
- Available in endpoints dependencies and middleware alike.

### 8.2 Limitations

- Less self documenting than a typed parameter since the generated docs show nothing about what an endpoint reads from Request.
- Easy to overuse for values that a typed parameter would express more clearly.
- Reading from Request skips the automatic validation and type conversion that typed parameters provide.
- Behind a load balancer request.client.host is the proxy address unless proxy headers are configured.

### 8.3 Alternatives to consider

For any specific known value a typed parameter like Header or Query documents intent clearly and should be preferred over reading it manually from Request.

---

## 9. Best Practices

- Reserve Request for low level needs and not as a shortcut around typed parameters.
- Prefer Query Header and Path for any specific known value an endpoint needs.
- Trust X-Forwarded-For only when your own proxy sets it since any client can send that header.
- Document any non obvious use of Request clearly since it is not visible in the generated docs.

---

## 10. Real Company Usage

Request logging and tracing integrations for FastAPI read method path and headers from the Request object to build their records.

Audit trails for sensitive write operations commonly capture method path client IP and user agent from the Request object.

Webhook receivers for payment and messaging providers read the raw body from Request to verify signatures.

---

## 11. Hands-on Project

Here is a small audit trail for a banking style API. An audit dependency takes the Request and records method path IP and user agent. It prefers the first X-Forwarded-For address when a proxy sent one. An Annotated alias adds it to each write endpoint.

```python
from typing import Annotated

from fastapi import Depends, FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()
audit_log = []

def client_ip(request: Request) -> str | None:
    forwarded = request.headers.get("x-forwarded-for")
    if forwarded:
        return forwarded.split(",")[0].strip()
    return request.client.host if request.client else None

def audit(request: Request):
    record = {
        "method": request.method,
        "path": request.url.path,
        "ip": client_ip(request),
        "agent": request.headers.get("user-agent"),
    }
    yield
    audit_log.append(record)

Audited = Annotated[None, Depends(audit)]

@app.post("/accounts/{account_id}/transfer")
def transfer(account_id: int, amount: float, _: Audited):
    return {"account": account_id, "sent": amount}

@app.delete("/accounts/{account_id}")
def close_account(account_id: int, _: Audited):
    return {"closed": account_id}

client = TestClient(app)
client.post("/accounts/7/transfer?amount=2500", headers={"Authorization": "Bearer secret", "User-Agent": "mobile-app"})
client.delete("/accounts/7", headers={"X-Forwarded-For": "49.36.10.5, 10.0.0.2"})
for row in audit_log:
    print(row)
```

Running the file prints this. The record is appended after yield so only successful writes are logged. The second call shows the real user IP taken from X-Forwarded-For instead of the proxy address. The Authorization header is never copied into the record.

```text
{'method': 'POST', 'path': '/accounts/7/transfer', 'ip': 'testclient', 'agent': 'mobile-app'}
{'method': 'DELETE', 'path': '/accounts/7', 'ip': '49.36.10.5', 'agent': 'testclient'}
```

---

## 12. Production Tips & Debugging

- If an endpoint reads many values manually from Request that could be typed parameters consider refactoring for clarity.
- Be careful exposing full Request details like headers in any public response since they include cookies and Authorization tokens.
- Reading the body twice works in FastAPI because the bytes are cached on the Request but middleware that consumes the stream can leave the endpoint with an empty body.
- Use Request in shared middleware and dependencies where broad raw access is the right tool.

> **Common mistake**
> 
> Calling request.json() without await inside an async def endpoint. It returns a coroutine object instead of the data. Another common mistake is reading a single known value off request.headers instead of declaring a typed Header parameter and losing validation and docs.

---

## 13. Summary

The Request object gives direct raw access to the incoming request for low level needs that typed parameters do not cover well.

- url headers query_params client and body are its most used parts.
- Prefer typed parameters for any specific known value and keep Request for broader raw access.
- The next topic covers the Response object which gives the same control over the outgoing response.

