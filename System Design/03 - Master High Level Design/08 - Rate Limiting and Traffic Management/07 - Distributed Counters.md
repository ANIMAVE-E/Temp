# Distributed Counters

*Master High Level Design › Rate Limiting and Traffic Management*

Source: https://algorithmxlr8.io/hld/distributed-counters

A regional short video app in Dhanbad lets creators post clips in Hindi and Bhojpuri and Bengali. Each video shows a like count and a view count. These counts were stored as one number per video in a database row and every like ran an update that added one.

One evening a Bhojpuri song clip went viral. Likes reached about 50,000 a second on that single video. Every like tried to update the same row. The database locked the row for each update so likes queued up behind one another. Requests timed out and the like button stopped working across the whole app because database connections were all stuck waiting. Other creators' videos also failed to load.

The team rebuilt counting as a **distributed counter**. Each video's likes are now spread across 64 shards that can be updated in parallel. App servers also collect likes in memory for one second and write them in batches. A background job adds up the shards and caches the total. The viral clip now shows a count that is at most two seconds old and the app stays fast for everyone.

![About 50 thousand likes each second pass through 40 app servers into one row holding likes for video 91 so each update waits for the row lock and requests time out and retry until the connection pool is full and the whole app fails](../images/distributed-counters/hot.png)

*One hot counter becomes a bottleneck when everyone updates it at once*

This topic explains **distributed counters**. You will learn why a single counter breaks under heavy writes and how sharding and batching fix it. You will also learn Redis counters and CRDT counters and approximate counting with HyperLogLog. Finally you will see how to choose between exact and approximate counts and how real platforms count views and likes.

---

## 1. Why One Counter Breaks

Adding one to a number looks trivial. At scale it becomes a **hot key**.

| Problem | Cause |
|---|---|
| Row lock contention | Each update locks the row until it commits |
| Single partition limit | One key lives on one node with fixed write capacity |
| Replication lag | Every write must be copied to replicas |
| Retries | Timeouts cause clients to retry and add load |

A typical relational row can handle a few thousand updates a second at best. A popular video or a flash sale counter can need many times that. The **Hot Partitions** topic explains why one busy key can overload a whole shard.

> 💡 **Think of Counting Votes in an Election**
> 
> If every vote in a district had to be counted by one officer at one table the line would stretch for days. Instead each polling booth counts its own votes.
> 
> At the end each booth sends its total to the district office. The office adds the booth totals together. Nobody waits for a single counting table and the final number is still exact.
> 
> **Each booth is a counter shard. Adding booth totals at the district office is reading a distributed counter.**

---

## 2. Sharded Counters

A sharded counter splits one logical counter into many physical ones.

![Like events pick a random shard from 0 to 63 and update shard 0 or shard 1 up to shard 63 and a job sums all shards every 2 seconds into a cached total shown to viewers](../images/distributed-counters/sharded.png)

*Writes spread across shards and reads add them together*

1. Create N shard rows for the counter such as 64.
2. On each increment pick a shard at random and add one to it.
3. To read the total add up all shards.
4. Cache the total so reads do not sum shards every time.

Writes now spread across 64 rows so contention drops about 64 times. Google Cloud Firestore documents this exact pattern because a single document supports about one sustained write a second.

### 2.1 Choosing the Number of Shards

| Shards | Write Capacity | Read Cost |
|---|---|---|
| 1 | Limit of one row | One read |
| 16 | About 16 times more | 16 reads to sum |
| 64 | About 64 times more | 64 reads to sum |
| 1,000 | Very high | Expensive reads and storage |

### 2.2 Picking a Shard

A random shard spreads writes evenly. Hashing the user id to a shard also spreads writes and has one extra benefit. The same user always lands on the same shard so an unlike can find and reverse the earlier like. Avoid picking by time because all writes in one second would hit the same shard again.

Most counters stay at one shard. Only hot counters need many. Some systems start with one shard and add more automatically when contention is detected.

