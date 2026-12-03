# Storage Tiering (Hot vs Cold)

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/storage-tiering

A security camera company in Ujjain stores footage for shops and housing societies. Each of its 20,000 cameras records about 20 GB a day and customers can watch any of the last 90 days. The first version kept all footage on fast SSD storage so playback was always instant.

The storage bill grew every month. Then the team looked at what customers actually watched. About 80% of views were footage from the last 24 hours. Almost everything else was watched only when something went wrong such as a theft reported days later. Footage older than a month was opened for a tiny fraction of cameras.

Every hour of footage cost the same no matter how likely anyone was to watch it.

![A storage ladder from memory at about 100 ns through NVMe SSD and hard disk and object storage down to archive class or tape at minutes to hours with speed and cost falling at every step](../images/storage-tiering/pyramid.png)

*Each storage tier trades speed for cost*

This topic explains **storage tiering**. You will learn the main tiers from memory to archive and how to decide what is hot and what is cold. You will also learn how data moves between tiers automatically and the hidden fees of cold storage and how tiering differs from caching. The **Data Archiving** topic covers moving old records out of databases.

---

## 1. What Is Storage Tiering?

Storage tiering places data on different kinds of storage based on how often it is used and how fast it must be read. Frequently used data sits on fast and costly storage. Rarely used data moves to slow and cheap storage. As data ages it usually moves down the tiers.

People usually describe four temperatures.

| Tier | Access Pattern | Latency Need | Typical Storage |
|---|---|---|---|
| Hot | Read and written constantly | Milliseconds or less | Memory and NVMe SSD |
| Warm | Read regularly | Low milliseconds to tens of ms | Standard object storage or hard disks |
| Cold | Read occasionally | Tens of ms to seconds | Infrequent access object classes |
| Archive | Read rarely if ever | Minutes to hours is fine | Archive classes and tape |

> 💡 **Think of a Kitchen**
> 
> Salt and oil and the tea packet sit on the counter right next to the stove. Rice and dal for the month sit in the kitchen cupboard. Festival utensils used twice a year sit in the loft above.
> 
> Keeping everything on the counter would leave no room to cook. Keeping everything in the loft would mean climbing a ladder for every cup of tea.
> 
> **Storage tiering is that kitchen. Things you use every day stay within reach and things you rarely use go somewhere cheaper.**

---

## 2. Why Tiers Exist

No single storage medium is both fast and cheap. Each step down the ladder is slower to reach and cheaper to keep.

| Medium | Random Read Latency | Cost per GB | Notes |
|---|---|---|---|
| Memory | About 100 nanoseconds | Highest | Lost on power off |
| NVMe SSD | About 0.1 ms | High | Great for databases and hot files |
| Hard disk | About 5 to 10 ms | Low | Good for large sequential reads |
| Object storage | Tens of ms to first byte | Low and pay as you go | Huge scale and high durability |
| Archive class or tape | Minutes to hours | Lowest | Retrieval fees and delays |

The gap is large. Standard object storage costs several times less per GB than SSD block storage and deep archive classes cost around twenty times less again. A system that keeps everything on its fastest tier pays the highest price for data nobody reads.

---

## 3. Data Cools Over Time

Most data follows the same curve. It is read heavily soon after it is created and then interest falls quickly.

- **Camera footage:** watched live and in the next few hours and then mostly only for incidents.
- **Logs:** searched heavily during and right after an outage and rarely after a week.
- **Photos:** viewed and shared in the first days then occasionally in memories features.
- **Orders and invoices:** checked during delivery and returns and then kept for tax rules.

Measure the curve for your own data before setting rules. Read access logs and plot reads against age. The point where reads drop sharply is the natural boundary between hot and warm.

---

## 4. Moving Data Between Tiers

There are three common ways to decide when data moves.

| Approach | How It Decides | Good For |
|---|---|---|
| Age based policy | Move after a fixed number of days since creation | Data that cools predictably such as footage and logs |
| Access based | Move when data has not been read for some time and bring it back when it is | Unpredictable data such as user files |
| Application driven | The app moves data when its business state changes | Records such as closed orders or finished projects |

![Footage moves from the hot SSD tier on day 0 to 1 to warm standard objects on days 2 to 7 to cold infrequent access on days 8 to 30 to the archive tier on days 31 to 90 and is deleted after 90 days](../images/storage-tiering/lifecycle.png)

*An age based lifecycle for camera footage*

