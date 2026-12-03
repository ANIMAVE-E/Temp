# Metrics

*SRE › Monitoring & Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-metrics

Prisha was the only SRE at a food delivery startup in Hyderabad, looking after 22 microservices for about 3 lakh orders a day. Every Friday night the support team forwarded the same complaint: "Checkout is stuck on the spinner." Every Friday Prisha opened the Grafana dashboard, saw average checkout latency sitting calmly at 180 ms, and replied that everything looked fine.

It was not fine. When Prisha finally exported raw request logs for one Friday, about 1 in every 100 checkouts took longer than 4 seconds. At the 9 PM peak that was roughly 300 hungry, annoyed users an hour, and the finance team guessed the abandoned carts cost about ₹3 lakh a week. The dashboard was not lying on purpose. It was showing the wrong kind of number.

Then, while trying to fix it, a developer added a `user_id` label to the latency metric "for better debugging". Within two days the Prometheus server's memory jumped from 6 GB to 38 GB and the pod was killed for running out of memory. Prisha had walked into the two classic metric traps in one month. This lesson is about avoiding both.

![Map of this topic. A black header node labelled Metrics points to six parts arranged in two columns. What a metric is: a labelled number. Four metric types: pick the right one. What to measure: RED and USE. Querying well: rate and p99. Cardinality: the label trap. Interview questions: what they really ask.](../images/sre-metrics/1796024767490-204408441.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Metric Actually Is

> 💡 **In one line**
> 
> A metric is a number measured repeatedly over time, identified by a name and a set of labels, so you can see how a system behaves as a trend instead of guessing from single events.

A single measurement is called a **sample**: a timestamp plus a value. A stream of samples with the same name and the same labels is a **time series**. So `http_requests_total{service="checkout", status="500"}` is one time series, and the same metric with `status="200"` is a different one.

Metrics are one of the three main kinds of telemetry, next to logs and traces. Logs tell you what happened in one event. Traces tell you where time went in one request. Metrics tell you how much, how fast and how often, across everything, cheaply. A number every 15 seconds is cheap to keep for months and easy to alert on.

> Logs are for reading one story. Metrics are for spotting that something changed at all.

---

## 2. The Four Metric Types

Prometheus and OpenTelemetry build on a small set of types. The type you pick decides which questions you can answer later.

| Type | Behaviour | Good examples | How you usually query it |
|---|---|---|---|
| Counter | Only goes up, resets to zero on restart | Requests served, errors, bytes sent | rate() or increase() over a window |
| Gauge | Goes up and down freely | Memory in use, queue depth, active connections | Read directly, or avg and max over time |
| Histogram | Counts observations into buckets plus a sum and count | Request latency, response size | histogram_quantile() across all instances |
| Summary | Calculates quantiles inside the app | Latency of one process when buckets are unknown | Read the quantile, but cannot combine pods |

![Decision flow for choosing a metric type. First question: can the value go down, such as queue depth, memory or temperature? If yes, use a gauge, set to the current value. If no, ask: do you need the spread, such as latency or payload size? If no, use a counter, which only goes up and is read with rate. If yes, ask: do you need to aggregate across pods, such as p99 for the whole service? If yes, use a histogram, buckets you can sum, shown in black as the usual answer. If no, a summary, quantiles per instance only, shown in grey.](../images/sre-metrics/1796024768931-720354717.png)

*Most latency metrics end at histogram, because you almost always want one p99 for the whole service.*

The most common confusion is reading a counter directly. A counter value of 48,12,000 tells you nothing on its own. What matters is how fast it grows, which is exactly what `rate()` gives you.

---

## 3. What to Measure: RED, USE and the Golden Signals

A blank dashboard is scary. Three well known checklists tell you where to start, and they overlap a lot.

| Method | Applies to | Signals | Example metric |
|---|---|---|---|
| RED | Request driven services such as APIs | Rate, Errors, Duration | Checkout requests per second, 5xx ratio, p99 latency |
| USE | Resources such as CPU, disk, network | Utilisation, Saturation, Errors | CPU busy %, run queue length, disk I/O errors |
| Four Golden Signals | Any user facing system (Google SRE book) | Latency, Traffic, Errors, Saturation | p99 latency, RPS, error ratio, connection pool usage |

For Prisha's checkout service, RED was enough to start: how many checkouts per second, what share fail, and how long they take at p50, p90 and p99. For the database underneath, USE made more sense: CPU, connection pool saturation and replication errors.

---

## 4. How Metrics Travel From Code to a Graph

![Pipeline in two rows. Top row: app code calls counter.inc, which feeds a /metrics page holding current values, which is read by a scraper that pulls every 15 seconds, highlighted in yellow. Bottom row: the TSDB, a time series database, stores samples, highlighted in yellow, and serves queries for dashboards and alerts, which reach the on call engineer as a graph or a page, shown in black.](../images/sre-metrics/1796024768246-829467494.png)

*Your app only keeps current values in memory. History lives in the time series database.*

In the Prometheus model the application does not send anything. It keeps running totals in memory and exposes them as text on an HTTP path, usually `/metrics`. The Prometheus server *pulls* that page on a schedule, attaches a timestamp, and stores the samples. OpenTelemetry can work either way: the SDK can expose a Prometheus endpoint or push metrics over OTLP to a collector.

This is why a counter must be cumulative. If the scraper misses one scrape, nothing is lost, because the next scrape still has the full total and `rate()` works out the slope.

---

## 5. Instrumenting a Service

Here is a small Python service using the official `prometheus_client` library. It records the three RED signals for checkout.

```python
import random
import time

from prometheus_client import Counter, Gauge, Histogram, start_http_server

REQUESTS = Counter(
    "checkout_requests_total",
    "Checkout requests handled",
    ["method", "status"],
)
LATENCY = Histogram(
    "checkout_request_duration_seconds",
    "Checkout request latency",
    buckets=[0.05, 0.1, 0.25, 0.5, 1, 2.5, 5],
)
IN_FLIGHT = Gauge("checkout_requests_in_flight", "Requests being served now")


def handle_checkout():
    with IN_FLIGHT.track_inprogress(), LATENCY.time():
        time.sleep(random.uniform(0.05, 0.4))
        status = "200" if random.random() > 0.02 else "500"
    REQUESTS.labels(method="POST", status=status).inc()


if __name__ == "__main__":
    start_http_server(8000)
    while True:
        handle_checkout()

```

*`start_http_server(8000)` serves the metrics page. Buckets are chosen around the latencies you care about, not left at library defaults.*

Install the library with `pip install prometheus-client`, run the script, and then look at the raw page.

```bash
curl -s localhost:8000/metrics | grep -E '^checkout_request_duration_seconds_(bucket|count|sum)'
```

```plaintext
checkout_request_duration_seconds_bucket{le="0.05"} 0.0
checkout_request_duration_seconds_bucket{le="0.1"} 702.0
checkout_request_duration_seconds_bucket{le="0.25"} 2806.0
checkout_request_duration_seconds_bucket{le="0.5"} 4909.0
checkout_request_duration_seconds_bucket{le="1.0"} 4909.0
checkout_request_duration_seconds_bucket{le="2.5"} 4909.0
checkout_request_duration_seconds_bucket{le="5.0"} 4909.0
checkout_request_duration_seconds_bucket{le="+Inf"} 4909.0
checkout_request_duration_seconds_count 4909.0
checkout_request_duration_seconds_sum 1106.8
```

That output is from the script above after about 18 minutes on a laptop; your numbers will differ. Notice that buckets are **cumulative**: the `le="0.25"` line counts every request that took 0.25 seconds or less, including the 702 that were under 0.1 seconds. Sum divided by count gives the average, about 225 ms.

---

## 6. Querying Well: Rates and Percentiles

Most metric mistakes happen at query time, not in the code. These are the PromQL queries Prisha ended up putting on the checkout dashboard.

```plaintext
sum(rate(checkout_requests_total[5m]))

sum(rate(checkout_requests_total{status=~"5.."}[5m]))
  / sum(rate(checkout_requests_total[5m]))

histogram_quantile(0.99,
  sum by (le) (rate(checkout_request_duration_seconds_bucket[5m])))

sum(rate(checkout_request_duration_seconds_sum[5m]))
  / sum(rate(checkout_request_duration_seconds_count[5m]))
```

*Traffic per second, error ratio, p99 latency, and the average, in that order.*

- **rate():** turns an ever growing counter into a per second speed over the window, and handles counter resets after restarts.
- **sum by (le):** adds up buckets from every pod first, so the percentile is for the whole service, not one pod.
- **histogram_quantile(0.99, ...):** estimates the latency that 99% of requests beat. The estimate is only as precise as your bucket edges.
- **The last query:** is the average. Keep it if you like, but never alert on it alone.

Averages hide pain. If 99 requests take 150 ms and one takes 4 seconds, the average is about 190 ms and looks healthy, while one user in a hundred is staring at a spinner. Percentiles show the tail, and the tail is where users leave.

Turning the p99 into an alert uses a rule file that Prometheus loads. The recording rule computes the expensive query once, and the alert reads the result.

```yaml
groups:
  - name: checkout
    rules:
      - record: job:checkout_request_duration_seconds:p99_5m
        expr: histogram_quantile(0.99, sum by (le) (rate(checkout_request_duration_seconds_bucket[5m])))
      - alert: CheckoutLatencyHigh
        expr: job:checkout_request_duration_seconds:p99_5m > 1
        for: 10m
        labels:
          severity: page
        annotations:
          summary: "Checkout p99 above 1s for 10 minutes"

```

*The `for: 10m` line stops a single slow scrape from paging anyone.*

---

## 7. Cardinality: The Cost Nobody Sees Coming

Every unique combination of label values creates a new time series, and each series costs memory in the metrics server. The number of series is called **cardinality**, and it multiplies.

| Labels on the latency histogram | Values | Series created |
|---|---|---|
| method x status | 3 x 5 | 15 x 9 buckets and lines = 135 |
| + endpoint | x 40 | 5,400 |
| + pod | x 12 | 64,800 |
| + user_id | x 3,00,000 active users | Roughly 19 billion possible; the server dies long before |

The 9 per combination comes from 8 bucket lines plus the count and sum lines. That is why the `user_id` label took Prisha's Prometheus from 6 GB to 38 GB in two days. Good labels have a small, known set of values: status code class, endpoint template, region. Unbounded values like user IDs, order IDs, email addresses or full URLs belong in logs and traces, not in metric labels.

To find the worst offenders, ask Prometheus which metric names own the most series.

```plaintext
topk(5, count by (__name__) ({__name__=~".+"}))
```

```plaintext
checkout_request_duration_seconds_bucket   2381940
http_server_requests_seconds_bucket          41280
container_memory_working_set_bytes            9312
kube_pod_container_status_restarts_total      1288
node_cpu_seconds_total                         768
```

This is what Prisha's cluster returned before the fix; yours will differ. One metric with over 23 lakh series is a loud signal.

---

## 8. Prisha's Checkout Problem, Solved

With the right metric types and labels, the fix took one afternoon. These were the steps.

1. **Remove the bad label:** the developer dropped `user_id` from the histogram and logged it with the trace ID instead. Prometheus memory fell back to about 7 GB after the old series aged out of the head block.
2. **Fix the buckets:** the default buckets had nothing between 2.5 s and 5 s, so the team added edges at 0.25, 0.5, 1, 2.5 and 5 seconds around the real user pain.
3. **Change the dashboard:** the average panel moved to the bottom; p50, p90 and p99 went to the top, next to error ratio and traffic.
4. **Alert on the tail:** the `CheckoutLatencyHigh` rule above pages when p99 stays above 1 second for 10 minutes.
5. **Find the cause:** the p99 panel broken down by endpoint showed the spike only on `/checkout/apply-coupon`, which called a slow coupon database without a timeout.
6. **Verify:** after adding an index and an 800 ms timeout, Friday p99 dropped from 4.3 s to 620 ms.

> 💡 **What changed**
> 
> Nothing about the servers. Prisha stopped asking "what is the average?" and started asking "how bad is it for the slowest 1% of users, and on which endpoint?" Metrics were already there; the questions and the labels were what needed fixing.

Friday abandoned checkouts fell by about two thirds the next month.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: percentiles like p99 show what your slowest users feel; averages hide it.
- Reality: a few well chosen RED and USE metrics beat thousands nobody looks at.
- Reality: labels multiply series, so every new label is a cost decision.
- Reality: a counter is read through rate(); the raw total is rarely useful.

**❌ Cons**

- Myth: average latency is a good summary of user experience.
- Myth: more metrics always means better observability.
- Myth: labels are free, so add every field you might need.
- Myth: a counter's current value tells you how busy a service is.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alerting on average latency | Tail latency problems never page anyone | Alert on p95 or p99 from a histogram |
| User or order IDs as labels | Series explode and the metrics server runs out of memory | Keep IDs in logs and traces |
| Using a gauge for request counts | Restarts and missed scrapes corrupt the numbers | Use a counter and rate() |
| Averaging per pod percentiles | The result is mathematically meaningless | Sum histogram buckets, then take the quantile |
| Keeping default buckets | No resolution where your SLO actually sits | Set bucket edges around your latency targets |

---

## 10. Interview Questions on This Topic

Metrics questions come up in almost every SRE and DevOps interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| Counter vs gauge? | Counter only increases and is read with rate; gauge goes up and down |
| Histogram vs summary? | Histograms can be aggregated across instances; summaries cannot |
| Why not alert on the average? | Tail latency, a worked example, percentiles from histograms |
| What is cardinality? | Unique label combinations, memory cost, bounded vs unbounded labels |
| RED vs USE? | RED for request driven services, USE for resources, with examples |

#### A weak answer and a strong one

> Metrics are numbers like CPU and memory that we show in Grafana dashboards and set alerts on.

> A metric is a time series identified by a name and labels. I use counters with rate() for traffic and errors, histograms for latency so I can compute a service wide p99, and gauges for things like queue depth. In my last team, an average latency panel hid a 4 second p99 on checkout, and a user_id label blew up Prometheus memory, so I now treat every label as a cardinality decision.

The strong answer links each type to how it is queried and ends with a real incident.

---

## 11. Try This Today

You can do all of this on a laptop in about 30 minutes, for free.

- **Run the service:** save the Python script from section 5, run `pip install prometheus-client`, then start it with `python3 checkout.py`.
- **Read the raw page:** open `http://localhost:8000/metrics` and find the counter, the gauge and the histogram buckets.
- **Scrape it:** start Prometheus with Docker using the official `prom/prometheus` image and add `host.docker.internal:8000` as a scrape target.
- **Query it:** in the Prometheus UI on port 9090, run the four queries from section 6 and compare the average with the p99.
- **Break it:** change the sleep so 2% of requests take 3 seconds, and watch the p99 jump while the average barely moves.

---

## 12. Key Takeaways

- A metric is a named, labelled number sampled over time; each label combination is its own time series.
- Use counters with rate() for traffic and errors, gauges for current levels, and histograms for latency.
- Averages hide the slowest users; build dashboards and alerts on p95 and p99.
- RED fits services, USE fits resources, and the four golden signals cover both.
- Every label multiplies cardinality; never put user IDs or other unbounded values in metric labels.
- Next up is **Tracing**, which follows a single request across services to show exactly where its time went.
