# Read Heavy vs Write Heavy Systems

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/read-heavy-vs-write-heavy-systems

Karan works at a small fitness startup in Jaipur. The team had built a news app the year before so they reused the same design for their new step tracker. It had a Redis cache in front of the database and two read replicas behind it.

Two weeks after launch the database fell over every evening. Every phone sent its step count once a minute during the evening walk. The cache sat almost empty because people rarely opened their stats page. The replicas were idle too. All the pressure landed on the one primary database that had to accept every single write.

His lead asked one question in the review. "For every read how many writes does this app do?" The news app read each article thousands of times. The step tracker wrote far more than it ever read. The same design could not fit both.

![A read heavy path sends users through a CDN and a cache to read replicas while a write heavy path sends devices through a queue and batch writers into a sharded store](../images/read-heavy-vs-write-heavy-systems/overview.png)

*Two shapes of load need two shapes of design*

**Read heavy vs write heavy systems** is the habit of finding the read to write ratio of a system early and letting it guide the design. A read heavy system copies data closer to readers. A write heavy system smooths and spreads the incoming writes. This lesson shows how to estimate the ratio and which tools each side uses.

---

## 1. What Is the Read to Write Ratio?

The read to write ratio compares how often data is read with how often it is created or changed. A ratio of 100:1 means one hundred reads for every write. A ratio of 1:10 means ten writes for every read.

A **read** only looks at data such as loading a feed. A **write** adds or changes data such as posting a photo or saving a sensor reading.

The ratio matters because reads and writes are scaled in very different ways. Reads are easy to copy. Writes are harder because every copy has to agree on the latest value.

### 1.1 How to Estimate It From Requirements

You rarely get the ratio handed to you. You work it out from the [functional requirements](/hld/topic/functional-vs-non-functional-requirements) by asking a few questions.

- **Who creates data and how often?** One author is very different from a million phones.
- **Who reads data and how often?** Count views per user per day and multiply by daily users.
- **How many people see one write?** A famous post reaches millions. A chat message reaches one person.
- **Is old data read again?** Logs are mostly never read. A product page is read for years.
- **What happens at peaks?** A sale or a match or a festival can flip the ratio for a few hours.

Turn the answers into rough numbers per day and then per second. [Back of the Envelope Estimation](/hld/topic/back-of-the-envelope-estimation) teaches the full method.

---

## 2. Typical Ratios of Common Systems

The table below gives typical rough figures. They are not measurements of any real company. They are assumptions you state and defend in an interview.

| System | Typical Rough Ratio | Why |
|---|---|---|
| News site or blog | 1,000:1 or more reads | One article is written once and read by many people for days |
| URL shortener | About 100:1 reads | A short link is created once and clicked many times |
| Social media feed | About 100:1 reads or more | Most users scroll far more than they post |
| Online store catalog | About 100:1 reads | Shoppers browse many products before one order |
| Video streaming | Very read heavy | One upload is watched again and again |
| One to one chat app | Close to 1:1 | Each message is written once and read by one person |
| Payments ledger | Close to balanced | Every payment is a write and is read a few times for history and checks |
| Ride app driver locations | Write heavy | Every driver sends a location every few seconds |
| IoT sensors | 1:100 or more writes | Devices report all day and dashboards read only summaries |
| Logging and metrics | Very write heavy | Most log lines are never read unless something breaks |

Notice the pattern. When one write is shown to many people the system is read heavy. When many sources keep reporting and few people look the system is write heavy. When each write is read by about one person the system is balanced.

---

## 3. The Read Heavy Toolkit

In a read heavy system the goal is simple. Answer most reads without touching the main database. If you need a reminder of where each piece sits in a design see [Building Blocks of System Design](/hld/topic/building-blocks-of-system-design).

> 💡 **Think of a Newspaper and a Post Office**
> 
> A newspaper is written once at night and then printed lakhs of times. Copies sit at every tea stall and every doorstep so nobody has to visit the press to read the news.
> 
> A post office is the opposite. Lakhs of letters arrive every day. Staff drop them into bins and send them in bags sorted by pin code so no single counter is buried.
> 
> **A read heavy system is the newspaper and makes many copies close to readers. A write heavy system is the post office and absorbs and batches and spreads the incoming pile.**

