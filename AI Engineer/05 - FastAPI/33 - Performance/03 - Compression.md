# Compression

*AI Engineer › FastAPI › Performance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/compression-2

The Middleware module added GZipMiddleware in one line. This topic looks at compression as a performance decision. You will measure what it saves and what it costs and then choose the algorithm and level and size threshold on purpose.

Compression is never free. The server spends CPU time to send fewer bytes. For a 60 KB JSON list on a mobile network that trade is a big win. For a 15 byte health check it is pure overhead.

![A large response a compression algorithm chosen a smaller transfer with a real measured tradeoff](../images/compression-2/1786061415442-956766394.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An Indore team serving a delivery app turned on GZipMiddleware with minimum_size=1 so every response was compressed. CPU on their API servers rose and the busiest endpoints which returned tiny status objects got no smaller. Some actually got bigger. Raising minimum_size to 1000 bytes and lowering compresslevel from the default 9 to 6 kept the savings on large lists and brought CPU back down.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Compression trades CPU for bandwidth. Applied everywhere without numbers it can waste CPU on responses that do not shrink and slow down the very endpoints that are called most.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Pick compression settings from measurements. Know your typical response sizes and test the levels on your real payloads and skip what does not benefit.

---

## 2. Core Concepts

### 2.1 The real CPU-versus-bandwidth tradeoff

Higher levels search harder for repeated patterns so they produce smaller output and use more CPU. The gain shrinks at the top end. In the comparison below gzip level 9 is only about 7 percent smaller than level 6 yet takes several times longer.

### 2.2 gzip versus brotli

gzip works in every browser and HTTP client. Brotli is supported by all modern browsers and usually compresses text better at its high levels but those levels are very slow. Brotli is a common choice for static files compressed once at build time and served many times. Starlette has no built in brotli middleware so FastAPI apps either use a third party package such as brotli-asgi or let Nginx or a CDN do it.

### 2.3 When compression does not help

Tiny responses get bigger because gzip adds about 18 bytes of header and footer. Already compressed formats such as JPEG PNG MP4 and ZIP do not shrink. Recent Starlette versions skip common compressed content types such as image/jpeg by default through the exclude_content_types option.

### 2.4 Measuring the real actual impact

Compress your real responses and compare sizes and times as the examples below do. Then load test with compression on and off and watch CPU and p95 latency. Keep the setting that wins on your own traffic.

| Algorithm | Tradeoff |
|---|---|
| gzip level 1 to 6 | Fast with good savings. A sensible default for dynamic API responses |
| gzip level 9 | Slightly smaller and much slower. It is the GZipMiddleware default |
| brotli level 4 or 5 | Faster than gzip 6 with similar size in the test below |
| brotli level 11 | Smallest output and very slow. Best for static files compressed ahead of time |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing compression deliberately**
> 
> - Measure typical response sizes per endpoint.
> - Compress real payloads at a few levels and compare size and time.
> - Set minimum_size so small responses are skipped. Around 1000 bytes is a common starting point.
> - Set compresslevel lower than the default 9 unless measurements say otherwise.
> - Load test and compare CPU and latency with compression on and off before rolling out.

![Choosing an algorithm gzip being widely supported brotli often having a better ratio](../images/compression-2/1786061417374-165497089.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

More compression gives a smaller transfer for more CPU. Less compression saves CPU and sends more bytes. The right point depends on response size and client network speed and how busy your servers are.

![More compression meaning smaller transfer with more CPU cost less compression meaning less CPU with a larger transfer](../images/compression-2/1786061418989-964768190.png)

---

## 5. Examples

### 5.1 A simple example

Measure what gzip does to a large and a tiny JSON payload using the standard library.

```python
import gzip
import json

orders = [{"id": i, "status": "delivered", "city": "Pune", "amount": 499 + i} for i in range(500)]
raw = json.dumps(orders).encode()
small = json.dumps({"status": "ok"}).encode()

print("large raw:", len(raw), "bytes")
print("large gzip:", len(gzip.compress(raw, compresslevel=6)), "bytes")
print("small raw:", len(small), "bytes")
print("small gzip:", len(gzip.compress(small, compresslevel=6)), "bytes")
```

The output is large raw: 33390 bytes then large gzip: 2666 bytes then small raw: 16 bytes then small gzip: 36 bytes. The large list shrinks to about 8 percent of its size while the tiny one more than doubles.

### 5.2 A slightly bigger example

Compare gzip levels and brotli levels on the same 420 KB order list. Install brotli with pip install brotli first.

```python
import gzip
import json
import random
import time
import brotli

random.seed(7)
cities = ["Pune", "Indore", "Jaipur", "Kochi", "Surat", "Nagpur", "Bhopal", "Mysuru"]
orders = [{"order_id": 100000 + i, "city": random.choice(cities), "amount": round(random.uniform(99, 4999), 2), "items": random.randint(1, 9), "paid": random.random() > 0.2} for i in range(5000)]
payload = json.dumps(orders).encode()
print(f"raw: {len(payload)} bytes")

def measure(name, compress):
    start = time.perf_counter()
    for _ in range(10):
        out = compress(payload)
    ms = (time.perf_counter() - start) / 10 * 1000
    print(f"{name:10} {len(out):7} bytes  {len(out) / len(payload):6.1%}  {ms:6.1f} ms")

measure("gzip 1", lambda d: gzip.compress(d, compresslevel=1))
measure("gzip 6", lambda d: gzip.compress(d, compresslevel=6))
measure("gzip 9", lambda d: gzip.compress(d, compresslevel=9))
measure("brotli 4", lambda d: brotli.compress(d, quality=4))
measure("brotli 11", lambda d: brotli.compress(d, quality=11))
```

Sizes are fixed by the seed. Times depend on your machine. One run gave this.

```text
raw: 421990 bytes
gzip 1       66960 bytes   15.9%     1.1 ms
gzip 6       48324 bytes   11.5%     4.8 ms
gzip 9       45022 bytes   10.7%    25.1 ms
brotli 4     50913 bytes   12.1%     1.3 ms
brotli 11    38326 bytes    9.1%   399.4 ms
```

Brotli 11 gives the smallest output but takes about 400 ms which is far too slow to run on every request. gzip 6 is a good middle point for dynamic responses.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Cloudflare and other CDNs compress responses at the edge with gzip or brotli depending on what each browser supports. Nginx has a gzip module built in and a brotli module available. Many teams therefore leave compression to that layer and keep the Python workers free for application work.

---

## 6. Code Implementation

GZipMiddleware with a 1000 byte threshold and level 6. The client sends Accept-Encoding gzip and the script prints the encoding and length of each response.

```python
from fastapi import FastAPI
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(GZipMiddleware, minimum_size=1000, compresslevel=6)

@app.get("/large-report")
def get_large_report():
    return {"data": [{"id": i, "value": f"item-{i}"} for i in range(2000)]}

@app.get("/tiny-status")
def get_tiny_status():
    return {"status": "ok"}

client = TestClient(app)
for path in ["/large-report", "/tiny-status"]:
    response = client.get(path, headers={"Accept-Encoding": "gzip"})
    print(path, response.headers.get("content-encoding"), response.headers.get("content-length"))
```

The output is /large-report gzip 10117 then /tiny-status None 15. The large report went out compressed and the tiny status was sent as is because it is below minimum_size.

---

## 7. Libraries & Ecosystem

- fastapi.middleware.gzip.GZipMiddleware which is Starlette's middleware with minimum_size compresslevel and exclude_content_types options.
- The gzip module in the standard library and the brotli package for measuring sizes offline.
- Third party brotli middleware such as brotli-asgi when you need brotli inside the app.
- Nginx gzip and brotli modules and CDNs such as Cloudflare for compression outside Python.
- Load testing tools such as Locust or k6 for measuring CPU and latency impact.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Large JSON responses often shrink by 80 to 90 percent which helps users on slow mobile networks.
- minimum_size avoids wasting CPU on small responses.
- Choosing the level from measurements keeps CPU cost predictable.

### 8.2 Limitations

- Compressed formats such as images and video do not shrink.
- Every compressed response costs CPU on the server and a little on the client.
- Brotli is not built into Starlette and its high levels are too slow for per request use.
- Compressing secret values together with attacker controlled input can leak data through size differences as in the BREACH attack. Keep tokens out of compressed bodies that also echo user input.

### 8.3 Alternatives to consider

At high traffic move compression to Nginx or a CDN so app servers only run application code. For static assets compress them once at build time with brotli 11 and serve the precompressed files.

---

## 9. Best Practices

- Measure response sizes and compression cost before changing settings.
- Set minimum_size to skip small responses and lower compresslevel from the default 9.
- Do not compress the same response twice. If Nginx or a CDN compresses turn the middleware off.
- Recheck settings when response shapes or traffic change.

---

## 10. Real Company Usage

The Starlette documentation lists the GZipMiddleware options used here including the 500 byte default minimum_size and default compresslevel of 9.

Cloudflare documents automatic gzip and brotli compression at its edge for text responses.

The Nginx documentation describes gzip_min_length and gzip_comp_level which are the same two knobs as minimum_size and compresslevel in the middleware.

---

## 11. Hands-on Project

An app with three kinds of responses. A large product list and a tiny health check and a binary photo. The script measures the bytes actually sent with and without gzip. client.stream with iter_raw reads the body before decompression so you see the real wire size.

```python
import os
from fastapi import FastAPI, Response
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(GZipMiddleware, minimum_size=1000, compresslevel=6)

@app.get("/products")
def products():
    return [{"id": i, "name": f"Product {i}", "category": "kitchen", "price": 199 + i} for i in range(1000)]

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/photo")
def photo():
    return Response(content=os.urandom(50_000), media_type="image/jpeg")

client = TestClient(app)

def wire_size(path: str, encoding: str) -> tuple[str, int]:
    with client.stream("GET", path, headers={"Accept-Encoding": encoding}) as response:
        body = b"".join(response.iter_raw())
        return response.headers.get("content-encoding", "none"), len(body)

for path in ["/products", "/health", "/photo"]:
    plain = wire_size(path, "identity")[1]
    used, compressed = wire_size(path, "gzip")
    print(f"{path:10} plain {plain:6} bytes  sent {compressed:6} bytes  encoding {used}")
```

Run it and you should see the product list drop from 64980 to 7904 bytes while the health check and the photo go out unchanged. The photo is skipped because image/jpeg is in the default exclude list of recent Starlette versions and random bytes would not shrink anyway.

```text
/products  plain  64980 bytes  sent   7904 bytes  encoding gzip
/health    plain     15 bytes  sent     15 bytes  encoding none
/photo     plain  50000 bytes  sent  50000 bytes  encoding none
```

---

## 12. Production Tips & Debugging

- If CPU rises after enabling compression check minimum_size and compresslevel first.
- If responses are not compressed check that the client sent Accept-Encoding gzip and that the body is above minimum_size.
- If you see Content-Encoding gzip twice or garbled bodies something upstream is compressing again.

> **Common mistake**
> 
> Turning on compression for every response at the maximum level without measuring. Small hot endpoints get bigger and CPU rises while the bandwidth saved is tiny.

---

## 13. Summary

Compression trades CPU for bandwidth. Choose the algorithm and level and size threshold from measurements on your own responses.

- Skip small responses with minimum_size and use a level such as 6 instead of the default 9.
- Use brotli at high levels only for static files compressed ahead of time.
- The next topic covers Rate Limiting which protects an application from excessive request volume.

