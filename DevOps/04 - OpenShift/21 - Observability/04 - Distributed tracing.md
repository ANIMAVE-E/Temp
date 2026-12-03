# Distributed tracing

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-distributed-tracing

Dev was an SRE at a parcel logistics company in Chennai that handled about 2 lakh shipments a day. When a seller booked a pickup, the request went from the mobile app through an API gateway to `shipment-api`, which dropped a message on a Kafka topic. A Python worker picked it up, called the courier partner's API and generated the shipping label. Normally the label was ready in 3 seconds. For about 3% of bookings it took more than 40 seconds, and sellers were raising tickets every hour.

The team had tracing switched on, so Dev opened the OpenShift console expecting a clear answer. Instead, one booking showed up as four separate traces with four different trace IDs: one for the gateway, one for `shipment-api`, and two for the worker. Nothing connected them. On top of that, the collector was recording every single request, and trace storage had grown to 380 GB a day.

Tracing inside each service was working. Tracing *across* services was not. This lesson is about that second part: how one request stays one trace while it crosses HTTP calls, queues and teams, and how to keep only the traces worth keeping.

![Map of this topic. A black header node, Distributed tracing, points to a dashed box with six parts in two rows. One trace, context must travel. traceparent, W3C Trace Context. Propagation in code, HTTP and Kafka. Sampling, head and tail. OpenShift setup, collector and TempoStack. Interview questions, what they really ask.](../images/openshift-distributed-tracing/1796023300851-144787006.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Distributed Tracing Means

> 💡 **In one line**
> 
> Distributed tracing is recording a single request as one trace across many services by passing a small piece of context, the trace ID and parent span ID, along with every call and message, so each service adds its spans to the same tree.

Each service can only see its own work. When `shipment-api` receives a request, it has no idea a trace already started on the phone unless someone tells it. That telling is called **context propagation**. The caller *injects* the context into the outgoing request, and the receiver *extracts* it and makes its first span a child of the caller's span.

If even one hop forgets to pass the context, the receiver starts a brand new trace. That is exactly what Dev saw: four fragments instead of one tree. The gateway was dropping the header, and the Kafka worker never read it from the message.

---

## 2. The traceparent Header

The format everyone uses today is **W3C Trace Context**, the default propagator in OpenTelemetry SDKs. It is one HTTP header with four parts separated by hyphens.

```plaintext
traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01
             |  |                                |                |
             |  trace-id (32 hex)                parent-id (16 hex) flags
             version
```

| Part | Example | Meaning |
|---|---|---|
| version | 00 | Format version, currently 00 |
| trace-id | 4bf92f3577b34da6a3ce929d0e0e4736 | The ID shared by every span in this request |
| parent-id | 00f067aa0ba902b7 | The span ID of the caller, which becomes the parent |
| trace-flags | 01 | 01 means sampled, so the caller is recording this trace |
| tracestate (separate header) | vendor=abc123 | Optional vendor specific data that travels along |
| baggage (separate header) | tenant=seller-4821 | Optional key value pairs you choose to pass to every service |

You can test a service by sending the header yourself. If propagation works, the server span for this call will appear in Tempo under exactly this trace ID.

```bash
curl -s -o /dev/null -w '%{http_code}\n' \
  -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01' \
  https://shipment-api-logistics.apps.prod.example.com/api/shipments/health
```

*Send a known trace ID, then search Tempo for it with TraceQL: { trace:id = "4bf92f3577b34da6a3ce929d0e0e4736" }.*

> **Note**
> 
> Baggage is sent in clear text to every downstream service, including third party APIs if your HTTP client is instrumented. Never put tokens, phone numbers or other personal data in baggage.

---

## 3. How Context Travels Through Dev's System

![Context propagation across Dev's system in two rows. First row: the mobile app starts trace 4bf9; the API gateway forwards the traceparent header; shipment-api extracts the context, then injects it into the next call. Second row: the Kafka topic carries traceparent in message headers, highlighted in yellow; label-worker extracts the context from the message; and the final black node, the courier API call, still has the same trace ID.](../images/openshift-distributed-tracing/1796023301599-600781398.png)

*Every hop extracts the context it receives and injects it into the next call. Queues carry it in message headers.*

| Hop | Carrier | Who handles it |
|---|---|---|
| HTTP and gRPC calls | traceparent request header | Instrumentation libraries for most frameworks, automatically |
| API gateways and proxies | Must forward the header unchanged | Gateway config or its own tracing support |
| Kafka, AMQ Streams, RabbitMQ | Message headers | Messaging instrumentation, or your code |
| Service mesh sidecars | Sidecars add their own spans | The app must still copy incoming headers to outgoing calls |
| Batch jobs and cron | No caller, so a new trace starts | Link to the triggering trace if one exists |

The gateway at Dev's company was a small Node.js service that built new outgoing requests and copied only a fixed list of headers. `traceparent` was not on the list. One line of config fixed the first break.

---

## 4. Propagation in Code: Kafka Messages

HTTP propagation is usually automatic. Queues are where teams forget. This is how the Python side of Dev's system passes context through Kafka with the `inject` and `extract` functions from the OpenTelemetry API.

```python
from confluent_kafka import Producer
from opentelemetry import trace
from opentelemetry.propagate import extract, inject

tracer = trace.get_tracer("label-pipeline")
producer = Producer({"bootstrap.servers": "events-kafka-bootstrap.kafka.svc:9092"})


def publish_label_request(shipment_id, payload):
    with tracer.start_as_current_span("send label-requests", kind=trace.SpanKind.PRODUCER) as span:
        span.set_attribute("messaging.system", "kafka")
        span.set_attribute("messaging.destination.name", "label-requests")
        carrier = {}
        inject(carrier)
        headers = [(key, value.encode()) for key, value in carrier.items()]
        producer.produce("label-requests", key=shipment_id, value=payload, headers=headers)
        producer.flush()


def create_label(payload):
    return len(payload)


def handle_message(msg):
    carrier = {key: value.decode() for key, value in (msg.headers() or [])}
    ctx = extract(carrier)
    with tracer.start_as_current_span("process label-requests", context=ctx, kind=trace.SpanKind.CONSUMER):
        create_label(msg.value())
```

*The producer writes traceparent into the message headers. The consumer reads it back and starts its span inside the same trace.*

- **inject(carrier):** writes `traceparent`, and `tracestate` or `baggage` if present, into a dictionary using the configured propagators.
- **extract(carrier):** reads those headers back into a context object.
- **context=ctx:** makes the consumer span a child of the producer span, so the trace continues even though minutes may pass between send and process.

After both fixes, one booking became one trace with 11 spans. The slow ones showed the worker waiting 38 seconds inside the courier API span, with three retries to the same partner endpoint.

---

## 5. Sampling: Head and Tail

Recording every request is rarely worth it. Sampling decides which traces to keep, and there are two places to decide.

|  | Head sampling | Tail sampling |
|---|---|---|
| Where it decides | In the SDK, when the root span starts | In the collector, after the trace is complete |
| What it knows | Only the trace ID, nothing about the outcome | Every span, including errors and total duration |
| Typical config | OTEL_TRACES_SAMPLER=parentbased_traceidratio | tail_sampling processor in the collector |
| Cost | Cheapest, unwanted spans are never sent | Every span reaches the collector and waits in memory |
| Risk | May drop the rare slow or failed request | Needs all spans of a trace on the same collector instance |

Dev wanted every failed booking and every slow one, plus a small sample of normal traffic. Only tail sampling can do that, because only at the end does the collector know a trace failed.

![Tail sampling inside the collector, top to bottom. Spans arrive from every service, then are buffered by trace ID for 10 seconds. Then policies are checked on the whole trace, highlighted in yellow. Three outcomes: traces with an error are always kept, traces slower than 2 seconds are always kept, both in black; everything else is kept at 10%.](../images/openshift-distributed-tracing/1796023302375-661169658.png)

*Tail sampling waits for the whole trace, then keeps what matters.*

---

## 6. Setting It Up on OpenShift

On OpenShift, the collector is an `OpenTelemetryCollector` resource managed by the Red Hat build of OpenTelemetry Operator. This is the tail sampling collector Dev deployed. The tail sampling processor is part of the Red Hat build, but check its support level in the documentation for your version before relying on it in production.

```yaml
apiVersion: opentelemetry.io/v1beta1
kind: OpenTelemetryCollector
metadata:
  name: otel
  namespace: observability
spec:
  mode: deployment
  replicas: 1
  config:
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
        limit_percentage: 75
        spike_limit_percentage: 15
      tail_sampling:
        decision_wait: 10s
        num_traces: 50000
        policies:
          - name: keep-errors
            type: status_code
            status_code:
              status_codes: [ERROR]
          - name: keep-slow
            type: latency
            latency:
              threshold_ms: 2000
          - name: sample-rest
            type: probabilistic
            probabilistic:
              sampling_percentage: 10
      batch: {}
    exporters:
      otlp:
        endpoint: tempo-prod-distributor.observability.svc:4317
        tls:
          insecure: true
    service:
      pipelines:
        traces:
          receivers: [otlp]
          processors: [memory_limiter, tail_sampling, batch]
          exporters: [otlp]
```

*One replica on purpose: tail sampling needs every span of a trace in the same collector. To scale out, put a first layer of collectors with the load balancing exporter, routing by trace ID, in front of this one.*

The operator creates Services named after the collector. Apps send spans to `otel-collector`. On a cluster with this collector, the output looks like this; your IPs and ages will differ.

```bash
oc get svc -n observability -l app.kubernetes.io/component=opentelemetry-collector
```

```plaintext
NAME                        TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)             AGE
otel-collector              ClusterIP   172.30.118.42    <none>        4317/TCP,4318/TCP   41d
otel-collector-headless     ClusterIP   None             <none>        4317/TCP,4318/TCP   41d
otel-collector-monitoring   ClusterIP   172.30.77.190    <none>        8888/TCP            41d
```

Because the SDKs now hand every trace to the collector, set the head sampler in each app to keep everything, `OTEL_TRACES_SAMPLER=parentbased_always_on`, and let the collector decide. Mixing a 10% head sampler with tail sampling means the collector never sees 90% of the errors.

---

## 7. Dev's Fix, Start to Finish

1. **Prove the break:** send a request with a known `traceparent` through the gateway and search Tempo for that trace ID. Only the gateway span appears.
2. **Fix the gateway:** add `traceparent`, `tracestate` and `baggage` to its forwarded header list.
3. **Fix the queue:** inject context into Kafka headers in `shipment-api` and extract it in `label-worker`.
4. **Verify:** one booking now shows as one trace with 11 spans from phone to courier API.
5. **Move sampling to the tail:** apps switch to `parentbased_always_on` and the collector keeps errors, slow traces and 10% of the rest.
6. **Find the real problem:** slow traces all show three retries to one courier partner endpoint. The team adds a 5 second timeout and a fallback partner.

> 💡 **What changed**
> 
> Label delays over 40 seconds dropped from 3% of bookings to under 0.2%, and trace storage fell from 380 GB to about 41 GB a day. Every error and every slow booking was still recorded, because the decision moved to where the full trace was visible.

---

## 8. Common Myths

**✅ Pros**

- Reality: a service mesh adds spans for network hops, but the app must still copy headers from incoming to outgoing calls.
- Reality: context crosses Kafka and other queues through message headers, so async flows can be one trace.
- Reality: tail sampling keeps all errors and slow requests while cutting storage sharply.
- Reality: W3C Trace Context is the default today; B3 and Jaeger headers are only for older systems.

**❌ Cons**

- Myth: installing a service mesh gives you complete distributed traces for free.
- Myth: tracing stops at the first message queue.
- Myth: sampling always means losing the traces you need most.
- Myth: every vendor uses its own header, so mixing tools never works.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Gateway strips unknown headers | Every request starts a new trace after the gateway | Forward traceparent, tracestate and baggage |
| Not extracting context in consumers | Async work shows up as separate traces | Extract from message headers before starting the span |
| Head 10% plus tail sampling | The collector never sees most errors | Use parentbased_always_on when the tail decides |
| Many replicas of a tail sampling collector | Spans of one trace split, decisions are wrong | Route by trace ID with the load balancing exporter |
| Personal data in baggage | It leaks to every downstream and third party call | Keep baggage to safe IDs like tenant or region |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is context propagation? | Inject on the caller, extract on the receiver, traceparent carries trace ID and parent span ID |
| Explain the traceparent header. | Version, 32 hex trace ID, 16 hex parent ID, flags with 01 meaning sampled |
| How do you trace across Kafka? | Put the context in message headers, producer and consumer spans, extract before processing |
| Head versus tail sampling? | Where the decision is made, what is known, cost, and the same instance requirement for tail |
| Traces are broken into pieces. Where do you look? | Send a known traceparent, find the hop where the trace ID changes, check gateways and queues |

#### A weak answer and a strong one

> Distributed tracing means every service sends its traces to Jaeger, and then you can see them all.

> Distributed tracing keeps one request as one trace across services by propagating context. The caller injects a W3C traceparent header with the trace ID and its span ID, and the receiver extracts it so its spans become children. For Kafka we put the same header in message headers. On OpenShift we send spans to the Red Hat build of OpenTelemetry collector, which does tail sampling to keep every error and slow trace, and stores them in TempoStack. I once fixed broken traces caused by a gateway that dropped the header.

The weak answer describes collecting traces, not connecting them. The strong one explains propagation, covers async messaging and sampling, and ends with a real fix.

---

## 11. Try This Today

About 30 minutes on your laptop, free, with Podman or Docker.

- **Start a local backend:** run `podman run --rm -d --name jaeger -p 16686:16686 -p 4318:4318 docker.io/jaegertracing/jaeger:latest` and open `http://localhost:16686`.
- **Two services:** write two tiny Flask apps where app A calls app B with `requests`. Install `opentelemetry-distro` and `opentelemetry-exporter-otlp`, run `opentelemetry-bootstrap -a install`, then start each app with `opentelemetry-instrument` and `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318`.
- **See one trace:** call app A and find a single trace with spans from both services.
- **Break it on purpose:** restart app A with `OTEL_PROPAGATORS=none`. Now app B starts its own trace, which is exactly what a header dropping gateway does.

---

## 12. Key Takeaways

- Distributed tracing works only if every hop passes the context on.
- The W3C traceparent header carries version, trace ID, parent span ID and the sampled flag.
- Callers inject, receivers extract; for queues the context goes into message headers.
- Head sampling is cheap but blind; tail sampling sees the whole trace and keeps errors and slow requests.
- On OpenShift, an OpenTelemetryCollector with tail sampling sends the kept traces to TempoStack.
- Next up is **OpenTelemetry**, which explains the API, SDKs, collector and operator that make all of this work on OpenShift.
