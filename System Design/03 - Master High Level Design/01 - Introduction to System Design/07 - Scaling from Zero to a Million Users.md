# Scaling from Zero to a Million Users

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/scaling-from-zero-to-million-users

Priya and Arjun are final year students in Bhopal. Over one weekend they build NoteNest where students share class notes as PDFs. It runs on one small cloud server and their 100 classmates love it.

Six months later a senior shares the link on Instagram the night before the semester exams. By 11 pm 20,000 students are opening notes at once. Pages take 15 seconds and then stop loading. The next morning Arjun wants Kubernetes and microservices and five databases all at once.

Their mentor asks one calm question. What broke first? The answer was one app server running out of CPU. That question is the whole idea of this lesson.

![Six stages from one server to sharding and many regions with the user count growing at each step](../images/scaling-from-zero-to-million-users/overview.png)

*The scaling journey at a glance*

**Scaling from zero to a million users** is the step by step path a simple app follows as traffic grows. At each stage one part becomes the bottleneck. You add one component that removes it and you accept the new problem that component brings. Each component gets only a short introduction here because every one has its own full lesson.

---

## 1. Why Scaling Is a Journey

Big systems were not designed big on day one. They grew one fix at a time and each fix answered a real pain. [Scalability](/hld/topic/scalability) explains what it means for a system to scale.

> 💡 **Think of a Tea Stall**
> 
> A tea stall starts with one person who boils tea and takes money and washes cups. On a slow morning that works fine.
> 
> When the queue grows the owner hires a cashier. Then a second stove and a second tea maker. Then a big pot kept ready for the morning rush. Later a new stall opens near the railway station.
> 
> **Each hire fixes the slowest part of the stall today. Nobody opens five branches on the first day.**

### 1.1 The Scaling Loop

Every stage in this lesson follows the same four steps.

1. **Measure:** watch CPU and memory and response time and error rate.
2. **Find the bottleneck:** the one part that runs out first.
3. **Add the smallest fix:** one component that removes that bottleneck and nothing more.
4. **Pay the new cost:** every new piece brings a new problem. Know it before you add it.

The user counts below are rough guides. A chat app with 10,000 users can send more requests than a blog with a million readers. Requests per second and data size matter more. [Back-of-the-Envelope Estimation](/hld/topic/back-of-the-envelope-estimation) shows how to estimate them.

| Stage | Rough Users | Symptom | What You Add | New Problem |
|---|---|---|---|---|
| 1 | 100 | None yet | One server for app and database | One failure takes everything down |
| 2 | 1,000 | App and database fight for CPU and memory | Separate database server and a bigger machine | Still one app server with a hardware ceiling |
| 3 | 10,000 | One app server maxes out at peak | Load balancer and several stateless app servers | The database now takes every request |
| 4 | 100,000 | Database CPU high and files slow far away | Cache and read replicas and a CDN | Stale data and replication lag |
| 5 | 1 million | Spikes and slow tasks and data centre failures | Queues and autoscaling and multi AZ and observability | Many more moving parts to run |
| 6 | Beyond | Writes outgrow one database and users are global | Sharding and multi region and microservices | Cross shard queries and network calls |

---

## 2. Stage 1: 100 Users on One Server

Everything lives on one machine. The web server and the application code and the database all share the same CPU and memory and disk. This is a classic [Monolithic Architecture](/hld/topic/monolithic-architecture) and it is the right choice at the start.

It is cheap and easy to debug because every log is in one place. The weak spot is clear. If the machine goes down the whole product is offline.

---

## 3. Stage 2: 1,000 Users and a Separate Database

Pages now slow down whenever a big query runs because the app and the database fight over one machine. The fix is to move the database to its own server so each machine can be sized for its job.

![Stage one shows users hitting one server and stage two shows an app server talking to a separate database server](../images/scaling-from-zero-to-million-users/early.png)

*Stages 1 and 2: from one box to two*

When a machine gets busy again the easiest move is a bigger machine. That is called vertical scaling and it needs no code changes. [Vertical vs Horizontal Scaling](/hld/topic/vertical-vs-horizontal-scaling) compares this with adding more machines.

The new problem is that big machines get very expensive and still have a ceiling. There is also only one app server so one crash takes the site down.

---

## 4. Stage 3: 10,000 Users and a Load Balancer

Now the app server sits at 90% CPU at peak and one crash would take the site down. So the team adds more app servers behind a load balancer.

