# Request Hedging

*Master High Level Design › API Infrastructure*

Source: https://algorithmxlr8.io/hld/request-hedging

A quick commerce grocery app in Latur promises delivery in fifteen minutes. Every time a customer types in the search box the app calls a search service with twenty replicas. Most searches return in about 40 ms.

But about one search in a hundred took close to a second. Sometimes a replica was paused for garbage collection. Sometimes it shared a machine with a noisy batch job. The home screen made several searches at once so one slow reply held the whole screen. Customers in the evening rush saw a spinner and many switched to a rival app. The median looked great on dashboards but the slow tail was costing orders.

The team added **request hedging**. If a search replica has not answered in 80 ms the gateway sends the same search to a second replica and uses whichever answer comes first. The slow 1 percent almost always finds a fast replica on the second attempt. The p99 latency fell from about 900 ms to about 140 ms while total search traffic grew by only about 4 percent.

![The search gateway sends a search for atta 5 kg to replica A and gets no reply after 80 ms so it sends the same search to replica B which returns results at 95 ms and the gateway cancels the first request and returns the results from replica B to the app](../images/request-hedging/overview.png)

*A second copy of a slow request goes to another replica*

This topic explains **request hedging**. You will learn why tail latency matters and how hedging cuts it. You will also learn how to pick the hedge delay and the rules that keep hedging safe. Finally you will see how hedging compares with retries and where it is built into tools such as gRPC and Envoy and Cassandra.

---

## 1. The Tail Latency Problem

Averages hide pain. A service with a median of 40 ms can still have a p99 of 900 ms. That means one request in a hundred is twenty times slower than normal.

| Cause of a Slow Request | Example |
|---|---|
| Garbage collection pause | A Java replica stops for 600 ms |
| Noisy neighbour | Another job on the same host uses all the disk |
| Cold cache | A replica just restarted and reads from disk |
| Network blip | One packet is lost and resent |
| Background work | Compaction or log rotation on one node |

These causes are random and short. They hit a different replica each time. Fan out makes them worse. If a page calls five services then a 1 percent tail on each becomes about a 5 percent chance that the page is slow. The **Scatter-Gather and Aggregator** topic shows how quickly this grows with more recipients.

> 💡 **Think of Calling Two Auto Drivers**
> 
> You need an auto rickshaw to the station. You call your usual driver and he says he will come. Ten minutes pass and he has not arrived. Most days he comes in five minutes.
> 
> So you call a second driver from the stand. Whoever reaches first takes you. You call the other one and tell him not to come. You paid nothing extra and you caught your train.
> 
> **The second call is a hedge. You make it only after the normal waiting time has passed and you cancel the loser as soon as one arrives.**

---

## 2. What Request Hedging Is

Request hedging sends a duplicate of a slow request to another server and uses the first response.

1. Send the request to one replica.
2. Start a timer set to the hedge delay such as the p95 latency.
3. If the reply arrives first then stop and do nothing more.
4. If the timer fires first then send the same request to a different replica.
5. Use whichever reply arrives first.
6. Cancel the other request so it stops using resources.

The idea comes from the Google paper **The Tail at Scale** by Jeff Dean and Luiz Barroso. In one Bigtable test a hedge after 10 ms cut the 99.9th percentile latency of reading 1,000 keys from 1,800 ms to 74 ms while sending only 2 percent more requests.

![A chart compares latency before and after hedging where p50 stays at 40 ms while p99 falls from 900 ms to 140 ms and p99.9 falls from 980 ms to 210 ms](../images/request-hedging/latency.png)

*Latency at each percentile before and after hedging*

Simple probability explains why it works. If any one replica is slow 1 percent of the time and slowness is random then both the first and the second replica are slow only about 1 time in 10,000. The second copy turns a common delay into a very rare one.

The median barely changes. Hedging does nothing for requests that were already fast. It only rescues the slow tail which is exactly where users feel pain.

---

## 3. Choosing the Hedge Delay

The delay decides the balance between speed and extra load.

