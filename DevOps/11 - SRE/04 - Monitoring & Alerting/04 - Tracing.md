# Tracing

*SRE › Monitoring & Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-tracing

Harsh was an SRE at a bus ticket booking company in Pune. The week before Diwali, traffic tripled and the booking API's p99 latency climbed from 600 ms to 3.2 seconds. Around 4% of users gave up at the payment step, and the business team put the loss at about ₹8 lakh a day.

The booking flow touched nine microservices. Every team opened its own dashboard and said the same thing: "Our service looks fine." Their metrics were not wrong. Each service was mostly fast on its own. What nobody could see was how one booking moved through all nine, and which hop was eating the time. Harsh spent three hours on a war room call with 11 engineers, grepping logs from different services and trying to match timestamps by hand.

Two weeks later the same question took Harsh four minutes. The difference was distributed tracing.

![Map of this topic. A black header node labelled Tracing points to six parts arranged in two columns. Traces and spans: one request, many steps. Context propagation: the traceparent header. Instrumenting code: the OpenTelemetry SDK. Collector and sampling: what to keep. Harsh's slow booking: 14 calls in a row. Interview questions: what they really ask.](../images/sre-tracing/1796024979802-485185829.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Tracing Actually Is

> 💡 **In one line**
> 
> Distributed tracing records the path of a single request as it moves through many services, with timings for every step, so you can see exactly where the time went and where it failed.

Metrics tell you that checkout p99 is 3 seconds. Logs tell you that one service printed an error. A **trace** tells you the full story of one request: the gateway took 8 ms, the booking service took 30 ms of its own work, pricing took 2.6 seconds, and inside pricing there were 14 separate calls to inventory.

Tracing became popular with microservices for a simple reason. In a monolith, a stack trace or a profiler shows the slow function. Once a request crosses the network five or ten times, no single process has the full picture. Tracing stitches the picture back together.

> Metrics say something is slow. Traces say which hop, which call and how many times.

---

## 2. Traces, Spans and Their Parts

A trace is a tree of **spans**. A span is one timed unit of work, such as an incoming HTTP request, a database query or a call to another service.

- **Trace ID:** a 128 bit ID, written as 32 hex characters, shared by every span in the same request.
- **Span ID:** a 64 bit ID for this one span, written as 16 hex characters.
- **Parent span ID:** links a span to the span that caused it, which is how the tree is built.
- **Start time and duration:** when the work began and how long it took.
- **Attributes:** key value pairs such as `http.request.method=POST` or `db.system=postgresql`.
- **Events and status:** timestamped notes inside a span, such as an exception, plus a status of OK, ERROR or unset.

The **root span** has no parent and usually covers the whole request at the edge. The span names and attribute keys follow OpenTelemetry semantic conventions, so every tool understands that `http.response.status_code` means the same thing everywhere.

---

## 3. Context Propagation: How Services Share One Trace

For spans from different services to land in one trace, each service must pass the trace ID along with every outgoing call. This is called **context propagation**. The standard way today is the W3C Trace Context `traceparent` HTTP header.

```plaintext
traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01
```

*Four fields separated by hyphens: version 00, the trace ID, the parent span ID, and flags where 01 means sampled.*

![Context propagation in two rows. Top row: the mobile app sends POST /bookings to the API gateway, highlighted in yellow, which starts trace 4bf9 and calls the booking service, which creates a child span. An arrow labelled traceparent header goes from the booking service to the bottom row. Bottom row: the pricing service keeps the same trace ID, then the inventory service keeps the same trace ID, and finally the trace backend, shown in black, joins all spans by that ID.](../images/sre-tracing/1796024981524-803672063.png)

*Every hop forwards the same trace ID and its own span ID as the new parent.*

OpenTelemetry instrumentation libraries for common HTTP clients, gRPC and message queues inject and read this header automatically. Propagation breaks in predictable places: a custom HTTP client nobody instrumented, a proxy that strips unknown headers, or a message queue where the producer never added the context to message attributes. When a trace suddenly ends in the middle, look for one of these.

---

## 4. Instrumenting a Service With OpenTelemetry

**OpenTelemetry** (OTel) is the CNCF project that standardises how apps produce traces, metrics and logs. Most teams start with automatic instrumentation, which wraps popular frameworks and clients without code changes. For a Python service it looks like this.

```bash
pip install opentelemetry-distro opentelemetry-exporter-otlp
opentelemetry-bootstrap -a install

export OTEL_SERVICE_NAME=pricing-service
export OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector:4317
export OTEL_EXPORTER_OTLP_PROTOCOL=grpc
export OTEL_TRACES_SAMPLER=parentbased_traceidratio
export OTEL_TRACES_SAMPLER_ARG=0.2

opentelemetry-instrument gunicorn -b 0.0.0.0:8080 app:app
```

*`opentelemetry-bootstrap` installs instrumentation for the libraries it finds, such as Flask, requests and psycopg. Port 4317 is OTLP over gRPC; 4318 is OTLP over HTTP.*

The sampler line means: if the incoming request already carries a sampling decision, follow it; otherwise keep about 20% of new traces. Following the parent keeps traces complete across services.

Auto instrumentation shows HTTP and database calls. For business steps you add your own spans.

```python
from opentelemetry import trace

tracer = trace.get_tracer("pricing-service")


def seat_price(seat):
    return 450 if seat.startswith("U") else 520


def price_trip(trip_id, seats, inventory):
    with tracer.start_as_current_span("price_trip") as span:
        span.set_attribute("trip.id", trip_id)
        span.set_attribute("trip.seat_count", len(seats))
        with tracer.start_as_current_span("inventory.lookup_batch"):
            free = inventory.lookup_many(trip_id, seats)
        total = sum(seat_price(s) for s in seats if s in free)
        span.set_attribute("trip.total_inr", total)
        return total

```

*`start_as_current_span` makes the new span the parent of anything called inside it, including auto instrumented HTTP calls.*

> **Note**
> 
> Attributes on spans are fine for high cardinality values like trip IDs and order IDs. That is the opposite of metric labels, where those values cause a series explosion.

---

## 5. The Collector, Backends and Sampling

Apps rarely send spans straight to a vendor. They send OTLP to an **OpenTelemetry Collector**, which batches, filters, samples and forwards to one or more backends. Changing the backend then means changing one Collector config, not every service.

![Tracing pipeline in two rows. Top row: services running the OpenTelemetry SDK send spans to the OTel Collector, highlighted in yellow, which receives and batches them, then to tail sampling, highlighted in yellow, which keeps errors and slow traces. Bottom row: the trace backend, Jaeger or Tempo, then the waterfall view showing spans on a timeline, and finally the engineer, shown in black, who finds the slow span.](../images/sre-tracing/1796024982946-54001061.png)

*Sampling happens in the Collector, so apps stay simple and the policy lives in one place.*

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
    spike_limit_percentage: 20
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
          threshold_ms: 1000
      - name: sample-the-rest
        type: probabilistic
        probabilistic:
          sampling_percentage: 10
  batch: {}

exporters:
  otlp/tempo:
    endpoint: tempo:4317
    tls:
      insecure: true

service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [memory_limiter, tail_sampling, batch]
      exporters: [otlp/tempo]

```

*The tail_sampling processor ships in the Collector contrib distribution. A trace is kept if any policy matches: every error, every trace over 1 second, and 10% of the rest.*

| Sampling style | Where it decides | Strength | Weakness |
|---|---|---|---|
| Head based | In the SDK when the trace starts | Cheap, simple, no extra infrastructure | Decides before knowing if the request fails or is slow |
| Tail based | In the Collector after the trace ends | Keeps all errors and slow traces | Needs memory, and all spans of a trace must reach the same Collector |
| Always on | Everywhere | Nothing is missed | Storage cost grows with traffic; fine for dev and low volume |

Common backends include Jaeger and Grafana Tempo (both open source), Zipkin, and managed options such as AWS X-Ray, Google Cloud Trace and Azure Monitor Application Insights. Most accept OTLP today, which is the main reason to instrument with OpenTelemetry rather than a vendor SDK.

---

## 6. Traces, Metrics and Logs Together

| Signal | Answers | Cost per request | Typical tool |
|---|---|---|---|
| Metrics | Is something wrong, and how much? | Almost zero, just counters | Prometheus |
| Traces | Where in the request path is it wrong? | Medium, so usually sampled | Jaeger, Tempo |
| Logs | What exactly happened in this step? | Can be high at volume | Loki, Elasticsearch, CloudWatch Logs |

The real power comes from linking them. Put the trace ID in every log line, so you can jump from a slow span to that exact request's logs. In Python, setting `OTEL_PYTHON_LOG_CORRELATION=true` adds the trace and span IDs to log records. Prometheus histograms can also carry **exemplars**, sample trace IDs attached to buckets, so a click on a latency spike in Grafana opens a real slow trace.

---

## 7. Harsh's Slow Booking, Solved

After the war room, Harsh rolled out OpenTelemetry auto instrumentation to all nine services through their base images, added a Collector with tail sampling, and sent traces to Grafana Tempo. The next slow booking looked like this in the waterfall view, simplified to text.

```plaintext
Trace 4bf92f3577b34da6a3ce929d0e0e4736   POST /bookings   3.21 s   41 spans
api-gateway        POST /bookings                         3210 ms
  booking-svc      create_booking                         3180 ms
    pricing-svc    price_trip                             2690 ms
      pricing-svc  GET inventory-svc /seats/{id}   x14    14 calls, about 180 ms each, one after another
    payment-svc    authorize                               290 ms
    booking-svc    INSERT bookings                          38 ms
```

1. **Find the long span:** pricing took 2.69 of the 3.21 seconds.
2. **Look inside it:** 14 child spans to inventory, each about 180 ms, running in sequence, one per seat on the bus.
3. **Name the bug:** a classic N+1 pattern added in a recent seat selection change.
4. **Fix it:** the pricing team switched to one batch call, `inventory.lookup_batch`, for all seats at once.
5. **Verify with the same tool:** the new traces showed one inventory span of about 210 ms.
6. **Guard it:** Harsh added an alert on span count per trace for pricing, so a return of the loop is caught early.

> 💡 **What changed**
> 
> None of the nine dashboards was wrong. Each service really was fast per call. The problem only existed in the shape of the request, 14 calls in a row, and only a trace shows shape.

Booking p99 dropped from 3.2 seconds to 720 ms, and payment step drop off went back under 1%.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: sampling 10 to 20% plus every error and slow trace is enough for most teams.
- Reality: auto instrumentation gives useful traces in an afternoon with no code changes.
- Reality: tracing complements metrics and logs; each answers a different question.
- Reality: OpenTelemetry lets you switch backends without re instrumenting code.

**❌ Cons**

- Myth: you must keep 100% of traces or tracing is useless.
- Myth: tracing needs weeks of manual code changes in every service.
- Myth: with tracing you no longer need metrics or logs.
- Myth: picking a tracing vendor locks your code to it forever.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Each service samples on its own | Traces arrive with missing middle hops | Use parent based sampling so services follow the root |
| Forgetting async and queue hops | Traces stop at the message broker | Propagate context through message headers or attributes |
| No service.name set | Everything shows as unknown_service | Set OTEL_SERVICE_NAME on every deployment |
| Head sampling only, at 1% | The rare failing request is never captured | Add tail sampling for errors and slow traces |
| Trace ID missing from logs | No way to jump from a span to its logs | Turn on log correlation and log the trace ID |

---

## 9. Interview Questions on This Topic

Tracing questions test whether you have debugged a real microservice system.

| Question | What a strong answer includes |
|---|---|
| What is a span vs a trace? | Span is one timed operation; a trace is the tree of spans sharing one trace ID |
| How does context propagate? | W3C traceparent header, injected and extracted by instrumentation |
| Head vs tail sampling? | Where the decision is made, cost, and why tail keeps errors |
| Why OpenTelemetry? | Vendor neutral SDK and OTLP, Collector, one standard for all signals |
| A trace stops halfway. Why? | Uninstrumented client, stripped header, or queue without context |

#### A weak answer and a strong one

> Tracing is like logging but for microservices. We use Jaeger to see requests.

> A trace is a tree of spans sharing one trace ID, passed between services in the W3C traceparent header. We instrument with OpenTelemetry, send OTLP to a Collector that tail samples every error and slow trace plus 10% of the rest, and store them in Tempo. During one festive rush, a trace showed pricing calling inventory 14 times in sequence; batching that call cut p99 from 3.2 seconds to 720 ms.

The strong answer covers the data model, propagation, the pipeline and a real fix, which is what interviewers listen for.

---

## 10. Try This Today

This runs free on a laptop with Docker in about 30 minutes.

- **Start Jaeger:** run `docker run --rm -p 16686:16686 -p 4317:4317 -p 4318:4318 jaegertracing/jaeger:latest`. The UI is on port 16686 and it accepts OTLP on 4317 and 4318.
- **Instrument an app:** take any small Flask app, install the packages from section 4, and set `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317`.
- **Make a chain:** have one endpoint call a second endpoint three times in a loop using `requests`.
- **Read the trace:** open the Jaeger UI, pick your service, and find the three child spans in the waterfall.
- **Fix and compare:** change the loop to one call and compare the two traces side by side.

---

## 11. Key Takeaways

- A trace is a tree of spans for one request, joined by a shared trace ID.
- Context propagation, usually the W3C traceparent header, is what links services together.
- OpenTelemetry gives a vendor neutral SDK, the OTLP protocol and a Collector for routing and sampling.
- Tail sampling keeps every error and slow trace while dropping most of the boring ones.
- Link traces to logs and metrics with trace IDs and exemplars to move between signals quickly.
- Next up is **Prometheus**, which shows how to collect, store, query and alert on metrics at scale.
