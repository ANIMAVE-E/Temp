# Four Golden Signals

*SRE › Service Level Objectives*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-four-golden-signals

Kriti was an SRE at an edtech company in Noida that ran online mock tests for engineering entrance exams. On a Sunday at 11 AM, 60,000 students finished a national mock test within ten minutes and opened their results. The dashboard showed an average response time of 600 ms and an error rate of 0.2%. By those numbers everything was fine.

Students did not agree. Thousands of them stared at a spinner, and after 10 seconds the mobile app gave up and showed "Something went wrong". Support received 4,000 tickets in an hour. It took Kriti 50 minutes to find the cause: the database connection pool had all 20 of its connections busy, so requests queued inside the app. The slowest 1% were taking 14 seconds, the server logged most of them as successful 200s, and nothing measured how full the pool was.

The team had heard of golden signals. What they had was a weak version of each: an average instead of a percentile, errors counted only as 5xx, and no saturation at all. This lesson takes the four signals one at a time and shows how to measure each one properly.

![Map of this topic. At the top is Four Golden Signals, pointing to six parts. Latency, p99 and not the average. Traffic, demand and its shape. Errors, loud, quiet and slow. Saturation, what runs out first. Kriti's exam day, reading all four together. And interview questions, what they really ask.](../images/sre-four-golden-signals/1796025355182-887684940.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Four Signals at a Glance

> 💡 **In one line**
> 
> The four golden signals are latency (how long requests take), traffic (how much demand arrives), errors (how many requests fail in any way users notice) and saturation (how close the service is to its limit), and each needs the right metric type to be measured correctly.

| Signal | Question it answers | Prometheus metric type | Typical query |
|---|---|---|---|
| Latency | How long do users wait? | Histogram | histogram_quantile on buckets |
| Traffic | How much demand is there? | Counter | rate of the request counter |
| Errors | How many requests fail? | Counter with a status label | failed rate divided by total rate |
| Saturation | How full is the service? | Gauge | in use divided by the limit |

The rest of this lesson uses a small Python service, the results API, and Prometheus. The same ideas work with OpenTelemetry, Datadog or CloudWatch; only the syntax changes.

---

## 2. Instrumenting a Service for All Four

All four signals can come from one small piece of middleware plus one gauge. This is the code Kriti added to the results API using the official `prometheus_client` library.

```python
import time

from flask import Flask, g, request
from prometheus_client import Counter, Gauge, Histogram, make_wsgi_app
from werkzeug.middleware.dispatcher import DispatcherMiddleware

app = Flask(__name__)

REQUESTS = Counter(
    "http_requests_total", "HTTP requests", ["route", "method", "status"]
)
LATENCY = Histogram(
    "http_request_duration_seconds",
    "Request latency",
    ["route", "status_class"],
    buckets=[0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10],
)
DB_POOL_IN_USE = Gauge("db_pool_connections_in_use", "Connections checked out")
DB_POOL_MAX = Gauge("db_pool_connections_max", "Pool size")
DB_POOL_MAX.set(20)


@app.before_request
def start_timer():
    g.start = time.perf_counter()


@app.after_request
def record(response):
    route = request.url_rule.rule if request.url_rule else "unmatched"
    status = str(response.status_code)
    REQUESTS.labels(route, request.method, status).inc()
    LATENCY.labels(route, status[0] + "xx").observe(time.perf_counter() - g.start)
    return response


@app.get("/results/<int:exam_id>")
def results(exam_id):
    DB_POOL_IN_USE.inc()
    try:
        time.sleep(0.05)
        return {"exam_id": exam_id, "score": 72}
    finally:
        DB_POOL_IN_USE.dec()


app.wsgi_app = DispatcherMiddleware(app.wsgi_app, {"/metrics": make_wsgi_app()})
```

*app.py: a counter for traffic and errors, a histogram for latency, and gauges for saturation.*

- **Route label:** uses the route pattern like `/results/<int:exam_id>`, never the raw URL, so 60,000 exam IDs do not create 60,000 time series.
- **Status class on the histogram:** keeps fast failures and slow successes apart, which matters in section 3.
- **Buckets:** chosen around the real targets: 0.5 s, 2.5 s and 10 s, the point where the app gives up.

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install flask prometheus-client
flask --app app run --port 8000 &
sleep 2
for _ in 1 2 3; do curl -s localhost:8000/results/42 > /dev/null; done
curl -s localhost:8000/metrics | grep -E '^(http_requests_total|db_pool)|le="0\.(05|1)"'
```

*Run the app, send three requests, then read a few lines of its metrics.*

```plaintext
http_requests_total{method="GET",route="/results/<int:exam_id>",status="200"} 3.0
http_request_duration_seconds_bucket{le="0.05",route="/results/<int:exam_id>",status_class="2xx"} 0.0
http_request_duration_seconds_bucket{le="0.1",route="/results/<int:exam_id>",status_class="2xx"} 3.0
db_pool_connections_in_use 0.0
db_pool_connections_max 20.0
```

This is roughly what you see on a laptop; label order can vary by library version. All three requests took a little over 50 ms because of the sleep, so none fit in the 0.05 bucket and all fit in 0.1.

![Flow in two rows. Top row from left to right: the request arrives and a timer starts, the handler runs and the pool gauge goes up and down, the response is sent and the status code is known. Bottom row: the counter and histogram record traffic, errors and latency, highlighted in yellow, then Prometheus scrapes the metrics endpoint every 15 seconds, shown in black.](../images/sre-four-golden-signals/1796025356003-386732189.png)

*Every request updates the counter and histogram once, and Prometheus collects the totals on each scrape.*

---

## 3. Latency: Percentiles, Split by Outcome

An average hides the users who suffer. If 99 requests take 100 ms and one takes 14 seconds, the average is about 240 ms and looks healthy. Always read latency as percentiles, usually p50, p95 and p99, computed from histogram buckets.

```plaintext
histogram_quantile(0.99,
  sum by (le, status_class) (
    rate(http_request_duration_seconds_bucket{route="/results/<int:exam_id>"}[5m])))
```

*PromQL: p99 latency of the results route, split into 2xx and 5xx.*

```plaintext
{status_class="2xx"}  9.6
{status_class="5xx"}  0.08
```

This is what the Prometheus graph showed at 11:07 on exam day; your numbers will differ. Notice the split. The few failures were fast, 80 ms, while successes were very slow. If both were mixed together, the fast failures would pull the number down. The Google SRE book makes the same point: track the latency of errors separately from the latency of successes.

---

## 4. Traffic: Demand and Its Shape

Traffic is the request rate, taken from a counter. On its own it rarely pages anyone, but it explains every other signal: latency rising with doubled traffic is a capacity story, latency rising with flat traffic is something else.

```plaintext
sum(rate(http_requests_total[5m]))

sum(rate(http_requests_total[5m]))
  / sum(rate(http_requests_total[5m] offset 1w))
```

*PromQL: current requests per second, and the ratio to the same time last week.*

```plaintext
{}  1840
{}  1.9
```

1,840 requests per second, 1.9 times last Sunday. A sudden *drop* in traffic is just as important as a spike. If requests fall to near zero, the problem is usually before your app: DNS, the load balancer, a broken mobile release or an expired certificate. Your error counter stays clean because the requests never arrive.

---

## 5. Errors: Loud, Quiet and Slow

Errors come in three kinds, and Kriti's team only counted the first one.

- **Explicit errors:** HTTP 5xx responses. Easy to count from the status label.
- **Implicit errors:** an HTTP 200 with the wrong content, such as an empty result for a student who did take the test.
- **Policy errors:** responses that technically succeed but are too slow to be useful. If the app gives up at 10 seconds, a 12 second success is a failure for the student.

```plaintext
sum(rate(http_requests_total{status=~"5.."}[5m]))
  / sum(rate(http_requests_total[5m]))

1 - (
  sum(rate(http_request_duration_seconds_bucket{le="10"}[5m]))
  / sum(rate(http_request_duration_seconds_count[5m])))
```

*PromQL: the 5xx error ratio, and the share of requests slower than 10 seconds.*

```plaintext
{}  0.002
{}  0.034
```

Only 0.2% of requests returned a 5xx, but 3.4% took longer than 10 seconds. At 1,840 requests per second that is more than 60 students every second seeing an error screen. Also measure at the load balancer, not only in the app. On an AWS Application Load Balancer, `HTTPCode_Target_5XX_Count` counts errors from your app, while `HTTPCode_ELB_5XX_Count` counts errors the load balancer itself returned, such as a 502 or 504 when targets fail or time out.

---

## 6. Saturation: What Runs Out First

Saturation measures how full the service is. It is the only signal that often warns you *before* users are hurt, because things usually slow down as a resource approaches its limit. The trick is choosing the resource that actually runs out first.

| Resource | Saturation query | Warn at |
|---|---|---|
| Database connection pool | db_pool_connections_in_use / db_pool_connections_max | Above 0.85 for 3 minutes |
| Container CPU limit | rate(container_cpu_cfs_throttled_periods_total[5m]) / rate(container_cpu_cfs_periods_total[5m]) | Throttled in over 25% of periods |
| Disk space | predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[6h], 4 * 3600) < 0 | Full within 4 hours |
| Queue | Consumer lag or messages waiting | Growing for 10 minutes |

For the results API the answer was the connection pool. At 11:01 on exam day, before p99 latency moved, the pool hit 20 of 20. Requests queued inside the app waiting for a free connection, which is exactly why CPU looked calm while students waited.

> **Note**
> 
> CPU percentage is a weak saturation signal in containers. A pod can show 60% average CPU and still be throttled hard during short bursts. The throttling ratio from cAdvisor tells you much more.

---

## 7. Reading All Four Together

During an incident, the value of the four signals is in the pattern, not in any one graph. Kriti now opens the same four panels first for every page.

![Triage diagram. At the top, in black, a page: results API slow. Three branches. Traffic doubled with saturation climbing leads to a capacity problem: scale out or shed load. Traffic normal with errors jumped leads to a bad deploy or dependency: roll back and check upstreams. Traffic near zero with no errors logged leads to a problem before your app: DNS, load balancer or client. The three cause boxes are yellow.](../images/sre-four-golden-signals/1796025356813-9819687.png)

*The traffic signal usually decides which way to look first.*

| Latency | Traffic | Errors | Saturation | Most likely story |
|---|---|---|---|---|
| Up | Up a lot | Normal | Climbing | Not enough capacity for real demand |
| Up | Normal | Up | Normal | Bad deploy or slow dependency |
| Up | Normal | Normal | Pool or threads full | Something holds resources longer, like slow queries |
| Normal | Near zero | None | Low | Requests are not reaching you at all |

Kriti then turned the four signals into alerts. Latency and errors page, a traffic drop pages, and saturation raises a warning early.

```yaml
groups:
  - name: four-golden-signals
    rules:
      - alert: ResultsLatencyHigh
        expr: |
          histogram_quantile(0.99, sum by (le) (rate(
            http_request_duration_seconds_bucket{status_class="2xx"}[5m]))) > 2
        for: 5m
        labels:
          severity: page
      - alert: ResultsErrorRatioHigh
        expr: |
          sum(rate(http_requests_total{status=~"5.."}[5m]))
            / sum(rate(http_requests_total[5m])) > 0.01
        for: 2m
        labels:
          severity: page
      - alert: TrafficDroppedSharply
        expr: |
          sum(rate(http_requests_total[10m]))
            < 0.5 * sum(rate(http_requests_total[10m] offset 1w))
        for: 10m
        labels:
          severity: page
      - alert: DbPoolNearlyFull
        expr: db_pool_connections_in_use / db_pool_connections_max > 0.85
        for: 3m
        labels:
          severity: warning
```

*four-alerts.yml: one alert per signal, each with a for clause to avoid flapping.*

---

## 8. Kriti's Fix, Done Properly

1. **Instrument the route:** the middleware above, with route patterns as labels and buckets up to 10 seconds.
2. **Expose the pool:** in use and max gauges for the database pool.
3. **Count slow as failed:** requests over 10 seconds are added to the error SLI.
4. **Build four panels:** latency split by outcome, traffic against last week, error ratio, pool saturation.
5. **Alert on each signal:** page on latency, errors and traffic drops, warn on saturation.
6. **Load test before exam day:** replayed 80,000 users against staging and raised the pool to 40 with a read replica for results.

At the next national mock test 75,000 students finished together. At 11:04 the pool warning fired at 87%. The on call engineer moved result reads to the replica within six minutes, p99 latency peaked at 1.2 seconds, and support logged fewer than 30 tickets.

> 💡 **What changed**
> 
> The team still had four signals, but now each one was measured the right way: percentiles instead of averages, slow responses counted as failures, traffic compared with last week, and saturation pointed at the resource that really runs out. That turned a 50 minute mystery into a six minute fix.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: averages hide the slowest users, so use p95 and p99.
- Reality: a 200 that arrives too late or with wrong data is still a failure.
- Reality: a traffic drop is a serious signal and often the first sign of a DNS or client problem.
- Reality: saturation usually warns you before latency and errors move.

**❌ Cons**

- Myth: average latency is good enough for dashboards.
- Myth: if there are no 5xx responses, there are no errors.
- Myth: low traffic is good news during an incident.
- Myth: saturation is just CPU percentage.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Raw URLs as labels | Millions of time series, Prometheus runs out of memory | Label by route pattern |
| One latency histogram for all outcomes | Fast failures make latency look better | Split by status class |
| Buckets that stop at 1 second | Every slow request lands in +Inf, so p99 is a guess | Set buckets around your real targets |
| Alerting on traffic spikes alone | Pages for good news like a sale | Alert on drops and on latency or errors |
| No for clause on alerts | One bad scrape wakes someone up | Add for: 2m to 10m |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why not use average latency? | Averages hide the tail; use histogram percentiles |
| How do you measure errors beyond 5xx? | Implicit wrong content and policy errors like too slow |
| How do you pick a saturation metric? | The resource that runs out first: pools, threads, queues, throttling |
| Traffic fell 80% and no errors. What now? | Look before the app: DNS, load balancer, certificates, client release |
| Why split latency by success and failure? | Fast failures distort success latency |

#### A weak answer and a strong one

> We monitor average response time, request count, 5xx errors and CPU usage for each service.

> For latency I use p99 from a histogram, split by status class, because fast errors hide slow successes. Traffic is the request rate compared with last week, and I alert on sharp drops. Errors include 5xx, wrong content and requests slower than the client timeout. For saturation I expose what runs out first; on one exam platform that was a 20 connection database pool, which filled up while CPU looked normal.

---

## 11. Try This Today

- **Run the app:** save `app.py`, follow the commands in section 2 on any laptop with Python 3, and read `/metrics`.
- **Make latency visible:** change `time.sleep(0.05)` to `time.sleep(0.3)`, send ten requests and see which bucket they land in.
- **Add a failure:** add a route that returns status 500 and check that a new series appears with `status="500"`.
- **Point Prometheus at it:** run `prom/prometheus:v3.5.0` in Docker with a scrape job for port 8000 and try the queries from sections 3 to 6.

---

## 12. Key Takeaways

- Latency needs percentiles from histograms, split by success and failure.
- Traffic explains the other signals, and a sudden drop is as serious as a spike.
- Errors include 5xx, wrong answers and responses slower than the client will wait.
- Saturation tracks whatever runs out first and often warns before users notice.
- Read the four together during triage; the pattern points to the cause.
- Next up is **Measuring Reliability**, which brings SLIs, SLOs, SLAs and these signals together into one practical way to measure how reliable a service really is.
