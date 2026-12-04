# Observability

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/observability

The previous lesson covered logging which records what happened inside your LLM application so you can read it later. This lesson covers observability. It is the wider practice of understanding why your application behaves the way it does by combining three kinds of signals: metrics logs and traces. It is the last lesson of the API Production Concepts module and it ties together batching caching retries circuit breakers and logging into one view.

![Logs metrics and traces combined for full system visibility](../images/observability/1785845480720-997507122.png)

*This is exactly what observability provides: combining logs metrics and traces into a full picture of what a system is actually doing.*

---

## 1. Introduction

### 1.1 What is it?

Observability is the ability to answer new questions about a running system using only the data it sends out. In an LLM application that data comes in three forms. Metrics are numbers over time such as requests per minute or p95 latency. Logs are detailed records of single events such as one failed API call. Traces follow one user request through every step it touches such as building the prompt calling the model running a tool and checking the output.

### 1.2 Why does it exist?

A simple dashboard can tell you that something is wrong. It cannot tell you which step caused it or for which users. LLM apps make this harder than normal web apps because one request may call the model several times run tools retry on a 429 error and stream tokens back. Observability exists so you can follow that full chain and find the cause in minutes instead of hours.

### 1.3 Why should you learn it?

Every LLM feature you ship will at some point become slow expensive or wrong. Without observability you will guess. With it you can see that p95 latency doubled only for requests that hit the retry path or that token cost jumped because one prompt template grew by 2,000 tokens. Teams that run LLM APIs in production expect engineers to read traces and token metrics comfortably.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor diagnosing a patient uses vital sign readings detailed medical history and imaging together not just one signal alone to understand what is actually happening. Observability combines multiple data sources in this same comprehensive way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support chatbot built on an LLM API suddenly feels slow. The dashboard shows p95 latency went from 2 seconds to 9 seconds but it does not say why. Was it the model provider? A retry loop after rate limit errors? A tool call to the order database? Without traces an engineer has to match timestamps across separate log files by hand. With traces each slow request shows exactly which step took the time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> LLM requests are multi step and non deterministic. The same question can take 1 second or 12 seconds depending on output length retries and tool calls. Only a connected view of metrics logs and traces lets a team explain one specific bad request and also see whether it is part of a wider pattern.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Observability | Understanding system behaviour from the metrics logs and traces it emits |
| Metric | A number tracked over time such as request count p95 latency or tokens used per minute |
| Log | A timestamped record of one event with details such as an error message |
| Trace | The full record of one request's journey across every step it touched |
| Span | One timed step inside a trace such as a single LLM call or tool call |
| Trace ID | A unique ID shared by every span and log line of the same request |
| Attribute | A key value pair attached to a span such as model name or token count |
| Sampling | Keeping only a share of traces to control storage cost |
| TTFT | Time to first token: how long a streaming user waits before text starts appearing |

### 3.2 Fundamental principles

Observability rests on three pillars. Metrics tell you that something changed and how big the change is. Logs give the detail of single events. Traces connect the steps of one request so you can see where time and errors came from. For LLM apps a fourth kind of data is often added to every span: token usage and cost.

![Observability pillars including metrics aggregated numbers over time logs covered previously as detailed events and traces full request journey across stages](../images/observability/1785797511687-817401374.png)

*Combining all three of these pillars together is exactly what gives observability its power providing a much richer picture than any single data source alone.*

### 3.3 Important components

- Metrics such as request rate error rate p50 and p95 latency TTFT and tokens per request.
- Logs from the previous lesson with the trace ID added to every line so they can be joined to a trace.
- Traces made of spans for each step: prompt building retrieval LLM call tool call retry and output validation.
- LLM specific attributes on spans such as model name input tokens output tokens finish reason and estimated cost.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Instrument each pipeline stage to emit metrics logs and trace spans.
> - Connect these spans together into a single trace per request.
> - When investigating an issue start from an aggregated metric signal.
> - Drill down through traces and logs to identify the specific root cause.

### 4.2 Internal processing

A typical traced request starts with a root span. Child spans then cover each step. In a question answering app that could be a retrieval span a re ranking span and a generation span. Each span stores its start time end time status and attributes so the trace shows exactly where the time went.

![A request starting moving through retrieval span re-ranking span and generation span before request completes](../images/observability/1785797513167-36614092.png)

*This span-by-span journey is exactly what a trace captures showing precisely how long each pipeline stage took and where time or errors accumulated.*

### 4.3 Data flow

Monitoring alone tells you that something is wrong. Observability lets you move from that signal to the exact requests and steps behind it and then to the log lines that explain them.

![Monitoring alone telling you something is wrong and full observability telling you why and where it went wrong](../images/observability/1785797514628-418412530.png)

