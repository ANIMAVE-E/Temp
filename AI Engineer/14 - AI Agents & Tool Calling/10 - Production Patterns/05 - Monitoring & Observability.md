# Monitoring & Observability

*AI Engineer › AI Agents & Tool Calling › Production Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/monitoring-observability

The previous lesson covered event driven agents which wake on events and run in the background. Nobody watches those runs live. This last lesson of the AI Agents and Tool Calling category covers monitoring and observability. It is how a team sees what agents did and how well they did it and why a run went wrong.

![An agent running in production with behavior not visible made visible by monitoring and observability resulting in the team being able to see understand and fix issues as they arise](../images/monitoring-observability/1785919053063-799495023.png)

*This is exactly what monitoring and observability provide: making an agent's production behavior visible enough to understand and fix issues quickly.*

---

## 1. Introduction

### 1.1 What is it?

Monitoring means tracking known health signals such as error rate and latency and alerting when they cross a limit. Observability is the wider ability to answer new questions about a system from the data it emits. For agents that data has three main forms. Logs record events. Metrics are numbers over time. Traces show one run as a tree of steps with model calls and tool calls and their timings.

### 1.2 Why does it exist?

Agents are harder to debug than normal code. The same input can take a different path on each run. A run can make ten model calls and six tool calls. A wrong answer may come from a bad retrieval result or a tool error or a confusing prompt. Without a trace of every step you can only guess. Costs also vary per run so you need token counts per run to control spend.

### 1.3 Why should you learn it?

This brings together the observability lesson in the API Production Concepts module of the Prompting and APIs category and the logging notes in earlier lessons here. Every production pattern in this module depends on it. Distributed and event driven agents run on many machines with no one watching. Traces are how you follow a single run across all of them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An airline keeps a flight data recorder on every plane. It records each control input and engine reading. After an incident investigators replay the flight step by step. The cockpit dashboard is monitoring. The black box is observability. An agent trace is the black box for one agent run.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team saw customers complaining that the agent often said it could not find their order. Logs only showed the final reply. After adding traces they saw that the lookup_order tool was timing out on one database replica and the agent was then giving up. Fixing the replica brought the success rate back up within a day.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Event driven agents from the previous lesson run silently in the background. Monitoring tells you when something is wrong. Observability lets you find out why. Together they let a team improve agents based on evidence instead of guesses.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Log | A timestamped record of one event such as a tool call with its fields |
| Structured log | A log written as fields such as JSON so it can be searched and counted |
| Metric | A number tracked over time such as success rate or p95 latency or cost per run |
| Trace | The full record of one run made of spans for each step |
| Span | One timed operation inside a trace such as a model call with its parent step |
| Trace ID | The ID shared by every span and log line from one run |
| p95 latency | The time that 95 percent of runs finish within |

### 3.2 Fundamental principles

A black box agent only shows its final answer. An observable agent shows every step with inputs and outputs and timing and tokens. The key principle is correlation. Every log line and span from one run carries the same trace ID. You can then jump from a bad metric to the slow runs and from a slow run to the exact tool call that caused it.

![Black-box agent running with no visibility into what it actually doing compared with a monitored observable agent having every decision and outcome visible and reviewable](../images/monitoring-observability/1785919055207-751623690.png)

*This comparison shows exactly what monitoring and observability provide: real visibility instead of an opaque unreviewable black box.*

### 3.3 Important components

- Tracing that records a span for the agent run and each model call and each tool call.
- Structured logs with trace ID and ticket or user ID on every line.
- Metrics such as task success rate and p95 latency and tokens and cost per run and tool error rate and human handoff rate.
- Dashboards and alerts on those metrics.
- Quality checks such as user feedback and automatic evaluations on a sample of runs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent run starts a root span with a new trace ID.
> - Each model call and tool call creates a child span with timing and tokens and errors.
> - Spans and logs are exported to a backend such as LangSmith or Langfuse or Datadog.
> - Metrics are computed from them and shown on dashboards with alerts.
> - When an alert fires an engineer opens the slow or failed traces and finds the failing step.

### 4.2 Internal processing