The load balancer passes each request to a healthy server and skips dead ones. The full lesson on [load balancers](/hld/topic/what-are-load-balancers) covers how.

### 4.1 Servers Must Become Stateless

If a session sits in the memory of Server 1 then a request that lands on Server 2 looks logged out. So sessions move to a shared store such as Redis and every app server becomes identical. [Stateful vs Stateless Architecture](/hld/topic/stateful-vs-stateless-architecture) explains why.

![A load balancer spreads users across three app servers that share Redis for sessions and one database](../images/scaling-from-zero-to-million-users/stage3.png)

*Stage 3: identical app servers behind a load balancer*

The new problem moves one step down. Every app server now sends its queries to one database.

---

## 5. Stage 4: 100,000 Users and a Busy Database

Most apps read far more than they write. On NoteNest a popular note might be opened 5,000 times and edited once. So the next fixes all take reads away from the main database.

### 5.1 Cache the Hot Data

A cache is a fast in memory store for answers to common queries. If 80% of reads hit the cache the database sees one fifth of the read load. The cost is stale data. The [caching lesson](/hld/topic/what-is-caching) covers how caches stay fresh.

### 5.2 Add Read Replicas

Read replicas are copies of the database that serve reads while the primary takes all writes. The cost is replication lag so a user may briefly read an older copy. See [Read Replicas](/hld/topic/read-replicas).

### 5.3 Move Files to a CDN

PDFs and images should not travel through app servers. Keep them in object storage and let a CDN hold copies in many cities so a student in Chennai downloads from nearby. See [Content Delivery Network (CDN)](/hld/topic/content-delivery-network).

![App servers read hot data from a cache and reads from replicas and writes to a primary while files go through a CDN](../images/scaling-from-zero-to-million-users/stage4.png)

*Stage 4: three ways to protect the database*

---

## 6. Stage 5: 1 Million Users and Real Spikes

Now traffic jumps tenfold at exam time and slow tasks block users and one failed data centre can take the site down.

- **Message queues for slow work:** the app drops slow work such as making a PDF preview into a queue and replies at once. Workers finish it later. See [Message Queues](/hld/topic/message-queues).
- **Autoscaling for spikes:** app servers are added and removed with demand so nobody pays for peak capacity all day. See [Autoscaling](/hld/topic/autoscaling).
- **Multi AZ for failures:** servers and a standby database run in two separate data centres in one region so one can fail safely. See [Multi-AZ Deployment](/hld/topic/multi-az-deployment).
- **Observability to see trouble:** logs and metrics and traces show where a slow request spent its time. See [Three Pillars of Observability](/hld/topic/three-pillars-of-observability).

![A load balancer feeds app servers in two zones that an autoscaler grows while slow jobs go through a queue to workers](../images/scaling-from-zero-to-million-users/stage5.png)

*Stage 5: absorbing spikes and surviving failures*

The new problem is operational. Every one of these parts can fail in its own way so monitoring becomes a daily job.

---

## 7. Beyond a Million Users

Past this point the limits are writes and geography and people. Many large products never need all three moves.

- **Sharding:** when one primary cannot take all the writes the data is split across databases by a key such as user id. Queries across shards become hard. See [Sharding](/hld/topic/sharding).
- **Multi region:** global users get a nearby copy of the app and data. Keeping data in sync across oceans is the hard part. See [Multi-Region Databases](/hld/topic/multi-region-databases).
- **Microservices:** when 200 engineers share one codebase every deploy becomes a traffic jam. Services let teams ship on their own. This fixes a people problem and not a traffic problem. See [Microservices Architecture](/hld/topic/microservices-architecture).

---

## 8. Do Not Scale Too Early

Arjun's plan for Kubernetes and five databases on day one is called premature complexity. Each component costs money and setup time and is one more thing that can fail at 2 am. Sharding a 10 GB database makes every query harder and buys nothing.

Design for the next stage and not the last one. Keeping servers stateless and files out of the database is cheap early and costly later so do those from the start. [Building Blocks of System Design](/hld/topic/building-blocks-of-system-design) lists each piece with its cost.

> **Golden Rule**
> 
> Add a component only when a measured bottleneck asks for it. Every piece you add removes one problem and brings a new one.

---

## 9. A Worked Example

Let us follow NoteNest from launch to one million users. All numbers are hypothetical.