| Delay | Extra Load | Effect on Tail |
|---|---|---|
| Zero which means send two at once | About 100 percent | Best tail but doubles cost |
| p50 latency | About 50 percent | Very good tail and heavy cost |
| p95 latency | About 5 percent | Large tail improvement for little cost |
| p99 latency | About 1 percent | Smaller improvement and very cheap |

Most systems start with the p95 latency. Only requests slower than 95 percent of normal get a hedge so extra load stays near 5 percent. Better systems measure latency continuously and adjust the delay as conditions change. A fixed delay set during a quiet week may be wrong during a festival sale.

### 3.1 Adaptive Delays

An adaptive hedger keeps a rolling record of latency for each endpoint over the last minute. It reads the current p95 from that record and uses it as the delay. A small floor such as 20 ms stops a burst of very fast replies from making the delay so short that hedges fire too often.

---

## 4. Rules That Keep Hedging Safe

Hedging sends the same request twice. Done carelessly it can cause harm.

![An incoming request is checked for whether it is safe to send twice and if not it is not hedged and is retried with an idempotency key and if it is safe the system checks whether hedge budget is left and if not waits for the first reply and if yes waits the p95 delay then hedges to another replica and takes the first reply and cancels the rest](../images/request-hedging/decide.png)

*Hedge only safe requests and only within a budget*

- **Hedge only idempotent requests:** reads such as search are safe. Payments and order creation are not unless they carry an idempotency key. The **Idempotency** topic explains such keys.
- **Use a different replica:** sending the hedge to the same slow machine helps nobody. A different zone is even better.
- **Cancel the loser:** otherwise every hedge doubles work on the backend.
- **Set a hedge budget:** for example hedges may never exceed 5 percent of requests.
- **Stop hedging under overload:** if every replica is slow then more copies only make it worse.
- **Limit attempts:** one hedge per request is usually enough.

The overload rule is the most important. Hedging helps when slowness is random and rare. When slowness is everywhere because the system is overloaded hedging adds fuel to the fire. A budget stops this automatically because hedges run out as slow requests become common.

---

## 5. Hedging Compared With Retries and Timeouts

These three tools are often confused.

| Tool | When It Acts | Goal | Risk |
|---|---|---|---|
| Timeout | After a fixed wait | Stop waiting for a stuck call | Gives up even when the answer was near |
| Retry | After a failure or timeout | Recover from errors | Waits the full timeout first so it is slow |
| Hedge | After a short delay while the first call still runs | Cut tail latency | Extra load if not budgeted |

A retry waits for the first attempt to fail. A hedge does not wait. Both copies run at the same time and the first answer wins. Many systems use all three together. A hedge at the p95 delay and a timeout at 2 seconds and one retry for clear errors.

---

## 6. Tied Requests

The Tail at Scale paper also describes **tied requests**. The client sends the request to two servers at once and tells each server about the other. Both requests wait in their server's queue. Whichever server starts work first tells the other to drop its copy.

Tied requests cut queueing delay without doubling the actual work because only one server does the job. They need servers that can talk to each other and cancel queued work. That is why they are less common than simple hedging outside large internal systems.

---

## 7. Where Hedging Is Built In

You rarely need to write hedging from scratch.

| Tool | Support |
|---|---|
| gRPC | A hedging policy in service config with max attempts and a hedging delay |
| Envoy proxy | Can hedge when a per try timeout fires and use the first response |
| Apache Cassandra | Speculative retry sends a read to another replica after a latency percentile |
| Linkerd and other meshes | Retry budgets that limit extra traffic |
| Client libraries | Some HTTP clients offer hedged requests with a delay setting |

Cancellation must reach the server. gRPC passes cancellation to the server so a handler can stop work early. With HTTP/2 the client resets the stream. Server code should check for cancellation in long loops and database calls or the loser keeps running after nobody needs it.

Putting hedging in a proxy or service mesh means every service gets it with a configuration change. The **Service Mesh** topic explains how such proxies sit beside each service.

---

## 8. Measuring Hedging

Watch a few numbers to know whether hedging is helping.

