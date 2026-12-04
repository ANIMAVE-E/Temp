# Rate Limiting

*AI Engineer › FastAPI › Performance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/rate-limiting-3

Every earlier topic in this Performance module helped one server handle more traffic. Rate limiting works from the other side. It caps how many requests a single client can send in a period of time so that one noisy client cannot slow down the API for everyone else.

When a client crosses its limit the server answers with 429 Too Many Requests from the earlier Status Codes module. A good limiter also sends a Retry-After header so the client knows exactly how many seconds to wait before trying again.

![A client making many requests a rate limiter counting them excess requests rejected with 429](../images/rate-limiting-3/1786061476978-799732344.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Think of a food delivery app in Bengaluru that exposes a public menu API to partner restaurants. One partner wrote a sync script with a bug in its retry loop. The script sent about 2,000 requests per second for twenty minutes and the shared PostgreSQL database slowed down for every customer placing orders. A per API key limit of 100 requests per minute would have rejected almost all of that traffic at the door with a cheap 429. The database would never have seen it and the partner would have found the bug from the 429 errors in their own logs.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An API is a shared resource. Without a cap on request volume one client can use up database connections and CPU meant for everyone. The client does not need to be malicious. A retry loop without backoff or a cron job scheduled every second by mistake does the same damage as an attack.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Rate limiting gives each client a fair share of capacity. It protects the database and paid upstream services such as LLM APIs from overload. It also gives you a clean way to sell higher limits on paid plans.

---

## 2. Core Concepts

### 2.1 Fixed window versus sliding window

A fixed window counter splits time into blocks such as 10:00:00 to 10:00:59 and counts requests in the current block. It needs only one counter per client so it is cheap. Its weakness is the boundary. With a limit of 100 per minute a client can send 100 requests at 10:00:59 and another 100 at 10:01:00. That is 200 requests in two seconds even though each window looks fine on its own.

A sliding window looks back exactly one window length from the current moment. It counts every request in the last 60 seconds no matter which clock minute it fell in. This removes the boundary burst. The exact version stores a timestamp per request so it uses more memory. Many production systems use an approximation that blends the current and previous fixed window counts.

A third common algorithm is the token bucket. Each client has a bucket that refills at a steady rate such as 10 tokens per second up to a maximum such as 50. Every request spends one token. This allows short bursts up to the bucket size while keeping the long run average fixed.

### 2.2 Identifying the client to limit

A limiter needs a key that identifies who is calling. An API key or a logged in user id is the most reliable choice because it is tied to an account. The client IP address from the earlier Client Information topic works for anonymous traffic. Behind a reverse proxy every request seems to come from the proxy IP unless the server reads the forwarded headers correctly. The Nginx topic later in the next module shows how to set that up. Remember that many users in one office or on one mobile carrier can share a single public IP so IP based limits should be generous.

### 2.3 Returning 429 with Retry-After

When a client crosses the limit return status 429 with a Retry-After header holding the number of seconds until the window resets. Many public APIs also send headers such as X-RateLimit-Limit and X-RateLimit-Remaining on successful responses so well behaved clients can slow down before they hit the wall. There is also an IETF draft that defines standard RateLimit header fields but the X-RateLimit style is still the most common in practice.

### 2.4 Redis as the counting store

A counter kept in a Python dictionary lives inside one worker process. Production FastAPI apps run several workers and often several servers so each would keep its own count and a client could get several times the intended limit. Redis from the earlier Caching module solves this. Every worker talks to the same Redis and the INCR command increases a counter atomically. Pairing INCR with EXPIRE makes the key delete itself when the window ends.

| Algorithm | How it counts | Strength | Weakness |
|---|---|---|---|
| Fixed window | One counter per client per clock window | Very cheap and simple | Allows up to double the limit around a window boundary |
| Sliding window log | Stores each request timestamp from the last window | Exact and no boundary burst | Memory grows with the limit |
| Sliding window counter | Weights the previous window count by how much of it overlaps | Close to exact with two counters | An approximation not an exact count |
| Token bucket | Tokens refill at a fixed rate and each request spends one | Allows controlled bursts | Two values to tune per client |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow implementing rate limiting**
> 
> - Choose a key for the client such as the X-API-Key header or the user id.
> - On each request run INCR on a Redis key built from that client key. Set an expiry of one window only when the key is new.
> - If the new count is above the limit raise a 429 error and read the key TTL to fill Retry-After.
> - If the count is within the limit let the request through and add X-RateLimit-Remaining to the response.

![A fixed window being simple but genuinely bursting at boundaries a sliding window being genuinely smoother and more accurate](../images/rate-limiting-3/1786061479040-482050448.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The limiter sits in front of the expensive work. A rejected request costs one Redis round trip of well under a millisecond on the same network while an accepted one goes on to the database. That is why a limiter protects the database even during a flood. Redis is shared by every worker and every server so the limit holds no matter which instance serves a request.

![Rate limiting protecting the database from overload keeping the service genuinely fair across clients](../images/rate-limiting-3/1786061480724-356053820.png)

---

## 5. Examples

### 5.1 A simple example

This fixed window counter runs in plain Python with no server. It passes fake timestamps in seconds so you can see the boundary problem. The limit is 3 requests per 60 second window.

```python
from collections import defaultdict

LIMIT = 3
WINDOW = 60
counters = defaultdict(int)

def allow_fixed(client: str, now: float) -> bool:
    window_id = int(now // WINDOW)
    key = (client, window_id)
    counters[key] += 1
    return counters[key] <= LIMIT

for t in [57, 58, 59, 60, 61, 62, 63]:
    print(t, allow_fixed("key-abc", t))
```

```text
57 True
58 True
59 True
60 True
61 True
62 True
63 False
```

Six requests got through between second 57 and second 62 even though the limit is 3 per minute. Requests at 57 to 59 belong to the first window and requests at 60 to 62 belong to the second window so each counter only reached 3.

### 5.2 A slightly bigger example

The sliding window log below keeps the timestamps of recent requests per client in a deque. It drops timestamps older than 60 seconds and then checks how many remain. The same timeline now behaves correctly.

```python
from collections import defaultdict, deque

LIMIT = 3
WINDOW = 60
history = defaultdict(deque)

def allow_sliding(client: str, now: float) -> bool:
    q = history[client]
    while q and q[0] <= now - WINDOW:
        q.popleft()
    if len(q) >= LIMIT:
        return False
    q.append(now)
    return True

for t in [57, 58, 59, 60, 61, 62, 63, 117, 118]:
    print(t, allow_sliding("key-abc", t))
```

```text
57 True
58 True
59 True
60 False
61 False
62 False
63 False
117 True
118 True
```

Only 3 requests pass in any 60 second span. At second 117 the request from second 57 has left the window so a new slot opens. Note that rejected requests are not stored here. Some designs do count them so that a client who keeps hammering stays blocked.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> GitHub publishes its REST API limits openly. Unauthenticated requests get 60 per hour per IP address and authenticated users get 5,000 per hour. Every response carries x-ratelimit-limit and x-ratelimit-remaining and x-ratelimit-reset headers so clients can pace themselves. Stripe has also written publicly about using token bucket limiters backed by Redis to protect its API. The pattern is the same one this lesson builds with tiered limits per API key.

---

## 6. Code Implementation

This dependency uses a fixed window in Redis. INCR runs first so that two parallel requests can never both read an old count and slip through. The pipeline sends INCR and EXPIRE and TTL together in one transaction. The nx=True option sets the expiry only when the key is new so later requests do not keep pushing the reset time forward. It needs Redis server 7 or newer and the redis Python package.

```python
import redis
from fastapi import FastAPI, Depends, HTTPException, Header, Response

app = FastAPI()
cache = redis.Redis(host="localhost", port=6379, decode_responses=True)

RATE_LIMIT = 100
WINDOW_SECONDS = 60

def rate_limiter(response: Response, x_api_key: str = Header()):
    key = f"rate_limit:{x_api_key}"
    pipe = cache.pipeline()
    pipe.incr(key)
    pipe.expire(key, WINDOW_SECONDS, nx=True)
    pipe.ttl(key)
    count, _, ttl = pipe.execute()
    if count > RATE_LIMIT:
        raise HTTPException(
            status_code=429,
            detail="Rate limit exceeded",
            headers={"Retry-After": str(max(ttl, 1))},
        )
    response.headers["X-RateLimit-Limit"] = str(RATE_LIMIT)
    response.headers["X-RateLimit-Remaining"] = str(RATE_LIMIT - count)

@app.get("/data", dependencies=[Depends(rate_limiter)])
def get_data():
    return {"data": "some value"}
```

The dependency receives the Response object so it can add rate limit headers to successful responses. A 429 is raised as an HTTPException with the Retry-After header taken from the key TTL. max(ttl, 1) guards against a value of 0 or less in the moment the key is expiring.

---

## 7. Libraries & Ecosystem

- redis-py the official Redis client for Python. Its redis.asyncio module gives the same commands for async endpoints.
- slowapi a popular FastAPI and Starlette adaptation of Flask-Limiter that adds limits with a decorator such as @limiter.limit("5/minute").
- limits the library under slowapi that implements fixed window and moving window and sliding window counter strategies over memory or Redis or Memcached.
- fastapi-limiter a small Redis based dependency for FastAPI.
- API gateways and proxies such as Nginx limit_req and AWS API Gateway usage plans and Cloudflare rate limiting rules can enforce limits before traffic reaches Python.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Protects shared resources such as the database and paid LLM calls from one misbehaving client.
- Keeps service fair so a single heavy user cannot crowd out everyone else.
- A 429 with Retry-After tells clients exactly when to retry instead of leaving them to guess.
- Limits per API key make pricing tiers easy to enforce.

### 8.2 Limitations

- A fixed window can let through up to twice the limit around a window boundary as example 5.1 showed.
- Every request now needs a Redis round trip so Redis becomes a dependency on the hot path. Decide whether to fail open or fail closed if Redis is down.
- IP based limits can block many innocent users who share one public IP through an office network or mobile carrier.
- Choosing the right number needs real traffic data. A limit that is too low hurts paying customers.

### 8.3 Alternatives to consider

You can enforce limits outside the application. Nginx has the limit_req module and managed API gateways have usage plans. This keeps abusive traffic away from Python entirely. Many teams use both. A coarse IP limit sits at the edge and a precise per API key or per plan limit sits in the application where the user is known.

---

## 9. Best Practices

- Return 429 with a Retry-After value calculated from the real time left in the window.
- Increment first and then compare so that concurrent requests cannot race past the limit.
- Keep counters in Redis or another shared store whenever you run more than one worker.
- Prefer API key or user id as the limit key and use IP only for anonymous traffic.
- Log every 429 with the client key so you can spot buggy integrations and tune limits from data.

---

## 10. Real Company Usage

GitHub documents 5,000 requests per hour for authenticated REST API users and returns the remaining count in response headers on every call.

OpenAI and Anthropic limit their model APIs by requests per minute and tokens per minute per organisation. They raise those limits as an account moves up usage tiers and return 429 when a limit is crossed.

Cloudflare and Stripe have both published engineering blog posts on their rate limiters. Cloudflare describes a sliding window counter approach and Stripe describes token buckets kept in Redis.

---

## 11. Hands-on Project

Here is the same limiter with a limit of 5 requests per minute so it is easy to test. Save it as main.py and start Redis locally on port 6379. Docker users can run docker run -p 6379:6379 redis:7 for this.

```python
import redis
from fastapi import FastAPI, Depends, HTTPException, Header, Response

app = FastAPI()
cache = redis.Redis(host="localhost", port=6379, decode_responses=True)

RATE_LIMIT = 5
WINDOW_SECONDS = 60

def rate_limiter(response: Response, x_api_key: str = Header()):
    key = f"rate_limit:{x_api_key}"
    pipe = cache.pipeline()
    pipe.incr(key)
    pipe.expire(key, WINDOW_SECONDS, nx=True)
    pipe.ttl(key)
    count, _, ttl = pipe.execute()
    if count > RATE_LIMIT:
        raise HTTPException(
            status_code=429,
            detail="Rate limit exceeded",
            headers={"Retry-After": str(max(ttl, 1))},
        )
    response.headers["X-RateLimit-Limit"] = str(RATE_LIMIT)
    response.headers["X-RateLimit-Remaining"] = str(RATE_LIMIT - count)

@app.get("/data", dependencies=[Depends(rate_limiter)])
def get_data():
    return {"data": "some value"}
```

Now save this test as test_limit.py next to main.py and run it with python test_limit.py. It sends six requests with the same X-API-Key header through TestClient from the earlier Testing module.

```python
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)
for i in range(1, 7):
    r = client.get("/data", headers={"X-API-Key": "demo-key"})
    print(i, r.status_code, r.headers.get("x-ratelimit-remaining"), r.headers.get("retry-after"), r.json())
```

```text
1 200 4 None {'data': 'some value'}
2 200 3 None {'data': 'some value'}
3 200 2 None {'data': 'some value'}
4 200 1 None {'data': 'some value'}
5 200 0 None {'data': 'some value'}
6 429 None 60 {'detail': 'Rate limit exceeded'}
```

The first five calls succeed and the remaining count drops to 0. The sixth call gets 429 with Retry-After 60. If you run the script again within the minute every call returns 429 with a smaller Retry-After because the window has not reset yet. Clear the key with redis-cli del rate_limit:demo-key to start fresh.

---

## 12. Production Tips & Debugging

- If real customers get 429 often look at your logs to see whether one key or IP is responsible before raising the global limit.
- If every client seems to share one limit check that you are not keying on the proxy IP. Read the forwarded client IP only from a trusted proxy.
- If Retry-After shows -1 the key lost its expiry. Setting EXPIRE with nx=True in the same pipeline as INCR prevents this.
- Watch Redis latency and connection counts. A slow Redis slows every request that passes through the limiter.

> **Common mistake**
> 
> Keeping the counter in a Python dictionary while running several Uvicorn workers or servers behind a load balancer. Each process keeps its own count so a client with a limit of 100 can actually send 100 times the number of workers. Use Redis or another shared store for the count.

---

## 13. Summary

Rate limiting caps how many requests each client can make in a time window. It protects shared resources and keeps the API fair for every user.

- Fixed windows are cheap but allow boundary bursts. Sliding windows and token buckets smooth traffic better.
- Use INCR plus EXPIRE in Redis so the count is atomic and shared across workers.
- Always return 429 with a real Retry-After value.
- This completes Module 33. The next module covers Deployment and starts with Uvicorn the server that has run every example in this course.

