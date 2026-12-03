# Latency Numbers Every Engineer Should Know

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/latency-numbers-every-engineer-should-know

Sneha works at a small grocery delivery startup in Pune. She built a new My Orders page that shows the last 25 orders of a user with the latest price of every item. On her laptop the page opened in about 40 ms. She was proud of it and shipped it on a Friday.

On Monday support sent her a screenshot. The page now took close to two seconds. Her senior pointed at one loop. For each of the 25 orders the page called the pricing service one by one. On her laptop that service ran on the same machine. In production it ran in Singapore while the app ran in Mumbai.

"On your laptop each call was a trip to the next room" he said. "In production each call is a flight to Singapore. You took 25 flights in a row." One batched call fixed the page that day. Sneha had not written slow code. She just did not know how long a network trip takes.

![A ladder of operations from a CPU cache read to an India to US round trip with each step much slower than the one before](../images/latency-numbers-every-engineer-should-know/overview.png)

*From nanoseconds to hundreds of milliseconds*

**Latency numbers every engineer should know** are rough timings for common operations such as reading memory and reading a disk and sending a packet across a data centre or an ocean. You need the order of magnitude and not exact values so you can spot the slow step in a design at a glance. This lesson gives the classic table and what it teaches about caching and batching and data placement.

---

## 1. Why These Numbers Matter

Reading from a cache or a database or another region can differ by a factor of a thousand or more. If you cannot feel that gap you will put a slow step in the hot path without noticing.

The list became famous through talks by Jeff Dean at Google and has been updated many times as hardware improved. Treat every number here as approximate because real values depend on the hardware and the network and the load. What stays true across years is the ratio. Memory is still far faster than disk and an ocean trip is still far slower than a trip inside one building.

If you want a refresher on what latency itself means read [Latency vs Throughput vs Bandwidth](/hld/topic/latency-throughput-bandwidth). This lesson is about typical values and does not cover slow requests at the tail. Those are covered in [Latency Percentiles and Tail Latency](/hld/topic/latency-percentiles-and-tail-latency).

### 1.1 The Three Units You Need

Each unit is one thousand times bigger than the one before.

| Unit | Equals | Where You See It |
|---|---|---|
| Nanosecond (ns) | One billionth of a second | CPU cache and main memory reads |
| Microsecond (µs) | 1,000 ns | SSD reads and compressing small data and reading memory in bulk |
| Millisecond (ms) | 1,000 µs | Network round trips and hard disk seeks and database queries |
| Second (s) | 1,000 ms | Cold starts and slow pages and timeouts |

---

## 2. The Classic Table

Here are the numbers in one place. Read the middle column as about. A different machine may be two or three times faster or slower and that is fine.

| Operation | Approximate Time | What It Means |
|---|---|---|
| L1 cache reference | About 1 ns | Data already sitting in the CPU core |
| L2 cache reference | About 4 ns | A slightly larger cache still inside the CPU |
| Main memory reference | About 100 ns | Going out to RAM is about 100 times slower than L1 |
| Compress 1 KB with a fast codec | About 2 µs | CPU work on small data is cheap |
| Read 1 MB sequentially from memory | About 5 µs | Bulk memory reads are very fast |
| SSD random read of 4 KB | About 20 to 100 µs | Hundreds of times slower than RAM |
| Read 1 MB sequentially from SSD | About 0.2 to 1 ms | Fast drives sit at the low end |
| Hard disk seek | About 5 to 10 ms | The arm must move to the right spot |
| Read 1 MB sequentially from hard disk | About 5 ms | Fine once the arm is in place |
| Round trip within one data centre | About 0.5 ms | Server to server in the same building |
| Typical Redis GET from an app server | About 0.5 to 1 ms | Mostly the network trip |
| Simple indexed database query | About 1 to 5 ms | Network trip plus an index lookup |
| Round trip Mumbai to Singapore | About 50 to 70 ms | Across the Bay of Bengal and back |
| Round trip India to the US | About 200 to 250 ms | Halfway around the planet and back |
| Cold start of a serverless function | About 100 ms to 1 s or more | A fresh container must boot first |

A Redis GET inside the Redis server takes only microseconds. Almost all of the half millisecond you see is the network trip. The same is true for a simple indexed query. See [Indexing](/hld/topic/indexing) for why the index makes the lookup cheap. Cold starts depend on the language and the package size so read more in [Serverless Architecture](/hld/topic/serverless-architecture).

### 2.1 The Speed of Light Sets a Floor

Light in optical fibre travels about 200,000 km each second. So every 1,000 km costs about 5 ms one way and about 10 ms for a round trip. Mumbai to Singapore is about 3,900 km in a straight line so even a perfect cable needs about 40 ms for a round trip. Real cables bend and routers add delay so we see about 60 ms. No faster server can fix this.

---

## 3. Making the Numbers Human

Nanoseconds and milliseconds are hard to feel. A simple trick is to stretch time so that 1 ns becomes 1 second. Everything else stretches by the same factor of one billion.

