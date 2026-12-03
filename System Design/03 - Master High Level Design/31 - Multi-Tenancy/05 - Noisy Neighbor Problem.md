# Noisy Neighbor Problem

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/noisy-neighbor-problem

An email marketing company in Kakinada sends mail for 1,200 businesses. Most are small shops that send a few hundred order confirmations and password resets a day. One customer is a large retail chain with 36 lakh subscribers.

On a Saturday morning the chain launched its festive sale campaign. All 36 lakh emails landed in the one shared queue. The company had 40 workers that sent about 2,000 emails a second so the campaign needed 30 minutes to clear. Every other customer's mail joined the back of that line.

A shop owner in Vizag tried to reset a password and the mail arrived 28 minutes later. A clinic's appointment reminders went out after the appointments had ended. Support received 300 tickets. Nothing was broken and no server had failed. CPU looked fine and the dashboard was green on average. One customer had simply taken the whole system for half an hour.

The team gave each tenant its own lane in the queue and made workers take turns. They also put transactional mail ahead of bulk campaigns. The chain's next campaign took 33 minutes instead of 30 and everyone else's mail went out in under 2 seconds.

![A big tenant with 36 lakh campaign emails and 1,199 small tenants with password reset emails all enter one shared first in first out queue served by 40 shared workers at 2,000 emails per second so small tenants wait about 30 minutes](../images/noisy-neighbor-problem/overview.png)

*One heavy tenant takes the whole shared queue*

This topic explains the **noisy neighbor problem**. You will learn which shared resources tenants fight over and how to find the tenant causing trouble. You will also learn the main defences which are limits and fair scheduling and shuffle sharding and moving heavy tenants. Finally you will see how to apply these ideas to databases and caches.

---

## 1. What Is a Noisy Neighbor?

A noisy neighbor is a tenant that uses so much of a shared resource that other tenants suffer. It is usually not an attack. The heavy tenant is often a good customer doing normal work at a large scale.

The problem comes from the same sharing that makes multi tenancy cheap. Shared capacity works because tenants rarely peak together. When one tenant is far larger than the rest or peaks very sharply that bet fails.

> 💡 **Think of a Water Tank in an Apartment**
> 
> One tank on the roof feeds 40 flats. On a normal morning everyone gets enough water. Then one flat starts filling a large sump with a motor. Pressure falls and the others get a thin trickle from their taps.
> 
> Nobody broke any rule and the tank is not empty. The society can fit a flow limiter on each line or fix filling hours or give that flat a separate tank.
> 
> **Those three fixes match the software answers. Limit the tenant or schedule it fairly or move it to its own home.**

---

## 2. What Tenants Fight Over

Any shared resource with a limit can become the battleground. CPU is often the least of it.

| Resource | How It Runs Out | What Others Feel |
|---|---|---|
| Queue position | One tenant fills the line | Long delays for simple jobs |
| Database connections | A bulk job holds the pool | Requests wait for a connection |
| Disk IOPS | A large export scans a table | Every query slows down |
| Row locks | A long update holds locks | Timeouts on related work |
| Cache memory | One tenant's keys push others out | Lower hit rate and slower pages |
| Worker threads | Slow requests hold threads | Fewer threads for everyone |
| Third party limits | One tenant uses the shared API quota | Others get 429 errors |
| Network bandwidth | Large file transfers | Slow responses |

The last few are easy to miss. If your whole platform has one SMS vendor account with a limit of 500 messages a second then one tenant can spend all of it.

---

## 3. Finding the Noisy Tenant

You cannot fix what you cannot see. Averages hide the problem because a system can look healthy while a few tenants suffer badly.

- **Tag every metric by tenant:** requests and errors and latency and queue time.
- **Measure usage per tenant:** CPU seconds and rows read and bytes sent.
- **Watch top tenants:** a dashboard of the heaviest 10 tenants by each resource.
- **Track p99 per tenant:** a small tenant's slow page is often someone else's fault.
- **Tag database queries:** add the tenant to a query comment so slow logs can be grouped.

Be careful with metric labels. Thousands of tenants across many metrics can overload a metrics system. Track the top tenants in detail and send the rest to logs. The **Tenant-Level Monitoring** topic covers how.

---

## 4. Why First In First Out Is Unfair

A simple queue treats every job equally and that is exactly the problem. Fairness between jobs is not fairness between tenants. With one queue the tenant who adds the most work gets the most capacity.

### 4.1 One Lane per Tenant

Give each tenant a logical queue. A scheduler then takes a little work from each active tenant in turn.

