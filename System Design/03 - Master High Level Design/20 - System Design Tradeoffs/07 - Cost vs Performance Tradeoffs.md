# Cost vs Performance Tradeoffs

*Master High Level Design › System Design Tradeoffs*

Source: https://algorithmxlr8.io/hld/cost-vs-performance-tradeoffs

An online test series platform in Gwalior helps 2 lakh students prepare for engineering and medical entrance exams. Every Sunday at 10 AM about 50,000 students sit the weekly mock test together. On weekdays only a few thousand are online at any time.

To keep Sunday smooth the team runs 40 app servers all week. The cloud bill reaches ₹4 lakh a month and most of those servers sit almost idle six days out of seven. Meanwhile the product head asks for answer saving to drop from 300 ms to 50 ms. The engineering estimate is three times the current bill for a multi region database.

Both decisions were about the same question. How much speed is worth how much money?

![A bar chart where p99 latency falls from 400 ms at ₹1 lakh a month to 200 ms at ₹2 lakh and 120 ms at ₹4 lakh and 90 ms at ₹8 lakh and 80 ms at ₹16 lakh so each doubling buys less](../images/cost-vs-performance-tradeoffs/curve.png)

*Each extra rupee buys less speed*

This topic explains **cost versus performance tradeoffs**. You will learn how to define good enough performance and where cloud money actually goes. You will also learn the common levers such as caching and autoscaling and pricing models and a simple process for making these decisions with numbers.

---

## 1. What Is the Tradeoff?

Almost every way of making a system faster or more reliable costs something. More servers and bigger databases and extra regions and more caches all add to the bill. They also add complexity that engineers must run and debug.

The goal is not the fastest possible system. The goal is a system that meets its performance targets at the lowest total cost. Going beyond the target spends money users do not notice.

> 💡 **Think of Booking Train Tickets**
> 
> A family travelling from Gwalior to Delhi can take a sleeper class train or third AC or first class or a flight. Each step costs more and saves some comfort or time.
> 
> For a four hour daytime trip the chair car is perfectly fine. Paying for first class would not make them arrive any earlier. For an overnight journey with elderly parents a better class is worth it.
> 
> **Cost versus performance is that choice. Pay for speed only where it changes the experience that matters.**

---

## 2. Decide What Good Enough Means

You cannot balance cost and performance without a target. Write targets as service level objectives.

- **Latency:** 95% of answer saves finish within 300 ms.
- **Availability:** the test system is up 99.9% of the time during test hours.
- **Throughput:** the system handles 50,000 students submitting answers in the same hour.
- **Freshness:** leaderboards update within 60 seconds of the test ending.

Targets should come from what users notice and what the business needs. Studies of web pages show that people feel delays above a few hundred milliseconds while differences below about 100 ms are hard to notice. The Gwalior team tested answer saving and found students could not tell 300 ms from 50 ms. They could tell when a save failed.

### 2.1 Diminishing Returns

The first improvements are cheap and the last ones are very expensive. Going from 400 ms to 200 ms might mean fixing a slow query. Going from 90 ms to 80 ms might mean a second region and a new database. Plot cost against the metric and stop where the curve flattens.

---

## 3. Where the Money Goes

A cloud bill has a few big parts. Knowing them shows where the levers are.

| Cost Area | What Drives It | Main Levers |
|---|---|---|
| Compute | Number and size of servers and how long they run | Right sizing and autoscaling and pricing plans |
| Databases | Instance size and replicas and IOPS | Caching and query tuning and read replicas only where needed |
| Storage | GB stored and storage class and backups | Tiering and lifecycle rules and compression |
| Data transfer | Traffic leaving the cloud and crossing zones or regions | CDN and compression and keeping chatty services together |
| Managed services | Convenience premiums over self run software | Use where the time saved is worth it |
| People | Engineer time to build and run and debug | Simpler designs and managed services |

People cost is easy to forget. A self hosted database may save ₹30,000 a month in fees and cost far more in engineer time spent on upgrades and incidents.

---

## 4. Common Tradeoffs

These choices come up in almost every design.

| Choice | Spend More On | To Gain |
|---|---|---|
| Caching | Memory for Redis or a CDN | Faster reads and a smaller database |
| Replication | Extra database copies | Read capacity and availability |
| Multi region | A second full stack and cross region traffic | Lower latency far away and survival of a region outage |
| Headroom | Idle capacity | Safety during spikes |
| Faster storage | SSD and provisioned IOPS | Lower query latency |
| Real time processing | Always on stream processors | Fresh results instead of nightly batches |
| Compression | CPU time | Less storage and less network transfer |