Object stores make age based moves easy with lifecycle rules. A rule such as move objects with the prefix footage to an infrequent access class after 7 days runs automatically with no code. The **Data Retention and Lifecycle Policies** topic covers how to write such rules.

---

## 5. Automatic Tiering

Many systems now tier data for you based on what they observe.

| System | How It Tiers |
|---|---|
| Amazon S3 Intelligent Tiering | Moves objects not read for 30 days to an infrequent tier and after 90 days to an archive instant tier and moves them back on access |
| Elasticsearch index lifecycle | Moves indices through hot and warm and cold and frozen phases on cheaper nodes and snapshots |
| Kafka tiered storage | Keeps recent log segments on broker disks and moves older segments to object storage |
| Storage arrays | Move busy blocks to SSD and quiet blocks to hard disks inside one volume |
| Databases with columnar archives | Keep recent partitions on fast disks and older ones on cheaper storage |

S3 Intelligent Tiering charges a small monitoring fee per object and does not move objects smaller than 128 KB. It suits large objects with unknown access patterns. For data with a known cooling pattern simple age based rules are cheaper.

Kafka tiered storage changes how teams size clusters. Brokers no longer need disks large enough for weeks of retention. They keep a few hours or days locally and read older data from object storage when a consumer asks for it.

---

## 6. Tiering Versus Caching

Tiering and caching both use fast and slow storage. They differ in where the real copy lives.

![With tiering footage from day 10 is moved to the cold tier so only one copy exists there while with caching popular footage is copied into a fast cache and the original stays in the cheap tier](../images/storage-tiering/tier-vs-cache.png)

*Tiering moves the only copy while caching adds a fast copy*

| Question | Tiering | Caching |
|---|---|---|
| Where is the source of truth? | In whichever tier currently holds it | Always in the slower tier |
| How many copies? | One | Two while cached |
| What happens on a cold read? | Read from the slow tier or restore first | Cache miss then fetch from the slow tier |
| Best for | Large data that cools predictably | Small hot subsets of large data |

Systems often use both. Footage lives in tiers by age while a CDN caches clips that are being watched right now. The **Multi-Level Caching** topic covers the caching side.

---

## 7. Hidden Costs of Cold Tiers

Cold tiers look cheap on the price list. Several fees and limits change the picture.

- **Retrieval fees:** infrequent and archive classes charge per GB read. Reading cold data often can cost more than keeping it warm.
- **Minimum storage periods:** S3 Standard IA bills at least 30 days and Glacier classes bill at least 90 or 180 days even if you delete earlier.
- **Minimum object size:** infrequent access classes bill each object as at least 128 KB so tiny objects cost more than they should.
- **Transition requests:** each object moved costs a request fee. Moving millions of small objects can cost more than the storage saved.
- **Restore delays:** archive classes may need minutes to hours before data can be read.

The rule of thumb is simple. Move data down only when you are confident it will stay cold for longer than the minimum period. Bundle small objects into larger files before moving them.

---

## 8. Tiering Inside Databases

Databases tier data too and often with no change to queries.

- **Partitions on different disks:** PostgreSQL tablespaces let recent partitions live on fast SSD and older partitions on cheaper disks.
- **Storage policies:** ClickHouse can move parts older than a set age to a slower disk or to object storage with a TTL rule.
- **Automatic price tiers:** BigQuery charges about half the normal storage price for tables and partitions not modified for 90 days with no action needed.
- **Time series extensions:** tools such as TimescaleDB can move old chunks to object storage while keeping them queryable.

The query still sees one table. The database decides which tier to read from. Queries over recent data stay fast while rare queries over old data accept slower reads.

---

## 9. Availability and Durability by Tier

Cheaper tiers sometimes give up more than speed. Read the guarantees as well as the price.

| Class | What Changes |
|---|---|
| Infrequent access classes | Similar durability but a lower availability promise and retrieval fees |
| Single zone classes such as S3 One Zone IA | Data lives in one availability zone so losing that zone can lose the data |
| Archive classes | High durability but reads need a restore step first |

Single zone classes suit data you can recreate such as thumbnails or transcoded copies. Originals that cannot be recreated belong in classes that span several zones.

---

## 10. Designing for Tiers

Tiering works best when the application expects it.