---

## 3. Batching Writes

Many increments can become one write.

![App server 1 with a local count of 312 and app server 2 with 287 and app server 3 with 301 flush every second to the counter store so the total grows by about 900 each second with only three writes](../images/distributed-counters/batch.png)

*Local counts flushed every second turn thousands of writes into a few*

- **Local accumulation:** each app server keeps a count in memory.
- **Periodic flush:** every second it adds its local count to the store and resets.
- **Huge savings:** a flood of likes spread over 40 servers becomes 40 writes a second.
- **Risk:** a server crash loses up to one second of counts.

### 3.1 Flushing Safely

A flush adds the local count to the store and then resets the local count to zero. If the add succeeds but the reset is skipped after a crash the count may be added twice. Give each flush a unique id and let the store ignore repeats. On a clean shutdown the server should flush one last time before it exits.

For likes and views losing a second of counts in a rare crash is acceptable. For money it is not. Batching can also go through a stream such as Kafka where a consumer aggregates events before writing. The **Message Batching** topic covers the same idea for messages.

---

## 4. Redis Counters

Redis is a popular home for counters.

- **INCR and INCRBY:** atomic increments in memory and very fast.
- **One key per counter:** a single Redis node handles about 1 lakh increments a second.
- **Hot keys still exist:** one key lives on one node in Redis Cluster.
- **Shard the key:** likes video 91 shard 0 to 15 spreads load across nodes.
- **Persistence:** write totals to the database periodically for durability.

A common design keeps live counts in Redis and copies them to the main database every minute. Rate limiters use the same Redis counters with expiry. The **Rate Limiting** and **API Quotas and Usage-Based Limits** topics use these counters.

---

## 5. CRDT Counters

In multi region systems each region may need to count even when regions cannot talk to each other. CRDT counters solve that problem.

| Type | How It Works |
|---|---|
| G-Counter | Each region keeps its own slot. The total is the sum of all slots. Merging takes the larger value per slot. |
| PN-Counter | Two G-Counters for increments and decrements. The total is increments minus decrements. |

Because each region only ever increases its own slot merges never conflict. Regions can count independently and agree once they reconnect. Riak and Redis Enterprise databases with writes in every region offer CRDT counters. The **CRDTs (Conflict-Free Replicated Data Types)** topic explains these data types in depth.

---

## 6. Approximate Counting

Some counts do not need to be exact. Exact unique counts can be very expensive.

| Question | Tool | Accuracy and Cost |
|---|---|---|
| How many unique viewers watched this video? | HyperLogLog | About 0.81 percent error in 12 KB in Redis |
| How often does each item appear in a stream? | Count Min Sketch | Small overcount with fixed memory |
| Has this user been counted already? | Bloom filter | Rare false positives and no false negatives |

Views also need deduplication. A user who refreshes ten times should usually count as one view. Platforms often count one view per user per video in a time window and drop obvious bot traffic before adding to the total. This is one reason public view counts sometimes pause and then jump.

Counting unique viewers exactly means storing every viewer id. For a video with 2 crore viewers that is a lot of memory. A HyperLogLog gives an answer within about one percent using 12 KB. Redis supports this with PFADD and PFCOUNT. The **Bloom Filters** topic explains the related membership structure.

---

## 7. Exact or Eventually Correct

Match the counter design to how the number is used.

| Use | Needs | Design |
|---|---|---|
| Like and view counts | Fast and roughly right | Sharded or batched with caching |
| Unique visitors | Close enough | HyperLogLog |
| Rate limits | Fast with small error | Redis counters with expiry |
| Wallet balance | Exact and durable | Database transaction and ledger |
| Stock left in a sale | Exact and never negative | Atomic decrement with a check |

Never use an approximate or batched counter for money or stock. A sale that oversells by a few hundred units is a real business problem. A stock counter needs an atomic check such as decrement only if the value is above zero.

---

## 8. Displaying Counts

