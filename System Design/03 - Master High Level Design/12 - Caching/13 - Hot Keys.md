# Hot Keys

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/hot-keys

A cricket score app is built by a small team in Visakhapatnam. It stores live scores in a Redis cluster with 10 shards. Each shard can handle about 100,000 operations per second so the cluster can handle about a million.

During an India and Pakistan match the app gets 400,000 score reads every second. The cluster as a whole is only 40% busy. Yet the app slows to a crawl and the score lags by a full over.

Every one of those reads asks for the same key. That one key lives on one shard. Nine shards sit almost idle while the tenth is flattened.

![App servers send 400,000 reads each second to shard 3 which holds the match key while the other shards get about 5,000 each](../images/hot-keys/overview.png)

*One hot key overloads one shard while the rest sit idle*

This topic explains **hot keys**. It covers why they happen and how to find them and why sharding cannot fix them. It then walks through every common technique that spreads their load for reads and for writes.

---

## 1. What Is a Hot Key?

A hot key is a single key that gets a much larger share of traffic than the others. It can be hot for reads such as a live score or a celebrity profile. It can be hot for writes such as a like counter on a viral post.

Sharding spreads different keys across machines. It does nothing for a single key because every request for that key goes to the same shard. Adding more shards does not help at all.

> 💡 **Think of a Railway Enquiry Counter**
> 
> A big station has ten enquiry counters. On a normal day people spread across all of them.
> 
> One evening every person in the queue wants to know about the same delayed Rajdhani. The station has a rule that only counter 3 answers questions about that train. Counter 3 has a queue out of the door while the other nine clerks sit idle.
> 
> **A hot key is that delayed train. More counters do not help until the answer about that one train is given out in more places.**

A related problem is the **big key**. It is a single key with a very large value such as a list with a million items. A big key can overload one shard through memory and network bandwidth even with modest request counts. Many fixes in this topic help both.

---

## 2. Why Hot Keys Happen

Real traffic is never spread evenly. Popularity usually follows a power law also called a Zipf distribution. A small number of items get most of the requests and a long tail of items gets very few.

Here is how uneven it gets. Take 1 million keys whose popularity follows a classic Zipf pattern. The top 1% of keys receive about 68% of all requests. The single most popular key alone receives about 7%. In a 10 shard cluster each shard expects about 10% of traffic. The shard holding that one key carries about 16% before any special event even starts.

| Source | Example | Hot For |
|---|---|---|
| Live events | A match score or an election result | Reads |
| Famous accounts | A film star's profile or latest post | Reads |
| Viral content | Likes and views on one trending reel | Writes |
| Flash sales | Stock count of one phone model at 12 noon | Reads and writes |
| Shared settings | A feature flag key read by every request | Reads |
| Global counters | Total orders today or a rate limit key for a huge customer | Writes |

Some of these are permanent such as a settings key. Others last a few hours such as a match. The fix often depends on which kind you face.

---

## 3. Finding Hot Keys

Hot keys often hide behind healthy looking averages. You need per shard and per key signals.

- **Shard imbalance:** one shard at 100% CPU while the others are at 10% is the classic sign.
- **Per key counters:** sample requests and count the top keys every minute.
- **Built in tools:** Redis can list hot keys with redis-cli --hotkeys when the server uses an LFU eviction policy. The OBJECT FREQ command shows how often one key is used.
- **Client side tracking:** app servers record the keys they ask for most and report them to monitoring.
- **Network per shard:** one shard sending far more bytes than the rest often points to a big key.

Avoid the MONITOR command on a busy production Redis. It streams every command and can cut throughput badly on the very shard you are trying to save.

Some hot keys can be predicted. A big match or a product launch or a famous person posting will create one. Plan for those before the event starts. Large shopping companies go further and run systems that spot a hot key within seconds and push it into every app server's local cache automatically.

---

## 4. Fixing Read Hot Keys

Most hot keys are read heavy. These fixes reduce or spread the reads.

### 4.1 Local Cache in Each App Server

