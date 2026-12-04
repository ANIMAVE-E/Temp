# GET

*AI Engineer › FastAPI › API Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/get

The previous module covered the fundamentals of FastAPI installing it and building your first API. This module goes deeper into the actual HTTP methods FastAPI supports starting with GET the method used to read data.

GET is the most used HTTP method of all. Understanding what makes it different from the other methods in this module matters for building a correct well behaved API.

![A client sending a GET request to slash items reading data with nothing changed and the data returned](../images/get/1786049800138-866003687.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product catalog page needed a way for the frontend to fetch the current list of products without changing anything on the server at all. Using a GET endpoint fit this perfectly the frontend could call it as often as needed refresh the page repeatedly or even have a browser cache the response all completely safely since a GET request should never change any data on the server.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An API needs a safe way to let clients read data repeatedly without any risk of accidentally changing something on the server just by looking at it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> GET is the standard safe way to read data in an API and FastAPI makes defining a GET endpoint simple with the `@app.get` decorator.

---

## 2. Core Concepts

### 2.1 What GET is for

GET is used to retrieve or read data from the server without changing anything. The HTTP standard (RFC 9110) calls this a safe method. Safe is a promise your code has to keep. Nothing in HTTP or FastAPI stops you from writing a GET endpoint that deletes rows which is exactly why you must not.

### 2.2 No request body

A GET request should not carry a request body. The HTTP standard gives a GET body no defined meaning and many clients proxies and caches drop it or reject it. The browser `fetch` function even throws an error if you try. Any data a GET needs like a search term or an id goes in the path or the query string instead. The next two modules cover path and query parameters.

### 2.3 Idempotent by nature

GET is idempotent. Idempotent means that sending the same request once or ten times leaves the server in the same state. It is about the effect on the server not about the response. If another user adds a product between your two calls the second GET returns a longer list and GET is still idempotent because your calls changed nothing. PUT and DELETE are also idempotent but they are not safe because they do change data.

### 2.4 Safe and cacheable

Because GET does not change data its responses can be cached by a browser a CDN or a proxy. How long a copy may be reused is controlled by response headers like `Cache-Control: max-age=60`. Until it expires a cache can serve a copy that is slightly out of date. FastAPI does not add caching headers on its own. You set them when you want caching and the Caching module shows how.

### 2.5 Defining a GET route in FastAPI

In FastAPI a GET route is defined with the `@app.get("/path")` decorator placed directly above the function that handles it.

| Property | GET |
|---|---|
| Purpose | Read data |
| Changes data | No (safe) |
| Request body | Not used and has no defined meaning |
| Idempotent | Yes |
| Cacheable | Yes when response headers allow it |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling a GET request in FastAPI**
> 
> - A client sends a GET request to a specific path like `/items`.
> - FastAPI matches that path to the function decorated with `@app.get("/items")`.
> - Any path or query parameters (covered in the next two modules) are validated and passed into the function.
> - The function reads and returns the requested data without changing anything.

![A GET request having no request body with any needed data coming from the path or query parameters instead](../images/get/1786049802117-609959018.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Because GET is idempotent calling it once or several times in a row leaves the server exactly as it was. The response only changes if something else changes the data in between.

![Calling GET once producing a result calling GET five times still producing that same result](../images/get/1786049803783-428234359.png)

Since a GET response does not change data it can be cached. Repeated identical requests can then be served from the cache without reaching your server every time.

![A GET response being cached letting repeated identical requests be served faster](../images/get/1786049805295-539439497.png)

---

## 5. Examples

### 5.1 A simple example

A GET endpoint returning a fixed list of items with no parameters at all. With the app from section 6 running it looks like this from a terminal.

```bash
curl http://127.0.0.1:8000/items
# [{"id":1,"name":"Notebook"},{"id":2,"name":"Pen"}]
```

### 5.2 A slightly bigger example

A GET endpoint that takes an item id in the path and returns just that item. If the id does not exist it answers with status 404 instead of a 200 response with an error message inside.

```bash
curl -i http://127.0.0.1:8000/items/2
# HTTP/1.1 200 OK
# {"id":2,"name":"Pen"}

curl -i http://127.0.0.1:8000/items/99
# HTTP/1.1 404 Not Found
# {"detail":"Item not found"}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce product listing page relies entirely on GET endpoints fetching the product catalog individual product details and search results all through safe cacheable GET requests that never risk accidentally modifying any actual product data.

---

## 6. Code Implementation

A few GET endpoints showing the basic pattern in FastAPI.

```python
from fastapi import FastAPI, HTTPException

app = FastAPI()

items = [{"id": 1, "name": "Notebook"}, {"id": 2, "name": "Pen"}]


# GET with no parameters, returning every item.
@app.get("/items")
def list_items():
    return items


# GET with a path parameter, returning one specific item.
@app.get("/items/{item_id}")
def get_item(item_id: int):
    for item in items:
        if item["id"] == item_id:
            return item
    raise HTTPException(status_code=404, detail="Item not found")
```

`HTTPException` stops the function and sends the given status code with a JSON body like `{"detail": "Item not found"}`. Returning `{"error": "not found"}` instead would send status 200 which tells clients and caches that the request succeeded. The Status Codes and Exception Handling modules go deeper into this.

---

## 7. Libraries & Ecosystem

- Starlette providing the actual routing mechanism underneath every FastAPI GET endpoint.
- Browser and HTTP caching layers relying directly on GET being safe and cacheable.
- curl and Postman commonly used to manually test a GET endpoint directly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- GET is safe to call repeatedly with no risk of unintended side effects.
- Responses can be cached improving performance for repeated identical requests.
- It is simple to define in FastAPI with just the `@app.get` decorator.

### 8.2 Limitations

- GET has no usable request body so all its input must fit in the URL.
- Sensitive data should never be passed in a GET path or query parameter because URLs end up in server logs proxy logs and browser history.
- URLs have practical length limits. Many servers and proxies reject request lines longer than a few kilobytes so very large inputs belong in a POST body.

### 8.3 Alternatives to consider

For an operation that changes data on the server or needs to send a large or complex payload POST covered in the next topic is the right method. Some APIs also use POST for very complex searches that do not fit in a URL even though nothing changes.

---

## 9. Best Practices

- Use GET only for operations that do not change any data on the server.
- Never put sensitive information like a password into a GET path or query parameter.
- Take advantage of caching for GET endpoints that return data which does not change very often.

---

## 10. Real Company Usage

Content heavy platforms from news sites to e-commerce catalogs serve most of their traffic through GET endpoints because most visits only read data.

CDNs like Cloudflare and Akamai can cache GET responses when the response headers and their cache rules allow it. They rely on the convention that GET is safe and they do not cache POST. Cloudflare for example caches only static file types by default so an API team adds a cache rule before JSON responses are cached.

Public API design guides such as the Google API design guide and the Microsoft REST API guidelines require GET to have no side effects.

---

## 11. Hands-on Project

Save the app from section 6 as `main.py`. This script calls it many times and with bad input so you can check every promise GET makes.

```python
# try_get.py   (save next to main.py)
from fastapi.testclient import TestClient

from main import app, items

client = TestClient(app)

first = client.get("/items").json()
for _ in range(5):
    client.get("/items")
print("same after 6 calls:", client.get("/items").json() == first)

print(client.get("/items/1").status_code, client.get("/items/1").json())
print(client.get("/items/99").status_code, client.get("/items/99").json())
print(client.get("/items/abc").status_code, client.get("/items/abc").json()["detail"][0]["msg"])

r = client.post("/items")
print(r.status_code, r.json(), r.headers["allow"])
print("items untouched:", items)
```

```text
same after 6 calls: True
200 {'id': 1, 'name': 'Notebook'}
404 {'detail': 'Item not found'}
422 Input should be a valid integer, unable to parse string as an integer
405 {'detail': 'Method Not Allowed'} GET
items untouched: [{'id': 1, 'name': 'Notebook'}, {'id': 2, 'name': 'Pen'}]
```

Repeated GET calls left the data unchanged which is the safe and idempotent promise. A missing id gives 404 and a non number id gives 422 from the `int` type hint. A POST to `/items` gives 405 Method Not Allowed with an `allow: GET` header because you only defined GET for that path. The next topic adds a POST endpoint to fix that. Finally open `/docs` and run both endpoints from there.

## 12. Production Tips & Debugging

- If a GET endpoint seems to be changing data that is a design mistake. GET should never have side effects.
- Use caching headers deliberately for GET endpoints returning data that does not change often to improve real performance.
- Never rely on a GET request body. Some clients and proxies strip it and browser fetch refuses to send one.

> **Common mistake**
> 
> Using a GET endpoint to perform an action that changes data like incrementing a counter breaking the fundamental expectation that GET requests are always safe to call repeatedly.

---

## 13. Summary

GET is the HTTP method used to read data safely without changing anything and is idempotent and cacheable by nature.

- It does not use a request body and relies on path and query parameters instead.
- Defined in FastAPI with the `@app.get` decorator.
- The next topic covers POST the method used to create new data.

