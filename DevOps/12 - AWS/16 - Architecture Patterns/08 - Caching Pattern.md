# Caching Pattern

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-caching-pattern

Shaurya was a DevOps engineer at an online pharmacy in Bengaluru. The product catalogue had about 40,000 medicines and wellness items, stored in an Amazon RDS for PostgreSQL database on a `db.r6g.xlarge`. Every product page, search result and cart called that database directly. On normal days it ran at around 35% CPU.

Then came the monsoon health sale, starting at 8 PM. Within ten minutes the database CPU hit 98%, page loads went from 300 milliseconds to over 6 seconds, and checkouts began timing out. The analytics team later estimated about ₹18 lakh in abandoned carts that evening. When Shaurya looked at the query logs, the surprise was how repetitive the load was: around 3,000 popular products made up 92% of all reads, and the same rows were being read tens of thousands of times a minute.

The first suggestion in the review was to move to a database four times bigger, which would add roughly ₹2.4 lakh a month to the bill. Shaurya suggested something cheaper and faster: stop asking the database the same question again and again. That is the caching pattern.

![Map of this topic. A black header node, Caching Pattern, points to six parts. Fast copies, answering repeats from memory. Where caches live, at the edge, in the API and in memory. Strategies, cache aside and more. Building it on AWS with Valkey and CloudFront. Staying correct with TTLs, deletes and stampede protection. And interview questions, what they really ask.](../images/aws-caching-pattern/1796024085527-849047506.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Caching Pattern Actually Is

> 💡 **In one line**
> 
> The caching pattern keeps a temporary copy of frequently read data in a faster place, such as memory or an edge location, so repeated requests are answered from that copy instead of going back to the slower source every time.

A cache works because real traffic is uneven. A few products, a few profiles and a few config values get most of the reads. If you answer those from memory in about a millisecond, the database only handles the long tail and the writes.

Two numbers describe every cache. The **hit rate** is the share of reads answered from the cache. The **TTL**, time to live, is how long a copy is kept before it expires. A high hit rate saves load. A short TTL keeps data fresh. Most of caching is choosing the balance between the two for each kind of data.

> A cache is a bet that the next request will look like the last one. For popular data, that bet almost always wins.

---

## 2. Where Caches Live on AWS

A request can be cached at several layers. The earlier the layer, the more work it saves.

| Layer | AWS service | Good for | Typical TTL |
|---|---|---|---|
| Browser | Cache-Control headers from your app or S3 | Images, CSS, JS with versioned file names | Days to a year |
| Edge | Amazon CloudFront | Static files and public, same for everyone API responses | Seconds to days |
| API | API Gateway REST API caching | Repeated GET calls with the same parameters | Up to 1 hour |
| In memory store | Amazon ElastiCache for Valkey, Redis OSS or Memcached | Product data, sessions, leaderboards, rate limits | Seconds to hours |
| Database side | DynamoDB Accelerator (DAX) | Microsecond reads in front of DynamoDB | Minutes |
| Inside the process | A local map or LRU in the app | Tiny, rarely changing config | Seconds to minutes |

Read replicas are often mentioned next to caches, but they are different. A replica is a full copy of the database that still runs every query. A cache stores ready answers and skips the query entirely.

---

## 3. Cache Aside: The Strategy You Will Use Most

In **cache aside**, also called lazy loading, the application owns the logic. The cache does not know the database exists.

![Cache aside flow from top to bottom. First row: a request for GET /products/4417 reaches the app server, which checks the cache first. Below it the app calls GET product:4417 on the yellow Valkey cache. From the cache, a hit, shown in black, returns in about 1 millisecond. A miss reads the row from RDS, then stores a copy with SET and a 300 second TTL, shown in yellow, before returning.](../images/aws-caching-pattern/1796024086248-7698023.png)

*The first reader pays the database cost. Everyone after it gets the copy.*

1. The app asks the cache for the key, for example `product:4417`.
2. On a **hit**, it returns the cached value straight away.
3. On a **miss**, it reads from the database.
4. It stores the result in the cache with a TTL, then returns it.
5. When the data changes, the app updates the database and **deletes** the cache key, so the next read loads the fresh value.

Cache aside is popular because it is simple and safe: if the cache goes down, the app still works, just slower. The cost is that every first read after an expiry or delete is a miss.

---

## 4. Other Caching Strategies Compared

| Strategy | How writes work | Strength | Weakness |
|---|---|---|---|
| Cache aside | Write to DB, delete the cache key | Simple, cache can fail safely | First read after a change is slow |
| Read through | Cache library loads from DB on a miss | App code stays clean | Needs a library or service that supports it |
| Write through | Write to cache and DB together | Cache is always fresh after writes | Every write is slower, cold data gets cached |
| Write behind | Write to cache, DB updated later in batches | Very fast writes | Data loss risk if the cache fails before flushing |

For a product catalogue, cache aside with short TTLs is the usual answer. Write behind suits things like view counters where losing a few increments is fine. Payments and stock levels at checkout should always come from the database of record.

---

## 5. Building It on AWS

#### Create the cache

Shaurya picked **ElastiCache Serverless for Valkey**. Valkey is the open source fork of Redis, it speaks the same protocol, and on ElastiCache it costs less than Redis OSS. Serverless means no node sizes to choose: it scales with load and you pay for data stored and requests processed.

```bash
aws elasticache create-serverless-cache \
  --serverless-cache-name catalog-cache \
  --engine valkey \
  --subnet-ids subnet-0a1b2c3d4e5f60718 subnet-0b2c3d4e5f6071829 \
  --security-group-ids sg-0c3d4e5f607182930
```

*Runs in two private subnets. The security group should allow port 6379 only from the app servers.*

A few minutes later the cache is *available* and has an endpoint such as `catalog-cache-x7k2qa.serverless.aps1.cache.amazonaws.com`. Serverless caches always use TLS in transit.

#### Cache aside in Python

```python
import json
import os
import random

import psycopg
import redis

cache = redis.Redis(host=os.environ["CACHE_HOST"], port=6379, ssl=True, decode_responses=True)
DB_DSN = os.environ["DB_DSN"]
TTL_SECONDS = 300
MISSING_TTL_SECONDS = 60


def load_from_db(product_id: int):
    with psycopg.connect(DB_DSN) as conn:
        row = conn.execute(
            "SELECT id, name, mrp_paise, pack_size FROM products WHERE id = %s",
            (product_id,),
        ).fetchone()
    if row is None:
        return None
    return {"id": row[0], "name": row[1], "mrp_paise": row[2], "pack_size": row[3]}


def get_product(product_id: int):
    key = f"product:{product_id}"
    cached = cache.get(key)
    if cached is not None:
        return json.loads(cached)
    product = load_from_db(product_id)
    if product is None:
        cache.set(key, "null", ex=MISSING_TTL_SECONDS)
        return None
    cache.set(key, json.dumps(product), ex=TTL_SECONDS + random.randint(0, 60))
    return product


def update_price(product_id: int, mrp_paise: int) -> None:
    with psycopg.connect(DB_DSN) as conn:
        conn.execute("UPDATE products SET mrp_paise = %s WHERE id = %s", (mrp_paise, product_id))
    cache.delete(f"product:{product_id}")
```

*The redis-py client works with Valkey. Note the random extra seconds on the TTL and the short TTL for missing products.*

Three details matter here. The random jitter stops thousands of keys written at the same moment from expiring together. Caching a missing product as `null` for 60 seconds stops bots hammering the database with fake IDs. And `update_price` deletes the key instead of writing the new value, which avoids two writers racing to set different values.

#### Looking inside the cache

```bash
valkey-cli -h catalog-cache-x7k2qa.serverless.aps1.cache.amazonaws.com -p 6379 --tls GET product:4417
valkey-cli -h catalog-cache-x7k2qa.serverless.aps1.cache.amazonaws.com -p 6379 --tls TTL product:4417
```

From an EC2 instance in the same VPC the output looks like this; your values will differ.

```plaintext
"{\"id\": 4417, \"name\": \"Vitamin D3 60K Capsules\", \"mrp_paise\": 14900, \"pack_size\": \"4 capsules\"}"
(integer) 287
```

#### Edge caching with CloudFront

Product images and the category JSON that is the same for every visitor went behind Amazon CloudFront with the managed *CachingOptimized* cache policy. When the marketing team swapped sale banners, Shaurya cleared just that folder.

```bash
aws cloudfront create-invalidation --distribution-id E2QWRTY7UIOP12 --paths "/banners/*"
```

```plaintext
{
    "Location": "https://cloudfront.amazonaws.com/2020-05-31/distribution/E2QWRTY7UIOP12/invalidation/I3K9X2M8QZ4B7C",
    "Invalidation": {
        "Id": "I3K9X2M8QZ4B7C",
        "Status": "InProgress",
        "CreateTime": "2026-11-28T14:05:31.512000+00:00",
        "InvalidationBatch": {
            "Paths": {
                "Quantity": 1,
                "Items": [
                    "/banners/*"
                ]
            },
            "CallerReference": "cli-1795874731-402211"
        }
    }
}
```

For files that change often, versioned names like `app.4f9c2.js` are better than invalidations: a new name is a new cache entry, so nothing needs clearing.

---

## 6. Staying Correct: TTLs, Deletes and Stampedes

Programmers have long joked that cache invalidation is one of the hardest problems in computing. In practice three habits handle most of it.

- **Pick TTLs per data type:** product names for 5 minutes, prices for 1 minute during a sale, stock on the product page for 15 seconds, and stock at checkout never cached.
- **Delete on write:** every code path that changes a product deletes its key. A TTL is the safety net if a delete is ever missed.
- **Protect hot keys:** when a very popular key expires, thousands of requests can miss at the same moment and all hit the database. This is a cache stampede.

![Cache stampede and the fix, top to bottom. A hot key, product:4417, expires at 8:00 PM. Then 2,000 requests miss in the same second. On one side, without a lock, shown in grey, the database gets 2,000 identical queries. On the other side, with a SET NX lock, shown in yellow, one request rebuilds the value, the others wait 50 milliseconds and then read the cache, and the database sees only 1 query while the cache is warm again, shown in black.](../images/aws-caching-pattern/1796024086992-949198742.png)

*One lock key turns 2,000 identical database queries into one.*

```python
import json
import time


def get_product_safe(cache, load_from_db, product_id: int):
    key = f"product:{product_id}"
    for _ in range(20):
        cached = cache.get(key)
        if cached is not None:
            return json.loads(cached)
        if cache.set(f"lock:{key}", "1", nx=True, ex=10):
            try:
                product = load_from_db(product_id)
                cache.set(key, json.dumps(product), ex=300)
                return product
            finally:
                cache.delete(f"lock:{key}")
        time.sleep(0.05)
    return load_from_db(product_id)
```

*SET with NX only succeeds for the first caller. The lock expires in 10 seconds even if that caller crashes.*

---

## 7. Shaurya's Sale, Replayed Properly

Six weeks later the winter wellness sale started at 8 PM. This is how Shaurya prepared.

1. **Measure first:** query logs confirmed the top 3,000 products made up most reads, so caching them was worth it.
2. **Add the cache:** ElastiCache Serverless for Valkey in private subnets, with cache aside for product data and stampede locks on hot keys.
3. **Warm it:** at 7:45 PM a small script read the top 3,000 products once, so the sale started with a full cache.
4. **Set TTLs by risk:** names 5 minutes, sale prices 60 seconds, page stock 15 seconds, checkout straight from RDS.
5. **Watch the right graphs:** CloudWatch `CacheHitRate` for the cache next to RDS `CPUUtilization` and app latency.

Traffic that night was 30% higher than the monsoon sale. The cache hit rate held at about 96%, database CPU peaked at 24%, and pages loaded in around 150 milliseconds. The cache cost roughly ₹25,000 for the month, about a tenth of the bigger database that was proposed.

> 💡 **What changed**
> 
> The database was the same size as on the bad night. What changed was that it no longer answered the same question 50,000 times a minute. The cache absorbed the repetition, and the database was left with the work only it can do: writes, checkouts and the long tail of rare reads.

> **Note**
> 
> A cache must never be the only copy of important data. If you could not rebuild every key from the database, it is not a cache, it is an unreliable database. Keep orders, payments and stock of record in the real data store.

---

## 8. Common Myths

**✅ Pros**

- Reality: caching helps when reads repeat; for unique or write heavy traffic it adds cost without benefit.
- Reality: with TTLs, deletes on write and no caching at checkout, users rarely see stale data that matters.
- Reality: cache aside apps keep working if the cache fails, only slower, so plan database headroom for that.
- Reality: a cache in front of a bad query still runs the bad query on every miss; fix the query too.

**❌ Cons**

- Myth: caching always makes every system faster.
- Myth: caching means users will see wrong prices.
- Myth: if the cache dies, the whole site goes down.
- Myth: a cache removes the need to tune slow queries.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No TTL on keys | Stale data lives forever and memory fills up | Always set a TTL, even a long one |
| Same TTL for every key written together | Thousands expire at once and hit the database | Add random jitter to TTLs |
| Caching checkout stock or payments | Customers buy items that are already sold out | Read critical data from the database of record |
| Updating the cache value on write | Racing writers leave an old value in the cache | Delete the key and let the next read reload it |
| Cache open to the internet | Anyone can read or wipe your data | Private subnets, tight security group, TLS and auth |
| Watching only cache CPU | A falling hit rate goes unnoticed until the DB melts | Alert on hit rate and database load together |

---

## 10. Interview Questions on This Topic

Caching shows up in most system design rounds and many AWS interviews.

| Question | What a strong answer includes |
|---|---|
| Explain cache aside. | Read cache, on miss load DB and set with TTL, on write update DB then delete key |
| How do you keep a cache consistent? | TTLs per data type, delete on write, never cache critical writes |
| What is a cache stampede? | Hot key expiry causing many misses at once; fix with locks, jitter, early refresh |
| Which AWS services would you use? | CloudFront at the edge, ElastiCache for Valkey or Redis OSS, DAX for DynamoDB |
| What happens if the cache goes down? | Cache aside falls back to the DB, so keep DB headroom and alarms |

#### A weak answer and a strong one

> I would add Redis to make the app faster because memory is faster than disk.

> First I would check that reads repeat; in our case 3,000 products were 92% of reads. Then cache aside with ElastiCache for Valkey: read the key, on a miss load from RDS and set with a jittered TTL, and on updates write the database and delete the key. Hot keys get a SET NX lock against stampedes, checkout reads stay on the database, and we alert on hit rate next to RDS CPU. Images and shared JSON go on CloudFront.

The strong answer starts from evidence, names the strategy and the consistency rules, and covers failure cases instead of only saying memory is fast.

---

## 11. Try This Today

Feel the effect of a cache on your own laptop in about 20 minutes, at no cost.

- **Start Valkey:** with `docker run -d --name valkey -p 6379:6379 valkey/valkey:8`.
- **Write a slow function:** in Python that sleeps 0.5 seconds to imitate a database query and returns a product dictionary.
- **Add cache aside:** using the `get_product` shape from this lesson, without TLS for the local container.
- **Time it:** call the same product 100 times and compare the first call with the rest.
- **Watch expiry:** set a 10 second TTL, run `TTL product:1` in `docker exec -it valkey valkey-cli`, and see the next call become slow again.
- **Clean up:** with `docker rm -f valkey`.

---

## 12. Key Takeaways

- The caching pattern answers repeated reads from a faster copy so the source does less work.
- Hit rate and TTL are the two numbers that describe every cache.
- Cache aside is the default: read the cache, load on a miss, delete the key on write.
- Use jittered TTLs, negative caching and locks on hot keys, and never cache checkout stock or payments.
- On AWS, combine CloudFront at the edge with ElastiCache for Valkey for application data.
- Next up is **Queue-Based Architecture**, which shows how putting a queue between services absorbs bursts of work that even a good cache cannot.
