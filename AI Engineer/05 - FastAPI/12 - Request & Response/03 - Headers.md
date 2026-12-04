# Headers

*AI Engineer › FastAPI › Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/headers-2

HTTP headers are key value pairs that travel with every request and response. They carry information about the message rather than the message itself such as who the client is what format it accepts or which trace it belongs to. This topic pulls together reading them as typed parameters and setting them on the way out.

Most header names contain hyphens like User-Agent or X-Request-ID. A hyphen is not allowed in a Python variable name so FastAPI converts between the two styles for you.

![An incoming header read through a Header parameter becoming a typed validated value](../images/headers-2/1786055986179-811695214.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team tracing requests across several internal services needed to read an incoming X-Request-ID header and send it back on the response. They first wrote a parameter called request_id and it was always None because FastAPI looked for a header named request-id. Renaming the parameter to x_request_id fixed it. FastAPI turned the underscores into hyphens and matched the real X-Request-ID header without caring about upper or lower case.

### 1.2 The business problem

> 💡 **The business problem**
> 
> HTTP headers use hyphens that are not valid in Python identifiers. Without help every endpoint would have to dig through raw request headers by string name and convert and validate each value by hand.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A Header parameter reads an incoming header with name conversion type conversion and validation. response.headers sets outgoing ones. Together they cover both directions in a few lines.

---

## 2. Core Concepts

### 2.1 Reading headers with Header

A parameter whose default is Header() reads one specific incoming header. It supports the same options as Query or Path such as a default value max_length or ge and le for numbers. A header declared with a default is optional and a header declared as Header() with no default is required so a missing one returns 422. The Annotated style x_request_id: Annotated[str | None, Header()] = None works the same way.

### 2.2 Automatic name conversion

A Python parameter named x_request_id maps to the header name x-request-id. HTTP header names are case insensitive so this matches X-Request-ID X-Request-Id or any other casing the client sends. If a header really contains underscores pass Header(convert_underscores=False) to turn the conversion off. Many proxies such as Nginx drop headers with underscores by default so hyphens are the safer choice.

### 2.3 Setting headers on the way out

response.headers on the Response parameter from the previous topic is a dictionary like object for adding or modifying outgoing headers. Values must be strings. Headers set this way are dropped if the endpoint raises HTTPException so pass headers=... to HTTPException when an error response needs them too.

### 2.4 Common standard headers

Authorization carries credentials such as a bearer token. Content-Type says what format the body is in. Accept says which format the client wants back. User-Agent identifies the client software. Custom headers often start with X- such as X-Request-ID even though the X- prefix is now only a convention.

| Direction | Mechanism |
|---|---|
| Reading one known incoming header | Header() typed parameter |
| Reading a header sent several times | list[str] typed Header() parameter |
| Reading all incoming headers | request.headers from the Request object |
| Setting outgoing headers | response.headers dictionary |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow reading and setting headers**
> 
> - Declare a Header parameter for any incoming header needed.
> - FastAPI converts the Python name to the real header name automatically.
> - To set an outgoing header modify response.headers in the function.
> - Both directions work together naturally in the same endpoint.

![Reading incoming headers via a Header parameter writing outgoing headers via the response headers dictionary](../images/headers-2/1786055988599-786990107.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The automatic name conversion lets you write valid Python names that still map to real header names. The conversion is only from underscore to hyphen. A camelCase name like requestId is not changed so it would look for a header called requestid.

![A Python parameter name x_request_id automatically converted to the real header name X-Request-ID](../images/headers-2/1786055990404-176003000.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint reads the User-Agent header and logs it. Without a header the TestClient sends its own default value testclient. TestClient runs requests against the app inside the same Python process so the file runs with plain python. The Testing module covers it in depth.

```python
from fastapi import FastAPI, Header
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/hello")
def hello(user_agent: str | None = Header(default=None)):
    print("request from:", user_agent)
    return {"message": "Namaste", "client": user_agent}

client = TestClient(app)
print(client.get("/hello").json())
print(client.get("/hello", headers={"User-Agent": "ShopKaroApp/10.2 Android"}).json())

# request from: testclient
# {'message': 'Namaste', 'client': 'testclient'}
# request from: ShopKaroApp/10.2 Android
# {'message': 'Namaste', 'client': 'ShopKaroApp/10.2 Android'}
```

### 5.2 A slightly bigger example

An endpoint reads an incoming X-Request-ID header and echoes it back as an outgoing response header. If the client did not send one the server makes a new id with uuid4 so every response can still be traced.

```python
import uuid
from fastapi import FastAPI, Header, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/orders")
def list_orders(response: Response, x_request_id: str | None = Header(default=None)):
    request_id = x_request_id or str(uuid.uuid4())
    response.headers["X-Request-ID"] = request_id
    return {"orders": [101, 102]}

client = TestClient(app)
sent = client.get("/orders", headers={"x-request-id": "req-42"})
print(sent.headers["X-Request-ID"])
fresh = client.get("/orders")
print(len(fresh.headers["x-request-id"]))

# req-42
# 36
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Distributed tracing works this way. The first service that receives a request creates a trace id and every call it makes to other services carries that id in a header. The W3C Trace Context standard defines the traceparent header for this and OpenTelemetry uses it by default. Each FastAPI service reads the incoming header and attaches it to its own logs and outgoing calls. A single search for one id then shows the whole journey of a request across many services.

---

## 6. Code Implementation

Headers arrive as text but FastAPI converts and validates them like any other parameter. Here X-Page-Size is converted to an int and limited to 100. A header that appears more than once is collected into a list when the parameter type is list[str].

```python
from fastapi import FastAPI, Header
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/products")
def list_products(
    x_page_size: int = Header(default=10, ge=1, le=100),
    x_feature: list[str] | None = Header(default=None),
):
    return {"page_size": x_page_size, "features": x_feature or []}

client = TestClient(app)
print(client.get("/products").json())
print(client.get("/products", headers=[("X-Page-Size", "25"), ("X-Feature", "dark-mode"), ("X-Feature", "upi-autopay")]).json())
bad = client.get("/products", headers={"X-Page-Size": "500"})
print(bad.status_code, bad.json()["detail"][0]["loc"], bad.json()["detail"][0]["msg"])

# {'page_size': 10, 'features': []}
# {'page_size': 25, 'features': ['dark-mode', 'upi-autopay']}
# 422 ['header', 'x-page-size'] Input should be less than or equal to 100
```

---

## 7. Libraries & Ecosystem

- FastAPI Header the typed parameter for reading incoming headers with conversion and validation.
- Starlette Response providing the headers dictionary for setting outgoing ones.
- Starlette Request whose request.headers gives raw case insensitive access to every incoming header.
- OpenTelemetry instrumentation for FastAPI which reads and propagates the standard traceparent header for you.
- The automatically generated docs listing every declared Header parameter with a text box in Try it out.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reads and validates headers with the same clean syntax as any other typed parameter.
- Automatic name conversion removes the friction of Python-invalid hyphenated names.
- Setting outgoing headers stays simple through the familiar Response object.

### 8.2 Limitations

- Header values arrive as text. FastAPI converts simple types like int or bool but structured data needs manual parsing.
- Very many individual Header parameters can make a function signature long. A Pydantic model with Header() can group them in recent FastAPI versions.
- Headers are protected in transit only when the connection uses HTTPS. Proxies that end TLS and logging tools can still see and store them so avoid putting secrets other than proper credentials in them.

### 8.3 Alternatives to consider

For reading many headers at once or headers whose names are not known in advance the Request object from the Request Object topic gives raw access through request.headers. For a header that every endpoint must read or set such as a request id a dependency or a middleware avoids repeating the same parameter everywhere.

---

## 9. Best Practices

- Use Header for any specific known header an endpoint needs so it is validated and documented.
- Name parameters in snake_case with the X- prefix as x_ so the conversion matches real header names.
- Propagate tracing headers like X-Request-ID or traceparent consistently on both incoming and outgoing sides.
- Return the request id on error responses too by passing headers to HTTPException.

---

## 10. Real Company Usage

OpenTelemetry the open source observability standard propagates trace context through the W3C traceparent header across services.

Authentication schemes such as OAuth 2.0 bearer tokens are sent in the Authorization header. FastAPI security helpers read it for you as later modules show.

Many public APIs such as Stripe and GitHub version their API or return rate limit details through custom request and response headers. Caching layers read and set headers like Cache-Control and ETag.

---

## 11. Hands-on Project

This project builds a pricing endpoint that propagates a request id and picks a response format from an X-API-Version header. An unsupported version returns 400 and still carries the request id because it is passed to HTTPException.

```python
import uuid
from fastapi import FastAPI, Header, HTTPException, Response
from fastapi.testclient import TestClient

app = FastAPI()

SUPPORTED_VERSIONS = {"2025-01", "2026-06"}
PRICES = {"2025-01": {"plan": "pro", "price": 199}, "2026-06": {"plan": "pro", "price_paise": 19900}}

@app.get("/pricing")
def pricing(
    response: Response,
    x_request_id: str | None = Header(default=None, max_length=64),
    x_api_version: str = Header(default="2026-06"),
):
    request_id = x_request_id or uuid.uuid4().hex
    response.headers["X-Request-ID"] = request_id
    if x_api_version not in SUPPORTED_VERSIONS:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported API version {x_api_version}",
            headers={"X-Request-ID": request_id},
        )
    response.headers["X-API-Version"] = x_api_version
    return PRICES[x_api_version]

client = TestClient(app)

r1 = client.get("/pricing", headers={"X-Request-ID": "trace-001"})
print(r1.status_code, r1.headers["x-request-id"], r1.headers["x-api-version"], r1.json())

r2 = client.get("/pricing", headers={"x-request-id": "trace-002", "X-API-VERSION": "2025-01"})
print(r2.status_code, r2.headers["x-request-id"], r2.headers["x-api-version"], r2.json())

r3 = client.get("/pricing", headers={"X-Request-ID": "trace-003", "X-API-Version": "2019-01"})
print(r3.status_code, r3.headers["x-request-id"], r3.json())

r4 = client.get("/pricing")
print(r4.status_code, len(r4.headers["x-request-id"]))

# 200 trace-001 2026-06 {'plan': 'pro', 'price_paise': 19900}
# 200 trace-002 2025-01 {'plan': 'pro', 'price': 199}
# 400 trace-003 {'detail': 'Unsupported API version 2019-01'}
# 200 32
```

The first two calls show that header casing does not matter. The second one sends lower case and upper case names and still matches. The third call fails but the error response still carries trace-003 so support can find it in the logs. The last call sends no request id and the server generates a 32 character one.

---

## 12. Production Tips & Debugging

- If a Header parameter is always None check that its underscore name turns into exactly the hyphenated name the client sends.
- Headers with underscores in their names are often dropped by proxies such as Nginx before they reach your app.
- Use consistent header names for tracing across every service in a distributed system.
- Servers limit total header size often to around 8 KB to 16 KB so do not use headers for large data.

> **Common mistake**
> 
> Naming a parameter requestId or request_id and expecting it to match an incoming X-Request-ID header. FastAPI only replaces underscores with hyphens so the parameter must be called x_request_id.

---

## 13. Summary

Header parameters read incoming headers with automatic name conversion and response.headers sets outgoing ones covering both directions cleanly.

- Header values are converted and validated like Query values and repeated headers can be read as a list.
- Propagating tracing headers consistently is a common use case.
- The next topic covers Cookies including reading and setting them.

