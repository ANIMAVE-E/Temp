# CORS Middleware

*AI Engineer › FastAPI › Middleware* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/cors-middleware

A frontend on one origin that calls an API on another origin is restricted by the browser. This rule is called the same origin policy. An origin is the scheme plus the host plus the port so http://localhost:5173 and http://localhost:8000 are different origins. CORSMiddleware is how a FastAPI app tells the browser which other origins may read its responses.

This is one of the most commonly needed middleware because a separate frontend and backend on different domains or ports is a standard setup. A React or Vite dev server on one port and Uvicorn on another already counts.

![A browser blocking a cross-origin call CORSMiddleware adding headers that explicitly allow it](../images/cors-middleware/1786057028933-43305195.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team running a React frontend on port 5173 and a FastAPI backend on port 8000 saw every fetch call fail. The browser console showed a CORS error and the frontend could not read any response. Adding CORSMiddleware with http://localhost:5173 in allow_origins fixed it. The browser started letting the frontend read those cross origin responses.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Browsers restrict cross origin requests by default to protect users. Without this rule any website you visit could call your bank's API with your cookies and read the answer. A real frontend and backend on different origins needs an explicit way to say "this origin is mine".

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> CORSMiddleware adds the Access-Control-Allow-* response headers that a browser checks before it lets a script read a cross origin response.

---

## 2. Core Concepts

### 2.1 The same-origin policy

The browser decides. For simple GET and POST requests it usually sends the request and then hides the response from the script unless the API returned a matching Access-Control-Allow-Origin header. For other requests (PUT or DELETE or a custom header like Authorization or a JSON body) it first sends an OPTIONS preflight request and only sends the real request if the preflight is approved. Tools like curl and Postman do not apply CORS at all.

### 2.2 allow_origins

allow_origins lists exactly which origins may read responses. Each entry is a full origin such as "https://app.example.com" with no trailing slash. A wildcard ["*"] allows any origin and only suits a public API with no cookies or logins. allow_origin_regex can match a pattern such as preview deployments.

### 2.3 allow_methods and allow_headers

allow_methods controls which HTTP methods a cross origin request may use. Its default is only GET. allow_headers controls which request headers are allowed beyond the basic safe ones. Add Authorization if the frontend sends a token. expose_headers lists response headers that the frontend script may read.

### 2.4 allow_credentials

allow_credentials=True lets the browser send cookies and the Authorization header on cross origin requests and lets the script read the response. The CORS standard forbids a literal * origin with credentials. Starlette's CORSMiddleware works around it. When allow_origins is ["*"] and credentials are on it copies the caller's Origin into the response. That means every website can make logged in requests to your API and read the results. The hands-on project shows this.

| Setting | Controls | Default |
|---|---|---|
| allow_origins | Which origins can read responses | None |
| allow_methods | Which HTTP methods are permitted | GET only |
| allow_headers | Which extra request headers are permitted | Only the basic safe headers |
| allow_credentials | Whether cookies and Authorization are allowed cross origin | False |
| max_age | How long the browser may cache a preflight answer | 600 seconds |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow configuring CORS**
> 
> - List the exact frontend origins that need to call this API in each environment.
> - Add CORSMiddleware with those origins.
> - Set the methods and headers the frontend really sends and turn on allow_credentials only if it uses cookies or Authorization.
> - The browser sends a preflight for non simple requests and then lets the frontend read the responses.

![A same-origin request being allowed by default a cross-origin request blocked unless CORS explicitly allows it](../images/cors-middleware/1786057031115-978662609.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

allow_origins allow_methods and allow_credentials are the three most commonly configured CORSMiddleware settings.

![CORSMiddleware configured with allow_origins allow_methods and allow_credentials](../images/cors-middleware/1786057032769-771500612.png)

---

## 5. Examples

### 5.1 A simple example

Allowing a single Vite dev server origin during local development. The test client sends an Origin header the way a browser would.

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.testclient import TestClient

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173"],
)

@app.get("/items")
def list_items():
    return {"items": []}

client = TestClient(app)
for origin in ["http://localhost:5173", "http://localhost:3000"]:
    r = client.get("/items", headers={"Origin": origin})
    print(origin, r.status_code, r.headers.get("access-control-allow-origin"))
```

Output:

```text
http://localhost:5173 200 http://localhost:5173
http://localhost:3000 200 None
```

Notice that the unlisted origin still got a 200. The endpoint ran. CORS only decides whether the browser lets the page read the answer which is why CORS is not a replacement for authentication.

### 5.2 A slightly bigger example

A credentialed setup with a specific origin. The browser's preflight for a PUT with an Authorization header is approved while a DELETE that is not in allow_methods is refused.

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.testclient import TestClient

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://app.example.com"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT"],
    allow_headers=["Authorization", "Content-Type"],
)

@app.put("/items/{item_id}")
def update_item(item_id: int):
    return {"updated": item_id}

client = TestClient(app)
preflight = client.options(
    "/items/1",
    headers={
        "Origin": "https://app.example.com",
        "Access-Control-Request-Method": "PUT",
        "Access-Control-Request-Headers": "authorization, content-type",
    },
)
print(preflight.status_code, preflight.text)
for name in ["access-control-allow-origin", "access-control-allow-credentials", "access-control-allow-methods"]:
    print(name, "=", preflight.headers.get(name))

blocked = client.options(
    "/items/1",
    headers={"Origin": "https://app.example.com", "Access-Control-Request-Method": "DELETE"},
)
print(blocked.status_code, blocked.text)
```

Output:

```text
200 OK
access-control-allow-origin = https://app.example.com
access-control-allow-credentials = true
access-control-allow-methods = GET, POST, PUT
400 Disallowed CORS method
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A SaaS company listed only its exact production frontend domain in allow_origins and avoided a wildcard. Its API used cookie based login so allow_credentials had to be on. With a wildcard Starlette would have echoed any origin back and any website could have read its users' data with their cookies. Preview deployments were covered with a tight allow_origin_regex instead.

---

## 6. Code Implementation

CORS configured for one frontend origin with credentials. The headers are listed explicitly instead of a wildcard.

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://app.example.com"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "DELETE"],
    allow_headers=["Authorization", "Content-Type"],
)

@app.get("/items")
def list_items():
    return {"items": []}
```

---

## 7. Libraries & Ecosystem

- Starlette which provides the CORSMiddleware class that FastAPI re-exports as fastapi.middleware.cors.
- Browsers which enforce the same origin policy and read these headers to decide access.
- Frontend dev servers such as Vite (port 5173) and Next.js (port 3000) which run on a different port from the API and trigger CORS during local development. Their dev proxy feature is another way around it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a standard separate frontend and backend architecture work in the browser.
- Explicit configuration keeps control over exactly which origins are permitted.
- A single middleware covers CORS handling for the entire application.

### 8.2 Limitations

- With Starlette a wildcard origin combined with allow_credentials=True does not fail. It reflects any origin and exposes logged in data to every website.
- CORS does not stop requests. The server still runs simple requests from any origin so you still need authentication and CSRF protection.
- CORS errors can be confusing because the browser hides the real response and only shows a console message.

### 8.3 Alternatives to consider

For a public API meant to be called from anywhere a wildcard origin without credentials is a reasonable choice. Another option is to serve the frontend and API from the same origin (for example /api behind one reverse proxy) so CORS is not needed at all.

---

## 9. Best Practices

- List exact origins in production and keep separate lists for development and production.
- Never combine allow_origins=["*"] with allow_credentials=True.
- Keep allowed methods and headers to what the frontend really sends.

---

## 10. Real Company Usage

FastAPI's own CORS documentation shows an explicit list of origins such as http://localhost:8080 and warns that allow_credentials does not work with wildcard settings in the CORS standard.

Public read only APIs often answer with Access-Control-Allow-Origin: * and no credentials so any website can fetch their data. GitHub's REST API is a well known example.

PortSwigger's Web Security Academy lists reflecting any Origin with credentials allowed as a classic CORS vulnerability and security reviews check for it.

---

## 11. Hands-on Project

Here is the same API built twice: once with an explicit origin list and once with a wildcard. Both turn on allow_credentials. The test sends requests from the real frontend and from a stranger site with a cookie attached.

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.testclient import TestClient

def make_app(origins: list[str]) -> FastAPI:
    app = FastAPI()
    app.add_middleware(
        CORSMiddleware,
        allow_origins=origins,
        allow_credentials=True,
        allow_methods=["GET", "POST"],
        allow_headers=["Content-Type"],
    )

    @app.get("/me")
    def me():
        return {"user": "asha", "balance": 5000}

    return app

for label, origins in [("explicit list", ["https://app.example.com"]), ("wildcard", ["*"])]:
    client = TestClient(make_app(origins))
    print(label)
    for origin in ["https://app.example.com", "https://evil.example"]:
        r = client.get("/me", headers={"Origin": origin, "Cookie": "session_id=abc"})
        allow = r.headers.get("access-control-allow-origin")
        creds = r.headers.get("access-control-allow-credentials")
        print("  ", origin, "->", allow, creds)
```

Expected output:

```text
explicit list
   https://app.example.com -> https://app.example.com true
   https://evil.example -> None true
wildcard
   https://app.example.com -> https://app.example.com true
   https://evil.example -> https://evil.example true
```

With the explicit list the stranger site gets no Access-Control-Allow-Origin so the browser hides the response. With the wildcard the stranger site's origin is echoed back with credentials allowed so a browser would let that site read Asha's balance. After this run the code from a real page: serve a small HTML file on another port and call the API with fetch(url, {credentials: "include"}) to watch the browser apply the same rules.

---

## 12. Production Tips & Debugging

- If a frontend request fails with a CORS error read the browser console. It names the origin and the missing header.
- Check for a trailing slash or a wrong port in allow_origins. "http://localhost:5173/" does not match "http://localhost:5173".
- If a request fails with a 500 the CORS headers may be missing from the error response so the browser reports CORS. Check the server logs for the real error first.

> **Common mistake**
> 
> Using allow_origins=["*"] in production together with allow_credentials=True. Starlette then echoes any origin back so any website a logged in user visits can read your API's responses.

---

## 13. Summary

CORSMiddleware adds the response headers a browser checks to decide whether a page may read a cross origin response.

- Explicit origin lists are safer than a wildcard and are required when credentials are involved.
- CORS is enforced by browsers only so it never replaces authentication.
- The next topic covers GZip Middleware for compressing responses automatically.