![Tenant A has a lane with 36 lakh emails and tenants B and C have lanes with 12 and 3 emails and a round robin scheduler takes one batch from each lane in turn for the shared workers](../images/noisy-neighbor-problem/fair.png)

*Taking turns means a small tenant never waits behind a big one*

A tenant with 3 emails now waits only for one turn and not for 36 lakh emails. When nobody else is active the big tenant gets the whole system so no capacity is wasted. This is called **work conserving** scheduling.

### 4.2 Weights and Priorities

| Technique | How It Works | Use |
|---|---|---|
| Round robin | Each active tenant gets one turn | Equal sharing |
| Weighted fair queueing | Paid plans get a larger share | Plan based service levels |
| Priority lanes | Urgent work goes first | Password resets before campaigns |
| Deficit round robin | Tracks work done and not just turns | Jobs of very different size |

Separating job types is often the quickest win. Transactional mail and bulk campaigns have very different urgency so give them separate queues and workers. Keep a check that low priority work still moves or it may starve for ever.

---

## 5. Limits and Quotas

Scheduling shares capacity fairly but limits stop one tenant from taking too much in the first place.

- **Rate limits:** cap requests per second for each tenant.
- **Concurrency limits:** cap how many requests or jobs run at once.
- **Size limits:** cap upload size and batch size and page size.
- **Cost limits:** charge each query by rows or CPU rather than by count.
- **Timeouts:** stop any single query after a fixed time.

Concurrency limits deserve special attention. A hundred slow requests hurt far more than a hundred fast ones. A limit of 20 running requests per tenant protects threads and connections regardless of how long each request takes. The **Tenant Quotas and Rate Limits** topic explains how to set and enforce these.

---

## 6. Bulkheads and Shuffle Sharding

Some failures come from what a tenant sends and not how much. One poison request can crash any worker it reaches. If a client retries then it can walk across the whole fleet and take down everything.

### 6.1 Bulkheads

A bulkhead splits resources into pools. One tenant class or job type cannot use more than its pool. Free users may run on a separate set of workers so that paid users are safe. The **Bulkhead Pattern** topic explains the idea.

### 6.2 Shuffle Sharding

Plain sharding splits tenants into groups. A bad tenant then harms everyone in its group. **Shuffle sharding** does better. Each tenant gets its own random small set of workers. Two tenants rarely end up with the same group.

![Tenant A sends poison requests to workers 1 and 4 which fail while tenant B uses workers 4 and 6 and still has worker 6 healthy and tenant C uses workers 2 and 7 and is not affected](../images/noisy-neighbor-problem/shuffle.png)

*A bad tenant damages only the few workers it reaches*

With 8 workers and 2 per tenant there are 28 possible pairs. If tenant A kills its 2 workers then only tenants with that exact pair lose everything. Tenants who share one worker fail over to their other one. With 100 workers and 5 per tenant there are about 7.5 crore combinations. AWS has written about using this method in Route 53 where 2,048 virtual name servers with 4 per customer give about 730 billion combinations.

---

## 7. Protecting the Database

The database is the most common battleground because it is the hardest part to scale.

| Technique | What It Does |
|---|---|
| Connection limits per tenant | One tenant cannot hold the entire pool |
| Statement timeouts | A runaway query is stopped |
| Read replicas for reports | Heavy reads leave the primary alone |
| Batch writes in small chunks | Locks are held briefly |
| Queues for bulk imports | Imports run at a controlled pace |
| Paging by key instead of offset | Large exports stay cheap |
| Hot tenant migration | A heavy tenant moves to its own shard |

Remember that a composite index beginning with tenant_id limits a query to one tenant's rows. Without it a query for a tiny tenant may scan rows from a huge one.

### 7.1 Caches

In a shared Redis one tenant can evict everyone else's keys. Options include separate Redis databases for large tenants and per tenant key limits and short lifetimes for bulk data. The **Tenant-Aware Caching and Sharding** topic covers these choices.

---

## 8. Dealing With Whales

A **whale** is a tenant much larger than the others. Limits may be the wrong tool because that customer pays well and needs the capacity.

1. **Agree on expectations:** ask big customers about planned campaigns and imports.
2. **Move to a dedicated pool:** give the whale its own workers and database.
3. **Use cells:** place it in a cell of its own as the **Cell-Based Architecture** topic describes.
4. **Charge for it:** a plan with reserved capacity pays for the extra hardware.

Bin packing also helps. A placement service can spread large tenants across shards so that no two whales share one home. Watch for tenants that grow slowly and move them before they cause trouble.

---

## 9. Choosing a Defence

Each defence answers a different question. Most systems use several together.

