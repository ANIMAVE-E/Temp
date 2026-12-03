# Scalability

*Master High Level Design › Core System Design Concepts*

Source: https://algorithmxlr8.io/hld/scalability

Every system works fine at the start. A small crowd, a smooth experience, nothing to worry about. Then growth happens, more users, more data, more pressure, and the exact same code that worked perfectly for a thousand users quietly falls apart at a hundred thousand.

That is the uncomfortable truth about scalability. Success itself is what breaks you. The real question is never does my system work, it is does it still work when ten times more people show up tomorrow. This topic covers exactly what scalability means, how to measure it, the two fundamental ways to scale, how each layer of a real system scales differently, and what an actual system looks like as it grows from zero users to ten million.

---

## 1. What Is Scalability

![The same unmodified system that works fine at a small scale can break outright once demand grows far enough](../images/scalability/1785396513112-971523277.png)

Scalability is a system's ability to handle growth without falling apart. A scalable system absorbs more users, more traffic, and more data by adding resources, not by being rebuilt from scratch every time demand increases.

That is the whole idea in one sentence. You should never have to rebuild your entire system just because more people showed up. A system that survives growth scales. A system that collapses under it does not, no matter how well it worked on day one.

> **Why This Topic Comes First**
> 
> Scalability is the foundation everything else in system design is built on. Get it wrong and nothing downstream works, no amount of caching or redundancy saves an architecture that fundamentally cannot grow.

---

## 2. Measuring Scalability Before You Scale Anything

We need to scale means nothing without real numbers behind it. Scaling decisions should come from measurements, not a feeling that things are getting slow.

#### Load Metrics

Load metrics measure exactly how much work a system is handling at a given moment.

| Metric | Definition | Example |
|---|---|---|
| Requests per second | API requests processed each second | 12,500 RPS |
| Concurrent users | Users connected and active at the same time | 60,000 connected |
| Data volume | Total amount of data stored or managed | 15 TB |
| Throughput | Rate of data transfer through the system | 1.5 GB per second |
| Query rate | Database queries executed per second | 55,000 QPS |
| Message rate | Messages processed by queues per second | 120,000 per second |

#### Performance Under Load

Load metrics tell you how much work is happening. Performance under load tells you how well the system holds up while it happens. A healthy system stays fast even as traffic doubles, response time barely moves. A struggling one shows pages freezing, requests timing out, and response times climbing sharply. That is the system telling you plainly that it has reached its limit and it is time to scale.

---

## 3. Vertical Scaling: Scale Up

![Vertical scaling means making the same machine stronger rather than adding more machines](../images/scalability/1785396513112-118186489.png)

Vertical scaling means giving your existing server more power, more CPU cores, more RAM, faster storage, without adding any new machines. Same server, same job, just handling more.

It is usually the first move when performance drops, and for good reason. Nothing about your architecture changes. You are not rewriting code or splitting services, you are simply upgrading and moving on.

| Advantage | Limitation |
|---|---|
| No code changes, just upgrade the machine | Hardware has a ceiling, even in the cloud a machine can only get so big |
| Low latency, everything lives in one place with no network hop | A single point of failure, if that one server goes down, everything goes down |
| No distributed system complexity to manage | Cost grows faster than capacity, a machine twice as powerful often costs far more than twice the price |

Vertical scaling fits best when your database genuinely needs speed and keeping data on one machine beats splitting it, when consistency matters more than raw scale, or when you are early and simplicity should still win over complexity.

> It is not about which approach sounds more impressive. It is about knowing when vertical scaling is enough, and when it is time to think wider.

---

## 4. Horizontal Scaling: Scale Out

![A load balancer spreads incoming traffic across many ordinary servers instead of relying on one powerful one](../images/scalability/1785270941991-590474328.png)

Vertical scaling only takes you so far. Eventually there is no bigger machine to buy, or relying on a single server simply is not safe enough. The answer is to stop going bigger and start going wider, adding more machines and spreading the load across all of them. This is exactly how Google, Netflix, and Amazon handle billions of requests daily, not through one extraordinary server, but many ordinary ones working together.