OpenTelemetry is the open standard for this. Your code creates spans through a tracer. Context propagation links child spans to their parent automatically within a process and across services through headers. OpenTelemetry also has GenAI semantic conventions. They define names such as gen_ai.request.model and gen_ai.usage.input_tokens and gen_ai.tool.name so different tools can read agent traces the same way. These conventions are still marked as in development so check the current names.

![Agent taking actions and producing outcomes in production every meaningful step logged and metered team reviewing dashboards and alerts built from that data issues caught and understood quickly not discovered blindly](../images/monitoring-observability/1785919057018-185878412.png)

*This flow is exactly the practical process behind keeping a production agent system genuinely visible and understandable.*

### 4.3 Data flow

Agents need some metrics that normal services do not. Task success rate measures whether the agent achieved the goal and not only whether the HTTP call returned 200. Steps per run shows loops. Tokens and cost per run shows spend. Tool error rate per tool shows broken integrations. Human handoff rate shows how often the agent gives up. Quality is measured with user ratings and automatic evaluations on sampled traces.

![Core pillars of agent observability including logging recording what the agent actually did metrics tracking numeric signals like latency and success rate and tracing following one task full path through the system](../images/monitoring-observability/1785919059772-78298209.png)

*Recognizing these pillars together is exactly what a developer needs to build a genuinely observable agent system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the agent code is instrumented with OpenTelemetry or a vendor SDK. Spans and logs go to a collector and then to a tracing backend. Metrics go to a time series store such as Prometheus. Dashboards show health per agent and per tool. Alerts go to Slack or a pager. Sampled traces feed an evaluation job that scores answer quality.

![A production agent system needing visibility into its own behavior every meaningful step logged metered and traced data aggregated into dashboards and alerts for the team team detecting understanding and resolving issues quickly and confidently](../images/monitoring-observability/1785919061602-560761893.png)

*This end-to-end view is exactly how monitoring and observability fit into a real production agent system needing genuine visibility.*

### 5.2 Component interaction

- This completes the AI Agents and Tool Calling category. The next lesson starts the Orchestration Frameworks category with what is orchestration.
- This builds on the observability lesson in the API Production Concepts module of the Prompting and APIs category.
- It connects to error recovery in the Reliability Patterns module because a failure must be seen before it can be recovered. The tracing lessons in the Orchestration Frameworks and LangGraph categories go deeper.

### 5.3 Scalability considerations

Tracing every step of every run creates a lot of data. High volume systems sample traces. They keep all failed and slow runs and a small share of normal runs. Prompts and responses are large so some teams store them separately or truncate them. Metrics are cheap and should cover all runs.

### 5.4 Where it fits in production

Observability belongs in every production agent from the first deploy. It is far harder to add after an incident than before one. Even a prototype benefits from a tracing tool because it shows exactly what the model saw at each step.

---

## 6. Examples

### 6.1 Beginner example

The first step is structured logs. Each line is JSON with the same trace ID and ticket ID. A log search can then show every step of one run in order or count tool failures across all runs.

```python
import json
import logging
import sys


class JsonFormatter(logging.Formatter):
    def format(self, record):
        entry = {"level": record.levelname, "event": record.getMessage()}
        entry.update(getattr(record, "fields", {}))
        return json.dumps(entry)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
log = logging.getLogger("agent")
log.addHandler(handler)
log.setLevel(logging.INFO)

trace_id = "4f2a9c1e7b30"
base = {"trace_id": trace_id, "ticket": "T-4411"}

log.info("tool_call", extra={"fields": {**base, "tool": "lookup_order", "latency_ms": 180, "ok": True}})
log.info("tool_call", extra={"fields": {**base, "tool": "refund_status", "latency_ms": 3020, "ok": False, "error": "upstream 503"}})
log.warning("run_finished", extra={"fields": {**base, "steps": 3, "outcome": "handed_to_human"}})
```

Running the file prints this output.

```text
{"level": "INFO", "event": "tool_call", "trace_id": "4f2a9c1e7b30", "ticket": "T-4411", "tool": "lookup_order", "latency_ms": 180, "ok": true}
{"level": "INFO", "event": "tool_call", "trace_id": "4f2a9c1e7b30", "ticket": "T-4411", "tool": "refund_status", "latency_ms": 3020, "ok": false, "error": "upstream 503"}
{"level": "WARNING", "event": "run_finished", "trace_id": "4f2a9c1e7b30", "ticket": "T-4411", "steps": 3, "outcome": "handed_to_human"}
```

