# High Write Traffic

Difficulty: **Medium** · Plan: algorithmxlr8+ · By Himanshu Singour

> Handle write-heavy workloads with write-behind caches, sharding, and async processing pipelines.

Source: https://algorithmxlr8.io/system-design/interview-pattern/high-write-traffic

A countdown timer ticks to zero on an e-commerce site. Fifty thousand people have their fingers on "**Buy Now**." The clock hits midnight. In the next four seconds, those fifty thousand orders slam into your database simultaneously.

Every single one is a *write*. Not a read. Not a cache hit. Each one needs to be durably stored, acknowledged, and consistent.

> The database which was humming along happily at 5,000 writes per second suddenly faces 50,000. Query queues pile up. Locks contend. Latency spikes to 8 seconds. Orders start failing.

**This is the high write traffic problem.** And it's fundamentally harder than the read version.

**Reads are easy to scale:** make more copies of the data. Writes are hard because there's only **one source of truth**, and every write has to reach it.

This is the root of the problem.

Every solution we'll walk through is really an answer to the same question:

***how do we keep that single source of truth from being the thing that dies under pressure?***

---

## 1. The write queue

***The shock absorber***

Imagine a water park. The slides can handle 100 people per hour. But 500 people show up at once. You don't turn 400 away you build a queue. People wait in line. The slide runs at full capacity. Eventually everyone gets through.

That's exactly what a write queue does for your database. Your application writes to the queue instantly (microseconds). The database drains the queue at its own comfortable pace. The spike is absorbed.

![](images/high-write-traffic/1778670884038-780654193.png)

Kafka is the tool of choice here. It persists messages to disk in replicated, ordered logs so even if the consumer dies, the messages are safe, waiting. The database drains at whatever rate it can handle. The user already got their confirmation.

**The honest trade-off:** there's a *durability window* the gap between "user thinks it's saved" and "it's actually in the database." For an order confirmation, 500ms is fine.

For a bank transfer, it might not be. Know your data's blast radius before accepting this trade.

---

## 2. Batching

***Fewer trips, more cargo per trip***

Even with a queue, writing rows one at a time is slow. Every single `INSERT` costs: a network round trip, a transaction open/commit, a WAL (Write-Ahead Log) flush to disk.

If you batch 1,000 inserts into one statement

`INSERT INTO orders VALUES (…), (…), (…) × 1000`

you pay that overhead exactly *once* for 1,000 rows.

It's the difference between making 1,000 trips to the grocery store for one item each, versus loading a truck and making one trip.

The Kafka consumer reads 1,000 messages**, builds a single giant INSERT, fires once. Network overhead paid once.

**WAL flush paid once.** Transaction commit paid once. Typical real-world improvement: 50–200× throughput increase versus row-by-row.

> **The catch:** if the batch fails halfway through, you need idempotency keys to know which rows already succeeded so re-processing doesn't create duplicates.

Queue + batching together is a combination that can take a system from 5,000 to 500,000 writes per second without touching the database hardware.

In practice this is Kafka → consumer → batch INSERT, and it's how Uber, LinkedIn, and Robinhood handle their core write pipelines.

---

## 3. Write-behind caching

***Acknowledge in microseconds, persist later***

Another angle: write to Redis first, tell the user "**done**," and flush to the database asynchronously in the background.

Think of your phone's Notes app. When you type a note, it saves to local storage instantly. The sync to iCloud happens in the background. You never wait for the cloud.

![](images/high-write-traffic/1778670886092-786418081.png)

Durability window Between Redis write and DB flush, data lives only in memory.

***Redis crash = data loss. ***

Mitigation: Redis AOF persistence + replica + short flush interval (200ms).

---

Write-behind is perfect for counters, view counts, like counts, leaderboards any writes where a brief window of potential loss is acceptable.

**It's how Instagram handles like counts**: you click Like, the counter increments in Redis instantly. The database gets updated in the background. Nobody stares at a spinner waiting for a database commit.

For financial transactions, you'd never do this. For social engagement metrics, it's completely standard.

---

## 4. Sharding

***Splitting the single truth into smaller truths***

Here's the deepest level: if the database is the bottleneck and you can't make it faster, split it into multiple databases. Each one owns a *shard* of the data and accepts writes independently.

Instead of one `orders` table with a billion rows handling everything, you have four databases, each owning a quarter of users. Writes for Alice go to Shard 0. Writes for Bob go to Shard 2. They never compete with each other.

![](images/high-write-traffic/1778670887097-232717633.png)

Hot shard danger: skewed keys **(e.g. one country = 80% of users)** sends all traffic to one shard. Use high-cardinality keys (user_id, not country). Avoid timestamps as shard keys all new rows go to the same shard.

**Sharding is powerful but painful.** The key choice your *shard key* is nearly irreversible.

Pick wrong and you get hot shards (one database getting 80% of traffic because you sharded by country and most users are American). Resharding a live production database is one of the most stressful operations in distributed systems.

