# Caching

*SRE › Performance & Scalability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-caching

Samar was the only SRE on the catalogue team at an online kitchenware store in Hyderabad. Every product page called a catalogue API, and that API ran the same heavy PostgreSQL query again and again: product details, price, stock and ratings joined from five tables. On normal days nobody noticed. Then came the Diwali sale. Traffic jumped from 900 to 7,500 requests per second, database CPU sat at 96 percent, and p99 latency for product pages climbed from 180 ms to 2.4 seconds.

The quick fix was money. The team added four read replicas, and the AWS bill went up by about ₹2.1 lakh for the month. Latency improved a little, then got worse again when the 8 PM flash deal started. Samar looked at the query logs and found the painful truth: 92 percent of all reads were for the same 3,000 products, and the data for a product changed perhaps twice a day. The database was being asked the same question thousands of times a second. That was the week Samar learned caching properly.

![Map of this topic. At the top is a black header node, Caching. Below it, inside a dashed box, are six parts. What a cache is, a fast copy near you. Where caches live, browser, CDN and Redis. Cache patterns, cache aside and friends. TTL and invalidation, speed versus freshness. Measuring a cache, hit ratio and evictions. And interview questions, what they really ask.](../images/sre-caching/1796034439800-368557589.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Caching Actually Is

> 💡 **In one line**
> 
> Caching means keeping a copy of data that is expensive to fetch or compute in a faster place closer to the reader, so repeated requests are answered from the copy instead of the slow source, for a limited time you choose.

The fast place is usually memory: inside your app, in a shared store such as **Redis** or **Valkey**, or at a CDN edge close to the user. A read that finds the data in the cache is a **hit**. A read that does not is a **miss**, and it has to go to the source.

For an SRE, caching is one of the cheapest levers you have. It lowers latency for users and it removes load from the expensive component behind it. The price is that the copy can be *stale*, slightly out of date compared with the source. Every caching decision is a trade between speed and freshness.

---

## 2. Where Caches Live in a Request Path

A single page load can pass through several caches. The closer a cache is to the user, the faster a hit is, and the harder it is to clear when data changes.

![Caching layers from top to bottom: browser cache, controlled by Cache-Control on the device. CDN edge, such as CloudFront, Cloudflare or Akamai. App memory cache, small, per pod and very fast. Shared cache, Redis or Valkey at about 1 ms, highlighted in yellow. At the bottom, in black, the database, the source of truth and the slowest layer.](../images/sre-caching/1796034440509-760312031.png)

*Each layer catches some requests so the layer below sees fewer.*

| Layer | Typical hit time | Good for | Watch out for |
|---|---|---|---|
| Browser cache | 0 ms, no network | Images, CSS, JS with versioned names | You cannot clear it on the user's device |
| CDN edge | 10 to 40 ms | Static files, public API responses | Caching personal data for everyone |
| App memory cache | Under 0.1 ms | Tiny hot data like feature flags | Each pod has its own copy, so pods disagree |
| Redis or Valkey | About 1 ms in the same region | Query results, sessions, rate limits | Becomes a dependency that can fail |

On AWS the managed shared cache is **Amazon ElastiCache**, which today runs Valkey, Redis OSS or Memcached. Azure has **Azure Managed Redis** and Google Cloud has **Memorystore**. Valkey is the open source fork of Redis and speaks the same protocol.

---

## 3. Cache Patterns You Will Meet

The pattern decides who fills the cache and what happens on a write.

| Pattern | How reads work | How writes work | When to use it |
|---|---|---|---|
| Cache aside | App checks cache, on a miss reads the DB and fills the cache | App writes the DB, then deletes the cache key | The default for most services |
| Read through | A library or proxy fills the cache on a miss | Same as cache aside | When a framework handles caching for you |
| Write through | Reads come from the cache | Every write goes to cache and DB together | Data that is read right after it is written |
| Write behind | Reads come from the cache | Writes land in cache, DB is updated later | Counters and metrics, where losing a few writes is acceptable |

Samar chose **cache aside**. It is simple, the database stays the source of truth, and if Redis goes down the app can still read from the database, just slower.

![Cache aside read flow. First row: a request arrives for product 4821, the app checks Redis with GET product:4821, highlighted in yellow, and on a hit returns in about 1 ms, shown in black. On a miss the flow goes to the second row: query PostgreSQL, store a copy with SET using a TTL and jitter, highlighted in yellow, then return the data, shown in black, so the next read is a hit.](../images/sre-caching/1796034441258-41241596.png)

*Cache aside: the app owns the cache and fills it only on a miss.*

---

## 4. Hands On: Cache Aside With Redis

These commands work the same on Redis and Valkey. The outputs are from `redis-cli` connected to a local Redis 7 container; your values will differ.

```bash
redis-cli SET product:4821 '{"id":4821,"name":"Steel bottle 1L","price":349}' EX 300
redis-cli GET product:4821
redis-cli TTL product:4821
```

*`EX 300` sets a time to live of 300 seconds. `TTL` shows how many seconds are left before the key expires.*

```plaintext
OK
"{\"id\":4821,\"name\":\"Steel bottle 1L\",\"price\":349}"
(integer) 296
```

Now the same idea in application code. This is a small Python version using the `redis` client library. The database functions are stand ins for your real queries.

```python
import json
import random

import redis

r = redis.Redis(host="localhost", port=6379, decode_responses=True)
BASE_TTL = 300


def load_product_from_db(product_id):
    return {"id": product_id, "name": "Steel bottle 1L", "price": 349}


def save_price_to_db(product_id, new_price):
    return None


def get_product(product_id):
    key = f"product:{product_id}"
    cached = r.get(key)
    if cached is not None:
        return json.loads(cached)
    product = load_product_from_db(product_id)
    ttl = BASE_TTL + random.randint(0, 60)
    r.set(key, json.dumps(product), ex=ttl)
    return product


def update_price(product_id, new_price):
    save_price_to_db(product_id, new_price)
    r.delete(f"product:{product_id}")
```

*Read from the cache first, fill it on a miss, and delete the key after a write so the next read loads fresh data.*

- **TTL with jitter:** 300 seconds plus a random 0 to 60 means thousands of keys written together do not all expire in the same second.
- **Delete on write:** deleting is safer than updating the cached value, because two racing writers can leave an old value in place.

---

## 5. TTL, Invalidation and the Ways Caches Fail

The TTL is your freshness promise. A price that changes twice a day can live for 5 minutes. A stock count during a flash sale might need 10 seconds, or no cache at all.

| Failure mode | What happens | Common fix |
|---|---|---|
| Stampede | A hot key expires and 2,000 requests miss together and all hit the DB | Let one request refill using a lock, others wait or serve stale |
| Avalanche | Many keys share a TTL and expire at once | Add random jitter to every TTL |
| Penetration | Requests for IDs that do not exist always miss | Cache the empty result for a short time |
| Hot key | One key gets most traffic and overloads one shard | Add a small in app cache in front, or copy the key |
| Cold start | A new or flushed cache sends everything to the DB | Warm the top keys before shifting traffic |

Here is stampede protection with a short lock. `SET` with `nx=True` only succeeds if the lock key does not exist yet, so exactly one request rebuilds the value.

```python
import json
import time

import redis

r = redis.Redis(host="localhost", port=6379, decode_responses=True)


def load_product_from_db(product_id):
    return {"id": product_id, "name": "Steel bottle 1L", "price": 349}


def get_product_safely(product_id):
    key = f"product:{product_id}"
    lock_key = f"lock:{key}"
    for _ in range(50):
        cached = r.get(key)
        if cached is not None:
            return json.loads(cached)
        if r.set(lock_key, "1", nx=True, ex=10):
            try:
                product = load_product_from_db(product_id)
                r.set(key, json.dumps(product), ex=300)
                return product
            finally:
                r.delete(lock_key)
        time.sleep(0.05)
    return load_product_from_db(product_id)
```

*One request takes the lock and refills. The rest wait 50 ms and check again, for at most about 2.5 seconds.*

> 💡 **The real job of a cache**
> 
> Think of a cache as load protection, not just a speed trick. If removing the cache would melt the database, the cache is now critical infrastructure. It needs replicas, alerts and a plan for what happens when it is empty.

---

## 6. Measuring a Cache Like an SRE

A cache you do not measure is a guess. The three numbers that matter most are hit ratio, evictions and memory. Redis keeps counters for all of them.

```bash
redis-cli INFO stats | grep -E 'keyspace_(hits|misses)|evicted_keys|expired_keys'
redis-cli INFO memory | grep -E 'used_memory_human|maxmemory_human|maxmemory_policy'
```

*`INFO` returns sections of server statistics. `grep` keeps only the lines you care about.*

```plaintext
expired_keys:611204
evicted_keys:0
keyspace_hits:48213377
keyspace_misses:2891402
used_memory_human:1.21G
maxmemory_human:2.00G
maxmemory_policy:allkeys-lru
```

Hit ratio is hits divided by hits plus misses. Here that is 48.2 million divided by 51.1 million, about 94 percent. `evicted_keys:0` means Redis has not had to throw anything out for lack of memory.

Set the memory limit and eviction policy deliberately. A self managed Redis defaults to `noeviction`, which returns errors on writes once memory is full. For a pure cache, `allkeys-lru` is usually what you want.

```bash
redis-cli CONFIG SET maxmemory 2gb
redis-cli CONFIG SET maxmemory-policy allkeys-lru
```

*On ElastiCache you set these through a parameter group instead, because CONFIG is restricted on the managed service.*

The cache itself should be code too. This Terraform creates a two node Valkey group in Mumbai with failover and encryption.

```hcl
resource "aws_elasticache_replication_group" "catalog" {
  replication_group_id       = "catalog-cache"
  description                = "Product catalogue cache"
  engine                     = "valkey"
  engine_version             = "8.0"
  node_type                  = "cache.t4g.medium"
  num_cache_clusters         = 2
  automatic_failover_enabled = true
  multi_az_enabled           = true
  port                       = 6379
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
}
```

*One primary and one replica in different Availability Zones, so losing a node does not empty the cache.*

For the CDN layer, check headers with `curl -I`. Against an image served through CloudFront, the response looks like this; the hash and age will differ.

```bash
curl -sI https://cdn.example.in/img/bottle-4821.webp
```

```plaintext
HTTP/2 200
content-type: image/webp
cache-control: public, max-age=86400
age: 3412
x-cache: Hit from cloudfront
via: 1.1 3f2a9c1d7e5b.cloudfront.net (CloudFront)
```

`x-cache: Hit from cloudfront` confirms the edge served it, and `age` says the copy is 3,412 seconds old, well inside the 86,400 second `max-age`.

---

## 7. Samar's Sale, Fixed Properly

Two weeks before the next big sale, Samar rebuilt the catalogue path step by step.

1. **Find the repeated reads:** PostgreSQL `pg_stat_statements` showed one query making up 81 percent of total DB time.
2. **Agree on freshness:** the product team accepted prices up to 5 minutes old, and stock was moved to a separate uncached call.
3. **Add a shared cache:** a two node Valkey replication group on ElastiCache, created with Terraform.
4. **Use cache aside with jitter:** TTL of 300 seconds plus up to 60 random seconds, and delete on every price update.
5. **Protect hot keys:** the lock based refill for the 50 flash deal products.
6. **Warm and watch:** a job preloaded the top 3,000 products, and Grafana panels showed hit ratio, evictions and DB CPU.

On sale night traffic peaked at 8,200 requests per second. The hit ratio held at 94 percent, p99 for product pages stayed at 110 ms, and database CPU never crossed 35 percent. Samar removed three of the four read replicas the next week, and the monthly bill dropped by about ₹1.6 lakh.

---

## 8. Common Myths

**✅ Pros**

- Reality: a cache hides a slow query; fix the query and index too, then cache what is still hot.
- Reality: a high hit ratio is useless if users see wrong prices; freshness rules come first.
- Reality: a cache everything rely on needs replicas, alerts and a cold start plan.
- Reality: personal data must not be cached at a shared CDN without care for cache keys.

**❌ Cons**

- Myth: caching fixes any slow database.
- Myth: the higher the hit ratio, the better, no matter what.
- Myth: a cache is optional, so it does not need monitoring.
- Myth: you can put any API response behind a CDN.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No TTL on keys | Stale data lives forever and memory fills up | Give every key an expiry that matches business freshness |
| Same TTL for every key | Keys expire together and the DB gets a spike | Add random jitter to TTLs |
| Updating the cache on write instead of deleting | Racing writers leave an old value cached | Write the DB, then delete the key |
| Leaving maxmemory-policy as noeviction | Writes fail with OOM errors when memory is full | Use allkeys-lru for a pure cache |
| Treating cache errors as fatal | A Redis blip takes the whole service down | Fall back to the DB with timeouts and a circuit breaker |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is cache aside? | App reads cache, fills on miss, writes DB then deletes the key |
| How do you pick a TTL? | From the business freshness need, plus jitter to avoid mass expiry |
| What is a cache stampede and how do you stop it? | Hot key expiry causing a DB spike; locks, early refresh, serving stale |
| Which cache metrics do you alert on? | Hit ratio, evictions, memory, latency, connection errors |
| What happens if Redis goes down? | Fallback to DB, load shedding, replicas with automatic failover |

#### A weak answer and a strong one

> I would add Redis in front of the database to make it faster.

> I would first confirm the reads repeat and agree how stale the data can be. Then cache aside with Redis or Valkey, a TTL from that freshness need plus jitter, and delete on write. I would watch hit ratio and evictions, add lock based refill for hot keys, and make sure the service still works on the database if the cache fails. On a sale last year this kept p99 near 110 ms at 8,000 requests per second.

The strong answer starts from the data, names the trade off, covers failure and proves it with a number.

---

## 11. Try This Today

Build and measure a cache on your laptop in about 30 minutes, at no cost.

- **Start Redis:** run `docker run -d --name cache -p 6379:6379 redis:7`, or use the free Valkey image `valkey/valkey:8`.
- **Write the code:** copy the cache aside function above, and make `load_product_from_db` sleep for 0.2 seconds to fake a slow query.
- **Measure:** call it 1,000 times for 20 product IDs and time it with and without the cache.
- **Read the stats:** run `redis-cli INFO stats` and calculate your hit ratio from keyspace_hits and keyspace_misses.
- **Break it:** stop the container mid run and make your code fall back to the database instead of crashing.

---

## 12. Key Takeaways

- A cache keeps a fast copy of slow data and trades some freshness for speed and lower load.
- Caches live at many layers: browser, CDN, app memory, a shared Redis or Valkey, and the database itself.
- Cache aside with a TTL, jitter and delete on write is the safe default.
- Plan for stampedes, avalanches, hot keys and cold starts before they happen.
- Measure hit ratio, evictions and memory, and treat a critical cache as real infrastructure.
- Next up is **Secrets Management**, which shows how to keep passwords, API keys and certificates out of code and rotate them safely.
