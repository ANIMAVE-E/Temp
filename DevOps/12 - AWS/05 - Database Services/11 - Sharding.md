# Sharding

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-sharding

Aarav was the platform engineer at a GST invoicing SaaS company in Pune. About 38,000 small and mid sized businesses used the product to raise invoices and file returns, and every invoice landed in one Amazon RDS for PostgreSQL database. Then came the 10th and the 19th, the days before GSTR 1 and GSTR 3B were due, and every accountant seemed to log in at once.

On the last filing day, writes hit 14,000 inserts a second. CPU on the primary sat at 97%, commit latency went from 8 ms to over 900 ms, and the support team logged 2,300 tickets in six hours. Aarav had already moved to db.r6g.16xlarge, the biggest size in that family, at close to ₹5 lakh a month. Two read replicas helped the reports page but did nothing for writes, because every write still had to go to one primary. The data was 4.1 TB and growing by 300 GB a month. One machine was simply not enough any more.

![Map of this topic. A black header node, Sharding, points to six parts in a dashed box. What sharding is: data split across databases. Picking a shard key: hash, range or directory. When you need it: after the other steps. Aarav's month end: 14,000 writes a second. Sharding on AWS: the managed options. And interview questions: what they really ask.](../images/aws-sharding/1796033003719-76859461.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Sharding Actually Is

> 💡 **In one line**
> 
> Sharding splits one large dataset across several independent databases, called shards, so that each shard stores and serves only a slice of the rows and the total write capacity grows as you add shards.

Each shard is a complete database with its own CPU, memory, storage and primary. No single shard holds everything, and no single primary has to accept every write.

The column that decides where a row lives is the **shard key**. In a multi tenant SaaS it is usually `tenant_id` or `customer_id`. In a consumer app it is often `user_id`. Every query that includes the shard key can go straight to one shard. A query without it has to ask every shard and merge the answers, which is slow and fragile.

> **Note**
> 
> Sharding is horizontal scaling for the data itself. Read replicas copy the same data to more machines. Sharding gives each machine different data.

---

## 2. When You Actually Need It

Sharding adds work to the code, migrations, backups and on call. So it is the last step on the ladder, not the first.

| Option | What it fixes | What it does not fix |
|---|---|---|
| Scale up the instance | CPU, memory and IOPS limits, in minutes | Stops at the largest instance size |
| Read replicas | Heavy reads and reports | Writes still go to one primary |
| Caching with ElastiCache | Repeated reads of the same rows | Writes and fresh data |
| Partitioning a table | Huge tables, slow scans, old data cleanup | Still one server doing all the work |
| Sharding | Write throughput and total data size | Adds routing, cross shard queries and resharding |

Aarav had climbed every step, and the hot path was pure writes. That is the honest signal that sharding is the right tool.

---

## 3. Picking a Shard Key

The shard key decides everything that follows. A good key spreads both data and traffic evenly, and appears in almost every query. There are three common ways to map a key to a shard.

| Strategy | How it maps | Good for | Watch out for |
|---|---|---|---|
| Hash | hash(key) mod number of shards | Even spread of many small tenants | Changing the shard count moves most keys |
| Range | key ranges such as IDs 1 to 10,000 | Ordered data and range scans | New rows all land on the newest shard |
| Directory | a lookup table maps each key to a shard | Moving one tenant, pinning big tenants | The directory must be fast and highly available |

Aarav chose `tenant_id` as the shard key, because every invoice, customer and return belongs to exactly one business. Then Aarav combined hash and directory: a new tenant gets a shard by hash once, that choice is saved in a small DynamoDB table, and from then on the directory is the source of truth. One huge FMCG distributor with 9% of all writes got its own shard.

![How a request finds its shard. Top row from left: an API request where tenant-10007 saves an invoice, then the shard router inside the app, highlighted in yellow, then the tenant directory, a DynamoDB lookup table. The router sends the request down to shard 0, shown in black, where tenant-10007 lives. Next to it are shards 1 and 2, holding other tenants placed by hash, and shard 3, which has one big tenant pinned.](../images/aws-sharding/1796033004615-275465074.png)

*The app looks up the tenant once, then talks to exactly one shard.*

---

## 4. Routing Requests in the Application

With app level sharding on RDS or Aurora, the routing lives in your code. Here is a trimmed version of Aarav's router. The dictionary stands in for the DynamoDB directory, which the real service caches in memory for 60 seconds.

```python
import hashlib

SHARDS = {
    0: "inv-shard-0.cluster-c9xk2mq1lz4p.ap-south-1.rds.amazonaws.com",
    1: "inv-shard-1.cluster-c9xk2mq1lz4p.ap-south-1.rds.amazonaws.com",
    2: "inv-shard-2.cluster-c9xk2mq1lz4p.ap-south-1.rds.amazonaws.com",
    3: "inv-shard-3.cluster-c9xk2mq1lz4p.ap-south-1.rds.amazonaws.com",
}

DIRECTORY = {"tenant-00042": 3}


def shard_for(tenant_id: str) -> int:
    if tenant_id in DIRECTORY:
        return DIRECTORY[tenant_id]
    digest = hashlib.sha256(tenant_id.encode()).hexdigest()
    return int(digest, 16) % 3


for tenant in ["tenant-00042", "tenant-10007", "tenant-23311", "tenant-58120"]:
    n = shard_for(tenant)
    print(f"{tenant} -> shard {n} ({SHARDS[n].split('.')[0]})")
```

*router.py: pinned tenants come from the directory, everyone else is hashed across shards 0 to 2.*

Running `python3 router.py` on any machine with Python 3 prints this. The hash is stable, so the same tenant always lands on the same shard.

```plaintext
tenant-00042 -> shard 3 (inv-shard-3)
tenant-10007 -> shard 0 (inv-shard-0)
tenant-23311 -> shard 1 (inv-shard-1)
tenant-58120 -> shard 2 (inv-shard-2)
```

#### Why plain modulo hurts later

Pure `hash mod N` looks neat until you add a shard. This small experiment counts how many of 100,000 tenants would change shard when N goes from 4 to 5.

```python
import hashlib

tenants = [f"tenant-{i:05d}" for i in range(100000)]


def bucket(key: str, shards: int) -> int:
    return int(hashlib.sha256(key.encode()).hexdigest(), 16) % shards


moved = sum(1 for t in tenants if bucket(t, 4) != bucket(t, 5))
print(f"tenants: {len(tenants)}")
print(f"moved going from 4 to 5 shards: {moved} ({moved / len(tenants):.1%})")
```

*reshard.py*

```plaintext
tenants: 100000
moved going from 4 to 5 shards: 79985 (80.0%)
```

Eight out of ten tenants would need their data copied. That is why real systems use a directory, consistent hashing or many small virtual shards spread over servers, so only the moved pieces need copying.

---

## 5. Sharding Options on AWS

You do not always have to build sharding yourself. Several AWS services shard for you.

| Service | How it shards | What you decide |
|---|---|---|
| Amazon DynamoDB | Automatically spreads items over partitions by partition key | A partition key with many distinct values |
| Aurora PostgreSQL Limitless Database | Managed sharded tables behind routers in a DB shard group | Shard key per table, and maximum ACUs |
| ElastiCache for Redis OSS or Valkey, cluster mode | 16,384 hash slots spread across shards | Number of shards and replicas per shard |
| Amazon DocumentDB elastic clusters | Collections sharded by a shard key | Shard key and shard count |
| App level shards on RDS or Aurora | Your code routes to separate clusters | Everything: key, router, moves, backups |

#### DynamoDB: sharding you never see

DynamoDB hashes the partition key and places items on internal partitions. Each partition can serve up to 3,000 read capacity units and 1,000 write capacity units a second. If one key gets most of the traffic, such as a `date` key on filing day, that one partition becomes hot. The fix is **write sharding**: add a suffix like `2026-11-20#0` to `2026-11-20#9` so writes spread over ten keys, and read all ten when you need the whole day.

#### Aurora PostgreSQL Limitless Database

Limitless Database gives you sharded PostgreSQL tables without writing a router. You create an Aurora PostgreSQL cluster with the Limitless option, add a DB shard group, then mark tables as sharded or as small reference tables copied to every shard. Check Region availability before planning around it.

```bash
#!/usr/bin/env bash
set -euo pipefail

aws rds create-db-shard-group \
  --db-shard-group-identifier invoicing-shards \
  --db-cluster-identifier invoicing-limitless \
  --max-acu 768

psql "host=${LIMITLESS_ENDPOINT} dbname=postgres_limitless user=app" <<'SQL'
SET rds_aurora.limitless_create_table_mode = 'sharded';
SET rds_aurora.limitless_create_table_shard_key = '{"tenant_id"}';
CREATE TABLE invoices (
  tenant_id bigint NOT NULL,
  invoice_id bigint NOT NULL,
  amount_paise bigint NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (tenant_id, invoice_id)
);
SET rds_aurora.limitless_create_table_mode = 'reference';
CREATE TABLE gst_rates (
  hsn_code text PRIMARY KEY,
  rate numeric(5,2) NOT NULL
);
SQL
```

*The shard group caps compute at 768 ACUs. invoices is sharded by tenant_id, which must be part of its primary key. gst_rates is a reference table on every shard, so joins with it stay local.*

---

## 6. Hot Shards and Resharding

Even with a good key, load drifts. A tenant grows, a festival sale hits one region, or one shard simply gets unlucky. A **hot shard** is one doing much more work than the rest, and the whole product feels slow when it struggles. Aarav runs this check from an Amazon Linux bastion host every morning during filing week.

```bash
#!/usr/bin/env bash
set -euo pipefail

for n in 0 1 2 3; do
  host="inv-shard-${n}.cluster-c9xk2mq1lz4p.ap-south-1.rds.amazonaws.com"
  rows=$(psql "host=${host} dbname=invoicing user=readonly" -Atc \
    "SELECT count(*) FROM invoices WHERE created_at > now() - interval '1 hour'")
  cpu=$(aws cloudwatch get-metric-statistics \
    --namespace AWS/RDS --metric-name CPUUtilization \
    --dimensions Name=DBClusterIdentifier,Value="inv-shard-${n}" \
    --start-time "$(date -u -d '-1 hour' +%FT%TZ)" --end-time "$(date -u +%FT%TZ)" \
    --period 3600 --statistics Maximum \
    --query 'Datapoints[0].Maximum' --output text)
  echo "shard ${n}: ${rows} invoices in the last hour, peak CPU ${cpu}%"
done
```

*balance.sh: rows written in the last hour and peak CPU per shard.*

On the 19th of the month the output looked like this. Your numbers will differ.

```plaintext
shard 0: 11802113 invoices in the last hour, peak CPU 41.3%
shard 1: 12233890 invoices in the last hour, peak CPU 43.8%
shard 2: 19410276 invoices in the last hour, peak CPU 71.6%
shard 3: 4561034 invoices in the last hour, peak CPU 22.4%
```

Shard 2 was clearly hot. Because Aarav used a directory, the fix was to move a handful of tenants, not reshuffle the whole fleet.

![Moving one tenant to a new shard. Top row from left: pick the tenant with hot rows on shard 2. Copy its rows to the new shard, highlighted in yellow. Pause its writes for a few seconds only. Second row: copy the last changes and compare row counts, highlighted in yellow. Then update the directory so the tenant now points to shard 4, shown in black.](../images/aws-sharding/1796033005453-49885434.png)

*With a directory, resharding is a series of small tenant moves instead of one giant migration.*

---

## 7. Aarav's Month End, Done Properly

Here is how Aarav rolled sharding out over eight weeks, without a single big bang night.

1. **Prove the need:** CloudWatch showed write IOPS and CPU at the limit of the largest instance, with replicas already in use.
2. **Fix the schema:** added `tenant_id` to every table and every primary key, and removed joins across tenants from the hot path.
3. **Build the router:** a small library plus the DynamoDB directory table, with a 60 second cache.
4. **Create the shards:** four Aurora PostgreSQL clusters on db.r6g.4xlarge, each with one reader in another Availability Zone.
5. **Move tenants in waves:** 500 tenants first, then 5,000 a night, flipping the directory entry after each copy was verified.
6. **Rebuild reports:** cross tenant analytics now read from a nightly export in Amazon S3 queried with Athena, not from the shards.

After 14 fast growing tenants moved off shard 2 to a new shard 4, the next filing day peaked at 16,500 inserts a second, higher than ever before. The busiest shard reached 52% CPU and p99 commit latency stayed under 15 ms. Support logged 41 tickets, none about slowness. The monthly bill went up a little, but every shard now has a standby reader, and adding another shard is a planned afternoon, not an emergency.

> 💡 **What changed**
> 
> The database engine stayed the same PostgreSQL. What changed was that no single primary had to accept every write, and the shard key, tenant_id, was already in every query the app made.

---

## 8. Common Myths

**✅ Pros**

- Reality: most apps never need sharding; scale up, replicas and caching carry them far.
- Reality: a bad shard key creates hot shards that are as slow as one big database.
- Reality: DynamoDB shards automatically, but your partition key still decides whether it works well.
- Reality: queries without the shard key hit every shard and get slower as you add shards.

**❌ Cons**

- Myth: every growing startup should shard early.
- Myth: more shards always means more speed.
- Myth: with DynamoDB you never think about partitions.
- Myth: after sharding, every query gets faster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharding before scaling up | Months of complexity for a problem a bigger instance solves | Climb the ladder: bigger class, replicas, cache, then shard |
| Using created_at or a status as the key | All new writes hit one shard | Use a key with many values, like tenant_id or user_id |
| Plain hash mod N with no plan | Adding a shard moves about 80% of data | Use a directory, consistent hashing or virtual shards |
| Running reports across all shards | Slow scatter gather queries and timeouts | Export to S3 or a warehouse for analytics |
| One shared backup and restore plan | Restoring one shard leaves others out of step | Test per shard restores and track the directory version |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Sharding vs partitioning? | Separate databases on separate servers vs pieces of one table inside one database |
| How do you choose a shard key? | High cardinality, even traffic, present in almost every query |
| What is a hot shard and how do you fix it? | One shard overloaded; move tenants via a directory or split the key |
| Why not just add read replicas? | Replicas scale reads only; writes still hit one primary |
| How does DynamoDB handle this? | Partitions by partition key; write sharding with suffixes for hot keys |

#### A weak answer and a strong one

> Sharding means splitting the database into many databases so it becomes faster. We can shard by ID.

> Sharding splits data across independent databases by a shard key so write capacity and storage grow with the number of shards. I would only do it after scaling up and adding replicas, because it costs us cross shard queries and resharding work. For a multi tenant SaaS I would pick tenant_id, store tenant to shard mappings in a directory so I can move one hot tenant at a time, and keep analytics off the shards. On AWS I would also look at Aurora Limitless or DynamoDB before writing my own router.

The strong answer explains the trade off, names a real key with a reason and thinks about day two problems.

---

## 11. Try This Today

You can see sharding work on your laptop in about 30 minutes, for free.

- **Start three databases:** `docker run -d --name shard0 -e POSTGRES_PASSWORD=dev -p 5433:5432 postgres:17`, then the same for shard1 on port 5434 and shard2 on port 5435.
- **Create the table:** make an `invoices` table with `tenant_id` and `invoice_id` as the primary key on all three.
- **Route writes:** change `router.py` to connect with psycopg and insert 10,000 invoices for random tenants into the right shard.
- **Check balance:** count rows per shard with `psql -h localhost -p 5433 -U postgres -c 'SELECT count(*) FROM invoices'` and the other two ports.
- **Then break it:** make one tenant write 50% of the rows and watch that shard become hot. Pin it to its own shard in the directory.

---

## 12. Key Takeaways

- Sharding splits one dataset across independent databases so writes and storage scale out.
- Use it only after scaling up, read replicas and caching stop being enough.
- The shard key must have many values, spread traffic evenly and appear in almost every query.
- A directory or consistent hashing keeps resharding to small moves instead of an 80% reshuffle.
- DynamoDB, Aurora PostgreSQL Limitless, ElastiCache cluster mode and DocumentDB elastic clusters shard for you, but the key is still your call.
- Next up is **Partitioning**, which splits one big table into pieces inside a single database, a simpler tool that solves a different problem.
