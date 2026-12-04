# OPTIONS

*AI Engineer › FastAPI › API Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/options

This module has covered GET POST PUT PATCH DELETE and HEAD. This final topic covers OPTIONS an HTTP method used to ask a server what a URL supports. It is closely tied to how browsers handle cross origin requests.

You will rarely write an OPTIONS handler yourself. Still you need to understand what it does and why your browser sends it on its own in some situations because that is behind one of the most common confusions in web API work.

![A client sending an OPTIONS request learning which methods GET POST and more are actually allowed](../images/options/1786050193615-907551523.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A frontend team built a web app on one domain that had to call an API on a different domain. For their JSON POST requests the browser first sent an OPTIONS request on its own to ask whether the server allowed requests from that origin. The backend team had not configured CORS so every real request was blocked in the browser with a CORS error in the console. Testing the same endpoint with curl worked fine because curl does not perform this browser specific check.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A browser needs a safe way to check before sending a cross origin request that could change data whether the target server allows that kind of request at all.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> OPTIONS lets a client discover what a URL supports. Browsers rely on it as a preflight check before certain cross origin requests.

---

## 2. Core Concepts

### 2.1 What OPTIONS is for

OPTIONS asks the server which communication options a URL supports such as which HTTP methods it accepts without performing any of those operations.

### 2.2 The Allow header

A server can answer an OPTIONS request with an Allow header listing the methods that URL supports like GET POST and DELETE. FastAPI does not send this for you. If you want it you write a small handler with the app dot options decorator.

### 2.3 CORS preflight requests

A preflight is an OPTIONS request the browser sends before a cross origin request that is not a simple request. Common triggers are methods like PUT PATCH and DELETE a JSON Content-Type header or a custom header such as Authorization. The preflight carries an Origin header and an Access-Control-Request-Method header. A plain GET or a basic form POST is a simple request and goes out without a preflight.

### 2.4 OPTIONS handling in FastAPI

FastAPI does not answer OPTIONS for your routes by default. A route defined only with app dot get returns 405 Method Not Allowed for OPTIONS. Preflight requests are handled by CORSMiddleware which is covered in a later module. It intercepts any OPTIONS request that has an Origin and an Access-Control-Request-Method header and replies with the Access-Control-Allow headers from your configuration.

### 2.5 Safe and idempotent

The HTTP standard RFC 9110 lists OPTIONS as a safe method next to GET and HEAD. It never changes data and like every safe method it is also idempotent.

| Concept | What It Means |
|---|---|
| OPTIONS | Ask which methods and options a URL supports |
| Allow header | Lists the supported methods when the server chooses to send it |
| CORS preflight | An OPTIONS request a browser sends on its own before a non simple cross origin request |
| CORSMiddleware | The FastAPI middleware that answers preflight requests |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a CORS preflight in action**
> 
> - A page on one origin wants to send a non simple request such as a JSON POST to a different origin.
> - The browser first sends an OPTIONS request with Origin and Access-Control-Request-Method headers.
> - CORSMiddleware checks the origin method and headers against its configuration. It replies 200 with Access-Control-Allow headers or 400 if the origin is not allowed.
> - If the answer allows it the browser sends the real request. Otherwise the browser blocks it and logs a CORS error.

![A browser sending a cross origin request an OPTIONS preflight sent first the server confirming it is genuinely allowed then the real request proceeding](../images/options/1786050195795-793661535.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A server may answer OPTIONS with an Allow header listing every method a URL supports. In FastAPI that only happens when you write the handler yourself.

![An OPTIONS response including an Allow header listing every method that route genuinely supports](../images/options/1786050197555-740216686.png)

For cross origin browser traffic CORSMiddleware answers preflight OPTIONS requests before they reach your routes so you do not write preflight handlers by hand.

![Routes already defined with FastAPI automatically handling OPTIONS especially for CORS scenarios](../images/options/1786050199069-788388818.png)

---

## 5. Examples

### 5.1 A simple example

A hand written OPTIONS handler for slash items that returns an Allow header listing GET POST and OPTIONS.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/items")
def list_items():
    return [{"id": 1, "name": "Notebook"}]

@app.post("/items", status_code=201)
def create_item():
    return {"id": 2}

@app.options("/items")
def items_options():
    return Response(status_code=204, headers={"Allow": "GET, POST, OPTIONS"})

client = TestClient(app)
r = client.options("/items")
print(r.status_code, r.headers["allow"])

# 204 GET, POST, OPTIONS
```

### 5.2 A slightly bigger example

A frontend on one domain calling an API on a different domain. TestClient can fake the preflight the browser would send. An allowed origin gets the CORS headers. An unknown origin gets 400. A plain OPTIONS request without the preflight headers passes through to the routes and gets 405.

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.testclient import TestClient

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://myfrontend.com"],
    allow_methods=["GET", "POST", "DELETE"],
    allow_headers=["Content-Type"],
)

@app.get("/items")
def list_items():
    return [{"id": 1, "name": "Notebook"}]

client = TestClient(app)
preflight = {"Access-Control-Request-Method": "DELETE"}
r = client.options("/items", headers={"Origin": "https://myfrontend.com", **preflight})
print(r.status_code, r.headers["access-control-allow-origin"], r.headers["access-control-allow-methods"])
r = client.options("/items", headers={"Origin": "https://evil.example", **preflight})
print(r.status_code, r.text)
r = client.options("/items")
print(r.status_code, r.json())

# 200 https://myfrontend.com GET, POST, DELETE
# 400 Disallowed CORS origin
# 405 {'detail': 'Method Not Allowed'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company running its frontend and backend on separate domains such as app dot example dot com and api dot example dot com configures CORSMiddleware with the exact frontend origin. Browser preflight requests then succeed and the frontend can call the API without every request being blocked.

---

## 6. Code Implementation

Configuring CORS in FastAPI. This is what makes OPTIONS preflight requests succeed for cross origin calls.

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://myfrontend.com"],
    allow_methods=["GET", "POST", "DELETE"],
    allow_headers=["Content-Type"],
)

@app.get("/items")
def list_items():
    return [{"id": 1, "name": "Notebook"}]
```

---

## 7. Libraries & Ecosystem

- CORSMiddleware FastAPI's built in middleware which comes from Starlette and answers preflight OPTIONS requests.
- The app dot options decorator for the rare case where you want to answer plain OPTIONS requests yourself.
- Browser developer tools whose Network tab shows the preflight OPTIONS request and its response headers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- OPTIONS lets a client discover what a URL supports without guessing.
- Preflight checks let browsers make cross origin requests safely when the server agrees.
- CORSMiddleware handles preflight with a few lines of configuration.

### 8.2 Limitations

- CORS must be configured correctly or cross origin requests are blocked in the browser.
- Preflight requests are invisible when testing with curl or Postman since those tools do not perform the browser check.
- Each preflight adds an extra round trip. Browsers cache the answer for the time in Access-Control-Max-Age which CORSMiddleware sets to 600 seconds by default.

### 8.3 Alternatives to consider

If your frontend and backend share the same origin CORS and preflight do not apply at all. Serving both under one domain with a reverse proxy that routes slash api to the backend is a common way to get there.

---

## 9. Best Practices

- Configure CORSMiddleware explicitly whenever your frontend and backend run on different origins.
- Use your browser developer tools to inspect the preflight OPTIONS request when debugging a cross origin issue.
- Avoid allow_origins with a wildcard in production. List the exact origins you trust. Browsers also reject a wildcard origin for requests that send cookies.

---

## 10. Real Company Usage

Companies running a separate frontend and backend which is a very common modern setup configure CORS carefully so preflight requests succeed.

API gateways can answer OPTIONS before traffic reaches the application. Amazon API Gateway for example has an Enable CORS option that sets up the OPTIONS response for a resource.

Frontend teams commonly use the Network tab in browser developer tools to debug a failing preflight request.

---

## 11. Hands-on Project

Here is a small API with CORS configured and a POST route so you can watch a real preflight happen.

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)

class Item(BaseModel):
    name: str

@app.get("/items")
def list_items():
    return [{"id": 1, "name": "Notebook"}]

@app.post("/items", status_code=201)
def create_item(item: Item):
    return {"id": 2, "name": item.name}
```

Run this API on port 8000. Serve any page on port 3000 for example with python -m http.server 3000 and open its browser console. A plain fetch of slash items is a simple GET so no preflight is sent. Now send a POST with method POST a Content-Type header of application/json and a JSON body. In the Network tab you will see an OPTIONS request fire first and then the real POST. Change allow_origins to another port and the POST is blocked with a CORS error.

---

## 12. Production Tips & Debugging

- If a cross origin request fails only in a browser but works with curl suspect CORS configuration first.
- Check the preflight OPTIONS response in the Network tab. A 400 from CORSMiddleware usually means the origin method or header is not in your allowed lists.
- A 405 on OPTIONS usually means the request had no preflight headers or CORSMiddleware is not installed.

> **Common mistake**
> 
> Testing an API only with curl during development which never triggers a CORS preflight and only discovering the missing CORS configuration when the real frontend in a browser tries to call it.

---

## 13. Summary

OPTIONS lets a client ask which methods and options a URL supports. Browsers rely on it as a CORS preflight check before non simple cross origin requests.

- FastAPI does not answer OPTIONS by default. CORSMiddleware handles preflight requests and app dot options covers anything else.
- Misconfigured CORS is a common and confusing source of debugging time.
- This closes the API Basics module. The next module covers path parameters in depth.