- **Caching:** keep hot data in memory so repeat reads skip the database. See [What is Caching](/hld/topic/what-is-caching).
- **Read replicas:** keep copies of the database that serve reads while one primary takes writes. See [Read Replicas](/hld/topic/read-replicas).
- **CDN:** serve images and videos and static files from edge servers near the user. See [Content Delivery Network](/hld/topic/content-delivery-network).
- **Denormalization:** store data already joined so one read gets everything. See [Denormalization](/hld/topic/denormalization).
- **Materialized views:** store the result of a heavy query and refresh it later. See [Materialized Views](/hld/topic/materialized-views).
- **Indexes and search indexes:** find rows without scanning the whole table. See [Indexing](/hld/topic/indexing) and [Elasticsearch and Search Systems](/hld/topic/elasticsearch-and-search-systems).

![A user gets files from a CDN and API data from an app server that checks a cache before the read replicas while writes go to one primary](../images/read-heavy-vs-write-heavy-systems/readpath.png)

*A typical read heavy path*

All of these tools copy data. The price of a copy is that it can be stale for a short time. So the main question in a read heavy design is how fresh each read must be. [Cache Invalidation](/hld/topic/cache-invalidation) covers how copies are kept up to date.

---

## 4. The Write Heavy Toolkit

In a write heavy system copies do not help much. Here the goal is to accept writes quickly and spread them so no single machine takes them all.

- **Queues to absorb bursts:** put incoming writes on a queue so workers store them at a steady pace even when traffic spikes. See [Message Queues](/hld/topic/message-queues).
- **Batching:** group many small writes into one bigger write so the database pays the cost once. See [Message Batching](/hld/topic/message-batching).
- **Append only logs:** add new records at the end instead of editing old ones in place because sequential writes are cheap. See [Write Ahead Logging](/hld/topic/write-ahead-logging).
- **LSM tree based stores:** engines such as Cassandra and RocksDB buffer writes in memory and flush them to disk in sorted files. See [LSM Trees](/hld/topic/lsm-trees).
- **Sharding by write key:** split data across machines by a key such as device id so writes land on many servers. See [Sharding](/hld/topic/sharding).
- **Avoiding hot partitions:** pick a key that spreads writes evenly. A key like today's date sends all of today's writes to one shard. See [Hot Partitions](/hld/topic/hot-partitions).

![Sensors send readings to a queue and batch writers pull them and write to three shards split by device id](../images/read-heavy-vs-write-heavy-systems/writepath.png)

*A typical write heavy path*

The storage engine choice follows the ratio too. B tree engines such as the ones inside PostgreSQL and MySQL are strong at reads and updates in place. LSM tree engines trade some read speed for much faster writes. Read [B Trees and B+ Trees](/hld/topic/b-trees-and-b-plus-trees) to compare the two.

| Concern | Read Heavy Answer | Write Heavy Answer |
|---|---|---|
| Main goal | Avoid the database on most reads | Accept writes fast and spread them |
| Extra copies | Help a lot | Add cost to every write |
| Typical storage | B tree database with replicas | LSM tree or append only store |
| Scaling move | Add replicas and cache nodes | Add shards and queue workers |
| Main risk | Stale copies | Hot partitions and lost writes |
| Freshness question | How old can a read be? | How soon must a write be visible? |

---

## 5. Systems That Are Both

Some systems are heavy on both sides. A chat app writes every message and also reads every message soon after. A payments ledger stores every transaction and also serves history and balance checks.

These systems usually split the two jobs. The write side is tuned to accept and store changes safely. The read side keeps a separate copy shaped for fast queries. This idea has a name. It is [CQRS](/hld/topic/cqrs) which stands for Command Query Responsibility Segregation.

![Writes go to a write store whose change events pass through a queue and worker into a separate read store that serves reads](../images/read-heavy-vs-write-heavy-systems/both.png)

*Splitting the write side from the read side*

You do not need CQRS for most systems. It adds moving parts and the read side lags a little behind.

---

## 6. How the Ratio Changes Over Time and at Peaks

A ratio is not fixed forever. A young social app may be close to balanced because users post to few friends. As each post reaches more people it turns read heavy.

Peaks can flip the ratio within minutes. Think of a hypothetical store running a Big Billion Days style sale. On a normal day it sees about 5,000 product views and about 50 orders a second. That is read heavy.

At midnight the sale opens. Views jump but orders jump much more. Say orders go to 5,000 a second for the first ten minutes. A few popular phones get most of those orders so their stock rows become [hot keys](/hld/topic/hot-keys).

- **Keep the catalog cached:** views still need caches and the CDN.
- **Queue the checkout:** accept the order quickly and process payments and stock at a steady pace.
- **Split hot stock:** spread the stock of a popular item across several counters so one row does not take every write.
- **Plan for the peak:** the first ten minutes decide the sale.

---

