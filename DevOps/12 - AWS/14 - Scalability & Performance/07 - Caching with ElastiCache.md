# Caching with ElastiCache

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-caching-with-elasticache

Advik was a DevOps engineer at an online fashion marketplace in Hyderabad. Every product page called the same API, and that API ran a query on an Amazon RDS for PostgreSQL database to fetch name, price and stock. On a normal day that was fine. On the first evening of the Diwali sale, 40,000 shoppers arrived in under ten minutes.

Database CPU jumped to 96%. The product API's p95 latency went from 180 ms to 1.8 seconds, and the checkout page started timing out because it shared the same database. The quick fix on the table was moving the database to an instance twice the size, which would have added about ₹60,000 a month. Advik looked at the query logs and saw something odd: the top 500 products made up 85% of all reads, and their prices changed maybe twice a day. The database was answering the same question thousands of times a minute. That is exactly the problem a cache solves.

![Map of this topic. In the centre is Caching with ElastiCache. Around it are six parts: what a cache does, memory before the database. Engines and modes, Valkey, Redis and Memcached. Hands on setup, CLI and Python. Cache aside, the usual pattern. TTLs and eviction, keeping data fresh. And interview questions, what they really ask.](../images/aws-caching-with-elasticache/1796034019276-723760759.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ElastiCache Actually Is

> 💡 **In one line**
> 
> Amazon ElastiCache is a managed in memory data store, running Valkey, Redis OSS or Memcached, that keeps frequently read data in RAM so your application can fetch it in about a millisecond instead of asking the database every time.

A cache is a small, fast copy of data that lives closer to your application than the real source. The real source, usually a database, stays the **source of truth**. The cache only holds copies, and those copies can be thrown away at any time without losing anything important.

ElastiCache takes care of the parts nobody enjoys running: patching, node replacement, replication, failover, backups and monitoring. You get an endpoint inside your VPC and talk to it with a normal Valkey, Redis or Memcached client.

---

## 2. Why a Cache Takes So Much Load Off

Reading from RAM over a fast local network is far quicker than running a SQL query that parses, plans, reads pages and sends rows back. More importantly, every hit is one query the database never sees.

|  | Without a cache | With a 94% hit rate |
|---|---|---|
| Reads reaching PostgreSQL per minute | about 120,000 | about 7,200 |
| Typical read latency | 20 to 60 ms per query | around 1 ms on a hit |
| What a sale spike hits first | The database | The cache, which scales out easily |
| Cost of more read capacity | A bigger database instance | A cache sized for hot data only |

The numbers above are from Advik's own dashboards; yours will depend on traffic and query shape. The pattern holds everywhere, though. Caching works best when the same data is read many times between changes.

---

## 3. Engines and Deployment Options

ElastiCache offers three engines. **Valkey** is the open source fork of Redis run by the Linux Foundation, and AWS now recommends it for new caches, with lower prices than Redis OSS on ElastiCache. Existing Redis clients work with Valkey because the commands and protocol are the same.

|  | Valkey | Redis OSS | Memcached |
|---|---|---|---|
| Data types | Strings, hashes, lists, sets, sorted sets, streams | Same as Valkey | Plain strings only |
| Replication and failover | Yes, with replicas | Yes, with replicas | No |
| Persistence and backups | Snapshots supported | Snapshots supported | No |
| Default port | 6379 | 6379 | 11211 |
| Typical use | New caches, sessions, leaderboards | Existing Redis workloads | Simple key value caching |

You also choose how capacity is managed. **ElastiCache Serverless** scales automatically and bills for data stored and ElastiCache Processing Units (ECPUs). **Node based clusters** let you pick instance types such as `cache.r7g.large`, a number of replicas, and whether cluster mode shards data across several primaries. Serverless is the easier start; node based gives tighter cost control at steady, high load.

---

## 4. The Cache Aside Pattern

Most applications use **cache aside**, also called lazy loading. The app checks the cache first, and only on a miss does it query the database and save the result for next time.

![Cache aside read path in two rows. First row: a request for GET /products/1042 arrives. The app checks the cache with GET product:1042, highlighted in yellow. On a hit, shown in black, it returns in about 1 ms. Second row, reached on a miss: the app queries PostgreSQL, which takes about 40 ms, then stores the result in the cache with SET and EX 300, highlighted in yellow, then returns to the user, and the next read is a hit.](../images/aws-caching-with-elasticache/1796034021276-935310998.png)

*Only misses reach the database. Every miss fills the cache for the requests that follow.*

Here is the version Advik shipped, using the `redis` Python client, which works with Valkey unchanged.

```python
import json
import os

import psycopg
import redis

cache = redis.Redis(
    host=os.environ["CACHE_HOST"],
    port=6379,
    ssl=True,
    decode_responses=True,
)
db = psycopg.connect(os.environ["DATABASE_URL"])

TTL_SECONDS = 300


def get_product(product_id: int) -> dict:
    key = f"product:{product_id}"
    cached = cache.get(key)
    if cached is not None:
        return json.loads(cached)

    with db.cursor() as cur:
        cur.execute(
            "SELECT id, name, price, stock FROM products WHERE id = %s",
            (product_id,),
        )
        row = cur.fetchone()
    if row is None:
        return {}

    product = {"id": row[0], "name": row[1], "price": float(row[2]), "stock": row[3]}
    cache.set(key, json.dumps(product), ex=TTL_SECONDS)
    return product


def update_price(product_id: int, new_price: float) -> None:
    with db.cursor() as cur:
        cur.execute(
            "UPDATE products SET price = %s WHERE id = %s",
            (new_price, product_id),
        )
    db.commit()
    cache.delete(f"product:{product_id}")
```

*`ssl=True` is required because ElastiCache Serverless only accepts TLS connections. `ex=300` sets a five minute TTL.*

The other common pattern is **write through**, where every database write also writes the cache. It keeps the cache warm but fills it with data nobody may read. Many teams combine cache aside for reads with a delete on write, as `update_price` does.

---

## 5. Creating a Cache with the AWS CLI

ElastiCache lives inside your VPC and has no public endpoint. You pass private subnets and a security group that allows port 6379 only from the app servers.

```bash
aws elasticache create-serverless-cache \
  --serverless-cache-name catalog-cache \
  --engine valkey \
  --major-engine-version 8 \
  --subnet-ids subnet-0a1b2c3d4e5f60718 subnet-0f1e2d3c4b5a69788 \
  --security-group-ids sg-0c4d8e2f1a3b5c7d9 \
  --region ap-south-1
```

*A serverless Valkey cache in Mumbai. No instance type, no shard count.*

```bash
aws elasticache describe-serverless-caches \
  --serverless-cache-name catalog-cache \
  --region ap-south-1 \
  --query 'ServerlessCaches[0].[Status,Endpoint.Address,Endpoint.Port]' \
  --output text
```

*Check status and read the endpoint once creation finishes.*

```plaintext
available	catalog-cache-x7k2pq.serverless.aps1.cache.amazonaws.com	6379
```

That output is from AWS CLI v2 a few minutes after creation; the endpoint name will differ in your account. For a node based cluster with one replica in another Availability Zone, the command looks like this.

```bash
aws elasticache create-replication-group \
  --replication-group-id catalog-cache-nodes \
  --replication-group-description "Product catalog cache" \
  --engine valkey \
  --engine-version 8.0 \
  --cache-node-type cache.r7g.large \
  --num-cache-clusters 2 \
  --automatic-failover-enabled \
  --multi-az-enabled \
  --transit-encryption-enabled \
  --cache-subnet-group-name catalog-cache-subnets \
  --security-group-ids sg-0c4d8e2f1a3b5c7d9 \
  --region ap-south-1
```

*Two nodes: one primary and one replica. If the primary fails, the replica is promoted automatically.*

---

## 6. Talking to the Cache and Reading Its Health

From an EC2 instance in the same VPC, `valkey-cli` (or `redis-cli`) lets you poke the cache directly. Always pass `--tls` when encryption in transit is on.

```bash
valkey-cli --tls -h catalog-cache-x7k2pq.serverless.aps1.cache.amazonaws.com -p 6379
SET product:1042 '{"id":1042,"name":"Linen Kurta","price":1499.0,"stock":37}' EX 300
GET product:1042
TTL product:1042
```

*Connect, then type the three commands at the prompt: store a value with a five minute expiry, read it back, and check how many seconds remain.*

```plaintext
OK
"{\"id\":1042,\"name\":\"Linen Kurta\",\"price\":1499.0,\"stock\":37}"
(integer) 287
```

The most important number is the **hit rate**. On a node based cluster you can read the raw counters with `INFO stats`; the output below is from Advik's primary node after a sale evening.

```bash
valkey-cli --tls -h master.catalog-cache-nodes.x7k2pq.aps1.cache.amazonaws.com -p 6379 INFO stats | grep keyspace
```

```plaintext
keyspace_hits:18452231
keyspace_misses:1104467
```

That works out to about 94.4% hits. In CloudWatch, watch `CacheHitRate`, `Evictions`, `DatabaseMemoryUsagePercentage` and `EngineCPUUtilization` for node based caches, and `ElastiCacheProcessingUnits` and `BytesUsedForCache` for serverless.

---

## 7. TTLs, Invalidation and Eviction

A cache that never changes becomes a cache that lies. There are three tools to keep it honest.

- **TTL:** every key expires after a set time. Short TTLs mean fresher data and more misses; long TTLs mean the opposite.
- **Invalidation:** when the source data changes, delete the key so the next read loads the new value.
- **Eviction:** when memory fills up, the engine removes keys according to `maxmemory-policy`. The ElastiCache default is `volatile-lru`, which only evicts keys that have a TTL.

![Invalidation flow from top to bottom. A seller changes a price and the admin panel saves 1,299. The app writes to PostgreSQL, so the source of truth is updated. Then it deletes the cache key with DEL product:1042, highlighted in yellow. The next read misses and the app loads the new row. Finally the fresh value is cached with a new 300 second TTL, shown in black.](../images/aws-caching-with-elasticache/1796034022668-906112634.png)

*Delete on write keeps prices correct without waiting for the TTL to run out.*

> 💡 **What changed**
> 
> Advik did not touch the database size. The same db.r6g.xlarge instance now saw about 7,200 reads a minute instead of 120,000. The cache absorbed the repetition, and the database was left with the work only it can do.

Advik rolled it out in this order before the second sale weekend:

1. **Measure:** list the top queries and how often their data changes.
2. **Create:** a serverless Valkey cache in the app's private subnets.
3. **Wrap one endpoint:** product reads go through `get_product` with a 300 second TTL.
4. **Invalidate:** every price or stock update deletes its key.
5. **Spread expiries:** add a random 0 to 60 seconds to each TTL so hot keys do not all expire together.
6. **Watch:** alarms on `CacheHitRate` below 80% and on database CPU.

On the next sale evening, 52,000 shoppers arrived. Database CPU peaked at 31%, product API p95 stayed at 120 ms, and checkout never slowed down. The bigger database was never needed.

---

## 8. Common Myths

**✅ Pros**

- Reality: the database stays the source of truth; the cache only holds copies.
- Reality: a cache helps most with repeated reads, not with writes or one off queries.
- Reality: stale data is a design choice you control with TTLs and invalidation.
- Reality: ElastiCache is private to your VPC and should still use TLS and auth.

**❌ Cons**

- Myth: once data is in Redis or Valkey you can drop the database.
- Myth: adding a cache makes every slow endpoint fast.
- Myth: caching always means users see old prices.
- Myth: a cache inside the VPC does not need security.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Caching keys with no TTL | With volatile-lru they never evict and writes fail with OOM errors | Give almost every key a TTL |
| Same TTL on every hot key | They expire together and stampede the database | Add random jitter to TTLs |
| Updating the database but not the cache | Users see old prices for the full TTL | Delete the key on every write |
| Connecting without --tls | Connections hang or get refused | Use TLS clients and ssl=True |
| Caching huge objects | Memory fills fast and network time grows | Cache only the fields the page needs |

---

## 10. Interview Questions on This Topic

Caching appears in almost every system design round and in many AWS interviews.

| Question | What a strong answer includes |
|---|---|
| What is cache aside? | Read cache first, query the database on a miss, then fill the cache with a TTL |
| How do you keep a cache consistent? | TTLs plus delete on write, and the database as source of truth |
| Valkey or Memcached? | Valkey for data types, replication and failover; Memcached for plain multithreaded key value |
| What is a cache stampede? | Many misses on one hot key at once; fix with TTL jitter or a lock |
| Which metrics do you watch? | Hit rate, evictions, memory usage, engine CPU, connections |

#### A weak answer and a strong one

> I would put Redis in front of the database to make it faster.

> I would use ElastiCache for Valkey with cache aside for hot reads like product pages, a TTL of a few minutes with jitter, and delete the key whenever the row changes. I would watch CacheHitRate and evictions in CloudWatch. In a Diwali sale this took database reads from about 120,000 to 7,200 a minute without resizing the database.

The strong answer names the pattern, explains how freshness is handled, mentions what is monitored and ends with a measured result.

---

## 11. Try This Today

You can practise every pattern here for free on your laptop with Docker, no AWS bill involved.

- **Start Valkey:** run `docker run -d --name valkey -p 6379:6379 valkey/valkey:8`.
- **Open the CLI:** run `docker exec -it valkey valkey-cli`, then try `SET` with `EX 30`, `GET` and `TTL` and watch the key vanish.
- **Measure hits:** run `INFO stats` before and after a few reads and compare `keyspace_hits` and `keyspace_misses`.
- **Build cache aside:** adapt the Python above with `ssl=False` and host `localhost`, using a small SQLite or PostgreSQL table, and time the first and second calls.
- **Clean up:** run `docker rm -f valkey` when done.

---

## 12. Key Takeaways

- ElastiCache keeps hot data in memory so repeated reads skip the database.
- Valkey is the recommended engine for new caches; Memcached suits plain key value caching only.
- Cache aside with TTLs and delete on write is the pattern most teams use.
- Hit rate, evictions and memory usage tell you whether the cache is doing its job.
- The database stays the source of truth, and the cache can always be rebuilt.
- Next up is **Database Scaling**, which covers read replicas, bigger instances and sharding for the load a cache cannot absorb.