- **Keep metadata hot:** listings and search must stay fast even when the data itself is cold. The **Metadata Storage** topic covers the pattern.
- **Record the tier in metadata:** the app can then show a restore button instead of a broken player for archived footage.
- **Set user expectations:** a message such as older footage takes a few minutes to prepare avoids confused support calls.
- **Pre warm predictable reads:** month end reports can restore needed data the night before.
- **Watch for bounce backs:** data that keeps moving up and down is in the wrong tier and wastes transition fees.

Track a few numbers to keep tiering healthy. Watch the share of reads served by each tier and the monthly retrieval cost and the number of objects moved each day. If cold reads keep rising the boundaries are probably too aggressive.

---

## 11. A Worked Example

The Ujjain company has 20,000 cameras recording 20 GB a day each. That is 400 TB of new footage every day and about 36 PB across 90 days. Assume SSD block storage costs about four times as much as standard object storage and infrequent access costs about half of standard while archive costs about a fifth of standard.

> 💡 **Dry Run**
> 
> - **Everything on SSD:** 36 PB at 4 units per GB is 144 million units per month in relative cost.
> - **Day 1 on SSD:** about 400 TB at 4 units is 1.6 million units.
> - **Day 2 to 7 on standard object storage:** about 2.4 PB at 1 unit is 2.4 million units.
> - **Day 8 to 30 on infrequent access:** about 9.2 PB at 0.5 units is 4.6 million units.
> - **Day 31 to 90 in an archive class:** about 24 PB at 0.2 units is 4.8 million units.
> - **Tiered total:** about 13.4 million units which is under a tenth of the all SSD cost.
> - **Retrieval check:** customers restore archived footage for about 50 cameras a day. At 20 GB per camera day that is about 1 TB of retrieval daily which costs far less than the storage saved.

| Tier | Age | Footage Held | Relative Monthly Cost |
|---|---|---|---|
| Hot SSD | 0 to 1 day | About 0.4 PB | About 1.6 million |
| Warm standard | 2 to 7 days | About 2.4 PB | About 2.4 million |
| Cold infrequent | 8 to 30 days | About 9.2 PB | About 4.6 million |
| Archive | 31 to 90 days | About 24 PB | About 4.8 million |

Most views still hit the hot tier so customers notice no difference for recent footage. An incident from three weeks ago plays from the cold tier in about a second. Footage from two months ago takes a few minutes to restore which customers accept for rare investigations.

---

## 12. Common Mistakes

Tiering mistakes usually show up on the bill.

- **Everything on the fastest tier:** paying SSD prices for data nobody reads.
- **Moving data that is still read often:** retrieval fees exceed the savings.
- **Ignoring minimum storage periods:** deleting soon after a move still pays for months.
- **Tiering tiny objects:** request and minimum size fees wipe out savings.
- **Cold metadata:** even listing old footage becomes slow.
- **No restore path in the app:** users see errors instead of a restore option.
- **Rules set once and forgotten:** access patterns change and tiers drift out of date.

---

## 13. Questions Interviewers Ask

Tiering comes up whenever a design stores large volumes such as logs or media or backups. These answers cover the usual follow ups.

- **What is storage tiering?** Placing data on fast or cheap storage based on how often it is read and moving it as it cools.
- **How do you decide what is hot?** Measure reads against data age and set boundaries where reads drop sharply.
- **Age based or access based?** Age based when data cools predictably. Access based such as Intelligent Tiering when access is unpredictable.
- **How does tiering differ from caching?** Tiering moves the only copy. Caching adds a fast copy while the original stays in the slow tier.
- **What are the hidden costs of cold storage?** Retrieval fees and minimum storage periods and per object fees and restore delays.
- **How would you tier logs?** Recent days on fast search nodes and older indices on cheaper nodes or snapshots and delete at the retention limit.

> **Golden Rule**
> 
> Put data where its reads are. Keep the recent and busy part on fast storage and let the old and quiet part slide down to cheaper tiers while metadata stays fast.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Tiering | Place data by how often it is read |
| Tiers | Hot and warm and cold and archive |
| Ladder | Memory then SSD then disk then object then archive |
| Data cools | Most reads happen soon after creation |
| Age based | Lifecycle rules after fixed days |
| Access based | Move on inactivity and back on access |
| Automatic | S3 Intelligent Tiering and Elasticsearch phases and Kafka tiered storage |
| Versus caching | Tiering moves the one copy and caching adds a copy |
| Hidden costs | Retrieval fees and minimum periods and small object fees |
| Design | Keep metadata hot and show restore options |
| Databases | Partitions on tiers and automatic long term pricing |
| Single zone | Only for data you can recreate |
