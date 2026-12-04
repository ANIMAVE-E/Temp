# Custom Responses

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/custom-responses

Returning a model or dict gives you a standard JSON response automatically. Sometimes an endpoint needs more control than that a custom header a different status code or a body that is not JSON at all.

Returning a Response object or one of its subclasses directly from your function gives you that full control.

![An endpoint returning a Response subclass directly full control over headers status and body](../images/custom-responses/1786054199433-473666948.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed to set a custom X-Request-ID header on a specific endpoint response something a plain returned dict could not express. Returning a Response object directly with the header set explicitly gave them exactly that control while every other endpoint kept using the simple standard return pattern.

### 1.2 The business problem

> 💡 **The business problem**
> 
> The standard automatic JSON response covers most endpoints but some need custom headers non-JSON bodies or other response details a plain return value cannot express.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Returning a Response object directly gives full explicit control over the response for the cases where the automatic behavior is not enough.

---

## 2. Core Concepts

### 2.1 The default behavior

When you return a model or dict FastAPI builds the response for you. The status is the decorator status_code which is 200 by default. Without a response model the data goes through jsonable_encoder into a JSONResponse. Recent FastAPI versions take a faster path when a response model or return type is declared and let Pydantic write the JSON bytes directly. Either way you never touch the Response object yourself.

### 2.2 Returning a Response directly

Returning an actual Response instance bypasses that automatic step. You control the body status and headers yourself and FastAPI sends the object exactly as it is. That also means the decorator status_code is ignored. If you write @app.post("/items", status_code=201) and return Response(...) without status_code=201 the client gets 200.

### 2.3 Response subclasses for common cases

FastAPI provides subclasses like JSONResponse HTMLResponse and others each covering a common non-default need explored in the next few topics.

### 2.4 Setting headers via a Response parameter

For just adding a header without replacing the whole response FastAPI can inject a Response object as a parameter you modify in place keeping the normal return value.

| Approach | Use Case |
|---|---|
| Return a model or dict | Standard case automatic JSON response |
| Return a Response subclass | Custom body status or headers needed |
| Response as a parameter | Just adding a header keeping normal return |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a custom response**
> 
> - Decide if the standard JSON response covers this endpoint.
> - If not pick the Response subclass matching what you actually need.
> - Construct it with the right body status and headers.
> - Return it directly from the function bypassing automatic wrapping.

![Standard JSON being enough calling for a normal return needing headers or a different body calling for a Response subclass](../images/custom-responses/1786054203450-434464532.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Response is the base class with several ready-made subclasses covering the most common non-default needs.

![Response as the base class JSONResponse HTMLResponse and other subclasses built on top of it](../images/custom-responses/1786054201899-700426614.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint returning a CSV file body with a custom download header using a plain Response.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/report.csv")
def download_report():
    csv_text = "city,orders\nPune,120\nIndore,85\n"
    return Response(
        content=csv_text,
        media_type="text/csv",
        status_code=200,
        headers={"Content-Disposition": "attachment; filename=report.csv"},
    )

client = TestClient(app)
r = client.get("/report.csv")
print(r.status_code, r.headers["content-type"])
print(r.headers["content-disposition"])
print(r.text)
```

Output

```text
200 text/csv; charset=utf-8
attachment; filename=report.csv
city,orders
Pune,120
Indore,85
```

A plain Response is the right tool when the body is not JSON at all. Here the endpoint sends CSV text with a Content-Disposition header so a browser downloads it as report.csv. TestClient from fastapi.testclient calls the app in process without starting a server so you can see the response at once. The Testing module covers it fully.

### 5.2 A slightly bigger example

An endpoint using a Response parameter to add a caching header while still returning a normal model.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class RateOut(BaseModel):
    currency: str
    inr_value: float

@app.get("/rates/{currency}", response_model=RateOut)
def get_rate(currency: str, response: Response):
    response.headers["Cache-Control"] = "public, max-age=300"
    return {"currency": currency, "inr_value": 83.2, "source_secret": "internal"}

client = TestClient(app)
r = client.get("/rates/USD")
print(r.status_code, r.headers["cache-control"])
print(r.json())
```

Output

```text
200 public, max-age=300
{'currency': 'USD', 'inr_value': 83.2}
```

The Response parameter only adds a header. The function still returns a dict so response_model keeps working and source_secret is filtered out. This is the safer choice when the body itself is ordinary JSON.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team building a webhook receiver needed to return a specific plain text acknowledgment body not JSON to satisfy the sending service expectations. Returning a plain Response with content set to that exact text and media_type set to text/plain handled this cleanly alongside every other endpoint in the same service that kept using standard JSON.

---

## 6. Code Implementation

Two ways to add a custom header a direct Response return and a Response parameter approach.

```python
from fastapi import FastAPI, Response

app = FastAPI()

@app.post("/items")
def create_item():
    return Response(
        content='{"status": "created"}',
        media_type="application/json",
        status_code=201,
        headers={"X-Request-ID": "abc123"},
    )

@app.get("/cached-data")
def get_cached_data(response: Response):
    response.headers["Cache-Control"] = "max-age=3600"
    return {"data": "some value"}
```

---

## 7. Libraries & Ecosystem

- Starlette that FastAPI builds on providing the Response class and its subclasses.
- FastAPI wiring Response objects directly into the ASGI response cycle.
- The automatically generated docs that show less detail for a fully custom Response return than for a declared response_model.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives full control over body status and headers when the standard behavior is not enough.
- The Response parameter approach lets you tweak headers without giving up the normal simple return pattern.
- Covers non-JSON response needs cleanly without workarounds.

### 8.2 Limitations

- A directly returned Response bypasses response_model validation entirely losing that safety net.
- The generated docs describe a custom Response return less precisely than a declared response_model.
- Manually building headers and content is more verbose than the standard automatic return.

### 8.3 Alternatives to consider

If only a status code needs changing the simpler status_code parameter on the decorator avoids a full custom Response. The Status Codes module later in this course covers it in detail.

---

## 9. Best Practices

- Reach for a full custom Response only when the standard automatic behavior does not fit.
- Prefer the Response parameter approach when you only need to add or adjust headers.
- Document any endpoint returning a custom Response clearly since the generated docs describe it less precisely.

---

## 10. Real Company Usage

Webhook receivers commonly need custom non-JSON response bodies to satisfy the expectations of the sending service.

APIs setting caching or tracking headers frequently use the Response parameter approach.

Services returning binary or specially formatted content rely on custom Response subclasses to serve it correctly.

---

## 11. Hands-on Project

Here is a working example combining both a fully custom Response and a Response parameter.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.post("/items-wrong", status_code=201)
def create_item_wrong():
    return Response(content='{"status": "created"}', media_type="application/json")

@app.post("/items", status_code=201)
def create_item():
    return Response(
        content='{"status": "created"}',
        media_type="application/json",
        status_code=201,
        headers={"X-Request-ID": "abc123"},
    )

@app.get("/cached-data")
def get_cached_data(response: Response):
    response.headers["Cache-Control"] = "max-age=3600"
    return {"data": "some value"}

client = TestClient(app)
print(client.post("/items-wrong").status_code)
r = client.post("/items")
print(r.status_code, r.headers["x-request-id"], r.json())
r = client.get("/cached-data")
print(r.status_code, r.headers["cache-control"], r.json())
```

Output

```text
200
201 abc123 {'status': 'created'}
200 max-age=3600 {'data': 'some value'}
```

The first line proves the trap. items-wrong declares 201 on the decorator yet returns 200 because the Response it returns has its own default status. The fixed create_item sends 201 with the X-Request-ID header. cached-data keeps the normal JSON body and adds Cache-Control through the Response parameter.

---

## 12. Production Tips & Debugging

- If response_model validation seems to be silently skipped check whether the function is returning a raw Response directly.
- Use the Response parameter approach whenever possible it keeps most of the standard safer return behavior intact.
- Test custom Response endpoints directly since the generated docs will not fully describe their exact behavior.
- If a custom Response comes back with 200 instead of the code on the decorator pass status_code to the Response itself.

> **Common mistake**
> 
> Returning a raw Response directly to set one small header when the simpler Response parameter approach would have kept response_model validation intact.

---

## 13. Summary

Returning a Response object directly gives full control over body status and headers for cases the standard automatic behavior cannot cover.

- The Response parameter approach adds headers without losing the normal simpler return pattern.
- Reserve custom Response returns for real specific needs.
- The next several topics cover the specific built-in Response subclasses starting with JSONResponse.