Some choices save money and improve performance together. Caching often lets a team downsize the database. Compression often cuts transfer bills more than it costs in CPU. Fixing an N+1 query problem removes load for free as the **N+1 Query Problem** topic shows.

---

## 5. The Price of Each Extra Nine

Reliability follows the same curve as speed. Each extra nine of availability costs far more than the last.

| Availability | Downtime Allowed per Month | Typical Design |
|---|---|---|
| 99% | About 7 hours | A single server with backups |
| 99.9% | About 44 minutes | Several servers behind a load balancer in one zone or more |
| 99.99% | About 4 minutes | Multiple zones with automatic failover and careful deploys |
| 99.999% | About 26 seconds | Multiple regions and heavy investment in automation |

Moving from one zone to three roughly doubles some costs. Moving to multiple active regions can double them again and adds hard consistency problems. The Gwalior platform needs high availability only during test hours. It runs in two zones and skips a second region because a short outage on a Tuesday afternoon costs far less than a permanent second stack.

---

## 6. Paying for Peaks

Traffic is rarely flat. Sizing for the peak all the time is the most common way to waste money.

![Daily demand is 3 to 5 servers from Monday to Saturday and jumps to 40 at Sunday 10 AM while a fixed fleet sized for the peak runs 40 servers all week](../images/cost-vs-performance-tradeoffs/peak.png)

*A fixed fleet sized for the peak sits idle most of the week*

- **Peak to average ratio:** the Gwalior platform needs about ten times more capacity on Sunday morning than on a typical weekday.
- **Autoscaling:** add servers as load rises and remove them after. The **Autoscaling** topic covers the details.
- **Scheduled scaling:** known peaks such as the Sunday test can scale up at 9:30 AM before the rush because autoscaling reacts with a delay.
- **Queues:** work that can wait such as result calculation goes into a queue and is processed steadily instead of needing peak capacity.
- **Load shedding:** protect the core during extreme spikes instead of paying for every possible burst as the **Load Shedding** topic explains.

Some headroom is still needed. Running servers at 100% CPU leaves no room for a sudden burst. Many teams target around 50 to 70% utilisation at peak.

---

## 7. Pricing Models

The same server can cost very different amounts depending on how you buy it.

| Model | Discount | Catch | Good For |
|---|---|---|---|
| On demand | None | Highest price | Short spikes and experiments |
| Reserved or savings plans | Up to about 72% on AWS for three year terms | You commit to pay for one or three years | The steady baseline that always runs |
| Spot or preemptible | Up to about 90% | The cloud can take the server back with a two minute warning on AWS | Stateless workers and batch jobs that can restart |

A common mix covers the always on baseline with reserved capacity and handles peaks with on demand servers. Batch jobs such as generating score reports run on spot servers.

### 7.1 Serverless or Always On

Serverless functions charge per request and per millisecond of run time. They cost nothing when idle and scale up quickly. That suits spiky or low traffic such as a contact form or a nightly report trigger. At steady high traffic always on servers are usually cheaper per request. Serverless can also add a short delay called a cold start when a new instance launches. Many systems mix both and keep core APIs on servers while side jobs run as functions.

### 7.2 Managed or Self Run

| Factor | Managed Service | Self Run on Servers |
|---|---|---|
| Monthly fee | Higher | Lower |
| Engineer time | Low because upgrades and backups and failover are handled | High |
| Control | Limited to what the provider allows | Full |
| Best for | Small and medium teams and critical stateful systems | Large teams with deep expertise or very large scale |

---

## 8. Right Sizing

Many servers are bigger than they need to be.

- **Measure utilisation:** a database at 15% CPU and 30% memory for months can probably drop a size.
- **Match the instance family:** memory heavy caches need memory optimised machines and CPU heavy services need compute optimised ones.
- **Try ARM instances:** AWS reports better price performance for its Graviton ARM servers than comparable x86 ones for many workloads.
- **Turn off what is idle:** test environments can shut down at night and at weekends.

---

## 9. Data Transfer Costs

Network charges surprise many teams.

- **Egress:** data leaving the cloud to users is billed per GB. A CDN serves repeated content from the edge and cuts origin egress.
- **Cross zone traffic:** many clouds charge for traffic between availability zones. Chatty services spread across zones pay on every call.
- **Cross region traffic:** replicating databases between regions costs more than within one region.
- **Compression:** gzip or Brotli on API responses often shrinks JSON several times over.

---

## 10. Unit Economics

Total cost alone hides whether the system is getting more efficient. Track cost per unit of value.

