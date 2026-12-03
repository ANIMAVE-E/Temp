# Metrics

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-metrics

Harsh was an SRE at an edtech company in Pune that ran online mock tests for JEE students. Every Sunday at 10 AM, about 9,000 students logged in within the same five minutes. The login service ran on six EC2 servers, and the only monitoring was the default CloudWatch board: CPU, network in, network out. On one Sunday in October the board looked perfect. CPU sat at 35%, nothing was red, and yet the support inbox started filling up with "OTP not received" messages.

The SMS provider that sent login OTPs had started timing out on about one request in five. The servers were healthy, so nothing on the board moved. Harsh spent 50 minutes jumping between six servers and grepping roughly 30 GB of logs to answer one simple question: how many logins are failing right now? By the time the team switched to a backup SMS provider, around 1,600 students had missed the start, the test had to be rerun the next Sunday, and support closed 2,300 tickets that week. In the review, the head of engineering asked a question nobody could answer: "What was our login success rate at 10:05?"

![Map of this topic. A black header node labelled Metrics points to a dashed box with six parts. Yellow: what a metric is, a name, labels and a value. Yellow: instrument an app with a few Python lines. White: metrics versus logs, numbers versus events. White: Harsh's exam day, failures nobody counted. White: where they come from, apps, exporters and cloud. Grey: interview questions, what they really ask.](../images/monitoring-logging-metrics/1796025486844-365828913.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Metric Actually Is

> 💡 **In one line**
> 
> A metric is a number that describes some part of a system, measured again and again over time and tagged with labels, so you can graph it, compare it and alert on it cheaply.

Every metric sample has four parts. A **name** that says what is measured, such as `http_requests_total`. A set of **labels**, which are key value pairs like `route="/login"` and `status="500"`. A **value**, which is always a number. And a **timestamp**, which says when the number was read.

```plaintext
http_requests_total{route="/login", status="500"}  1874  @ 10:05:15
```

*Name, labels, value and the time the sample was taken. This is the shape of almost every metric you will see in this course.*

Because a metric is just a number, it is tiny. Storing one sample costs a couple of bytes after compression, so you can keep millions of them and still answer questions like "what was the error rate at 10:05" in under a second. Logs tell you *what happened* to one request. Metrics tell you *how much* and *how often* across all of them.

> If you cannot put a number on it, you cannot alert on it.

---

## 2. Metrics vs Logs: Numbers Versus Events

Harsh had logs for every single login. The problem was that logs are the wrong tool for counting at speed. Here is how the two compare.

|  | Metrics | Logs |
|---|---|---|
| What one entry is | A number at a point in time | A text or JSON record of one event |
| Size per day for 9,000 logins a minute | Well under 1 MB for a handful of series | Over 10 GB of text |
| Best question | How many, how fast, how full | What exactly happened to this request |
| Query speed over a week | Milliseconds to seconds | Minutes, sometimes longer |
| Alerting | Natural fit, compare a number to a threshold | Possible, but slower and costlier |
| Typical tools | Prometheus, CloudWatch Metrics, Datadog | Loki, Elasticsearch, CloudWatch Logs |

You need both. Metrics raise the alarm and show the shape of the problem. Logs and traces then explain the cause. The mistake Harsh's team made was having only logs for the application and only CPU metrics for the servers, so the one number that mattered did not exist anywhere.

---

## 3. The Anatomy of a Metric Endpoint

The most common format today is the Prometheus text exposition format, which OpenMetrics also builds on. An application or exporter serves it over plain HTTP, usually at `/metrics`. Here is a small sample from a login service, with three different metric types side by side.

```plaintext
# HELP auth_logins_total Login attempts by result
# TYPE auth_logins_total counter
auth_logins_total{result="success"} 41237.0
auth_logins_total{result="otp_timeout"} 1874.0
# HELP auth_active_sessions Sessions currently logged in
# TYPE auth_active_sessions gauge
auth_active_sessions 8412.0
# HELP auth_otp_send_seconds Time taken to send an OTP
# TYPE auth_otp_send_seconds histogram
auth_otp_send_seconds_bucket{le="0.5"} 39012.0
auth_otp_send_seconds_bucket{le="2.0"} 41102.0
auth_otp_send_seconds_bucket{le="+Inf"} 43111.0
auth_otp_send_seconds_count 43111.0
auth_otp_send_seconds_sum 31877.4
```

- **# HELP:** a human description. Write it for the engineer reading a dashboard at 3 AM.
- **# TYPE:** tells the monitoring system which of the four types this metric is.
- **Sample lines:** the metric name, labels in curly braces and the current value. Prometheus adds the timestamp when it scrapes.

#### The four metric types

| Type | Goes | Example | You usually query it with |
|---|---|---|---|
| Counter | Only up, resets to 0 on restart | auth_logins_total | rate(), increase() |
| Gauge | Up and down | auth_active_sessions | The raw value, avg_over_time() |
| Histogram | Counts values into buckets | auth_otp_send_seconds | histogram_quantile() |
| Summary | Quantiles worked out inside the app | rpc_duration_seconds | The quantile labels directly |

Each of these gets its own topic later in this module. For now, remember that the type decides which questions the metric can answer.

---

## 4. Where Metrics Come From

Metrics reach your dashboards from three main places.

- **Your own code:** a client library such as `prometheus_client` for Python or Micrometer for Java keeps counters and gauges in memory and serves them at `/metrics`.
- **Exporters:** small programs that read a system and translate it into metrics. `node_exporter` exposes Linux CPU, memory and disk on port 9100. There are exporters for MySQL, Redis, nginx and many more.
- **Cloud providers:** AWS CloudWatch, Azure Monitor and Google Cloud Monitoring collect metrics for managed services like load balancers and databases without any agent.

![How a metric travels, in two rows. Top row from left to right: an app or exporter keeps numbers in memory, it serves /metrics as plain text over HTTP, and Prometheus scrapes it every 15 seconds, highlighted in yellow. Bottom row from left to right: the TSDB stores each series, PromQL with rate, sum and ratios reads it, highlighted in yellow, and the result becomes a dashboard or alert in Grafana or Alertmanager, shown in black.](../images/monitoring-logging-metrics/1796025487830-300359221.png)

*Prometheus pulls numbers from many endpoints, stores them as time series and answers queries for dashboards and alerts.*

This is the **pull model**: Prometheus visits each target on a schedule. CloudWatch and tools like StatsD mostly use a **push model**, where the app sends numbers out. Both work. Pull makes it easy to see when a target is down, because the scrape itself fails.

A minimal Prometheus scrape configuration for the login servers and their node exporters looks like this.

```yaml
global:
  scrape_interval: 15s
scrape_configs:
  - job_name: auth-service
    static_configs:
      - targets:
          - 10.0.4.11:8000
          - 10.0.4.12:8000
  - job_name: node
    static_configs:
      - targets:
          - 10.0.4.11:9100
          - 10.0.4.12:9100
```

*prometheus.yml: scrape the app on port 8000 and node_exporter on port 9100 every 15 seconds.*

You can look at any endpoint yourself with curl. On an Ubuntu 24.04 server running node_exporter the output looks like this; your numbers will differ.

```bash
curl -s localhost:9100/metrics | grep -E '^node_(load1|memory_MemAvailable_bytes) '
```

```plaintext
node_load1 0.42
node_memory_MemAvailable_bytes 2.861629440e+09
```

---

## 5. Instrumenting Your Own App

Server metrics would never have shown Harsh's problem. The OTP failures lived inside the application, so the application had to count them. With the official Python client this takes a few lines.

```python
import random
import time

from prometheus_client import Counter, Gauge, Histogram, start_http_server

LOGINS = Counter("auth_logins_total", "Login attempts by result", ["result"])
ACTIVE = Gauge("auth_active_sessions", "Sessions currently logged in")
OTP_TIME = Histogram(
    "auth_otp_send_seconds",
    "Time taken to send an OTP",
    buckets=[0.1, 0.5, 1, 2, 5],
)


def send_otp():
    with OTP_TIME.time():
        delay = random.uniform(0.05, 3.0)
        time.sleep(delay)
        return delay < 2.0


def login():
    if send_otp():
        LOGINS.labels(result="success").inc()
        ACTIVE.inc()
    else:
        LOGINS.labels(result="otp_timeout").inc()


if __name__ == "__main__":
    start_http_server(8000)
    while True:
        login()
```

*auth_metrics.py: a counter with a result label, a gauge for sessions and a histogram for OTP send time.*

- **Counter(..., ["result"]):** declares a counter with one label. Each label value becomes its own series.
- **.labels(result="success").inc():** adds one to the success series.
- **Gauge.inc():** moves the session count up. A logout handler would call `dec()`.
- **Histogram.time():** measures how long the block took and drops it into a bucket.
- **start_http_server(8000):** serves everything at `http://localhost:8000/metrics`.

Install the library with `pip install prometheus-client`, run the script, then check it from a second terminal.

```bash
curl -s localhost:8000/metrics | grep '^auth_logins_total'
```

```plaintext
auth_logins_total{result="success"} 26.0
auth_logins_total{result="otp_timeout"} 13.0
```

*After about a minute on a laptop. The client also exposes process and Python runtime metrics by default.*

With that one counter in place, the question from the review becomes a single PromQL query: the share of logins that failed over the last five minutes.

```plaintext
sum(rate(auth_logins_total{result!="success"}[5m]))
/
sum(rate(auth_logins_total[5m]))
```

*Failure ratio. 0.18 means 18% of login attempts failed.*

---

## 6. Naming and Labels Without Regret

Good names make metrics easy to find.

- Use `snake_case` and start with the app or domain, like `auth_` or `payments_`.
- Use base units in the name: `_seconds`, `_bytes`, never milliseconds or megabytes.
- End counters with `_total`.
- Put things that vary, like route or status, in labels, not in the name. Use `http_requests_total{status="500"}`, not `http_500_errors`.

Labels are powerful, but every unique combination of label values creates a separate **time series** that Prometheus must keep in memory. This is called **cardinality**, and it is the most expensive mistake in metrics.

![Cardinality from top to bottom. A yellow node: one metric name, http_requests_total. It leads to a white node: bounded labels, 3 methods times 20 routes times 5 status codes. From there one branch goes to a black node: 300 time series, cheap and fast to query. The other branch goes to a white node: add a user_id label for 2 lakh students, which leads to a grey node: 60 million series, Prometheus out of memory.](../images/monitoring-logging-metrics/1796025488475-480623294.png)

*Every label value multiplies the series count. Keep labels to small, known sets.*

> **Note**
> 
> Never put user IDs, email addresses, order IDs, full URLs or timestamps in labels. Those belong in logs and traces. A label should have a small set of values you could list on one screen.

---

## 7. Harsh's Exam Morning, Replayed Properly

After the review, Harsh's team spent one sprint on metrics. Here is what they did, step by step.

1. **Pick the questions first:** login success rate, OTP send time and active sessions.
2. **Instrument the code:** add `auth_logins_total{result}`, `auth_otp_send_seconds` and `auth_active_sessions`.
3. **Expose and scrape:** serve `/metrics` on port 8000 and add the six servers to `prometheus.yml`.
4. **Add node_exporter:** so CPU, memory and disk sit next to the app numbers.
5. **Build one Grafana panel:** the failure ratio query from section 5, with a line at 5%.
6. **Alert on it:** page the on call engineer if the failure ratio stays above 5% for 3 minutes.

Two months later, on another Sunday, the same SMS provider slowed down at 10:03. The failure ratio crossed 5% and the alert fired at 10:06. Harsh opened the dashboard, saw `auth_otp_send_seconds` climbing while CPU stayed flat, and switched to the backup provider by 10:10. About 140 students had to retry once. Nobody missed the test.

> 💡 **What changed**
> 
> The servers, the SMS provider and the traffic were all the same. What changed was that the one number that mattered, login success rate, now existed as a metric. You cannot watch what you never measure.

---

## 8. Common Myths

**✅ Pros**

- Reality: server metrics like CPU often stay calm while users are failing. Application metrics catch it.
- Reality: a few well chosen metrics beat thousands that nobody reads.
- Reality: metrics and logs answer different questions, and good teams use both.
- Reality: a counter, a gauge and a histogram take a few lines with a client library.

**❌ Cons**

- Myth: if CPU and memory look fine, the service is fine.
- Myth: more metrics always means better monitoring.
- Myth: with good logs you do not need metrics.
- Myth: adding metrics needs a big platform project.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Monitoring only CPU and memory | User facing failures stay invisible | Instrument success, errors and latency in the app |
| User or order IDs in labels | Millions of series, Prometheus memory explodes | Keep IDs in logs; labels need small fixed sets |
| Milliseconds in one metric, seconds in another | Wrong graphs and confusing alerts | Always use base units like _seconds and _bytes |
| Graphing a raw counter | A line that only climbs and means little | Wrap counters in rate() or increase() |
| Encoding values in the name | http_500_errors, http_404_errors cannot be summed | One name with a status label |

---

## 10. Interview Questions on This Topic

Metrics questions come up in nearly every SRE and DevOps interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| What is a metric? | A numeric measurement over time with a name, labels, value and timestamp |
| Metrics vs logs? | Metrics are cheap aggregates for alerting; logs are detailed per event records |
| What are the four Prometheus metric types? | Counter, gauge, histogram, summary and when each fits |
| What is cardinality and why does it matter? | Each label combination is a series; unbounded labels exhaust memory |
| Pull vs push? | Prometheus scrapes targets; push suits short jobs and some cloud agents |

#### A weak answer and a strong one

> Metrics are graphs that show CPU and memory usage of servers so we know if they are working.

> A metric is a number measured over time, with a name and labels, like auth_logins_total split by result. They are cheap to store, so they are what we alert on, while logs explain individual events. I would instrument the app with a counter, a histogram for latency and a gauge for current levels, keep labels low cardinality, and alert on a failure ratio rather than on CPU.

The strong answer gives a concrete example, separates metrics from logs and mentions cardinality, which shows real experience.

---

## 11. Try This Today

Build Harsh's setup on your own laptop in about 30 minutes, all free.

- **Step 1:** save the Python script from section 5 as `auth_metrics.py`, run `pip install prometheus-client`, then `python3 auth_metrics.py`.
- **Step 2:** open `http://localhost:8000/metrics` in a browser and find the HELP and TYPE lines for each metric.
- **Step 3:** write a `prometheus.yml` like the one in section 4 with the single target `host.docker.internal:8000`, then run `docker run -p 9090:9090 -v "$PWD/prometheus.yml:/etc/prometheus/prometheus.yml" prom/prometheus`.
- **Step 4:** in the Prometheus UI at port 9090, run the failure ratio query. It should settle near 0.34, because about a third of the fake OTP sends in the script take longer than 2 seconds.

---

## 12. Key Takeaways

- A metric is a number over time with a name, labels, a value and a timestamp.
- Metrics are cheap to store and fast to query, which makes them the right base for alerts.
- Application metrics catch user facing failures that CPU and memory graphs miss.
- Use base units, _total for counters and labels with small, known value sets.
- Every label combination is a separate series, so cardinality is the cost to watch.
- Next up is **Time-Series Data**, which explains how these samples are stored, indexed and compressed over time.
