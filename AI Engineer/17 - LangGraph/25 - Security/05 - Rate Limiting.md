# Rate Limiting

*AI Engineer › LangGraph › Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/rate-limiting-2

Module 22 already built a Redis-based rate limiter as a persistence technique. This topic revisits rate limiting as a security control. Limits are applied per authenticated user from the Authentication topic earlier in this module. The goal is to stop a single compromised or malicious account from abusing the graph or running up an unbounded LLM bill.

The Redis INCR and EXPIRE mechanism from Module 22 stays the same. What changes is intent and placement. The limiter sits right after authentication and authorization and before the graph runs. For an LLM product it also limits tokens and not just requests because tokens are what you pay for. OWASP's Top 10 for LLM Applications names this risk Unbounded Consumption.

![Rate Limiting caps requests per authenticated user a security control not just cost control](../images/rate-limiting-2/1786094429442-356823722.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A company's authentication correctly identified every caller. Then one user's account was compromised and a script used it to send thousands of requests per minute to their LangGraph agent overnight. By morning the LLM bill had jumped. A per-user cap of a reasonable number of requests per minute plus a daily token budget would have stopped the script within the first minute.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without per-user limits one authenticated account can send unlimited requests. Each request can loop through several model calls. Cost grows without any ceiling and other users get slower responses because they share your provider quota.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Per-user rate limiting caps how much any single identity can use the graph. It turns an unbounded cost risk into a small and predictable worst case.

---

## 2. Core Concepts

### 2.1 Limiting by identity not just by IP

A network-level limit by IP address cannot tell users apart behind one office network or mobile carrier NAT. An attacker with many IP addresses also slips past it. This topic caps requests per verified identity instead. An IP limit is still useful in front of the login endpoint where no identity exists yet.

### 2.2 Reusing Module 22's Redis mechanism

The counting is Module 22's Redis pattern keyed by user ID. INCR and EXPIRE must run together in one transaction pipeline and EXPIRE should use the NX flag. Otherwise a crash between the two calls can leave a counter with no expiry. That user would then be blocked forever.

### 2.3 Tiered limits by role

Combined with the previous topic's authorization different roles or plans can get different limits. A free plan might allow 20 requests per minute and a paid plan 100. Internal admin tools can get a higher ceiling. The role comes from your own user records and never from the request body.

### 2.4 Rejecting cleanly when exceeded

A request over the limit gets a 429 Too Many Requests status before it reaches the graph. Add a Retry-After header so well-behaved clients know how long to wait. Rejecting early stops cost at once instead of discovering it on next month's bill.

### 2.5 Choosing an algorithm

A fixed window counts requests per clock minute. It is simple but allows a burst of up to twice the limit across a window boundary. A sliding window looks at the last 60 seconds from now and avoids that burst. A token bucket refills a few tokens per second up to a maximum. It allows short bursts but caps the long-run rate. Anthropic documents that its API rate limits use a token bucket.

### 2.6 Limiting tokens and graph steps

One request to an agent can trigger many model calls. Two more limits bound that. First keep a per-user token budget for the day. Add each response's usage_metadata total_tokens to a counter and reject once it is used up. Second pass a recursion_limit in the graph config. LangGraph stops a run with a GraphRecursionError after that many steps so a looping agent cannot burn tokens forever.

| Limit | What It Bounds | Where Covered |
|---|---|---|
| Requests per user per window | Request floods from one account | This topic with Module 22's Redis |
| Tokens per user per day | Expensive long prompts and answers | This topic |
| recursion_limit per run | A single run looping through nodes | This topic and LangGraph config |
| General caching and counters | Repeated work and data storage | Module 22's Redis topic |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow rate limiting by authenticated identity**
> 
> - Verify the caller's identity using the Authentication topic from earlier in this module.
> - Look up the user's role or plan to pick their limits.
> - Increment the user's counter in Redis with INCR and EXPIRE NX in one pipeline.
> - If the count is over the limit or the daily token budget is used up return 429 with Retry-After.
> - Otherwise run the graph with a recursion_limit and add the tokens it used to the user's daily total.

![Module 22 Redis limiter as one mechanism applied here specifically as a security control against abuse](../images/rate-limiting-2/1786094431223-302592517.png)

---

## 4. Architecture & System Design

### 4.1 A gate immediately after identity verification

Rate limiting sits right after authentication and authorization and before the graph. With several API servers the counters must live in a shared store such as Redis. A plain Python dictionary only works on one process. Each server would otherwise allow the full limit on its own.

Many teams add one more layer outside the app. An API gateway or a service like Cloudflare can apply coarse IP limits before traffic even reaches FastAPI. The per-user limit in this topic stays as the precise inner check because only your app knows who the user is.

---

## 5. Examples

### 5.1 A simple example

A fixed window limiter written in plain Python so the logic is easy to see. Time is passed in so the output is predictable. Priya's fourth request inside the same minute is blocked and a new minute starts fresh. Rahul has his own separate count.

```python
class FixedWindowLimiter:
    def __init__(self, limit: int, window_seconds: int):
        self.limit = limit
        self.window = window_seconds
        self.counts: dict[tuple[str, int], int] = {}

    def allow(self, user_id: str, now: float) -> bool:
        window_start = int(now // self.window)
        key = (user_id, window_start)
        self.counts[key] = self.counts.get(key, 0) + 1
        return self.counts[key] <= self.limit

limiter = FixedWindowLimiter(limit=3, window_seconds=60)
for t in [0, 10, 20, 30, 61]:
    print(f"t={t:>2}s priya allowed={limiter.allow('priya', t)}")
print(f"t=30s rahul allowed={limiter.allow('rahul', 30)}")
```

```text
t= 0s priya allowed=True
t=10s priya allowed=True
t=20s priya allowed=True
t=30s priya allowed=False
t=61s priya allowed=True
t=30s rahul allowed=True
```

### 5.2 A slightly bigger example

A token bucket with different limits per plan. The free plan holds 3 tokens and refills 3 per minute. The pro plan holds 10. A burst of five requests passes for the pro user but not for the free user. After 20 seconds the free bucket has refilled one token.

```python
class TokenBucket:
    def __init__(self, capacity: float, refill_per_second: float):
        self.capacity = capacity
        self.refill = refill_per_second
        self.tokens = capacity
        self.last = 0.0

    def allow(self, now: float, cost: float = 1.0) -> bool:
        self.tokens = min(self.capacity, self.tokens + (now - self.last) * self.refill)
        self.last = now
        if self.tokens >= cost:
            self.tokens -= cost
            return True
        return False

ROLE_LIMITS = {"free": (3, 3 / 60), "pro": (10, 10 / 60)}
buckets: dict[str, TokenBucket] = {}

def allow(user_id: str, role: str, now: float) -> bool:
    if user_id not in buckets:
        capacity, rate = ROLE_LIMITS[role]
        buckets[user_id] = TokenBucket(capacity, rate)
    return buckets[user_id].allow(now)

free_results = [allow("free-user", "free", t) for t in [0, 1, 2, 3, 4]]
pro_results = [allow("pro-user", "pro", t) for t in [0, 1, 2, 3, 4]]
print("free:", free_results)
print("pro: ", pro_results)
print("free after 20s:", allow("free-user", "free", 24))
```

```text
free: [True, True, True, False, False]
pro:  [True, True, True, True, True]
free after 20s: True
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer-facing product capped every signed-in user to a fixed number of agent requests per hour and a daily token budget. Months later one account was compromised and used for an abnormal volume of requests. The limits contained the damage to that user's small daily budget and the alert on repeated 429 responses led the team to reset the account the same morning.

---

## 6. Code Implementation

The production version with Redis and FastAPI. rate_limit is a factory that returns the dependency. That keeps limit and window fixed in code. If they were plain parameters of the dependency FastAPI would expose them as query parameters and a caller could send ?limit=100000 to bypass the check. This snippet assumes your app and get_current_user live in auth.py and the compiled graph in agent.py. It needs the redis package and Redis 7 or newer for the NX flag on EXPIRE.

```python
import redis
from fastapi import Depends, HTTPException
from pydantic import BaseModel
from agent import graph
from auth import app, get_current_user

r = redis.Redis(host="localhost", port=6379, decode_responses=True)

def rate_limit(limit: int, window: int):
    def check(user_email: str = Depends(get_current_user)) -> str:
        key = f"rate_limit:{user_email}"
        pipe = r.pipeline(transaction=True)
        pipe.incr(key)
        pipe.expire(key, window, nx=True)
        count, _ = pipe.execute()
        if count > limit:
            retry_after = max(r.ttl(key), 1)
            raise HTTPException(
                status_code=429,
                detail="Rate limit exceeded",
                headers={"Retry-After": str(retry_after)},
            )
        return user_email
    return check

class ChatRequest(BaseModel):
    message: str

@app.post("/chat")
def chat(request: ChatRequest, user_email: str = Depends(rate_limit(limit=20, window=60))):
    config = {"configurable": {"user_id": user_email}, "recursion_limit": 15}
    result = graph.invoke({"messages": [("user", request.message)]}, config)
    return {"reply": result["messages"][-1].content}
```

---

## 7. Libraries & Ecosystem

- redis-py from Module 22 for shared counters across all API servers.
- fastapi.Depends for wiring the limiter in front of an endpoint.
- slowapi and fastapi-limiter as ready-made FastAPI rate limiting libraries built on the same counters.
- The limits package for fixed window and moving window strategies with Redis or memory storage.
- LangGraph's recursion_limit config key for bounding the number of steps in one run.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Contains the cost of a compromised account automatically.
- Reuses Module 22's Redis setup so no new infrastructure is needed.
- Supports tiered limits by role or plan.
- Protects other users from one noisy account using up your shared provider quota.

### 8.2 Limitations

- A limit set too low frustrates legitimate heavy users so limits need tuning from real traffic.
- It bounds abuse but does not prevent it. It must be paired with authentication and authorization.
- Request counts alone miss expensive requests. Token budgets are needed as well.

### 8.3 Alternatives to consider

Rate limiting controls how often a user calls. It says nothing about what the request contains. Input Validation in the next topic covers that different risk.

---

## 9. Best Practices

- Rate limit by verified identity and keep a coarse IP limit only for unauthenticated endpoints such as login.
- Run INCR and EXPIRE NX in one pipeline so a counter can never be left without an expiry.
- Keep limit values in code or config and never as request parameters.
- Set tiered limits by plan or role rather than one flat limit.
- Return 429 with a Retry-After header and set a recursion_limit and a daily token budget for LLM cost.

---

## 10. Real Company Usage

The OpenAI API publishes per-organisation rate limits in requests per minute and tokens per minute that rise with usage tier. When a limit is hit it returns 429 and sends x-ratelimit-remaining headers. Limiting both requests and tokens is exactly what this lesson does per user.

Anthropic's API documentation states that its rate limits use the token bucket algorithm with separate limits for requests and for input and output tokens. That is the same algorithm as example 5.2.

The GitHub REST API allows 60 requests per hour without authentication and 5,000 per hour for an authenticated user. It returns X-RateLimit-Limit and X-RateLimit-Remaining and X-RateLimit-Reset headers. This is a well known example of limiting by identity and giving clients clear signals.

---

## 11. Hands-on Project

Here is a complete runnable FastAPI service with per-user sliding window limits by plan and a daily token budget. It keeps counters in memory so it runs without Redis. In production swap the dictionaries for section 6's Redis calls and record real usage from each AIMessage's usage_metadata instead of the fixed 450 tokens used here.

```python
import time
from fastapi import FastAPI, Depends, HTTPException, Header
from fastapi.testclient import TestClient

app = FastAPI()

VERIFIED_TOKENS = {"token-priya": "priya@example.com", "token-dev": "dev@example.com"}
USER_ROLES = {"priya@example.com": "free", "dev@example.com": "pro"}
ROLE_LIMITS = {"free": 3, "pro": 6}
DAILY_TOKEN_BUDGET = {"free": 2000, "pro": 20000}
WINDOW = 60

request_log: dict[str, list[float]] = {}
tokens_used: dict[str, int] = {}

def get_current_user(authorization: str = Header(...)) -> str:
    email = VERIFIED_TOKENS.get(authorization.removeprefix("Bearer "))
    if email is None:
        raise HTTPException(status_code=401, detail="Invalid identity token")
    return email

def rate_limit(user_email: str = Depends(get_current_user)) -> str:
    role = USER_ROLES.get(user_email, "free")
    now = time.monotonic()
    recent = [t for t in request_log.get(user_email, []) if now - t < WINDOW]
    if len(recent) >= ROLE_LIMITS[role]:
        retry_after = int(WINDOW - (now - recent[0])) + 1
        raise HTTPException(status_code=429, detail="Too many requests", headers={"Retry-After": str(retry_after)})
    if tokens_used.get(user_email, 0) >= DAILY_TOKEN_BUDGET[role]:
        raise HTTPException(status_code=429, detail="Daily token budget used up")
    recent.append(now)
    request_log[user_email] = recent
    return user_email

@app.post("/chat")
def chat(user_email: str = Depends(rate_limit)):
    tokens_this_call = 450
    tokens_used[user_email] = tokens_used.get(user_email, 0) + tokens_this_call
    return {"user": user_email, "tokens_used_today": tokens_used[user_email]}

client = TestClient(app)
for token in ["token-priya", "token-dev"]:
    codes = [client.post("/chat", headers={"Authorization": f"Bearer {token}"}).status_code for _ in range(7)]
    print(token, codes)

blocked = client.post("/chat", headers={"Authorization": "Bearer token-priya"})
print(blocked.status_code, blocked.json(), "Retry-After" in blocked.headers)

request_log.clear()
tokens_used["priya@example.com"] = 2000
print(client.post("/chat", headers={"Authorization": "Bearer token-priya"}).json())
```

Running it prints the lines below. Priya is on the free plan so her fourth request in the minute gets 429. Dev is on the pro plan and gets six. The 429 response carries a Retry-After header. Once Priya's daily token budget is used up she is blocked even though her per-minute count was reset.

```text
token-priya [200, 200, 200, 429, 429, 429, 429]
token-dev [200, 200, 200, 200, 200, 200, 429]
429 {'detail': 'Too many requests'} True
{'detail': 'Daily token budget used up'}
```

---

## 12. Production Tips & Debugging

- Set limits from real usage data and review them as traffic grows.
- Alert on users who repeatedly hit their limit. It is a signal of either abuse or a limit set too low.
- Expose remaining quota in response headers so your own frontend can warn users before they are blocked.
- Test the limiter with several API workers running. A per-process dictionary that looked fine on one worker will let through several times the limit.

> **Common mistake**
> 
> Writing the limit as a normal dependency parameter like def rate_limit(user=Depends(...), limit: int = 20). FastAPI turns limit into a query parameter so any caller can raise their own limit. Fix the values with a factory function as in section 6.

---

## 13. Summary

Rate limiting per authenticated user caps how much any single identity can use the graph. It turns the unbounded cost risk from this topic's real-life example into a small predictable worst case.

- It reuses Module 22's Redis INCR and EXPIRE pattern keyed by verified user ID and run atomically in one pipeline.
- Good LLM rate limiting bounds requests and tokens and graph steps with tiered limits by plan or role.
- The next topic Input Validation addresses a different risk. It checks the content of a request rather than its frequency.

