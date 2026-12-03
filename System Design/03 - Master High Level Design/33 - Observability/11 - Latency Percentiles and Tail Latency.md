# Latency Percentiles and Tail Latency

*Master High Level Design › Observability*

Source: https://algorithmxlr8.io/hld/latency-percentiles-and-tail-latency

A grocery delivery app in Kolkata shows a product search on its home screen. The team tracked the average search time and it stayed near 180 ms. Every weekly report said search was fast.

Yet complaints kept coming. Users wrote that search froze for a few seconds. Store managers said they saw a spinner often during the evening rush. The product team checked the dashboard again and saw 180 ms and closed the tickets.

One engineer plotted every single search for one evening instead of the average. Half of all searches finished within 90 ms. Most finished within 400 ms. One search in a hundred took about 1.8 seconds and one in a thousand took more than 3 seconds. A typical user searched about 20 times a session so about 18 percent of sessions met at least one slow search.

The average had hidden all of it. The team switched their targets to percentiles and found the cause of the slow tail. A garbage collection pause on one search node and a few huge product categories were behind most of it. After the fixes p99 fell to 350 ms and the complaints stopped.

![A bar chart where the average search time is 180 ms while p50 is 90 ms and p90 is 210 ms and p95 is 400 ms and p99 is 1,800 ms and p99.9 is 3,200 ms](../images/latency-percentiles-and-tail-latency/overview.png)

*The average hides a long and painful tail*

This topic explains **latency percentiles and tail latency**. You will learn why averages mislead and how to read p50 and p99. You will also learn why the tail grows as systems fan out and how to measure percentiles correctly. Finally you will see practical ways to cut tail latency.

---

## 1. Why the Average Lies

Latency is not shaped like a neat bell curve. Most requests are fast and a few are very slow. A few slow values pull the average up while the typical user sees something faster. At the same time the average says nothing about the slow requests that users remember.

Consider 100 requests where 99 take 50 ms and one takes 5 seconds. The average is about 100 ms. No request actually took 100 ms. The average describes nobody.

> 💡 **Think of a Bus Stop Timetable**
> 
> A bus is supposed to come every 10 minutes. The depot says the average wait is 6 minutes and feels proud. But on some mornings two buses come together and then none for 40 minutes.
> 
> Commuters do not remember the average. They remember the day they waited 40 minutes and missed an exam. So a passenger would rather know how long the worst one in twenty waits are.
> 
> **Percentiles describe those waits. The tail is what people remember and what decides whether they come back.**

---

## 2. What Percentiles Mean

A percentile tells you the value below which a given share of requests fall. Sort all request times from fastest to slowest and pick a position.

| Percentile | Meaning | Also Called |
|---|---|---|
| p50 | Half of requests are faster than this | Median |
| p90 | Nine in ten requests are faster | Most users |
| p95 | Nineteen in twenty are faster | Common target |
| p99 | One in a hundred is slower | Tail |
| p99.9 | One in a thousand is slower | Deep tail |
| max | The single slowest request | Often noise |

A target such as p99 under 300 ms says that at most 1 percent of requests may be slower than 300 ms. That is far more honest than an average target. It also tells you exactly how many people will have a bad time. At 10,000 requests a second a p99 of 2 seconds means 100 slow requests every second.

### 2.1 Each Percentile Has a Job

- **p50** shows the normal experience and drifts slowly with code changes.
- **p95 and p99** show what heavy users feel and are good for service targets.
- **p99.9** matters for services called many times in each user request.
- **max** is useful for finding rare bugs but too noisy for alerts.

---

## 3. Why the Tail Matters More Than It Seems

A single user action rarely makes one request. A page may call ten services and a search may query fifty shards. The user waits for the slowest of them. So a rare slow call becomes a common slow page.

![A bar chart where the share of requests that hit at least one slow call is 1 percent with one backend call and 5 percent with 5 calls and 10 percent with 10 calls and 18 percent with 20 and 39 percent with 50 and 63 percent with 100](../images/latency-percentiles-and-tail-latency/fanout.png)

*Fan out turns a rare slow call into a common slow page*

If each call has a 1 percent chance of being slow then the chance that all calls are fast is 0.99 raised to the number of calls. With 100 calls that is about 37 percent. So 63 percent of user requests meet a slow call somewhere. The p99 of each backend becomes the median experience of the user.

Jeffrey Dean and Luiz Barroso described this in their 2013 paper The Tail at Scale. Their point was simple. In large systems you cannot remove every source of slowness so you must design to tolerate it.

