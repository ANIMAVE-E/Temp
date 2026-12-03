# Prometheus

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-prometheus

Riya ran the platform team at a food delivery startup in Bengaluru. Fourteen product teams shipped about 90 services to one OpenShift cluster, and all of them relied on the user workload Prometheus for dashboards and alerts. On a Friday evening the orders team released a small change: to debug complaints from a few large restaurant chains, a developer added a `customer_id` label to the request latency histogram.

Within three hours the number of time series in the user workload Prometheus jumped from about 1.8 lakh to 21 lakh. Memory climbed past the pods' 8 GiB limit, and the `prometheus-user-workload` pods were OOMKilled roughly every 40 minutes. Each restart replayed the write ahead log and died again. For most of the Saturday lunch rush every team was blind. An alert for a growing order queue never fired, and about 2,300 orders went out late before someone noticed by hand.

Prometheus had done exactly what it was told. One label had multiplied the work by more than ten. To fix it properly, Riya needed to understand how Prometheus collects, stores and queries data, and that is what this topic covers.

![Map of this topic. A black header node, Prometheus, points to six parts. How it works: pull, store, evaluate. PromQL: queries you use daily. Metric types: counter, gauge, histogram. Riya's cardinality fire: 21 lakh series. Labels and series: why cardinality matters. And interview questions, what they ask.](../images/openshift-prometheus/1796023608161-608989721.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Prometheus Is

> 💡 **In one line**
> 
> Prometheus is an open source monitoring system that pulls numeric metrics from targets over HTTP at a fixed interval, stores them as labelled time series in its own local database, and lets you query and alert on them with a language called PromQL.

Prometheus started at SoundCloud in 2012 and became the second project to graduate in the Cloud Native Computing Foundation, after Kubernetes. On OpenShift it is the engine behind both monitoring layers you met in the previous topic: `prometheus-k8s` for the platform and `prometheus-user-workload` for your apps. The Prometheus Operator turns ServiceMonitors, PodMonitors and PrometheusRules into Prometheus configuration, so you rarely touch `prometheus.yml` directly on OpenShift.

Three ideas explain almost everything about it. It **pulls** metrics instead of waiting for apps to push. It stores **time series**, each identified by a metric name plus a set of labels. And it answers questions with **PromQL**, which works on whole sets of series at once.

---

## 2. How Prometheus Works Inside OpenShift

![Inside Prometheus, in two rows. Top row from left: discovery, where ServiceMonitors become targets. Scrape, an HTTP GET of /metrics every 30 seconds. The TSDB, highlighted in yellow, with the head block in memory and a write ahead log. Bottom row from left: the PromQL engine, highlighted in yellow, serving console and API reads. Rules, for recording and alerting. And in black, Alertmanager, which gets firing alerts.](../images/openshift-prometheus/1796023608991-412594811.png)

*One loop does everything: find targets, scrape them, store samples, then query and evaluate rules on the stored data.*

- **Service discovery:** Prometheus watches the Kubernetes API for Endpoints that match your ServiceMonitor, so new pods become targets without any config change.
- **Scrape:** every interval it sends an HTTP GET to each target's metrics path and reads plain text. If the scrape fails, the synthetic metric `up` for that target becomes 0.
- **TSDB:** new samples land in an in memory head block, protected by a write ahead log on disk. Every two hours the head is cut into a block on disk, and older blocks are compacted together. Data past the retention period is deleted.
- **Rules:** recording rules save the result of a query as a new series; alerting rules send firing alerts to Alertmanager.

> **Note**
> 
> The pull model has a useful side effect: if a target stops answering, Prometheus knows straight away because `up` drops to 0. A push based system cannot tell a dead app from a quiet one so easily.

---

## 3. The Four Metric Types

Apps expose metrics using a client library. Here is a tiny Python service using the official `prometheus_client` package. It passed `py_compile`.

```python
import random
import time

from prometheus_client import Counter, Histogram, start_http_server

REQUESTS = Counter("orders_requests", "Requests handled", ["method", "status"])
LATENCY = Histogram(
    "orders_request_duration_seconds",
    "Request latency in seconds",
    buckets=[0.05, 0.1, 0.25, 0.5, 1, 2.5],
)

start_http_server(8000)
while True:
    with LATENCY.time():
        time.sleep(random.uniform(0.02, 0.4))
    REQUESTS.labels(method="GET", status="200").inc()
```

*app.py: one counter with two labels and one histogram with six buckets, served on port 8000.*

Running it locally and calling `curl -s localhost:8000/metrics` after a few minutes gives output like this; the Python runtime metrics are trimmed and your numbers will differ.

```plaintext
# HELP orders_requests_total Requests handled
# TYPE orders_requests_total counter
orders_requests_total{method="GET",status="200"} 1482.0
# HELP orders_requests_created Requests handled
# TYPE orders_requests_created gauge
orders_requests_created{method="GET",status="200"} 1.796031125512e+09
# HELP orders_request_duration_seconds Request latency in seconds
# TYPE orders_request_duration_seconds histogram
orders_request_duration_seconds_bucket{le="0.05"} 117.0
orders_request_duration_seconds_bucket{le="0.1"} 312.0
orders_request_duration_seconds_bucket{le="0.25"} 897.0
orders_request_duration_seconds_bucket{le="0.5"} 1482.0
orders_request_duration_seconds_bucket{le="1.0"} 1482.0
orders_request_duration_seconds_bucket{le="2.5"} 1482.0
orders_request_duration_seconds_bucket{le="+Inf"} 1482.0
orders_request_duration_seconds_count 1482.0
orders_request_duration_seconds_sum 312.8461934
```

| Type | Behaviour | Example | Query it with |
|---|---|---|---|
| Counter | Only goes up, resets to 0 on restart | orders_requests_total | rate() or increase(), never the raw value |
| Gauge | Goes up and down | container_memory_working_set_bytes | The value itself, avg_over_time() |
| Histogram | Counts observations into le buckets, plus _sum and _count | orders_request_duration_seconds_bucket | histogram_quantile() over rate() |
| Summary | Quantiles calculated inside the app | go_gc_duration_seconds | Read quantiles directly; cannot aggregate across pods |

Notice the histogram is really many series: one per bucket, plus `_sum` and `_count`. That is fine with six buckets. It becomes a problem when each of those bucket series is multiplied by another label.

---

## 4. Labels, Series and Cardinality

A **time series** is one unique combination of metric name and label values. `orders_requests_total{method="GET",status="200"}` and the same metric with `status="500"` are two series. **Cardinality** is how many series exist. Every active series costs memory in the head block, so cardinality, not the number of metric names, decides how big Prometheus needs to be.

![How one label explodes cardinality, from top to bottom. One histogram, orders_request_duration_seconds, with labels route, status and le gives about 300 series per pod. A yellow decision asks: add customer_id? If no, the result is stable and cheap, about 1.8 lakh series in total. If yes, there is one set of series per customer, reaching 21 lakh series in 3 hours, highlighted in yellow. That leads to Prometheus being OOMKilled, with dashboards and alerts gone, shown in black.](../images/openshift-prometheus/1796023609667-721140061.png)

*Labels multiply. A label with unbounded values such as a user or customer ID multiplies every bucket of the histogram.*

| Good label values | Dangerous label values |
|---|---|
| HTTP method: a handful | User ID or customer ID: lakhs |
| Status code class: 2xx, 4xx, 5xx | Full URL with query string |
| Route template: /orders/{id} | Raw path: /orders/88231 |
| Region or zone: a few | Request ID or trace ID: unbounded |

---

## 5. PromQL You Will Use Every Day

These queries work in the console under Observe, Metrics, or against the Thanos Querier API. The metric names come from components every OpenShift cluster runs.

| Question | PromQL |
|---|---|
| Which targets are down? | up == 0 |
| Requests per second by status | sum by (status) (rate(orders_requests_total[5m])) |
| p95 latency | histogram_quantile(0.95, sum by (le) (rate(orders_request_duration_seconds_bucket[5m]))) |
| Top 3 projects by memory | topk(3, sum by (namespace) (container_memory_working_set_bytes{container!=""})) |
| Restarts in the last hour | increase(kube_pod_container_status_restarts_total[1h]) > 0 |
| Has a metric disappeared? | absent(up{job="orders-api"}) |

On Riya's cluster the top 3 memory query in the console returned a table like this; your projects and values will differ.

```plaintext
namespace                            Value
openshift-user-workload-monitoring   16421318656
orders                               9663676416
openshift-monitoring                 7516192768
```

The first row was the clue: the user workload Prometheus itself was the biggest memory user on the cluster. Two rules of thumb keep queries correct. Always wrap counters in `rate()` before summing, because `rate()` handles counter resets after restarts. And for histograms, sum by `le` before calling `histogram_quantile()`, or the buckets from different pods will not combine properly.

---

## 6. Recording Rules

A dashboard that runs a heavy `histogram_quantile()` across 90 services every 30 seconds wastes CPU. A recording rule computes it once a minute and stores the answer as a new, cheap series.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: orders-recording
  namespace: orders
spec:
  groups:
    - name: orders.rules
      interval: 1m
      rules:
        - record: job:orders_requests:rate5m
          expr: sum by (job, status) (rate(orders_requests_total[5m]))
        - record: job:orders_latency_seconds:p95
          expr: histogram_quantile(0.95, sum by (job, le) (rate(orders_request_duration_seconds_bucket[5m])))
```

*Two recording rules. The names follow the level:metric:operation convention.*

Dashboards and alerts then query `job:orders_latency_seconds:p95` directly. On OpenShift these rules live in a PrometheusRule in your own project, and the user workload stack picks them up automatically.

---

## 7. Riya's Cardinality Fire, Fixed Properly

Riya first needed to know which metric was to blame. Prometheus exposes its own TSDB statistics. This script reads them; it passed `shellcheck` and needs `jq` on the laptop.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc exec -n openshift-user-workload-monitoring prometheus-user-workload-0 -c prometheus -- \
  curl -s http://localhost:9090/api/v1/status/tsdb \
  | jq '{series: .data.headStats.numSeries, top: .data.seriesCountByMetricName[:3]}'
```

*tsdb.sh: total series in the head block and the three metric names with the most series.*

```plaintext
{
  "series": 2104311,
  "top": [
    { "name": "orders_request_duration_seconds_bucket", "value": 1488240 },
    { "name": "orders_request_duration_seconds_count", "value": 186030 },
    { "name": "orders_request_duration_seconds_sum", "value": 186030 }
  ]
}
```

The orders histogram alone held about 18.6 lakh series. The emergency fix was to stop storing its buckets while the code change went through review. A drop rule on the ServiceMonitor does that, and a per target `sampleLimit` stops a repeat.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: orders-api
  namespace: orders
spec:
  selector:
    matchLabels:
      app: orders-api
  sampleLimit: 20000
  endpoints:
    - port: web
      path: /metrics
      interval: 30s
      metricRelabelings:
        - action: drop
          sourceLabels: [__name__]
          regex: orders_request_duration_seconds_bucket
```

*Drop the exploding bucket series at scrape time and cap the target at 20,000 samples.*

It may look simpler to drop just the `customer_id` label with `labeldrop`. That is a trap: series that differed only by that label collapse into identical series with different values, and Prometheus rejects them as duplicate samples. Drop the whole metric, then fix the code.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: user-workload-monitoring-config
  namespace: openshift-user-workload-monitoring
data:
  config.yaml: |
    prometheus:
      retention: 7d
      enforcedSampleLimit: 50000
      resources:
        requests:
          memory: 2Gi
```

*user-workload-monitoring-config: a cluster wide cap per target, a memory request and 7 days of retention.*

1. **Find the culprit** with the TSDB status endpoint.
2. **Stop the bleeding** with a metricRelabelings drop rule on the ServiceMonitor.
3. **Fix the code:** remove `customer_id` from the histogram and log it instead, where high cardinality is cheap.
4. **Remove the drop rule** once the new build is live.
5. **Add guard rails:** `enforcedSampleLimit` for every project, `sampleLimit` on busy ServiceMonitors.
6. **Watch Prometheus itself:** alert when `prometheus_tsdb_head_series` grows more than 30% in an hour.

By Saturday night the series count was back to about 1.9 lakh and the pods used 2.4 GiB. When a target crosses a sample limit now, its scrape fails and `up` drops to 0 for that one service, so one team's mistake no longer blinds the other thirteen.

> 💡 **Where high cardinality belongs**
> 
> Metrics answer how many and how fast across the whole system. Questions about one customer or one request belong in logs and traces, which are built for unbounded values. Keeping that split is what keeps Prometheus small and fast.

---

## 8. Common Myths

**✅ Pros**

- Reality: memory depends on the number of series, which labels multiply.
- Reality: counters need rate() or increase(); the raw value only shows uptime.
- Reality: Prometheus is for numeric metrics; logs and traces live elsewhere.
- Reality: local storage is limited by retention; long term needs remote storage.

**❌ Cons**

- Myth: more metric names are what make Prometheus heavy.
- Myth: a counter's current value tells you the request rate.
- Myth: you can put any detail in a label, like a log line.
- Myth: Prometheus keeps metrics forever by default.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| User or request IDs as labels | Series explode and Prometheus runs out of memory | Keep IDs in logs and traces |
| sum() before rate() on counters | Restarts create false drops and spikes | rate() first, then sum by |
| histogram_quantile without sum by le | Wrong or empty quantiles across pods | sum by (le) inside histogram_quantile |
| Averaging summary quantiles across pods | The result is mathematically meaningless | Use histograms when you need to aggregate |
| labeldrop to remove a busy label | Duplicate sample errors and lost data | Drop the whole metric and fix the code |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Pull vs push model? | Prometheus scrapes targets, up shows health, Pushgateway only for short batch jobs |
| Counter vs gauge vs histogram? | Behaviour of each, rate for counters, histogram_quantile for buckets |
| What is cardinality? | Unique label combinations, memory cost, unbounded label examples |
| How does the TSDB store data? | Head block in memory, WAL, two hour blocks, compaction, retention |
| Why recording rules? | Precompute heavy queries for dashboards and alerts |

#### A weak answer and a strong one

> Prometheus collects metrics from apps and shows them in Grafana.

> Prometheus discovers targets, scrapes their /metrics endpoint on an interval and stores each label combination as a time series in its TSDB, with a head block in memory and a write ahead log. Cost follows cardinality, so I keep IDs out of labels. In one incident a customer_id label took our series from 1.8 lakh to 21 lakh; I found it with the TSDB status API, dropped the metric with a relabel rule and added sample limits.

The strong answer explains the mechanism, names the main risk and proves it with a real fix and real numbers.

---

## 11. Try This Today

- **Run Prometheus locally:** `docker run -p 9090:9090 prom/prometheus` starts a server that scrapes itself; open localhost:9090.
- **Instrument an app:** `pip install prometheus-client`, run the app.py above and add it as a scrape target in a small `prometheus.yml`.
- **Practise PromQL:** query `rate(orders_requests_total[1m])` and the p95 histogram query, then restart the app and watch rate() handle the reset.
- **See cardinality:** open `localhost:9090/tsdb-status` and read the top series by metric name.
- **On OpenShift:** in OpenShift Local or the free Developer Sandbox, try the daily queries under Observe, Metrics for your own project.

---

## 12. Key Takeaways

- Prometheus pulls metrics over HTTP, stores labelled time series in its TSDB and answers PromQL.
- On OpenShift the Prometheus Operator turns ServiceMonitors and PrometheusRules into config.
- Use rate() on counters and histogram_quantile() over summed buckets.
- Cardinality decides memory; never put unbounded IDs in labels.
- Recording rules and sample limits keep a shared Prometheus fast and safe.
- Next up is **Alertmanager**, which takes the alerts Prometheus fires and groups, silences and routes them to the right people.