Choose a high-cardinality key that distributes uniformly. `user_id` is almost always right. `created_at` is almost always wrong.

Cross-shard queries "***give me all orders across all shards placed in the last hour***" become expensive: you have to query all 4 shards and merge results.

This is the main operational cost of sharding, and why you delay it as long as possible and reach for queues and batching first.

---

## 5. CQRS

***Separate the write model from the read model entirely***

Here's a subtler problem. When you place an order, your system might need to:

- Insert the order row
- Update inventory count
- Increment a product's order counter
- Refresh a user's "recent orders" cache
- Write to an audit log
- Trigger a notification

One user action causes a *cascade of writes*. Each one is in the same transaction, blocking each other. CQRS cuts this knot by giving writes and reads completely separate models.

![](images/high-write-traffic/1778670888147-205798242.png)

The write path becomes one operation: append an `OrderPlaced` event to Kafka. No joins, no updates, no cascading triggers.

Just an append to a log the fastest possible database operation. Everything else updating inventory, refreshing dashboards, sending notifications happens asynchronously in the projector.

The trade-off is *eventual consistency* on reads. The user submits an order and clicks "**My Orders**" it might not appear for half a second.

**Modern apps handle this with *optimistic UI*:** immediately show the new order in the client, before the read model has caught up. The user never notices.

---

## 6. Backpressure

*** The emergency brake***

All of the above assumes you're engineering ahead of the spike. But what about right now, when your system is melting?

Backpressure is your system saying "**slow down**" to whoever is sending traffic. Instead of silently falling over, you push back honestly.

![](images/high-write-traffic/1778670889218-623305507.png)

***This dashboard is showing a system that is receiving more write requests than the database can fully handle right now, so some traffic is being slowed down intentionally to protect the system from crashing.**  
*

At the top, “**Incoming 29k writes/sec**” means users or services are sending 29,000 write operations every second. A write could be something like saving messages, updating likes, storing logs, processing payments, or inserting events into a database.

The database itself can safely process only “22k writes/sec”. That’s the actual capacity available right now.

Because the incoming traffic is higher than the database capacity, the system cannot accept everything immediately. So it accepts 22k writes/sec and “throttles” 7k writes/sec.

Throttling means:

“**Slow down. I can’t process everything right now.**”

Instead of letting the database overload and crash, the system intentionally delays or rejects extra requests. This is called backpressure.

Think of it like a highway toll booth.

29,000 cars are arriving every second, but only 22,000 cars can pass through safely. The extra 7,000 cars start forming a traffic jam.

The system notices the jam and starts controlling incoming traffic so the toll booth doesn’t completely break down.

Now look at the “**Queue depth**”.

The queue is basically a waiting room for requests.

Requests that cannot be processed immediately are temporarily stored there. Right now the queue contains 637,600 messages and is already 64% full.

That means the system is under pressure, but still surviving.

The message at the bottom says: Moderate overload. Queue at 64% and growing. Apply active backpressure**.

This means:

“**The waiting room is filling up continuously. If we don’t slow incoming traffic now, the queue may become full, and then requests could start failing.**”

So the system is trying to protect itself before reaching disaster.

This is a very common real-world distributed systems concept used in systems like Kafka, databases, payment systems, notification systems, logging pipelines, and streaming platforms.

The beautiful idea here is: a healthy system does not try to do everything instantly.

Instead, it controls pressure intelligently.

A strong distributed system says: “**I would rather slow you down briefly than completely die.**”

---

## 7. The three failure modes nobody tells you about

With high write traffic, you don't just get slowness. You get specific, nasty failure patterns.

- Duplicate writes.** A client submits an order. The network times out before the ack arrives. Client retries. Now you have two orders. The fix: every write carries an idempotency key*a unique ID the client generates. The server stores seen keys and silently ignores duplicates. Every payment processor (Stripe, Razorpay) mandates this pattern. It must be baked into your write pipeline from day one.
- Out-of-order events.** Kafka guarantees ordering within* a partition, not across partitions. Two events from the same user on different partitions can be processed in the wrong order. For writes with dependencies "can't ship before payment confirmed" you must put related events on the same partition. Partition key = `user_id`, not a random hash.
- Write amplification.** One user action triggers 20 database operations (order row + inventory update + counter increment + audit log + analytics event…). Under load, 5,000 user actions per second becomes 100,000 DB operations. CQRS and event sourcing are direct solutions the write path produces one event, and all downstream updates happen asynchronously as separate concerns.

---

## 8. Full layered architecture

Here's how a production system at real scale layers all of this together. Each layer handles a different part of the problem, and you add layers as you grow not all at once on day one.

![](images/high-write-traffic/1778670890312-291110263.png)

**The mental model:** writes flow downward through layers. The rate limiter is the valve it controls how much enters. Redis is the fast surface it absorbs the burst and acks immediately.

Kafka is the buffer it holds the queue while the database catches up. Batch consumers are the fire hose they move data into the database at maximum efficiency.

Sharding is the expansion when one database isn't enough, you use several.