*This deeper diagnostic capability is exactly the practical value observability adds beyond monitoring covered in an earlier lesson alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every step of an LLM application can emit spans: the prompt template the provider call the retry wrapper the circuit breaker the tool calls and the guardrail checks. An SDK such as OpenTelemetry collects them and sends them to a backend where you search and visualise them.

![Many pipeline stages covered throughout this course having observability tie them together into one view](../images/observability/1785797516077-557056776.png)

*This unified view is exactly what makes observability so valuable for a genuinely complex multi-stage RAG pipeline built from all the techniques covered throughout this course.*

### 5.2 Component interaction

- Logging from the previous lesson becomes far more useful once each log line carries the trace ID of its request.
- Retries and circuit breakers from earlier in this module should appear as their own spans or attributes so you can see how often they fire.
- The next module on building AI applications starts with chatbots where every turn of a conversation can be traced as its own request.

### 5.3 Scalability considerations

Telemetry volume grows with traffic. A single chat request can produce ten or more spans so storing every trace at high traffic gets expensive. Teams use sampling and short retention for full traces and keep cheap aggregated metrics for longer.

### 5.4 Where it fits in production

Observability is set up before launch not after the first outage. In production the app sends telemetry through an SDK to a collector and then to one or more backends: a metrics store a log store and a trace store or a single platform that holds all three.

---

## 6. Examples

### 6.1 Beginner example

A small hand written tracer that times each step of one request under a shared trace ID and points out the slowest step. It needs no external library.

```python
import time
import uuid

spans = []

def traced_stage(trace_id, stage_name, fn, *args):
    start = time.perf_counter()
    status = "ok"
    try:
        return fn(*args)
    except Exception:
        status = "error"
        raise
    finally:
        duration_ms = (time.perf_counter() - start) * 1000
        spans.append({"trace_id": trace_id, "span": stage_name,
                      "ms": int(duration_ms // 10 * 10), "status": status})

def build_prompt(question):
    time.sleep(0.01)
    return f"Answer briefly: {question}"

def call_llm(prompt):
    time.sleep(0.30)
    return "Refunds take 5 to 7 working days."

def check_output(answer):
    time.sleep(0.02)
    return answer

def answer_question(question):
    trace_id = uuid.uuid4().hex[:8]
    prompt = traced_stage(trace_id, "build_prompt", build_prompt, question)
    raw = traced_stage(trace_id, "llm_call", call_llm, prompt)
    return traced_stage(trace_id, "output_check", check_output, raw)

print(answer_question("How long do refunds take?"))
for s in spans:
    print(f"{s['span']:<13} {s['ms']:>5.0f} ms  {s['status']}")
slowest = max(spans, key=lambda s: s["ms"])
print("slowest stage:", slowest["span"])
```

Output: the timings are rounded down to a multiple of 10 ms so they stay stable across runs.
Refunds take 5 to 7 working days.
build_prompt     10 ms  ok
llm_call        300 ms  ok
output_check     20 ms  ok
slowest stage: llm_call

### 6.2 Intermediate example

The same idea with the real OpenTelemetry SDK. Spans are nested under a root span and the LLM call span carries model and token attributes using the OpenTelemetry GenAI naming style. An in memory exporter lets you inspect the spans in Python. The second request is made slow on purpose so you can find it from the trace data.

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
tracer = trace.get_tracer("support-bot")

def fake_llm(prompt, slow=False):
    time.sleep(0.40 if slow else 0.05)
    return {"text": "Your order ships tomorrow.", "input_tokens": 42, "output_tokens": 9}

def handle_request(user_id, question, slow=False):
    with tracer.start_as_current_span("chat_request") as root:
        root.set_attribute("app.user_id", user_id)
        with tracer.start_as_current_span("build_prompt"):
            prompt = f"You are a support agent. {question}"
        with tracer.start_as_current_span("llm_call") as span:
            span.set_attribute("gen_ai.request.model", "gpt-4o-mini")
            result = fake_llm(prompt, slow=slow)
            span.set_attribute("gen_ai.usage.input_tokens", result["input_tokens"])
            span.set_attribute("gen_ai.usage.output_tokens", result["output_tokens"])
        return result["text"]

handle_request("u1", "Where is my order?")
handle_request("u2", "Where is my order?", slow=True)

for s in exporter.get_finished_spans():
    ms = (s.end_time - s.start_time) / 1e6
    trace_id = format(s.context.trace_id, "032x")[:6]
    print(f"trace {trace_id}  {s.name:<13} {ms:>6.0f} ms")

slow = [s for s in exporter.get_finished_spans()
        if s.name == "llm_call" and (s.end_time - s.start_time) / 1e6 > 200]
