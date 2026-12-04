# Response Headers

*AI Engineer › FastAPI › Headers & Cookies* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/response-headers

This topic focuses purely on setting outgoing response headers well covering the several genuine ways to do it and when each fits.

Cache control and rate limit information and custom tracking headers are common real reasons to set something on the way out. Each approach has one trap worth knowing and this topic shows both.

![A header set on the Response parameter appearing in the outgoing reply](../images/response-headers/1786056729733-444818914.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a rate-limited API needed to tell clients how many requests they had remaining on every response and not just when the limit was hit. Setting X-RateLimit-Remaining through the Response parameter on every successful call let clients slow down on their own. Their first version lost the header on the 429 reply because they raised HTTPException without passing headers to it. Adding Retry-After and X-RateLimit-Remaining to the exception fixed that.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Clients benefit from extra information such as remaining rate limit or caching rules that travels next to a normal response body. Only response headers can carry it without changing the shape of the JSON every client already parses.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Response headers carry useful metadata alongside a normal response body and there are several ways to set them. Picking the wrong one can make a header silently disappear.

---

## 2. Core Concepts

### 2.1 Response parameter

Declaring a parameter of type Response and setting response.headers in place keeps the normal return value and response_model validation intact. FastAPI copies those headers onto the final response. This works only when you return normal data. If you return a Response object such as JSONResponse yourself or raise an HTTPException the headers set on the parameter are dropped.

### 2.2 JSONResponse headers argument

When returning JSONResponse directly pass headers as an argument. The same applies to errors where HTTPException accepts a headers argument such as Retry-After on a 429 reply.

### 2.3 Middleware for every response

For a header needed on every response middleware covered in the next module applies it globally without touching every endpoint.

### 2.4 Choosing the right approach

One-off headers on a normal return fit the Response parameter. Fully custom responses and errors take a headers argument. Universal headers fit middleware.

| Scope | Approach |
|---|---|
| One endpoint normal return | Response parameter |
| One endpoint fully custom response | JSONResponse headers argument |
| An error reply | HTTPException headers argument |
| Every response app-wide | Middleware |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing how to set a header**
> 
> - Decide if this header applies to one endpoint or every response.
> - For one endpoint with a normal return use the Response parameter.
> - For one endpoint returning a custom response pass headers to that response.
> - For an error pass headers to HTTPException.
> - For every response app-wide use middleware instead.

![Three ways to set outgoing headers the Response parameter JSONResponse headers or middleware for every response](../images/response-headers/1786056732033-117053221.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Cache-Control and rate limit headers are two common real examples of useful response metadata.

![Cache-Control and X-RateLimit-Remaining both common examples of useful response headers](../images/response-headers/1786056733649-345917607.png)

---

## 5. Examples

### 5.1 A simple example

Setting Cache-Control through the Response parameter alongside a normal return value. The second endpoint shows the trap. A header set on the parameter vanishes when the function returns its own JSONResponse.

```python
from fastapi import FastAPI, Response
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

app = FastAPI()


@app.get("/pricing")
def get_pricing(response: Response):
    response.headers["Cache-Control"] = "public, max-age=3600"
    return {"price": 499}


@app.get("/lost")
def lost(response: Response):
    response.headers["X-Debug"] = "set on the parameter"
    return JSONResponse(content={"ok": True})


client = TestClient(app)
print(client.get("/pricing").headers["cache-control"])
print(client.get("/lost").headers.get("x-debug"))

# Output:
# public, max-age=3600
# None
```

### 5.2 A slightly bigger example

A rate-limited search endpoint that reports the remaining quota and sends Retry-After on the 429 error. A second endpoint returns JSONResponse directly with status 202 and a Location header pointing at the queued report.

```python
from fastapi import FastAPI, HTTPException, Response
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

app = FastAPI()
quota = {"remaining": 2}


@app.get("/search")
def search(q: str, response: Response):
    if quota["remaining"] == 0:
        raise HTTPException(
            status_code=429,
            detail="Rate limit reached",
            headers={"Retry-After": "60", "X-RateLimit-Remaining": "0"},
        )
    quota["remaining"] -= 1
    response.headers["X-RateLimit-Remaining"] = str(quota["remaining"])
    return {"q": q, "results": []}


@app.post("/reports")
def create_report():
    return JSONResponse(
        content={"status": "queued"},
        status_code=202,
        headers={"Location": "/reports/17"},
    )


client = TestClient(app)
for _ in range(3):
    r = client.get("/search", params={"q": "laptop"})
    print(r.status_code, r.headers.get("x-ratelimit-remaining"), r.headers.get("retry-after"))
r = client.post("/reports")
print(r.status_code, r.headers["location"])

# Output:
# 200 1 None
# 200 0 None
# 429 0 60
# 202 /reports/17
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Public APIs commonly mark responses that are the same for every user such as a price list with Cache-Control public and a max-age so CDNs and browsers can reuse them. Responses that change every second or that contain private user data are marked no-store so no shared cache keeps a copy. GitHub for example documents X-RateLimit-Remaining and X-RateLimit-Reset headers on its REST API responses so clients can pace themselves.

---

## 6. Code Implementation

Two endpoints setting different Cache-Control values through the Response parameter.

```python
from fastapi import FastAPI, Response

app = FastAPI()

@app.get("/pricing")
def get_pricing(response: Response):
    response.headers["Cache-Control"] = "public, max-age=3600"
    return {"price": 499}

@app.get("/live-status")
def get_live_status(response: Response):
    response.headers["Cache-Control"] = "no-store"
    return {"status": "operational"}
```

---

## 7. Libraries & Ecosystem

- Starlette Response providing the headers mapping used across all these approaches.
- FastAPI HTTPException with its headers argument for error replies.
- FastAPI middleware covered in the next module for setting headers on every response uniformly.
- CORSMiddleware with expose_headers which lets browser JavaScript on another origin read custom headers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Several approaches let you match the right tool to whether a header applies to one endpoint or every response.
- Correct Cache-Control headers reduce backend load by letting browsers and CDNs reuse responses.
- Rate limit headers give clients early warning so they can slow down before being blocked.

### 8.2 Limitations

- Repeating the same header logic on every endpoint instead of using middleware adds unnecessary duplication.
- A wrong Cache-Control value such as public on a response with private user data can let a shared cache serve one user's data to another.
- Headers set on the Response parameter are lost when you return your own Response or raise HTTPException.

### 8.3 Alternatives to consider

For header logic shared by many endpoints consolidating it into middleware avoids scattering the same setting across dozens of functions. There is also an IETF standard in progress for RateLimit headers without the X prefix but the X-RateLimit names remain the most widely used today.

---

## 9. Best Practices

- Use middleware for headers needed on every response not repeated per-endpoint code.
- Set Cache-Control deliberately and use private or no-store for anything specific to one user.
- When you raise HTTPException pass the headers the client still needs such as Retry-After.
- If a browser app on another origin must read a custom header list it in expose_headers of CORSMiddleware.

---

## 10. Real Company Usage

Public APIs commonly set Cache-Control deliberately per endpoint distinguishing cacheable from dynamic data.

Rate-limited APIs such as the GitHub REST API expose remaining quota information through response headers.

Security-conscious platforms set headers like X-Content-Type-Options through middleware applied consistently everywhere.

---

## 11. Hands-on Project

Here is a working example showing two different Cache-Control strategies for a cacheable and a dynamic endpoint.

```python
from fastapi import FastAPI, Response

app = FastAPI()

@app.get("/pricing")
def get_pricing(response: Response):
    response.headers["Cache-Control"] = "public, max-age=3600"
    return {"price": 499}

@app.get("/live-status")
def get_live_status(response: Response):
    response.headers["Cache-Control"] = "no-store"
    return {"status": "operational"}

# Run with: uvicorn main:app --reload
# curl -i http://127.0.0.1:8000/pricing
# curl -i http://127.0.0.1:8000/live-status
```

Run the app and call both endpoints with curl -i which prints the headers. Confirm pricing allows caching for an hour while live-status disables caching entirely. Then change get_pricing to return JSONResponse(content={"price": 499}) and call it again. The Cache-Control header is gone which is the trap from example 5.1.

---

## 12. Production Tips & Debugging

- If stale data appears to be served check the Cache-Control value on that specific endpoint first.
- If a header disappears check whether the function returns its own Response or raises HTTPException.
- If frontend JavaScript reads null for a custom header that curl shows add it to expose_headers in CORSMiddleware.
- Test response headers with curl -i or r.headers in the TestClient and not just by inspecting the parsed body.

> **Common mistake**
> 
> Setting a header on the Response parameter and then returning JSONResponse or raising HTTPException from the same function. The header silently disappears because FastAPI only merges the parameter headers into responses it builds itself.

---

## 13. Summary

Setting outgoing response headers has several approaches. The Response parameter fits normal returns. A headers argument fits custom responses and errors. Middleware fits app-wide headers.

- Cache-Control and rate limit headers are common useful examples.
- Middleware fits headers needed on every single response.
- The next topic covers Read Cookies focused on reading incoming cookie values well.

