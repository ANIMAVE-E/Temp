# What is Observability?

*Monitoring & Logging › Observability Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-what-is-observability

Kriti was an SRE at a movie and events ticketing company in Hyderabad. The team was proud of its monitoring: 40 Grafana dashboards, alerts on CPU, memory, error rate and average latency, all of them green. Then a big film opened on a Friday, and the product team noticed checkout conversion had dropped from 62% to 53%. Around 18,000 people had reached the payment page and given up. At ₹450 a booking, that was serious money walking away.

Every dashboard still said things were fine. Average checkout latency was 900 ms and the error rate was 0.4%. Kriti knew users were suffering, but the dashboards could only answer questions somebody had thought of last month. Was it one city? One bank? One app version? The metrics had no way to slice that, and adding new metrics meant a code change and a deploy. It took two days of guesswork to find the cause. In the retro Kriti wrote one line on the whiteboard: "We can see that we are sick, but not why." This lesson is about closing that gap.

![Map of this topic. A black header node reads What is Observability and points to six parts. The core idea, ask new questions. Rich context, high cardinality fields. Versus monitoring, known versus unknown problems. OpenTelemetry, the SDK and Collector. The signals, metrics, logs and traces. And interview questions, what they really ask.](../images/monitoring-logging-what-is-observability/1796025556258-281518339.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Observability Actually Is

> 💡 **In one line**
> 
> Observability is how well you can understand what is happening inside a running system, including problems you never predicted, just by looking at the data it sends out, without shipping new code to ask a new question.

The word comes from control theory. In 1960 the engineer Rudolf Kalman described a system as observable if you can work out its internal state from its external outputs. Software borrowed the idea. Your services are the system, and their outputs are **telemetry**: metrics, logs, traces and sometimes profiles.

Observability is not a tool you buy. It is a property of your system, and you get more of it by sending richer telemetry with more context. A service that only emits "CPU 40%" has low observability. A service that records every checkout with its bank, city, app version, duration and result has high observability, because you can ask almost any question of that data later.

> Monitoring tells you when something is wrong. Observability lets you ask why, even when you have never seen this failure before.

---

## 2. Monitoring vs Observability

People often use the two words as if they mean the same thing. They overlap, but they answer different kinds of problems.

|  | Monitoring | Observability |
|---|---|---|
| Kind of problem | Known unknowns: failures you expected | Unknown unknowns: failures nobody predicted |
| Typical question | Is the error rate above 2%? | Why are only some users on one bank slow? |
| Built from | Predefined metrics, dashboards and alert rules | Rich telemetry with many fields you can slice freely |
| When you add a new question | Usually a code change and a deploy | Usually just a new query |
| Example tools | Prometheus alerts, CloudWatch alarms, Nagios | Grafana with Tempo and Loki, Honeycomb, Datadog, New Relic |

You still need monitoring. Alerts are how you find out something is wrong at 3 AM. Observability is what you use in the next 30 minutes to understand it. Think of monitoring as a subset: the questions you already decided to ask, running all the time.

---

## 3. The Signals and How They Connect

Observability uses the same raw signals you met in the last two topics, plus a few links between them.

- **Metrics:** numbers over time, cheap to store, great for alerts and trends. Example: `http_request_duration_seconds`.
- **Logs:** one record per event with details. Example: "refund failed for order 88123, gateway 429".
- **Traces:** the path of one request through many services, split into timed steps called spans.
- **Profiles:** which functions use CPU and memory, often called the fourth signal. Useful, but newer and optional.

The magic is in the links. A log line carries the `trace_id` of the request that wrote it. A metric can carry an **exemplar**, a sample trace ID that shows one real request behind a spike. So you can move from "latency is high" to "here is one slow request" to "here are its log lines" in three clicks. The next topic, Metrics vs Logs vs Traces, compares the three in depth.

![Telemetry pipeline from top to bottom. Your services, with the OpenTelemetry SDK inside, send data to the OpenTelemetry Collector, highlighted in yellow, which receives OTLP on ports 4317 and 4318. The Collector sends metrics to Prometheus, logs to Loki and traces to Tempo. All three feed Grafana, shown in black, the one place to ask questions.](../images/monitoring-logging-what-is-observability/1796025557137-415452701.png)

*One standard pipeline: instrument once, send everything through a Collector, query it together.*

---

## 4. Context and High Cardinality

**Cardinality** means how many unique values a field can have. `http_method` has low cardinality, maybe 5 values. `user_id` or `order_id` has very high cardinality, millions of values.

Traditional metrics systems like Prometheus store a separate time series for every combination of label values. Put `user_id` on a metric with 2 million users and you create 2 million series, which can slow down or crash Prometheus. So metrics stay low cardinality by design, and that is exactly why Kriti's dashboards could not answer "which bank?"

Traces and structured events do not have that limit. Each span is stored as one record, so you can attach dozens of high cardinality attributes to it. This is the practical heart of observability: record *wide* events with lots of context, then slice them any way you need during an incident.

```python
from opentelemetry import trace

tracer = trace.get_tracer("checkout-api")


def call_psp(bank, amount_inr):
    return {"status": "SUCCESS", "bank": bank, "amount": amount_inr}


def collect_upi_payment(order_id, amount_inr, bank, app_version):
    with tracer.start_as_current_span("upi.collect") as span:
        span.set_attribute("order.id", order_id)
        span.set_attribute("order.amount_inr", amount_inr)
        span.set_attribute("payment.bank", bank)
        span.set_attribute("app.version", app_version)
        result = call_psp(bank, amount_inr)
        span.set_attribute("payment.status", result["status"])
        return result
```

*Adding business context to a span with the OpenTelemetry Python API. Auto instrumentation gives you the span; you add the fields that matter for your product.*

> 💡 **The rule of thumb**
> 
> High cardinality fields like user, order, bank and app version belong on spans and structured logs. Low cardinality fields like service, route and status code are safe as metric labels. Mixing these up is the most common reason observability either fails or gets very expensive.

---

## 5. Instrumenting With OpenTelemetry

**OpenTelemetry**, often shortened to OTel, is a CNCF project that gives you one set of APIs, SDKs and a wire protocol called **OTLP** for metrics, logs and traces. Instrument your code once with OTel, and you can send the data to almost any backend: Grafana, Datadog, New Relic, Elastic, AWS X-Ray, Azure Monitor or Google Cloud Observability. Switching vendors becomes a config change, not a rewrite.

Most teams run an **OpenTelemetry Collector** between the apps and the backends. Apps send OTLP to the Collector on port 4317 (gRPC) or 4318 (HTTP). The Collector batches, filters and forwards everything. Here is a config that sends each signal to the matching Grafana backend:

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318

processors:
  memory_limiter:
    check_interval: 1s
    limit_percentage: 80
    spike_limit_percentage: 25
  batch: {}

exporters:
  otlp/tempo:
    endpoint: tempo:4317
    tls:
      insecure: true
  otlphttp/loki:
    endpoint: http://loki:3100/otlp
  otlphttp/prometheus:
    endpoint: http://prometheus:9090/api/v1/otlp

service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [memory_limiter, batch]
      exporters: [otlp/tempo]
    logs:
      receivers: [otlp]
      processors: [memory_limiter, batch]
      exporters: [otlphttp/loki]
    metrics:
      receivers: [otlp]
      processors: [memory_limiter, batch]
      exporters: [otlphttp/prometheus]
```

*otel-collector.yaml: receive OTLP, protect memory, batch, then send traces to Tempo, logs to Loki and metrics to Prometheus.*

- **receivers:** where data comes in. Here OTLP on both standard ports.
- **processors:** `memory_limiter` stops the Collector from running out of memory under a burst, and `batch` groups data so exports are efficient.
- **exporters:** where data goes. Loki 3 accepts OTLP logs at `/otlp`, and Prometheus accepts OTLP metrics at `/api/v1/otlp` once started with `--web.enable-otlp-receiver`.
- **pipelines:** connect them, one pipeline per signal.

Before deploying, check the file with the Collector's own validator:

```bash
otelcol validate --config=otel-collector.yaml
```

*Use `otelcol-contrib` instead of `otelcol` if you run the contrib distribution.*

---

## 6. Kriti's Slow Checkout, Solved Properly

Over the next month Kriti's team added OpenTelemetry to the checkout, payment and booking services, with bank, city and app version on every payment span. A few weeks later conversion dipped again on a busy Saturday night. This time the investigation followed a clear loop.

![Debugging loop in two rows. Top row, left to right: the symptom, p99 checkout is slow. Break it down by bank and app version, highlighted in yellow. An outlier is found, one bank at 3.8 seconds. Bottom row: open a trace from that group, jump to logs using the same trace_id, highlighted in yellow, and finally, in black, the root cause, a PSP timeout and retries.](../images/monitoring-logging-what-is-observability/1796025557849-837211484.png)

*Observability is a loop: slice, find the odd group, look at real examples, follow the links.*

In Grafana, Kriti ran a TraceQL query against Tempo to find slow payment spans:

```plaintext
{ resource.service.name = "payment-api" && name = "upi.collect" && duration > 2s }
```

*TraceQL, Tempo's query language. The braces select spans that match every condition.*

Grouping the results by `span.payment.bank` showed one bank with a p99 of 3.8 seconds while every other bank stayed under 600 ms. Opening one of those traces showed this, simplified from Grafana's trace view:

```plaintext
Trace 4bf92f3577b34da6a3ce929d0e0e4736           total 3.84s
checkout-api   POST /v1/checkout                      3.84s
  booking-api  POST /v1/seats/hold                    0.07s
  payment-api  upi.collect  payment.bank=BANK_B       3.71s
    psp-client POST /collect  attempt=1  timeout      1.20s
    psp-client POST /collect  attempt=2  timeout      1.20s
    psp-client POST /collect  attempt=3  200 OK       1.24s
```

1. **Alert fired:** p99 checkout latency above 2 seconds for 10 minutes, from a normal Prometheus rule.
2. **Sliced:** grouped slow payment spans by bank and app version. Only one bank stood out.
3. **Example:** one trace showed three PSP attempts, two timing out at 1.2 seconds each.
4. **Logs:** clicking through on the trace_id showed WARNING lines from the PSP client: "read timeout, retrying".
5. **Fix:** the payment service provider confirmed a degraded node for that bank. Kriti's team cut the retry budget, showed users a "try another UPI app" option after 2 seconds, and added an alert on p99 per bank.
6. **Result:** found in 15 minutes instead of two days, and conversion was back above 60% within the hour.

> **Note**
> 
> No new code was shipped during the incident. Every question Kriti asked was answered from data that was already being collected. That is the real test of observability.

---

## 7. Myth vs Reality

**✅ Pros**

- Reality: observability is a property of your system that you build with rich telemetry.
- Reality: monitoring still matters; it is the subset of questions you ask all the time.
- Reality: OpenTelemetry keeps you vendor neutral, so you can switch backends later.
- Reality: context such as bank, user and version matters more than the number of dashboards.

**❌ Cons**

- Myth: observability is a product you can buy and install.
- Myth: observability replaces monitoring, so alerts are old fashioned.
- Myth: you must pick one vendor's agent forever.
- Myth: more dashboards means better observability.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling three separate tools "observability" | Metrics, logs and traces cannot be linked during an incident | Propagate trace_id into logs and use exemplars |
| Putting user_id on Prometheus labels | Millions of series, slow queries, crashes | Keep high cardinality fields on spans and logs |
| Only auto instrumentation | Traces show HTTP calls but not business context | Add attributes like bank, plan or app version |
| Watching only averages | A slow 5% of users hides inside a healthy average | Use percentiles like p95 and p99 and break them down |
| Sending apps straight to a vendor | Changing vendor means changing every service | Send OTLP to a Collector and export from there |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is observability? | Understanding internal state from outputs, answering new questions without new code |
| Monitoring vs observability? | Known unknowns vs unknown unknowns, monitoring as a subset, both needed |
| What is cardinality and why does it matter? | Number of unique values; high cardinality breaks metric labels but suits spans and logs |
| What is OpenTelemetry? | CNCF standard APIs, SDKs, OTLP and the Collector, vendor neutral |
| How do you connect a metric spike to a log line? | Exemplars from metric to trace, then trace_id from trace to logs |

#### A weak answer and a strong one

> Observability means we have monitoring tools like Prometheus and Grafana and we can see dashboards.

> Observability is how well we can understand a system's internal state from its telemetry, especially for failures we did not predict. Monitoring covers known problems with fixed alerts. For observability we instrument with OpenTelemetry, keep high cardinality context like bank or app version on spans, and link metrics, traces and logs with trace IDs. In one incident we found a single slow bank in 15 minutes by slicing p99 latency by bank and opening one trace.

The strong answer defines the term, separates it from monitoring, names the practical pieces and ends with a real outcome that invites follow up questions.

---

## 10. Try This Today

The official OpenTelemetry demo is a free online shop made of many small services, already instrumented and wired to Grafana and Jaeger. You need Docker with about 6 GB of memory available.

```bash
git clone https://github.com/open-telemetry/opentelemetry-demo.git
cd opentelemetry-demo
docker compose up --force-recreate --remove-orphans --detach
```

*Start the demo. The first run downloads many images, so allow 10 to 15 minutes.*

- **Open the shop:** `http://localhost:8080` and place a couple of orders.
- **Explore traces:** open Jaeger at `http://localhost:8080/jaeger/ui/`, pick the checkout service and look at one trace.
- **Break something:** turn on a failure flag such as `paymentFailure` in the feature flag UI at `http://localhost:8080/feature/`.
- **Investigate:** in Grafana at `http://localhost:8080/grafana/`, find which service is failing and which attribute the failing spans share, without reading the code.

---

## 11. Key Takeaways

- Observability is how well you can understand a system from its telemetry, including problems you never predicted.
- Monitoring answers known questions with fixed alerts; observability lets you ask new questions without shipping code.
- High cardinality context like bank, user or app version belongs on spans and structured logs, not on metric labels.
- OpenTelemetry and its Collector let you instrument once and send metrics, logs and traces to any backend.
- Trace IDs and exemplars link the signals, so you move from a spike to a real request to its log lines.
- Next up is **Metrics vs Logs vs Traces**, which compares the three signals side by side and shows when to reach for each one.