print("slow llm calls:", len(slow), "tokens out:", slow[0].attributes["gen_ai.usage.output_tokens"])
```

Typical output: your trace IDs and exact milliseconds will differ. Child spans finish before their parent so chat_request is printed last in each trace.
trace d702ed  build_prompt       0 ms
trace d702ed  llm_call          57 ms
trace d702ed  chat_request      57 ms
trace 2699d4  build_prompt       0 ms
trace 2699d4  llm_call         402 ms
trace 2699d4  chat_request     402 ms
slow llm calls: 1 tokens out: 9

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common production setup instruments the app with the OpenTelemetry SDK and sends spans to a collector. From there traces go to a backend such as Jaeger Grafana Tempo or Datadog and LLM specific views come from tools such as Langfuse LangSmith or Arize Phoenix. Engineers start from an alert on p95 latency or error rate open the slow traces and read the attributes on the LLM span: model input tokens output tokens and finish reason.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the core of the beginner example: a wrapper that times each stage of a pipeline and records it as a span. The stage functions are simple stand ins so the code runs as shown.

```python
import time

def traced_stage(stage_name, fn, *args):
    start = time.perf_counter()
    result = fn(*args)
    duration_ms = (time.perf_counter() - start) * 1000
    print(f"[TRACE] {stage_name}: {int(duration_ms // 10 * 10)}ms")
    return result

def retrieve_fn(query):
    time.sleep(0.05)
    return ["Refunds take 5 to 7 working days."]

def rerank_fn(query, context):
    time.sleep(0.02)
    return context[:1]

def generate_fn(query, context):
    time.sleep(0.20)
    return context[0]

def rag_pipeline_with_tracing(query):
    context = traced_stage("retrieval", retrieve_fn, query)
    reranked = traced_stage("reranking", rerank_fn, query, context)
    answer = traced_stage("generation", generate_fn, query, reranked)
    return answer

