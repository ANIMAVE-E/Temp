# Span

*Monitoring & Logging › Distributed Tracing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-span

Ayaan was a platform engineer at a logistics company in Chennai that moved about 3 lakh parcels a day for online sellers. The team sent traces to a paid observability vendor, and the monthly tracing bill sat at around ₹45,000. Then one month it arrived at ₹3.1 lakh. Finance wanted an answer by Friday, and the CTO forwarded the invoice to Ayaan with one word: *why?*

Digging in took a day. A developer had wrapped the code that processes each parcel in a manifest inside its own span, to "see everything". A single manifest at the Ambattur hub had 8,000 parcels, so a single trace now had more than 8,000 spans. Worse, every span name included the parcel ID, like `process parcel PCL-88213`, so search and grouping in the vendor UI were useless. And when the cash on delivery wallet API timed out, the span still showed green because nobody set an error status. More data, less insight, six times the cost. The fix started with understanding the humble span.

![Map of this topic. A black header node labelled Span points to a dashed box with six parts. Yellow: what a span is, one timed unit of work. Yellow: spans in code, with attributes, events and status. White: anatomy, IDs, timing and kind. White: names and volume, Ayaan's tracing bill. White: span kinds, server, client and producer. Grey: interview questions, what they really ask.](../images/monitoring-logging-span/1796024039631-816559710.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Span Actually Is

> 💡 **In one line**
> 
> A span is one named, timed unit of work inside a trace, such as an incoming request, an outgoing call or a database query, carrying its own ID, its parent's ID, a start and end time, attributes, events and a status.

In the last topic, a trace was the whole chart. A span is one bar on that chart. Every span answers four questions: what was done (name), when and for how long (timing), in what context (attributes) and whether it worked (status).

Most spans in a real system are created for you by auto instrumentation: one for each incoming HTTP request, each outgoing call, each database query and each message sent or received. You add your own spans only where business logic needs to be visible, like building a manifest or applying a discount.

---

## 2. Anatomy of a Span

![What a span carries, in two rows. First row, left to right: identity, highlighted in yellow, with trace ID, span ID and parent span ID. Name and kind, for example POST /orders as a SERVER span. Timing, with start, end and duration. Second row, left to right: attributes, key value details. Events and links, timed notes and pointers to other traces. Finally status in black, which is Unset, Ok or Error.](../images/monitoring-logging-span/1796024040339-214650998.png)

*Every span, from every language and every tool, carries these same fields.*

| Field | Example | Why it matters |
|---|---|---|
| Trace ID | 5b8aa5a2d2c872e8321cf37308d69df2 | Puts the span in the right trace |
| Span ID | 051581bf3cb55c13 | Identifies this span, 8 bytes as 16 hex characters |
| Parent span ID | 6e0c63257de34c92 | Places the span in the tree; empty for the root |
| Name | POST /orders | Groups similar work; must stay low cardinality |
| Kind | SERVER | Says which side of a call this span is on |
| Start and end time | 09:12:04.118 to 09:12:04.402 | Gives the duration, 284 ms here |
| Attributes | http.response.status_code = 503 | Searchable details for this one operation |
| Events | exception at 09:12:04.401 | Timed notes inside the span |
| Status | Error, wallet API timed out | Marks failure so error searches find it |

---

## 3. Span Kinds

The kind tells the backend how spans relate across services. A call between two services produces two spans: a CLIENT span in the caller and a SERVER span in the callee. Backends use that pair to draw service maps.

![A request flowing through span kinds in two rows. First row, left to right: a SERVER span when orders-api gets a POST. A CLIENT span, highlighted in yellow, when orders-api calls payments. A SERVER span when payments handles it. Second row, left to right: a PRODUCER span, highlighted in yellow, when payments publishes an event. A CONSUMER span when the notifier reads from Kafka. An INTERNAL span in black when the notifier builds the SMS.](../images/monitoring-logging-span/1796024041001-515513109.png)

*Each hop between services is a CLIENT and SERVER pair, or a PRODUCER and CONSUMER pair for messages.*

| Kind | Created when | Example |
|---|---|---|
| SERVER | Your service receives a synchronous request | Flask handling POST /orders |
| CLIENT | Your service makes a synchronous call out | requests calling payments, a PostgreSQL query |
| PRODUCER | Your service sends a message to a queue or topic | Publishing order.paid to Kafka |
| CONSUMER | Your service receives a message | The notifier reading from Kafka or SQS |
| INTERNAL | Work inside one service, no remote call | build_manifest, render an SMS template |

> **Note**
> 
> INTERNAL is the default when you create a span in code without a kind. That is right for business logic, but not for a hand written HTTP call.

---

## 4. Attributes and Semantic Conventions

Attributes are key value pairs on a span. OpenTelemetry **semantic conventions** fix the names, so every language and every backend agrees on what a field means. Use them instead of inventing your own.

| Area | Attribute | Example value |
|---|---|---|
| HTTP | http.request.method | POST |
| HTTP | http.route | /orders/{id} |
| HTTP | http.response.status_code | 503 |
| Database | db.system.name | postgresql |
| Database | db.query.text | SELECT * FROM parcels WHERE hub_id = $1 |
| Messaging | messaging.system | kafka |
| Errors | error.type | TimeoutError |

Older instrumentation versions used names like `http.method`, `http.status_code` and `db.statement`. You will still see them in older services, so check which names your dashboards and queries expect.

For your own business data, use a clear prefix such as `manifest.parcel_count` or `order.id`. Unlike metric labels, span attributes can safely hold high cardinality values like an order ID, because they are stored per span, not as a separate time series.

---

## 5. Creating Spans in Code

Here is a small Python program using the OpenTelemetry SDK. It prints spans to the console, which is the easiest way to see exactly what a span contains. It creates one INTERNAL span for the whole manifest and one CLIENT span for the wallet call, and it handles a timeout properly.

```python
import time

from opentelemetry import trace
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import ConsoleSpanExporter, SimpleSpanProcessor
from opentelemetry.trace import SpanKind, Status, StatusCode

provider = TracerProvider(resource=Resource.create({"service.name": "dispatch"}))
provider.add_span_processor(SimpleSpanProcessor(ConsoleSpanExporter()))
trace.set_tracer_provider(provider)
tracer = trace.get_tracer("dispatch.manifest")


def call_wallet(order_id):
    time.sleep(0.28)
    raise TimeoutError("wallet API timed out")


def charge_cod(order_id):
    with tracer.start_as_current_span("charge_cod_wallet", kind=SpanKind.CLIENT) as span:
        span.set_attribute("order.id", order_id)
        try:
            call_wallet(order_id)
        except TimeoutError as exc:
            span.record_exception(exc)
            span.set_status(Status(StatusCode.ERROR, str(exc)))
            span.add_event("fallback", {"order.status": "cod_pending"})


def build_manifest(parcels):
    with tracer.start_as_current_span("build_manifest") as span:
        span.set_attribute("manifest.parcel_count", len(parcels))
        span.set_attribute("manifest.hub", "chennai-ambattur")
        for parcel in parcels:
            parcel["route"] = "R-" + parcel["pincode"][:3]
        charge_cod(parcels[0]["order_id"])


build_manifest([{"order_id": "ORD-55120", "pincode": "600053"} for _ in range(8000)])
```

*manifest.py. Install with pip install opentelemetry-sdk, then run python3 manifest.py.*

The child span ends first, so it prints first. Trimmed output from the console exporter looks like this; your IDs and times will differ.

```plaintext
{
    "name": "charge_cod_wallet",
    "context": {
        "trace_id": "0x5b8aa5a2d2c872e8321cf37308d69df2",
        "span_id": "0x051581bf3cb55c13",
        "trace_state": "[]"
    },
    "kind": "SpanKind.CLIENT",
    "parent_id": "0x6e0c63257de34c92",
    "start_time": "2026-11-30T09:12:04.118223Z",
    "end_time": "2026-11-30T09:12:04.402987Z",
    "status": {
        "status_code": "ERROR",
        "description": "wallet API timed out"
    },
    "attributes": {
        "order.id": "ORD-55120"
    },
    "events": [
        {
            "name": "exception",
            "attributes": {
                "exception.type": "TimeoutError",
                "exception.message": "wallet API timed out"
            }
        },
        {
            "name": "fallback",
            "attributes": {
                "order.status": "cod_pending"
            }
        }
    ]
}
```

- **start_as_current_span:** starts a span, makes it the active one so child spans attach to it, and ends it when the block exits.
- **record_exception:** adds an `exception` event with the type, message and stack trace.
- **set_status:** marks the span as failed. Recording an exception alone does not do this when you catch the error yourself.
- **add_event:** adds a timed note inside the span, here the fallback decision.

---

## 6. Good Span Names and the Right Number of Spans

Span names are used to group, search and build latency charts. A name must describe a *kind* of operation, not one instance of it. Put the instance details in attributes.

| Bad span name | Good span name | Where the detail goes |
|---|---|---|
| GET /orders/98123 | GET /orders/{id} | url.path or order.id attribute |
| process parcel PCL-88213 | build_manifest | manifest.parcel_count attribute |
| query for user 4471 | SELECT parcels | db.query.text with placeholders |
| send SMS to 98xxxxxx10 | send_sms | No phone numbers anywhere, ever |

Volume matters just as much. Create spans for operations that take real time or cross a boundary, not for every loop iteration. As a safety net, the OpenTelemetry SDKs cap what one span can hold, and you can tune the caps with environment variables.

```bash
export OTEL_SPAN_ATTRIBUTE_COUNT_LIMIT=128
export OTEL_SPAN_EVENT_COUNT_LIMIT=128
export OTEL_SPAN_LINK_COUNT_LIMIT=128
export OTEL_ATTRIBUTE_VALUE_LENGTH_LIMIT=4096
```

*128 is the default for the three count limits. The value length limit has no default, so long SQL or payloads are kept in full unless you set one.*

---

## 7. Ayaan's Tracing Bill, Fixed

With the basics clear, Ayaan worked through the problem with the dispatch team in one afternoon.

1. **Find the noisy service:** the vendor's usage page showed 82 percent of spans came from dispatch.
2. **Open one trace:** a single manifest trace held 8,014 spans, nearly all named `process parcel ...`.
3. **Remove the loop spans:** one `build_manifest` span with a `manifest.parcel_count` attribute replaced 8,000 of them.
4. **Fix the names:** parcel and order IDs moved from span names into attributes.
5. **Mark failures:** the wallet call got a CLIENT kind, `record_exception` and an Error status.
6. **Check the result:** manifest traces dropped to 14 spans, wallet timeouts showed up in error searches and a new alert, and the next bill came in at ₹52,000.

> 💡 **The lesson behind the bill**
> 
> Spans are not free logging. Each one should mark a meaningful, timed piece of work with a stable name. Details belong in attributes, failures belong in status, and loops belong inside one span, not across thousands.

---

## 8. Common Myths

**✅ Pros**

- Reality: a few well named spans per service tell a clearer story than thousands.
- Reality: recording an exception adds an event; you must also set the Error status when you handle it.
- Reality: high cardinality values are fine as span attributes, just not in span names.
- Reality: auto instrumentation creates most spans; you add only the business ones.

**❌ Cons**

- Myth: more spans always mean better visibility.
- Myth: if an exception is recorded, the span is automatically marked as failed.
- Myth: you must never put IDs like order numbers on spans.
- Myth: every span has to be written by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A span per loop iteration | Huge traces, dropped spans and big bills | One span around the loop with a count attribute |
| IDs inside span names | Grouping and latency charts break | Use templates like GET /orders/{id}, IDs in attributes |
| Catching errors without set_status | Failed calls look green | Call set_status with StatusCode.ERROR |
| Forgetting to end manual spans | Spans never export or show wrong durations | Use with blocks or end spans in finally |
| Putting secrets or phone numbers in attributes | Personal data leaks to the tracing vendor | Never record tokens, passwords or personal data |

---

## 10. Interview Questions on This Topic

Span questions test whether you have actually instrumented code, not just viewed dashboards.

| Question | What a strong answer includes |
|---|---|
| What does a span contain? | IDs, parent, name, kind, timing, attributes, events, links, status |
| Explain span kinds | SERVER and CLIENT pairs, PRODUCER and CONSUMER, INTERNAL as default |
| Span name vs attribute? | Low cardinality names, high cardinality detail in attributes |
| How do you record an error? | record_exception plus set_status Error; HTTP 5xx rules in instrumentation |
| What are semantic conventions? | Standard attribute names like http.response.status_code so tools agree |

#### A weak answer and a strong one

> A span is a part of a trace that shows how long something took.

> A span is one timed operation in a trace. It has a trace ID, its own span ID, a parent span ID, a low cardinality name, a kind, start and end times, attributes, events and a status. A remote call gives a CLIENT span in the caller and a SERVER span in the callee. We once cut a tracing bill from ₹3.1 lakh to ₹52,000 by replacing per parcel spans with one span and a count attribute, and moving IDs out of span names.

The second answer lists the real fields, explains kinds and shows the candidate understands the cost of bad spans.

---

## 11. Try This Today

This needs only Python 3 and about 20 minutes. No account or cloud resource is required.

- **Run it:** save the program from section 5 as `manifest.py`, install `opentelemetry-sdk` in a virtual environment and run it.
- **Read the output:** match each field to the anatomy table: IDs, parent, kind, timing, status and events.
- **Break it:** remove the `set_status` line and see the status turn back to UNSET even though the exception event is still there.
- **Make it noisy:** put a span inside the parcel loop with 100 parcels and count the spans printed. Then remove it again.
- **Send it to Jaeger:** swap the console exporter for the OTLP exporter and view the same spans in the Jaeger lab.

---

## 12. Key Takeaways

- A span is one named, timed unit of work with its own ID and a pointer to its parent.
- Span kinds describe each side of a call: SERVER and CLIENT, PRODUCER and CONSUMER, or INTERNAL.
- Use semantic convention attribute names and keep high cardinality detail in attributes, never in names.
- When you handle an error, record the exception and set the Error status.
- Spans around loops, not inside them, keep traces readable and bills sane.
- Next up is **Context Propagation**, which shows how the trace ID and parent span ID travel between services in headers and message metadata, and what breaks when they do not.