Keep a copy of the hot value in the memory of each app server for a short time such as one second. Almost all reads are served from local memory and only a few reach Redis. The **Multi-Level Caching** topic covers this pattern in depth.

![Each of 200 app servers keeps the score in memory for one second so Redis shard 3 sees about 200 reads per second](../images/hot-keys/local-cache.png)

*A short local cache turns 400,000 reads into about 200*

The cost is freshness. Each server may show a value up to one TTL old and different servers may briefly show different values. For a cricket score a one second delay is fine. For a bank balance it is not.

Redis 6 added client side caching with the CLIENT TRACKING feature. The server remembers which keys each client has cached and sends a message when one of them changes. Clients can then keep values longer without the risk of serving stale data.

### 4.2 Copies of the Key

Store several copies of the value under different keys such as score:m1:0 to score:m1:9. The copies land on different shards. Each read picks one copy at random. Every write must update all copies.

Pick the number of copies from the load. If the hot key gets 400,000 reads per second and one shard can safely take 50,000 you need at least 400,000 ÷ 50,000 = 8 copies. Round up and add a little room.

Watch out for hash tags in Redis Cluster. A key such as score:{m1}:0 puts only the part inside the braces through the hash so every copy lands on the same slot. Copies must not share a hash tag. Also check where the copies land since two of them can end up on the same shard by chance.

### 4.3 Read Replicas

Add replicas to the hot shard and let reads go to them. In Redis Cluster a client must send READONLY on a replica connection before it can read there. This helps but it scales slowly because each replica is a full copy of the whole shard and not just the hot key.

### 4.4 Coalesce Identical Reads

When many requests ask for the same key at the same moment an app server can send one request and share the answer. The **Request Coalescing** topic explains how.

| Read Fix | Best For | Main Cost |
|---|---|---|
| Local cache | Values that can be a second or two old | Brief staleness across servers |
| Copies of the key | Values that must come from Redis | Every write updates all copies |
| Read replicas | Shards with several warm keys | A full copy of the shard per replica |
| Request coalescing | Bursts of identical misses | Small extra wait for the followers |

---

## 5. Fixing Write Hot Keys

Writes are harder because every write must land somewhere that keeps the truth.

### 5.1 Split Counters

Break one counter into many sub counters. Each write updates a random one. A read adds them all up.

![50,000 likes per second are spread over 16 sub counters and the total is the sum of all of them](../images/hot-keys/split-counter.png)

*A split counter turns one hot write key into many cool ones*

The trade off is on the read side. A split counter needs several reads to get the total. Many systems refresh the total every second in the background and serve that cached sum.

### 5.2 Batch in Memory

Each app server collects likes for a second and sends one increment with the total. With 200 app servers the hot key gets at most 200 writes per second no matter how many users tap like. The risk is losing up to one second of likes if a server crashes. That is usually acceptable for likes and views but not for payments.

### 5.3 Append Then Aggregate

Write each event to a log or stream such as Kafka and let a background job update the total. The log spreads writes across partitions using a key such as the user ID instead of the post ID. The total shows up a moment later but no single key takes the full write rate.

### 5.4 Split Stock for Flash Sales

Stock counts are write hot keys that must never go below zero. A sale of 10,000 phones at noon sends huge write traffic to one stock key. Split the stock into 20 buckets of 500 on different shards. Each buyer tries a random bucket and decrements it only when it is above zero. When a bucket runs out the buyer tries another one. The total can never oversell because each bucket checks its own count.

---

## 6. A Worked Example

The Visakhapatnam team has 200 app servers. Score reads arrive at 400,000 per second and each shard can take about 100,000 operations per second.

> 💡 **Dry Run**
> 
> - **Before:** all 400,000 reads hit shard 3. That is four times its capacity so requests queue and time out.
> - **Local cache with a one second TTL:** each of the 200 app servers asks Redis for the score at most once per second. Redis now sees about 200 reads per second for the key instead of 400,000.
> - **Freshness:** a score can be up to one second old. For a cricket score that is fine because a ball takes far longer than that.
> - **Copies as a backup plan:** with 10 copies on 10 shards each copy would get about 40,000 reads per second which is under the 100,000 limit. Each score update would then write 10 keys.
> - **The like counter on the match post:** it gets 50,000 increments per second. Split into 16 sub counters each one gets about 3,125 per second.
> - **Batching on top:** if each app server also batches likes for one second the 16 sub counters together get only about 200 writes per second.

