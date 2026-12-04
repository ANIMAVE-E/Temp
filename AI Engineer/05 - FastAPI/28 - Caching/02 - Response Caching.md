# Response Caching

*AI Engineer › FastAPI › Caching* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/response-caching

The previous topic cached one expensive query result inside an endpoint. Response caching works one level higher. It stores the whole finished response for a request so that on a hit the endpoint function does not run at all. It can also tell browsers and CDNs to keep a copy, so some requests never even reach your server.

Whole response caching fits endpoints that return the same output for the same input whatever the user, such as a public product catalogue or a list of blog posts. This lesson covers both layers. Section 6 caches responses on the server. The hands-on project uses HTTP headers such as Cache-Control and ETag so browsers and CDNs can cache too.

![A full HTTP response cached as a unit the server skipping all work entirely on a hit](../images/response-caching/1786060256257-396786782.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Think**
> 
> A team ran a public product catalogue API for a grocery app. The catalogue changed only a few times an hour but every app open called /products and the endpoint ran several queries, merged prices and built a large JSON response. They added a response cache keyed on the category and page. Repeat requests skipped the whole function. Then they added Cache-Control headers so their CDN could serve the same JSON from its edge servers in Mumbai and Chennai. Server traffic for that endpoint dropped sharply and the app felt faster for users in smaller cities on slow networks.

### 1.2 The business problem

> 💡 **Think**
> 
> An endpoint can do much more work than one query. It may call several services, apply business rules and serialise a large result. If the output is the same for many requests, repeating all of that is waste. Caching only one query inside it leaves the rest of the work in place.

### 1.3 Why this concept is needed

> 💡 **Think**
> 
> Response caching removes the whole cost of an endpoint on a hit. HTTP caching goes further by letting browsers and CDNs reuse responses without asking your server. The difficult part is doing it without ever showing one user's data to another.

---

## 2. Core Concepts

### 2.1 Response caching versus data caching

Data caching stores one piece of data that the endpoint uses, such as the result of a query. Response caching stores the final output. On a hit with data caching the endpoint still runs and only skips the cached query. On a hit with response caching the endpoint body does not run at all.

### 2.2 A cache key from the request

The key must include everything that changes the response. For a product list that is the path plus the category, page and sort parameters. Normalise it so that the same request always gives the same key. Sort the parameters, drop tracking parameters such as utm_source and treat a missing page the same as page=1. A key that is too narrow serves wrong data. A key that is too wide stores many copies and has a poor hit rate.

### 2.3 What is safe to cache

Only cache responses that are the same for everyone who sends the same parameters. Anything that depends on the logged in user, such as a cart, a profile or an order list, must not go into a shared response cache unless the user ID is part of the key. Also never cache error responses such as 404 or 500. A short glitch would otherwise be served to everyone until the TTL ends.

### 2.4 Decorator or middleware

A decorator wraps one endpoint and is easy to apply only where you want it. Middleware sees every request and can cache many endpoints at once but needs rules about which paths to skip. Both check the cache before the endpoint runs and store the result after a successful response. Libraries such as fastapi-cache2 provide a ready made decorator with Redis and in-memory backends.

### 2.5 HTTP caching headers

The Cache-Control response header tells browsers and CDNs what they may do. public, max-age=60 means anyone may cache it for 60 seconds. s-maxage sets a separate time for shared caches such as CDNs. private means only the user's own browser may cache it. no-store means nobody may store it at all, which is right for personal or sensitive data.

An ETag is a short fingerprint of the response body. The client sends it back in an If-None-Match header next time. If the data has not changed the server replies 304 Not Modified with an empty body and the client reuses its copy. This saves bandwidth even when the data cannot be cached for long. The Vary header lists request headers that change the response such as Accept-Encoding, so caches store separate copies for each.

| Layer | Where the copy lives | What a hit skips | Controlled by |
|---|---|---|---|
| Data cache | Redis or memory on the server | One query | Your endpoint code |
| Response cache | Redis or memory on the server | The whole endpoint | Decorator or middleware |
| CDN cache | Edge servers near the user | The trip to your server | Cache-Control with public and s-maxage |
| Browser cache | The user's device | The network request | Cache-Control max-age and ETag |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Think**
> 
> - Pick an endpoint whose output is the same for everyone with the same parameters.
> - Build a normalised key from the path and the validated parameters.
> - Before running the endpoint check the cache. On a hit return the stored response.
> - On a miss run the endpoint and store only a successful result with a TTL.
> - Add Cache-Control and an ETag so browsers and CDNs can reuse it.
> - Mark personal endpoints with private or no-store.

![Data caching caching just a query result response caching caching the whole finished HTTP response](../images/response-caching/1786060258185-643720971.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows a cache decorator wrapped around the endpoint function. The decorator checks the cache first and calls the real function only on a miss. Because the caching logic lives in the decorator the endpoint code stays focused on business logic.

In a full system a request may pass several caches. The browser checks its own cache, then the CDN checks its edge cache, then your API checks its response cache and finally the endpoint may still hit a data cache in Redis. Each layer closer to the user saves more work but is harder to clear when data changes. The next topic deals with that.

![A cache decorator wrapping the endpoint a cache hit skipping the function entirely](../images/response-caching/1786060259872-604794306.png)

---

## 5. Examples

### 5.1 A simple example

This function builds a normalised cache key. Parameter order and tracking parameters no longer create separate entries.

```python
from urllib.parse import parse_qsl, urlencode

IGNORED_PARAMS = {"utm_source", "utm_campaign", "fbclid"}


def cache_key(path: str, query: str, version: str = "v1") -> str:
    params = sorted(
        (k, v) for k, v in parse_qsl(query, keep_blank_values=True)
        if k not in IGNORED_PARAMS
    )
    return f"resp:{version}:{path}?{urlencode(params)}"


print(cache_key("/products", "category=kitchen&page=2"))
print(cache_key("/products", "page=2&category=kitchen"))
print(cache_key("/products", "page=2&category=kitchen&utm_source=instagram"))
print(cache_key("/products", "category=sports&page=2"))
```

Output:

```text
resp:v1:/products?category=kitchen&page=2
resp:v1:/products?category=kitchen&page=2
resp:v1:/products?category=kitchen&page=2
resp:v1:/products?category=sports&page=2
```

The first three requests mean the same thing and share one key. Only a different category gives a different key. The v1 part lets you throw away every old entry by changing it to v2 when the response format changes.

### 5.2 A slightly bigger example

This example shows the most common response caching bug. The key is only the path and ignores the query parameters.

```python
PRODUCTS = {
    "kitchen": ["Steel bottle", "Pressure cooker"],
    "sports": ["Cricket bat", "Yoga mat"],
}
cache = {}


def list_products(category: str) -> list[str]:
    return PRODUCTS[category]


def cached_by_path_only(path: str, category: str):
    key = path
    if key not in cache:
        cache[key] = list_products(category)
    return cache[key]


print("kitchen:", cached_by_path_only("/products", "kitchen"))
print("sports :", cached_by_path_only("/products", "sports"))
```

Output:

```text
kitchen: ['Steel bottle', 'Pressure cooker']
sports : ['Steel bottle', 'Pressure cooker']
```

The second user asked for sports and got kitchen items because both requests used the key /products. In a real app the same mistake with a user ID would show one person's data to another. Always build the key from every input that changes the response.

### 5.3 A real-world production example

> 💡 **Think**
> 
> A content platform caches its public article list for two minutes on the server and sends Cache-Control: public, s-maxage=120 so its CDN caches it too. The logged in reading history and bookmarks endpoints send Cache-Control: private, no-store and are never stored in the shared cache. Shared content is fast and personal content is never mixed up between users.

---

## 6. Code Implementation

Here is a response caching decorator for async endpoints. It builds the key from the validated parameters, adds an X-Cache header and does not cache errors. It uses a small in-memory async cache so it runs here. In production you would replace cache with a redis.asyncio client, which has the same async get and set(key, value, ex=...) calls.

```python
import functools
import json
import time
from urllib.parse import urlencode

from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient


class InMemoryAsyncCache:
    def __init__(self):
        self._data = {}

    async def get(self, key):
        item = self._data.get(key)
        if item is None or time.monotonic() >= item[1]:
            self._data.pop(key, None)
            return None
        return item[0]

    async def set(self, key, value, ex):
        self._data[key] = (value, time.monotonic() + ex)


cache = InMemoryAsyncCache()
body_runs = {"count": 0}


def build_key(path: str, params: dict) -> str:
    items = sorted((k, str(v)) for k, v in params.items() if k != "request")
    return f"resp:v1:{path}?{urlencode(items)}"


def cache_response(ttl: int = 60):
    def decorator(func):
        @functools.wraps(func)
        async def wrapper(*args, **kwargs):
            request: Request = kwargs["request"]
            key = build_key(request.url.path, kwargs)
            cached = await cache.get(key)
            if cached is not None:
                return JSONResponse(json.loads(cached), headers={"X-Cache": "HIT"})
            result = await func(*args, **kwargs)
            await cache.set(key, json.dumps(result), ex=ttl)
            return JSONResponse(result, headers={"X-Cache": "MISS"})
        return wrapper
    return decorator


CATALOGUE = {
    "kitchen": ["Steel bottle", "Pressure cooker"],
    "sports": ["Cricket bat", "Yoga mat"],
}

app = FastAPI()


@app.get("/products")
@cache_response(ttl=120)
async def list_products(request: Request, category: str, page: int = 1):
    body_runs["count"] += 1
    if category not in CATALOGUE:
        raise HTTPException(status_code=404, detail="Unknown category")
    return {"category": category, "page": page, "items": CATALOGUE[category]}


client = TestClient(app)
urls = [
    "/products?category=kitchen",
    "/products?category=kitchen",
    "/products?page=1&category=kitchen",
    "/products?category=sports",
    "/products?category=toys",
    "/products?category=toys",
]
for url in urls:
    r = client.get(url)
    print(r.status_code, r.headers.get("x-cache", "-"), url, r.json())
print("endpoint body ran", body_runs["count"], "times for", len(urls), "requests")
```

Output:

```text
200 MISS /products?category=kitchen {'category': 'kitchen', 'page': 1, 'items': ['Steel bottle', 'Pressure cooker']}
200 HIT /products?category=kitchen {'category': 'kitchen', 'page': 1, 'items': ['Steel bottle', 'Pressure cooker']}
200 HIT /products?page=1&category=kitchen {'category': 'kitchen', 'page': 1, 'items': ['Steel bottle', 'Pressure cooker']}
200 MISS /products?category=sports {'category': 'sports', 'page': 1, 'items': ['Cricket bat', 'Yoga mat']}
404 - /products?category=toys {'detail': 'Unknown category'}
404 - /products?category=toys {'detail': 'Unknown category'}
endpoint body ran 4 times for 6 requests
```

The third request has a different query string but the same validated values so it is a hit. That is why the key uses the endpoint's parsed parameters rather than the raw URL. The 404 for toys is never cached and runs again each time. Six requests ran the endpoint body only four times. The decorated function must accept request: Request because the wrapper reads the path from it.

---

## 7. Libraries & Ecosystem

- Redis or Valkey through redis.asyncio as the shared store for cached responses.
- fastapi-cache2, which provides a @cache decorator with Redis, Memcached and in-memory backends and sets Cache-Control and ETag headers.
- CDNs such as Cloudflare, Amazon CloudFront and Fastly that cache responses at the edge according to Cache-Control and their own rules.
- Reverse proxies such as Nginx with proxy_cache and Varnish for caching in front of the app.
- Browser developer tools whose Network tab shows whether a response came from the cache or returned 304.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A hit skips the whole endpoint and not just one query.
- CDN and browser caching can remove requests from your server completely.
- ETags save bandwidth by sending an empty 304 when nothing changed.
- A decorator keeps caching separate from business logic.

### 8.2 Limitations

- Only fits responses that are the same for everyone with the same parameters.
- A wrong cache key can serve the wrong data or leak one user's data to another.
- Copies in CDNs and browsers are hard to clear before their max-age ends.
- Computing an ETag still runs the endpoint, so it saves bandwidth but not server work.

### 8.3 Alternatives to consider

If only one part of the endpoint is slow, data caching from the previous topic is simpler and safer. For static or rarely changing public content let a CDN do most of the work with long s-maxage values. For personal data that is expensive to build cache per user with the user ID in the key and a short TTL, or precompute it in a background job.

---

## 9. Best Practices

- Response cache only endpoints whose output does not depend on who is asking.
- Build keys from every parameter that changes the output and normalise them.
- Never cache error responses.
- Send Cache-Control: private, no-store on personal and sensitive endpoints.
- Use ETags on large responses that change rarely.
- Add an X-Cache header in development so hits and misses are easy to see.

---

## 10. Real Company Usage

The GitHub REST API returns an ETag on many responses and documents conditional requests. A client that sends If-None-Match and receives 304 Not Modified does not use up its rate limit for that request. This is the ETag pattern from the hands-on project.

MDN's HTTP caching guide documents Cache-Control directives such as public, private, no-store, max-age and s-maxage that browsers and CDNs follow. Cloudflare's documentation explains that by default it caches static file types by extension and that API or HTML responses need cache rules before they are cached at the edge.

---

## 11. Hands-on Project

Build two endpoints with the right HTTP caching headers. The public catalogue sends Cache-Control with an ETag and answers 304 when the client already has the latest version. The personal cart sends private, no-store so no shared cache ever stores it.

```python
import hashlib
import json

from fastapi import FastAPI, Request, Response
from fastapi.testclient import TestClient

app = FastAPI()

CATALOGUE = {"kitchen": ["Steel bottle", "Pressure cooker"]}
CARTS = {"u1": ["Steel bottle"], "u2": ["Cricket bat"]}


def json_with_etag(request: Request, data, cache_control: str) -> Response:
    body = json.dumps(data, separators=(",", ":")).encode()
    etag = '"' + hashlib.sha256(body).hexdigest()[:16] + '"'
    headers = {"ETag": etag, "Cache-Control": cache_control}
    if request.headers.get("if-none-match") == etag:
        return Response(status_code=304, headers=headers)
    return Response(content=body, media_type="application/json", headers=headers)


@app.get("/catalogue/{category}")
def catalogue(category: str, request: Request):
    return json_with_etag(
        request,
        {"category": category, "items": CATALOGUE.get(category, [])},
        "public, max-age=60, s-maxage=300",
    )


@app.get("/me/cart")
def my_cart(request: Request, response: Response):
    user = request.headers.get("x-user", "guest")
    response.headers["Cache-Control"] = "private, no-store"
    return {"user": user, "items": CARTS.get(user, [])}


client = TestClient(app)

r1 = client.get("/catalogue/kitchen")
print("first :", r1.status_code, r1.headers["cache-control"], r1.headers["etag"], len(r1.content), "bytes")

r2 = client.get("/catalogue/kitchen", headers={"If-None-Match": r1.headers["etag"]})
print("second:", r2.status_code, len(r2.content), "bytes")

CATALOGUE["kitchen"].append("Tiffin box")
r3 = client.get("/catalogue/kitchen", headers={"If-None-Match": r1.headers["etag"]})
print("after change:", r3.status_code, r3.headers["etag"], r3.json()["items"])

r4 = client.get("/me/cart", headers={"X-User": "u1"})
print("cart:", r4.headers["cache-control"], r4.json())
```

Output:

```text
first : 200 public, max-age=60, s-maxage=300 "98480719942b6d07" 65 bytes
second: 304 0 bytes
after change: 200 "d69cfdeb5900009d" ['Steel bottle', 'Pressure cooker', 'Tiffin box']
cart: private, no-store {'user': 'u1', 'items': ['Steel bottle']}
```

The second catalogue request sent the ETag back and got 304 with zero bytes. After a new item was added the same ETag no longer matched so the client got 200 with a new ETag and the new list. The cart response tells every cache not to store it. Now try this yourself. Add Vary: Accept-Encoding to the catalogue. Combine this project with the decorator from section 6 so the server skips the work as well. Open the endpoint in a browser and watch the 304 responses in the Network tab.

---

## 12. Production Tips & Debugging

- If users see wrong data print the cache key for both requests. A missing parameter in the key is the usual cause.
- If a personal page shows another user's data check the Cache-Control header and the CDN rules first.
- Check response headers with curl -I to confirm Cache-Control and ETag are what you expect.
- Keep max-age short for data that changes, because browser copies cannot be cleared from the server.
- Track hit rates separately for the server cache and the CDN.

> **Note**
> 
> Putting a response cache on an endpoint that reads the logged in user from a token while building the key only from the path. The first user's profile gets cached and every later user sees it. Personal endpoints must either include the user in the key or not be cached at all.

---

## 13. Summary

Response caching stores whole responses so repeat requests skip the endpoint entirely. HTTP headers extend the idea to browsers and CDNs.

- Build normalised keys from every input that changes the response.
- Never cache errors or personal data in a shared cache.
- Use Cache-Control with public, private, no-store, max-age and s-maxage correctly.
- Use ETags and 304 responses to save bandwidth.
- The next topic covers Cache Invalidation which keeps cached data fresh when the source data changes.