> 💡 **Dry Run**
> 
> - **Month 1 with 300 users:** one server runs at 15% CPU. Nothing to fix.
> - **Month 4 with 3,000 users:** pages take 1.8 seconds when search runs because app and database share 4 GB of memory. The database moves out and pages drop to 300 ms.
> - **Month 6 in exam week with 20,000 users:** the peak is 400 requests per second and one app server handles about 150. That needs 400 ÷ 150 which rounds up to 3 servers. They run 4 behind a load balancer so one can fail. Sessions move to Redis.
> - **Month 12 with 200,000 users:** the database gets 2,000 reads per second and sits at 85% CPU. A cache with an 80% hit rate cuts that to 400 reads per second. PDFs move to object storage behind a CDN.
> - **Month 20 with 1.2 million users:** results day brings ten times normal traffic. Previews go to a queue. Autoscaling runs 6 to 30 app servers across two zones.

| Month | Users | Bottleneck | Fix | Result |
|---|---|---|---|---|
| 1 | 300 | None | One server | Cheap and simple |
| 4 | 3,000 | Shared memory | Separate database server | Pages from 1.8 s to 300 ms |
| 6 | 20,000 | One app server CPU | Load balancer and 4 app servers | Survives one server crash |
| 12 | 200,000 | Database reads | Cache and CDN | Database reads from 2,000 to 400 per second |
| 20 | 1.2 million | Spikes and slow tasks | Queue and autoscaling and two zones | Handles ten times the normal peak |

NoteNest never sharded because one primary still handles its writes. It stayed in one region because its users are in India. It is still one codebase because the team has six engineers.

---

## 10. Common Mistakes

These come up in interviews and in real startups.

- **Building for a million users on day one:** a college project does not need sharding or Kafka. It needs users.
- **Adding servers without fixing state:** a load balancer in front of servers that keep sessions in memory logs users out at random.
- **Scaling the app tier and forgetting the database:** ten app servers only move the queue to the database.
- **Fixing without measuring:** adding a cache when the real problem is one slow query without an index.
- **Treating microservices as a scaling fix:** services solve team coordination. They add network calls and do not make one request faster.

---

## 11. Questions Interviewers Ask

Many interviews start simple and then ask you to handle ten times more.

- **How would you scale a single server app?** Split out the database. Add a load balancer with stateless servers. Protect the database with a cache and replicas and serve files from a CDN. Then add queues and autoscaling and zones.
- **Why must app servers be stateless before adding a load balancer?** Any request can land on any server so sessions must live in a shared store.
- **Your database is at 90% CPU and most queries are reads. What do you do?** Add a cache for hot data and read replicas for other reads. Sharding is for when writes or data size outgrow one primary.
- **When would you not add a component?** When no measured bottleneck asks for it. Each piece adds cost and failure modes.
- **Are microservices needed for a million users?** Not for traffic. A monolith behind a load balancer can serve millions. Services help when many teams share one codebase.

---

## 12. Quick Revision

Use this table to revise the whole journey in two minutes.

| Point | Remember This |
|---|---|
| Core idea | Grow one bottleneck at a time |
| Scaling loop | Measure then find the bottleneck then add the smallest fix then pay its cost |
| Stage 1 | One server is right at the start |
| Stage 2 | Separate the database and scale up first |
| Stage 3 | Load balancer with stateless app servers |
| Stage 4 | Cache and read replicas and CDN protect the database |
| Stage 5 | Queues and autoscaling and multi AZ and observability |
| Beyond | Sharding for writes and regions for distance and services for teams |
| Real driver | Requests per second and data size and not signups |
| Premature complexity | Every extra piece costs money and adds failures |

---

## 13. Where to Go Next

Start with these full lessons.

- [Vertical vs Horizontal Scaling](/hld/topic/vertical-vs-horizontal-scaling): when to buy a bigger machine and when to add more machines.
- [Stateful vs Stateless Architecture](/hld/topic/stateful-vs-stateless-architecture): why stateless servers make scaling out easy.
- [What are Load Balancers?](/hld/topic/what-are-load-balancers): how traffic is spread and how dead servers are skipped.
- [What is Caching?](/hld/topic/what-is-caching): where caches sit and how they stay fresh.
- [Sharding](/hld/topic/sharding): how data is split when one database is not enough.
- [Autoscaling](/hld/topic/autoscaling): how the server count follows demand.