| Approach | Load on the Hottest Shard | Cost |
|---|---|---|
| No change | 400,000 per second | Overload |
| Local cache with a 1 s TTL | About 200 per second | Up to 1 s of staleness |
| 10 copies of the key | About 40,000 per second | 10 writes per update |
| Split counter with 16 parts | About 3,125 writes per second per part | 16 reads to sum |

The team now uses the local cache for scores and the split counter with batching for likes. Before each big match an engineer checks the dashboard for shard imbalance at the toss.

---

## 7. Hot Keys Beyond Caches

The same problem appears in databases and queues.

- **Databases:** a partition key such as today's date or a single celebrity user ID can push all writes to one database partition. The **Hot Partitions** topic covers that version.
- **DynamoDB:** each partition has its own limit of about 3,000 read units and 1,000 write units per second. AWS suggests adding a random suffix to busy partition keys which is the same idea as a split counter.
- **Kafka:** a single busy key sends all its messages to one partition and one consumer. A tenant that produces most of the events can block everyone behind it on that partition.
- **Locks:** a single lock that every request must take becomes a hot key for writes even when the data behind it is spread out.

---

## 8. Choosing the Right Fix

Ask these questions in order and the right fix usually becomes clear.

1. **Is the key hot for reads or for writes?** Read fixes and write fixes are different families.
2. **For reads can the value be a second old?** When it can use a short local cache. When it cannot use copies of the key or replicas.
3. **For writes is the exact total needed instantly?** When it is not batch in memory or append then aggregate. When it is use split counters or split stock.
4. **Is the hot key predictable?** Turn the fix on before the event and check shard balance when traffic starts.
5. **Is the key hot all the time?** A settings key read by every request should live in a local cache by design and not as an emergency fix.

Most real systems end up with two or three of these at once. The cricket app uses a local cache for scores and split counters with batching for likes and per key monitoring for both.

---

## 9. Common Mistakes

Teams often try the wrong fix first.

- **Adding more shards:** the hot key still lives on one shard so nothing improves.
- **Watching only cluster averages:** a 40% busy cluster can hide one shard at 400%.
- **Local caches with long TTLs:** users see stale data for minutes. Keep TTLs to a second or two for live data.
- **Copies without a write plan:** some copies get updated and others do not so users see different values.
- **Copies that share a hash tag:** they all land on one slot and nothing is spread.
- **Waiting for the event:** a known big match should get hot key protection before the toss.

---

## 10. Questions Interviewers Ask

Hot keys come up in designs for live scores and social feeds and flash sales. These answers cover the usual follow ups.

- **Why does sharding not fix a hot key?** Every request for one key goes to the shard that owns it. More shards only spread other keys.
- **How do you find hot keys?** Look for one shard far busier than the rest and sample the top keys per minute.
- **How do you fix a read hot key?** Cache it for a second on every app server or keep several copies on different shards.
- **How do you fix a write hot key?** Split it into sub counters and batch writes on the app servers.
- **How do you avoid overselling in a flash sale?** Split stock into buckets that each refuse to go below zero.
- **What is the trade off?** Reads become slightly stale or need several lookups to sum.

> **Golden Rule**
> 
> Sharding spreads many keys and never one key. When one key is hot spread its traffic by caching it closer to the caller or splitting it into many keys.

---

## 11. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | One key with far more traffic than the rest |
| Why sharding fails | One key always maps to the same shard |
| Cause | Popularity follows a power law |
| Detect | Shard imbalance and per key sampling |
| Read fix one | Short local cache on the app servers |
| Read fix two | Several copies on different shards |
| Write fix one | Split counters summed on read |
| Write fix two | Batch in memory or append then aggregate |
| Flash sale | Split stock into buckets |
| Big key | Large value that overloads one shard by size |