### 6.2 Intermediate example

Metrics turn many runs into a few numbers. This example computes success rate and p50 and p95 latency and average cost from eight runs. It then applies two alert rules. The two failed runs are also the slowest and most expensive which is common because agents retry and loop before giving up.

```python
import numpy as np

runs = [
    {"latency_s": 4.1, "ok": True, "cost_inr": 0.42},
    {"latency_s": 3.8, "ok": True, "cost_inr": 0.39},
    {"latency_s": 5.2, "ok": True, "cost_inr": 0.51},
    {"latency_s": 19.7, "ok": False, "cost_inr": 1.90},
    {"latency_s": 4.4, "ok": True, "cost_inr": 0.40},
    {"latency_s": 6.0, "ok": True, "cost_inr": 0.58},
    {"latency_s": 21.3, "ok": False, "cost_inr": 2.05},
    {"latency_s": 4.9, "ok": True, "cost_inr": 0.47},
]

latency = np.array([r["latency_s"] for r in runs])
success_rate = sum(r["ok"] for r in runs) / len(runs)
p50, p95 = np.percentile(latency, [50, 95])
cost = sum(r["cost_inr"] for r in runs) / len(runs)

print(f"runs={len(runs)} success={success_rate:.0%} p50={p50:.1f}s p95={p95:.1f}s avg_cost=Rs {cost:.2f}")
alerts = []
if success_rate < 0.9:
    alerts.append("success rate below 90%")
if p95 > 15:
    alerts.append("p95 latency above 15s")
print("Alerts:", alerts or "none")
```

Running the file prints this output.

```text
runs=8 success=75% p50=5.1s p95=20.7s avg_cost=Rs 0.84
Alerts: ['success rate below 90%', 'p95 latency above 15s']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's Agents SDK records a trace for each agent run by default. The trace shows model calls and tool calls and handoffs and guardrail checks and can be viewed in the OpenAI dashboard. LangSmith and Langfuse provide similar trace views for LangChain and LangGraph and other frameworks.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below instruments a small agent run with the OpenTelemetry SDK. It creates a root span for the run and child spans for one model call and two tool calls using GenAI attribute names. The second tool fails so its span and the root span are marked as errors. An in memory exporter collects the spans so the script can print them. In production you would export to an OTLP endpoint instead. The model call is faked so no API key is needed.

```python
from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.trace.export.in_memory_span_exporter import InMemorySpanExporter
from opentelemetry.trace import Status, StatusCode

exporter = InMemorySpanExporter()
provider = TracerProvider()
provider.add_span_processor(SimpleSpanProcessor(exporter))
trace.set_tracer_provider(provider)
tracer = trace.get_tracer("support-agent")


def fake_llm(prompt):
    with tracer.start_as_current_span("chat gpt-5-mini") as span:
        span.set_attribute("gen_ai.operation.name", "chat")
        span.set_attribute("gen_ai.request.model", "gpt-5-mini")
        span.set_attribute("gen_ai.usage.input_tokens", 812)
        span.set_attribute("gen_ai.usage.output_tokens", 64)
        return "call lookup_order then refund_status"


def run_tool(name, ok):
    with tracer.start_as_current_span(f"execute_tool {name}") as span:
        span.set_attribute("gen_ai.operation.name", "execute_tool")
        span.set_attribute("gen_ai.tool.name", name)
        if not ok:
            span.set_status(Status(StatusCode.ERROR, "upstream 503"))
            return None
        return {"status": "shipped"}


with tracer.start_as_current_span("invoke_agent support-agent") as root:
    root.set_attribute("app.ticket_id", "T-4411")
    plan = fake_llm("Where is my refund for order OD-778?")
    run_tool("lookup_order", ok=True)
    if run_tool("refund_status", ok=False) is None:
        root.set_status(Status(StatusCode.ERROR, "tool refund_status failed"))

