# RedirectResponse

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/redirectresponse

Sometimes an endpoint should not send data back at all. It should send the client somewhere else. RedirectResponse does exactly that. It returns a 3xx status code with a Location header that holds the new URL.

You will see it after a form submit such as a successful login and when an old URL has moved to a new one. In the last topic PlainTextResponse sent plain text back. Here the response body is almost empty and the headers do the real work.

![A request to an old URL RedirectResponse sending the browser to follow to a new URL](../images/redirectresponse/1786054401684-846023022.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team renamed an old endpoint path but knew several external integrations still pointed at the old one. Rather than breaking those integrations immediately they kept the old path alive as a RedirectResponse pointing to the new path giving external teams time to update their own code at their own pace with no sudden breakage.

### 1.2 The business problem

> 💡 **The business problem**
> 
> URLs change over time and abruptly breaking every client still using an old path creates real friction when a graceful redirect could handle the transition instead.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> RedirectResponse tells a client with the correct status code and Location header to follow to a different URL.

---

## 2. Core Concepts

### 2.1 The Location header

RedirectResponse sets a Location header pointing to the destination URL. Browsers and HTTP clients such as httpx or requests read that header and make a second request to the new URL on their own. The URL can be relative like /dashboard or absolute like https://example.com/dashboard.

### 2.2 Choosing a status code

If you pass no status_code RedirectResponse uses 307 Temporary Redirect. Pass 301 or 308 when the move is permanent and pass 303 after a form or login POST. FastAPI also exposes named constants such as status.HTTP_303_SEE_OTHER so the intent is readable in code.

### 2.3 Temporary versus permanent why it matters

A permanent redirect gets cached by browsers and search engines. A browser that has seen a 301 may skip your server and go straight to the new URL next time. So use 301 or 308 only when the old URL will never come back.

### 2.4 Redirects preserve or drop the method

This is the detail most people miss. With 307 and 308 the client repeats the same method and body at the new URL. So a POST stays a POST. With 301 and 302 browsers usually switch a POST to a GET. With 303 the client must switch to GET. That is why a login form that POSTs should answer with 303. If it answers with 307 the browser sends a POST to /dashboard and a GET only route replies 405 Method Not Allowed.

| Status Code | Meaning | Method at the new URL |
|---|---|---|
| 301 | Moved permanently and cached by clients and search engines | Browsers usually switch POST to GET |
| 302 | Found. An older temporary redirect | Browsers usually switch POST to GET |
| 303 | See Other. Made for redirect after POST | Always GET |
| 307 | Temporary redirect. Default for RedirectResponse | Same method and body kept |
| 308 | Permanent redirect | Same method and body kept |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using RedirectResponse**
> 
> - Decide if the move is temporary or permanent.
> - Check the method. After a POST form use 303. For an API path that must keep POST use 307 or 308.
> - Return RedirectResponse with the destination URL and the matching status code.
> - The client reads the Location header and requests the new URL by itself.

![RedirectResponse choosing between a 307 temporary redirect and a 301 permanent redirect](../images/redirectresponse/1786054404681-516031494.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Redirecting after a login and redirecting an old renamed path are the two most common uses. Both end at a destination route that must exist and accept the method the client will use there.

![A redirect after login and a redirect from an old renamed path both landing on a destination URL](../images/redirectresponse/1786054406360-999551372.png)

---

## 5. Examples

### 5.1 A simple example

After a successful login POST the endpoint sends the browser to the dashboard. It uses 303 so the browser loads the dashboard with GET. TestClient follows redirects by default. Passing follow_redirects=False lets you see the raw redirect.

```python
from fastapi import FastAPI, status
from fastapi.responses import RedirectResponse
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/dashboard")
def dashboard():
    return {"page": "dashboard"}

@app.post("/login")
def login():
    return RedirectResponse(url="/dashboard", status_code=status.HTTP_303_SEE_OTHER)

client = TestClient(app)
first = client.post("/login", follow_redirects=False)
print(first.status_code, first.headers["location"])
final = client.post("/login")
print(final.status_code, final.json())

# 303 /dashboard
# 200 {'page': 'dashboard'}
```

### 5.2 A slightly bigger example

An API renamed its v1 paths to v2. The GET path uses 301. The POST path uses 308 so the body is sent again to the new path instead of being dropped.

```python
from fastapi import FastAPI
from fastapi.responses import RedirectResponse
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/v2/products")
def products():
    return [{"id": 1, "name": "Notebook"}]

@app.post("/v2/orders")
def create_order(order: dict):
    return {"created": order}

@app.get("/v1/products")
def old_products():
    return RedirectResponse(url="/v2/products", status_code=301)

@app.post("/v1/orders")
def old_orders():
    return RedirectResponse(url="/v2/orders", status_code=308)

client = TestClient(app)
print(client.get("/v1/products").json())
print(client.post("/v1/orders", json={"item": "pen", "qty": 2}).json())

# [{'id': 1, 'name': 'Notebook'}]
# {'created': {'item': 'pen', 'qty': 2}}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> When a site moves to a new domain the old domain is often kept alive only to send 301 redirects to the matching page on the new domain. Google Search documents 301 and 308 as the right signal for a permanent move. Bookmarks keep working and search rankings move over to the new URLs instead of breaking overnight.

---

## 6. Code Implementation

A login redirect with 303 a permanent redirect for a renamed path and a temporary redirect that uses the default 307. The destination routes are defined too so every redirect lands on a real endpoint.

```python
from fastapi import FastAPI, status
from fastapi.responses import RedirectResponse

app = FastAPI()

@app.get("/dashboard")
def dashboard():
    return {"page": "dashboard"}

@app.get("/products")
def products():
    return [{"id": 1, "name": "Notebook"}]

@app.post("/login")
def login():
    return RedirectResponse(url="/dashboard", status_code=status.HTTP_303_SEE_OTHER)

@app.get("/old-products")
def old_products():
    return RedirectResponse(url="/products", status_code=status.HTTP_301_MOVED_PERMANENTLY)

@app.get("/sale")
def sale():
    return RedirectResponse(url="/products")
```

---

## 7. Libraries & Ecosystem

- Starlette provides the RedirectResponse class that FastAPI re-exports.
- fastapi.responses is the module you import RedirectResponse from. fastapi.status gives named constants like HTTP_303_SEE_OTHER.
- Browsers and HTTP clients such as httpx follow redirects. httpx does not follow them by default. FastAPI TestClient does unless you pass follow_redirects=False.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles URL changes gracefully without abruptly breaking existing clients.
- Well understood by every browser and HTTP client no special handling needed on the consumer side.
- Permanent redirects help preserve search engine rankings and existing bookmarks during a migration.

### 8.2 Limitations

- A permanent redirect gets cached aggressively. A mistake there is hard to walk back quickly.
- Chains of redirects add latency and can confuse debugging if not tracked carefully.
- Not all HTTP clients handle redirects the same way especially for non-GET requests.

### 8.3 Alternatives to consider

If every client is under your control a redirect may not be needed at all. Update the clients and remove the old path. For a website on a CDN such as Cloudflare a redirect rule at the edge answers before the request reaches FastAPI. A route can also declare response_class=RedirectResponse and simply return the URL string.

---

## 9. Best Practices

- Use 307 or 302 for temporary moves and keep 301 or 308 for moves that are truly permanent.
- Answer a form or login POST with 303 so the browser loads the next page with GET.
- Test redirects with the real HTTP methods clients use and not just GET.
- Tell API consumers about a planned URL change even while a redirect keeps the old path working.

---

## 10. Real Company Usage

Site and domain moves rely on 301 and 308 redirects. Google Search Central documents these as permanent redirects that pass the old page signals to the new URL.

OAuth 2.0 sign in flows such as Sign in with Google end with an HTTP redirect that sends the user back to your registered redirect_uri. Your callback endpoint then often redirects again to the page the user wanted.

The Post Redirect Get pattern is used on almost every web form. The server answers a POST with 303 so a page refresh does not submit the form twice.

---

## 11. Hands-on Project

This project puts the three redirect kinds together and checks each one with TestClient. The old path also keeps the query string so /old-products?category=books lands on /products?category=books.

```python
from fastapi import FastAPI, Request, status
from fastapi.responses import RedirectResponse
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/dashboard")
def dashboard():
    return {"page": "dashboard"}

@app.get("/products")
def products(category: str = "all"):
    return {"category": category}

@app.post("/login")
def login():
    return RedirectResponse(url="/dashboard", status_code=status.HTTP_303_SEE_OTHER)

@app.get("/old-products")
def old_products(request: Request):
    target = "/products"
    if request.url.query:
        target = f"{target}?{request.url.query}"
    return RedirectResponse(url=target, status_code=status.HTTP_301_MOVED_PERMANENTLY)

@app.get("/sale")
def sale():
    return RedirectResponse(url="/products?category=sale")

client = TestClient(app)

for method, path in [("post", "/login"), ("get", "/old-products?category=books"), ("get", "/sale")]:
    raw = client.request(method.upper(), path, follow_redirects=False)
    final = client.request(method.upper(), path)
    print(path, raw.status_code, raw.headers["location"], final.json())

# /login 303 /dashboard {'page': 'dashboard'}
# /old-products?category=books 301 /products?category=books {'category': 'books'}
# /sale 307 /products?category=sale {'category': 'sale'}
```

Run the file and match the printed status codes with the table in section 2.4. Then change the login status to 307 and run it again. The final response becomes 405 Method Not Allowed because TestClient like a browser repeated the POST on a GET only route. That one experiment shows why 303 is the right answer after a POST.

---

## 12. Production Tips & Debugging

- If a redirect seems stuck in a browser check whether 301 was used where a temporary 307 was meant. Clear the browser cache to test again.
- Watch for redirect chains where one redirect points to another. Each hop adds a full round trip.
- If a POST turns into a GET or ends in 405 after a redirect check the status code against the method table.
- Use curl -I or follow_redirects=False in tests to see the raw status code and Location header.

> **Common mistake**
> 
> Using a 301 permanent redirect for what was actually meant to be a temporary change causing browsers to cache it aggressively and making it hard to reverse quickly.

---

## 13. Summary

RedirectResponse sends a client to a different URL. The status code decides whether the move is cached as permanent and whether the method is kept.

- Use 303 after a form or login POST and 307 or 302 for other temporary moves.
- Use 301 for permanent moves of GET pages and 308 when a permanent move must keep POST.
- The next topic covers FileResponse for sending an actual file back as a response.