| Metric | Example |
|---|---|
| Cost per thousand requests | ₹2 per thousand API calls |
| Cost per active user per month | ₹1.80 per monthly active student |
| Cost per business event | ₹0.15 per mock test taken |

If users double and the bill doubles the system scales linearly. If the bill grows faster than users something is getting less efficient. Tag every cloud resource with its team and service so costs can be split and owned. Set budgets and alerts so a runaway job is noticed in hours rather than at month end.

---

## 11. A Process for Decisions

Turn cost and performance debates into a repeatable process.

![Set the target such as p95 under 300 ms then measure today's latency and monthly cost then list options with their cost and gain then choose the cheapest option that meets the target then ship it and review every month](../images/cost-vs-performance-tradeoffs/decide.png)

*A simple process for cost and performance decisions*

1. Agree on the target with product and business.
2. Measure where you are today on both latency and cost.
3. List options with their expected gain and monthly cost and engineering effort.
4. Pick the cheapest option that meets the target.
5. Review monthly because traffic and prices and features change.

---

## 12. A Worked Example

The Gwalior platform runs 40 app servers all week at about ₹10,000 per server per month. Weekday demand needs 3 to 5 servers and the Sunday test needs about 40 for two and a half hours.

> 💡 **Dry Run**
> 
> - **Fixed fleet:** 40 × ₹10,000 = ₹4 lakh a month.
> - **Baseline on reserved pricing:** 4 servers that always run at about ₹6,000 each = ₹24,000.
> - **Sunday test:** scheduled scaling adds 36 servers from 9:30 AM for 2.5 hours. That is 36 × 2.5 × 4 Sundays = 360 server hours at about ₹14 an hour = about ₹5,000.
> - **Evening peaks:** autoscaling adds about 4 servers for 4 hours a day. That is 4 × 4 × 30 = 480 server hours = about ₹6,700.
> - **New compute total:** about ₹36,000 a month instead of ₹4 lakh. That is a saving of about 90%.
> - **The 50 ms request:** a multi region database would triple the database bill for a gain students cannot notice. The team keeps the 300 ms target.
> - **Where money did go:** a durable queue for answer saves so no answer is lost during spikes. It costs about ₹8,000 a month and fixes what students actually complained about.

| Item | Before | After |
|---|---|---|
| App servers | ₹4 lakh monthly | About ₹36,000 monthly |
| p95 answer save | About 300 ms | About 300 ms |
| Lost answers during the Sunday spike | A few hundred | Zero with the queue |
| Multi region database | Proposed | Rejected with numbers |

---

## 13. Common Mistakes

Teams lose money and speed in familiar ways.

- **No targets:** every debate becomes opinion and the most cautious option wins.
- **Sizing for the peak all week:** idle servers burn money six days out of seven.
- **Chasing tiny latency gains:** doubling the bill to save 10 ms nobody notices.
- **Ignoring data transfer:** cross zone and egress charges grow quietly.
- **Never revisiting reserved plans:** commitments for servers you no longer use.
- **Counting only cloud fees:** self run systems cost engineer time too.
- **Cutting cost in the wrong place:** removing a cache can force a much bigger database.

---

## 14. Questions Interviewers Ask

Interviewers often end a design round by asking how you would make it cheaper. These answers cover the usual follow ups.

- **How do you decide how fast is fast enough?** Set service level objectives based on what users notice and what the business needs.
- **How would you cut the bill without hurting users?** Autoscaling and right sizing and reserved pricing for the baseline and caching and CDNs.
- **When is spending more worth it?** When it moves a metric users or the business feel such as failed saves or checkout time.
- **How do you handle a weekly spike?** Scheduled scaling before the spike plus autoscaling and queues for deferrable work.
- **What hidden costs do you watch?** Data transfer and managed service premiums and engineer time.
- **How do you track efficiency?** Unit costs such as cost per thousand requests or per active user.

> **Golden Rule**
> 
> Decide what fast enough means before spending a rupee. Then pick the cheapest design that meets that target and check the numbers again every month.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Goal | Meet targets at the lowest total cost |
| Targets | Service level objectives from user impact |
| Curve | Each extra rupee buys less speed |
| Big costs | Compute and databases and storage and transfer and people |
| Peaks | Autoscaling and scheduled scaling and queues |
| Extra nines | Each one costs much more than the last |
| Pricing | Reserved for the baseline and spot for batch |
| Right sizing | Measure utilisation and shrink idle servers |
| Transfer | CDN and compression and fewer cross zone calls |
| Unit cost | Cost per request or per user |
| Process | Target then measure then options then cheapest that works |