spans = sorted(exporter.get_finished_spans(), key=lambda s: s.start_time)
by_id = {s.context.span_id: s.name for s in spans}
trace_ids = {s.context.trace_id for s in spans}
print("Spans in trace:", len(spans), "| distinct trace ids:", len(trace_ids))
for s in spans:
    parent = by_id.get(s.parent.span_id) if s.parent else None
    attrs = {k: v for k, v in s.attributes.items() if k.startswith(("gen_ai.usage", "gen_ai.tool"))}
    print(f"{s.name:<28} parent={parent} status={s.status.status_code.name} {attrs}")

tokens = sum(s.attributes.get("gen_ai.usage.input_tokens", 0) + s.attributes.get("gen_ai.usage.output_tokens", 0) for s in spans)
print("Total tokens in this run:", tokens)
```

Running the file prints this output.

```text
Spans in trace: 4 | distinct trace ids: 1
invoke_agent support-agent   parent=None status=ERROR {}
chat gpt-5-mini              parent=invoke_agent support-agent status=UNSET {'gen_ai.usage.input_tokens': 812, 'gen_ai.usage.output_tokens': 64}
execute_tool lookup_order    parent=invoke_agent support-agent status=UNSET {'gen_ai.tool.name': 'lookup_order'}
execute_tool refund_status   parent=invoke_agent support-agent status=ERROR {'gen_ai.tool.name': 'refund_status'}
Total tokens in this run: 876
```

### 7.2 Code explanation

- TracerProvider with SimpleSpanProcessor and InMemorySpanExporter collects finished spans in memory for this demo.
- start_as_current_span nests spans automatically. The model and tool spans get the agent span as parent and share its trace ID.
- gen_ai.usage.input_tokens and output_tokens record cost data on the model span. gen_ai.tool.name records which tool ran.
- set_status with StatusCode.ERROR marks the failing tool and the run. Total tokens are summed from span attributes.

### 7.3 Best coding practices

- Create one root span per agent run and child spans for every model and tool call.
- Record tokens and model name and tool name and errors as span attributes.
- Put the trace ID in every log line.
- Redact personal data and secrets before prompts and tool outputs are exported.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenTelemetry API and SDK for vendor neutral traces and metrics.
- LangSmith for LangChain and LangGraph tracing and evaluation.
- Langfuse and Arize Phoenix as open source LLM tracing and evaluation tools.
- structlog or the standard logging module with a JSON formatter for structured logs.

### 8.2 Frameworks

The OpenAI Agents SDK has built in tracing. LangChain and LangGraph send traces to LangSmith when tracing is enabled through environment variables. OpenLLMetry and OpenInference provide OpenTelemetry instrumentation for many model SDKs and frameworks.

### 8.3 Tools

Datadog LLM Observability and Grafana with Prometheus and Tempo are common choices for dashboards and alerts. Many teams combine a general APM tool with an LLM specific trace viewer.

### 8.4 When to use each

Use LangSmith if you are on LangChain or LangGraph and want the quickest setup. Use OpenTelemetry when you want to stay vendor neutral or already run an APM stack. Use Langfuse or Phoenix if you need open source and self hosting.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Find the exact failing step of a bad run in minutes.
- Track cost per run and per customer.
- Spot regressions after a prompt or model change.
- Build evaluation datasets from real traced runs.

### 9.2 Drawbacks

- Traces with full prompts are large and cost money to store.
- Prompts and tool outputs may contain personal data and need redaction.
- Too many alerts lead to alert fatigue and ignored pages.

### 9.3 Trade-offs

Observability costs some storage and engineering time. Without it every incident is guesswork and every prompt change is a gamble. Sampling and redaction keep the cost and risk under control.

### 9.4 Common mistakes

- Logging only the final answer and not the steps.
- Logs without a trace ID so one run cannot be followed.
- Watching only HTTP errors and missing runs that succeed technically but give wrong answers.
- Sending raw prompts with customer data to a third party tracing tool without review.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is OpenTelemetry style tracing with one trace per run and structured logs with trace IDs. Dashboards cover success rate and latency and cost and tool errors. Alerts have clear owners. A sample of traces is scored by evaluations or human review every week.

### 10.2 Optimization techniques

Sample normal traces and keep all failed ones. Truncate very long prompts in traces and keep full text only where needed. Put tokens and cost on spans so cost reports need no extra pipeline.

### 10.3 Performance recommendations

Review dashboards after every prompt or model change. Compare success rate and cost before and after. Revisit alert thresholds when traffic patterns change.

---

## 11. Real Company Usage

### 11.1 LangChain

LangSmith traces LLM applications and agents step by step. It shows every model call and tool call with inputs and outputs and tokens and latency and supports evaluations on traced runs.

### 11.2 OpenAI

The OpenAI Agents SDK records traces of agent runs by default including model calls and tool calls and handoffs. Traces can be viewed in the OpenAI dashboard or sent to other tracing tools.

### 11.3 Datadog

Datadog offers LLM Observability. It traces model calls and agent steps and tracks tokens and cost and latency and errors next to the rest of an application's metrics.

### 11.4 OpenTelemetry

The OpenTelemetry project publishes GenAI semantic conventions. They define standard span names and attributes for model calls and agent and tool operations.

### 11.5 Langfuse

Langfuse is an open source LLM engineering platform. Teams self host it or use the cloud version for traces and prompt management and evaluations.

### 11.6 Anthropic

Claude Code can export usage metrics and events through OpenTelemetry. Teams use this to monitor token use and sessions and tool decisions across developers.

### 11.7 Production architecture

A typical production setup instruments agents with OpenTelemetry or a framework SDK. A collector sends traces to LangSmith or Langfuse or Datadog and metrics to Prometheus. Grafana or the vendor UI shows dashboards. Alerts go to the on call engineer. Sampled traces feed weekly quality reviews.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Instrument a small agent with traces and structured logs and metrics and build a simple alert.

### 12.2 Step-by-step implementation

1. Add OpenTelemetry spans for the agent run and for each model and tool call.
2. Record tokens and tool names and errors as span attributes.
3. Write JSON logs that include the trace ID.
4. Compute success rate and p95 latency and cost per run from a batch of runs.
5. Add alerts for success rate below 90 percent and p95 above a chosen limit.

### 12.3 Production-ready approach

Export spans through OTLP to Langfuse or Jaeger. Send metrics to Prometheus and build a Grafana dashboard. Redact phone numbers and emails before export. Sample normal traces and keep every failed one.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is broken trace context in async or background code. Spans then appear as separate traces and one run looks like many. Another is missing token counts on streamed responses because usage arrives only in the last chunk.

### 13.2 Debugging techniques

Start from the metric that moved and filter traces by time and status. Open the slowest or failed traces and compare them with healthy ones. Look at the exact model input at the failing step.

### 13.3 Monitoring

Monitor success rate and p95 latency and cost per run and tool error rate per tool and handoff rate. Also check that traces are still arriving because a broken exporter looks like a quiet system.

### 13.4 Logging

Use structured logs with trace ID and agent name and step and tool and outcome. Log decisions such as why the agent handed off to a human.

### 13.5 Security

Traces hold prompts and tool outputs that may include personal data or secrets. Redact before export and limit access to the tracing tool. Check the data retention settings of any third party service.

### 13.6 Cost optimization

Use traces to find expensive runs and steps. Long loops and oversized prompts usually show up at once. Sampling and retention limits keep the observability bill itself under control.

---

## 14. Summary

### 14.1 Key takeaways

- Monitoring tracks known signals and alerts. Observability lets you explain any run.
- Logs and metrics and traces linked by a trace ID are the core.
- Agent metrics include task success and cost per run and tool errors and handoffs.
- OpenTelemetry GenAI conventions and tools like LangSmith and Langfuse make agent traces standard.

### 14.2 Important points to remember

- Trace every model and tool call.
- Put the trace ID on every log line.
- Redact personal data before export.
- This completes the AI Agents and Tool Calling category. The next lesson starts Orchestration Frameworks with what is orchestration.

### 14.3 Quick revision

Monitoring and observability make agent behaviour visible through logs and metrics and traces linked by a trace ID. Agent specific metrics cover success and cost and tool errors. This completes the AI Agents and Tool Calling category. The next lesson starts Orchestration Frameworks with what is orchestration.