> 💡 **Think of a One Second Heartbeat**
> 
> Imagine you are the CPU and every nanosecond feels like one heartbeat. Reading L1 cache is a single heartbeat. Fetching from main memory is a walk to the kitchen and back.
> 
> Reading from an SSD is a long working day. A trip to another server in the same data centre feels like a week away. A trip from India to the US and back feels like six to eight years.
> 
> **Nothing in your code runs slower than a network trip it is waiting on. When you design you are mostly deciding how many of those long journeys a request must take.**

| Operation | Real Time | If 1 ns Were 1 Second |
|---|---|---|
| L1 cache reference | 1 ns | 1 second |
| L2 cache reference | 4 ns | 4 seconds |
| Main memory reference | 100 ns | About 1.5 minutes |
| Compress 1 KB | 2 µs | About 33 minutes |
| Read 1 MB from memory | 5 µs | About 1.5 hours |
| SSD random read | 20 to 100 µs | About 6 hours to 1 day |
| Round trip in one data centre | 0.5 ms | About 6 days |
| Simple indexed DB query | 1 to 5 ms | About 2 weeks to 2 months |
| Hard disk seek | 5 to 10 ms | About 2 to 4 months |
| Mumbai to Singapore round trip | 60 ms | About 2 years |
| India to US round trip | 200 to 250 ms | About 6 to 8 years |
| Cold start | 100 ms to 1 s | About 3 to 30 years |

A memory read is minutes. A trip inside the data centre is days. A trip to another continent is years. That is why experienced engineers count network trips first.

---

## 4. What the Numbers Teach

The table matters only if it changes how you design. It teaches six lessons.

### 4.1 Memory Beats Disk

A memory read is about 100 ns and an SSD random read is about 20 to 100 µs. That is a gap of hundreds of times. A hard disk seek is about 100,000 times slower than memory. This is the whole reason caches exist. Keep hot data in RAM and most reads never touch the disk. See [What is Caching](/hld/topic/what-is-caching) for the full idea.

### 4.2 Sequential Beats Random

A hard disk can stream 1 MB in about 5 ms once the arm is in place. But 250 random 4 KB reads of the same total size need 250 seeks and can take over a second. SSDs have no arm yet they still prefer large sequential reads. This is why databases write to an append only log.

### 4.3 Network Round Trips Dominate

In a normal web request the CPU work is often a few hundred microseconds. Each network trip adds half a millisecond inside a data centre and far more across regions. So the number of trips usually decides the total. New connections make it worse because the TCP and TLS handshakes add extra round trips before any data moves. Reusing them with [Keep Alive Connections](/hld/topic/keep-alive-connections) and [Connection Pooling](/hld/topic/connection-pooling) removes that cost.

### 4.4 Avoid Chatty Calls

A chatty design makes N small calls where one would do. If each call costs one round trip then the total grows with N. The classic case is the N plus 1 pattern where code fetches a list and then runs one query per item. Read [N+1 Query Problem](/hld/topic/n-plus-one-query-problem) to see how to spot and fix it.

### 4.5 Batch and Pipeline

Batching sends many items in one request so you pay one round trip instead of many. Pipelining sends many requests without waiting for each reply so the trips overlap. Redis supports both through commands such as MGET and through pipelines. See [Message Batching](/hld/topic/message-batching) for the same idea in queues.

### 4.6 Put Data Close to Users

If a user in Chennai talks to a server in the US every click pays about 200 ms before any work starts. A copy of the data in a nearby region cuts that to tens of milliseconds. CDNs keep static files at edge locations in many cities so the trip is short. Read [Content Delivery Network](/hld/topic/content-delivery-network) and [Multi Region Databases](/hld/topic/multi-region-databases) to see how this is done.

![A request first checks a nearby CDN edge then an app server with Redis and only then the database and its disk](../images/latency-numbers-every-engineer-should-know/layers.png)

*Each layer exists to avoid a slower layer behind it*

| Lesson | Numbers Behind It | Design Move |
|---|---|---|
| Memory beats disk | 100 ns vs 20 to 100 µs or more | Cache hot data in RAM |
| Sequential beats random | One 5 ms stream vs many 5 ms seeks | Append only logs and large reads |
| Round trips dominate | 0.5 ms local and 60 to 250 ms remote | Count trips before tuning code |
| Avoid chatty calls | N calls cost N round trips | Fetch lists in one query |
| Batch and pipeline | One trip instead of many | MGET and bulk APIs and pipelines |
| Data close to users | 10 to 30 ms nearby vs 200 ms far | CDNs and regional copies |

---

## 5. Worked Example: Counting Round Trips

Here is how to estimate a request using only the table. We use round numbers. A Redis GET costs about 1 ms and one simple indexed query costs about 5 ms. The app server and Redis and the database all sit in one data centre.

![One version of the API makes a cache lookup and three queries in a row while the other makes a cache lookup and one batched query](../images/latency-numbers-every-engineer-should-know/apicall.png)

*Three trips in a row vs one batched trip*