## 7. Worked Example: A Photo Sharing App

Let us design a hypothetical photo sharing app called PhotoGully. We turn its daily numbers into reads and writes per second and pick a design.

| Input | Assumed Value |
|---|---|
| Daily active users | 10 lakh |
| Photos viewed per user per day | 50 |
| Uploads per user per day | 0.2 which is one every five days |
| Likes and comments per user per day | 0.8 |
| Peak to average factor | 5 times in the evening |

> 💡 **Dry Run**
> 
> - **Daily reads:** 10 lakh users times 50 views is 5 crore reads a day.
> - **Reads per second:** a day has 86,400 seconds. 5 crore divided by 86,400 is about 580 reads a second.
> - **Daily writes:** each user makes 0.2 uploads and 0.8 likes or comments which is 1 write a day. 10 lakh users make 10 lakh writes a day.
> - **Writes per second:** 10 lakh divided by 86,400 is about 12 writes a second.
> - **Ratio:** 5 crore to 10 lakh is 50:1 so the app is read heavy.
> - **Peak:** 5 times the average gives about 2,900 reads and about 60 writes a second.
> - **Decision:** one primary database handles 60 writes a second with room to spare. The 2,900 reads need help. Serve photo files from a CDN and keep feeds and profiles in a cache and add a read replica or two for cache misses.

Notice what we did not add. There is no sharding and no queue for writes because 60 writes a second does not need them.

Now change one requirement. Suppose PhotoGully adds a live view counter that writes on every view. Writes jump to about 2,900 a second at peak and a viral photo becomes a hot key. Now the write toolkit matters. Batch the counts in memory and split the counter for viral photos. One feature changed the design.

> **Golden Rule**
> 
> Find the read to write ratio before you draw a single box. Read heavy means make copies close to readers and decide how stale they may be. Write heavy means absorb and batch and spread the writes so no single machine takes them all. Check the peak and not only the average.

---

## 8. Common Mistakes

These come up often.

- **Skipping the ratio:** drawing caches and replicas before asking how often data is written.
- **Adding replicas to a write problem:** replicas spread reads but every write still goes to the primary and then to every replica.
- **Caching data that is rarely read:** a cache of fresh sensor readings has a low hit rate.
- **Looking only at averages:** a sale or a match can turn a calm read heavy system into a write burst.
- **Sharding by a bad key:** a date or a popular user id sends most writes to one shard.
- **Counting views as free:** a feature such as a view counter turns every read into a write.

---

## 9. Questions Interviewers Ask

Expect these early in a design round.

- **Is this system read heavy or write heavy?** Estimate reads and writes per day from the requirements and compare them.
- **What is a typical ratio for a URL shortener?** A common assumption is about 100 reads for every write.
- **Would read replicas help a logging system?** Not much. Logging is write heavy so queues and batching and sharding help more.
- **Why do write heavy systems often use LSM tree stores?** They buffer writes in memory and write sorted files to disk in sequence.
- **How does a sale change the design of a store?** Checkout becomes a write burst so you queue orders and split hot stock while keeping the catalog cached.
- **What do you do when a system is heavy on both sides?** Split the write path and the read path and keep a read copy updated from changes. That idea is CQRS.

---

## 10. Quick Revision

Revise the key ideas in two minutes.

| Point | Remember This |
|---|---|
| Read to write ratio | Reads per write such as 100:1 |
| How to estimate | Daily reads and daily writes from requirements then divide |
| Per second | 1 lakh a day is about 1.2 a second |
| Read heavy examples | News and URL shortener and feeds and catalogs |
| Write heavy examples | IoT sensors and logs and metrics and driver locations |
| Balanced examples | One to one chat and payments ledger |
| Read heavy toolkit | Cache and replicas and CDN and denormalization and views and indexes |
| Write heavy toolkit | Queues and batching and append only logs and LSM stores and sharding |
| Both sides heavy | Split reads from writes which is CQRS |
| Peaks | A sale can flip a read heavy system into a write burst |

---

## 11. Where to Go Next

Each tool in this lesson has its own topic.

- [What is Caching](/hld/topic/what-is-caching): the first tool for any read heavy system.
- [Read Replicas](/hld/topic/read-replicas): spreading reads across copies of the database.
- [Message Queues](/hld/topic/message-queues): absorbing write bursts and smoothing traffic.
- [LSM Trees](/hld/topic/lsm-trees): the storage engine behind many write heavy databases.
- [Sharding](/hld/topic/sharding): splitting data so writes land on many machines.
- [CQRS](/hld/topic/cqrs): separating the write side from the read side.
