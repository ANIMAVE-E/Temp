# 3xx Responses

*AI Engineer › FastAPI › Status Codes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/3xx-responses

3xx status codes tell a client to look somewhere else. That can be a different URL or its own cached copy of a resource that has not changed.

The RedirectResponse topic in the Response Models module showed how FastAPI sends a redirect. This topic explains what each 3xx code means so you pick the right one.

![A client requesting an old URL a 3xx status telling it to follow to the new location](../images/3xx-responses/1786055054862-839362246.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team supporting a mobile app noticed it downloaded a large configuration file on every launch even though the file changed about once a month. They added an ETag header and answered with 304 when the file had not changed. The app then reused its cached copy and most of that bandwidth disappeared.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without proper 3xx usage clients keep using outdated URLs or download data that has not changed. Both waste bandwidth and time.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> 3xx codes tell a client where to look instead or confirm that its cached copy is still valid.

---

## 2. Core Concepts

### 2.1 301 permanent redirect

301 Moved Permanently tells clients and search engines that a URL has moved for good. They can update bookmarks and links. 308 Permanent Redirect means the same but guarantees the client repeats the same method and body. Some clients turn a POST into a GET when they follow a 301.

### 2.2 307 temporary redirect

307 Temporary Redirect tells the client the move is temporary and to keep using the original URL next time. It keeps the method and body unchanged. FastAPI's RedirectResponse uses 307 when you do not pass status_code. 302 Found is the older temporary code and 303 See Other is used after a form POST to send the browser to a result page with a GET.

### 2.3 304 not modified

304 Not Modified is not really a redirect. It tells the client its cached copy is still valid so the server sends no body at all.

### 2.4 3xx codes and HTTP caching

304 works with validator headers. The server sends an ETag which is a quoted version tag such as "a1b2c3". The client sends it back in If-None-Match. If the tags match the server replies 304. Last-Modified with If-Modified-Since works the same way using a date.

| Code | Meaning | Method kept on follow |
|---|---|---|
| 301 | Moved permanently | Not guaranteed |
| 308 | Moved permanently | Yes |
| 302 | Found at a temporary URL | Not guaranteed |
| 303 | See another URL with GET | No always GET |
| 307 | Temporarily at a different URL | Yes |
| 304 | Not modified cached copy is still valid | Not a redirect |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using 304 for caching**
> 
> - The server builds an ETag that changes whenever the resource changes such as a hash of its content.
> - The client stores that ETag with its cached copy.
> - On a later request the client sends the ETag back in If-None-Match.
> - If the resource has not changed the server responds with 304 and no body. Otherwise it sends 200 with the new data and a new ETag.

![A client sending If-None-Match the resource being unchanged a 304 telling it to use the cached copy](../images/3xx-responses/1786055058659-973211077.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

301 307 and 304 solve three different problems. They are a permanent move a temporary move and cache validation.

![3xx codes 301 for permanent moves 307 for temporary moves 304 for cache validation](../images/3xx-responses/1786055056844-86242754.png)

---

## 5. Examples

### 5.1 A simple example

An old API path redirecting permanently to its new location with 301 and a sale page redirecting temporarily with the default 307. TestClient follows redirects by default so follow_redirects=False is used to see the 3xx response itself.

```python
from fastapi import FastAPI
from fastapi.responses import RedirectResponse
from fastapi.testclient import TestClient

app = FastAPI()


@app.get("/v1/users/{user_id}")
def old_user_path(user_id: int):
    return RedirectResponse(url=f"/v2/users/{user_id}", status_code=301)


@app.get("/sale")
def current_sale():
    return RedirectResponse(url="/offers/diwali")


@app.get("/v2/users/{user_id}")
def new_user_path(user_id: int):
    return {"user_id": user_id}


client = TestClient(app, follow_redirects=False)
moved = client.get("/v1/users/7")
print(moved.status_code, moved.headers["location"])
temporary = client.get("/sale")
print(temporary.status_code, temporary.headers["location"])

followed = TestClient(app).get("/v1/users/7")
print(followed.status_code, followed.json())
```

Output:

```text
301 /v2/users/7
307 /offers/diwali
200 {'user_id': 7}
```

### 5.2 A slightly bigger example

An endpoint that builds an ETag from a hash of its data and responds with 304 when the client's If-None-Match matches. The code is in section 6 and the Hands-on Project runs it and shows the output.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Content delivery networks such as Cloudflare and Amazon CloudFront rely on ETag and Last-Modified to revalidate cached files with the origin server. A 304 lets the CDN keep serving its copy without fetching the whole file again. GitHub's REST API also returns ETag headers and answers conditional requests with 304. Its documentation notes that such 304 responses do not count against the rate limit.

---

## 6. Code Implementation

An endpoint that builds a quoted ETag from a hash of its data and returns 304 with no body when the resource is unchanged. The 304 response repeats the ETag as HTTP requires.

```python
import hashlib
import json

from fastapi import FastAPI, Request, Response

app = FastAPI()

current_data = {"theme": "light", "max_upload_mb": 10}


def make_etag(data: dict) -> str:
    body = json.dumps(data, sort_keys=True).encode()
    return '"' + hashlib.sha256(body).hexdigest()[:16] + '"'


@app.get("/config")
def get_config(request: Request, response: Response):
    etag = make_etag(current_data)
    if request.headers.get("if-none-match") == etag:
        return Response(status_code=304, headers={"ETag": etag})
    response.headers["ETag"] = etag
    response.headers["Cache-Control"] = "no-cache"
    return current_data
```

---

## 7. Libraries & Ecosystem

- FastAPI RedirectResponse which sends 307 by default and any other 3xx code you pass as status_code.
- RFC 9110 and RFC 9111 the HTTP standards that define ETag If-None-Match Cache-Control and 304.
- Browsers httpx and requests which follow redirects and handle cached responses. httpx does not follow redirects unless you turn it on.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Permanent redirects keep search rankings and bookmarks working during a URL migration.
- 304 responses save bandwidth and latency for data that has not changed.
- Every browser and HTTP client understands these codes with no special handling.

### 8.2 Limitations

- ETag and 304 support adds some work compared to always sending full data.
- A wrong 301 is hard to undo because browsers and search engines cache it.
- Clients do not all treat 301 and 302 the same for POST requests. Use 307 or 308 when the method must be kept.

### 8.3 Alternatives to consider

For simple cases a Cache-Control header with a max-age may be enough. The client then reuses its copy for that many seconds without asking the server at all.

---

## 9. Best Practices

- Reserve 301 or 308 for URLs that have moved for good.
- Use 307 or 308 rather than 302 or 301 when a non GET request is being redirected.
- Add ETag and 304 support for endpoints whose data changes rarely compared with how often clients poll them.
- Always send ETag values in double quotes and include the ETag again on the 304 response.

---

## 10. Real Company Usage

GitHub's REST API returns an ETag on most responses and replies 304 to a matching If-None-Match. Its docs say those 304 replies do not use up the rate limit.

Google Search Central documentation recommends permanent server side redirects such as 301 or 308 when a page moves to a new URL.

Mobile apps and CDNs use ETag revalidation to avoid downloading large static files again on every launch.

---

## 11. Hands-on Project

This project runs the ETag config endpoint with TestClient. It makes a first call then a conditional call with the saved ETag and then a call after the data changes.

```python
import hashlib
import json

from fastapi import FastAPI, Request, Response
from fastapi.testclient import TestClient

app = FastAPI()

current_data = {"theme": "light", "max_upload_mb": 10}


def make_etag(data: dict) -> str:
    body = json.dumps(data, sort_keys=True).encode()
    return '"' + hashlib.sha256(body).hexdigest()[:16] + '"'


@app.get("/config")
def get_config(request: Request, response: Response):
    etag = make_etag(current_data)
    if request.headers.get("if-none-match") == etag:
        return Response(status_code=304, headers={"ETag": etag})
    response.headers["ETag"] = etag
    response.headers["Cache-Control"] = "no-cache"
    return current_data


client = TestClient(app)

first = client.get("/config")
saved_etag = first.headers["etag"]
print("first", first.status_code, first.json())

second = client.get("/config", headers={"If-None-Match": saved_etag})
print("second", second.status_code, repr(second.content), second.headers["etag"] == saved_etag)

current_data["max_upload_mb"] = 25
third = client.get("/config", headers={"If-None-Match": saved_etag})
print("third", third.status_code, third.json(), third.headers["etag"] != saved_etag)
```

Expected output. The second call gets 304 with an empty body. After the data changes the old ETag no longer matches so the third call gets fresh data with a new ETag:

```text
first 200 {'theme': 'light', 'max_upload_mb': 10}
second 304 b'' True
third 200 {'theme': 'light', 'max_upload_mb': 25} True
```

---

## 12. Production Tips & Debugging

- If clients keep downloading unchanged data check that your ETag is stable for the same content and changes when the content changes.
- Test 301 redirects carefully before deploying since browsers and search engines cache them for a long time.
- Log the share of 304 responses to see how much bandwidth caching saves.
- If a redirect loops check that the target URL does not redirect back to the original.

> **Common mistake**
> 
> Building an ETag from something that changes on every request such as the current time. The tag never matches so clients never get a 304.

---

## 13. Summary

3xx status codes send clients to a new location or confirm that their cached copy is still valid.

- 301 and 308 handle permanent moves. 302 303 and 307 handle temporary ones and 307 and 308 keep the method.
- 304 paired with an ETag saves bandwidth for data that has not changed.
- The next topic covers 4xx Responses the family of codes for client side errors.