> 💡 **Dry Run**
> 
> - **Cache lookup:** the API checks Redis for the user profile. That is about 1 ms.
> - **Three sequential queries:** it then loads the cart and the address and the coupons one after another. Each waits for the one before so the cost is 3 times 5 ms which is 15 ms.
> - **Total for the chatty version:** 1 ms plus 15 ms is about 16 ms.
> - **Batched version:** one query with a join or one bulk call loads all three. It does a little more work so call it 6 ms. The total is 1 ms plus 6 ms which is about 7 ms.
> - **Result:** batching cut the time by more than half.

Now move the database to another region with a 100 ms round trip. The chatty version costs about 300 ms for the queries alone. The batched version costs about 100 ms.

![A browser in Pune makes twenty calls to a US region and waits about four seconds while one batched call to a Mumbai region returns in about twenty milliseconds](../images/latency-numbers-every-engineer-should-know/crossregion.png)

*Twenty far calls vs one near call*

> 💡 **Dry Run**
> 
> - **Setup:** a dashboard page in Pune makes 20 API calls to a server in a US region. One round trip is about 200 ms.
> - **All in a row:** 20 times 200 ms is 4,000 ms. The user waits about 4 seconds.
> - **Some in parallel:** if the browser opens 6 connections at a time the calls run in 4 waves. That is about 800 ms. Still slow.
> - **One batched call:** the page asks one endpoint for everything. That is about 200 ms plus server work.
> - **Batched and nearby:** serve that one call from a Mumbai region. A trip from Pune is about 10 to 20 ms so the page loads in tens of milliseconds.

The same thinking explains a full page load. DNS lookup and TCP setup and TLS setup are each extra trips before the first byte arrives. You can follow those steps in [What Happens When You Type a URL](/hld/topic/what-happens-when-you-type-a-url). To turn these estimates into server counts and storage sizes use [Back of the Envelope Estimation](/hld/topic/back-of-the-envelope-estimation) and [Capacity Estimation](/hld/topic/capacity-estimation).

> **Golden Rule**
> 
> Latency is roughly the number of round trips times the cost of one trip. Cut the number of trips with batching and pipelining. Cut the cost of each trip by putting data closer with caches and CDNs and regional copies. Only then tune the code.

---

## 6. Common Mistakes

These show up in code reviews and interviews alike.

- **Memorising exact digits:** interviewers want orders of magnitude and sound reasoning. Saying about 100 ns for memory is enough.
- **Testing only on a laptop:** local calls skip the network so a chatty design looks fast until it reaches production.
- **Calling services in a loop:** 50 calls of 2 ms each is 100 ms and it grows with every new item.
- **Ignoring the speed of light:** no bigger server makes India to US faster than about 200 ms for a round trip.
- **Opening a new connection per request:** the handshakes add extra round trips each time.
- **Optimising CPU work first:** shaving 50 µs of code means little when the request makes five network trips.

---

## 7. Questions Interviewers Ask

Expect these as quick checks during a design round.

- **About how long does a main memory read take?** About 100 ns. That is roughly 100 times slower than an L1 cache hit.
- **How does an SSD read compare with a memory read?** An SSD random read is about 20 to 100 µs so it is hundreds of times slower than RAM.
- **What is a typical round trip inside one data centre?** About 0.5 ms.
- **Why can a cross region call never be as fast as a local one?** Light in fibre covers about 200,000 km each second so distance alone adds tens or hundreds of milliseconds.
- **Why do caches exist?** Because memory is far faster than disk and a nearby copy is far faster than a remote one.
- **An API makes three database queries in a row. How can you speed it up?** Batch them into one query or run independent ones in parallel so you pay fewer round trips.

---

## 8. Quick Revision

Revise the key numbers in two minutes.

| Point | Remember This |
|---|---|
| L1 cache | About 1 ns |
| Main memory | About 100 ns |
| SSD random read | About 20 to 100 µs |
| Hard disk seek | About 5 to 10 ms |
| Same data centre round trip | About 0.5 ms |
| Mumbai to Singapore round trip | About 60 ms |
| India to US round trip | About 200 to 250 ms |
| Human scale | If 1 ns is 1 second then memory is minutes and an ocean trip is years |
| Estimate latency | Number of round trips times cost of one trip |
| Main fixes | Cache and batch and pipeline and move data closer |

---

## 9. Where to Go Next

These lessons build on these numbers.

- [What is Caching](/hld/topic/what-is-caching): how keeping data in memory avoids slow reads.
- [Content Delivery Network](/hld/topic/content-delivery-network): how edge servers shorten the trip to users.
- [N+1 Query Problem](/hld/topic/n-plus-one-query-problem): the most common chatty pattern and how to fix it.
- [Back of the Envelope Estimation](/hld/topic/back-of-the-envelope-estimation): turning rough numbers into design decisions.
- [Latency Percentiles and Tail Latency](/hld/topic/latency-percentiles-and-tail-latency): why the slowest requests matter most.
- [Multi Region Databases](/hld/topic/multi-region-databases): keeping data close to users across the world.
