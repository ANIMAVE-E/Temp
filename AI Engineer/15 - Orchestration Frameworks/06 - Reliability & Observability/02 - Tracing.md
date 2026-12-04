# Tracing

*AI Engineer › Orchestration Frameworks › Reliability & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/tracing

Logs tell you what happened and metrics tell you how often and how fast across many requests. This lesson covers Tracing which follows one specific request through every step of the system and shows exactly where its time was spent.

![One request passing through several different services inside tracing following that exact request's full path from start to finish a clear picture of where time was actually spent along the way](../images/tracing/1785947743875-725368701.png)

*This is exactly what tracing provides: a clear complete picture of one request's journey through every service it touches.*

---

## 1. Introduction

### 1.1 What is it?

Tracing follows one specific request as it moves through multiple services in a system recording exactly how long each step along the way actually took.

### 1.2 Why does it exist?

Metrics show aggregated behaviour across many requests. They can tell you that the p95 latency jumped but not what happened inside one slow or failed request. Logs from different services are hard to stitch together by hand. Tracing exists to answer the question: for this one request what ran in what order and how long did each step take?

### 1.3 Why should you learn it?

Modern AI applications are rarely one function call. A single user question can trigger a retrieval step then two or three LLM calls then a tool call and a guardrail check. When the answer is slow wrong or expensive a trace shows exactly which step caused it. Tracing is also the foundation that latency monitoring cost tracking and LLM debugging tools are built on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Tracking a package's exact journey through every warehouse and truck it passes through tells you precisely where a delay actually happened. Tracing gives a request that same step-by-step journey showing exactly where time was spent across a multi-service system.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support chatbot started taking eight seconds to reply. The latency dashboard showed the problem but not the cause. The team added tracing and the very first slow trace showed the vector search taking 300 ms while a second LLM call that re-ranked documents took almost six seconds. They replaced that re-ranking call with a small cross-encoder and replies dropped to about two seconds.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Metrics tell you something is slow in aggregate. Tracing is needed to see exactly where inside one specific request's journey that slowness happened and which service or model call is responsible.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Trace | The complete record of one request's journey through a system |
| Span | One unit of work within a trace such as a database query or an LLM call with its own start time end time and attributes |
| Trace ID | A unique identifier shared by every span that belongs to the same request |
| Parent span | The span that started the current span. Parent links turn a flat list of spans into a tree |
| Attributes | Key value details attached to a span such as model name token counts or HTTP status |
| Context propagation | Passing the trace ID and current span ID to the next service usually in the W3C traceparent HTTP header |
| Sampling | Keeping only a fraction of traces to control storage and overhead |

### 3.2 Fundamental principles

Metrics give aggregated numbers across many requests together. Tracing follows one specific request's complete journey. Every span records its own timing and points to its parent so the whole request can be rebuilt as a tree. The two work best together: a metric alert tells you when to look and a trace tells you where to look.

![Metrics covered in the previous lesson giving aggregated numbers across many requests together compared with tracing following one specific request's complete journey through the system](../images/tracing/1785947745768-920773568.png)

*This comparison shows exactly how tracing complements metrics giving detail on one request that an aggregate number cannot show.*

### 3.3 Important components

- The trace representing one request's complete journey through the system.
- Spans each representing one step or service call within that trace with a parent link that builds the tree.
- The trace ID linking every span from the same request together.
- Span attributes and events that record useful details such as the model used token counts or an error message.
- A propagator that carries trace context across process and network boundaries.
- An exporter and a backend such as Jaeger Grafana Tempo or LangSmith that stores traces and draws them as a timeline.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A request enters the system and gets a unique trace ID.
> - The request passes through multiple services each recording a span.
> - Every span is linked together under that same trace ID.
> - The full trace shows exactly where time was spent across every service.

### 4.2 Internal processing

When a request arrives the first service creates a root span and a new trace ID. Every operation inside it opens a child span. Before calling another service the current context is written into the request headers. The next service reads that header and creates its own spans under the same trace ID. When spans finish an exporter sends them in batches to a tracing backend which joins them into one timeline.

![A request entering the system and getting a unique trace ID the request passing through multiple services each recording a span every span linked together under that same trace ID the full trace showing exactly where time was spent across every service](../images/tracing/1785947747524-223233869.png)

*This flow is exactly the practical process behind reconstructing one request's complete journey across a multi-service system.*

### 4.3 Data flow

Tracing matters for debugging multi-service systems because it shows exactly which service in a chain caused a slow or failed request reveals how much time each individual step actually took and makes a complex multi-service failure understandable quickly.

![Why tracing matters for debugging multi-service systems including showing exactly which service in a chain caused a slow or failed request revealing how much time each individual step actually took and making a complex multi-service failure understandable quickly](../images/tracing/1785947749204-17968635.png)

*Recognizing these benefits together is exactly why tracing becomes essential once a system involves more than one service working together.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client request enters a system with several internal services. Each service the request passes through records its own span under a shared trace ID and a tracing system collects and links all spans belonging to the same trace visualizing the complete request journey end to end.

![A client request entering a system with several internal services each service the request passes through recording its own span under a shared trace ID a tracing system collecting and linking all spans belonging to the same trace the complete request journey visualized end to end](../images/tracing/1785947750784-471460136.png)

*This end-to-end view is exactly how tracing reconstructs a request's full journey across multiple internal services.*

### 5.2 Component interaction

- Logging: write the trace ID into every log line so a slow trace can be matched with its detailed logs.
- Metrics: aggregate numbers tell you when something is wrong and traces explain why. Many backends can even turn span durations into latency metrics.
- Latency monitoring and error monitoring both use span timings and span error status to find the slow or failing step.
- Orchestration frameworks: LangChain and LangGraph runs can be traced automatically so every chain step tool call and model call shows up as a span.

### 5.3 Scalability considerations

Tracing systems commonly keep only a percentage of requests in very high traffic systems. Head sampling decides at the start of a request for example keep 10 percent of traces. Tail sampling decides after the request finishes so it can keep every slow or failed trace while dropping most fast successful ones. Spans should be exported in batches in the background so tracing never blocks the request itself.

### 5.4 Where it fits in production

Tracing becomes essential once a deployment involves multiple services or multiple model and tool calls per request. In LLM applications a trace is often the only practical way to see the exact prompt each step received how many tokens it used and how long each call took.

---

## 6. Examples

### 6.1 Beginner example

A beginner trace can be built by hand. The code below creates a trace ID for one request and records how long two steps took. It is not distributed yet but it shows the core idea of spans grouped under one trace.

```python
import time
import uuid

def start_trace():
    return {"trace_id": uuid.uuid4().hex, "spans": []}

def record_span(trace, name, duration_seconds):
    trace["spans"].append({"name": name, "duration": duration_seconds})

def process_request(trace):
    start = time.perf_counter()
    time.sleep(0.05)
    record_span(trace, "tokenization", time.perf_counter() - start)

    start = time.perf_counter()
    time.sleep(0.10)
    record_span(trace, "inference", time.perf_counter() - start)

if __name__ == "__main__":
    trace = start_trace()
    process_request(trace)
    print("Trace ID:", trace["trace_id"])
    for span in trace["spans"]:
        print(f"  {span['name']}: {span['duration']:.2f}s")

# Example output (the ID is random and timings vary slightly):
# Trace ID: 1353c601e95d425caafe009300921594
#   tokenization: 0.05s
#   inference: 0.10s
```

### 6.2 Intermediate example

Real services run in different processes so the trace ID must travel with the request. OpenTelemetry does this with the W3C traceparent header. The gateway injects the current context into outgoing headers and the model service extracts it so both spans share one trace ID.

```python
from opentelemetry import trace
from opentelemetry.propagate import inject, extract
from opentelemetry.sdk.trace import TracerProvider

trace.set_tracer_provider(TracerProvider())
tracer = trace.get_tracer("demo")

def api_gateway():
    with tracer.start_as_current_span("api_gateway") as span:
        headers = {}
        inject(headers)
        print("Header sent:", list(headers.keys()))
        print("Gateway trace ID matches header:", format(span.get_span_context().trace_id, "032x") in headers["traceparent"])
        return model_service(headers)

def model_service(incoming_headers):
    ctx = extract(incoming_headers)
    with tracer.start_as_current_span("model_service", context=ctx) as span:
        return span.get_span_context().trace_id

if __name__ == "__main__":
    with tracer.start_as_current_span("client") as root:
        root_id = root.get_span_context().trace_id
        service_id = api_gateway()
    print("Same trace across services:", root_id == service_id)

# Output:
# Header sent: ['traceparent']
# Gateway trace ID matches header: True
# Same trace across services: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A RAG assistant is traced end to end. Each user question creates a root span with child spans for query rewriting vector search re-ranking the LLM call and the output guardrail. Looking at the slowest traces of the week the team finds that one tenant's queries return 50 chunks instead of 5 because of a missing limit. The prompt grows to 30,000 tokens and the LLM call slows down. Fixing the limit cuts both latency and cost.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using the OpenTelemetry Python SDK. It traces a small RAG request with a parent span and two child spans and records token counts as span attributes. An in-memory exporter is used so the spans can be printed without running a tracing backend.

```python
import time
from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.trace.export.in_memory_span_exporter import InMemorySpanExporter

exporter = InMemorySpanExporter()
provider = TracerProvider()
provider.add_span_processor(SimpleSpanProcessor(exporter))
trace.set_tracer_provider(provider)
tracer = trace.get_tracer("rag-service")

def retrieve(question):
    with tracer.start_as_current_span("retrieve") as span:
        time.sleep(0.04)
        span.set_attribute("retrieval.documents", 3)
        return ["doc1", "doc2", "doc3"]

def call_llm(question, docs):
    with tracer.start_as_current_span("llm_call") as span:
        time.sleep(0.12)
        span.set_attribute("gen_ai.request.model", "demo-model")
        span.set_attribute("gen_ai.usage.input_tokens", 850)
        span.set_attribute("gen_ai.usage.output_tokens", 120)
        return "Refunds are processed in 5 to 7 working days."

def answer(question):
    with tracer.start_as_current_span("rag_request") as span:
        span.set_attribute("user.question_length", len(question))
        docs = retrieve(question)
        return call_llm(question, docs)

if __name__ == "__main__":
    answer("How long does a refund take?")
    spans = sorted(exporter.get_finished_spans(), key=lambda s: s.start_time)
    trace_ids = {s.context.trace_id for s in spans}
    print("Spans recorded:", len(spans), "| shared trace IDs:", len(trace_ids))
    for s in spans:
        parent = s.parent.span_id if s.parent else None
        indent = "  " if parent else ""
        ms = (s.end_time - s.start_time) / 1_000_000
        print(f"{indent}{s.name}: {ms:.0f} ms")
    llm = next(s for s in spans if s.name == "llm_call")
    print("LLM tokens in/out:", llm.attributes["gen_ai.usage.input_tokens"], llm.attributes["gen_ai.usage.output_tokens"])

# Example output (timings vary slightly from run to run):
# Spans recorded: 3 | shared trace IDs: 1
# rag_request: 174 ms
#   retrieve: 49 ms
#   llm_call: 125 ms
# LLM tokens in/out: 850 120
```

### 7.2 Code explanation

- TracerProvider with an InMemorySpanExporter collects finished spans locally. In production you swap it for a BatchSpanProcessor with an OTLP exporter that sends spans to a backend.
- start_as_current_span opens a span and makes it the current one so spans opened inside it become its children automatically.
- retrieve and call_llm each record their own span under rag_request and all three share one trace ID.
- set_attribute attaches details such as gen_ai.usage.input_tokens. These names follow the OpenTelemetry generative AI semantic conventions so different tools can read them.
- The printout shows the tree: the parent span covers the full request and the LLM call is clearly the slowest child.

### 7.3 Best coding practices

- Propagate the same trace ID across every service a request passes through using a standard propagator rather than a custom header.
- Record a span for any step meaningful enough to affect overall request latency or cost such as retrieval model calls and tool calls.
- Name spans after the operation such as llm_call or vector_search and put variable values in attributes so names stay low cardinality.
- Mark spans as errors when an exception happens so failed requests are easy to filter.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenTelemetry: the vendor neutral standard with SDKs for Python and most other languages. It covers traces metrics and logs.
- Jaeger and Zipkin: open source backends to collect store and visualize distributed traces.
- Grafana Tempo and managed services such as AWS X-Ray and Google Cloud Trace: hosted or scalable trace storage.
- LangSmith Langfuse and Arize Phoenix: tracing tools built for LLM applications that show prompts responses token usage and cost per span.

### 8.2 Frameworks

Instrumentation libraries exist for many frameworks. OpenTelemetry has packages that create spans automatically for FastAPI requests outgoing HTTP calls and database drivers. LangChain and LangGraph send traces to LangSmith when the LANGSMITH_TRACING environment variable is set to true along with an API key.

### 8.3 Tools

Trace viewers display a request's full journey as a timeline or waterfall chart. Child spans appear nested under their parents so the longest bar usually points straight at the bottleneck.

### 8.4 When to use each

Use metrics for continuous aggregated visibility and alerts. Use traces when debugging a specific slow failed or expensive request. Use a general backend like Jaeger or Tempo for service level traces and an LLM focused tool like LangSmith or Langfuse when you also need to inspect prompts and model outputs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows exactly which service or model call in a chain caused a slow or failed request.
- Reveals how much time each individual step within a request actually took.
- For LLM applications it records the exact inputs outputs and token usage of each call which makes bad answers reproducible.

### 9.2 Drawbacks

- Tracing every single request at very high volume adds real storage and performance overhead.
- Instrumenting every service to propagate trace context takes real upfront engineering effort.

### 9.3 Trade-offs

Tracing trades some overhead and setup effort for detailed request-level visibility metrics alone cannot provide.

### 9.4 Common mistakes

- Failing to propagate the trace ID consistently breaking the connection between spans from the same request.
- Tracing every single request in a very high-traffic system without sampling overwhelming the tracing infrastructure.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice adopts OpenTelemetry and instruments every service consistently so traces from different teams and languages join into one view. The W3C Trace Context standard defines the traceparent header that carries the context between services.

### 10.2 Optimization techniques

Sample a percentage of requests for full tracing in very high-traffic systems balancing visibility against overhead.

### 10.3 Performance recommendations

Keep span recording lightweight since tracing itself should never become a meaningful source of added latency.

---

## 11. Real Company Usage

### 11.1 Google

Google described its internal distributed tracing system Dapper in a 2010 research paper. Dapper introduced the trace and span model that most modern tracing tools still follow.

### 11.2 Uber

Uber built Jaeger to trace requests across its microservices and open sourced it in 2017. Jaeger later graduated as a Cloud Native Computing Foundation project.

### 11.3 Twitter

Twitter built Zipkin based on the ideas in the Dapper paper and open sourced it in 2012. Zipkin is still a widely used open source tracing backend.

### 11.4 Amazon Web Services

AWS offers X-Ray as a managed tracing service for applications running on AWS and it also accepts OpenTelemetry data. Google Cloud and Azure provide similar managed tracing.

### 11.5 OpenTelemetry

OpenTelemetry was formed in 2019 by merging the OpenTracing and OpenCensus projects. It is a CNCF project and most observability vendors accept its data format.

### 11.6 LangChain

LangChain built LangSmith to trace LLM applications. Each chain agent step tool call and model call appears as a nested run with its inputs outputs latency and token usage.

### 11.7 Production architecture

A typical production architecture instruments every service with OpenTelemetry propagates the traceparent header on every internal call exports spans in batches to a collector and stores sampled traces in a backend. Engineers jump from a latency alert to example slow traces and from a trace to its logs using the shared trace ID.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add tracing to a small multi-step RAG or agent pipeline and use the traces to find its slowest and most expensive step.

### 12.2 Step-by-step implementation

1. Install the OpenTelemetry SDK and create a TracerProvider with a console or in-memory exporter.
2. Wrap the full request in a root span and each meaningful step such as retrieval LLM call and tool call in a child span.
3. Attach attributes like model name document count and token counts to the relevant spans.
4. Propagate context with inject and extract if the steps run as separate services.
5. Run ten requests and compare span durations to identify which step takes the most time.

### 12.3 Production-ready approach

A production-ready approach adopts a standard tracing framework propagates trace context consistently and samples appropriately at high traffic volume.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a broken trace where one service fails to propagate the trace ID disconnecting its span from the rest of the request.

### 13.2 Debugging techniques

When a trace looks incomplete check that every service in the chain is correctly propagating the same trace ID.

### 13.3 Monitoring

Monitor overall trace completeness catching services that are not properly instrumented for tracing.

### 13.4 Logging

Include the trace ID in log entries too letting you cross-reference a specific trace with its detailed logs.

### 13.5 Security

Avoid including sensitive data directly in span names or attributes since tracing data is often stored and viewed broadly.

### 13.6 Cost optimization

Sample tracing at a reasonable rate for high-traffic systems avoiding the storage cost of tracing every single request in full detail.

---

## 14. Summary

### 14.1 Key takeaways

- Tracing follows one specific request's complete journey through a multi-service system.
- Spans parent links and a shared trace ID together reconstruct exactly where time was spent.
- OpenTelemetry and the W3C traceparent header are the standard way to create and propagate traces.
- Tracing complements metrics revealing request-level detail an aggregate number cannot show.

### 14.2 Important points to remember

- Propagate the trace ID consistently across every service a request touches.
- Sample appropriately at high traffic volume and prefer keeping slow or failed traces.
- In LLM applications record model name and token usage on each model call span.

### 14.3 Quick revision

Tracing follows one specific request's complete journey through a system as a tree of spans that share one trace ID. It shows exactly where time and tokens were spent and complements the aggregated view that metrics provide. OpenTelemetry is the standard way to instrument services and LLM tools like LangSmith and Langfuse build on the same idea.