---

## 5. Stateless vs Stateful Services

![A stateless server can be reached by any request, a stateful one traps every user on the one server that remembers them](../images/scalability/1785396513112-25618062.png)

Horizontal scaling only works if your services are stateless. A stateless service has no memory of past requests, any server in the pool can handle any incoming request, since it does not matter which one picks it up.

A stateful service is the opposite, it remembers things tied to one specific machine. If a user's session data lives only on the server they first connected to, every later request from that user must return to that exact same server. Add ten new servers tonight and none of them know anything about that user.

> **The Fix**
> 
> Stop letting individual servers hold memory. Move session data into one shared store, a database or a cache like Redis, that every server can read. Now any server can serve any user, and you can add as many servers as you want.

---

## 6. Scaling Each Layer of a Real System

A real system is never just one thing, it is made up of multiple layers, and each layer scales differently. What works for one layer will not work for another, which is exactly why understanding each one matters before you touch anything.

#### Application Tier

This is the easiest layer to scale, as long as your servers are stateless. Add more servers behind a load balancer, spread the traffic, and you are done. When traffic grows you add servers, when it drops you remove some to save cost.

#### Database Tier

This is where scaling gets genuinely hard. You cannot simply spin up ten more databases the way you spin up ten more app servers, data has rules about staying consistent, safe, and in sync, and there is no single universal solution, how you scale a database depends entirely on what your system actually does.

##### Read Replicas

![Writes go to the primary database, reads are spread across one or more replica copies](../images/scalability/1785270945180-749615589.png)

Most applications read far more than they write. Read replicas are copies of the primary database, writes go to the primary, reads go to the copies, splitting the load and reducing pressure on any single database.

This fits best when reads dominate writes by a wide margin, commonly a ten to one ratio or higher.

| Advantage | Limitation |
|---|---|
| Simple to set up with most managed database services | Does nothing for write heavy workloads |
| Offloads read traffic away from the primary | Introduces replication lag, so a replica's data can be briefly stale |
| Improves read availability if the primary fails | Each replica is a full copy, consuming its own storage |

##### Sharding

![Data is split across multiple independent databases based on a partition key, no single database holds everything](../images/scalability/1785396513113-958640567.png)

When even replicas cannot keep up, sharding splits the data itself across multiple databases, each one holding only its own slice, based on a partition key. No single machine carries the whole dataset any longer.

- Range based splitting works like a phonebook, one shard for A through H, another for I through P, simple to reason about but some shards end up far busier than others
- Hash based splitting runs a calculation to decide which shard a piece of data belongs to, more evenly balanced but impossible to predict by inspection
- Directory based splitting keeps a lookup table saying exactly where each key lives, the most flexible option, at the cost of keeping that lookup table itself accurate and available

| Advantage | Limitation |
|---|---|
| Distributes both read and write traffic | Meaningfully more complex architecture to build and operate |
| Scales horizontally by adding more shards | Queries spanning multiple shards become slow and complicated |
| Each shard holds less data, improving performance | Rebalancing data across shards during growth is difficult |

##### NoSQL Databases

Databases like Cassandra, MongoDB, and DynamoDB were built with horizontal scale in mind from day one, rather than fighting it. They shard data across machines automatically, favor eventual consistency in exchange for speed and availability, and expect you to structure data around how you read it rather than relying on joins.

With a relational database, scaling is usually something you design in later. With most NoSQL databases, it is already built in.

#### Caching Tier

![A request checks the cache first, only falling through to the database on a miss, then storing the answer for next time](../images/scalability/1785396519045-288971272.png)

Why ask the database the same question a million times when you can remember the answer instead. A cache can handle roughly a hundred times more requests than a database, a single Redis instance alone can process over one hundred thousand operations per second. For any high traffic system, caching is not optional.

