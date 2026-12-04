# Client Information

*AI Engineer › FastAPI › Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/client-information

Knowing who is making a request such as their IP address and their browser matters for logging rate limiting and security. This topic covers reading that client information correctly.

There is a catch. When an app sits behind a reverse proxy or load balancer the direct connection comes from the proxy so the app sees the proxy address and not the real visitor.

![request.client giving IP and port used for logging and rate limiting](../images/client-information/1786056088269-741096795.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team added IP based rate limiting to an OTP endpoint and found that every request seemed to come from the same address. That address was their own load balancer. They switched to reading the leftmost value of X-Forwarded-For and the limit started working. A week later an attacker bypassed it by sending a fake X-Forwarded-For header with a new IP on every request. The final fix was to trust the header only from the load balancer and read the address that the load balancer itself added.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Behind a reverse proxy or load balancer the direct connection info an app sees is the proxy and not the real client. Any logic that uses it naively such as rate limits audit logs or country checks breaks. Reading the forwarded header carelessly opens a different hole because clients can fake it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding both request.client and forwarded headers is necessary to correctly identify the real client behind common infrastructure setups.

---

## 2. Core Concepts

### 2.1 request.client for direct connections

request.client is a small object with host and port for whoever opened the TCP connection to the server. It is accurate only when nothing sits in front of the app. It can also be None in some test or non HTTP setups so check before using it.

### 2.2 The proxy problem

Behind a reverse proxy such as Nginx or a cloud load balancer request.client shows the proxy address because the proxy is what connected to the app server.

### 2.3 X-Forwarded-For

A reverse proxy adds the address it received the request from to the X-Forwarded-For header. If the header already exists it appends to the end. So the value is a comma separated list where the rightmost entry was added by the proxy closest to your app and the leftmost entry is whatever the original client claimed.

### 2.4 Trusting forwarded headers carefully

Any client can send its own X-Forwarded-For header with any value. The proxy keeps that fake value and appends the real address after it. So the leftmost entry is not safe for rate limits or security. Read from the right and skip only the addresses of proxies you control. Uvicorn does this for you when you pass --forwarded-allow-ips with your proxy addresses. Its --proxy-headers option is on by default and only trusts 127.0.0.1 unless you change it.

| Setup | Correct Source of Real Client IP |
|---|---|
| No reverse proxy | request.client.host |
| Behind a reverse proxy | Rightmost X-Forwarded-For entry that is not one of your trusted proxies |
| Uvicorn with --forwarded-allow-ips set to the proxy | request.client.host which Uvicorn has already corrected |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow finding the real client IP**
> 
> - Find out whether the app sits behind a reverse proxy or load balancer and note its addresses.
> - If there is no proxy request.client.host is accurate.
> - If there is one tell Uvicorn to trust only those addresses or check the peer address yourself before reading X-Forwarded-For.
> - Take the rightmost entry that is not a trusted proxy and use it for logging rate limiting or security decisions.

![The real client going through a reverse proxy request.client showing the proxy instead of the real client](../images/client-information/1786056090831-255434938.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A correctly configured reverse proxy appends the address it saw to X-Forwarded-For so the app behind it can recover the real client IP. The app should accept that header only when the connection itself comes from the proxy.

![A reverse proxy setting X-Forwarded-For the app reading it to recover the real client IP](../images/client-information/1786056092512-816630862.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint returns request.client.host port and the User-Agent header. The client argument of TestClient sets the address the app sees so you can imitate a visitor without a network. TestClient runs the app inside the same Python process and the Testing module covers it in depth.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/whoami")
def whoami(request: Request):
    host = request.client.host if request.client else "unknown"
    port = request.client.port if request.client else None
    return {"ip": host, "port": port, "user_agent": request.headers.get("user-agent")}

client = TestClient(app, client=("49.36.10.7", 52814))
print(client.get("/whoami").json())

# {'ip': '49.36.10.7', 'port': 52814, 'user_agent': 'testclient'}
```

### 5.2 A slightly bigger example

The common naive version reads the leftmost X-Forwarded-For value. The first two calls look fine. In the third call the client sent its own fake header with 1.2.3.4 and the proxy appended the real address after it. The naive code believes the fake one.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/whoami")
def whoami(request: Request):
    forwarded_for = request.headers.get("x-forwarded-for")
    if forwarded_for:
        return {"ip": forwarded_for.split(",")[0].strip(), "source": "x-forwarded-for"}
    return {"ip": request.client.host, "source": "request.client"}

direct = TestClient(app, client=("49.36.10.7", 52814))
print(direct.get("/whoami").json())

via_proxy = TestClient(app, client=("10.0.0.2", 40000))
print(via_proxy.get("/whoami", headers={"X-Forwarded-For": "49.36.10.7"}).json())

print(via_proxy.get("/whoami", headers={"X-Forwarded-For": "1.2.3.4, 49.36.10.7"}).json())

# {'ip': '49.36.10.7', 'source': 'request.client'}
# {'ip': '49.36.10.7', 'source': 'x-forwarded-for'}
# {'ip': '1.2.3.4', 'source': 'x-forwarded-for'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Cloud load balancers such as AWS Application Load Balancer append the client address to X-Forwarded-For before forwarding the request. AWS documents that the last address in the list is the one the load balancer saw. A safe setup lets only the load balancer reach the app server through security groups or a private network and tells the app to trust X-Forwarded-For only from the load balancer addresses.

---

## 6. Code Implementation

A helper that trusts X-Forwarded-For only when the connection comes from a known proxy. It walks the list from the right and returns the first address that is not one of your own proxies. A direct visitor cannot fake an address and a fake value added before the real one is ignored.

```python
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient

app = FastAPI()

TRUSTED_PROXIES = {"10.0.0.2", "10.0.0.3"}

def real_client_ip(request: Request) -> str:
    peer = request.client.host if request.client else "unknown"
    if peer not in TRUSTED_PROXIES:
        return peer
    forwarded_for = request.headers.get("x-forwarded-for", "")
    hops = [ip.strip() for ip in forwarded_for.split(",") if ip.strip()]
    for ip in reversed(hops):
        if ip not in TRUSTED_PROXIES:
            return ip
    return peer

@app.get("/whoami")
def whoami(request: Request):
    return {"client_ip": real_client_ip(request), "user_agent": request.headers.get("user-agent")}

direct = TestClient(app, client=("49.36.10.7", 52814))
print(direct.get("/whoami", headers={"X-Forwarded-For": "1.2.3.4"}).json())

proxy = TestClient(app, client=("10.0.0.2", 40000))
print(proxy.get("/whoami", headers={"X-Forwarded-For": "1.2.3.4, 49.36.10.7"}).json())
print(proxy.get("/whoami", headers={"X-Forwarded-For": "49.36.10.7, 10.0.0.3"}).json())

# {'client_ip': '49.36.10.7', 'user_agent': 'testclient'}
# {'client_ip': '49.36.10.7', 'user_agent': 'testclient'}
# {'client_ip': '49.36.10.7', 'user_agent': 'testclient'}
```

---

## 7. Libraries & Ecosystem

- Starlette Request providing both client and headers for resolving client information.
- Uvicorn ProxyHeadersMiddleware which rewrites request.client and the URL scheme from X-Forwarded-For and X-Forwarded-Proto for trusted proxies. It is controlled by --proxy-headers and --forwarded-allow-ips.
- Reverse proxies and load balancers like Nginx or cloud load balancers which set X-Forwarded-For. Nginx real_ip module can also do the correction on the proxy side.
- Rate limiting libraries such as slowapi which use the resolved client IP as their key by default.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Correctly identifying the real client enables accurate logging rate limiting and security decisions.
- Handling both the direct and proxied cases makes the same code work correctly across different deployment setups.
- Reading User-Agent alongside IP gives useful additional context about the client.

### 8.2 Limitations

- X-Forwarded-For can be spoofed by any client so it is safe only when read from the right and only from trusted proxies.
- Multiple proxies in a chain each append an address so you must know how many of them are yours.
- IP based identification is unreliable for users behind shared or changing IPs such as mobile networks with carrier grade NAT where thousands of users can share one address.

### 8.3 Alternatives to consider

For reliable client identification beyond IP address an authenticated user id or API key is a much stronger and more precise signal. Many APIs rate limit by API key or user id and use the IP only as a backup for anonymous traffic.

---

## 9. Best Practices

- Only trust X-Forwarded-For when the direct connection comes from a proxy you control.
- Take the rightmost address that is not one of your own proxies. Never use the leftmost value for rate limits or security.
- Prefer Uvicorn --forwarded-allow-ips with your proxy addresses over writing your own parsing code.
- Prefer authenticated identity over raw IP address for anything security sensitive when authentication is available.

---

## 10. Real Company Usage

AWS Elastic Load Balancing documentation describes how the load balancer appends the client address to X-Forwarded-For and which entry to trust.

Uvicorn ships ProxyHeadersMiddleware and the --forwarded-allow-ips setting so FastAPI apps behind a proxy can see real client addresses.

The MDN reference for X-Forwarded-For warns that the leftmost value can be forged and recommends reading from the right for security decisions.

---

## 11. Hands-on Project

This project builds an OTP endpoint with a per IP limit of three requests. It is wrapped in Uvicorn ProxyHeadersMiddleware which is what uvicorn --forwarded-allow-ips 10.0.0.2 sets up when you start the server. The tests imitate a load balancer at 10.0.0.2 and an attacker who reaches the server directly.

```python
from collections import Counter
from fastapi import FastAPI, HTTPException, Request
from fastapi.testclient import TestClient
from uvicorn.middleware.proxy_headers import ProxyHeadersMiddleware

app = FastAPI()
hits: Counter[str] = Counter()
LIMIT = 3

@app.get("/otp")
def send_otp(request: Request):
    ip = request.client.host if request.client else "unknown"
    hits[ip] += 1
    if hits[ip] > LIMIT:
        raise HTTPException(status_code=429, detail=f"Too many OTP requests from {ip}")
    return {"ip": ip, "scheme": request.url.scheme, "count": hits[ip]}

proxied_app = ProxyHeadersMiddleware(app, trusted_hosts=["10.0.0.2"])

load_balancer = TestClient(proxied_app, client=("10.0.0.2", 40000))
print(load_balancer.get("/otp", headers={"X-Forwarded-For": "49.36.10.7", "X-Forwarded-Proto": "https"}).json())
print(load_balancer.get("/otp", headers={"X-Forwarded-For": "103.21.58.9", "X-Forwarded-Proto": "https"}).json())

for fake in ["1.1.1.1", "2.2.2.2", "3.3.3.3"]:
    r = load_balancer.get("/otp", headers={"X-Forwarded-For": f"{fake}, 49.36.10.7", "X-Forwarded-Proto": "https"})
    print(r.status_code, r.json())

attacker = TestClient(proxied_app, client=("203.0.113.50", 51000))
print(attacker.get("/otp", headers={"X-Forwarded-For": "8.8.8.8"}).json())

# {'ip': '49.36.10.7', 'scheme': 'https', 'count': 1}
# {'ip': '103.21.58.9', 'scheme': 'https', 'count': 1}
# 200 {'ip': '49.36.10.7', 'scheme': 'https', 'count': 2}
# 200 {'ip': '49.36.10.7', 'scheme': 'https', 'count': 3}
# 429 {'detail': 'Too many OTP requests from 49.36.10.7'}
# {'ip': '203.0.113.50', 'scheme': 'http', 'count': 1}
```

Two real visitors behind the load balancer get their own counts and the scheme is https from X-Forwarded-Proto. Then one visitor sends three requests with a different fake address each time. The middleware ignores the fake left part so the counter keeps rising for 49.36.10.7 and the fourth request gets 429. The attacker who connects directly is not a trusted proxy so the fake 8.8.8.8 header is ignored and the real address is used.

---

## 12. Production Tips & Debugging

- If IP based logic behaves oddly in production check whether the app sits behind a reverse proxy that was not accounted for.
- If request.client still shows the proxy address check that --forwarded-allow-ips includes the proxy address the app actually sees.
- Do not set --forwarded-allow-ips to * unless nothing except your proxy can reach the app server.
- Log both the raw request.client and the forwarded header during debugging to see the full picture.

> **Common mistake**
> 
> Taking the leftmost value of X-Forwarded-For as the client IP. Any client can put a fake address there so rate limits and IP blocks are bypassed by changing one header.

---

## 13. Summary

Correctly resolving client information means knowing whether request.client or a forwarded header reflects the real client and trusting the header only from your own proxies.

- Behind a reverse proxy the rightmost X-Forwarded-For entry that is not a trusted proxy gives the real client IP.
- Uvicorn can do this for you through --forwarded-allow-ips so request.client is already correct.
- This completes Module 12. The next module covers File Handling which is about uploading and serving files through FastAPI.

