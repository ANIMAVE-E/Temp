# Metrics vs Logs vs Traces

*Monitoring & Logging › Observability Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-metrics-vs-logs-vs-traces

Ved was the only DevOps engineer at a test prep edtech company in Noida. The platform served about 3 lakh students, with a mock test results API that took around 2,000 requests a second on result days. The team had one simple rule for visibility: log everything. Every request wrote four or five log lines, and every dashboard in Kibana was built by counting those lines.

It worked until it did not. The log cluster was taking in about 1.2 TB a day and the bill had crossed ₹9 lakh a month. The "error rate" dashboard took nearly 4 minutes to load because it scanned millions of lines each time. On the JEE mock result evening, students waited 20 seconds for scores, and the alert built on log counts fired 11 minutes late. Even then nobody could tell which of the six services was slow. The CTO asked Ved a fair question: "We are paying this much for logs, so why are we still blind?" The answer was that the team was using one signal for three different jobs.

![Map of this topic. A black header node reads Metrics vs Logs vs Traces and points to six parts. The three signals, numbers, events and journeys. Cost of each, GB per day and sampling. What they look like, real formats. Choosing one, matching the signal to the question. Same question three ways, PromQL, LogQL and TraceQL. And interview questions, what they really ask.](../images/monitoring-logging-metrics-vs-logs-vs-traces/1796025727331-288838886.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Three Signals in Plain Words

> 💡 **In one line**
> 
> Metrics are numbers measured over time that tell you how much and how often, logs are records of individual events that tell you what happened, and traces follow one request across services to tell you where the time went.

- **Metrics:** a counter of requests, a gauge of memory, a histogram of latency. Each is a name, some labels and a number sampled every few seconds.
- **Logs:** one record per event, ideally structured JSON, with a timestamp, level, message and context such as order or user IDs.
- **Traces:** a tree of **spans** for a single request. Each span is one timed step, such as an HTTP call or a SQL query, and all spans share one `trace_id`.

In the last topic you saw that observability comes from combining these signals. This topic is about the differences: what each one costs, what it can answer, and how to pick the right one for a question.

> Metrics tell you that you have a problem. Traces tell you where it is. Logs tell you why.

---

## 2. What Each One Looks Like

#### A metric

Applications usually expose metrics over HTTP in the Prometheus text format, and Prometheus scrapes them every 15 to 60 seconds.

```bash
curl -s http://localhost:8000/metrics | grep '^http_requests_total'
```

*Read the app's metrics endpoint directly. The port depends on your app.*

```plaintext
http_requests_total{method="POST",route="/api/results",status="200"} 1849302
http_requests_total{method="POST",route="/api/results",status="500"} 412
http_requests_total{method="GET",route="/api/login",status="200"} 920114
```

*Each line is one time series: a name, labels and a running total. Your numbers will differ.*

#### A log line

```plaintext
{"ts":"2026-11-30T14:34:14.431Z","level":"WARNING","service":"results-api","msg":"slow query","trace_id":"5b8efff798038103d269b633813fc60c","exam_id":"JEE-MOCK-12","duration_ms":2313,"rows_scanned":4180233}
```

*One event with all of its details, including the trace_id that links it to a trace.*

#### A span

```json
{
  "traceId": "5b8efff798038103d269b633813fc60c",
  "spanId": "eee19b7ec3c1b174",
  "parentSpanId": "6f2a9c1d0b3e4a57",
  "name": "SELECT results",
  "startTimeUnixNano": "1796049252118000000",
  "endTimeUnixNano": "1796049254431000000",
  "attributes": {
    "service.name": "results-api",
    "db.system": "postgresql",
    "exam.id": "JEE-MOCK-12"
  },
  "status": { "code": "STATUS_CODE_OK" }
}
```

*One span, simplified. Real OTLP JSON wraps each attribute in key and value objects, but the fields are the same.*

The span's start and end times give its duration, 2.313 seconds here, and `parentSpanId` places it inside the larger request. Put all the spans with this `traceId` together and you get the waterfall view you saw in the observability topic.

---

## 3. Side by Side

|  | Metrics | Logs | Traces |
|---|---|---|---|
| Unit of data | Number per time series per scrape | One record per event | One tree of spans per request |
| Best question | Is it broken, and how much? | What exactly happened in this case? | Which service or step was slow? |
| Cost grows with | Number of unique series | Number of events and their size | Requests times spans per request |
| High cardinality fields | Dangerous on labels | Fine | Fine as span attributes |
| Typical retention | Months to a year | Days to weeks hot, longer archived | Days, usually sampled |
| Alerting | Best fit, fast and cheap | Possible, slower and costlier | Rarely used directly |
| Common tools | Prometheus, CloudWatch metrics | Loki, OpenSearch, CloudWatch Logs | Tempo, Jaeger, AWS X-Ray |
| Query language | PromQL | LogQL, KQL, Lucene | TraceQL |

---

## 4. Asking the Same Question Three Ways

Take one question: "Is the results API slow right now, and why?" Each signal answers a different part of it.

```plaintext
histogram_quantile(0.99, sum by (le, route) (rate(http_request_duration_seconds_bucket[5m])))
```

*PromQL: the p99 latency per route over the last 5 minutes. This is the alert and the dashboard.*

```plaintext
{route="/api/results"}  2.41
{route="/api/login"}    0.18
{route="/api/tests"}    0.33
```

*What Grafana's Explore view returns, in seconds. Only one route is slow.*

```plaintext
{ resource.service.name = "results-api" && duration > 2s }
```

*TraceQL in Tempo: show me real requests that took more than 2 seconds.*

```plaintext
{app="results-api"} | json | trace_id="5b8efff798038103d269b633813fc60c"
```

*LogQL in Loki: every log line written for that one slow request.*

Notice the order. The metric is cheap enough to evaluate every 15 seconds for every route, so it finds the problem. The trace narrows it to one step. The log explains the step. Trying to do all three with logs alone, as Ved's team did, means scanning terabytes for a question a metric answers in milliseconds.

---

## 5. What Each Signal Costs

Here is rough math for one service at 2,000 requests a second. Sizes are typical estimates, not exact numbers, but the shape of the result is what matters.

| Signal | Per request | Per day at 2,000 req/s | How to control it |
|---|---|---|---|
| Metrics, 5,000 series every 15s | Nothing extra per request | About 50 MB after compression | Limit labels, drop unused series |
| Logs, one 400 byte line | 400 bytes | About 69 GB | One line per event, INFO by default |
| Logs, five lines like Ved's | 2 KB | About 345 GB | Remove duplicate and debug lines |
| Traces, 8 spans of 1 KB, all kept | 8 KB | About 1.4 TB | Sampling |
| Traces, 10% sampled plus errors | About 0.8 KB on average | About 140 GB | Tail sampling rules |

Metrics cost depends on how many series exist, not how much traffic you get, so they stay cheap as traffic grows. Logs and traces grow with every request. That is why traces are almost always **sampled**. With *tail sampling* the OpenTelemetry Collector waits until a trace is complete, then decides to keep it. You can keep every error and every slow trace and only a slice of the boring ones:

```yaml
processors:
  tail_sampling:
    decision_wait: 10s
    policies:
      - name: keep-errors
        type: status_code
        status_code:
          status_codes: [ERROR]
      - name: keep-slow
        type: latency
        latency:
          threshold_ms: 2000
      - name: sample-the-rest
        type: probabilistic
        probabilistic:
          sampling_percentage: 10
```

*The tail_sampling processor from the OpenTelemetry Collector contrib distribution. A trace is kept if any policy matches.*

> 💡 **Spend where the questions are**
> 
> A useful split for a busy service: metrics for everything you alert on, logs at INFO for real events, and traces sampled with every error and slow request kept. You pay for detail only where you will actually look.

---

## 6. Choosing the Right Signal

Before adding any telemetry, ask which question it will answer. This small decision tree covers most cases.

![Decision tree from top to bottom. A black node asks what do you need to know. It branches to three white nodes: is it broken and how much, for alerts and trends; what happened here, one event and its details; and where did time go, across services. These lead to three yellow answers: metrics with Prometheus and PromQL, logs with Loki and LogQL, and traces with Tempo and TraceQL.](../images/monitoring-logging-metrics-vs-logs-vs-traces/1796025728213-814163191.png)

*Match the signal to the question, not the other way round.*

| Situation | Reach for | Why |
|---|---|---|
| Page someone when errors pass 2% | Metric | Cheap to evaluate every few seconds |
| Capacity planning for next Diwali | Metric | Long retention, small size |
| A customer says payment 88123 failed | Log | Needs that exact event and its details |
| Audit who changed a setting | Log | A record of each action is required |
| One page is slow but no service looks busy | Trace | Shows which hop is eating the time |
| A new microservice added 300 ms somewhere | Trace | Compares span durations across services |

---

## 7. Ved's Result Day, Solved Properly

Ved spent a month splitting the work across the three signals. The next big result evening went differently.

![Incident flow in two rows. Top row, left to right: a metric alert, p99 above 2 seconds, highlighted in yellow. A dashboard shows only /api/results is slow. An exemplar gives one slow trace. Bottom row: the slow span is a SQL query taking 2.3 seconds. Logs searched by trace_id, highlighted in yellow, show a full table scan. Finally, in black, fixed: an index was added and p99 dropped to 0.4 seconds.](../images/monitoring-logging-metrics-vs-logs-vs-traces/1796025729043-99890768.png)

*Metric to trace to log: each hop is one click when the signals are linked.*

1. **Metrics for alerts:** the results API exposed request counters and a latency histogram, and Prometheus alerted when p99 stayed above 2 seconds for 3 minutes. The alert fired in about 3 minutes instead of 11.
2. **Dashboards on metrics:** the error rate panel moved from counting log lines to PromQL and now loaded in 2 seconds.
3. **Fewer, better logs:** one structured line per request at INFO plus warnings and errors, each with a `trace_id`. Volume fell from 1.2 TB to about 180 GB a day.
4. **Sampled traces:** OpenTelemetry on all six services with tail sampling, keeping every error and every trace over 2 seconds.
5. **The incident:** the alert pointed to `/api/results`, an exemplar opened a slow trace, the slow span was a SQL query, and its log line showed 4.1 million rows scanned. A missing index on `exam_id` was the cause.
6. **The result:** fixed in 25 minutes, p99 back to 0.4 seconds, and the monthly bill dropped from ₹9 lakh to about ₹3 lakh.

> **Note**
> 
> Ved did not add more data. Ved put each kind of data where it was cheapest and most useful, and linked them with trace IDs.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: each signal answers a different question, and mature teams use all three.
- Reality: alerts on metrics are faster and far cheaper than alerts built on log counts.
- Reality: sampled traces with every error and slow request kept are enough for most debugging.
- Reality: linking signals with trace IDs matters more than collecting more of any one signal.

**❌ Cons**

- Myth: logs can do everything, so metrics and traces are optional extras.
- Myth: counting log lines is a fine way to build every dashboard.
- Myth: if you do not store 100% of traces, tracing is useless.
- Myth: the team with the most telemetry data sees the most.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building dashboards from log counts | Slow panels, late alerts, huge bills | Expose counters and histograms and query them with PromQL |
| Putting order_id on a metric label | Series explode and Prometheus slows down | Keep IDs on logs and span attributes |
| Logs without trace_id | No way to jump from a trace to its logs | Inject trace_id into every log line |
| Keeping 100% of traces | Storage grows faster than traffic | Use tail sampling that keeps errors and slow traces |
| Alerting on averages | A slow 1% of users is hidden | Alert on p95 or p99 from histograms |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain metrics, logs and traces. | Numbers over time, individual events, one request's path through spans |
| Which one would you alert on and why? | Metrics, because they are cheap, fast to evaluate and aggregate well |
| Why are traces sampled? | Cost grows with requests times spans; tail sampling keeps errors and slow traces |
| Why not put user IDs in metric labels? | Each unique value is a new series, so cardinality explodes |
| How do you move between the signals? | Exemplars from metrics to traces, trace_id from traces to logs |

#### A weak answer and a strong one

> Metrics are for monitoring, logs are for errors and traces are for tracing requests.

> Metrics are cheap numbers over time, so I alert and build dashboards on them, for example p99 latency from a Prometheus histogram. Logs are structured records of individual events that explain what happened, and each line carries a trace_id. Traces show one request's path as spans, so I can see which service or query was slow, and I keep them affordable with tail sampling that keeps every error. In an incident I go metric, then trace, then logs.

The strong answer explains what each signal is for, how cost is controlled and how they are used together in a real workflow.

---

## 11. Try This Today

Use the free Grafana Play demo or the OpenTelemetry demo from the previous topic. Both cost nothing.

- **Metric:** write a PromQL query for request rate per service, for example `sum by (service_name) (rate(traces_span_metrics_calls_total[5m]))` in the OpenTelemetry demo's Grafana. Metric names vary by setup, so browse the metric list first.
- **Trace:** find one trace slower than 1 second and note which span took the most time.
- **Log:** copy that trace's ID and search the logs for it.
- **Estimate:** count how many log lines one request writes in an app you know, multiply by its daily requests and line size, and work out the GB per day.

---

## 12. Key Takeaways

- Metrics answer how much and how often, logs answer what happened, and traces answer where the time went.
- Metrics cost scales with series count, while logs and traces scale with traffic, so alert on metrics.
- Keep high cardinality IDs on logs and spans, never on metric labels.
- Sample traces with tail sampling so every error and slow request is kept.
- Link the signals with exemplars and trace IDs, and debug in the order metric, trace, log.
- Next up is **Why Monitoring is Important**, which shows what monitoring protects in real money, users and sleep, and how to decide what deserves an alert.