### 3.1 Sessions Feel the Tail Too

The same maths applies across a session. A user who makes 20 requests with a p99 of 1.8 seconds has about an 18 percent chance of meeting a slow one. Your most active users make the most requests so they meet the tail most often. These are usually your best customers.

---

## 4. Where Tail Latency Comes From

Slowness in the tail has many small causes. Each one is rare but together they show up constantly.

| Cause | How It Creates Slow Requests |
|---|---|
| Garbage collection | The runtime pauses all threads for tens or hundreds of ms |
| Queueing | Requests wait behind others when a server is busy |
| Noisy neighbours | Another workload on the same host takes CPU or disk |
| Cold caches | A miss goes to the database or disk |
| Large inputs | A big category or a long list takes far longer |
| Background jobs | Compaction or backups compete for resources |
| Network retransmits | A lost packet adds about 200 ms or more |
| Lock contention | Requests wait for a shared lock |
| Slow dependencies | One downstream call is slow |

Finding the cause needs more than percentiles. Distributed traces show which step was slow inside a slow request. Group traces by their latency and compare the slow ones with the fast ones. The **Distributed Tracing** topic explains how.

---

## 5. Measuring Percentiles Correctly

Percentiles are easy to get wrong. Many dashboards show numbers that are mathematically invalid.

### 5.1 Never Average Percentiles

If server A has a p99 of 100 ms and server B has a p99 of 500 ms the p99 of both together is not 300 ms. It depends on how much traffic each served and on the full shape of both curves. Averaging percentiles across servers or across time gives a number that means nothing.

### 5.2 Use Histograms

Store counts in fixed latency buckets such as up to 50 ms and up to 100 ms and so on. Buckets from many servers can be added together and percentiles can be computed from the totals. Prometheus histograms work this way.

| Method | Can Merge Across Servers | Accuracy | Notes |
|---|---|---|---|
| Average | Yes | Misleading | Hides the tail |
| Precomputed percentile per server | No | Exact per server | Cannot be combined |
| Fixed bucket histogram | Yes | Depends on buckets | Choose buckets around targets |
| HDR Histogram | Yes | High | Covers a wide range compactly |
| t-digest or DDSketch | Yes | High near the tails | Small and mergeable |

Choose bucket edges around your targets. If the target is 300 ms then have edges near 250 and 300 and 400. A histogram with buckets at 100 and 1,000 cannot tell you whether you met a 300 ms goal.

### 5.3 Coordinated Omission

Gil Tene named a common mistake in load tests. A tester sends one request and waits for the reply before sending the next. When the server stalls for 2 seconds the tester also stops sending. Only one slow request is recorded when in reality many users would have been waiting. The tail looks far better than real life.

Avoid it by sending requests on a fixed schedule whatever the replies are. Tools such as wrk2 and k6 support a constant arrival rate. Also measure from the client side where possible because the server cannot see time spent in its own queue before it accepts a request.

---

## 6. Reducing Tail Latency

You cannot remove every slow event. You can make the system tolerate them.

### 6.1 Hedged Requests

Send a request to one replica. If no reply arrives within the p95 time of that backend then send the same request to another replica and use whichever replies first.

![The gateway sends a search to replica A and waits 120 ms which is the shard p95 with no reply then sends the same request to replica B which replies in 60 ms and the gateway uses the first reply and cancels the request on replica A](../images/latency-percentiles-and-tail-latency/hedge.png)

*A hedged request sidesteps one slow replica*

Because the second request is sent only for the slowest 5 percent the extra load is about 5 percent. Yet the tail shrinks greatly. Hedging is safe only for reads or for operations that are idempotent. The **Request Hedging** topic goes into the details.

### 6.2 Other Techniques

| Technique | How It Helps |
|---|---|
| Timeouts and deadlines | Stop waiting for work nobody will use |
| Load balancing by least work | Avoid sending requests to busy servers |
| Smaller and even partitions | No single huge shard slows every query |
| Tuned garbage collection | Shorter pauses or a low pause collector |
| Caching hot results | Fewer trips to slow storage |
| Separate pools for heavy work | Reports cannot slow down user requests |
| Partial results | Return what is ready if a minor shard is late |
| Keeping utilization moderate | Queues stay short as the Golden Signals topic shows |

Partial results deserve a note. A search over 50 shards can return the top results from 49 shards if one is late. Users rarely notice a missing result. They always notice a spinner. The **Graceful Degradation** topic explains this style.

