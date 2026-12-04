# GZip Middleware

*AI Engineer › FastAPI › Middleware* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/gzip-middleware

Large responses take longer to transfer over the network than they need to. GZipMiddleware compresses responses before sending them so far fewer bytes travel to the client.

It is a one line addition that can cut bandwidth a lot for large JSON payloads. JSON compresses very well because the same keys repeat in every object. A list of products often shrinks to a fifth of its size or less.

![A large JSON response passed through GZipMiddleware compressed before sending](../images/gzip-middleware/1786057080123-485466729.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team noticed a list endpoint returning several hundred items was slow to load on mobile data connections because the raw JSON payload was large. Adding GZipMiddleware compressed that same response and cut the bytes transferred by more than 80 percent. No endpoint code changed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Large uncompressed JSON responses waste bandwidth and slow down users on slower connections such as 4G in a moving train. Many of those users also pay for mobile data by the GB.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> GZipMiddleware compresses responses for any client that says it accepts gzip. The endpoint code stays the same.

---

## 2. Core Concepts

### 2.1 Transparent compression

The client sends Accept-Encoding: gzip to say it can decompress gzip. GZipMiddleware then compresses the body and adds Content-Encoding: gzip and Vary: Accept-Encoding to the response. Browsers and libraries like httpx and requests decompress it automatically. A client that does not send the header gets the normal uncompressed body.

### 2.2 minimum_size threshold

minimum_size (500 bytes by default) skips responses smaller than that. For a tiny body the gzip header and the CPU time cost more than they save.

### 2.3 CPU versus bandwidth tradeoff

Compression costs server CPU time in exchange for fewer bytes on the network. compresslevel goes from 1 (fastest) to 9 (smallest output) and Starlette defaults to 9. A middle value such as 5 or 6 usually gives almost the same size for much less CPU on large responses.

### 2.4 Which content types are compressed

Text based bodies such as JSON HTML CSS and JavaScript compress well. Recent Starlette versions skip content types that are already compressed or streamed live such as JPEG and PNG images video ZIP files and text/event-stream so a server sent events stream is not held back by compression.

| Situation | GZipMiddleware Behaviour |
|---|---|
| Client does not send Accept-Encoding: gzip | Sent uncompressed |
| Body smaller than minimum_size | Sent uncompressed to avoid overhead |
| Body at least minimum_size and a text type | Compressed with Content-Encoding: gzip |
| Already compressed type such as an image | Skipped in recent Starlette versions |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using GZipMiddleware**
> 
> - Add GZipMiddleware to the application with a sensible minimum_size and compresslevel.
> - A client request arrives with Accept-Encoding: gzip.
> - Responses at or above the size threshold are compressed and marked with Content-Encoding: gzip.
> - The client decompresses automatically with no extra code on either side.

![A client indicating gzip support the server compressing the client decompressing automatically](../images/gzip-middleware/1786057084412-137160679.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

minimum_size decides which responses are worth compressing and which are small enough to send as they are.

![Response size below minimum_size sent as is above minimum_size compressed automatically](../images/gzip-middleware/1786057082623-454226377.png)

---

## 5. Examples

### 5.1 A simple example

Adding GZipMiddleware with its defaults to an app that returns a product list. The test client shows the size on the wire and after decompression.

```python
from fastapi import FastAPI
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(GZipMiddleware)

@app.get("/products")
def list_products():
    return {"products": [{"id": i, "name": f"product-{i}"} for i in range(200)]}

client = TestClient(app)
r = client.get("/products", headers={"Accept-Encoding": "gzip"})
print("Content-Encoding:", r.headers.get("content-encoding"))
print("Vary:", r.headers.get("vary"))
print("bytes on the wire:", r.num_bytes_downloaded)
print("bytes after decompressing:", len(r.content))
```

Output:

```text
Content-Encoding: gzip
Vary: Accept-Encoding
bytes on the wire: 998
bytes after decompressing: 6194
```

### 5.2 A slightly bigger example

Raising minimum_size to 1000 and lowering compresslevel to 6 for an API that has many tiny health check responses and a few larger reports.

```python
from fastapi import FastAPI
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(GZipMiddleware, minimum_size=1000, compresslevel=6)

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/report")
def report():
    return {"rows": [{"day": d, "orders": d * 13} for d in range(1, 101)]}

client = TestClient(app)
for path in ["/health", "/report"]:
    r = client.get(path, headers={"Accept-Encoding": "gzip"})
    print(path, len(r.content), "bytes ->", r.headers.get("content-encoding", "not compressed"))
```

Output:

```text
/health 15 bytes -> not compressed
/report 2419 bytes -> gzip
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team serving large analytics exports through its API added GZipMiddleware and measured a big drop in average transfer time for those endpoints. Its many small status check endpoints stayed unchanged because their bodies were below minimum_size. When the team later put the API behind a CDN that compressed responses it checked the response headers to make sure the work was not being done twice.

---

## 6. Code Implementation

An application with GZip compression for responses of 1000 bytes or more at a moderate compression level.

```python
from fastapi import FastAPI
from fastapi.middleware.gzip import GZipMiddleware

app = FastAPI()

app.add_middleware(GZipMiddleware, minimum_size=1000, compresslevel=6)

@app.get("/large-dataset")
def get_large_dataset():
    return {"items": [{"id": i, "value": f"item-{i}"} for i in range(5000)]}
```

---

## 7. Libraries & Ecosystem

- Starlette which provides the GZipMiddleware class that FastAPI re-exports as fastapi.middleware.gzip.
- The HTTP Accept-Encoding and Content-Encoding headers which the client and server use to agree on compression.
- Reverse proxies and CDNs such as Nginx and Cloudflare which can compress responses at the edge and often also support Brotli.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reduces bandwidth and transfer time with one line of setup.
- Works without any change on the client side.
- minimum_size avoids wasting effort on small responses.

### 8.2 Limitations

- Compression uses server CPU time and the default level 9 is the slowest setting.
- Images video and ZIP files are already compressed and gain nothing.
- If a reverse proxy or CDN already compresses responses doing it in the app as well is wasted work.
- Compressing secret values such as CSRF tokens in the same response as text an attacker controls can leak data through response size (the BREACH attack). Keep such secrets out of compressed responses that echo user input.

### 8.3 Alternatives to consider

If a reverse proxy or CDN already compresses responses you can leave GZipMiddleware out of the app and let the edge do it. Nginx's gzip module and Cloudflare compress responses automatically and can use Brotli which is often smaller than gzip.

---

## 9. Best Practices

- Set minimum_size so tiny responses skip compression. 500 to 1000 bytes is a common range.
- Consider a compresslevel of 5 or 6 for large responses to save CPU.
- Check whether an upstream proxy already compresses responses and measure the before and after sizes for your real traffic.

---

## 10. Real Company Usage

FastAPI's documentation lists GZipMiddleware as one of its built in middleware with minimum_size and compresslevel options.

Nginx's gzip directive and Cloudflare's automatic compression are common choices for doing this at the edge instead of inside the app.

Mobile focused APIs care about compression most because each saved KB is faster loading and less data used on a phone plan.

---

## 11. Hands-on Project

Here is the large dataset endpoint measured with and without gzip. The test client sends Accept-Encoding: identity to ask for no compression and then gzip to ask for it.

```python
from fastapi import FastAPI
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(GZipMiddleware, minimum_size=1000, compresslevel=6)

@app.get("/large-dataset")
def get_large_dataset():
    return {"items": [{"id": i, "value": f"item-{i}"} for i in range(5000)]}

client = TestClient(app)

plain = client.get("/large-dataset", headers={"Accept-Encoding": "identity"})
zipped = client.get("/large-dataset", headers={"Accept-Encoding": "gzip"})

print("without gzip:", plain.num_bytes_downloaded, "bytes", plain.headers.get("content-encoding"))
print("with gzip:   ", zipped.num_bytes_downloaded, "bytes", zipped.headers.get("content-encoding"))
print("same JSON after decompressing:", plain.json() == zipped.json())
print(f"saved {1 - zipped.num_bytes_downloaded / plain.num_bytes_downloaded:.0%} of the transfer")
```

num_bytes_downloaded is the size that really travelled while r.json() works on the decompressed body. Expected output:

```text
without gzip: 157791 bytes None
with gzip:    25227 bytes gzip
same JSON after decompressing: True
saved 84% of the transfer
```

Try compresslevel=1 and compresslevel=9 and compare the byte counts. The difference is small while the CPU cost of level 9 is much higher.

---

## 12. Production Tips & Debugging

- If compression does not apply confirm the client sends Accept-Encoding: gzip and the body is larger than minimum_size.
- Look at the Content-Encoding header in browser DevTools or with curl --compressed -v to see what really happened.
- Measure CPU use under load before assuming compression is free.

> **Common mistake**
> 
> Adding GZipMiddleware without checking whether an upstream reverse proxy or CDN already compresses responses. The app spends CPU on work the edge would have done anyway.

---

## 13. Summary

GZipMiddleware compresses responses for clients that accept gzip and reduces bandwidth and transfer time with minimal setup.

- minimum_size avoids compression overhead on small responses and compresslevel trades CPU for size.
- Check for compression at the reverse proxy or CDN before adding it in the app too.
- The next topic covers HTTPS Redirect which pushes every request onto a secure connection.