A Redis Cluster automatically splits data across multiple nodes using hash slots as data grows. Consistent hashing spreads keys evenly, so adding or removing a node only moves a small slice of data rather than reshuffling everything. And the cache aside pattern, check the cache first, fall through to the database on a miss, then store the answer for next time, is the simplest rule of all: cache first, database last.

#### Message Queue Tier

![A producer hands work to the queue and moves on, independent consumers process it whenever they are ready](../images/scalability/1785270951746-22911575.png)

Not everything needs to happen instantly. A message queue lets a producer drop work into the queue and move on immediately, while consumers pick it up and process it whenever they are ready, with no one waiting on anyone else.

This decouples producers from consumers entirely, either side can scale independently. It also buffers traffic spikes, a sudden surge simply fills the queue rather than crashing the system, and it enables parallel processing, with multiple consumers pulling from different partitions of the same queue at once.

---

## 7. A Real Journey: Zero to Ten Million Users

![A real system's scaling story unfolds in stages, each one solving the specific bottleneck that growth just exposed](../images/scalability/1785396519047-297608964.png)

Reading about scaling techniques is one thing, watching them get applied in order is another. Here is a realistic path a growing application actually takes, one bottleneck at a time.

#### Stage 1: Monolith and a Single Database, 0 to 10K Users

One server handles everything, one database stores everything. A request comes in, the application processes it, the database answers, the response goes back. Simple, fast to build, and genuinely the right choice this early. The cracks only start showing once growth kicks in.

#### Stage 2: Separating the Database, 10K to 100K Users

The application and database now compete for the same CPU, memory, and storage on one machine, and that fight only gets worse as users grow. The fix is simple, move the database to its own server. One change, immediate relief, no rewritten code.

#### Stage 3: Introducing Caching, 100K to 500K Users

The same data, feeds, profiles, popular posts, is now being requested thousands of times a second, hammering the database with identical questions over and over. A cache stores the answer once so the database is not asked the same question a million times. At this scale, caching stops being a nice to have and becomes the thing keeping the system alive.

#### Stage 4: Multiple Application Servers, 500K to 2M Users

The database is holding up, the cache is helping, but now a single application server cannot handle the request volume alone, and if that one server goes down, the whole system goes down with it. The fix is to add more application servers behind a load balancer, spreading the load and removing that single point of failure.

#### Stage 5: Read Replicas, 2M to 10M Users

Application servers scale fine now, but the database is the bottleneck again, this time from sheer read volume, millions of users reading feeds and profiles every second. Read replicas take that read load off the primary entirely, writes still go to the primary, reads spread across the replicas.

#### Stage 6: Database Sharding, 10M Plus Users

Even with read replicas, the volume of writes hitting one primary database eventually becomes overwhelming, and no amount of vertical scaling can raise that ceiling further. Sharding splits the database itself into independent pieces, each one owning its own slice of data and handling its own reads and writes. This is where true horizontal scaling of the data layer begins.

---

## 8. A Common Mistake: Scaling the Wrong Layer

![Adding read replicas does nothing if the actual bottleneck is write volume, the fix has to match the real problem](../images/scalability/1785396519047-124204409.png)

A surprisingly common failure is applying the right technique to the wrong problem. A team whose database is struggling under write volume adds more read replicas, and nothing improves, because read replicas were never built to help with writes at all. Reaching for a scaling technique before actually measuring which layer, and which direction of traffic, is truly the bottleneck wastes real engineering time solving a problem that was never the actual one.

> **Diagnose Before You Scale**
> 
> Always confirm whether the bottleneck is reads, writes, CPU, memory, or network before choosing a fix. The measurement step from earlier in this topic exists precisely to prevent this mistake.

---

## Key Takeaway

Scalability is the ability to handle growth by adding resources rather than rebuilding the system from scratch. Vertical scaling buys you time cheaply and simply, horizontal scaling is what takes you the rest of the way, but only once your services are stateless. Every layer of a real system, application, database, cache, and queue, scales differently, and a real system grows by resolving one bottleneck at a time, in the order those bottlenecks actually appear, never before.
