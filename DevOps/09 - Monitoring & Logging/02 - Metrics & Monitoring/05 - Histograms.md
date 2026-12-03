# Histograms

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-histograms

Dev was the DevOps engineer at a payments startup in Pune that handled about 2 million UPI and card checkouts a day for small online shops. The main Grafana board had one big latency panel: average response time of the `/pay` API. It sat calmly at around 210 ms for weeks, and everyone treated it as proof that checkout was fast.

Then the merchant support team forwarded 40 complaints in one week. Customers were seeing "Payment timed out, please retry" and some were charged twice after retrying. The mobile app gave up after 3 seconds. When Dev finally pulled raw request logs for one afternoon, the picture was very different from the dashboard: about 1.4% of payments took longer than 3 seconds. That is roughly 28,000 failed attempts a day, hidden inside a healthy looking average. The average was not wrong. It just could not show the slow tail, and the slow tail was where customers were losing money.

![Map of this topic. A black header node labelled Histograms points to a dashed box with six parts. Yellow: what a histogram is, counts per latency bucket. Yellow: percentiles in PromQL with histogram_quantile. White: inside the series, _bucket, _sum and _count. White: Dev's slow checkout, the average that lied. White: histograms in code, observe, time and buckets. Grey: interview questions, what they really ask.](../images/monitoring-logging-histograms/1796023734855-45264926.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Histogram Actually Is

> 💡 **In one line**
> 
> A histogram is a metric that sorts every observed value, such as a request duration, into a fixed set of buckets and counts how many fell into each, so you can later estimate percentiles like p95 and p99 and see the full spread instead of a single average.

Counters count events. Gauges show a current level. Neither can answer "how slow are the slowest 1% of requests?" For that you need the **distribution**, and a histogram is the cheap way to keep it. Instead of storing every request duration, the app keeps a handful of counters, one per bucket: how many requests took up to 50 ms, up to 100 ms, up to 250 ms and so on.

Histograms are the standard choice for request latency, response size, queue wait time and batch job duration. In Prometheus they are a metric type of their own. OpenTelemetry, Datadog and CloudWatch all have the same idea, so the thinking in this lesson carries over.

> An average tells you how a typical request feels. A histogram tells you how your unluckiest users feel.

---

## 2. Inside the Series: _bucket, _sum and _count

One Prometheus histogram called `checkout_request_duration_seconds` actually produces several time series.

| Series | What it holds | Type of number |
|---|---|---|
| checkout_request_duration_seconds_bucket{le="0.25"} | Requests that took 0.25 s or less | Counter, only grows |
| checkout_request_duration_seconds_bucket{le="+Inf"} | Every request, however slow | Counter, equals _count |
| checkout_request_duration_seconds_count | Total requests observed | Counter |
| checkout_request_duration_seconds_sum | Total seconds spent across all requests | Counter |

- **le:** means "less than or equal". It is the upper bound of the bucket.
- **Cumulative buckets:** a 0.2 s request is counted in `le="0.25"`, `le="0.5"`, `le="1.0"` and every bucket above. So bucket values always grow as `le` grows.
- **+Inf:** the catch all bucket. It always equals `_count`.

Because every part is a counter, a histogram restarts cleanly with the process and works with `rate()`, just like any other counter. That is the key to everything you do with it in PromQL.

---

## 3. How One Request Becomes a Percentile

![Flow of a histogram in two rows. First row: white node request finishes and calls observe(0.42). Yellow node buckets updated, every bucket from le 0.5 upward gets plus one. White node /metrics shows _bucket, _sum and _count. Second row: white node scrape, Prometheus stores one series per bucket. Yellow node rate, then sum by le across pods. Black node histogram_quantile gives p95 or p99.](../images/monitoring-logging-histograms/1796023735944-792684424.png)

*The app only increments counters. Percentiles are calculated later, at query time, in Prometheus.*

This split matters. The app does almost no work: one observation is a few counter increments. All the maths happens in Prometheus, which means you can combine buckets from 50 pods and then ask for a percentile across the whole fleet. That ability to aggregate is the main reason histograms are preferred over summaries, which you will meet in the next topic.

---

## 4. Creating Histograms in Code

Here is a small version of Dev's instrumented checkout service, using the official `prometheus_client` library for Python. Install it with `pip install prometheus-client`.

```python
import random
import time

from prometheus_client import Histogram, start_http_server

LATENCY = Histogram(
    "checkout_request_duration_seconds",
    "Time to serve a checkout request",
    ["route"],
    buckets=(0.05, 0.1, 0.25, 0.5, 1, 2.5, 5),
)


@LATENCY.labels(route="/pay").time()
def pay():
    time.sleep(random.choice([0.04, 0.08, 0.2, 0.2, 0.3, 1.8]))


if __name__ == "__main__":
    start_http_server(8000)
    while True:
        pay()
        with LATENCY.labels(route="/status").time():
            time.sleep(random.uniform(0.01, 0.12))
```

*checkout_metrics.py: one in six /pay calls is deliberately slow, like Dev's real problem.*

- **`buckets=`:** the upper bounds in seconds. The client adds `+Inf` for you. Without this argument you get the default set, from 5 ms up to 10 s.
- **`.time()`:** works as a decorator or a `with` block and calls `observe()` with the elapsed seconds.
- **`.observe(value)`:** records any number yourself, for example `RESPONSE_BYTES.observe(len(body))`.

Run it for about five minutes, then read the endpoint. On a laptop with Python 3.12 the output looks like this; your counts will differ.

```bash
python3 checkout_metrics.py &
curl -s localhost:8000/metrics | grep -E 'checkout_request_duration_seconds_(bucket|count|sum)\{route="/pay"'
```

```plaintext
checkout_request_duration_seconds_bucket{route="/pay",le="0.05"} 97.0
checkout_request_duration_seconds_bucket{route="/pay",le="0.1"} 198.0
checkout_request_duration_seconds_bucket{route="/pay",le="0.25"} 401.0
checkout_request_duration_seconds_bucket{route="/pay",le="0.5"} 503.0
checkout_request_duration_seconds_bucket{route="/pay",le="1.0"} 503.0
checkout_request_duration_seconds_bucket{route="/pay",le="2.5"} 600.0
checkout_request_duration_seconds_bucket{route="/pay",le="5.0"} 600.0
checkout_request_duration_seconds_bucket{route="/pay",le="+Inf"} 600.0
checkout_request_duration_seconds_count{route="/pay"} 600.0
checkout_request_duration_seconds_sum{route="/pay"} 257.918
```

Read it like a table. 503 of 600 requests finished within 0.5 s, and the remaining 97 all sit between 1 and 2.5 s. The average is 257.9 / 600, about 0.43 s, which looks fine. The buckets show that one request in six is painfully slow.

---

## 5. Percentiles in PromQL

These are the queries Dev added to the checkout dashboard. Paste them into the Prometheus Graph tab or a Grafana panel.

```plaintext
histogram_quantile(0.99, sum by (le) (rate(checkout_request_duration_seconds_bucket{route="/pay"}[5m])))
histogram_quantile(0.95, sum by (le, route) (rate(checkout_request_duration_seconds_bucket[5m])))
sum(rate(checkout_request_duration_seconds_sum[5m])) / sum(rate(checkout_request_duration_seconds_count[5m]))
sum(rate(checkout_request_duration_seconds_bucket{le="0.5"}[5m])) / sum(rate(checkout_request_duration_seconds_count[5m]))
sum(rate(checkout_request_duration_seconds_count[5m]))
```

*p99 for /pay, p95 per route, average latency, share of requests under 0.5 s, and requests per second.*

| Question | Query pattern | Notes |
|---|---|---|
| How slow is the slowest 1%? | histogram_quantile(0.99, sum by (le) (rate(x_bucket[5m]))) | Always rate first, always keep le |
| Per route or per pod? | sum by (le, route) (...) | Add the label next to le |
| Average latency? | rate(x_sum) / rate(x_count) | Fine for trends, hides the tail |
| What share met the 500 ms target? | rate(x_bucket{le="0.5"}) / rate(x_count) | Exact, because 0.5 is a bucket boundary |
| Traffic? | rate(x_count) | A histogram gives you a request counter for free |

#### How histogram_quantile estimates a percentile

Prometheus does not know the exact duration of any request. It only knows bucket counts, so it estimates. Take 1,000 requests where `le="0.5"` holds 940 and `le="1.0"` holds 970.

![Worked example of histogram_quantile, top to bottom. Yellow node find the rank: 0.95 times 1000 requests equals 950. White node find the bucket: le 0.5 has 940 and le 1 has 970, so request 950 is in the 0.5 to 1 second bucket. White node how far inside it: 10 of the 30 requests in that bucket. White node interpolate: 0.5 plus 0.5 times 10 over 30. Black node: p95 is about 0.67 seconds, an estimate, not exact.](../images/monitoring-logging-histograms/1796023736866-820471891.png)

*histogram_quantile assumes values are spread evenly inside a bucket and draws a straight line.*

The answer can only be as precise as your buckets. In the code example, the real slow requests took 1.8 s, but p99 from those buckets comes out at about 2.4 s, because the whole 1 to 2.5 s bucket is treated as one smooth range. And if a percentile lands in the `+Inf` bucket, Prometheus returns the upper bound of the highest finite bucket, so you can never see beyond your last boundary.

> 💡 **Pick buckets around your target**
> 
> Put bucket boundaries exactly on the numbers you make promises about, such as 300 ms or 1 s, and add a few on either side. A boundary on the target makes "what share met it" an exact count instead of an estimate.

---

## 6. Alerting and Recording Rules

Percentile queries over many buckets are heavy, so teams usually compute them once with a recording rule and alert on the stored result.

```yaml
groups:
  - name: checkout-latency
    rules:
      - record: route:checkout_request_duration_seconds:p99_5m
        expr: histogram_quantile(0.99, sum by (le, route) (rate(checkout_request_duration_seconds_bucket[5m])))
      - alert: CheckoutP99Slow
        expr: route:checkout_request_duration_seconds:p99_5m{route="/pay"} > 1
        for: 10m
        labels:
          severity: page
        annotations:
          summary: "p99 for {{ $labels.route }} is {{ $value | humanizeDuration }}"
```

*latency-rules.yml, listed under rule_files in prometheus.yml.*

The recording rule stores p99 per route every evaluation cycle under a name that follows the `level:metric:operation` convention. The alert pages only if `/pay` stays above 1 second for 10 minutes. Check the file with `promtool`, which ships with Prometheus.

```bash
promtool check rules latency-rules.yml
```

```plaintext
Checking latency-rules.yml
  SUCCESS: 2 rules found
```

---

## 7. What Histograms Cost

Every bucket is its own time series, multiplied by every label combination. Dev's first draft used the default 14 buckets plus `+Inf`, with labels for 25 routes, 4 status classes and 30 pods. That is 15 x 25 x 4 x 30, which is 45,000 series for a single metric.

- **Fewer buckets:** 8 to 12 well placed buckets are enough for most APIs.
- **Fewer labels:** route and status class, not user ID, merchant ID or full URL.
- **Drop the pod label:** in recording rules, by summing it away once the per pod view is no longer needed.

> **Note**
> 
> Newer Prometheus versions also support **native histograms**, which choose bucket boundaries automatically and store them far more compactly. Support and defaults have changed across releases, so check the documentation for your exact Prometheus and client versions before switching.

---

## 8. Dev's Slow Checkout, Fixed Properly

1. **Instrumented the API:** added `checkout_request_duration_seconds` with buckets 0.05, 0.1, 0.25, 0.3, 0.5, 1, 2, 3 and 5 seconds, matching the 300 ms target and the 3 s app timeout.
2. **Replaced the average panel:** the main panel now shows p50, p95 and p99 side by side, plus a Grafana heatmap of the buckets.
3. **Found the tail:** p99 for `/pay` was 3.4 s. Splitting by a `card_network` label showed one card network's fraud check calls were slow.
4. **Fixed the cause:** the team cached fraud scores for repeat cards and set a 1.2 s timeout with a safe fallback on the third party call.
5. **Added the alert:** the recording rule and `CheckoutP99Slow` from section 6.
6. **Measured the result:** p99 dropped to 640 ms and the share of requests above 3 s fell from 1.4% to under 0.05%.

The average hardly moved, from 210 ms to 190 ms. Merchant complaints about timeouts stopped within a week. Dev pinned the p99 panel at the top of the board so nobody would trust a lone average again.

---

## 9. Common Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: the average can stay flat while 1% of users hit timeouts.
- Reality: percentiles from a histogram are estimates, limited by bucket boundaries.
- Reality: you can only combine percentiles by summing buckets first, then calculating.
- Reality: more buckets cost more series; place a few where they matter.

**❌ Cons**

- Myth: a good average latency means users are happy.
- Myth: histogram_quantile returns the exact p99.
- Myth: averaging the p99 of each pod gives the fleet p99.
- Myth: more buckets are always better.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting rate() inside histogram_quantile | You get a percentile of all time since the restart | Wrap buckets in rate(...[5m]) first |
| Dropping le in sum by | histogram_quantile has nothing to work with and returns no result | Always keep le, as in sum by (le, route) |
| Default buckets for a 300 ms target | No boundary near the target, so estimates are rough | Put boundaries on your SLO numbers |
| avg() of per pod p99 values | A meaningless number that hides the worst pod | Sum the buckets across pods, then take the quantile |
| High cardinality labels | Tens of thousands of series per metric | Keep labels small and fixed |

---

## 10. Interview Questions on This Topic

Histograms appear in most SRE and DevOps interviews, often as "how would you measure latency?"

| Question | What a strong answer includes |
|---|---|
| What series does a Prometheus histogram create? | _bucket with le, _sum and _count, all counters, buckets cumulative |
| How do you get p99 latency? | histogram_quantile over sum by (le) of rate of the buckets |
| Why not alert on average latency? | It hides the tail; percentiles show what slow users feel |
| How accurate is histogram_quantile? | Linear interpolation inside a bucket; precision depends on boundaries |
| How do you get fleet wide p99 across 30 pods? | Sum buckets across pods first, never average per pod percentiles |

#### A weak answer and a strong one

> I would use a histogram and look at the p99 in Grafana, because averages are not good.

> I would record request duration in a Prometheus histogram with buckets placed on our targets, say 300 ms and 1 s. For p99 I use histogram_quantile(0.99, sum by (le) (rate(bucket[5m]))), so it works across every pod. I remember it is an interpolated estimate, and for the share meeting the 300 ms target I divide the le="0.3" bucket rate by the count rate, which is exact. At my last job the average was 210 ms while p99 was 3.4 s, and that gap is why I never alert on averages.

The strong answer shows the exact query, explains why it aggregates, admits the estimate and backs it up with a real gap between average and tail.

---

## 11. Try This Today

About 30 minutes on a laptop with Python and Docker Desktop, free.

- **Run the app:** save the script from section 4 as `checkout_metrics.py`, install `prometheus-client`, run it and `curl localhost:8000/metrics`.
- **Start Prometheus:** use a `prometheus.yml` with `scrape_interval: 15s` and target `host.docker.internal:8000`, then `docker run --rm -p 9090:9090 -v "$PWD/prometheus.yml:/etc/prometheus/prometheus.yml" prom/prometheus`.
- **Compare:** graph the average query and the p99 query from section 5 on the same panel and note the gap.
- **Change the buckets:** add 1.5 and 2 to the bucket list, restart the script, and watch p99 move closer to the real 1.8 s.

---

## 12. Key Takeaways

- A histogram counts observations into cumulative buckets and exposes _bucket, _sum and _count, all counters.
- Percentiles come from histogram_quantile over sum by (le) of rate of the buckets.
- Because buckets can be summed, histograms aggregate correctly across pods and instances.
- Percentiles are interpolated estimates, so put bucket boundaries on the targets you care about.
- Every bucket is a series, so keep buckets and labels lean.
- Next up is **Summaries**, which calculates percentiles inside the app instead of in Prometheus, and explains when that trade off makes sense and why it usually does not.