You don't implement all five layers on day one. You add them in order, as the simpler layer hits its limit.

---

## 9. The strategy comparison

## 10. Write Queue

A write queue is like a waiting line between your app and database.

Instead of sending every write directly to the DB, the app first puts requests into Kafka, Redis Streams, RabbitMQ, etc.

The database then processes them slowly and steadily.

**Why amazing? **Because sudden traffic spikes don’t crash your DB.

**Example**:

10 million users suddenly like a post.  
Instead of DB explosion, likes enter the queue and get processed smoothly.

**Best for:**

Traffic spikes, notifications, logs, orders.

## 11. Batching

Batching means combining many writes into one big write.

Instead of:

```sql
// 1,000 separate writes — 1,000 round-trips to DB
INSERT INTO orders VALUES (101);
INSERT INTO orders VALUES (102);
INSERT INTO orders VALUES (103);
-- ... repeated 997 more times
```

you do:

```sql
// 1,000 rows — 1 round-trip, 1 WAL flush, 1 transaction
INSERT INTO orders VALUES
  (101), (102), (103),
  (104), (105), (106),
  -- ... all 1,000 rows batched into one statement
  (1100);
```

**Why amazing?**

Because databases hate tiny repeated work.  
One big operation is MUCH faster than thousands of small ones.

**Example: **Analytics systems writing millions of events.

**Best for: **High throughput systems.

## 12. Write-Behind

**Write-behind means: **save in cache first, database later.

User gets instant success because Redis is super fast.  
The actual DB update happens asynchronously in the background.

**Why amazing? **Feels insanely fast to users.

**Danger: **If Redis crashes before DB flush, data can be lost.

**Example: **Like counters, views, analytics numbers.

**Best for: **Data where tiny loss is acceptable.

## 13. Sharding

Sharding means splitting one huge database into many smaller databases.

Instead of:

```text
// 1 DB handling everything

User      1 - 1,000,000  →  DB 1
User  1M  - 2,000,000    →  DB 1  ← same DB
User  2M  - 3,000,000    →  DB 1  ← still the same DB

// Single DB becomes the bottleneck as traffic grows
```

you do:

```text
// Shard by user ID range — each DB handles 1M users

User      1 - 1,000,000  →  DB 1
User  1M  - 2,000,000    →  DB 2
User  2M  - 3,000,000    →  DB 3

// Write load is now split across 3 independent databases
```

**Why amazing? **You can scale almost infinitely by adding more machines.

**Danger:**

Queries become harder.  
Managing shards becomes painful.

**Example: **Instagram, YouTube, huge SaaS systems.

**Best for: **Massive scale systems.

## 14. CQRS

**CQRS means: **separate write system and read system. Writes go to one place. Reads come from another optimized place.

Instead of one DB doing everything, responsibilities are separated.

**Why amazing? **Reads never slow down writes. Writes stay extremely fast.

**Tradeoff: **Data may appear after a small delay.

**Example: **Netflix watch history, banking ledgers, event sourcing systems.

**Best for: **Systems with huge read + write traffic simultaneously.

## 

## 15. Super Simple Memory Trick

- Write Queue → “Wait in line”
- Batching → “Do together”
- Write-Behind → “Save later”
- Sharding → “Split database”
- CQRS → “Separate reading and writing”

---

## 16. Interview Tips

When an interviewer says *"**Design a system for Black Friday order processing**"* or *"**How would you handle 100,000 writes per second?**"*:

**Say this first:** "*Writes are harder to scale than reads because there's only one source of truth. My approach is to protect that truth from being overwhelmed by adding layers of buffering, batching, and eventual splitting.*"

**Then layer your answer: **"I'd start with a rate limiter at the edge token bucket per user so no single client can overwhelm the system. Then I'd decouple user acknowledgement from database persistence using a write queue like Kafka.

The user gets an instant response; the database drains the queue at its comfortable pace. The consumer does batch inserts a thousand rows per transaction to amortize write overhead by a factor of a hundred. If that's still not enough, I'd shard the database horizontally by user_id to multiply write capacity linearly."

**Name the trade-off:** "The fundamental tension in all of this is durability versus latency. The more you buffer, the faster the user experience but there's a window where the user thinks their data is saved when it isn't fully persisted. For financial writes, that window must be near-zero and we accept the latency. For social engagement metrics and analytics, that window can be seconds, and the latency win is worth it."

**Offer CQRS for the harder follow-up:** "If writes are causing complex cascading DB operations one order triggering ten table updates I'd apply CQRS: make the write path a single append to an event store, and rebuild all read models asynchronously. The write path becomes as fast as appending to Kafka. Reads and writes scale completely independently."

**End with this: **"*The key insight is that you don't need all of this on day one. You add layers in order as the simpler layer hits its limit queue first, then batching, then write-behind for non-critical data, then sharding when everything else is maxed. Each layer buys you significant headroom*."

That answer layered, trade-off-aware, knowing when *not* to apply each pattern is the answer that gets written down as a positive signal.
