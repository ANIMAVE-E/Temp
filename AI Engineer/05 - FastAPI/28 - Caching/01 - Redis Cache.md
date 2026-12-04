# Redis Cache

*AI Engineer › FastAPI › Caching* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/redis-cache

Some reads are requested again and again and return the same answer each time. A dashboard total, a contest leaderboard or a list of popular products can take hundreds of milliseconds to compute. Redis is a fast in-memory key value store. You compute the result once, keep it in Redis for a short time and serve repeat requests from memory.

This is the first topic of the Caching module. Redis is a different kind of storage from the databases in the Database module. It keeps data in RAM for speed and is used here as a cache, a temporary copy of data whose real home is still your main database. The next two topics build on it with HTTP response caching and with keeping cached data fresh.

![An expensive query cached in Redis enabling fast repeated lookups](../images/redis-cache/1786060202695-777462902.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Think**
> 
> A team ran an online coding contest platform. During a contest thousands of students refreshed the leaderboard every few seconds. Each refresh ran a ranking query over lakhs of submissions that took about two seconds and the database CPU hit 100 percent. The team cached the leaderboard in Redis for 30 seconds. Now only one request every 30 seconds ran the query and every other refresh came back from memory in a few milliseconds. Students saw rankings that were at most 30 seconds old, which nobody minded.

### 1.2 The business problem

> 💡 **Think**
> 
> Running the same expensive query for identical requests wastes database capacity and makes every user wait. When traffic spikes the database becomes the bottleneck and everything slows down, including requests that have nothing to do with the busy page. Adding more database servers is expensive and slow to set up.

### 1.3 Why this concept is needed

> 💡 **Think**
> 
> A cache turns many identical expensive reads into one expensive read plus many cheap ones. Redis is the most common choice because it is very fast, supports automatic expiry and can be shared by every instance of your API.

---

## 2. Core Concepts

### 2.1 What Redis is

Redis is a server that stores keys and values in memory. Values can be strings, hashes, lists, sets and sorted sets. A read or write usually takes well under a millisecond on the server, so the network round trip is most of the cost. Unlike a Python dictionary inside your app, a Redis server is shared by all your API processes and survives app restarts.

Redis can save data to disk through RDB snapshots or an append only file, but as a cache you should assume anything in it can disappear. In 2024 Redis changed its licence and the Linux Foundation started Valkey, an open source fork that speaks the same protocol. The redis-py client and the code in this lesson work with both.

### 2.2 The cache-aside pattern

The usual pattern is called cache-aside. The app first asks the cache for the key. If the value is there it is a hit and the app returns it. If not it is a miss. The app then runs the real query, stores the result in the cache with an expiry and returns it. The database never talks to the cache directly. The app decides what goes in.

### 2.3 Keys, values and expiry

Redis stores strings so structured data is usually turned into JSON with json.dumps before storing and json.loads after reading. Keys should be named clearly with colons such as report:sales:v1:pune. The parts say what the data is, its version and which input it is for. Changing v1 to v2 after a change in format makes old entries harmless.

Every cache entry should have an expiry, called a TTL or time to live. In redis-py you pass ex=60 to set, or use setex. When the TTL runs out Redis deletes the key and the next request is a miss that fetches fresh data. The TTL is the most you are willing to let users see old data.

### 2.4 What is worth caching

Good candidates are reads that are expensive, requested often and acceptable if slightly old. Poor candidates are cheap queries, data that is different for every request and data that must always be exact such as a wallet balance just before a payment. Caching those adds complexity and bugs without saving much.

### 2.5 When Redis is down

A cache should make the app faster, not make it fail. If Redis is unreachable the app should log a warning and read from the database. Catch redis.RedisError around cache calls so a cache outage becomes a slowdown instead of an outage.

| Read | Cache it | Why |
|---|---|---|
| Contest leaderboard refreshed every few seconds | Yes for 10 to 30 seconds | Expensive and identical for everyone |
| Product details page | Yes for a few minutes | Read far more often than it changes |
| Lookup of one row by primary key | Usually no | Already fast in the database |
| Wallet balance before a payment | No | Must always be exact |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Think**
> 
> - Pick an expensive read that is requested often.
> - Build a clear key from the data type, a version and the inputs.
> - Call get on Redis. On a hit decode the JSON and return it.
> - On a miss run the real query.
> - Store the JSON result with set(key, value, ex=ttl).
> - If Redis raises an error log it and fall back to the database.

![A request checking Redis a cache hit returning fast a cache miss querying then storing](../images/redis-cache/1786060204718-287091149.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows the read path. The API checks Redis first and only goes to the database on a miss. Expensive reads that repeat often are the ones worth sending through this path. Cheap or rarely repeated reads can go straight to the database.

In production Redis runs as a separate server, often a managed service such as AWS ElastiCache, Google Memorystore or Azure Cache for Redis. Every API instance connects to the same Redis, so a value cached by one instance is a hit for all the others. Set a maxmemory limit with an eviction policy such as allkeys-lru so Redis removes the least recently used keys when memory fills up.

![A genuinely expensive repeated read being a good cache candidate a rarely repeated cheap query not being worth caching](../images/redis-cache/1786060206372-821797652.png)

---

## 5. Examples

### 5.1 A simple example

To see hit, miss and expiry without installing anything, this script uses a tiny stand-in class with the same get and set(ex=...) calls as redis-py. With a real Redis the behaviour is the same.

```python
import time


class TinyCache:
    def __init__(self):
        self._data = {}

    def set(self, key, value, ex=None):
        expires_at = time.monotonic() + ex if ex else None
        self._data[key] = (value, expires_at)

    def get(self, key):
        item = self._data.get(key)
        if item is None:
            return None
        value, expires_at = item
        if expires_at is not None and time.monotonic() >= expires_at:
            del self._data[key]
            return None
        return value


cache = TinyCache()
print("first get:", cache.get("dashboard:summary"))
cache.set("dashboard:summary", '{"total_sales": 48920}', ex=1)
print("right after set:", cache.get("dashboard:summary"))
time.sleep(1.1)
print("after 1.1 seconds:", cache.get("dashboard:summary"))
```

Output:

```text
first get: None
right after set: {"total_sales": 48920}
after 1.1 seconds: None
```

The first read is a miss. After set the value is there. Once the one second TTL has passed the key is gone and the next read would be a miss again.

### 5.2 A slightly bigger example

This is the full cache-aside pattern with JSON values and a key built from the input. The fake database call sleeps for 200 ms so the speed difference is visible.

```python
import json
import time


class TinyCache:
    def __init__(self):
        self._data = {}

    def set(self, key, value, ex=None):
        self._data[key] = (value, time.monotonic() + ex if ex else None)

    def get(self, key):
        item = self._data.get(key)
        if item is None or (item[1] is not None and time.monotonic() >= item[1]):
            self._data.pop(key, None)
            return None
        return item[0]


cache = TinyCache()
db_calls = 0


def sales_report_from_db(city: str) -> dict:
    global db_calls
    db_calls += 1
    time.sleep(0.2)
    return {"city": city, "orders": 1240 if city == "pune" else 860}


def get_sales_report(city: str) -> dict:
    key = f"report:sales:v1:{city.lower()}"
    cached = cache.get(key)
    if cached is not None:
        return json.loads(cached)
    report = sales_report_from_db(city)
    cache.set(key, json.dumps(report), ex=60)
    return report


for city in ["pune", "Pune", "indore", "pune"]:
    start = time.perf_counter()
    report = get_sales_report(city)
    ms = (time.perf_counter() - start) * 1000
    print(f"{city:<7} {report}  {'slow' if ms > 100 else 'fast'}")
print("database calls:", db_calls)
```

Output:

```text
pune    {'city': 'pune', 'orders': 1240}  slow
Pune    {'city': 'pune', 'orders': 1240}  fast
indore  {'city': 'indore', 'orders': 860}  slow
pune    {'city': 'pune', 'orders': 1240}  fast
database calls: 2
```

Four requests needed only two database calls. Pune and pune share one key because the key uses city.lower(). Without that the cache would store the same report twice. Small details in key building decide your hit rate.

### 5.3 A real-world production example

> 💡 **Think**
> 
> A news site caches the list of top stories on its home page for 30 seconds. During a big cricket match or an election result, lakhs of people open the home page within minutes. Without the cache each visit would query the database. With it the database sees about two queries a minute for that list no matter how many people visit.

---

## 6. Code Implementation

Here is the cache-aside pattern in a real FastAPI app with redis-py. It uses the async client redis.asyncio because the endpoint is async def. One client is created at startup in the lifespan function and closed at shutdown. Both cache calls are wrapped so a Redis failure falls back to the database.

```python
import json
import logging
import os
from contextlib import asynccontextmanager

import redis.asyncio as redis
from fastapi import FastAPI

logger = logging.getLogger("app.cache")
REDIS_URL = os.getenv("REDIS_URL", "redis://localhost:6379/0")
DASHBOARD_KEY = "dashboard:summary:v1"
DASHBOARD_TTL = 60


@asynccontextmanager
async def lifespan(app: FastAPI):
    app.state.redis = redis.from_url(REDIS_URL, decode_responses=True)
    yield
    await app.state.redis.aclose()


app = FastAPI(lifespan=lifespan)


async def expensive_dashboard_query() -> dict:
    return {"total_sales": 48920, "top_product": "Notebook"}


@app.get("/dashboard")
async def get_dashboard():
    cache = app.state.redis
    try:
        cached = await cache.get(DASHBOARD_KEY)
        if cached is not None:
            return json.loads(cached)
    except redis.RedisError:
        logger.warning("Redis read failed, using the database", exc_info=True)

    result = await expensive_dashboard_query()

    try:
        await cache.set(DASHBOARD_KEY, json.dumps(result), ex=DASHBOARD_TTL)
    except redis.RedisError:
        logger.warning("Redis write failed", exc_info=True)
    return result
```

To run it start a local Redis with docker run -p 6379:6379 redis or the valkey/valkey image and install redis-py with pip install redis. Then call /dashboard twice. The first call runs the query and the second comes from Redis until the 60 second TTL ends. In a plain def endpoint you would use the synchronous redis.Redis client instead. Using the synchronous client inside async def blocks the event loop.

---

## 7. Libraries & Ecosystem

- redis-py, the official Python client. redis.Redis is synchronous and redis.asyncio.Redis is for async code.
- Valkey, the Linux Foundation fork of Redis that works with the same clients and commands.
- Managed services such as AWS ElastiCache, Google Memorystore and Azure Cache for Redis.
- redis-cli and RedisInsight for looking at keys and TTLs while debugging.
- fastapi-cache2, a third party package that adds a caching decorator with a Redis backend.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Cuts database load sharply for expensive repeated reads.
- Memory reads are far faster than running a heavy query.
- Shared by every API instance so a value cached once helps all of them.
- Built in TTL handles expiry for you.

### 8.2 Limitations

- Another server to run, monitor and pay for.
- Cached data can be stale for up to the TTL. The Cache Invalidation topic covers this.
- Memory is limited so large values or too many keys cause evictions.
- When a popular key expires many requests can miss at once and hit the database together. This is called a cache stampede.

### 8.3 Alternatives to consider

For a single server app a small in-process cache such as functools.lru_cache or a dictionary with timestamps may be enough. It is faster than Redis but not shared between processes. Before adding any cache check whether an index or a better query fixes the slowness. Memcached is another shared cache that is simpler than Redis but supports only plain string values.

---

## 9. Best Practices

- Cache only expensive frequently repeated reads that can be slightly old.
- Always set a TTL and choose it from how stale the data may be.
- Use clear namespaced keys with a version part such as report:sales:v1:pune.
- Normalise inputs such as case and order of parameters before building the key.
- Treat Redis errors as a cache miss and fall back to the database.
- Track the hit rate. A cache with a low hit rate adds cost without benefit.

---

## 10. Real Company Usage

Stack Overflow has written publicly about its architecture where Redis serves as a shared cache layer in front of SQL Server, alongside an in-memory cache inside each web server. Their engineering posts describe it handling very high request rates with low CPU use.

AWS ElastiCache, Google Cloud Memorystore and Azure Cache for Redis are all managed services built around Redis compatible caching, and AWS documentation describes the lazy loading strategy, which is the cache-aside pattern from this lesson. ElastiCache now also offers Valkey as an engine.

---

## 11. Hands-on Project

Build a contest leaderboard endpoint that caches results for 30 seconds and reports cache hits through response headers. The cache is provided through a dependency so you can run it here with an in-memory async stand-in. In production get_cache would return the redis.asyncio client created in the lifespan function, for example request.app.state.redis.

```python
import asyncio
import json
import time

from fastapi import Depends, FastAPI, Response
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

    async def ttl(self, key):
        item = self._data.get(key)
        return -2 if item is None else max(0, round(item[1] - time.monotonic()))


app = FastAPI()
_cache = InMemoryAsyncCache()
stats = {"hits": 0, "misses": 0, "db_calls": 0}


async def get_cache():
    return _cache


async def leaderboard_from_db(contest_id: int) -> list[dict]:
    stats["db_calls"] += 1
    await asyncio.sleep(0.3)
    return [{"rank": 1, "user": "aarav"}, {"rank": 2, "user": "diya"}]


@app.get("/contests/{contest_id}/leaderboard")
async def leaderboard(contest_id: int, response: Response, cache=Depends(get_cache)):
    key = f"leaderboard:v1:{contest_id}"
    cached = await cache.get(key)
    if cached is not None:
        stats["hits"] += 1
        response.headers["X-Cache"] = "HIT"
        response.headers["X-Cache-TTL"] = str(await cache.ttl(key))
        return json.loads(cached)

    stats["misses"] += 1
    rows = await leaderboard_from_db(contest_id)
    await cache.set(key, json.dumps(rows), ex=30)
    response.headers["X-Cache"] = "MISS"
    return rows


client = TestClient(app)
for contest_id in [5, 5, 5, 9]:
    start = time.perf_counter()
    r = client.get(f"/contests/{contest_id}/leaderboard")
    ms = (time.perf_counter() - start) * 1000
    print(contest_id, r.headers["x-cache"], r.headers.get("x-cache-ttl", "-"), "slow" if ms > 200 else "fast")

total = stats["hits"] + stats["misses"]
print(stats, f"hit rate {stats['hits'] / total:.0%}")
```

Output:

```text
5 MISS - slow
5 HIT 30 fast
5 HIT 30 fast
9 MISS - slow
{'hits': 2, 'misses': 2, 'db_calls': 2} hit rate 50%
```

The first request for contest 5 is a slow miss. The next two are fast hits and show the remaining TTL in the X-Cache-TTL header. Contest 9 has its own key so it is a miss. Now try this yourself. Lower the TTL to 1 second and add a sleep between calls to see the key expire. Add a ?fresh=true query parameter that skips the cache for admins. Replace the stand-in with redis.asyncio.from_url and run it against a local Redis.

---

## 12. Production Tips & Debugging

- If data looks old check the TTL with redis-cli TTL keyname and compare it with how often the data changes.
- If the hit rate is low print the keys you build. Extra parameters or different casing often create many keys for the same data.
- Watch Redis memory use and the evicted_keys counter from the INFO command.
- Never use the KEYS command on a busy production Redis because it blocks the server. Use SCAN instead.
- Set short timeouts on the Redis client so a slow cache does not slow down every request.

> **Note**
> 
> Caching without a TTL. The value stays in Redis forever, users see old data long after the database changed and memory slowly fills with keys nobody reads. Always pass ex when you set a cached value.

---

## 13. Summary

Redis is a fast shared in-memory store. With the cache-aside pattern the app checks Redis first, runs the real query only on a miss and stores the result with a TTL.

- Cache expensive frequent reads that can be a little stale.
- Use clear versioned keys and always set a TTL.
- Use redis.asyncio in async endpoints and fall back to the database when Redis fails.
- Track hit rate and memory use.
- The next topic covers Response Caching which applies caching to whole HTTP responses including browser and CDN caching with Cache-Control headers.