| Symptom | First Defence | Next Step |
|---|---|---|
| Small jobs wait behind a large job | Fair lanes per tenant | Priority lanes by job type |
| One tenant sends too many requests | Rate limits | Concurrency limits |
| Slow queries stall everyone | Statement timeouts | Read replicas for reports |
| One bad request crashes workers | Shuffle sharding | Quarantine that tenant |
| One tenant is always the largest | Dedicated pool | Its own cell |
| Sudden spike from a campaign | Queue it and pace it | Ask for advance notice |

### 9.1 Neighbors Below You

You are also a tenant of your cloud provider. A virtual machine can lose CPU to others on the same host. Linux shows this as **steal time** in tools such as top. Burstable instances run out of credits and slow down without warning. Shared storage may limit IOPS at busy moments. If you see latency with no change in your own load then check these numbers. Dedicated hosts or larger instance types avoid most of it.

---

## 10. A Worked Example

Here is the Kakinada system in numbers.

> 💡 **Dry Run**
> 
> - **Capacity:** 40 workers at 50 emails a second each make 2,000 emails a second.
> - **Campaign:** 36 lakh divided by 2,000 is 1,800 seconds or 30 minutes.
> - **Before:** any email added after the campaign waited up to 30 minutes.
> - **Small tenant load:** the other 1,199 tenants send about 180 emails a second in total.
> - **Fair lanes:** the scheduler takes 100 emails per turn from each active tenant.
> - **New wait:** with 20 active lanes one full round is about 2,000 emails which takes 1 second at most.
> - **Priority:** 8 workers pick transactional mail first and help with bulk when idle. A password reset leaves in about 1 second.
> - **Campaign impact:** small tenants take about 180 of 2,000 per second. The campaign gets 1,820 per second so it takes about 33 minutes.
> - **Cost:** no new servers. The big tenant loses about 3 minutes.

| Measure | One Shared Queue | Fair Lanes |
|---|---|---|
| Password reset delay | Up to 30 minutes | About 1 second |
| Campaign duration | 30 minutes | About 33 minutes |
| Extra servers | None | None |
| Support tickets that morning | 300 | None |

---

## 11. Real World Examples

Many large platforms have written about this problem.

| Company | Approach |
|---|---|
| AWS Route 53 | Shuffle sharding limits how many customers share the same servers |
| Segment | Centrifuge gives each customer and destination a virtual queue |
| Salesforce | Governor limits cap what one transaction may use |
| Stripe | Rate limiters and load shedders protect the shared API |
| Kafka | Client quotas limit produce and fetch rates |
| Amazon DynamoDB | Admission control limits throughput per partition |

---

## 12. Common Mistakes

These mistakes leave a shared system exposed.

- **Watching only averages:** a few suffering tenants vanish in the mean.
- **One queue for all work:** bulk jobs block urgent ones.
- **Rate limits without concurrency limits:** slow requests still hold everything.
- **Hard limits on your best customer:** talk first and offer a plan that fits.
- **Sharing one vendor quota:** a third party limit is a shared resource too.
- **Unbounded queries:** a report with no timeout can stall the database.
- **Priority with no safeguard:** low priority work may starve.

---

## 13. Questions Interviewers Ask

This topic comes up in SaaS and shared platform designs. These answers cover the usual follow ups.

- **What is a noisy neighbor?** A tenant whose heavy use hurts others on shared resources.
- **How do you detect one?** Metrics tagged by tenant and a top tenants view.
- **Why is a single queue unfair?** The tenant who adds the most work gets the most capacity.
- **How do you make a queue fair?** Logical lanes per tenant with round robin or weighted scheduling.
- **What is work conserving?** Spare capacity goes to whoever needs it when others are idle.
- **What is shuffle sharding?** Each tenant gets a random handful of workers so failures overlap little.
- **Why limit concurrency as well as rate?** Slow requests hold resources long after they arrive.
- **What do you do with a whale?** Move it to a dedicated pool or cell and price that into its plan.

> **Golden Rule**
> 
> Measure every tenant and make shared queues take turns. Then give your largest customers a home of their own before they fill everyone else's.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | One tenant hurts others on shared resources |
| Shared resources | Queues and connections and IOPS and cache |
| Detection | Metrics by tenant and top tenants |
| Fair queues | One lane per tenant with round robin |
| Weights | Paid plans get a larger share |
| Work conserving | Idle capacity is never wasted |
| Limits | Rate and concurrency and size and timeouts |
| Bulkhead | Separate pools by class |
| Shuffle sharding | Random small worker set per tenant |
| Database | Pool limits and statement timeouts |
| Whale | Dedicated pool or cell |
| Trap | Averages hide the pain |