| Metric | Healthy Range | What It Tells You |
|---|---|---|
| Hedge rate | About 3 to 6 percent | How often the delay fires |
| Hedge win rate | High when the tail is random | How often the second copy answers first |
| Extra backend load | Below the budget | Real cost of hedging |
| p99 and p99.9 latency | Falling after rollout | Whether users feel the benefit |
| Cancellations completed | Close to all hedges | Whether losers stop cleanly |

A rising hedge rate is an early warning. It often means the whole service is slowing down rather than a few random replicas.

---

## 9. A Worked Example

Here is the Latur grocery app after the change.

> 💡 **Dry Run**
> 
> - **Traffic:** about 1,200 searches a second at the evening peak across 20 replicas.
> - **Before:** p50 of 40 ms and p95 of 80 ms but p99 of about 900 ms.
> - **Home screen:** 4 searches at once so about 4 percent of screens waited on a slow search.
> - **Hedge delay:** 80 ms which is the measured p95.
> - **Hedge rate:** about 5 percent of searches send a second copy.
> - **Cancellation:** losers are cancelled so real extra load is about 4 percent or about 48 searches a second.
> - **Budget:** hedges are capped at 6 percent and switch off if more than 20 percent of searches cross 80 ms.
> - **After:** p99 of about 140 ms and p99.9 of about 210 ms.
> - **Business result:** abandoned searches in the evening fell by about a third.

| Measure | No Hedging | Hedging at p95 |
|---|---|---|
| p50 latency | 40 ms | 40 ms |
| p99 latency | About 900 ms | About 140 ms |
| Extra search load | None | About 4 percent |
| Slow home screens | About 4 percent | Under 1 percent |

---

## 10. Real World Examples

Hedging is common in large scale systems.

| Example | Use |
|---|---|
| Google Bigtable and search | Hedged and tied requests from The Tail at Scale |
| Apache Cassandra | Speculative retry for reads that are slow on one replica |
| gRPC users | Hedging policies for read heavy services |
| Envoy based meshes | Per try timeouts with hedging at the proxy |
| Large caches and key value stores | Duplicate reads to cut tail latency |

---

## 11. Common Mistakes

These mistakes turn hedging into a problem.

- **Hedging writes without idempotency:** orders or payments happen twice.
- **No budget:** hedges multiply load during an overload.
- **Not cancelling losers:** backend work doubles for every hedge.
- **Hedging to the same replica:** the second copy is as slow as the first.
- **Delay too short:** half of all requests send copies.
- **Fixed delay forever:** normal latency changes and the delay goes stale.
- **Hiding real problems:** hedging masks a slow node that should be fixed.

---

## 12. Questions Interviewers Ask

Hedging comes up when interviews discuss latency at scale.

- **What is request hedging?** Sending a duplicate of a slow request to another replica and using the first reply.
- **Why does it help?** Tail slowness is random so a second replica is usually fast.
- **How do you choose the delay?** Often the p95 latency so extra load stays near 5 percent.
- **Which requests can be hedged?** Idempotent ones such as reads or writes with idempotency keys.
- **How is it different from a retry?** A retry waits for failure while a hedge runs in parallel.
- **What is a hedge budget?** A cap on extra requests that also protects against overload.
- **What are tied requests?** Two queued copies where the first server to start cancels the other.
- **Which tools support it?** gRPC and Envoy and Cassandra speculative retry.

> **Golden Rule**
> 
> Hedge only safe requests and only after the normal waiting time. Send the copy to a different replica and cancel the loser and keep the extra traffic inside a small budget.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | Rare random slowness in the tail |
| Hedge | Second copy after a delay and first reply wins |
| Source | The Tail at Scale paper by Google |
| Delay | Usually the p95 latency |
| Extra load | About 5 percent at p95 |
| Safety | Idempotent requests only |
| Replica | Always a different one |
| Cancel | Stop the loser |
| Budget | Cap hedges and stop under overload |
| Versus retry | Parallel rather than after failure |
| Tied requests | First to start cancels the other |
| Tools | gRPC and Envoy and Cassandra |
