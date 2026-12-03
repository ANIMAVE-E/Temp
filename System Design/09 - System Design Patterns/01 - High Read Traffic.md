# High Read Traffic

Difficulty: **Medium** · Plan: free+ · By Himanshu Singour

> Scale reads with caching, CDNs, and read replicas to handle millions of concurrent users.

Source: https://algorithmxlr8.io/system-design/interview-pattern/high-read-traffic

## 1. The story begins at 2am on a Tuesday

Imagine you're an engineer at Twitter (now X). You've built a solid app. The database is humming. Life is good.

Then Elon Musk tweets something. Within 60 seconds, 500,000 people** refresh their feed.

Your database a beefy PostgreSQL server starts sweating. Query queues pile up. Response times go from 50ms to 8 seconds. Your on-call phone rings.

This is the high read traffic problem. And it's not just Twitter. **Every single popular app faces this.**

- Netflix: 1 show is uploaded. 200 million people stream it.
- Amazon: 1 product is listed. On Prime Day, millions hit that page per hour.
- Reddit: 1 post goes to r/all. Hundreds of thousands read it simultaneously.

The database was never designed for this. It's designed for correctness and durability. Not for serving millions of reads per second. So engineers built a layered system to *intercept* reads before they ever touch the database.

Let's walk through each layer as if you're building it from scratch.

---

## 2. Caching: "Why ask the database twice?"

Think of caching like your brain's short-term memory. If someone asks you "What's 12 × 12?", the first time you might calculate it. But from then on, you just *remember* 144. You don't recalculate every time.

That's exactly what a cache does for your server.

![](images/high-read-traffic/1778570956701-33954751.png)

The first time someone requests a tweet, your server fetches it from the database (~50ms) and stores a copy in Redis.

Every one of the next million people who request that same tweet gets it from Redis in ~1ms.**The database is asked exactly once.**

---

## 3. The three headaches of caching:

**Headache #1: Cache Stampede (The Thundering Herd)**

It's like a cinema showing a sold-out movie. The moment doors open, thousands of people rush in at once and the single usher at the door collapses.

When a popular cache entry expires (say, the trending tweets list), **thousands of requests simultaneously slam the database** asking for the same thing. The database buckles.

*Fix:* Use a mutex lock. One request rebuilds the cache; the rest wait for it. Or add random "jitter" instead of all entries expiring at exactly 60s, some expire at 58s, some at 63s, so the stampede is spread out.

**Headache #2: Cache Penetration (The Ghost Key)**

Someone keeps searching for a user that doesn't exist maybe a bot trying `user_id=99999999`. Every single time, Redis says "not here," and the database is queried anyway. **A ghost key punches a hole through your cache.**

*Fix:* Cache the negative result too. Store "this user doesn't exist" in Redis for 30 seconds. Or use a Bloom filter a probabilistic structure that answers "definitely not in DB" in microseconds.

**Headache #3: Stale Data (The Old Newspaper)**

A product's price was cached 10 minutes ago. It just changed. Your users are seeing the old price. This is the hardest trade-off in caching: **freshness vs speed.**

*Fix:* Choose your TTL based on how much staleness is acceptable. For a tweet count, 60 seconds of staleness is fine. For a bank balance, you never cache it at all.

---

## 4. Read Replicas: "More databases, but only for reading"

Even with Redis, some queries *have* to go to the database. Complex searches, real-time feeds, personalised data. So instead of one database, you add more but only for reading.

![](images/high-read-traffic/1778570957148-692474587.png)

The primary database is the **single source of truth**. It handles all writes. From there, it continuously streams its changes to replica databases. These replicas are identical copies but they only accept reads.

The clever part: you can add as many replicas as you need. Need 10× more read throughput? Add 10 replicas. Your primary is never touched.

**The catch replication lag.** Since replication is asynchronous, replicas are slightly behind. If you write a tweet and immediately read it back, you *might* get it from a replica that hasn't received it yet.

Instagram and Twitter handle this by routing "read your own writes" requests to the primary, and everything else to replicas.

---

## 5. CDN: "Stop crossing the ocean for every image"

Imagine your server is in Virginia, USA. A user in Mumbai requests your homepage. The data has to travel:

Mumbai → Atlantic → Virginia → Atlantic → Mumbai.

That's ~200ms just for the round trip, before any processing.

A CDN (Content Delivery Network) puts a copy of your content in **150+ cities around the world**. Mumbai's user hits the Mumbai CDN node. The image is already there. Response in 10ms.

![](images/high-read-traffic/1778570957635-969309361.png)

CDNs work brilliantly for anything that's the same for every user images, videos, CSS, JavaScript files, and even some API responses (like "top 10 trending posts" which is identical for all users in a region).

**What CDNs can't cache:** Personalised data. Your specific Twitter feed. Your Amazon cart. Your bank balance. That always goes back to your server.

Modern CDNs like Cloudflare Workers even let you run code *at the edge* so you can do auth checks, A/B testing, and personalisation without a round trip to your origin server.

---

## 6. Pre-computation: "Cook the food before guests arrive"

Imagine a restaurant where the chef only starts cooking when you order. Now imagine 10,000 people arrive at once. The kitchen collapses.

Smart restaurants do **prep work** chop the vegetables, make the sauces, pre-cook the bases. When the order comes in, assembly takes 30 seconds instead of 20 minutes.

Pre-computation applies the same idea to your system.

![](images/high-read-traffic/1778570958135-442647722.png)

When a celebrity tweets, instead of waiting for 10 million followers to each run a complex query to fetch their feed, a background worker pushes the tweet into each follower's pre-computed feed immediately.**

By the time the followers open the app, their feed is already assembled. Reads are instant.

This is called **fan-out on write** you do the expensive work at write time so reads are free.

The trade-off: if a celebrity has 100 million followers, fanning out on write means 100 million write operations just for one tweet.

Twitter actually has a hybrid regular users get fan-out, but mega-celebrities' tweets are fetched lazily on read and merged in.

---

## 7. Load Balancing & Connection Pooling: "Spread the crowd"

Even with caching and replicas, your app servers can get overwhelmed. The fix is simple: add more servers, and put a load balancer in front.

Layer 1 User Request

The flow starts when a user sends a request from a browser or mobile app. This could be loading a homepage, searching for data, or posting content. The request travels over the internet to the system’s infrastructure.

---

## 8. CDN (Cloudflare / Akamai)

The request first reaches the CDN, which stores cached static content like images, CSS, JavaScript, and sometimes semi-static API responses. If the content is already cached, the CDN directly returns it to the user, making the response extremely fast and reducing backend load. If not cached, the request moves forward to the backend servers.

---

## 9. Load Balancer

Dynamic requests that cannot be served from the CDN go to the load balancer. Its job is to distribute incoming traffic across multiple application servers so that no single server becomes overloaded. It improves scalability, reliability, and high availability of the system.

---

## 10. Application Servers

The application servers contain the actual business logic written in technologies like Node.js or Java. These servers process user requests, validate data, apply authentication, execute APIs, and decide whether data should come from cache or database.

---

## 11. Redis Cache Cluster

Before querying the database, the application checks Redis cache. Redis stores frequently accessed or “hot” data in memory, allowing responses in around 1ms. If data exists in Redis (cache hit), it is returned immediately, avoiding expensive database queries.

---

## 12. Database Layer

If the data is not available in Redis (cache miss), the application accesses the database layer. The Primary DB handles all write operations like inserts and updates, while Read Replicas handle read-only queries. This separation prevents the main database from becoming overloaded.

---

## 13. Read Replicas

Read replicas are copies of the primary database used only for reading data. They help scale the system by distributing read traffic across multiple servers. This is useful in systems where reads are far more frequent than writes.

---

## 14. Primary Database

The primary database is the main source of truth where all write operations happen. Any new data, updates, or deletions are first stored here and later replicated to the read replicas.

---

## 15. Complete Request Flow

A typical request flow looks like this:

This architecture is designed to achieve low latency, horizontal scalability, fault tolerance, and the ability to handle millions of users efficiently.

---

## 16. Trade-off Explorer

Every caching decision involves a trade-off. Here's a live explorer click a strategy to understand what you gain and what you sacrifice:

