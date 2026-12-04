# HEAD

*AI Engineer › FastAPI › API Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/head

The previous topic covered DELETE. This topic covers HEAD a less used HTTP method that is still worth knowing. It also has a FastAPI surprise that trips up many developers. A plain GET route in FastAPI does not answer HEAD requests on its own.

HEAD is essentially GET without the response body. That one small difference makes it useful whenever a client only needs information about a resource and not the resource itself.

![A client sending a HEAD request receiving the same headers a GET would return but no actual body at all](../images/head/1786050123965-96246258.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A file syncing application needed to check whether a large file on a server had changed without downloading the entire file. Sending a HEAD request instead of a GET let the app read the Last-Modified and Content-Length headers without transferring the file content. The check ran every few minutes for thousands of files so skipping the body saved a lot of bandwidth and time.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Sometimes a client only needs to know something about a resource such as whether it exists or how large it is. Downloading the full content just to learn that is wasteful.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A HEAD response carries the same status and headers a GET response would but no body. A client can check metadata about a resource cheaply without transferring its content.

---

## 2. Core Concepts

### 2.1 What HEAD is for

HEAD is used to retrieve the headers for a resource without retrieving its actual body content at all.

### 2.2 Identical headers to GET

A HEAD response should contain the same headers a GET request to that same path would return such as Content-Type Content-Length and Last-Modified. Only the body is left out.

### 2.3 HEAD support in FastAPI

Plain Starlette routes answer HEAD automatically for any GET route. FastAPI routes do not. A route defined only with app dot get returns 405 Method Not Allowed for HEAD. To support HEAD you either list both methods with app dot api_route and methods GET and HEAD or write a separate handler with the app dot head decorator. When you list both methods the same function runs and the server sends only the headers.

### 2.4 Safe and idempotent like GET

HEAD shares the properties of GET. It is safe since it never changes data and it is idempotent since repeating it gives the same result for the same resource.

### 2.5 When a client actually chooses HEAD

A client typically chooses HEAD to check something about a resource such as whether it exists or how large it is before deciding whether to fetch the full content with a separate GET.

| Method | Returns Headers | Returns Body | FastAPI support |
|---|---|---|---|
| GET | Yes | Yes | app dot get |
| HEAD | Yes | No | app dot head or api_route with GET and HEAD |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a HEAD request in FastAPI**
> 
> - A client sends a HEAD request to a path whose route lists HEAD in its methods.
> - FastAPI runs the same function it would run for GET.
> - The response headers are calculated exactly as they would be for GET including Content-Length.
> - The server sends only the status line and headers and leaves the body out.

![GET returning headers plus the full body HEAD returning just the headers with no body at all](../images/head/1786050126031-936976605.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A client wanting to check whether a file has changed can send a HEAD request and read just the relevant headers without downloading the entire file.

![A client checking whether a file changed using HEAD to check headers only avoiding a needless full download](../images/head/1786050127694-722201027.png)

In FastAPI HEAD is opt in. Add HEAD to the methods of a GET route with app dot api_route when the same logic should serve both. Use a dedicated app dot head handler when you can answer from metadata alone without building the body at all.

![A GET route already defined with FastAPI automatically supporting HEAD for that same route too](../images/head/1786050129391-215974853.png)

---

## 5. Examples

### 5.1 A simple example

A route that serves both GET and HEAD next to one that serves only GET. The GET only route answers HEAD with 405 and its Allow header lists just GET. The combined route returns 200 with the same Content-Length as GET and an empty body.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/items")
def list_items():
    return [{"id": 1, "name": "Notebook"}]

@app.api_route("/products", methods=["GET", "HEAD"])
def list_products():
    return [{"id": 1, "name": "Pen"}]

client = TestClient(app)
r = client.head("/items")
print("HEAD /items   ", r.status_code, r.headers["allow"])
r = client.head("/products")
print("HEAD /products", r.status_code, r.headers["content-length"], repr(r.content))
r = client.get("/products")
print("GET  /products", r.status_code, r.headers["content-length"], r.text)

# HEAD /items    405 GET
# HEAD /products 200 23 b''
# GET  /products 200 23 [{"id":1,"name":"Pen"}]
```

### 5.2 A slightly bigger example

A file download service where a client sends a HEAD request first and reads the Content-Length header to show an accurate download size before starting the download. This handler answers from stored metadata so the file itself is never read.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()

files = {"report.pdf": {"size": 2457600, "modified": "Mon, 30 Nov 2026 09:15:00 GMT"}}

@app.head("/files/{name}")
def file_info(name: str):
    meta = files.get(name)
    if meta is None:
        return Response(status_code=404)
    headers = {"Content-Length": str(meta["size"]), "Last-Modified": meta["modified"]}
    return Response(headers=headers, media_type="application/pdf")

client = TestClient(app)
r = client.head("/files/report.pdf")
print(r.status_code, r.headers["content-length"], r.headers["last-modified"], r.headers["content-type"])
print(client.head("/files/missing.pdf").status_code)

# 200 2457600 Mon, 30 Nov 2026 09:15:00 GMT application/pdf
# 404
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Amazon S3 offers a HeadObject operation which is a HEAD request on an object. It returns the object size content type ETag and last modified time without downloading the object. Tools use it to check whether a file exists or has changed before deciding to download it.

---

## 6. Code Implementation

A FastAPI route that answers both GET and HEAD by listing both methods.

```python
from fastapi import FastAPI

app = FastAPI()

@app.api_route("/items", methods=["GET", "HEAD"])
def list_items():
    return [{"id": 1, "name": "Notebook"}]
```

---

## 7. Libraries & Ecosystem

- Starlette the toolkit under FastAPI. Its own plain Route adds HEAD automatically to GET routes but FastAPI's APIRoute does not.
- Uvicorn which leaves the body out of the response when the request method is HEAD.
- curl with its capital I flag commonly used to send and inspect a HEAD request.
- Amazon S3 HeadObject and similar object storage APIs that expose metadata through HEAD.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- HEAD saves bandwidth since no response body is transferred.
- Adding it to an existing GET route takes one line with app dot api_route.
- It is safe and idempotent exactly like GET.

### 8.2 Limitations

- It is a less used method and many clients and tools rarely send it.
- It cannot return any content only headers which limits what it can be used for.
- In FastAPI it is not automatic so forgetting it means HEAD requests get 405.

### 8.3 Alternatives to consider

For a simple health check many teams prefer a small dedicated GET endpoint such as slash health since it is explicit and works with every monitoring tool.

---

## 9. Best Practices

- Add HEAD with app dot api_route only to routes where a client will benefit such as file downloads or large responses.
- Use a dedicated app dot head handler when the headers can be answered from metadata without building the full body.
- Test HEAD requests directly with curl capital I to confirm the status code and headers are correct.

---

## 10. Real Company Usage

Amazon S3 and other object storage services expose HeadObject so clients can read an object's metadata without downloading it.

Download managers commonly send a HEAD request first to learn the file size from Content-Length before starting a download.

Uptime monitoring services often let you pick HEAD as the request method for HTTP checks since only the status code matters.

---

## 11. Hands-on Project

Here is one GET only route and one route with GET and HEAD so you can compare the responses directly.

```python
from fastapi import FastAPI

app = FastAPI()

@app.get("/items")
def list_items():
    return [{"id": 1, "name": "Notebook"}]

@app.api_route("/products", methods=["GET", "HEAD"])
def list_products():
    return [{"id": 1, "name": "Pen"}]
```

```bash
curl -i http://localhost:8000/products

curl -I http://localhost:8000/products

curl -I http://localhost:8000/items
```

Save the file as main.py and run it with fastapi dev main.py then run the three curl commands. The first shows headers plus the JSON body. The second shows the same 200 status and the same content-length 23 with no body. The third returns 405 Method Not Allowed because slash items lists only GET. Add HEAD to its methods and run it again to see it change.

---

## 12. Production Tips & Debugging

- If HEAD returns 405 check that the route lists HEAD in its methods. A plain app dot get route does not accept it in FastAPI.
- Make sure a HEAD response reports the same Content-Length and Content-Type a GET would so clients can trust it.
- Do not assume every client or proxy handles HEAD the same way. Test it directly if your feature depends on it.

> **Common mistake**
> 
> Assuming FastAPI answers HEAD for every GET route like some other frameworks do. It does not. Clients that send HEAD such as some link checkers and monitors then get 405 Method Not Allowed until HEAD is added to the route.

---

## 13. Summary

HEAD returns the same status and headers a GET request would but without the response body so a client can check resource metadata cheaply.

- In FastAPI add HEAD with app dot api_route and methods GET and HEAD or with a separate app dot head handler.
- It is useful for checking whether a resource exists or has changed without transferring its content.
- The next and final topic in this module covers OPTIONS which is used to discover what an endpoint supports.

