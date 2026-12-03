# PromQL Basics

*Monitoring & Logging › Prometheus*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-promql-basics

Parth was the only SRE on call at a food delivery startup in Hyderabad on the night of its biggest sale of the year. The checkout service ran as 24 pods on Kubernetes, and Prometheus scraped every one of them every 15 seconds. At 8:40 PM the support team reported that payments were failing. The head of engineering joined the call and asked one simple question: what percentage of checkouts are failing right now?

Parth opened Grafana. The only panel for the service plotted `http_requests_total` directly, a line that climbed steadily to 31 million and said nothing about the last five minutes. Parth copied queries from blog posts, got numbers that made no sense, and needed 25 minutes to answer. By then about 1,900 orders had failed, roughly ₹9 lakh of food that never left the restaurants. The data had been in Prometheus the whole time. What was missing was PromQL.

![Map of this topic. A black header node reads PromQL Basics and points to six parts. Selectors and types, covering labels, instant and range vectors. rate and increase, making counters useful. Aggregation, with sum by, topk and avg. Ratios and matching, covering error rate, on and group_left. Latency percentiles with histogram_quantile. And Parth's sale night together with interview questions.](../images/monitoring-logging-promql-basics/1796023679442-280872996.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What PromQL Is

> 💡 **In one line**
> 
> PromQL is the Prometheus Query Language, a read only functional language that selects time series by name and labels, turns raw samples into rates, sums and percentiles, and powers every Grafana panel, alert and recording rule built on Prometheus.

Prometheus stores numbers over time. Each **time series** is a metric name plus a set of labels, for example `http_requests_total{job="checkout", status="500"}`, and every scrape adds a **sample**: a timestamp and a value. PromQL is how you ask questions of those samples.

The same expression works in three places: the Query page of the Prometheus web UI on port 9090, a Grafana panel, and an alerting or recording rule. Learn it once and you use it everywhere. Compatible systems such as Thanos, Grafana Mimir and VictoriaMetrics accept PromQL too, with small differences you check in their docs.

---

## 2. Data Types and Selectors

Every PromQL expression returns one of four types. Most confusing errors come from passing the wrong type to a function.

| Type | What it holds | Example | Can you graph it? |
|---|---|---|---|
| Instant vector | One latest sample per series | `up` | Yes |
| Range vector | Many samples per series over a window | `up[5m]` | No, pass it to a function first |
| Scalar | A single number without labels | `time()` or `0.02` | Yes |
| String | A text value, rarely used | `"hello"` | No |

#### Label matchers

Curly braces filter series by label. There are four matchers, and regex matchers are always anchored, so `status=~"5.."` matches `500` but not `1500`.

```plaintext
http_requests_total{job="checkout"}
http_requests_total{job="checkout", status!="200"}
http_requests_total{job="checkout", status=~"5.."}
http_requests_total{job="checkout", path!~"/health|/metrics"}
```

*Equal, not equal, regex match and regex not match. Combine as many as you need.*

On the Query page, the first selector returns one line per pod, path, method and status. On this cluster there were 384 series; your output will differ.

```plaintext
http_requests_total{instance="10.2.4.17:8080", job="checkout", method="POST", path="/api/orders", status="200"}  31842211
http_requests_total{instance="10.2.4.17:8080", job="checkout", method="POST", path="/api/orders", status="502"}  4127
http_requests_total{instance="10.2.5.33:8080", job="checkout", method="POST", path="/api/orders", status="200"}  30977540
```

#### Range selectors, offset and @

Add a duration in square brackets to get a range vector: `[30s]`, `[5m]`, `[1h]`, `[1d]`. The `offset` modifier shifts the window back in time, and `@` pins it to a Unix timestamp, which is handy when you investigate an incident later.

```plaintext
http_requests_total{job="checkout"}[5m]
http_requests_total{job="checkout"}[5m] offset 1d
http_requests_total{job="checkout"}[5m] @ 1764513000
```

---

## 3. Counters, rate() and increase()

A counter only goes up, and resets to zero when the process restarts. Its raw value tells you how many requests happened since the pod started, which is almost never the question. You want *how fast* it is going up, and that is what `rate()` does.

![How one query is evaluated, from top to bottom. A selector picks http_requests_total for job checkout. A range vector holds the last 5 minutes of samples. rate, in yellow, turns that into a per second increase. sum by status, also yellow, adds the series into one per status code. The result, in black, feeds a Grafana panel or an alert.](../images/monitoring-logging-promql-basics/1796023680341-349699749.png)

*PromQL works from the inside out: select, take a window, calculate, then aggregate.*

| Function | What it returns | Use it for |
|---|---|---|
| `rate(x[5m])` | Average per second increase over the window | Dashboards and alerts, the default choice |
| `irate(x[5m])` | Per second rate from the last two samples only | Very spiky, fast moving graphs |
| `increase(x[1h])` | Total increase over the window | Human friendly counts like orders per hour |
| `deriv(g[15m])` | Slope of a gauge | Is the queue or disk growing? |

```plaintext
rate(http_requests_total{job="checkout", status="200"}[5m])
increase(http_requests_total{job="checkout", status="200"}[1h])
```

All of these handle counter resets for you, so a pod restart does not create a fake drop. `increase()` extrapolates to the window edges, so it can return values like `1287.6` even though requests are whole numbers. That is expected.

> **Note**
> 
> Make the range at least four times the scrape interval. With a 15 second scrape, `[1m]` is the minimum and `[5m]` is the usual choice. A range shorter than two scrapes gives no result at all.

---

## 4. Aggregation with by and without

Per pod lines are noise during an incident. Aggregation operators collapse many series into fewer. `by` keeps only the labels you list; `without` drops the labels you list and keeps the rest.

```plaintext
sum by (status) (rate(http_requests_total{job="checkout"}[5m]))
sum without (instance, pod) (rate(http_requests_total{job="checkout"}[5m]))
topk(3, sum by (path) (rate(http_requests_total{job="checkout"}[5m])))
count by (job) (up == 0)
```

*Requests per second per status, the same without pod labels, the three busiest paths, and how many targets are down per job.*

The first query on the sale night looked like this on the Query page:

```plaintext
{status="200"}  1184.3
{status="502"}  37.9
{status="504"}  1.2
```

Other useful operators are `avg`, `min`, `max`, `count`, `bottomk` and `quantile`. The rule that saves the most pain: **rate first, then sum**. Summing raw counters across pods and then taking the rate breaks when any single pod restarts.

---

## 5. Ratios and Vector Matching

Arithmetic between two instant vectors matches series that have exactly the same labels. After `sum()` with no `by`, both sides have no labels at all, so they match one to one. This is the error ratio query Parth needed.

![How the error ratio is built, top to bottom. Two white nodes in one row: errors per second, the sum of rate for 5xx, and all requests per second, the sum of rate for all. Both arrows go into a yellow Divide node where labels match one to one. That gives the yellow error ratio, where 0.031 means 3.1 percent. Finally a black node compares it with 0.02, so the panel turns red and the alert fires.](../images/monitoring-logging-promql-basics/1796023681099-437473826.png)

*Two sums, one division, one comparison. Most SLO style alerts are this shape.*

```plaintext
sum(rate(http_requests_total{job="checkout", status=~"5.."}[5m]))
/
sum(rate(http_requests_total{job="checkout"}[5m]))
```

```plaintext
{}  0.0312
```

When the two sides have different labels, tell PromQL how to match. `on(labels)` matches only on the listed labels, `ignoring(labels)` skips some, and `group_left` allows many series on the left to match one on the right.

```plaintext
sum by (path) (rate(http_requests_total{status=~"5.."}[5m]))
/ on (path)
sum by (path) (rate(http_requests_total[5m]))

rate(http_requests_total[5m])
* on (instance) group_left (zone)
node_zone_info
```

*Error ratio per path, then copying a zone label from an info metric onto every request series.*

Comparison operators filter by default: `error_ratio > 0.02` returns only the series above 2 percent and drops the rest. Add `bool`, as in `> bool 0.02`, to get 1 or 0 for every series instead.

---

## 6. Latency Percentiles with histogram_quantile

Averages hide slow users. A classic Prometheus histogram exposes cumulative buckets with an `le` label (less than or equal), plus `_sum` and `_count`. To get the 99th percentile, take the rate of the buckets, sum them keeping `le`, then call `histogram_quantile`.

```plaintext
histogram_quantile(0.99,
  sum by (le) (rate(http_request_duration_seconds_bucket{job="checkout"}[5m]))
)

sum(rate(http_request_duration_seconds_sum{job="checkout"}[5m]))
/
sum(rate(http_request_duration_seconds_count{job="checkout"}[5m]))
```

*The p99 latency, then the plain average latency for comparison.*

```plaintext
{}  2.41
{}  0.187
```

An average of 187 ms looks healthy, but the p99 of 2.41 seconds means one checkout in a hundred was painfully slow. Forget `le` in the `by` clause and the function has nothing to work with and returns no data. Prometheus also supports newer native histograms, which do not need an `le` label; the classic bucket form above is still what most exporters expose.

---

## 7. Running PromQL Outside the Browser

Scripts and runbooks often call the HTTP API directly. `/api/v1/query` evaluates at one moment and `/api/v1/query_range` returns a series of points between a start and an end with a step.

```bash
curl -s http://localhost:9090/api/v1/query \
  --data-urlencode 'query=sum(rate(http_requests_total{job="checkout",status=~"5.."}[5m])) / sum(rate(http_requests_total{job="checkout"}[5m]))' | jq .

promtool query instant http://localhost:9090 'sum by (status) (rate(http_requests_total{job="checkout"}[5m]))'
```

*The API with curl and jq, and the same kind of query with promtool, which ships with every Prometheus release.*

The output from a Prometheus 3 server looks like this; your timestamps and values will differ.

```plaintext
{
  "status": "success",
  "data": {
    "resultType": "vector",
    "result": [
      {
        "metric": {},
        "value": [1764513000.123, "0.031152"]
      }
    ]
  }
}
{status="200"} => 1184.3 @[1764513000.123]
{status="502"} => 37.9 @[1764513000.123]
{status="504"} => 1.2 @[1764513000.123]
```

Notice that the API returns the value as a string. That keeps special values like `NaN` and `+Inf` safe in JSON, so convert it in your script.

---

## 8. Parth's Sale Night, Replayed Properly

A week later Parth sat down and built the dashboard that should have existed. The next sale went very differently.

1. **Is everything being scraped?** `count by (job) (up == 0)` returned nothing, so all 24 pods were up.
2. **How much traffic?** `sum(rate(http_requests_total{job="checkout"}[5m]))` showed about 1,220 requests per second.
3. **How many failing?** the error ratio query showed 0.031, so 3.1 percent of checkouts were failing.
4. **Where?** `topk(3, ...)` by path pointed at `/api/orders` returning 502.
5. **How slow?** p99 latency was 2.41 seconds, up from 0.4 seconds an hour earlier, found with `offset 1h`.
6. **Fix and confirm:** the payment gateway client had a 2 second timeout. After raising it and adding a retry, the ratio fell below 0.002 within ten minutes.

> 💡 **What changed**
> 
> Same Prometheus, same metrics, same 24 pods. Parth answered the head of engineering in under three minutes because every panel now asked a question: a rate, a ratio or a percentile, never a raw counter.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: a handful of patterns, rate then sum then divide, covers most dashboards and alerts.
- Reality: PromQL is read only. A wrong query cannot change or delete data.
- Reality: rate handles counter resets, so pod restarts do not break your graphs.
- Reality: percentiles from histograms are estimates, accurate enough when buckets are chosen well.

**❌ Cons**

- Myth: PromQL is too complex to learn without months of practice.
- Myth: running a bad query on production Prometheus can corrupt metrics.
- Myth: you must alert on raw counter values because rates hide restarts.
- Myth: histogram_quantile gives the exact slowest request.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Graphing a raw counter | A line that only climbs and hides spikes | Wrap it in rate() or increase() |
| sum then rate | Pod restarts look like huge drops or spikes | Always rate first, then sum |
| Range shorter than two scrapes | Empty panels and gaps | Use at least 4x the scrape interval |
| Dropping le before histogram_quantile | No data or nonsense numbers | Keep le in sum by (le) |
| Regex without anchors in mind | Expecting 5 to match 500 | Write status=~"5.." for any 5xx |
| Selecting every series with no labels | Slow queries on busy servers | Always filter by job or namespace |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Instant vector vs range vector? | One sample per series vs a window of samples; functions like rate need a range |
| rate vs irate vs increase? | Average per second, last two samples, total over the window; rate for alerts |
| How do you compute an error rate? | sum of rate for 5xx divided by sum of rate for all, then compare with a threshold |
| Why rate before sum? | Counter resets are per series; summing first hides resets and creates fake spikes |
| How do you get p99 latency? | histogram_quantile(0.99, sum by (le) (rate(..._bucket[5m]))) |
| What do on and group_left do? | Control which labels match and allow many to one joins with info metrics |

#### A weak answer and a strong one

> PromQL is the query language for Prometheus. You write the metric name and it shows you a graph.

> PromQL selects series by name and labels and returns instant vectors, range vectors or scalars. For counters I use rate over a window of at least four scrape intervals, aggregate with sum by after the rate, and divide two sums for error ratios. For latency I use histogram_quantile on bucket rates with le kept. During a sale last month I tracked our checkout error ratio this way and found a 502 spike on one path with topk.

The strong answer names the data types, the rate then sum rule and a real use. Interviewers often follow up by asking you to write the error ratio query on a whiteboard, so practise typing it from memory.

---

## 11. Try This Today

Everything here is free and runs on a laptop in about 20 minutes.

- **Start Prometheus:** `docker run -d --name prom -p 9090:9090 prom/prometheus`. It scrapes itself by default.
- **Open the Query page:** go to `http://localhost:9090` and run `up`, then `prometheus_http_requests_total`.
- **Make it useful:** run `sum by (handler) (rate(prometheus_http_requests_total[5m]))` and refresh the UI a few times to watch it change.
- **Try a percentile:** run `histogram_quantile(0.9, sum by (le) (rate(prometheus_http_request_duration_seconds_bucket[5m])))`.
- **Use the API:** repeat one query with `curl` against `/api/v1/query` and read the JSON.

---

## 12. Key Takeaways

- A time series is a metric name plus labels; PromQL selects series with =, !=, =~ and !~ matchers.
- Instant vectors can be graphed; range vectors must go through a function like rate first.
- For counters, use rate over at least four scrape intervals, and always rate before sum.
- Error ratios are two sums divided, and percentiles come from histogram_quantile with le kept.
- The same PromQL runs on the Query page, in Grafana, in rules and through the HTTP API.
- Next up is **Alertmanager**, which takes the alerts your PromQL rules fire and routes, groups and silences them so the right person gets paged once.
