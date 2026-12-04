# HTTPS Redirect

*AI Engineer › FastAPI › Middleware* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/https-redirect

HTTPSRedirectMiddleware sends every plain HTTP request to the same URL over HTTPS. It is a simple baseline security measure for an app that is reachable on both.

This matters because plain HTTP traffic can be read and changed by anyone positioned between the client and the server such as someone on the same public Wi-Fi. HTTPS encrypts it in transit.

![A plain HTTP request redirected automatically to HTTPS by HTTPSRedirectMiddleware](../images/https-redirect/1786057132658-319370014.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A security review found that a public API accepted plain HTTP requests alongside HTTPS. Any client that used http:// by mistake sent its Authorization header in clear text. The team added HTTPSRedirectMiddleware so browsers and other clients were sent to HTTPS straight away and added an HSTS header so browsers would never use http:// for that domain again. For API clients they also published only https:// URLs because a redirect cannot undo a request that has already travelled in clear text.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Plain HTTP traffic exposes request content including tokens cookies and body data to anyone able to watch the network in between.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> HTTPSRedirectMiddleware makes sure every follow up request ends up on an encrypted HTTPS connection. Together with HSTS it closes a common security gap.

---

## 2. Core Concepts

### 2.1 How the redirect works

An incoming http:// request gets a 307 Temporary Redirect response whose Location header is the same URL with the scheme changed to https:// (and ws:// becomes wss://). 307 tells the client to repeat the same method and body so a POST stays a POST.

### 2.2 Why HTTPS matters

HTTPS encrypts traffic in transit so even if it is intercepted the content cannot be read or changed. The redirect only protects requests after the first one. Whatever the client put in that first http:// request has already been sent in clear text.

### 2.3 Reverse proxy considerations

Many deployments terminate HTTPS at a reverse proxy or load balancer such as Nginx or an AWS Application Load Balancer. The proxy then talks plain HTTP to Uvicorn. Unless Uvicorn trusts the proxy's X-Forwarded-Proto header the app thinks every request is http:// and HTTPSRedirectMiddleware redirects forever. Run Uvicorn with --forwarded-allow-ips set to the proxy's address (proxy headers are read by default) or let the proxy do the redirect.

### 2.4 Combining with HSTS

HTTPSRedirectMiddleware handles the redirect while a separate Strict-Transport-Security (HSTS) response header tells browsers to use HTTPS on their own for future visits. Browsers only accept HSTS over HTTPS. The browser HSTS preload list goes one step further and protects even the very first visit.

| Layer | Where HTTPS Enforcement Commonly Lives |
|---|---|
| Reverse proxy or load balancer | Often terminates HTTPS and redirects port 80 already |
| Application middleware | The main enforcement when the app is exposed directly or a backup behind a proxy |
| Browser HSTS | Stops the browser from trying http:// at all after the first HTTPS visit |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow enforcing HTTPS**
> 
> - Check whether a reverse proxy already terminates HTTPS and redirects plain HTTP.
> - If not add HTTPSRedirectMiddleware. If yes and you still want it make sure Uvicorn trusts the proxy's forwarded headers.
> - A plain HTTP request receives a 307 redirect to the same URL over HTTPS.
> - Send an HSTS header on HTTPS responses so the browser skips http:// from then on.

![HTTP leaving traffic readable in transit HTTPS encrypting traffic in transit](../images/https-redirect/1786057134669-998088397.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

When a reverse proxy already handles HTTPS termination the application middleware may be redundant and must be set up with forwarded headers to avoid a loop.

![A reverse proxy already handling HTTPS application middleware potentially being redundant in that case](../images/https-redirect/1786057136373-900333557.png)

---

## 5. Examples

### 5.1 A simple example

Adding HTTPSRedirectMiddleware to a standalone application with no reverse proxy in front. follow_redirects=False lets you see the redirect itself.

```python
from fastapi import FastAPI
from fastapi.middleware.httpsredirect import HTTPSRedirectMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(HTTPSRedirectMiddleware)

@app.get("/items")
def list_items():
    return {"items": []}

plain = TestClient(app, base_url="http://testserver", follow_redirects=False)
r = plain.get("/items?page=2")
print(r.status_code, r.headers["location"])

secure = TestClient(app, base_url="https://testserver")
print(secure.get("/items").status_code)
```

Output:

```text
307 https://testserver/items?page=2
200
```

The query string is kept and default ports 80 and 443 are dropped from the new URL.

### 5.2 A slightly bigger example

An app behind a proxy that terminates HTTPS and forwards X-Forwarded-Proto: https. Without trusting that header the app redirects even though the user already used HTTPS. Wrapping it in Uvicorn's ProxyHeadersMiddleware (what --forwarded-allow-ips enables) fixes the loop.

```python
from fastapi import FastAPI
from fastapi.middleware.httpsredirect import HTTPSRedirectMiddleware
from fastapi.testclient import TestClient
from uvicorn.middleware.proxy_headers import ProxyHeadersMiddleware

app = FastAPI()
app.add_middleware(HTTPSRedirectMiddleware)

@app.get("/items")
def list_items():
    return {"items": []}

from_proxy = {"X-Forwarded-Proto": "https"}

without_proxy_headers = TestClient(app, follow_redirects=False)
print("app alone:", without_proxy_headers.get("/items", headers=from_proxy).status_code)

trusted = ProxyHeadersMiddleware(app, trusted_hosts="*")
with_proxy_headers = TestClient(trusted, follow_redirects=False)
print("with proxy headers:", with_proxy_headers.get("/items", headers=from_proxy).status_code)
```

Output:

```text
app alone: 307
with proxy headers: 200
```

trusted_hosts="*" is only for this test. In production list the proxy's IP address.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A startup ran its FastAPI app directly on a server with no reverse proxy in its early days and used HTTPSRedirectMiddleware as its only HTTPS enforcement. When it moved behind a load balancer every request started looping between http and https. The fix was to start Uvicorn with --forwarded-allow-ips set to the load balancer's address. After that the middleware stayed in place as a backup behind the load balancer's own redirect.

---

## 6. Code Implementation

An application that redirects every plain HTTP request to HTTPS. FastAPI re-exports the Starlette class so either import works.

```python
from fastapi import FastAPI
from fastapi.middleware.httpsredirect import HTTPSRedirectMiddleware

app = FastAPI()

app.add_middleware(HTTPSRedirectMiddleware)

@app.get("/items")
def list_items():
    return {"items": []}

# GET http://example.com/items
# -> 307 Temporary Redirect with Location: https://example.com/items
```

---

## 7. Libraries & Ecosystem

- Starlette which provides HTTPSRedirectMiddleware. FastAPI re-exports it as fastapi.middleware.httpsredirect.
- Uvicorn's proxy headers support (--proxy-headers and --forwarded-allow-ips) which lets the app see the original https scheme behind a proxy.
- Reverse proxies like Nginx and load balancers like AWS ALB which commonly terminate HTTPS and redirect port 80 themselves.
- The Strict-Transport-Security header and the HSTS preload list which enforce HTTPS inside the browser.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Sends every follow up request to HTTPS with one line of setup.
- Uses 307 so the method and body are kept for POST and PUT requests.
- Works as a backup even when a proxy also enforces HTTPS.

### 8.2 Limitations

- It cannot protect the first request. Data sent over http:// has already left the client in clear text.
- Behind a proxy that terminates HTTPS it causes a redirect loop unless forwarded headers are trusted.
- It does not tell browsers to skip HTTP on future visits. That needs HSTS.
- Some API clients do not follow redirects and simply fail. For APIs it is often better to not listen on plain HTTP at all.

### 8.3 Alternatives to consider

If a reverse proxy or load balancer already redirects plain HTTP to HTTPS relying on that layer alone keeps the setup simpler. For pure APIs another option is to close port 80 entirely so no client can ever send a request in clear text.

---

## 9. Best Practices

- Check the real deployment architecture before deciding where HTTPS enforcement lives.
- Send an HSTS header on HTTPS responses for browser level protection.
- Behind a proxy set --forwarded-allow-ips so the app sees the original scheme.
- Publish only https:// URLs in docs and SDKs so API clients never start on http://.

---

## 10. Real Company Usage

Most production deployments enforce HTTPS at the reverse proxy or load balancer. AWS Application Load Balancers have a built in HTTP to HTTPS redirect rule and Nginx does it with a return 301 https:// line.

Smaller deployments that expose Uvicorn directly rely on HTTPSRedirectMiddleware or on a platform setting that forces HTTPS.

Sites that want protection on the very first visit submit their domain to the HSTS preload list at hstspreload.org which Chrome Firefox Safari and Edge all use.

---

## 11. Hands-on Project

Here is an app that redirects HTTP to HTTPS and adds an HSTS header to every HTTPS response. The test checks that a POST over http:// gets a 307 and that the same POST over https:// succeeds.

```python
from fastapi import FastAPI, Request
from fastapi.middleware.httpsredirect import HTTPSRedirectMiddleware
from fastapi.testclient import TestClient

app = FastAPI()

@app.middleware("http")
async def add_hsts(request: Request, call_next):
    response = await call_next(request)
    response.headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains"
    return response

app.add_middleware(HTTPSRedirectMiddleware)

@app.post("/orders")
def create_order():
    return {"status": "created"}

plain = TestClient(app, base_url="http://shop.example.com", follow_redirects=False)
r = plain.post("/orders", json={"item": "book"})
print("http:", r.status_code, r.headers["location"])
print("HSTS on redirect:", "strict-transport-security" in r.headers)

secure = TestClient(app, base_url="https://shop.example.com")
r = secure.post("/orders", json={"item": "book"})
print("https:", r.status_code, r.json())
print("HSTS:", r.headers["strict-transport-security"])
```

HTTPSRedirectMiddleware is added last so it is the outer layer and answers http:// requests before the HSTS middleware runs. That is fine because browsers ignore HSTS sent over plain HTTP anyway. Expected output:

```text
http: 307 https://shop.example.com/orders
HSTS on redirect: False
https: 200 {'status': 'created'}
HSTS: max-age=31536000; includeSubDomains
```

---

## 12. Production Tips & Debugging

- If you see a redirect loop check whether a proxy terminates HTTPS and whether Uvicorn trusts its X-Forwarded-Proto header.
- Use curl -I http://your-domain/path to see the 307 and the Location header directly.
- Start HSTS with a short max-age while testing. A long max-age is hard to undo if some subdomain still needs HTTP.

> **Common mistake**
> 
> Adding HTTPSRedirectMiddleware to an app behind a reverse proxy that terminates HTTPS and forwards plain HTTP internally without setting --forwarded-allow-ips. The app never sees https and redirects every request in a loop.

---

## 13. Summary

HTTPSRedirectMiddleware sends every plain HTTP request to HTTPS with a 307 and closes a common security gap for follow up requests.

- Check whether a reverse proxy already does this and trust its forwarded headers if the app sits behind one.
- Pair it with HSTS because a redirect cannot protect the first request.
- The next topic covers Trusted Host which restricts which Host headers an application accepts.

