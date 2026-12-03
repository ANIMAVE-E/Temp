# ElastiCache

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-elasticache

Yuvan was the DevOps engineer at a quick commerce grocery startup in Chennai. The app showed about 6,000 products, and every home screen, search and category page asked the Aurora PostgreSQL cluster for product names, prices and stock. At the evening peak between 7 and 9 PM the app sent 9,000 queries a second, and most of them asked for the same 400 popular products again and again.

The cluster had grown to one writer and three readers, and the database line on the AWS bill was ₹4.2 lakh a month. Reader CPU still touched 85% at peak, and the p95 time for the home screen API was 1.8 seconds. Then the finance team asked why the bill kept growing when the product list had barely changed in a year.

Yuvan realised the database was answering the same question thousands of times a minute. What the team needed was a cache, and on AWS that means Amazon ElastiCache.

![Map of this topic. A black header node named ElastiCache points to six parts. In memory caching, why it is so fast, in yellow. Cache aside pattern, hits, misses and TTLs, in yellow. Valkey, Redis and Memcached, picking an engine. Serverless or nodes, two ways to run it. Yuvan's catalogue fix, fewer reads and a lower bill. Interview questions, what they really ask, in grey.](../images/aws-elasticache/1796033794607-622080152.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ElastiCache Actually Is

> 💡 **In one line**
> 
> Amazon ElastiCache is a fully managed in memory data store on AWS that runs Valkey, Redis OSS or Memcached for you, so your app can read hot data in under a millisecond instead of asking the database every time.

A database keeps data on disk and does work for every query: parse SQL, plan, read pages, build rows. A cache keeps ready made answers in RAM and returns them by key. Reading from memory over the VPC usually takes well under a millisecond, while even a fast database query takes a few milliseconds and uses CPU you pay for.

ElastiCache handles the parts nobody enjoys: patching the engine, replacing failed nodes, failover, backups and monitoring. You connect with the normal client libraries for Valkey, Redis or Memcached. The app code stays the same as it would be with a self managed server.

- **Valkey:** the open source fork of Redis, run by the Linux Foundation. It is the recommended engine on ElastiCache and costs less than Redis OSS.
- **Redis OSS:** the original engine, still supported for existing apps.
- **Memcached:** a simple multi threaded key value cache with no replication or persistence.

---

## 2. The Cache Aside Pattern

The most common way to use a cache is **cache aside**, also called lazy loading. The app checks the cache first, and only on a miss does it go to the database and save the answer for next time.

![Cache aside flow from top to bottom. The app needs product 812 and runs GET product:812. A yellow decision asks: is it in the cache? On a hit, the app goes straight to return the product, shown in black, and a hit takes under a millisecond. On a miss, the app queries the database, Aurora, in a few milliseconds. Then it stores the result in the cache with SET and a 300 second TTL, in yellow, and returns the product.](../images/aws-elasticache/1796033796188-760160186.png)

*Only the first request for a key reaches the database. The rest are served from memory.*

- **Cache hit:** the key exists, so the app returns it straight away.
- **Cache miss:** the key is missing or expired, so the app reads the database and writes the result into the cache.
- **TTL:** time to live. The key expires on its own after a set time, which limits how stale data can get.
- **Invalidation:** when data changes, the app deletes the key so the next read fetches fresh data.

Here is the pattern in Python using the `redis` client library, which works with Valkey too.

```python
import json
import os

import psycopg
import redis

cache = redis.Redis(host=os.environ["CACHE_HOST"], port=6379, ssl=True, decode_responses=True)
db = psycopg.connect(os.environ["DATABASE_URL"])


def get_product(product_id):
    key = f"product:{product_id}"
    cached = cache.get(key)
    if cached:
        return json.loads(cached)
    with db.cursor() as cur:
        cur.execute("SELECT id, name, price, stock FROM products WHERE id = %s", (product_id,))
        row = cur.fetchone()
    if row is None:
        return None
    product = {"id": row[0], "name": row[1], "price": float(row[2]), "stock": row[3]}
    cache.set(key, json.dumps(product), ex=300)
    return product


def update_price(product_id, price):
    with db.cursor() as cur:
        cur.execute("UPDATE products SET price = %s WHERE id = %s", (price, product_id))
    db.commit()
    cache.delete(f"product:{product_id}")
```

*`ex=300` sets a 300 second TTL. `update_price` deletes the key after the database commit, so nobody sees the old price for long.*

> **Note**
> 
> The other common pattern is **write through**, where every database write also updates the cache. It keeps the cache fresh but fills memory with data nobody may read. Many teams use cache aside with a TTL and delete on update.

---

## 3. Serverless or Node Based

ElastiCache offers two ways to run a cache.

|  | ElastiCache Serverless | Node based cluster |
|---|---|---|
| You choose | Just a name, engine and network | Node type, number of shards and replicas |
| Scaling | Automatic, for memory and requests | You add nodes, shards or bigger types |
| Billing | Data stored per GB hour plus ElastiCache Processing Units (ECPUs) | Per node hour, reserved nodes for discounts |
| High availability | Built in, data copied across AZs | You enable Multi AZ and replicas |
| Best for | New apps, spiky or unknown load | Steady, large workloads tuned for cost |

Creating a serverless Valkey cache takes one command. It assumes private subnets and a security group that allows port 6379 from the app servers.

```bash
aws elasticache create-serverless-cache \
  --serverless-cache-name catalog-cache \
  --engine valkey \
  --major-engine-version 8 \
  --subnet-ids subnet-0a12b34c56d78e901 subnet-0f98e76d54c32b109 \
  --security-group-ids sg-0c1d2e3f4a5b6c7d8 \
  --region ap-south-1
```

```bash
aws elasticache describe-serverless-caches \
  --serverless-cache-name catalog-cache \
  --query 'ServerlessCaches[0].[Status,Endpoint.Address,Endpoint.Port]' \
  --output text
```

After a few minutes the output looks like this; your endpoint will differ.

```plaintext
available	catalog-cache-x7k2pq.serverless.aps1.cache.amazonaws.com	6379
```

> **Note**
> 
> Serverless caches always use TLS. Connect with `--tls` in the CLI and `ssl=True` in client libraries, or the connection hangs and times out.

---

## 4. A Node Based Cluster With Terraform

For steady, heavy load, Yuvan's team later moved to a node based Valkey **replication group**: one primary node for writes and one replica in another AZ that takes over if the primary fails.

```hcl
resource "aws_elasticache_replication_group" "catalog" {
  replication_group_id       = "catalog-cache"
  description                = "Product catalogue cache"
  engine                     = "valkey"
  engine_version             = "8.0"
  node_type                  = "cache.r7g.large"
  num_cache_clusters         = 2
  port                       = 6379
  parameter_group_name       = "default.valkey8"
  subnet_group_name          = "catalog-private"
  security_group_ids         = ["sg-0c1d2e3f4a5b6c7d8"]
  automatic_failover_enabled = true
  multi_az_enabled           = true
  transit_encryption_enabled = true
  at_rest_encryption_enabled = true
  snapshot_retention_limit   = 3
}

output "primary_endpoint" {
  value = aws_elasticache_replication_group.catalog.primary_endpoint_address
}

output "reader_endpoint" {
  value = aws_elasticache_replication_group.catalog.reader_endpoint_address
}
```

*Two cache clusters means one primary and one replica. Multi AZ places them in different Availability Zones.*

- **num_cache_clusters = 2:** a single shard with one primary and one replica, which is cluster mode disabled.
- **automatic_failover_enabled:** promotes the replica if the primary fails, and the primary endpoint follows it.
- **snapshot_retention_limit = 3:** keeps three days of daily snapshots.

![Replication group in two rows. Top row: app servers send reads and writes to the primary endpoint, in yellow, which always points at the primary node in ap-south-1a. Bottom row: the primary copies data asynchronously to a replica node in ap-south-1b. If the primary fails, automatic failover makes the replica the new primary, shown in black.](../images/aws-elasticache/1796033797230-100217612.png)

*Apps use the primary endpoint, so failover does not need a config change.*

When one shard is not enough memory, you turn on **cluster mode**. The keyspace is then split across many shards, each with its own primary and up to five replicas, and apps connect through a single configuration endpoint.

---

## 5. Working With the Cache From the Command Line

Connect from an EC2 instance in the same VPC with `valkey-cli`. Caches are never reachable from the public internet.

```bash
valkey-cli -h catalog-cache-x7k2pq.serverless.aps1.cache.amazonaws.com -p 6379 --tls
```

```plaintext
catalog-cache-x7k2pq.serverless.aps1.cache.amazonaws.com:6379> SET product:812 '{"name":"Aavin Milk 500 ml","price":27}' EX 300
OK
catalog-cache-x7k2pq.serverless.aps1.cache.amazonaws.com:6379> GET product:812
"{\"name\":\"Aavin Milk 500 ml\",\"price\":27}"
catalog-cache-x7k2pq.serverless.aps1.cache.amazonaws.com:6379> TTL product:812
(integer) 296
```

Valkey is more than a key value store. Sorted sets make live leaderboards simple, which is why the fantasy cricket team from the DynamoDB lesson would keep their match rankings here. The prompt is shortened to `>` below.

```plaintext
> ZADD match:ipl-final 86 user:u1042 112 user:u3310 75 user:u0007
(integer) 3
> ZINCRBY match:ipl-final 4 user:u1042
"90"
> ZRANGE match:ipl-final 0 2 REV WITHSCORES
1) "user:u3310"
2) "112"
3) "user:u1042"
4) "90"
5) "user:u0007"
6) "75"
```

#### Metrics to watch in CloudWatch

| Metric | What it tells you | Worry when |
|---|---|---|
| CacheHitRate | Share of reads served from the cache | It drops below about 80% for hot data |
| Evictions | Keys removed because memory was full | It grows steadily |
| EngineCPUUtilization | CPU used by the engine thread | It stays above about 80% |
| DatabaseMemoryUsagePercentage | Memory used on a node | It nears 100% on node based clusters |
| ElastiCacheProcessingUnits | ECPUs used by a serverless cache | It jumps far above normal |

---

## 6. Valkey, Redis OSS or Memcached

| Need | Valkey or Redis OSS | Memcached |
|---|---|---|
| Data types | Strings, hashes, lists, sets, sorted sets, streams | Strings only |
| Replication and failover | Yes, replicas and Multi AZ | No |
| Backups | Snapshots | No |
| Pub/sub and Lua scripts | Yes | No |
| Threads | Mostly single command thread, with IO threads | Multi threaded |
| Default port | 6379 | 11211 |

For a new project, pick Valkey unless you have a reason not to. Memcached makes sense only for a plain, throwaway cache where losing everything on a restart is fine.

---

## 7. Mistakes and Myths

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No TTL on cached keys | Memory fills up and stale data lives forever | Always set a TTL that matches how fast data changes |
| Updating the database but not the cache | Customers see old prices | Delete the key after the database commit |
| Caching per user data with shared keys | One user sees another user's cart | Put the user ID in the key |
| Treating the cache as the source of truth | A failover or eviction loses data for good | Keep the database as the source of truth |
| Connecting without TLS to a TLS cache | Connections hang and time out | Use --tls and ssl=True |
| Many keys expiring at the same second | A burst of misses hits the database together | Add a little random jitter to TTLs |

#### Common myths

**✅ Pros**

- Reality: a cache helps only data that is read far more often than it changes.
- Reality: Valkey and Redis can keep snapshots and replicas, but the database stays the source of truth.
- Reality: ElastiCache lives inside your VPC and is reached only from inside it.
- Reality: a few rupees of cache can save lakhs of database capacity.

**❌ Cons**

- Myth: adding a cache always makes every page faster.
- Myth: a cache can replace the database entirely.
- Myth: you can connect to ElastiCache from your laptop over the internet.
- Myth: a cache is just one more cost on the bill.

---

## 8. Yuvan's Catalogue, Fixed

Here is what Yuvan's team did over two sprints.

1. **Measure first:** Performance Insights showed 400 product queries making up 81% of reads.
2. **Create the cache:** a serverless Valkey cache in the same VPC, port 6379 open only from app servers.
3. **Add cache aside:** product reads used `product:<id>` keys with a 300 second TTL plus 0 to 30 seconds of jitter.
4. **Invalidate on write:** the pricing service deleted the key after every price commit.
5. **Roll out slowly:** 10% of traffic first, watching CacheHitRate and the database CPU.
6. **Shrink the database:** two of the three Aurora readers were removed once reads dropped.

A week later the hit rate was 96%, database queries at peak fell from 9,000 to about 450 a second, and the p95 for the home screen dropped from 1.8 seconds to 120 ms. The database bill fell by ₹2.3 lakh a month while the cache cost about ₹28,000.

> 💡 **The real lesson**
> 
> The cache did not make the database faster. It made most requests skip the database entirely, which is why both speed and cost improved together.

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is cache aside? | Check cache, read DB on miss, write back with TTL, delete on update |
| How do you handle stale data? | TTLs, invalidation after commit, short TTL for fast changing data |
| Valkey or Memcached? | Data types, replication, failover and backups versus simple multi threaded cache |
| What is a cache stampede? | Many misses at once for the same key; fix with jitter and locking |
| Serverless or node based? | Unknown or spiky load versus steady load tuned for cost |

#### A weak answer and a strong one

> ElastiCache is a cache from AWS that makes the application faster by storing data in memory.

> ElastiCache runs Valkey, Redis OSS or Memcached as a managed service inside the VPC. I use cache aside: read from the cache, fall back to the database on a miss, write back with a TTL and delete the key after updates. On a grocery app this took the hit rate to 96%, cut database queries by 95% and let us remove two Aurora readers.

---

## 10. Try This Today

You can learn the commands for free on your own laptop, because Valkey is open source.

- **Start Valkey:** `docker run -d --name valkey -p 6379:6379 valkey/valkey:8`
- **Connect:** `docker exec -it valkey valkey-cli`
- **Practise:** run `SET` with `EX 30`, then `TTL` a few times and watch the key expire.
- **Build a leaderboard:** use `ZADD`, `ZINCRBY` and `ZRANGE ... REV WITHSCORES` for five players.
- **Cache aside:** run the Python function from this lesson against a local PostgreSQL container and count hits and misses.

---

## 11. Key Takeaways

- ElastiCache is a managed in memory store running Valkey, Redis OSS or Memcached inside your VPC.
- Cache aside with TTLs and delete on update is the pattern most teams start with.
- Serverless suits unknown or spiky load; node based clusters suit steady, tuned workloads.
- Watch CacheHitRate, Evictions and engine CPU, and keep the database as the source of truth.
- A good cache cuts both latency and database cost, because most reads never reach the database.
- Next up is **Redshift**, which moves from fast lookups to analysing billions of rows in a data warehouse.
