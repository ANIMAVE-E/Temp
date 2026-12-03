# The Three Pillars of Observability

*Monitoring & Logging › Observability Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-the-three-pillars-of-observability

Aryan worked on the platform team of a travel booking company in Gurugram. The product ran as 18 microservices on Amazon EKS, and a booking passed through at least six of them before the customer saw a confirmation. The team had Prometheus metrics for every service and shipped about 40 GB of logs a day to a central store. On paper, they were well covered.

Then complaints started: the payment page sometimes took 9 seconds to load. The metrics confirmed it. About 4% of payment requests in the evening were very slow, and p99 latency had jumped from 1.2 seconds to 8.7 seconds. But the metrics could not say *which* service was slow, and the logs had no common request ID, so Aryan spent three days grepping six services by timestamp, trying to stitch one booking's journey together by hand. Meanwhile the drop off on the payment page cost an estimated ₹6 lakh in lost bookings.

Aryan had two of the three pillars and nothing joining them. This lesson is about all three, and about the glue that makes them useful together.

![Map of this topic. A black header node says The Three Pillars of Observability and points to a dashed box with six parts in two rows. Top row: metrics, the alarm bell, in yellow; logs, the detailed record, in white; traces, one request's path, in white. Bottom row: linking the pillars, trace IDs everywhere, in yellow; OpenTelemetry, one standard for all, in white; interview questions, what they really ask, in grey.](../images/monitoring-logging-the-three-pillars-of-observability/1796023744853-565304374.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Three Pillars Are

> 💡 **In one line**
> 
> The three pillars of observability are metrics, logs and traces, three kinds of telemetry that together let you notice a problem, follow a single request through your system and read exactly what happened at each step.

You met the differences between metrics, logs and traces in an earlier topic. The idea of **pillars** adds something important: each one answers a different question, and none of them is enough alone.

| Pillar | Question it answers | Typical shape | Common tools |
|---|---|---|---|
| Metrics | Is something wrong, and how big is it? | Numbers over time with labels | Prometheus, CloudWatch, Azure Monitor Metrics |
| Logs | What exactly happened at this moment? | Timestamped events, ideally JSON | Loki, Elasticsearch, OpenSearch, CloudWatch Logs |
| Traces | Where did this one request spend its time? | A tree of timed spans across services | Tempo, Jaeger, AWS X-Ray, Zipkin |

> Metrics tell you that something is wrong. Traces tell you where. Logs tell you why.

---

## 2. Metrics: The Alarm Bell

Metrics are cheap to store because they are just numbers. A counter of requests costs the same whether you serve ten or ten million. That makes metrics ideal for dashboards and alerts. Latency is usually recorded as a **histogram**, a set of buckets that count how many requests finished under each time limit.

```plaintext
http_server_request_duration_seconds_bucket{http_route="/payment",le="0.5"} 9412
http_server_request_duration_seconds_bucket{http_route="/payment",le="1"} 9870
http_server_request_duration_seconds_bucket{http_route="/payment",le="5"} 9921
http_server_request_duration_seconds_bucket{http_route="/payment",le="10"} 10284
http_server_request_duration_seconds_bucket{http_route="/payment",le="+Inf"} 10290
```

*Part of the payment service's /metrics page. Each bucket counts requests that finished within le seconds.*

Out of 10,290 requests, 9,870 finished within a second, but 363 took between 5 and 10 seconds. To turn buckets into a p99 number, use PromQL:

```plaintext
histogram_quantile(0.99,
  sum by (le) (rate(http_server_request_duration_seconds_bucket{http_route="/payment"}[5m])))
```

*Run in the Prometheus or Grafana query box. It estimates the latency that 99% of payment requests stayed under.*

```plaintext
{}  8.66
```

The result, in seconds, from the Prometheus table view, matches what Aryan saw. The metric is loud and clear. What it cannot do is point at one slow request, because metrics are aggregates by design. Adding a label per booking ID would create millions of series and break Prometheus.

---

## 3. Logs: The Detailed Record

Logs hold the detail metrics throw away: the booking ID, the error message, the partner response code. They are only useful if you can find the right lines. That means **structured logs** in JSON, with the same field names in every service, and a **trace_id** field on every line.

```json
{"time":"2026-11-14T19:32:08.412Z","level":"WARN","service":"fraud-check","trace_id":"4bf92f3577b34da6a3ce929d0e0e4736","span_id":"00f067aa0ba902b7","msg":"risk partner slow, retrying","attempt":1,"duration_ms":4211,"booking_id":"BK-88213"}
```

*One log line from the fraud check service. The trace_id is the same one every service logs for this request.*

With a trace ID in every line, finding one booking's whole story is a single query. On a single machine, `jq` does it:

```bash
jq -c 'select(.trace_id == "4bf92f3577b34da6a3ce929d0e0e4736") | {service, msg, duration_ms}' fraud-check.log
```

```plaintext
{"service":"fraud-check","msg":"risk partner slow, retrying","duration_ms":4211}
{"service":"fraud-check","msg":"risk partner responded","duration_ms":4174}
```

In Grafana Loki the same search runs across every service at once with LogQL: `{service_name="fraud-check"} | json | trace_id="4bf92f3577b34da6a3ce929d0e0e4736"`. Before Aryan's team added trace IDs, this step was three days of guessing by timestamp.

---

## 4. Traces: One Request's Path

A **trace** is the full journey of one request. It is made of **spans**, one for each unit of work, each with a start time, a duration and a parent. Services pass the trace context along in an HTTP header defined by the W3C Trace Context standard:

```plaintext
traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01
```

*Version 00, a 32 hex character trace ID, a 16 hex character parent span ID, and flags 01 meaning sampled.*

Put the spans together and you get a waterfall. This is what Aryan's slow payment looked like once tracing was on, as shown in a trace viewer such as Grafana Tempo or Jaeger:

```plaintext
POST /payment                         payment-api    8.61 s
  GET /bookings/BK-88213              booking-svc    0.04 s
  POST /score                         fraud-check    8.42 s
    POST risk-partner /v2/score       http client    4.21 s  (timeout, retry)
    POST risk-partner /v2/score       http client    4.17 s
  INSERT payments                     postgres       0.01 s
```

One look says everything: the fraud check called an outside risk scoring partner, waited about 4 seconds for a timeout, retried, and waited again. No metric dashboard and no single service's logs could have shown that chain.

> **Note**
> 
> Tracing every request can be expensive at high traffic. Most teams **sample**, for example keeping 10% of normal traces but every trace that has an error or is slower than 2 seconds. Keeping traces based on what happened in them is called tail sampling.

---

## 5. Linking the Pillars Together

The pillars become powerful when you can jump from one to the next without searching. Three links make this work:

- **Trace ID in every log line:** so a trace jumps to its logs, and a log line jumps to its trace.
- **Exemplars on metrics:** a histogram sample can carry the trace ID of one real request. Prometheus stores exemplars when started with `--enable-feature=exemplar-storage`, and Grafana draws them as dots on a latency graph that open the trace.
- **The same resource labels everywhere:** such as `service.name` and `deployment.environment.name`, so all three signals for one service line up.

![Correlation flow from top to bottom. A metric alert fires because payment p99 is above 2 seconds. An exemplar, highlighted in yellow, points to one slow trace. The trace shows the fraud-check span takes 8.4 seconds. Logs are filtered by that trace_id. The final black node is the root cause: the partner API timing out.](../images/monitoring-logging-the-three-pillars-of-observability/1796023745729-341323158.png)

*From alarm to root cause without guessing: metric, exemplar, trace, logs.*

#### Beyond three pillars

The three pillars are a useful model, not a law. Many teams also collect **continuous profiles** (which functions use CPU and memory) and **events** such as deployments and feature flag changes drawn on graphs. OpenTelemetry is adding profiles as a fourth signal. The goal was never three data stores; it is being able to answer new questions about your system quickly.

---

## 6. OpenTelemetry: One Standard for All Three

OpenTelemetry (OTel) is a CNCF project that gives you one set of SDKs, one protocol (OTLP) and one **Collector** for metrics, logs and traces. You instrument once and can send the data to any backend. For a Python service, automatic instrumentation needs no code changes:

```bash
pip install opentelemetry-distro opentelemetry-exporter-otlp
opentelemetry-bootstrap -a install
export OTEL_SERVICE_NAME=fraud-check
export OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector:4317
export OTEL_EXPORTER_OTLP_PROTOCOL=grpc
export OTEL_TRACES_EXPORTER=otlp
export OTEL_METRICS_EXPORTER=otlp
export OTEL_LOGS_EXPORTER=otlp
export OTEL_PYTHON_LOGGING_AUTO_INSTRUMENTATION_ENABLED=true
opentelemetry-instrument python app.py
```

*`opentelemetry-bootstrap` installs instrumentation for the libraries it finds, and `opentelemetry-instrument` wraps your app so HTTP calls, database queries and log lines are captured with trace IDs.*

The Collector receives OTLP on port 4317 (gRPC) and 4318 (HTTP), batches the data and sends each signal to its backend.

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
    metrics:
      receivers: [otlp]
      processors: [memory_limiter, batch]
      exporters: [otlphttp/prometheus]
    logs:
      receivers: [otlp]
      processors: [memory_limiter, batch]
      exporters: [otlphttp/loki]
```

*otel-collector.yaml. Each pipeline takes one signal from the receiver, passes it through processors and hands it to an exporter.*

- **receivers:** where data comes in. Here, OTLP over gRPC and HTTP.
- **processors:** `memory_limiter` stops the Collector running out of memory under load, and `batch` groups data to cut network calls.
- **exporters:** Tempo takes traces over OTLP gRPC, Loki 3 accepts OTLP on `/otlp`, and Prometheus accepts OTLP metrics on `/api/v1/otlp` when started with `--web.enable-otlp-receiver`.
- **service.pipelines:** wires everything together. Nothing is active unless it appears in a pipeline.

![OpenTelemetry pipeline. Top row: a service with the OTel SDK emits all three signals and sends them to the OTel Collector, highlighted in yellow, which receives, batches and exports. The Collector sends into a dashed box holding one store per signal: Prometheus for metrics, Loki for logs and Tempo for traces. That box feeds Grafana at the bottom, in black, which shows them on one screen linked by trace_id.](../images/monitoring-logging-the-three-pillars-of-observability/1796023746405-823546896.png)

*Instrument once with OpenTelemetry, then send each signal to the store built for it.*

---

## 7. Aryan's Slow Payments, Solved Properly

Aryan's team rolled out OpenTelemetry auto instrumentation to all 18 services over two sprints. A month later the same kind of slowness appeared on the hotel search page. This time it went like this:

1. **Alert:** search p99 crosses 2 seconds for 5 minutes and pages Aryan.
2. **Exemplar:** on the Grafana latency panel, Aryan clicks a dot at 7.9 seconds and lands on its trace.
3. **Trace:** the waterfall shows the pricing service calling the same risk partner, again with a retry.
4. **Logs:** one click from the span shows the log lines for that trace ID: the partner was returning HTTP 503 with a long delay.
5. **Fix:** the call gets a 1.5 second timeout, a circuit breaker and a cached fallback score.
6. **Verify:** p99 falls back to 1.1 seconds within 10 minutes.

> 💡 **What changed**
> 
> The data was mostly there before. What was missing was the link between pillars. With trace IDs in every log line and exemplars on the latency graph, Aryan went from alert to root cause in 6 minutes instead of 3 days.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: three disconnected tools are just three places to search. The value is in the links between them.
- Reality: metrics stay the cheapest way to alert; traces and logs explain what the alert found.
- Reality: with OpenTelemetry auto instrumentation, many services get traces with no code changes.
- Reality: sampling keeps tracing affordable while still keeping every error and slow trace.

**❌ Cons**

- Myth: having metrics, logs and traces tools means you have observability.
- Myth: once you have traces, you can drop metrics.
- Myth: tracing means rewriting every service by hand.
- Myth: you must store every single trace to get value.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Plain text logs with no trace ID | Finding one request across services takes hours | Log JSON with trace_id and span_id on every line |
| Putting user or booking IDs in metric labels | Millions of series and a crashing Prometheus | Keep high cardinality IDs in logs and traces |
| Different service names in each pillar | Grafana cannot link the signals | Set `OTEL_SERVICE_NAME` once and reuse it |
| Tracing only some services | The waterfall has gaps where time vanishes | Instrument every hop, including outgoing HTTP calls |
| Head sampling at 1% only | Rare slow requests are never kept | Add tail sampling for errors and slow traces |

---

## 10. Interview Questions on This Topic

This is a favourite opener in SRE and platform interviews.

| Question | What a strong answer includes |
|---|---|
| What are the three pillars of observability? | Metrics, logs, traces, and the question each one answers |
| Why are they not enough alone? | Each has blind spots; value comes from correlation |
| How do you link a log line to a trace? | Propagate traceparent and log trace_id and span_id |
| What is an exemplar? | A trace ID attached to a metric sample, so a graph point opens a trace |
| Where does OpenTelemetry fit? | One SDK, OTLP protocol and Collector for all signals, any backend |

#### A weak answer and a strong one

> The three pillars are metrics, logs and traces. We use Prometheus, ELK and Jaeger for them.

> Metrics, logs and traces. Metrics are cheap aggregates for alerting, traces show where one request spent its time across services, and logs give the exact detail. On their own they leave gaps, so we propagate W3C trace context, log the trace_id and use exemplars. When our payment p99 hit 8.7 seconds, that chain took us from the alert to a slow partner API retry in minutes.

The strong answer explains each pillar's job, names the glue and proves it with a real incident.

---

## 11. Try This Today

Grafana publishes a free all in one image with an OpenTelemetry Collector, Prometheus, Loki, Tempo and Grafana inside. It is made for learning, not production.

```bash
docker run --rm -d --name lgtm -p 3000:3000 -p 4317:4317 -p 4318:4318 grafana/otel-lgtm
```

*Start the stack. Grafana opens on port 3000, and OTLP is accepted on 4317 and 4318.*

- **Instrument:** write a tiny Flask app, then run it with the `opentelemetry-instrument` commands from section 6, pointing at `http://localhost:4317`.
- **Generate traffic:** `for i in $(seq 1 50); do curl -s localhost:5000/ > /dev/null; done`
- **Explore:** open `http://localhost:3000`, go to Explore, pick Tempo and open one trace, then jump to its logs in Loki.
- **Clean up:** `docker rm -f lgtm`

---

## 12. Key Takeaways

- Metrics show that something is wrong, traces show where, and logs show why.
- None of the pillars is enough alone; the trace ID that links them is what saves time.
- Keep high cardinality IDs in logs and traces, never in metric labels.
- Exemplars and trace_id in logs let you click from a graph to a trace to its logs.
- OpenTelemetry gives one SDK, one protocol and one Collector for all three signals.
- Next up is **Monitoring Architecture**, which shows how collectors, storage, dashboards and alerting fit together into one working system.