print(rag_pipeline_with_tracing("How long do refunds take?"))
# [TRACE] retrieval: 50ms
# [TRACE] reranking: 20ms
# [TRACE] generation: 200ms
# Refunds take 5 to 7 working days.
```

### 7.2 Code explanation

- traced_stage wraps each stage and records its duration. In a real tracer this record is a span.
- time.perf_counter is used instead of time.time because it is a monotonic clock meant for measuring durations.
- The three stand in functions sleep for a fixed time so you can see the generation step dominate. In a real app that step is the LLM API call.
- What this simple version lacks is a trace ID. Without one you cannot join the timings of one request together when many requests run at the same time. The OpenTelemetry example above adds that.

### 7.3 Best coding practices

- Use OpenTelemetry or your platform's SDK in production instead of print based tracing.
- Create one root span per user request and make every step a child span so they share one trace ID.
- Record token counts model name and finish reason as span attributes. Most provider responses include a usage object with these counts.
- Do not put full prompts or user data in spans by default. Log them only when needed and mask personal data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenTelemetry: the vendor neutral CNCF standard and SDKs for metrics logs and traces. It also defines GenAI semantic conventions such as gen_ai.request.model and gen_ai.usage.input_tokens.
- Prometheus and Grafana: a common open source pair for storing and charting metrics.
- Jaeger and Grafana Tempo: open source backends for storing and searching traces.
- Langfuse LangSmith and Arize Phoenix: tools built for LLM apps that show prompts completions token usage and cost per trace.
- Datadog and New Relic: commercial platforms that hold metrics logs and traces in one place.

### 8.2 Frameworks

LLM frameworks such as LangChain LangGraph and LlamaIndex offer callbacks or OpenTelemetry instrumentation so their internal steps show up as spans. Community packages such as OpenLLMetry and OpenInference add automatic instrumentation for the OpenAI and Anthropic SDKs.

### 8.3 Tools

A trace viewer shows each request as a waterfall of spans. A metrics dashboard shows rates and percentiles over time. An LLM tool adds views for prompt versions token spend and evaluation scores. Most teams use the OpenTelemetry Collector in the middle so they can switch backends without changing app code.

### 8.4 When to use each

Start with OpenTelemetry in your code because it keeps you vendor neutral. Pick an LLM focused tool such as Langfuse or LangSmith when you need to see prompts completions and costs. Pick a general platform such as Grafana or Datadog when the LLM app is one part of a larger system that already sends telemetry there.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a comprehensive combined view for diagnosing exactly why and where issues occur.
- Significantly speeds up root cause investigation compared to manually correlating separate signals.

### 9.2 Drawbacks

- Requires meaningful upfront investment to instrument a pipeline fully.
- Adds some infrastructure and storage cost for collecting and retaining observability data.

### 9.3 Trade-offs

Observability trades upfront instrumentation effort for dramatically faster more confident debugging and operation of a complex system.

### 9.4 Common mistakes

- Collecting metrics and logs that do not share a trace ID so they cannot be joined to a single request.
- Instrumenting only the LLM call and missing the retries tool calls and validation steps around it.
- Tracking average latency only. Averages hide the slow tail that users actually feel so track p95 and p99.

---

## 10. Best Practices

### 10.1 Industry standards

The industry standard is OpenTelemetry for instrumentation with W3C Trace Context headers to pass the trace ID between services. Every step of the request is a span and every log line carries the trace ID.

### 10.2 Optimization techniques

For high traffic apps use sampling. Head sampling keeps a fixed share of traces chosen at the start of a request. Tail sampling decides after the request ends so you can keep every error or slow trace and drop most of the healthy ones.

### 10.3 Performance recommendations

Export telemetry in the background. In OpenTelemetry use the BatchSpanProcessor in production rather than the SimpleSpanProcessor used in the example above so exporting spans never adds latency to user requests.

---

## 11. Real Company Usage

### 11.1 Google: Dapper

Google described its internal distributed tracing system Dapper in a 2010 paper. Its ideas of traces spans and low overhead sampling shaped most tracing tools used today.

### 11.2 OpenAI: request IDs and usage

Every OpenAI API response carries an x-request-id header and a usage object with token counts. The Python SDK exposes the request ID on responses so you can store it on your span and quote it in a support ticket.

### 11.3 Meta: Canopy

Meta published a paper on Canopy its end to end performance tracing system at SOSP 2017. It traces requests from the browser through backend services.

### 11.4 Netflix: Atlas

Netflix built and open sourced Atlas a time series metrics system it uses to monitor its streaming platform at very large scale.

### 11.5 Amazon: AWS X Ray

Amazon offers AWS X Ray a managed distributed tracing service and AWS CloudWatch for metrics and logs. Both accept OpenTelemetry data.

### 11.6 Microsoft: Azure Monitor

Microsoft's Azure Monitor Application Insights supports OpenTelemetry based collection for traces metrics and logs including apps that call Azure OpenAI.

### 11.7 Production architecture

A typical production LLM app sends OpenTelemetry data to a collector. Metrics go to Prometheus or a managed service traces to a trace store and LLM spans to an LLM observability tool. Alerts fire on error rate p95 latency and token spend.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small question answering service that calls a fake LLM function and trace it fully with OpenTelemetry. Then find a simulated slowdown using only the trace data.

### 12.2 Step-by-step implementation

1. Set up a TracerProvider with an in memory or console exporter.
2. Create a root span per request and child spans for prompt building the LLM call and output checks.
3. Add model and token attributes to the LLM span.
4. Make one request slow on purpose by adding a sleep in the LLM step.
5. Write a short script that reads the finished spans and prints which trace and which step was slow.
6. Switch the exporter to OTLP and view the same traces in Jaeger running locally in Docker.

### 12.3 Production-ready approach

A production ready version uses the BatchSpanProcessor and an OTLP exporter to an OpenTelemetry Collector. It records token usage and cost on every LLM span applies tail sampling and adds alerts on p95 latency error rate and daily token spend.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is losing the trace context across async tasks or threads so child spans start new traces. Use the context helpers of your tracing SDK when you hand work to another task or service.

### 13.2 Debugging techniques

When a request cannot be explained check that every step created a span and that all spans share one trace ID. Then compare a slow trace with a fast trace of the same kind to see which span grew.

### 13.3 Monitoring

Monitor the telemetry pipeline itself. Watch for dropped spans exporter errors and gaps in metrics because missing data can look like a quiet healthy system.

### 13.4 Logging

Add the trace ID and span ID to every log line from the previous lesson. Then a log search for one error leads straight to the full trace of that request.

### 13.5 Security

Prompts completions and tool arguments can contain personal data such as names phone numbers and Aadhaar numbers. Mask them before export restrict who can view traces and set a retention period.

### 13.6 Cost optimization

Keep aggregated metrics for months but full traces for days. Store full prompt and completion text only for sampled traces and track token spend per feature so cost spikes are traced to a specific prompt or endpoint.

---

## 14. Summary

### 14.1 Key takeaways

- Observability combines metrics logs and traces so you can explain why a system behaves the way it does.
- A trace follows one request and each step inside it is a span with timing status and attributes.
- For LLM apps add model name token usage finish reason and cost to the LLM call span.

### 14.2 Important points to remember

- Instrument every step and give all spans and logs one shared trace ID.
- Use OpenTelemetry so you can change backends without changing code.
- Track p95 latency TTFT error rate and token spend and use sampling to control cost.
- The next lesson starts the Building AI Applications with APIs module with chatbots.

### 14.3 Quick revision

Observability combines metrics logs and traces into one view that tells you not just that something is wrong but why and where. For LLM apps that means tracing every step of a request and recording tokens and cost on the model call. The next lesson covers chatbots the first application you will build on top of everything in this module.