---

## 7. Setting Targets and Alerts

Good latency targets are percentiles measured over a window.

- **Pick the right percentile:** p95 or p99 for user facing pages and p99.9 for backends called many times.
- **Measure where users are:** at the edge or in the client if possible.
- **Exclude failures:** track error rate separately as the golden signals topic explains.
- **Use a window:** alert when p99 stays above target for 5 or 10 minutes.
- **Express it as a budget:** 99 percent of requests faster than 300 ms each month.

A budget form works well. Count the requests slower than the target. If that count stays under 1 percent the target is met and the team has room to ship changes. The topic on service level objectives covers budgets in depth.

---

## 8. A Worked Example

Here is the Kolkata search system in numbers.

> 💡 **Dry Run**
> 
> - **Traffic:** about 3,000 searches a second at the evening peak.
> - **Before:** average 180 ms and p50 90 ms and p99 1,800 ms.
> - **Slow searches:** 1 percent of 3,000 is 30 searches each second slower than 1.8 seconds.
> - **Per session:** 20 searches with a 1 percent slow chance gives 1 minus 0.99 to the power 20 which is about 18 percent of sessions.
> - **Fan out:** each search hits 12 shards so a slow shard reaches about 11 percent of searches.
> - **Cause one:** a 1.5 second GC pause on one node every few minutes. Moving to a low pause collector cut pauses to under 50 ms.
> - **Cause two:** 3 huge categories held 40 percent of products on one shard. Splitting them evened the shards.
> - **Hedging:** a second request after 120 ms adds about 5 percent load.
> - **After:** p50 stays at 90 ms while p99 falls to 350 ms. Sessions with a slow search fall from 18 percent to under 2 percent.

| Measure | Before | After |
|---|---|---|
| Average | 180 ms | About 110 ms |
| p50 | 90 ms | 90 ms |
| p99 | 1,800 ms | 350 ms |
| Sessions with a slow search | About 18 percent | Under 2 percent |
| Extra load from hedging | None | About 5 percent |

---

## 9. Real World Examples

Large companies treat the tail as a first class problem.

| Company or Source | Practice |
|---|---|
| Google | The Tail at Scale paper introduced hedged and tied requests |
| Amazon | Has long set service targets at p99.9 rather than averages |
| Gil Tene and Azul | Described coordinated omission and built HdrHistogram |
| Datadog | Published DDSketch for accurate and mergeable percentiles |
| Cassandra | Uses speculative retry to send a second read when one is slow |

---

## 10. Common Mistakes

These mistakes give a false sense of speed.

- **Reporting only the average:** it describes almost nobody.
- **Averaging percentiles:** the result is meaningless.
- **Buckets far from the target:** you cannot tell whether a goal was met.
- **Closed loop load tests:** coordinated omission hides the tail.
- **Ignoring fan out:** backend p99 becomes the user's median.
- **Mixing errors into latency:** fast failures improve the numbers.
- **Hedging writes:** a repeated payment can charge twice.
- **Alerting on max:** one odd request wakes someone up.

---

## 11. Questions Interviewers Ask

Latency questions appear in nearly every design discussion.

- **Why not use average latency?** It hides slow requests and describes no real user.
- **What does p99 mean?** 99 percent of requests are faster than that value.
- **Why does tail latency matter more at scale?** Fan out means a user waits for the slowest of many calls.
- **Can you average p99 across servers?** No. Merge histograms and compute again.
- **What is coordinated omission?** A load test that stops sending while the server stalls and so hides slow periods.
- **What is a hedged request?** A second copy sent after a short delay with the first reply used.
- **What causes tail latency?** GC pauses and queueing and noisy neighbours and cold caches and large inputs.
- **How would you set a latency target?** A percentile at the edge over a window expressed as a budget.

> **Golden Rule**
> 
> Measure the tail because that is what users remember. Merge histograms and never averages and design for the slow call instead of hoping it never happens.

---

## 12. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Average | Hides the slow requests |
| p50 | Median and the typical experience |
| p99 | One in a hundred is slower |
| Fan out | Backend tail becomes user median |
| Formula | Chance all fast is 0.99 to the power n |
| Causes | GC and queues and neighbours and big inputs |
| Measuring | Histograms that can be merged |
| Never | Average percentiles together |
| Load tests | Watch for coordinated omission |
| Hedging | Second request after p95 for reads |
| Partial results | Better than a spinner |
| Targets | Percentile at the edge as a budget |
