# Golden Signals (Latency, Traffic, Errors, Saturation)

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-golden-signals-latency-traffic-errors-saturation

Kian was the only SRE at a food delivery startup in Hyderabad with about 3 lakh daily orders. The team was proud of its Grafana setup: 140 panels across nine dashboards, covering CPU, memory, JVM heap, Kafka lag and much more. Then came a Friday dinner rush. Between 8:05 PM and 8:40 PM, customers tapped Pay and watched a spinner for six seconds. Many gave up. Finance later estimated about ₹4.2 lakh of lost orders.

The painful part was that every dashboard looked calm. CPU on the checkout pods sat at 35%. Memory was fine. No pod restarted. The real problem was a database connection pool of 20 connections that was fully used, with hundreds of requests queuing behind it. None of the 140 panels showed queueing, and no alert fired. A delivery partner support lead noticed it on Twitter before any engineer did.

In the post mortem, Kian's manager asked a simple question: "If you could keep only four graphs per service, which four would you keep?" Google's SRE book answers that question with the four golden signals. This lesson is about those four graphs and how Kian rebuilt monitoring around them.

![Map of this topic. A black header node reads The Four Golden Signals and points to six parts in two rows. The first row: Latency, how long requests take. Traffic, how much demand arrives. Errors, how many requests fail. The second row: Saturation, how full the service is. Alerts that matter, Kian's checkout rush fixed. Interview questions, RED, USE and percentiles.](../images/monitoring-logging-golden-signals-latency-traffic-errors-saturation/1796023595760-819724915.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Golden Signals Are

> 💡 **In one line**
> 
> The four golden signals are latency, traffic, errors and saturation: four measurements that, taken together, tell you whether a user facing service is healthy from the point of view of the people using it.

The idea comes from the chapter "Monitoring Distributed Systems" in Google's *Site Reliability Engineering* book. The advice there is direct: if you can only measure four metrics of your user facing system, focus on these four. They are not the only metrics worth collecting. They are the ones that should sit at the top of every service dashboard and drive most paging alerts.

- **Latency:** the time it takes to serve a request.
- **Traffic:** how much demand is placed on the system, such as requests per second.
- **Errors:** the rate of requests that fail, whether by an error code, wrong content or breaking a policy such as a time limit.
- **Saturation:** how full the service is, measured on the resource that runs out first.

Notice what is missing from the list: CPU, memory and disk on their own. Those are causes. The golden signals describe symptoms, the things a user actually feels. Kian's dashboards were full of causes and had almost no symptoms.

---

## 2. Latency: How Long Requests Take

Latency is the signal users feel first. The trap is the average. If 98 out of 100 requests finish in 200 ms and 2 take 6 seconds, the average is about 316 ms, which looks fine on a graph. Those 2 slow users are still waiting six seconds, and in a busy app 2% is thousands of people per hour.

That is why teams track **percentiles**. The p50 (median) shows the normal experience. The p95 and p99 show the slow tail. In Prometheus you store latency as a histogram and calculate percentiles at query time.

```plaintext
histogram_quantile(
  0.99,
  sum by (le) (rate(http_request_duration_seconds_bucket{job="checkout"}[5m]))
)
```

*Rate each latency bucket over 5 minutes, add the buckets across all pods while keeping the le label, then estimate the 99th percentile in seconds.*

Kian ran the query through the Prometheus HTTP API for the incident window. The command below assumes Prometheus on its default port 9090.

```bash
curl -s -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket{job="checkout"}[5m])))' \
  --data-urlencode 'time=2026-11-27T14:50:00Z' | jq '.data.result'
```

```plaintext
[
  {
    "metric": {},
    "value": [
      1795791000,
      "6.21"
    ]
  }
]
```

The value 6.21 means the slowest 1% of checkout requests took more than 6.21 seconds at 8:20 PM IST. The time in the query is in UTC, which is a common source of confusion in Indian teams. Two more rules for latency:

- **Split success from failure:** a fast 500 error can pull the latency graph down and hide trouble. Track latency for successful requests separately, or by status code.
- **Measure close to the user:** latency at the load balancer or ingress includes queueing time that the app's own timer never sees.

---

## 3. Traffic: How Much Demand Arrives

Traffic tells you how busy the system is. For a web service it is usually HTTP requests per second. For other systems it changes shape: messages per second for a Kafka consumer, transactions per second for a payment gateway, concurrent sessions for a video call service.

```plaintext
sum by (route) (rate(http_requests_total{job="checkout"}[5m]))
```

*Requests per second for each route, averaged over the last 5 minutes. http_requests_total is a counter, so you always wrap it in rate().*

```plaintext
{route="/api/v1/checkout"}   412.6
{route="/api/v1/cart"}       1187.3
{route="/api/v1/coupons"}    96.4
```

This is how the result appears in the Table tab of the Prometheus web UI; your routes and numbers will differ. Traffic gives the other three signals their context. A p99 of 900 ms at 50 requests per second is a very different problem from 900 ms at 5,000. A sudden drop in traffic is also a signal that something upstream is broken.

---

## 4. Errors: How Many Requests Fail

The error signal is best expressed as a **ratio**, not a raw count. Fifty errors per minute is a disaster for a small internal tool and noise for a service handling 400 requests per second.

```plaintext
sum(rate(http_requests_total{job="checkout", code=~"5.."}[5m]))
/
sum(rate(http_requests_total{job="checkout"}[5m]))
```

*Returns a fraction. A result of 0.031 means 3.1% of checkout requests failed with a 5xx status.*

The SRE book describes three kinds of errors, and good monitoring covers all three:

| Kind of error | Example | How you catch it |
|---|---|---|
| Explicit | HTTP 500, 502, 503, 504 responses | Count status codes at the app or load balancer |
| Implicit | HTTP 200 but an empty cart or wrong price | Business checks, synthetic tests, response validation |
| By policy | Any request slower than 1 second counts as failed | Latency histogram buckets compared to your target |

During Kian's incident the explicit error rate stayed under 1% because the checkout service waited patiently on the pool instead of failing. By policy, though, more than 20% of requests broke the team's one second target. Only a policy based error count would have shown how bad it was.

---

## 5. Saturation: How Full the Service Is

Saturation measures how close the service is to its limit, on whichever resource runs out first. That resource is often not CPU. It can be a thread pool, a database connection pool, a queue, memory, disk or a rate limit at a third party API. Saturation is also the signal that warns you *before* users feel it, which makes it the most useful for planning and the easiest to get wrong.

#### Saturation queries that work in practice

```plaintext
max(hikaricp_connections_pending{application="checkout"})

sum by (pod) (rate(container_cpu_cfs_throttled_periods_total{namespace="checkout"}[5m]))
/
sum by (pod) (rate(container_cpu_cfs_periods_total{namespace="checkout"}[5m]))

predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[6h], 4 * 3600) < 0
```

*Threads waiting for a database connection (a Spring Boot metric exposed through Micrometer), the share of CPU periods in which a container was throttled, and a check that fires if the root disk will run out within 4 hours at the current trend.*

The first query was the missing graph in Kian's incident. Here is what it returned during the rush, read from the Prometheus web UI:

```plaintext
{}   347
```

A pool of 20 connections with 347 threads waiting is fully saturated, even while CPU shows 35%. A useful rule: CPU shows whether a machine is busy, saturation shows whether the service is *stuck*.

> **Note**
> 
> Latency often climbs before saturation reaches 100%. Queues start forming at around 70 to 80% utilisation of a busy resource, so alert on saturation trends early instead of waiting for a full queue.

---

## 6. How the Four Signals Fit Together

Each signal is measured at a different point on the path of a request. Traffic is easiest to count at the edge. Latency and errors are recorded where the request is served. Saturation lives at the bottleneck, which in Kian's case was the pool in front of the database.

![Request path for the checkout service in two rows. Top row from left to right: users place orders, the load balancer counts traffic, and the checkout service, highlighted in yellow, records latency and errors. Second row: the connection pool, highlighted in yellow, shows saturation as threads waiting, and leads to the database, shown in black, which answers queries.](../images/monitoring-logging-golden-signals-latency-traffic-errors-saturation/1796023596527-963640153.png)

*Each golden signal has a natural place where it is measured on the request path.*

The golden signals overlap with two other well known methods.

| Method | Signals | Best for | Origin |
|---|---|---|---|
| Four golden signals | Latency, traffic, errors, saturation | User facing services | Google SRE book |
| RED | Rate, errors, duration | Request driven microservices | Tom Wilkie |
| USE | Utilisation, saturation, errors | Resources such as CPU, disks, pools | Brendan Gregg |

RED is the golden signals without saturation, which makes it quick to apply to every microservice. USE looks at each resource instead of each service. In practice teams use RED or golden signals for every service dashboard and USE when they dig into a specific machine or pool.

---

## 7. Alerting on the Signals and Kian's Fix

Golden signals are most valuable when they drive alerts. Page a human for symptoms users feel (latency, errors and sharp traffic drops), and use saturation for earlier, softer warnings. Kian wrote these Prometheus alerting rules for the checkout service:

```yaml
groups:
  - name: checkout-golden-signals
    rules:
      - alert: CheckoutHighLatencyP99
        expr: |
          histogram_quantile(0.99,
            sum by (le) (rate(http_request_duration_seconds_bucket{job="checkout"}[5m]))
          ) > 1
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "Checkout p99 latency is {{ $value | humanizeDuration }}"
      - alert: CheckoutHighErrorRatio
        expr: |
          sum(rate(http_requests_total{job="checkout", code=~"5.."}[5m]))
          /
          sum(rate(http_requests_total{job="checkout"}[5m])) > 0.02
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "Checkout error ratio is {{ $value | humanizePercentage }}"
      - alert: CheckoutPoolSaturated
        expr: max(hikaricp_connections_pending{application="checkout"}) > 10
        for: 2m
        labels:
          severity: warning
        annotations:
          summary: "{{ $value }} checkout threads are waiting for a DB connection"
```

*A rules file loaded by Prometheus through rule_files. The for clause means the condition must hold for that long before the alert fires, which avoids paging on a single spike.*

When an alert fires, the four signals also give a fast triage order. Kian printed this flow and pinned it in the on call channel:

![Triage flow from top to bottom. A black node reads page fires, p99 latency over 1 second. A yellow decision asks whether traffic is higher than usual. If yes, check saturation: CPU, pools and queues. If no, a second yellow decision asks whether errors are rising too. If yes, check dependencies: recent deploy, database and external APIs. If no, check slow paths using traces of slow endpoints. All three paths lead to a black node: fix and confirm all four signals are back to normal.](../images/monitoring-logging-golden-signals-latency-traffic-errors-saturation/1796023597325-315114196.png)

*Use the other signals to narrow down why one signal broke.*

Here is how the next big rush, a cricket final night three weeks later, actually went:

1. **8:02 PM:** traffic on checkout climbs to 1.8 times a normal Friday. Nothing fires, because traffic alone is not a problem.
2. **8:06 PM:** `CheckoutPoolSaturated` fires as a warning with 14 threads waiting. p99 is still 640 ms, so users feel nothing yet.
3. **8:08 PM:** Kian checks the golden signals dashboard: traffic up, errors flat, saturation rising. The flow points straight at the pool.
4. **8:11 PM:** Kian scales checkout from 6 to 9 pods, which adds connections, after checking the database has room for 60 more.
5. **8:15 PM:** pending threads drop to 0 and p99 settles at 410 ms. No page fires and no orders are lost.
6. **Next morning:** the team adds a horizontal pod autoscaler and raises the pool size after load testing.

> 💡 **What changed**
> 
> Kian deleted nothing. The 140 panels still exist for deep dives. What changed was a top row of four graphs per service and alerts tied to them, so the first warning arrived six minutes before users would have noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: high CPU is a cause; users only feel latency, errors and failed requests.
- Reality: percentiles like p95 and p99 show the slow users that an average hides.
- Reality: saturation is about the scarcest resource, which is often a pool or queue.
- Reality: four signals are the starting point; you add business metrics like orders per minute on top.

**❌ Cons**

- Myth: if CPU and memory look fine, the service is fine.
- Myth: average latency is good enough for a dashboard.
- Myth: saturation just means CPU usage.
- Myth: once you have the golden signals you need no other metrics.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Graphing average latency | Slow tail requests vanish into a healthy looking mean | Plot p50, p95 and p99 from a histogram |
| Counting errors instead of a ratio | Alerts fire on busy days and stay quiet on quiet days | Divide failed requests by total requests |
| Mixing fast errors into latency | A flood of quick 500s makes latency look better | Track latency for successful requests separately |
| Treating CPU as saturation | Pool and queue exhaustion goes unnoticed | Find the resource that runs out first and measure it |
| Paging on every signal | Engineers get woken for traffic spikes that hurt nobody | Page on user symptoms, warn on saturation |

---

## 10. Interview Questions on This Topic

Golden signals come up in SRE, DevOps and backend interviews, often as "how would you monitor this service?"

| Question | What a strong answer includes |
|---|---|
| What are the four golden signals? | Latency, traffic, errors, saturation, from the Google SRE book, symptoms over causes |
| Why use p99 and not average latency? | Averages hide the slow tail; percentiles show what real slow users feel |
| How do you calculate error rate in Prometheus? | rate of 5xx counter divided by rate of total counter, as a ratio |
| Give an example of saturation that is not CPU | DB connection pool waiters, queue depth, thread pool, disk filling |
| Golden signals vs RED vs USE? | RED for services without saturation, USE for resources, golden signals combine both views |

#### A weak answer and a strong one

> I would monitor CPU, memory and disk on all the servers and set alerts at 80%.

> I would start with the four golden signals per service: p99 latency from a histogram, requests per second, the 5xx error ratio, and saturation on the scarcest resource, which for our checkout service was the DB connection pool. I page on latency and error ratio held for five minutes, and warn on saturation. In one incident, CPU sat at 35% while 347 threads waited for 20 connections, and only the pool metric showed it.

The second answer names the signals, explains how each is measured, separates paging from warnings and backs it up with a real case. Interviewers usually follow up on percentiles or saturation, and this answer is ready for both.

---

## 11. Try This Today

You can see all four signals on your laptop in about 30 minutes, for free.

- **Run Prometheus:** with Docker: `docker run -d -p 9090:9090 prom/prometheus`. It scrapes itself out of the box.
- **Traffic:** query `sum(rate(prometheus_http_requests_total[1m]))` and refresh the UI a few times to watch it move.
- **Latency:** query `histogram_quantile(0.99, sum by (le) (rate(prometheus_http_request_duration_seconds_bucket[5m])))`.
- **Errors:** send a broken query a few times with `curl 'http://localhost:9090/api/v1/query?query=rate('`, which returns HTTP 400, then filter the requests counter by its `code` label.
- **Saturation:** query `process_open_fds / process_max_fds`, a real limit every process can hit.
- **Write it down:** for one service you know at work, name the one resource most likely to saturate first.

---

## 12. Key Takeaways

- The four golden signals are latency, traffic, errors and saturation, and they describe what users feel.
- Measure latency as percentiles from a histogram and keep successful and failed requests apart.
- Express errors as a ratio and remember implicit and policy errors, not just 5xx codes.
- Saturation is about the resource that runs out first, which is often a pool or queue, not CPU.
- Page on user symptoms, warn early on saturation, and use the signals together to triage.
- Next up is **Prometheus Architecture**, which shows how Prometheus scrapes, stores and alerts on metrics like these.
