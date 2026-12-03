# Throughput

*SRE › Performance & Scalability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-throughput

Nakul was an SRE at a discount stock broking startup in Bengaluru with about 18 lakh active traders. Most of the day the order API was calm, around 300 requests per second. Then the market opened at 9:15 AM, and within 30 seconds traffic jumped to roughly 2,600 requests per second as everyone placed the orders they had planned the night before.

One Monday, after a big overnight move in global markets, the order API fell over at 9:15 and stayed broken for 9 minutes. About 14,000 orders were rejected with timeouts. The team did the obvious thing and scaled the API from 8 pods to 12. Nothing changed. The graph of successful orders sat at almost exactly 1,200 per second, flat as a ruler, while users kept refreshing and the support inbox filled up.

Adding servers had not added a single extra order per second. That flat line was the most important clue of the morning, and understanding it meant understanding **throughput** properly.

![Map of this topic. At the top is Throughput, pointing to six parts. What it measures, work finished per second. Little's Law, the math behind ceilings. The throughput curve, linear, knee, flat and falling. Measuring it with Prometheus, logs and wrk. Nakul's market open, stuck at 1,212 per second. And interview questions, what they really ask.](../images/sre-throughput/1796025316453-936900425.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Throughput Actually Is

> 💡 **In one line**
> 
> Throughput is the amount of work a system actually finishes per unit of time, such as requests per second, transactions per second or megabytes per second, measured at a point where you can count completions.

The key word is *finishes*. Requests that arrive are demand, or traffic. Requests that complete are throughput. When the system is healthy the two numbers match. When the system hits a limit, demand keeps rising and throughput stops, and the gap between them becomes a queue, then timeouts.

Throughput is always tied to a unit of work that makes sense for the component:

- **Web and API services:** requests per second (RPS).
- **Databases:** queries or transactions per second (QPS, TPS).
- **Queues and streams:** messages or events consumed per second.
- **Disks and networks:** megabytes or gigabits per second, plus operations per second (IOPS) for disks.
- **Batch jobs:** records or files processed per minute or per hour.

SREs also care about **goodput**: only the successful completions. A service that returns 3,000 responses per second, where 1,800 are 503 errors, has a goodput of 1,200. Users only feel goodput.

---

## 2. Throughput, Latency and Bandwidth

These three words get mixed up in meetings all the time. Think of a toll plaza on the Mumbai Pune Expressway. Latency is how long one car takes to cross the booth. Throughput is how many cars cross per minute. Bandwidth is how many booths exist, the most the plaza could ever handle.

|  | Throughput | Latency | Bandwidth or capacity |
|---|---|---|---|
| Question it answers | How much work finishes per second? | How long does one unit of work take? | What is the most the system could ever do? |
| Typical unit | RPS, TPS, MB/s | Milliseconds, as p50, p95, p99 | Gbps link speed, max IOPS, pool size |
| Golden signal link | Traffic, counted as completions | Latency | Saturation is how close you are to it |
| Good direction | Higher, up to demand | Lower | Enough headroom above peak |
| Example | 1,212 orders per second | 165 ms average | 40 database connections |

Throughput and latency are linked but not opposites. Below saturation you can raise throughput with almost no change in latency. Near saturation every extra request waits in a queue, so latency climbs fast while throughput barely moves.

---

## 3. Little's Law: The Math Behind Every Ceiling

In 1961 John Little proved a simple rule that holds for any stable system with a queue, whether it is a bank counter or a connection pool:

> Items in the system (L) = arrival rate (λ) × time each item spends inside (W)

Flip it around and you get the most useful formula in throughput work: **maximum throughput = concurrency limit ÷ time per request**. If a resource can only hold 40 requests at once and each holds it for 33 ms, the resource can never finish more than 40 ÷ 0.033 = 1,212 requests per second. No number of extra pods in front of it changes that.

![Request path at market open from top to bottom. Traders at 9:15 AM send 2,600 requests per second. nginx and 12 API pods have plenty of spare threads. They all share a PgBouncer pool with 40 server connections, highlighted in yellow. Each request runs a PostgreSQL query that takes 33 ms. The result is a hard ceiling of 40 divided by 0.033, which is 1,212 requests per second.](../images/sre-throughput/1796025317469-413505676.png)

*Throughput is set by the narrowest stage. Here it was the shared database pool, not the API pods.*

Nakul ran the numbers in a tiny Python script during the incident review:

```python
pool_size = 40
db_time_s = 0.033
target_rps = 2600

print(f"Ceiling today: {pool_size / db_time_s:.0f} requests per second")
print(f"Connections needed at 33 ms: {target_rps * db_time_s:.0f}")
print(f"Connections needed at 9 ms: {target_rps * 0.009:.0f}")
```

*littles_law.py: ceiling and required concurrency from Little's Law.*

```plaintext
Ceiling today: 1212 requests per second
Connections needed at 33 ms: 86
Connections needed at 9 ms: 23
```

The 1,212 matched the flat line on the dashboard almost exactly. The script also showed the two ways out: give the pool about 86 connections, or make each query faster so 40 connections are plenty.

> 💡 **Why more pods did nothing**
> 
> The 12 pods shared one PgBouncer pool. Scaling the pods only added more requests waiting in the PgBouncer queue. Throughput is decided by the slowest shared stage, and adding capacity anywhere else just moves the waiting around.

---

## 4. The Throughput Curve

If you slowly raise load on any service and plot completions per second, you almost always see the same four stages.

![Four stages of the throughput curve in two rows. First row: low load, where throughput rises with load, then the knee, where one resource nears full, highlighted in yellow. Second row: saturation, where throughput stays flat and the queue grows, highlighted in yellow, then overload, where timeouts and retries make goodput fall, shown in black.](../images/sre-throughput/1796025318487-612333071.png)

*Below the knee you are buying throughput cheaply. Past it you only buy latency.*

- **Low load:** every request finds a free worker, so throughput equals demand and latency is steady.
- **The knee:** one resource, often a pool, a CPU or a disk, passes about 70 to 80% busy and queueing begins.
- **Saturation:** the resource is fully busy. Throughput stays flat at its ceiling and latency grows with the queue.
- **Overload:** clients time out and retry, so the server spends effort on requests nobody waits for. Goodput can actually fall below the old ceiling.

The overload stage is why the 9:15 incident was worse than a simple cap. The mobile app retried every timed out order after 2 seconds, which added load on top of a system that was already full.

---

## 5. Measuring Throughput in Production

#### Prometheus recording rules

If your service exposes a counter such as `http_requests_total` with a `status` label, throughput is the per second rate of that counter. Record both total throughput and goodput so dashboards and alerts read cheap, precomputed series.

```yaml
groups:
  - name: throughput
    interval: 30s
    rules:
      - record: service:http_requests:rate1m
        expr: sum by (service) (rate(http_requests_total[1m]))
      - record: service:http_goodput:rate1m
        expr: sum by (service) (rate(http_requests_total{status!~"5.."}[1m]))
      - alert: OrdersThroughputFlatAtPeak
        expr: |
          service:http_requests:rate1m{service="orders"}
            - service:http_goodput:rate1m{service="orders"} > 100
        for: 2m
        labels:
          severity: page
        annotations:
          summary: "Orders API is failing more than 100 requests per second"
```

*throughput-rules.yml: total throughput, goodput and an alert on the gap between them.*

Querying the two recorded series during the 9:15 window in the Prometheus UI showed the gap clearly; your values will differ.

```plaintext
service:http_requests:rate1m{service="orders"}    2431.6
service:http_goodput:rate1m{service="orders"}     1209.8
```

Use a short window like `[1m]` for spiky events such as market open. A `[5m]` rate averages a 9 minute spike with quiet minutes and hides how flat the top really was.

#### Straight from the access log

When metrics are missing, the nginx access log is enough. In the default combined format, field 4 is the timestamp and field 9 is the status code, so this counts successful responses per second:

```bash
awk '$9 == 200 {print $4}' /var/log/nginx/access.log | cut -d: -f2-4 | sort | uniq -c | sort -rn | head -5
```

*Count 200 responses per second and show the five busiest seconds.*

```plaintext
   1214 09:15:04
   1213 09:15:07
   1212 09:15:02
   1211 09:15:05
   1211 09:15:03
```

> **Note**
> 
> A top that is perfectly flat at the same number second after second is the fingerprint of a hard ceiling. Real demand is never that tidy, so a flat top means something inside is capping you.

---

## 6. Finding Your Ceiling Before Users Do

The safest time to learn your maximum throughput is on a staging copy at 4 PM, not in production at 9:15 AM. `wrk` is a small HTTP benchmarking tool that keeps a fixed number of connections busy and reports what the server could finish.

```bash
wrk -t4 -c200 -d60s --latency http://10.20.4.17:8080/api/v1/orders/quote
```

*4 threads, 200 open connections, 60 seconds, with a latency breakdown.*

Against the staging copy of the order API before the fix, the output looked like this:

```plaintext
Running 1m test @ http://10.20.4.17:8080/api/v1/orders/quote
  4 threads and 200 connections
  Thread Stats   Avg      Stdev     Max   +/- Stdev
    Latency   164.80ms   38.12ms 798.33ms   81.20%
    Req/Sec   304.55     48.71   470.00     70.88%
  Latency Distribution
     50%  158.41ms
     75%  179.96ms
     90%  208.37ms
     99%  341.02ms
  72794 requests in 1.00m, 40.11MB read
Requests/sec:   1211.92
Transfer/sec:    683.86KB
```

Read it with Little's Law in mind. 200 connections ÷ 0.1648 seconds average latency gives about 1,213 per second, which matches the `Requests/sec` line. The 33 ms of real database work became 165 ms because each request spent most of its time waiting for one of the 40 pooled connections.

Run the test several times with rising connection counts, for example 50, 100, 200 and 400. Where `Requests/sec` stops growing and latency starts jumping, you have found the knee. The full method gets its own topic later in this module.

---

## 7. Raising Throughput, and Nakul's Fix

| Lever | How it raises throughput | When it helps |
|---|---|---|
| Make the slow stage faster | Less time per request means more completions per slot | Slow queries, heavy serialisation, chatty calls |
| Add concurrency at the bottleneck | More slots at the narrowest stage | Pools and thread limits sized too small |
| Scale horizontally | More copies of a stage that is the limit | Stateless app tiers that are truly busy |
| Cache repeated work | Skips the slow stage for repeat requests | Read heavy endpoints with stable data |
| Batch small operations | One round trip carries many items | Inserts, queue publishes, log shipping |
| Queue and process async | Accept fast now, finish work at a steady rate | Work users do not need answered instantly |

Nakul used the first two levers, in the right order:

1. **Confirm the ceiling:** the access log showed a flat 1,212 per second, and `SHOW POOLS;` on the PgBouncer admin console showed 40 active server connections and over 900 clients waiting.
2. **Find the slow query:** `pg_stat_statements` showed the margin check query took 31 ms on average because it scanned the whole positions table.
3. **Fix the work, not the symptom:** a composite index on account and instrument brought the query to about 7 ms and each request to about 9 ms of connection time.
4. **Size the pool with Little's Law:** at 9 ms, 2,600 per second needs only about 23 connections, so the pool of 40 now had real headroom.
5. **Stop retry storms:** the app team changed fixed 2 second retries to exponential backoff with jitter and a limit of two retries.
6. **Prove it:** the same wrk test on staging now reported about 4,300 requests per second at 46 ms average latency.

The next Monday the market opened after another large overnight move. Order throughput climbed smoothly to 2,740 per second, p99 latency stayed under 120 ms, and the flat line never came back. The 12 pods were scaled back to 8, saving about ₹38,000 a month.

---

## 8. Common Myths

**✅ Pros**

- Reality: more servers only help when the servers are the bottleneck; shared stages set the real ceiling.
- Reality: throughput and latency are linked through Little's Law, and latency explodes near the ceiling.
- Reality: completions per second is throughput; arrivals per second is just demand.
- Reality: retries during overload can push goodput below the normal ceiling.

**❌ Cons**

- Myth: if throughput is low, add more pods and it will rise.
- Myth: throughput and latency are separate topics owned by separate teams.
- Myth: the request rate at the load balancer is the service's throughput.
- Myth: once a system saturates, it simply stays at its maximum rate.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Counting errors as throughput | Dashboards look busy while users fail | Track goodput beside total throughput |
| Using a 5 minute rate for short spikes | A 9 minute ceiling looks like a small bump | Use a 1 minute rate for spiky traffic |
| Scaling the app tier first | Throughput stays flat and the bill grows | Find the narrowest shared stage first |
| Raising a pool without checking the database | The database CPU saturates instead | Make each request faster, then size the pool |
| Benchmarking from a laptop over Wi Fi | You measure your network, not the server | Run the load generator close to the target |

---

## 10. Interview Questions on This Topic

Throughput questions often turn into a small math puzzle, so practise saying Little's Law out loud.

| Question | What a strong answer includes |
|---|---|
| Throughput versus latency? | Completions per second versus time per request, linked by Little's Law |
| What is goodput? | Only successful completions, the number users actually feel |
| We doubled pods and throughput did not change. Why? | A shared stage like a database pool, lock or queue is the ceiling |
| A pool has 50 slots and each request takes 25 ms. Maximum throughput? | 50 ÷ 0.025 = 2,000 per second, and latency rises well before that |
| How do you measure throughput? | rate() over a request counter, access logs, and load tests like wrk |

#### A weak answer and a strong one

> Throughput is how many requests the server can handle. To increase it, we add more servers behind the load balancer.

> Throughput is completed work per second, and I track goodput separately because errors are not real throughput. Little's Law says throughput equals concurrency divided by time per request, so I look for the narrowest shared stage. At my last job orders were stuck at 1,212 per second because a 40 connection pool spent 33 ms per query. Fixing the query raised the ceiling to over 4,000 without any new servers.

The strong answer defines the term, uses the formula, and ends with a real number from real work. Interviewers remember the 1,212.

---

## 11. Try This Today

You can see a throughput ceiling on your own laptop in about 20 minutes, for free.

- **Start a server:** `docker run -d --name web -p 8080:80 nginx:1.27`.
- **Install a load tool:** `brew install wrk` on a Mac, or `sudo apt install wrk` on Ubuntu or WSL.
- **Step the load:** run `wrk -t2 -c10 -d20s http://localhost:8080/`, then repeat with `-c50`, `-c200` and `-c800`.
- **Record and plot:** write down Requests/sec and average latency for each run, then sketch the curve and mark the knee.
- **Check the math:** for each run, divide connections by average latency in seconds and compare with Requests/sec.

---

## 12. Key Takeaways

- Throughput is completed work per second; demand is what arrives, and goodput is what succeeds.
- Little's Law gives the ceiling: concurrency limit divided by time per request.
- The narrowest shared stage sets throughput, so adding capacity elsewhere changes nothing.
- Past the knee you gain latency, not throughput, and retries can make goodput fall.
- A perfectly flat top on a completions graph means something inside is capping you.
- Next up is **Bottleneck Analysis**, which shows a step by step way to find that narrowest stage on real Linux servers and services.
