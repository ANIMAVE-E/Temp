# Hot Partitions

*Master High Level Design › Database Write Scaling*

Source: https://algorithmxlr8.io/hld/hot-partitions

An electricity company in Kanpur installs 2 million smart meters. Each meter sends a reading every 15 minutes. That works out to about 2,222 writes every second. The team stores readings in a managed NoSQL database that can scale to many thousands of writes per second.

The engineer who designed the table used the reading date as the partition key because the dashboard shows today's readings. On launch day writes start failing with throttling errors within minutes. The database as a whole is nearly idle. Every write is going to the single partition for today's date and that one partition has a limit of 1,000 writes per second.

The database had plenty of capacity. The key funnelled all of it through one narrow door.

![Meter readings with today's date as the key all go to the 30 October partition while partitions for other dates sit idle](../images/hot-partitions/overview.png)

*A time based key sends every write to one partition*

This topic explains **hot partitions**. You will learn the common causes from time based keys to big tenants and how to detect them. You will also learn the fixes including better keys and write sharding and time buckets and how databases split hot partitions automatically. The **Hot Keys** topic covers the cache version of this problem.

---

## 1. What Is a Hot Partition?

Distributed databases split data into partitions and spread them across machines. Each partition has a limit on how much traffic and data it can handle. A **hot partition** is one that receives far more traffic or holds far more data than the others.

When one partition is hot the total capacity of the system stops mattering. Requests for that partition queue or get throttled while other partitions sit idle. Adding more machines does not help because the hot data still lives in one partition.

> 💡 **Think of Toll Booths on a Highway**
> 
> A highway toll plaza has ten booths. A rule says vehicles must pick a booth by the first letter of the state on their number plate.
> 
> On a normal day this spreads traffic well. On the day of a big fair in Uttar Pradesh almost every vehicle has a UP plate and they all crowd into one booth. Nine booths stand empty while the queue at one stretches for kilometres.
> 
> **A hot partition is that one crowded booth. The fix is a rule that spreads vehicles evenly whatever the day.**

---

## 2. How Partitioning Spreads Load

Every partitioned database uses a **partition key** to decide where each row lives. There are two main ways to map keys to partitions.

| Method | How It Works | Strength | Weakness |
|---|---|---|---|
| Hash partitioning | Hash the key and use the hash to pick a partition | Spreads keys evenly | Range queries must touch every partition |
| Range partitioning | Each partition owns a continuous range of keys | Range scans are fast | Increasing keys pile onto the last partition |

Hash partitioning spreads different keys well but every request for the same key still goes to one place. Range partitioning keeps nearby keys together which is great for scans and dangerous for keys that grow over time. The **Sharding** topic covers both in depth.

---

## 3. Common Causes

Hot partitions almost always trace back to one of a few patterns.

| Cause | Example | Why It Is Hot |
|---|---|---|
| Time based key | Partition by today's date | All current writes share one value |
| Low cardinality key | Partition by order status or country | Only a handful of distinct values |
| Increasing key with range partitioning | Auto increment IDs or timestamps | Every insert goes to the last range |
| Skewed tenant or user | One huge customer in a business app | One key has far more data and traffic |
| Popular item | One phone model during a flash sale | Everyone reads and writes the same key |
| Oversized partition | All readings of one meter forever in one partition | Size grows until reads and repairs slow down |

![With range partitions on an increasing order ID every new order lands in the last range while hash partitions spread inserts about evenly across four buckets](../images/hot-partitions/range-vs-hash.png)

*Increasing keys overload the last range but hash evenly*

The increasing key problem catches many teams. MongoDB with a range shard key on an ObjectId and HBase with timestamp row keys both send every new write to the newest chunk or region. Google Spanner's documentation warns against increasing primary keys for the same reason.

---

## 4. Detecting Hot Partitions

Cluster wide averages hide hot partitions. You need per partition and per key views.

- **Throttling with spare capacity:** DynamoDB returning throughput exceeded errors while total usage is low is the classic sign.
- **Top keys:** DynamoDB CloudWatch Contributor Insights lists the most accessed and most throttled keys.
- **Node imbalance:** one Cassandra node or MongoDB shard at high CPU while the others are calm.
- **Top partitions:** Cassandra's nodetool toppartitions samples the busiest partitions on a node.
- **Partition sizes:** Cassandra table stats report the largest partition. MongoDB flags jumbo chunks that are too big to move.
- **Consumer lag per partition:** in Kafka one partition far behind the rest points to a hot key.

---

## 5. Hot Reads and Hot Writes

A partition can be hot because of reads or because of writes. The fixes differ.

| Kind | Example | Typical Fix |
|---|---|---|
| Hot reads | Everyone opens the same product page | Cache in front such as DAX or Redis or read replicas |
| Hot writes | Every meter updates today's total | Spread the key with write sharding or batching |
| Hot by size | One tenant with years of data in one partition | Time buckets or sub partitions |

Reads are usually easier. A cache with a short TTL absorbs almost any read hot spot as the **Hot Keys** topic explains. Writes must land somewhere durable so they need the key itself to change.

A simple number shows how skewed traffic is. Divide the load on the busiest partition by the average load across all partitions. A ratio near 1 is healthy. A ratio of 10 means one partition is doing ten times its share and will hit its limit long before the cluster does.

---

## 6. Fix One: Choose a Better Key

The best fix is a partition key with many distinct values that are accessed fairly evenly.

| Bad Key | Better Key | Why |
|---|---|---|
| Reading date | Meter ID | 2 million values each written once every 15 minutes |
| Order status | Order ID | Every order is a different value |
| Country | User ID | Millions of values spread across countries |
| Timestamp in a range store | Hash of the ID or a hashed shard key | New writes spread instead of piling at the end |

A better key often means rethinking queries. If the dashboard needs today's readings across all meters a separate index or aggregate table serves that view. Do not bend the main table's key to fit one dashboard.

---

## 7. Fix Two: Write Sharding

Sometimes a single logical key really is hot such as the total consumption for today. **Write sharding** splits it into several physical keys by adding a suffix.

![2,000 updates per second for 30 October spread over ten keys with suffixes 0 to 9 and a read fetches all ten and adds them up](../images/hot-partitions/write-sharding.png)

*Write sharding splits one hot key into many*

1. Pick a shard count N such as 10.
2. On every write append a suffix from 0 to N minus 1 such as 2026-10-30#7. Choose it at random or from a hash of the meter ID.
3. The writes now spread across N partitions.
4. To read the total query all N keys and combine the results.

A random suffix spreads writes best but every read must check all N keys. A suffix calculated from another field such as meter ID modulo 10 lets a reader that knows the meter go straight to one key. The cost is that skewed meters can still crowd one suffix. AWS recommends both forms in its DynamoDB guidance.

Choose N from the numbers. Divide the peak write rate for the key by what one partition can safely take and add some room. A key with 2,000 updates per second and a limit of 1,000 per partition needs at least 2 suffixes. Ten gives comfortable headroom for growth and bursts. More suffixes make reads more expensive so do not go far beyond what the math says.

---

## 8. Fix Three: Time Buckets

Time series data needs two things at once. Writes must spread and each partition must stay a sensible size.

- **Key by entity and time bucket:** use meter ID plus the day as the partition key. Each partition holds one meter's readings for one day which is 96 rows.
- **Pick the bucket size from volume:** a busy sensor might need hourly buckets while a quiet one can use monthly buckets.
- **Keep partitions bounded:** Cassandra guidance is to keep partitions well under about 100 MB so reads and repairs stay fast.
- **Query by bucket:** a request for a week of readings fetches seven partitions for one meter.

---

## 9. Fix Four: Isolate the Giants

Some skew comes from real world imbalance. One enterprise customer may have more data than ten thousand small ones.

- **Dedicated partitions or shards:** place the largest tenants on their own shard or cell.
- **Sub partition big keys:** split a huge tenant's data by a second field such as project ID.
- **Rate limit per key:** stop one tenant's burst from throttling everyone who shares its partition.

The **Noisy Neighbor Problem** topic covers this from the multi tenant angle.

---

## 10. Automatic Splitting

Modern databases fight hot partitions on their own up to a point.

| Database | What It Does |
|---|---|
| DynamoDB | Adaptive capacity lends unused throughput to hot partitions and it can split a partition that stays hot |
| Spanner and CockroachDB | Split ranges based on load and move them to less busy machines |
| MongoDB | Splits large chunks and the balancer moves chunks between shards |
| Bigtable and HBase | Split regions as they grow and rebalance them |

Automatic splitting cannot fix a single hot key. A partition can be split between two keys but never in the middle of one key. If every write uses the same key value the database cannot spread it. Only a key design change or write sharding can.

---

## 11. Changing a Partition Key Later

A partition key usually cannot be changed in place. Every row would have to move. Changing it is a migration in its own right.

1. Create a new table or collection with the better key.
2. Make the application write to both the old and the new table.
3. Backfill old rows into the new table in batches.
4. Compare counts and samples to confirm the copy is complete.
5. Switch reads to the new table and later stop writing to the old one.

This follows the expand and contract pattern from the **Database Migrations** topic. MongoDB 5.0 added a reshardCollection command that does much of this work inside the database. DynamoDB has no such command so a new table is the usual path. Getting the key right on day one saves weeks of this work.

---

## 12. Hot Partitions in Kafka

Kafka sends every message with the same key to the same partition. That keeps messages for one key in order. It also means one busy key loads one partition and one consumer.

- **Pick a key with many values** such as order ID rather than store ID when order across a whole store is not needed.
- **Split heavy keys:** add a suffix for the few keys known to be huge and accept that their order holds only within each suffix.
- **Watch lag per partition:** it shows hot keys before customers notice delays.

Adding more partitions or consumers does not help a single busy key. Its messages still go to one partition and only one consumer in a group reads that partition.

---

## 13. A Worked Example

The Kanpur meters send 2 million readings every 15 minutes. One DynamoDB partition can absorb about 1,000 writes per second of small items.

> 💡 **Dry Run**
> 
> - **Write rate:** 2,000,000 ÷ 900 seconds = about 2,222 writes per second.
> - **Key by date:** all of them hit one partition with a 1,000 write limit. More than half are throttled.
> - **Key by meter ID and day:** 2 million distinct partition keys each written once every 15 minutes. Load spreads across every partition the table has.
> - **Partition size:** 96 readings per meter per day at about 100 bytes each is under 10 KB per partition.
> - **Dashboard total for today:** a stream updates a daily total. With one key it would take 2,222 updates per second and be throttled.
> - **Write sharding the total:** 10 suffixes spread updates to about 222 per second per key. The dashboard reads 10 keys and adds them.
> - **Batching on top:** the stream processor sums a second of readings before each update so each suffix gets about 1 update per second.

| Design | Busiest Partition Load | Result |
|---|---|---|
| Partition key is the date | About 2,222 per second | Throttled |
| Meter ID with a day bucket | A handful of writes per second | Smooth |
| Daily total on one key | About 2,222 updates per second | Throttled |
| Daily total with 10 suffixes and batching | About 1 update per second per suffix | Smooth |

---

## 14. Common Mistakes

Most hot partitions are designed in on day one.

- **Partitioning by date or status:** a few values carry all the traffic.
- **Increasing keys in range partitioned stores:** every insert goes to the newest range.
- **Bending the key for one dashboard:** serve dashboards from indexes or aggregates instead.
- **Unbounded partitions:** one entity's data grows forever in one partition.
- **Trusting cluster averages:** a calm cluster can hide one partition at its limit.
- **Expecting automatic splitting to save one hot key:** splits happen between keys and never inside one.

---

## 15. Questions Interviewers Ask

Hot partitions come up in any design that uses sharded or NoSQL storage. These answers cover the usual follow ups.

- **What is a hot partition?** One partition receiving far more traffic or data than the rest so it hits its limits while others sit idle.
- **What causes them?** Time based or low cardinality keys and increasing keys in range partitioning and skewed tenants.
- **How do you detect one?** Throttling despite spare total capacity and per key metrics such as Contributor Insights.
- **How do you fix a hot write key?** Write sharding with suffixes and combine results on read.
- **How do you design keys for time series?** Entity ID plus a time bucket so writes spread and partitions stay small.
- **Why can automatic splitting not fix every case?** A partition can only be split between keys. A single hot key stays in one partition.

> **Golden Rule**
> 
> Pick partition keys with many values that are used evenly. When one logical key must stay hot split it into several physical keys and combine them on read.

---

## 16. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Hot partition | One partition carrying most of the load or data |
| Symptom | Throttling while total capacity is spare |
| Hash partitioning | Even spread but no cheap range scans |
| Range partitioning | Increasing keys overload the last range |
| Bad keys | Date and status and country |
| Good keys | High cardinality and evenly used |
| Write sharding | Add suffixes and read all of them |
| Time series | Entity ID plus a time bucket |
| Giants | Dedicated shards or sub partitions |
| Auto split | Works between keys and never inside one |
| Kafka | Same key means same partition and one consumer |