## 17. Redis Caching (~1ms reads)

### What you gain

Redis removes repeated database queries by storing frequently accessed data in memory. Most reads are served directly from cache, making responses extremely fast and reducing database load dramatically.

### What you give up

Cached data can become stale if updates are not synchronized properly. Cache invalidation is difficult, and RAM-based storage is expensive compared to disk storage.

### Best for

Read-heavy systems where data changes less frequently, such as timelines, product pages, user profiles, trending feeds, and session storage.

### Don’t use for

Highly critical real-time data like bank balances, stock prices, or medical records where stale data can cause serious issues.

---

## 22. Read Replicas

### What you gain

Read replicas distribute read traffic across multiple database servers, improving scalability and reducing load on the primary database. Applications can handle millions of read requests efficiently.

### What you give up

Replication lag may occur, meaning replicas might not always contain the latest data immediately after a write operation.

### Best for

Applications with heavy read traffic such as social media feeds, analytics dashboards, reporting systems, and e-commerce browsing.

### Don’t use for

Strongly consistent workflows where users must instantly see their latest updates after writing data.

---

## 27. CDN (Content Delivery Network)

### What you gain

A CDN serves content from edge servers located close to users, reducing latency and backend traffic. Static files load extremely fast worldwide.

### What you give up

Dynamic personalized content is difficult to cache effectively. Cache invalidation across global edge servers can also be challenging.

### Best for

Images, videos, JavaScript bundles, CSS files, public APIs, and globally accessed static content.

### Don’t use for

Highly dynamic user-specific responses such as personalized dashboards or real-time transaction data.

---

## 32. Pre-computation

### What you gain

Expensive calculations are performed in advance, so requests return instantly without heavy runtime computation. This significantly improves response time.

### What you give up

Precomputed results may become outdated, and background jobs increase infrastructure complexity and storage usage.

### Best for

Leaderboards, recommendation systems, analytics reports, trending rankings, and aggregated metrics.

### Don’t use for

Systems where results must always reflect real-time live updates instantly.

---

## 37. DB Indexing

### What you gain

Indexes make database queries much faster by allowing the database to quickly locate rows instead of scanning entire tables.

### What you give up

Indexes consume extra storage and slow down write operations because indexes also need updating during inserts or updates.

### Best for

Frequently searched columns such as email, username, product ID, timestamps, or filtering/sorting queries.

### Don’t use for

Small tables or columns that are rarely queried because the maintenance cost may outweigh the benefit.

---

## 42. Connection Pool

### What you gain

Connection pools reuse existing database connections instead of creating new ones for every request. This reduces latency and improves throughput.

### What you give up

Improper pool sizing can exhaust database resources or create bottlenecks. Managing idle and active connections adds complexity.

### Best for

High-concurrency applications with thousands of simultaneous requests hitting the database.

### Don’t use for

Very small applications with minimal traffic where direct connections are sufficient.

---

## 47. Golden mental model

Think of it like water flowing toward a dam. You don't want it to reach the dam (your database). So you put up walls CDN catches the flood first, then Redis, then read replicas, and only a trickle reaches the primary.

![](images/high-read-traffic/1778570959350-208527505.jpeg)

The primary database should be getting less than 1% of total traffic **in a well-designed system. Everything else is caught by the layers above it.

---

## 48. Interview Tip

When an interviewer says "Design Twitter" or "Design Amazon," here's how to signal mastery:

- **State the ratio early.** "This system is read-heavy probably 100:1 reads to writes. So I'll focus my scaling on the read path."
- **Layer your solutions.** Don't just say "use a cache." Say: "I'd put a CDN for static assets, Redis for hot data with a 60-second TTL, and read replicas for cache misses."
- **Name the trade-off.** "The risk with caching here is stale data but for tweet view counts, 60 seconds of staleness is totally acceptable."
- **Handle edge cases.** "For celebrities with 100M followers, pure fan-out on write is too expensive I'd use a hybrid approach, like Twitter's."
- **Show you know the limits.** "Connection pooling with PgBouncer is essential here without it, each of our 1,000 app server threads would need its own DB connection."

That's how you demonstrate you've thought about these systems for real not just memorised the vocabulary.