Users rarely need exact numbers on screen.

- **Round large numbers:** 1.2 lakh likes instead of 1,23,457.
- **Cache the total:** refresh every few seconds instead of on every view.
- **Show the viewer's own action at once:** add one locally when they tap like.
- **Reconcile later:** a nightly job recounts from the event log to fix drift.

Showing your own like immediately makes the app feel instant even if the global count updates a few seconds later.

---

## 9. A Worked Example

Here is the Dhanbad video app after the change.

> 💡 **Dry Run**
> 
> - **Peak:** about 50,000 likes per second on one viral clip and 3 lakh views a second across the app.
> - **Before:** one row per video. The viral clip locked its row and froze the like button app wide.
> - **Batching:** 40 app servers keep local counts and flush every second so the clip gets about 40 writes a second.
> - **Sharding:** hot videos move to 64 Redis shards automatically when writes pass 2,000 a second.
> - **Totals:** a job sums shards every 2 seconds and caches the result.
> - **Unique viewers:** one HyperLogLog per video using about 12 KB each.
> - **Durability:** totals copied to the main database every minute and a nightly recount from the event stream.
> - **Display:** rounded numbers and the viewer's own like added instantly on the phone.
> - **Result:** the next viral clip reached 80,000 likes per second with no errors and counts at most 2 seconds old.

| Measure | One Row per Video | Distributed Counter |
|---|---|---|
| Writes to the hot record | 50,000 a second | About 40 a second after batching |
| Like button during viral spikes | Broken | Working |
| Count freshness | Exact but unavailable | At most 2 seconds old |
| Unique viewer memory per video | Full id lists | About 12 KB |

---

## 10. Real World Examples

Big platforms all use some form of distributed counting.

| Example | Practice |
|---|---|
| YouTube view counts | Counts are processed and verified so they update with some delay |
| Google Cloud Firestore | Documents sharded counters for high write rates |
| Twitter and Instagram likes | Counts aggregated in caches and services rather than one row |
| Redis | INCR for fast counters and HyperLogLog for unique counts |
| Riak and Redis Enterprise | CRDT counters for multi region writes |

---

## 11. Common Mistakes

These mistakes make counters slow or wrong.

- **One row for a hot counter:** lock contention stops everything.
- **Summing shards on every read:** reads become slow and costly.
- **Batching money:** crashes lose real value.
- **Exact unique counts at huge scale:** memory explodes.
- **No reconciliation:** small drift grows over months.
- **Sharding every counter:** wastes storage when most counters are quiet.
- **Waiting for the global count before showing the user's like:** the app feels slow.

---

## 12. Questions Interviewers Ask

Counters appear in designs for likes and views and rate limiting.

- **Why does one counter row fail at scale?** Every write locks and updates the same record.
- **What is a sharded counter?** One logical counter split into many rows that are summed on read.
- **How does batching help?** Many increments in memory become one write per interval.
- **What is the risk of batching?** Losing unflushed counts in a crash.
- **What is a G-Counter?** A CRDT where each region has its own slot and totals are summed.
- **How do you count unique viewers cheaply?** HyperLogLog with about one percent error.
- **When must a counter be exact?** For money and stock.
- **How do you keep the UI fast?** Cache rounded totals and show the user's own action instantly.

> **Golden Rule**
> 
> Spread hot counters across shards and batch increments in memory. Use approximate structures for unique counts and keep exact transactional counters only for money and stock.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | Hot key with lock contention |
| Sharded counter | Many rows summed on read |
| Shard count | Only for hot counters |
| Batching | Local counts flushed every second |
| Batching risk | Lose unflushed counts |
| Redis | INCR and sharded keys |
| G-Counter | Per region slots summed |
| PN-Counter | Increments minus decrements |
| HyperLogLog | Unique counts in 12 KB |
| Exact needs | Money and stock |
| Display | Cached and rounded |
| Reconcile | Recount from the event log |
