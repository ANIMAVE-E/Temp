# Traces

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-traces

Inaya was a platform engineer at a travel booking company in Gurugram. The booking flow ran on an OpenShift cluster with 7 microservices: a gateway, checkout, cart, coupon, payment, inventory and notification. During the Diwali sale, the support team reported that checkout was taking 6 to 7 seconds for some customers. The Grafana dashboard agreed. The p95 latency of `POST /checkout` had jumped from 480 ms to 6.4 seconds, and about 8% of carts were being abandoned at that step.

Metrics told Inaya that checkout was slow. They did not say why. The logs of all 7 services showed nothing unusual: no exceptions, no errors, just normal lines. Each team said the same thing in the war room: "Our service looks fine." After 90 minutes of guessing, someone suggested restarting the coupon service. Nothing changed, and the sale was losing roughly ₹4 lakh of bookings every hour.

What Inaya needed was a picture of one slow request, showing every step it took and how long each step lasted. That picture is called a trace, and this lesson teaches you to read one, create one and find one on OpenShift.

![Map of this topic. A black header node, Traces, points to a dashed box with six parts in two rows. What a trace is, one request end to end. Span anatomy, ids, timing and attributes. Reading a waterfall, find the slow span. Spans in code, a Python SDK example. Traces on OpenShift, collector, Tempo and console. Interview questions, what they really ask.](../images/openshift-traces/1796023123290-335140549.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Trace Actually Is

> 💡 **In one line**
> 
> A trace is the recorded journey of a single request through your system, made of timed steps called spans that share one trace ID, so you can see exactly where the time went and where an error started.

Think of a courier parcel from Mumbai to Jaipur. The tracking page shows every hop: picked up, reached the Bhiwandi hub, left the hub, reached Jaipur, out for delivery. Each hop has a time. If the parcel is late, you can see which hop took two days. A trace does the same for a request. Each hop is a **span**, and the tracking number is the **trace ID**.

Metrics answer *how many* and *how fast on average*. Logs answer *what happened inside one service*. A trace answers *what happened to this one request across every service it touched*. That is the question Inaya could not answer during the sale.

---

## 2. Anatomy of a Span

Every span is a small record with a fixed set of fields. These names come from the OpenTelemetry specification, which the OpenShift tracing stack uses.

| Field | Example | What it tells you |
|---|---|---|
| Trace ID | 4bf92f3577b34da6a3ce929d0e0e4736 | Which request this span belongs to. 16 bytes, shown as 32 hex characters |
| Span ID | 00f067aa0ba902b7 | This step's own ID. 8 bytes, shown as 16 hex characters |
| Parent span ID | 53995c3f42cd8ad8 | Which span called this one. The root span has none |
| Name | POST /checkout | A short, low cardinality label for the operation |
| Kind | SERVER, CLIENT, INTERNAL, PRODUCER, CONSUMER | Whether the span received a call, made a call or did local work |
| Start and end time | 06:12:41.118 to 06:12:47.538 | Duration, the number you usually care about first |
| Attributes | http.request.method=POST, http.response.status_code=200 | Key value details for searching and filtering |
| Events | "coupon validated" at 06:12:47.40 | Timestamped moments inside the span, like a mini log line |
| Status | Unset, Ok or Error | Whether the operation failed |

The service name is not stored on each span. It sits on the **resource**, the description of the process that produced the spans, as `service.name`. On OpenShift the resource usually also carries `k8s.namespace.name` and `k8s.pod.name`, which lets you jump from a slow span straight to the pod.

> **Note**
> 
> Keep span names low cardinality. `GET /orders/{id}` is a good name. `GET /orders/98213` is a bad one, because every order ID creates a new name and search becomes useless. Put the actual ID in an attribute if you need it.

---

## 3. Reading a Trace Waterfall

Tracing tools show a trace as a waterfall: one row per span, indented under its parent, with a bar for its timing. This is the slow checkout trace Inaya finally pulled, shown as text. The layout is the same in the OpenShift console and in the Jaeger UI that Tempo can expose.

```plaintext
Trace 4bf92f3577b34da6a3ce929d0e0e4736   duration 6.42s   spans 8
OFFSET   DURATION  SERVICE       SPAN
0ms      6.42s     checkout-api  POST /checkout
12ms     40ms      checkout-api    SELECT shop.cart_items
55ms     2.00s     checkout-api    GET coupon-svc   status=Error  context deadline exceeded
2.06s    2.00s     checkout-api    GET coupon-svc   status=Error  context deadline exceeded
4.07s    1.93s     checkout-api    GET coupon-svc   status=Unset
4.08s    1.91s     coupon-svc        GET /validate
4.08s    1.90s     coupon-svc          SELECT shop.coupons
6.02s    310ms     payment-svc     POST /payments/intent
```

Read it top down. The root span took 6.42 seconds. Inside it, the cart query took 40 ms and the payment call 310 ms, so they are innocent. The checkout service called the coupon service three times. The first two calls hit a 2 second client timeout, and the third one succeeded after 1.93 seconds. Inside the coupon service, almost all of that time was one database query.

![Span tree of the slow checkout trace. The black root span is POST /checkout in checkout-api, 6.42 seconds. It has three children: SELECT cart_items, 40 ms; GET coupon-svc, 3 attempts, 5.95 seconds, highlighted in yellow; and POST /payments/intent in payment-svc, 310 ms. The coupon call has a child GET /validate, the coupon-svc server span, whose child SELECT coupons is a full table scan of 1.9 seconds, also yellow.](../images/openshift-traces/1796023124997-244995552.png)

*The parent and child links turn a list of timings into a tree that points at the culprit.*

That is why every service looked fine on its own. The coupon service answered every request it received, just slowly. Checkout logged nothing because retries were silent. Only the trace showed the full chain: a slow query, a timeout, two retries, and six seconds for the customer.

---

## 4. Traces, Metrics and Logs Side by Side

|  | Metrics | Logs | Traces |
|---|---|---|---|
| Unit of data | A number over time | A line of text or JSON | A tree of spans for one request |
| Best question | Is something wrong, and how bad? | What did this service say? | Where did this request spend its time? |
| Cost per request | Almost nothing | Medium | Highest, so usually sampled |
| OpenShift tool | Prometheus, Thanos Querier | Vector, LokiStack | OpenTelemetry collector, TempoStack |
| Inaya's sale | Showed p95 at 6.4 s | Showed nothing unusual | Showed the coupon query and retries |

The three signals work best together. A metric alert tells you something is wrong, a trace shows which hop is slow, and the logs of that one pod, filtered by trace ID, explain the detail.

---

## 5. Creating Spans in Code

Most teams get spans automatically from instrumentation libraries, which a later lesson covers. Writing a few by hand once is the fastest way to understand them. This uses the OpenTelemetry Python SDK and prints spans to the terminal instead of sending them anywhere.

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install opentelemetry-sdk
```

*Install the SDK in a virtual environment on your laptop.*

```python
import time

from opentelemetry import trace
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import ConsoleSpanExporter, SimpleSpanProcessor

provider = TracerProvider(resource=Resource.create({"service.name": "checkout-api"}))
provider.add_span_processor(SimpleSpanProcessor(ConsoleSpanExporter()))
trace.set_tracer_provider(provider)
tracer = trace.get_tracer("checkout")


def apply_coupon(code):
    with tracer.start_as_current_span("apply_coupon") as span:
        span.set_attribute("coupon.code", code)
        time.sleep(0.2)
        span.add_event("coupon validated")


with tracer.start_as_current_span("POST /checkout", kind=trace.SpanKind.SERVER) as root:
    root.set_attribute("cart.items", 3)
    apply_coupon("DIWALI50")
```

*trace_demo.py: a root SERVER span with one child span, an attribute on each and an event on the child.*

Run it with `python3 trace_demo.py`. The child span ends first, so it prints first. This is the child, trimmed to the useful fields; your IDs and times will differ.

```plaintext
{
    "name": "apply_coupon",
    "context": {
        "trace_id": "0x4bf92f3577b34da6a3ce929d0e0e4736",
        "span_id": "0x00f067aa0ba902b7",
        "trace_state": "[]"
    },
    "kind": "SpanKind.INTERNAL",
    "parent_id": "0x53995c3f42cd8ad8",
    "start_time": "2026-11-30T06:12:41.118204Z",
    "end_time": "2026-11-30T06:12:41.318611Z",
    "status": {
        "status_code": "UNSET"
    },
    "attributes": {
        "coupon.code": "DIWALI50"
    },
    "events": [
        {
            "name": "coupon validated",
            "timestamp": "2026-11-30T06:12:41.318552Z",
            "attributes": {}
        }
    ]
}
```

Notice three things. The `parent_id` is the span ID of `POST /checkout`, printed next. Both spans share the same `trace_id`. And the span took about 200 ms, matching the `sleep`. You never pass IDs around yourself; `start_as_current_span` keeps track of the current span and makes new spans its children.

---

## 6. Where Traces Live on OpenShift

On OpenShift, the supported tracing stack has two Red Hat operators. The **Red Hat build of OpenTelemetry** runs the collector that receives spans. The **Tempo Operator**, part of Red Hat OpenShift distributed tracing platform, runs `TempoStack`, which stores traces in object storage such as Amazon S3 or OpenShift Data Foundation. With the Cluster Observability Operator's distributed tracing UI plugin enabled, traces appear in the web console under **Observe, Traces**. The older Jaeger based distributed tracing platform has reached end of life, so new setups use Tempo.

![How a trace reaches an engineer on OpenShift, in two rows. First row: the app pod, where the SDK creates spans; the OpenTelemetry collector, which receives OTLP on port 4317; and TempoStack, which stores traces in S3, highlighted in yellow. Second row: Observe, Traces in the web console, where you search with TraceQL; and the final black node, slow span found, fix with evidence.](../images/openshift-traces/1796023126070-829598277.png)

*Spans leave the pod over OTLP, are stored by Tempo and come back to you through the console.*

An app only needs to know where the collector is. The standard OpenTelemetry environment variables work in every supported language.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: shop
spec:
  replicas: 3
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      containers:
        - name: checkout-api
          image: image-registry.openshift-image-registry.svc:5000/shop/checkout-api:2.4.1
          ports:
            - containerPort: 8080
          env:
            - name: OTEL_SERVICE_NAME
              value: checkout-api
            - name: OTEL_EXPORTER_OTLP_ENDPOINT
              value: http://otel-collector.observability.svc:4318
            - name: OTEL_EXPORTER_OTLP_PROTOCOL
              value: http/protobuf
            - name: OTEL_TRACES_SAMPLER
              value: parentbased_traceidratio
            - name: OTEL_TRACES_SAMPLER_ARG
              value: "0.2"
```

*OTEL_SERVICE_NAME names the service, the endpoint points at the collector Service, and the sampler keeps 20% of new traces.*

- **OTEL_SERVICE_NAME:** becomes `service.name` on every span. Without it many SDKs report `unknown_service`.
- **OTEL_EXPORTER_OTLP_ENDPOINT:** the collector address. Port 4317 is OTLP over gRPC and 4318 is OTLP over HTTP.
- **OTEL_TRACES_SAMPLER:** `parentbased_traceidratio` keeps a fraction of new traces and follows the caller's decision for the rest, so a trace is never half recorded.

---

## 7. Finding the Slow Trace

Tempo is searched with **TraceQL**. Curly braces select spans, and conditions use intrinsic fields like `duration`, `status` and `name`, plus attributes with a `resource.` or `span.` prefix.

```plaintext
{ resource.service.name = "checkout-api" && name = "POST /checkout" && duration > 2s }

{ resource.service.name = "checkout-api" && kind = client && status = error }

{ span.http.response.status_code >= 500 && resource.k8s.namespace.name = "shop" }
```

*Slow checkouts, failing outgoing calls, and server errors in one namespace.*

The first query is the one Inaya ran. It returned 214 matching traces in the last 30 minutes, and every one of them had the same pattern of two timed out coupon calls. This is how the fix went, start to finish, in 25 minutes.

1. **Search:** run the first TraceQL query in Observe, Traces for the last 30 minutes.
2. **Open the slowest trace:** the waterfall shows three coupon calls and one long database span.
3. **Confirm the pattern:** open five more traces. All show the same `SELECT shop.coupons` at about 1.9 seconds.
4. **Check the query:** the coupon team runs `EXPLAIN` and sees a sequential scan on 3.2 million rows. A new sale coupon format had bypassed the index.
5. **Fix:** add the missing index on `coupons(code)` and cap checkout's coupon retries at one.
6. **Verify:** new traces show `SELECT shop.coupons` at 3 ms and `POST /checkout` back at 450 ms.

> 💡 **What changed**
> 
> Nobody had to guess or restart anything. One trace replaced 90 minutes of each team defending its own dashboard, because it showed the whole request with timings that nobody could argue with.

---

## 8. Common Myths

**✅ Pros**

- Reality: a trace is useful even with two services, and becomes essential as the number grows.
- Reality: sampling keeps the cost low; 10 to 20% of traces is often enough to find patterns.
- Reality: instrumentation libraries create most spans for HTTP, gRPC and database calls without code changes.
- Reality: traces complement logs. You still read logs, just for the right pod and the right request.

**❌ Cons**

- Myth: tracing only matters for companies with hundreds of microservices.
- Myth: tracing every request is too expensive to ever run in production.
- Myth: you must rewrite your code with manual spans everywhere.
- Myth: once you have traces you can turn off application logging.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Not setting OTEL_SERVICE_NAME | Every span shows as unknown_service and search breaks | Set a clear service name per Deployment |
| Putting IDs in span names | Thousands of unique names, useless grouping | Use route templates and put IDs in attributes |
| Never setting error status | Failed calls look healthy in the waterfall | Record the exception and set status to Error |
| Sampling 100% everywhere | Storage and collector costs explode during a sale | Start with a ratio sampler, adjust with data |
| Starting spans and never ending them | Spans are never exported, traces look broken | Use with blocks or try finally so spans always end |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a trace and what is a span? | One request end to end, spans as timed steps sharing a trace ID with parent links |
| How is a trace different from logs and metrics? | Per request, across services, shows where time went; metrics aggregate, logs are per service |
| What fields does a span have? | Trace ID, span ID, parent ID, name, kind, timing, attributes, events, status |
| How would you find why p95 latency jumped? | Query slow traces, open the waterfall, look for the longest child span or retries |
| What is used for tracing on OpenShift today? | Red Hat build of OpenTelemetry collector plus TempoStack, viewed in Observe, Traces |

#### A weak answer and a strong one

> A trace is like a log that shows the request. We use Jaeger for it.

> A trace records one request across every service it touches. It is a tree of spans that share a trace ID, and each span has a parent, a kind, timings, attributes and a status. On OpenShift we send spans over OTLP to the Red Hat build of OpenTelemetry collector and store them in TempoStack. During a sale I used a TraceQL query for checkouts over 2 seconds, and the waterfall showed two timed out coupon calls caused by a missing index.

The strong answer defines the structure, names the current OpenShift stack and ends with a real search the candidate ran. That gives the interviewer something concrete to dig into.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing.

- **On your laptop:** install `opentelemetry-sdk` in a virtual environment and run the `trace_demo.py` script above.
- **Add a failure:** inside `apply_coupon`, raise an exception for one code and see how the span's status and events change in the output.
- **Add a sibling:** create a second child span called `reserve_seat` and check that both children share the root's trace ID and parent ID.
- **On a cluster:** if you have the free Red Hat Developer Sandbox or a lab cluster with tracing set up, open Observe, Traces and run a TraceQL query with `duration > 1s`.

---

## 12. Key Takeaways

- A trace is one request's journey across services, made of spans that share a trace ID.
- Each span has an ID, a parent, a kind, timings, attributes, events and a status.
- Read a waterfall top down and look for the longest child, retries and error status.
- Metrics say something is wrong, traces say where, and logs filtered by trace ID say why.
- On OpenShift, spans go over OTLP to the Red Hat build of OpenTelemetry collector and are stored in TempoStack.
- Next up is **Distributed tracing**, which shows how trace context travels between services so one request stays one trace from the gateway to the database.
