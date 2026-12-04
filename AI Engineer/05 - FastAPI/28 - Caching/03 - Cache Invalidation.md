# Cache Invalidation

*AI Engineer › FastAPI › Caching* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/cache-invalidation

The previous two topics made reads fast by keeping copies of data in a cache. Every copy has a weakness. When the real data changes the copy is now wrong. Cache invalidation is how you remove or refresh those copies so users see correct data soon after a change.

There is a well known saying, often credited to Phil Karlton, that the two hard things in computer science are cache invalidation and naming things. This lesson shows why. It covers TTL expiry, deleting keys on write, the order of operations, invalidating lists with version keys and keeping several API instances in sync. It is the last topic of the Caching module.

![The underlying data changing the cache genuinely explicitly cleared the next read recomputing fresh](../images/cache-invalidation/1786060316017-352294731.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Think**
> 
> An electronics shop cached product details in Redis for 60 minutes. At midnight a festival sale began and prices dropped. For the next hour many shoppers still saw the old higher price on product pages while the cart showed the new one. Support was flooded with complaints. The team changed the price update code to delete the product's cache key and bump the category list version right after saving. On the next sale every page showed the new price within a second.

### 1.2 The business problem

> 💡 **Think**
> 
> With only a TTL, stale data lives for up to the full TTL after every change. A short TTL reduces staleness but gives up most of the cache's benefit. For prices, stock counts and anything a user just edited, showing old data looks like a bug and can cost money.

### 1.3 Why this concept is needed

> 💡 **Think**
> 
> Explicit invalidation removes a cached copy at the moment its source changes. The TTL stays as a safety net for any write path you forget. Together they give fast reads with data that is fresh soon after every change.

---

## 2. Core Concepts

### 2.1 Time-based expiry

The simplest strategy is to let every entry expire after its TTL. It needs no extra code and works even when data is changed by another system you do not control. The cost is that data can be stale for up to the full TTL. It suits data where a little staleness is fine such as a leaderboard or a list of trending posts.

### 2.2 Invalidation on write

Here every code path that changes data also deletes the related cache keys. The next read misses and loads fresh data from the database. Deleting is safer than writing the new value into the cache yourself. Two writers racing to update the cache can leave the older value there, while a delete simply forces a fresh read.

### 2.3 Write first then delete

The order matters. Commit the database change first and delete the cache key after. If you delete first, a reader can miss, read the old row and put the old value back into the cache before your write lands. Example 5.2 shows this. Even write then delete has a very small race window, which is one more reason to always keep a TTL. Some teams also do a second delayed delete a moment later.

### 2.4 Invalidating lists and related keys

One product change can affect many keys such as the product page, its category list, search results and the home page. Deleting every one by pattern needs SCAN and is slow and error prone. A simpler approach is a version key. List keys include a version number such as products:list:kitchen:ver3. A write increments the version with INCR so new reads use new keys and the old ones expire by TTL.

### 2.5 Many servers and many layers

When the cache is a shared Redis, a delete from one API instance is seen by all of them. If each instance also keeps a small in-process cache, the other instances do not know about the change. They need a message, commonly through Redis pub/sub, telling them to drop the key. Copies in CDNs need a purge call to the CDN's API and copies in browsers can only be limited through a short max-age.

| Strategy | Freshness | Effort | Good for |
|---|---|---|---|
| TTL only | Stale for up to the TTL | Very low | Leaderboards, trending lists, data owned by others |
| Delete on write plus TTL | Fresh right after the write | Medium | Prices, stock, profiles, anything users edit |
| Version keys for lists | Fresh right after the write | Medium | Lists, search pages and other grouped keys |
| Pub/sub to local caches | Fresh on every instance | Higher | Apps with in-process caches on many servers |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Think**
> 
> - List every write path that changes cached data, including admin tools and background jobs.
> - In each one commit the database change first.
> - Then delete the exact item keys and increment the version of any affected list.
> - Publish an invalidation message if instances keep local caches.
> - Keep a TTL on every entry as a safety net.
> - Watch for stale data reports and add any missed write path.

![Invalidation strategies time-based expiration alone or explicit clear on write](../images/cache-invalidation/1786060317985-533092942.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows the write path. The update goes to the database first and then deletes the related cache key. The next read misses, loads the fresh row and fills the cache again. Readers never have to wait for the TTL.

In larger systems invalidation is sometimes driven by the database itself. A change data capture tool reads the database's commit log and sends an invalidation message for each changed row. That way no write path can forget, even writes made by scripts or other services.

![An update happening the related cache key deleted the next read genuinely fetching fresh data](../images/cache-invalidation/1786060319720-863248593.png)

---

## 5. Examples

### 5.1 A simple example

This script uses a plain dictionary as the cache to compare a TTL only update with an update that also deletes the key.

```python
import json

db = {1: {"name": "Pressure cooker", "price": 1899}}
cache = {}


def get_product(product_id: int) -> dict:
    key = f"product:v1:{product_id}"
    if key in cache:
        return json.loads(cache[key])
    product = db[product_id]
    cache[key] = json.dumps(product)
    return product


def update_price_ttl_only(product_id: int, price: int) -> None:
    db[product_id]["price"] = price


def update_price_and_invalidate(product_id: int, price: int) -> None:
    db[product_id]["price"] = price
    cache.pop(f"product:v1:{product_id}", None)


print("before sale     :", get_product(1)["price"])
update_price_ttl_only(1, 1499)
print("TTL only        :", get_product(1)["price"], "(database says", db[1]["price"], ")")
update_price_and_invalidate(1, 1299)
print("with invalidate :", get_product(1)["price"], "(database says", db[1]["price"], ")")
```

Output:

```text
before sale     : 1899
TTL only        : 1899 (database says 1499 )
with invalidate : 1299 (database says 1299 )
```

After the TTL only update the cache still returns 1899 while the database says 1499. Users would see the old price until the entry expired. After the update that deletes the key the next read goes to the database and returns 1299.

### 5.2 A slightly bigger example

This simulation runs the same four steps of one writer and one reader in two different orders. It shows why you write first and delete after.

```python
def simulate(title: str, steps: list[str]) -> None:
    db = {"price": 1899}
    cache = {"price": 1899}
    reader_value = None
    print(title)
    for step in steps:
        if step == "writer deletes cache":
            cache.pop("price", None)
        elif step == "writer updates db":
            db["price"] = 1499
        elif step == "reader misses and reads db":
            reader_value = db["price"]
        elif step == "reader fills cache":
            cache["price"] = reader_value
        print(f"  {step:<28} db={db['price']} cache={cache.get('price', '-')}")
    status = "STALE" if cache.get("price") not in (None, db["price"]) else "ok"
    print("  result:", status)


simulate("Delete before writing", [
    "writer deletes cache",
    "reader misses and reads db",
    "writer updates db",
    "reader fills cache",
])
simulate("Write first then delete", [
    "writer updates db",
    "writer deletes cache",
    "reader misses and reads db",
    "reader fills cache",
])
```

Output:

```text
Delete before writing
  writer deletes cache         db=1899 cache=-
  reader misses and reads db   db=1899 cache=-
  writer updates db            db=1499 cache=-
  reader fills cache           db=1499 cache=1899
  result: STALE
Write first then delete
  writer updates db            db=1499 cache=1899
  writer deletes cache         db=1499 cache=-
  reader misses and reads db   db=1499 cache=-
  reader fills cache           db=1499 cache=1499
  result: ok
```

When the cache is deleted first the reader slips in, reads the old price and writes it back into the cache after the update. The cache now holds 1899 until the TTL ends. When the database is written first the reader can only find the new price.

### 5.3 A real-world production example

> 💡 **Think**
> 
> An online shop caches product pages, category lists and search results. When a seller changes a price the product service commits the change, deletes the product key and increments the version for that category's lists. Search results keep a short TTL of a minute because they mix many products. Images and static pages on the CDN are purged through the CDN's API only when a product's photos change.

---

## 6. Code Implementation

Here is a runnable FastAPI app with an item cache and a version key for category lists. The cache is a small in-memory class with the same get, set, delete and incr calls as redis-py, so you can swap in redis.Redis without changing the endpoints.

```python
import json
import time

from fastapi import Depends, FastAPI, HTTPException, Response
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field


class InMemoryCache:
    def __init__(self):
        self._data = {}

    def get(self, key):
        item = self._data.get(key)
        if item is None or (item[1] and time.monotonic() >= item[1]):
            self._data.pop(key, None)
            return None
        return item[0]

    def set(self, key, value, ex=None):
        self._data[key] = (value, time.monotonic() + ex if ex else None)

    def delete(self, *keys):
        return sum(self._data.pop(k, None) is not None for k in keys)

    def incr(self, key):
        value = int(self.get(key) or 0) + 1
        self.set(key, str(value))
        return value


_cache = InMemoryCache()


def get_cache():
    return _cache


PRODUCTS = {
    1: {"id": 1, "name": "Pressure cooker", "category": "kitchen", "price": 1899},
    2: {"id": 2, "name": "Steel bottle", "category": "kitchen", "price": 599},
}
TTL = 300

app = FastAPI()


def list_version(cache, category: str) -> str:
    return cache.get(f"products:list:ver:{category}") or "0"


@app.get("/products/{product_id}")
def get_product(product_id: int, response: Response, cache=Depends(get_cache)):
    key = f"product:v1:{product_id}"
    cached = cache.get(key)
    if cached is not None:
        response.headers["X-Cache"] = "HIT"
        return json.loads(cached)
    product = PRODUCTS.get(product_id)
    if product is None:
        raise HTTPException(status_code=404, detail="Product not found")
    cache.set(key, json.dumps(product), ex=TTL)
    response.headers["X-Cache"] = "MISS"
    return product


@app.get("/categories/{category}/products")
def list_category(category: str, response: Response, cache=Depends(get_cache)):
    key = f"products:list:{category}:ver{list_version(cache, category)}"
    cached = cache.get(key)
    if cached is not None:
        response.headers["X-Cache"] = "HIT"
        return json.loads(cached)
    rows = [p for p in PRODUCTS.values() if p["category"] == category]
    cache.set(key, json.dumps(rows), ex=TTL)
    response.headers["X-Cache"] = "MISS"
    return rows


class PriceUpdate(BaseModel):
    price: int = Field(gt=0)


@app.put("/products/{product_id}/price")
def update_price(product_id: int, body: PriceUpdate, cache=Depends(get_cache)):
    product = PRODUCTS.get(product_id)
    if product is None:
        raise HTTPException(status_code=404, detail="Product not found")
    product["price"] = body.price
    cache.delete(f"product:v1:{product_id}")
    cache.incr(f"products:list:ver:{product['category']}")
    return product


client = TestClient(app)


def show(label, r):
    data = r.json()
    prices = data["price"] if isinstance(data, dict) else [p["price"] for p in data]
    print(f"{label:<28} {r.headers.get('x-cache', '-'):<5} {prices}")


show("GET product 1", client.get("/products/1"))
show("GET product 1 again", client.get("/products/1"))
show("GET kitchen list", client.get("/categories/kitchen/products"))
show("GET kitchen list again", client.get("/categories/kitchen/products"))
show("PUT price 1499", client.put("/products/1/price", json={"price": 1499}))
show("GET product 1 after update", client.get("/products/1"))
show("GET kitchen list after", client.get("/categories/kitchen/products"))
```

Output:

```text
GET product 1                MISS  1899
GET product 1 again          HIT   1899
GET kitchen list             MISS  [1899, 599]
GET kitchen list again       HIT   [1899, 599]
PUT price 1499               -     1499
GET product 1 after update   MISS  1499
GET kitchen list after       MISS  [1499, 599]
```

Before the update both the product and the list are hits. The PUT commits the new price, deletes product:v1:1 and increments the kitchen list version. The next product read misses and shows 1499. The list read uses the new version in its key so it also misses and shows the new price. The old list entry is never deleted. It just expires after its TTL because nothing uses its key any more.

---

## 7. Libraries & Ecosystem

- redis-py delete, incr and set with ex for item invalidation, version keys and TTLs.
- Redis pub/sub through publish and pubsub().subscribe for broadcasting invalidation messages to every instance.
- Debezium and other change data capture tools that turn database changes into events which can drive invalidation.
- CDN purge APIs from Cloudflare, CloudFront and Fastly for clearing copies at the edge.
- fastapi-cache2 which offers a clear function to remove cached entries by namespace or key.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Users see new data right after a change instead of after the TTL.
- You can keep longer TTLs and higher hit rates without serving stale data.
- Version keys invalidate whole groups of list keys with one INCR.
- The TTL still protects against write paths you forgot.

### 8.2 Limitations

- Every write path must remember to invalidate and new endpoints often forget.
- One change can affect many keys and finding all of them takes care.
- Small race windows remain, so stale data is rare but not impossible.
- Local caches on many servers need extra messaging to stay in sync.

### 8.3 Alternatives to consider

If a short period of staleness is acceptable a short TTL alone is far simpler and has no invalidation bugs. For data that must always be exact, such as payments and balances, do not cache it at all. For large systems consider driving invalidation from database change events so that application code cannot forget.

---

## 9. Best Practices

- Commit the database write first and delete the cache key after it.
- Delete keys rather than writing new values into the cache on update.
- Keep a TTL on every cached entry even with explicit invalidation.
- Use version keys for lists instead of deleting by pattern.
- Put invalidation in one shared function so every write path calls the same code.
- Add a test that updates data and checks that the next read returns the new value.

---

## 10. Real Company Usage

Facebook's paper Scaling Memcache at Facebook from NSDI 2013 describes a look-aside cache where web servers read from memcache, fall back to the database on a miss and delete keys on write rather than updating them. It also describes leases that stop stale values being set back into the cache, which is the race from example 5.2. Invalidations were driven from the database commit log so every region was kept in sync.

CDNs provide purge APIs for the same reason. Cloudflare, Amazon CloudFront and Fastly all let you remove cached URLs before their max-age ends. Fastly also supports surrogate keys so one purge call can clear every page tagged with a product ID.

---

## 11. Hands-on Project

Simulate two API instances. Each has a small local cache and both share one Redis-like cache. Instance A updates a price. Run it once without messaging and once with a pub/sub bus that tells every instance to drop the key.

```python
class Bus:
    def __init__(self):
        self.subscribers = []

    def subscribe(self, callback):
        self.subscribers.append(callback)

    def publish(self, message: str):
        for callback in self.subscribers:
            callback(message)


DB = {"product:1": 1899}
SHARED = {}


class ApiInstance:
    def __init__(self, name: str, bus: Bus | None):
        self.name = name
        self.local = {}
        self.bus = bus
        if bus is not None:
            bus.subscribe(self.on_invalidate)

    def on_invalidate(self, key: str):
        self.local.pop(key, None)

    def read(self, key: str):
        if key in self.local:
            return self.local[key], "local"
        if key in SHARED:
            self.local[key] = SHARED[key]
            return SHARED[key], "shared"
        value = DB[key]
        SHARED[key] = value
        self.local[key] = value
        return value, "db"

    def write(self, key: str, value):
        DB[key] = value
        SHARED.pop(key, None)
        self.local.pop(key, None)
        if self.bus is not None:
            self.bus.publish(key)


def scenario(use_bus: bool):
    DB["product:1"] = 1899
    SHARED.clear()
    bus = Bus() if use_bus else None
    a, b = ApiInstance("A", bus), ApiInstance("B", bus)
    print("with pub/sub" if use_bus else "without pub/sub")
    for inst in (a, b):
        print(f"  {inst.name} reads ->", inst.read("product:1"))
    a.write("product:1", 1499)
    print("  A writes 1499")
    for inst in (a, b):
        print(f"  {inst.name} reads ->", inst.read("product:1"))


scenario(use_bus=False)
scenario(use_bus=True)
```

Output:

```text
without pub/sub
  A reads -> (1899, 'db')
  B reads -> (1899, 'shared')
  A writes 1499
  A reads -> (1499, 'db')
  B reads -> (1899, 'local')
with pub/sub
  A reads -> (1899, 'db')
  B reads -> (1899, 'shared')
  A writes 1499
  A reads -> (1499, 'db')
  B reads -> (1499, 'shared')
```

Without pub/sub instance B keeps serving 1899 from its local cache even though the shared cache and the database are fresh. With pub/sub, A's message makes B drop its local copy so B reads the new price. With real Redis the same idea looks like the code below. invalidate_everywhere runs after a write. listen_for_invalidations runs in a background thread or task in every instance.

```python
import redis

r = redis.Redis(host="localhost", port=6379, decode_responses=True)
local_cache = {}


def invalidate_everywhere(key: str) -> None:
    r.delete(key)
    r.publish("cache-invalidate", key)


def listen_for_invalidations() -> None:
    pubsub = r.pubsub()
    pubsub.subscribe("cache-invalidate")
    for message in pubsub.listen():
        if message["type"] == "message":
            local_cache.pop(message["data"], None)
```

Now try this yourself. Add a TTL to the local caches so a missed message is still fixed eventually. Add a third instance and check that one publish reaches all of them. Invalidate a category list version through the bus as well.

---

## 12. Production Tips & Debugging

- If stale data appears after an update, find which write path made the change and check that it invalidates the right keys.
- Search the code for every place that writes the table and make each call the shared invalidation function.
- Compare the cache value and the database row with redis-cli GET and a SQL query to confirm which side is wrong.
- Remember that Redis pub/sub does not store messages. An instance that was restarting misses them, so local caches need short TTLs.
- Log each invalidation at DEBUG with the key so you can trace it when needed.

> **Note**
> 
> Deleting the cache key before writing the database, or adding a new admin endpoint that updates prices without calling the invalidation code. Both leave old prices in the cache until the TTL ends. Write first, delete after and keep invalidation in one shared function.

---

## 13. Summary

Cache invalidation removes cached copies when the source data changes. Delete on write gives fresh data right away and the TTL catches anything missed.

- Write to the database first and delete cache keys after.
- Prefer deleting keys over writing new values into the cache.
- Use version keys to invalidate lists and pub/sub to clear local caches on every instance.
- Always keep a TTL as a safety net.
- This completes the Caching module. The next module covers WebSockets for real-time two way communication between client and server.

