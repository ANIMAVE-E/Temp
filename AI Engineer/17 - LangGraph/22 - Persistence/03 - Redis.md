# Redis

*AI Engineer › LangGraph › Persistence* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/redis

Module 11 used RedisSaver to checkpoint graph state. This topic covers the other jobs Redis does well in a LangGraph application. Those are caching expensive results and rate limiting users and holding short lived session data. None of them has anything to do with checkpoints.

Redis keeps data in memory so reads and writes take well under a millisecond on a local network. Its commands such as INCR run atomically. That makes it a natural fit for these jobs and it often runs next to the RedisSaver from Module 11.

![Redis caching a repeated expensive result and rate limiting a user's requests](../images/redis/1786091757758-483432422.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a research agent for a tax filing startup in Bengaluru. In March thousands of users ask the same few questions such as what is the due date for ITR. Each question triggered the same paid search API call and the same slow lookup. A Redis cache keyed by the normalised question meant only the first user paid the cost. Everyone after that got the answer from memory.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Running the same expensive search or model call again for the same input wastes money and makes users wait. A single user firing hundreds of requests can also burn through your LLM provider quota and slow the service for everyone else.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Redis gives you a fast shared cache and an atomic counter that every app server can see. Both are needed once an agent runs on more than one process. A Python dict cache or counter lives inside one process and the other servers cannot see it.

---

## 2. Core Concepts

### 2.1 Caching expensive repeated results

You store the result of an expensive call under a key built from its input. The next identical request reads the key and skips the work. Normalise the input first. Lowercase it and collapse extra spaces so that Refund Policy and refund policy share one entry. Hash long inputs so keys stay short.

### 2.2 Node level caching in LangGraph

LangGraph has caching built in. You pass cache_policy=CachePolicy(ttl=...) to add_node and pass cache=RedisCache(client) to compile. LangGraph then hashes the node's input and skips the node when the same input was seen before. The RedisCache class lives in langgraph.cache.redis and CachePolicy in langgraph.types.

### 2.3 Rate limiting a user's requests

A fixed window rate limiter keeps one counter per user per time window. INCR adds one and returns the new value in a single atomic step. EXPIRE makes the counter disappear when the window ends. Send both in one transaction with a pipeline so a crash between them cannot leave a counter that never expires.

### 2.4 Ephemeral session data and TTL

Short lived data such as a login session or a half filled form should clean itself up. Every Redis key can carry a TTL in seconds. SET with ex=3600 stores a value that Redis deletes after one hour. This is the same idea as the TTL option of RedisSaver from Module 11.

### 2.5 Distinct from checkpointing often deployed together

One Redis server can hold checkpoints and cache entries and rate limit counters. Give each use its own key prefix such as app:cache: and app:rate_limit:. RedisSaver also needs the RedisJSON and RediSearch modules which ship with Redis 8 and Redis Stack. Plain caching and rate limiting work on any Redis version.

| Redis use | Purpose | Typical TTL |
|---|---|---|
| Checkpointing (Module 11) | Persisting graph state per thread | Days or none |
| Caching (this topic) | Skipping repeated expensive work | Minutes to hours |
| Rate limiting (this topic) | Capping requests per user per window | The window length |
| Session data (this topic) | Short lived per user data | Minutes to a day |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using Redis for caching and rate limiting**
> 
> - Pick an expensive operation that repeats with the same input such as a search call or an FAQ lookup.
> - Build a cache key from the normalised input and check Redis before doing the work. On a miss do the work and store the result with a TTL.
> - Or let LangGraph do this by giving the node a CachePolicy and compiling with RedisCache.
> - Before running the graph call the rate limiter. INCR plus EXPIRE in one pipeline tells you the user's count in this window.
> - Return a 429 response when the count is over the limit and never call the graph.

![Module 11's RedisSaver handling checkpointing specifically versus this topic's caching rate limiting and session data genuinely different uses](../images/redis/1786091759703-909271396.png)

---

## 4. Architecture & System Design

### 4.1 One Redis instance multiple purposes

A single Redis deployment can serve checkpointing and caching and rate limiting. Key prefixes keep them apart. You can also use separate logical databases or separate Redis instances when one use is much heavier. A common split is one instance with persistence turned on for checkpoints and another instance for cache data that is allowed to be lost.

### 4.2 What to cache and what not to cache

Cache answers that are the same for every user such as FAQ answers and public search results. Do not cache answers that depend on one user's data under a key built only from the question. User A's account balance would then be served to user B. If an answer is personal include the user_id in the key or do not cache it.

---

## 5. Examples

### 5.1 A simple example

A cache in front of a slow search. The first call is a miss and takes about one second. The next two calls hit the cache even though the second one has different case and spacing. It needs the redis Python package and a Redis server.

```python
import hashlib
import json
import time
import redis

r = redis.Redis(host="localhost", port=6379, decode_responses=True)

def cache_key(query: str) -> str:
    normalised = " ".join(query.lower().split())
    digest = hashlib.sha256(normalised.encode()).hexdigest()[:16]
    return f"app:search_cache:{digest}"

def slow_search(query: str) -> str:
    time.sleep(1)
    return f"Top results for '{query}'"

def cached_search(query: str) -> tuple[str, str]:
    key = cache_key(query)
    cached = r.get(key)
    if cached is not None:
        return json.loads(cached)["result"], "cache hit"
    result = slow_search(query)
    r.set(key, json.dumps({"result": result}), ex=3600)
    return result, "cache miss"

r.delete(cache_key("refund policy"))
for q in ["refund policy", "Refund   Policy", "refund policy"]:
    start = time.perf_counter()
    result, source = cached_search(q)
    print(f"{source:10} {time.perf_counter() - start:.1f}s {result}")
print("TTL left (s):", r.ttl(cache_key("refund policy")))
```

Output:

```text
cache miss 1.0s Top results for 'refund policy'
cache hit  0.0s Top results for 'refund policy'
cache hit  0.0s Top results for 'refund policy'
TTL left (s): 3600
```

### 5.2 A slightly bigger example

A fixed window rate limiter. INCR and EXPIRE go in one transaction. The nx=True flag sets the expiry only when the key has none so later requests do not keep pushing the window forward. EXPIRE with NX needs Redis 7 or newer.

```python
import redis

r = redis.Redis(host="localhost", port=6379, decode_responses=True)

def is_rate_limited(user_id: str, max_requests: int = 3, window_seconds: int = 10) -> bool:
    key = f"app:rate_limit:{user_id}"
    pipe = r.pipeline(transaction=True)
    pipe.incr(key)
    pipe.expire(key, window_seconds, nx=True)
    count, _ = pipe.execute()
    return count > max_requests

r.delete("app:rate_limit:user-42")
for i in range(5):
    limited = is_rate_limited("user-42", max_requests=3, window_seconds=10)
    print(f"Request {i + 1}: {'BLOCKED' if limited else 'allowed'}")
print("Window resets in (s):", r.ttl("app:rate_limit:user-42"))
```

Output:

```text
Request 1: allowed
Request 2: allowed
Request 3: allowed
Request 4: BLOCKED
Request 5: BLOCKED
Window resets in (s): 10
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer facing chat product can run one Redis cluster for three jobs. RedisSaver keeps conversation state. RedisCache on the FAQ node skips repeated lookups. A per user limiter of 20 requests a minute protects the LLM provider quota. Each job has its own key prefix so the team can see in monitoring how much memory each one uses.

---

## 6. Code Implementation

LangGraph's built-in node cache backed by Redis. The search node has a CachePolicy with a ten minute TTL. The second call with the same query skips the node completely.

```python
import time
from typing import TypedDict
import redis
from langgraph.graph import StateGraph, START, END
from langgraph.cache.redis import RedisCache
from langgraph.types import CachePolicy

client = redis.Redis(host="localhost", port=6379)

class State(TypedDict):
    query: str
    answer: str

calls = {"search": 0}

def search(state: State) -> dict:
    calls["search"] += 1
    time.sleep(1)
    return {"answer": f"Results for {state['query']}"}

builder = StateGraph(State)
builder.add_node("search", search, cache_policy=CachePolicy(ttl=600))
builder.add_edge(START, "search")
builder.add_edge("search", END)

cache = RedisCache(client, prefix="app:node_cache:")
cache.clear()
graph = builder.compile(cache=cache)

for q in ["gst on laptops", "gst on laptops", "gst on phones"]:
    start = time.perf_counter()
    out = graph.invoke({"query": q})
    print(f"{out['answer']:28} {time.perf_counter() - start:.1f}s")
print("search node actually ran:", calls["search"], "times")
```

Output:

```text
Results for gst on laptops   1.0s
Results for gst on laptops   0.0s
Results for gst on phones    1.0s
search node actually ran: 2 times
```

The cache key is a hash of the node's input. A different query gives a different key so gst on phones runs the node again. Pass key_func to CachePolicy when you want only part of the state in the key.

---

## 7. Libraries & Ecosystem

- The redis Python client (redis-py) for direct caching and rate limiting. Use redis.asyncio inside async servers.
- langgraph.cache.redis.RedisCache and langgraph.types.CachePolicy for node level caching.
- langgraph-checkpoint-redis which provides RedisSaver from Module 11.
- Redis commands SET with EX and INCR and EXPIRE with NX as the building blocks.
- Managed Redis such as Amazon ElastiCache and Azure Cache for Redis and Redis Cloud and Upstash.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Very fast so a cache hit costs almost nothing.
- Atomic commands keep rate limits correct even with many app servers.
- TTLs clean up old data without a cleanup job.
- Can share infrastructure with the RedisSaver from Module 11.

### 8.2 Limitations

- Cached data can go stale. You need a sensible TTL or explicit invalidation when the source changes.
- A cache miss still pays the full cost so caching only helps repeated requests.
- Data lives in memory so large values cost RAM. Without persistence a restart loses the cache.
- A fixed window limiter allows a burst at the edge of two windows. A sliding window or token bucket is smoother.

### 8.3 Alternatives to consider

For large structured business records rather than fast short lived data look at MongoDB which is the next topic in this module.

---

## 9. Best Practices

- Use clear key prefixes for checkpoints and cache and rate limits.
- Set a TTL on every cache and session key.
- Normalise inputs before building cache keys.
- Never cache personal answers under a shared key.
- Rate limit before calling the graph so blocked requests cost nothing.

---

## 10. Real Company Usage

Redis is one of the most common caches in web systems and is offered as a managed service by AWS and Azure and Google Cloud. GitHub and Stack Overflow have both written publicly about using Redis for caching.

LangGraph itself ships RedisCache for node caching and the langgraph-checkpoint-redis package which Redis Inc maintains. LangGraph Platform also uses Redis alongside PostgreSQL for its task queue and streaming.

API gateways and rate limiting libraries often keep their counters in Redis because every server can see the same count.

---

## 11. Hands-on Project

This project puts both ideas in front of a graph. handle_request checks the rate limit first and then invokes a graph whose FAQ node is cached in Redis.

```python
import time
from typing import TypedDict
import redis
from langgraph.graph import StateGraph, START, END
from langgraph.cache.redis import RedisCache
from langgraph.types import CachePolicy

client = redis.Redis(host="localhost", port=6379, decode_responses=False)

class State(TypedDict):
    question: str
    answer: str

def lookup_faq(state: State) -> dict:
    time.sleep(1)
    return {"answer": f"FAQ answer for '{state['question']}'"}

builder = StateGraph(State)
builder.add_node("lookup_faq", lookup_faq, cache_policy=CachePolicy(ttl=3600))
builder.add_edge(START, "lookup_faq")
builder.add_edge("lookup_faq", END)

cache = RedisCache(client, prefix="app:node_cache:")
cache.clear()
graph = builder.compile(cache=cache)

def allow_request(user_id: str, limit: int = 3, window: int = 60) -> bool:
    key = f"app:rate_limit:{user_id}"
    pipe = client.pipeline(transaction=True)
    pipe.incr(key)
    pipe.expire(key, window, nx=True)
    count, _ = pipe.execute()
    return count <= limit

def handle_request(user_id: str, question: str) -> str:
    if not allow_request(user_id):
        return "429 Too Many Requests"
    start = time.perf_counter()
    result = graph.invoke({"question": question})
    return f"{result['answer']} in {time.perf_counter() - start:.1f}s"

client.delete("app:rate_limit:user-42", "app:rate_limit:user-77")
requests = [
    ("user-42", "refund policy"),
    ("user-77", "refund policy"),
    ("user-42", "delivery time"),
    ("user-42", "refund policy"),
    ("user-42", "refund policy"),
]
for user_id, question in requests:
    print(f"{user_id}: {handle_request(user_id, question)}")
```

Output on a fresh run:

```text
user-42: FAQ answer for 'refund policy' in 1.0s
user-77: FAQ answer for 'refund policy' in 0.0s
user-42: FAQ answer for 'delivery time' in 1.0s
user-42: FAQ answer for 'refund policy' in 0.0s
user-42: 429 Too Many Requests
```

user-77 got an instant answer because user-42 had already filled the cache. The cache is shared which is right for an FAQ. The fourth request from user-42 was a cache hit. The fifth was over the limit of three per minute so the graph never ran.

---

## 12. Production Tips & Debugging

- Use separate key prefixes so you can measure and clear each use on its own.
- Track cache hit rate. A low hit rate means your keys are too specific or your TTL is too short.
- Never run KEYS on a busy production server. It blocks Redis. RedisCache.clear() uses it so call clear only in tests or quiet hours and prefer SCAN for your own cleanup.
- Set a maxmemory policy such as allkeys-lru on a cache only instance so old entries are evicted instead of writes failing.
- Load test the rate limiter with many parallel requests.

> **Common mistake**
> 
> Building a rate limiter with GET then SET. Under concurrent load several requests read the same old count and all pass the check before any of them writes. INCR does the read and write in one atomic step so this race cannot happen.

---

## 13. Summary

Redis handles caching and rate limiting and short lived session data in a LangGraph app. These jobs are separate from checkpointing but often share the same Redis.

- Use LangGraph's CachePolicy with RedisCache for node caching or build your own cache with SET and a TTL.
- Rate limit with INCR and EXPIRE in one pipeline before the graph runs.
- Keep key prefixes separate and never cache personal answers under shared keys.
- The next topic MongoDB covers a document oriented store for larger structured records.

