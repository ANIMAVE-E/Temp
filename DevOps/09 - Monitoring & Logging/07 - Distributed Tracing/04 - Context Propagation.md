# Context Propagation

*Monitoring & Logging › Distributed Tracing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-context-propagation

Saanvi was a site reliability engineer at an online motor insurance marketplace in Gurugram. A customer picked a car policy, paid, and was supposed to get the policy PDF by email within a minute. For about 4 percent of buyers, the PDF took more than 10 minutes. That small slice created around 1,800 support tickets a month, and the support head wanted to know why before the Diwali sale brought three times the usual traffic.

The team already had OpenTelemetry and Jaeger, so Saanvi opened a slow purchase in the trace view. The trace showed only two spans: the quote API receiving the request and calling the pricing service. After that, nothing. The pricing service, written in Go, showed up as a separate trace with its own ID. The policy issuer, which read payment events from Kafka, produced thousands of lonely one span traces that matched nothing. Every service was traced, yet no single trace told the whole story. The missing piece was not more instrumentation. It was context propagation.

![Map of this topic. A black header node labelled Context Propagation points to a dashed box with six parts. Yellow: what it is, IDs that travel. Yellow: queues and Kafka, message headers. White: traceparent, four fields. White: baggage, your own values. White: propagators, W3C, B3 and X-Ray. Grey: interviews, what they ask.](../images/monitoring-logging-context-propagation/1796026222959-693977899.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Context Propagation Actually Is

> 💡 **In one line**
> 
> Context propagation is the way a service passes the current trace ID, parent span ID and sampling decision to the next service, inside HTTP headers, gRPC metadata or message headers, so every span created downstream joins the same trace.

In the last topic you saw that every span carries a trace ID and a parent span ID. Inside one process, the tracing library keeps the active span in a **context** object, which lives in thread local storage in Java, in `contextvars` in Python and in `AsyncLocalStorage` in Node.js. When the request leaves the process, that context has to be written onto the request, and the receiving service has to read it back. Writing it is called **inject**. Reading it is called **extract**.

If either side skips its step, the receiving service has no parent to attach to, so it starts a brand new trace. That is exactly what Saanvi saw: the work was traced, but the chain was cut in two places.

> A trace is only as connected as its weakest hop.

---

## 2. The traceparent Header, Byte by Byte

The standard format today is **W3C Trace Context**, and it is the default in OpenTelemetry. It uses one main header called `traceparent`, which looks like this.

```plaintext
traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01
```

| Part | Example | Meaning |
|---|---|---|
| version | 00 | Format version; 00 is the current one |
| trace-id | 4bf92f3577b34da6a3ce929d0e0e4736 | 16 bytes as 32 hex characters, shared by every span in the trace |
| parent-id | 00f067aa0ba902b7 | 8 bytes as 16 hex characters, the span ID of the caller's span |
| trace-flags | 01 | Bit 01 means sampled; 00 means the caller did not record this trace |

A second optional header, `tracestate`, carries vendor specific data as a comma separated list such as `vendor1=t61rcWkgMzE,vendor2=00f067aa0ba902b7`. Most teams never touch it, but never strip it, because some vendors rely on it.

The sampled flag matters more than beginners expect. With the default `parentbased_always_on` sampler, a service respects its caller's decision. If the edge service decided not to sample, every downstream service skips recording too, which keeps traces complete instead of half recorded.

---

## 3. How Context Crosses a Service Boundary

![Context crossing one HTTP call, in two rows. First row, left to right: the quote-api span holds the active context. Inject, highlighted in yellow, writes traceparent. The HTTP request carries the header on the wire. Second row, left to right: extract, highlighted in yellow, where the pricing service reads it. A child span is created with the same trace ID. In black, the result: one trace across both services.](../images/monitoring-logging-context-propagation/1796026223826-935646152.png)

*Inject on the way out, extract on the way in. Skip either step and the trace splits.*

You rarely write this by hand. HTTP and gRPC auto instrumentation for Flask, Django, Spring, Express, `requests` and Go's `otelhttp` handlers all inject and extract for you. But seeing it once by hand makes everything else click. This small Python program uses only the OpenTelemetry API and SDK.

```python
from opentelemetry import baggage, context, trace
from opentelemetry.propagate import inject
from opentelemetry.sdk.trace import TracerProvider

trace.set_tracer_provider(TracerProvider())
tracer = trace.get_tracer("quote-api")

token = context.attach(baggage.set_baggage("channel", "mobile-app"))
with tracer.start_as_current_span("GET /quote"):
    headers = {}
    inject(headers)
    print(headers)
context.detach(token)
```

*inject() asks the global propagator to write the current context into any dict like carrier.*

Run with the default settings, it prints something like this; your IDs will differ.

```plaintext
{'traceparent': '00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01', 'baggage': 'channel=mobile-app'}
```

On the receiving side, `extract(request.headers)` returns a context, and you pass it as `context=ctx` when starting the server span.

> **Note**
> 
> Context can also be lost inside one process. Python's ThreadPoolExecutor does not copy contextvars into worker threads, and Java executors do not carry the OpenTelemetry context unless wrapped with Context.taskWrapping. Work handed to a thread pool then starts a new trace even though no network hop happened.

---

## 4. Propagators and Header Formats

A **propagator** is the piece of code that knows one header format. OpenTelemetry SDKs choose propagators from the `OTEL_PROPAGATORS` environment variable, and the default is `tracecontext,baggage`.

| Format | Header | Where you meet it | OTEL_PROPAGATORS value |
|---|---|---|---|
| W3C Trace Context | traceparent, tracestate | Default in OpenTelemetry and most vendors | tracecontext |
| W3C Baggage | baggage | Custom key value pairs | baggage |
| B3 single header | b3 | Zipkin, some service meshes | b3 |
| B3 multi header | X-B3-TraceId, X-B3-SpanId, X-B3-Sampled | Older Spring Cloud Sleuth and Zipkin setups | b3multi |
| Jaeger | uber-trace-id | Old Jaeger client libraries | jaeger |
| AWS X-Ray | X-Amzn-Trace-Id | ALB, API Gateway, Lambda | xray |

When old and new services live side by side, you list several propagators. Every one of them injects its header on the way out, and on the way in each one tries to extract, with later propagators in the list winning when more than one finds a header. Here is how Saanvi set it on Kubernetes for a service that still talks to an old B3 based claims system.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quote-api
  namespace: motor
spec:
  replicas: 3
  selector:
    matchLabels:
      app: quote-api
  template:
    metadata:
      labels:
        app: quote-api
    spec:
      containers:
        - name: quote-api
          image: registry.example.in/motor/quote-api:2.14.0
          ports:
            - containerPort: 8080
          env:
            - name: OTEL_SERVICE_NAME
              value: quote-api
            - name: OTEL_PROPAGATORS
              value: tracecontext,baggage,b3multi
            - name: OTEL_EXPORTER_OTLP_ENDPOINT
              value: http://otel-collector.observability:4317
```

*The propagator list must be compatible across every hop. Port 4317 is the standard OTLP gRPC port on the collector.*

One real trap: in Go, the OpenTelemetry global propagator is a no-op until you set it. The pricing service had spans, but because nobody called `otel.SetTextMapPropagator(propagation.NewCompositeTextMapPropagator(propagation.TraceContext{}, propagation.Baggage{}))` at start up, it neither read nor wrote any header. That was Saanvi's first break.

---

## 5. Propagating Through Kafka and Queues

HTTP is the easy case. With a message broker, the producer and consumer never talk directly, and the message may be read minutes later. The context has to ride inside the message itself, in the record headers that Kafka has supported since version 0.11, or in message attributes for SQS and RabbitMQ.

![Context through Kafka, in two rows. First row, left to right: a PRODUCER span where payments publishes an event. Inject, highlighted in yellow, writes traceparent into the record headers. The Kafka topic stores the value and the headers. Second row, left to right: the consumer, policy-issuer, polls the record. Extract, highlighted in yellow, rebuilds the context. In black, a CONSUMER span joins the trace.](../images/monitoring-logging-context-propagation/1796026225431-96408399.png)

*The message carries the context the same way an HTTP request does, just in record headers.*

The payments team used the `confluent-kafka` Python client, which had no auto instrumentation in their setup, so nothing was being injected. This is the fix Saanvi wrote with them.

```python
import json

from confluent_kafka import Consumer, Producer
from opentelemetry import trace
from opentelemetry.propagate import extract, inject
from opentelemetry.trace import SpanKind

tracer = trace.get_tracer("payments.events")
producer = Producer({"bootstrap.servers": "kafka:9092"})


def publish_payment_done(order_id, amount):
    with tracer.start_as_current_span("publish payment.done", kind=SpanKind.PRODUCER) as span:
        span.set_attribute("messaging.system", "kafka")
        span.set_attribute("messaging.destination.name", "payment.done")
        headers = {}
        inject(headers)
        producer.produce(
            "payment.done",
            key=order_id,
            value=json.dumps({"order_id": order_id, "amount": amount}),
            headers=list(headers.items()),
        )


def issue_policy(event):
    print("issuing policy for", event["order_id"])


def consume_forever():
    consumer = Consumer({
        "bootstrap.servers": "kafka:9092",
        "group.id": "policy-issuer",
        "auto.offset.reset": "earliest",
    })
    consumer.subscribe(["payment.done"])
    while True:
        msg = consumer.poll(1.0)
        if msg is None or msg.error():
            continue
        carrier = {k: v.decode() for k, v in (msg.headers() or []) if v}
        ctx = extract(carrier)
        with tracer.start_as_current_span("process payment.done", context=ctx, kind=SpanKind.CONSUMER):
            issue_policy(json.loads(msg.value()))
```

*Kafka header values are bytes, so the consumer decodes them before calling extract().*

To check that the header really reaches the topic, read one record with `kcat`. On their staging cluster the output looked like this.

```bash
kcat -C -b kafka:9092 -t payment.done -c 1 -f 'Headers: %h\nValue: %s\n'
```

```plaintext
Headers: traceparent=00-6f1c0a8e3b2d4e5f9a7c1b2d3e4f5a6b-9c3e1a7b5d2f4c60-01
Value: {"order_id": "MTR-20931", "amount": 8420}
```

For batch consumers that read 500 messages at once, one span cannot have 500 parents. The usual pattern is one CONSUMER span for the batch with **span links** to each message's context, so you can still jump to every producer trace.

---

## 6. Baggage: Carrying Your Own Values

Trace context carries only IDs and flags. **Baggage** lets you carry your own key value pairs, like `channel=mobile-app` or `tenant=partner-17`, through every downstream hop in the `baggage` header. A service deep in the chain can read it with `baggage.get_baggage("channel")` and, for example, tag its spans or pick a rate limit.

- **It is not added to spans by itself:** you read values in code, or add a baggage span processor that copies them onto spans.
- **It travels everywhere:** including to third party APIs you call. Never put phone numbers, PAN, tokens or emails in it.
- **It costs bytes on every request:** keep it to a few short keys. The W3C spec caps it at 8192 bytes, and many proxies reject large headers anyway.

---

## 7. Saanvi's Broken Traces, Fixed

With the gaps understood, Saanvi spent two days on the fix with the pricing and payments teams.

1. **Measure the breakage:** a Jaeger search showed 61 percent of policy issuer traces had a CONSUMER root span with no parent.
2. **Fix the Go service:** set the global propagator at start up and wrap the HTTP server with `otelhttp.NewHandler`.
3. **Fix Kafka:** inject on publish and extract on consume, as in section 5.
4. **Align formats:** set `OTEL_PROPAGATORS=tracecontext,baggage,b3multi` only on services that talk to the old claims system.
5. **Test each hop:** send a request with a known traceparent and search for that trace ID.
6. **Read the full trace:** slow purchases now showed one trace of 23 spans, with a 9 minute gap between the producer span and the consumer span.

```bash
curl -s -o /dev/null -w '%{http_code}\n' \
  -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01' \
  'https://staging.example.in/api/quote?vehicle=MH12AB1234'
```

*Then search Jaeger for trace ID 4bf92f3577b34da6a3ce929d0e0e4736. Every service in the flow should appear in that one trace.*

That 9 minute gap was consumer lag. The `payment.done` topic had 3 partitions but the policy issuer ran 6 pods, so half the pods sat idle while three worked through a backlog. Raising the topic to 12 partitions and adding a lag alert brought delivery back under a minute. Support tickets about late PDFs fell from about 1,800 a month to under 100.

> 💡 **What changed**
> 
> Saanvi did not add a single new span. Every service was already traced. Connecting the context at two hops turned thousands of useless fragments into one trace that pointed straight at the real cause.

---

## 8. Common Myths

**✅ Pros**

- Reality: propagation happens in your services; the collector only receives finished spans.
- Reality: queues and Kafka need context in message headers, injected and extracted like HTTP.
- Reality: W3C Trace Context is the default, but B3, Jaeger and X-Ray formats still appear and must be configured.
- Reality: baggage is visible to every downstream service, so treat it as public.

**❌ Cons**

- Myth: the OpenTelemetry Collector stitches broken traces together for you.
- Myth: if HTTP calls are traced, async work is traced too.
- Myth: every tracing tool reads the same header out of the box.
- Myth: baggage is a safe place to keep user details.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No global propagator set in Go | Spans exist but every service starts its own trace | Set a TraceContext and Baggage composite propagator at start up |
| Raw HTTP client without instrumentation | Outgoing calls carry no traceparent | Use instrumented clients or call inject() yourself |
| Ignoring message headers | Every consumer span becomes a root span | Inject on publish, extract on consume |
| Different propagators on each side | Caller writes B3, callee reads only W3C | Agree on one list in OTEL_PROPAGATORS across services |
| Gateway or proxy dropping headers | Trace breaks at the edge | Allow traceparent, tracestate and baggage through every proxy |

---

## 10. Interview Questions on This Topic

These questions show whether you have debugged real traces.

| Question | What a strong answer includes |
|---|---|
| What is context propagation? | Passing trace ID, parent span ID and flags across process boundaries via inject and extract |
| Explain the traceparent header | version, 32 hex trace ID, 16 hex parent ID, flags with the sampled bit |
| How do you trace through Kafka? | Inject into record headers, extract in the consumer, links for batches |
| Traces are split per service. Why? | Missing propagator, uninstrumented client, mismatched formats, proxies stripping headers |
| What is baggage and its risk? | Custom key values sent downstream, never sensitive data, size cost |

#### A weak answer and a strong one

> Context propagation means the trace ID is sent to the next service so traces work.

> Each service keeps the active span in an in process context. On an outgoing call a propagator injects it as a W3C traceparent header with the trace ID, parent span ID and sampled flag, and the next service extracts it to create a child span. For Kafka we inject into record headers. In one incident our traces were split because a Go service had no global propagator and our Kafka producer injected nothing; fixing both exposed a 9 minute consumer lag.

The second answer names the mechanism, the real header and a real failure the candidate debugged, which invites follow ups the candidate can handle.

---

## 11. Try This Today

This needs Python 3 and Docker on your laptop, and about 30 minutes. Everything is free.

- **See the header:** install `opentelemetry-sdk` in a virtual environment and run the program from section 3. Change the sampler to `always_off` with `OTEL_TRACES_SAMPLER=always_off` and watch the flags change to 00.
- **Run Jaeger:** start `docker run --rm -p 16686:16686 -p 4317:4317 jaegertracing/jaeger:2.4.0` and open localhost:16686.
- **Build two services:** write two small Flask apps with auto instrumentation where one calls the other, and confirm they share one trace.
- **Break it:** call the second app with `urllib.request` without instrumentation and watch the trace split in two.
- **Force a trace ID:** send your own traceparent with curl, as in section 7, and find it in Jaeger.

---

## 12. Key Takeaways

- Context propagation carries the trace ID, parent span ID and sampled flag from one service to the next.
- Inject writes context onto an outgoing request; extract reads it on the receiving side.
- W3C traceparent is the default format; OTEL_PROPAGATORS adds B3, Jaeger or X-Ray when older systems need them.
- Queues and Kafka need context in message headers, and thread pools can lose context inside one process.
- Baggage carries custom values everywhere, so keep it small and never sensitive.
- Next up is **OpenTelemetry Basics**, which explains the API, SDK, exporters and Collector that do all of this propagation and tracing for you.
