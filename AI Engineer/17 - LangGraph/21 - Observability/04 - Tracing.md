# Tracing

*AI Engineer › LangGraph › Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/tracing-2

LangSmith Integration and Logging both touched on tracing without defining it. This topic covers the concept properly: traces and spans that follow one request through every node subgraph and external call. It also covers OpenTelemetry the vendor-neutral standard to use when a team's observability stack is not LangSmith.

A trace is the complete record of one request's journey. A span is one unit of work inside that journey such as one node's execution or one tool call. Spans nest to show parent-child relationships which matters most once Module 15's subgraphs are involved. LangSmith calls each unit a run and OpenTelemetry calls it a span but the idea is the same.

![One request a span per node spans nested across subgraphs tools and external calls](../images/tracing-2/1786091329197-813846826.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A company already had a company-wide observability stack built on OpenTelemetry covering every other service it ran. It needed the LangGraph agent's traces in that same system and not in a separate LangChain-specific tool. Instrumenting the graph with OpenTelemetry spans put the agent inside the same trace as the API gateway that received the request and the database it queried.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A team already invested in a vendor-neutral observability standard does not want a separate tracing tool that cannot join its existing traces. Two tools mean two places to look during an incident.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding tracing at the level of traces and spans and knowing OpenTelemetry as a vendor-neutral option lets a team fit LangGraph observability into whatever stack it already has.

---

## 2. Core Concepts

### 2.1 A trace is one complete request

A trace represents the entire journey of one request: from the incoming API call through graph.invoke and every node tool call and external service it touches. Every span in it shares one trace id.

### 2.2 A span is one unit of work

A span is one piece of work inside a trace such as one node execution or one tool call. It has a name a start time an end time a status and attributes such as the model name or the number of documents retrieved.

### 2.3 Nested spans reflect real structure

Each span records the id of its parent. A subgraph's node spans sit inside the span of the node that called the subgraph. Reading the tree top to bottom tells you which work happened inside which other work.

### 2.4 OpenTelemetry as a vendor-neutral standard

OpenTelemetry often shortened to OTel is a CNCF project that defines a standard API SDK and wire format called OTLP for traces metrics and logs. Any compatible backend such as Jaeger Grafana Tempo Honeycomb Datadog or LangSmith itself can receive the same spans. It also has GenAI semantic conventions with attribute names such as gen_ai.request.model so different tools label model calls the same way.

### 2.5 Context propagation links the spans

When code opens a span with start_as_current_span the span becomes the current one. Any span opened inside it becomes its child automatically. Across services the trace id travels in the traceparent HTTP header defined by the W3C Trace Context standard so a span in another service can join the same trace.

| Concept | Represents | LangSmith name |
|---|---|---|
| Trace | The complete journey of one request | Trace |
| Span | One unit of work inside that trace | Run |
| Parent span | The work that started this unit | Parent run |
| Attributes | Key value details on a span | Metadata and tags |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow understanding tracing structure**
> 
> - Every graph.invoke call starts a new trace unless a span is already open such as one for the incoming HTTP request.
> - Each node execution becomes its own span inside that trace.
> - A subgraph's nodes become nested spans that mirror Module 15's composition.
> - Choose LangSmith for the simplest setup or OpenTelemetry to join an existing vendor-neutral stack.

![LangSmith being LangChain-native and easiest to set up versus OpenTelemetry being vendor-neutral and fitting an existing stack](../images/tracing-2/1786091331651-664624398.png)

---

## 4. Architecture & System Design

### 4.1 Nested spans mirroring nested subgraphs

The span tree mirrors the graph's composition. When a request is slow you open the trace and look for the widest span. Its children tell you whether the time went to retrieval a model call or a subgraph.

You do not have to choose only one tool. The LangSmith SDK can export LangChain and LangGraph runs as OpenTelemetry spans when LANGSMITH_OTEL_ENABLED=true is set with the langsmith[otel] extra installed. LangSmith can also receive OTLP data. Open source instrumentations such as OpenInference and OpenLLMetry produce OTel spans for LangChain too.

---

## 5. Examples

### 5.1 A simple example

LangSmith builds its trace from LangChain callbacks. A small callback handler can print the same run tree offline so you see the structure without an account. Each run receives its own run_id and its parent's parent_run_id.

```python
from typing import TypedDict
from langchain_core.callbacks import BaseCallbackHandler
from langgraph.graph import StateGraph, START, END

class RunTreePrinter(BaseCallbackHandler):
    def __init__(self):
        self.depth = {}

    def on_chain_start(self, serialized, inputs, *, run_id, parent_run_id=None, **kwargs):
        level = self.depth.get(parent_run_id, -1) + 1
        self.depth[run_id] = level
        print("  " * level + kwargs.get("name", "?"))

class State(TypedDict):
    value: int

def step_one(state: State) -> dict:
    return {"value": state["value"] + 1}

def step_two(state: State) -> dict:
    return {"value": state["value"] * 2}

builder = StateGraph(State)
builder.add_node("step_one", step_one)
builder.add_node("step_two", step_two)
builder.add_edge(START, "step_one")
builder.add_edge("step_one", "step_two")
builder.add_edge("step_two", END)
graph = builder.compile()

result = graph.invoke({"value": 5}, config={"callbacks": [RunTreePrinter()]})
print(result)
```

The output is LangGraph then step_one and step_two indented under it and finally {'value': 12}. The top run is the graph itself and each node is a child run. LangSmith shows exactly this tree.

### 5.2 A slightly bigger example

The same handler on a graph that contains a subgraph shows real parent-child nesting.

```python
from typing import TypedDict
from langchain_core.callbacks import BaseCallbackHandler
from langgraph.graph import StateGraph, START, END

class RunTreePrinter(BaseCallbackHandler):
    def __init__(self):
        self.depth = {}

    def on_chain_start(self, serialized, inputs, *, run_id, parent_run_id=None, **kwargs):
        level = self.depth.get(parent_run_id, -1) + 1
        self.depth[run_id] = level
        print("  " * level + kwargs.get("name", "?"))


class State(TypedDict):
    text: str
    cleaned: str
    word_count: int

def clean_text(state: State) -> dict:
    return {"cleaned": state["text"].strip().lower()}

def count_words(state: State) -> dict:
    return {"word_count": len(state["cleaned"].split())}

def save(state: State) -> dict:
    return {}

sub_builder = StateGraph(State)
sub_builder.add_node("clean_text", clean_text)
sub_builder.add_node("count_words", count_words)
sub_builder.add_edge(START, "clean_text")
sub_builder.add_edge("clean_text", "count_words")
sub_builder.add_edge("count_words", END)
preprocessing = sub_builder.compile()

outer = StateGraph(State)
outer.add_node("preprocessing", preprocessing)
outer.add_node("save", save)
outer.add_edge(START, "preprocessing")
outer.add_edge("preprocessing", "save")
outer.add_edge("save", END)
graph = outer.compile()

graph.invoke({"text": "  Tracing Nested Subgraphs  ", "cleaned": "", "word_count": 0}, config={"callbacks": [RunTreePrinter()]})
```

```text
LangGraph
  preprocessing
    LangGraph
      clean_text
      count_words
  save
```

The subgraph is itself a compiled graph so it appears as a LangGraph run inside the preprocessing node with its own two nodes inside it. The save node sits back at the outer level.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A large enterprise can connect a LangGraph-based internal assistant to its company-wide OpenTelemetry setup. A single trace then covers the HTTP request the agent's nodes and the downstream microservices it calls so engineers see one view across all systems.

---

## 6. Code Implementation

Manual OpenTelemetry spans around two nodes inside a span for the incoming request. The in-memory exporter keeps finished spans in a list so the script can print them. In production you would use an OTLP exporter that sends them to your tracing backend.

```python
import time
from typing import TypedDict
from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.trace.export.in_memory_span_exporter import InMemorySpanExporter
from langgraph.graph import StateGraph, START, END

exporter = InMemorySpanExporter()
provider = TracerProvider()
provider.add_span_processor(SimpleSpanProcessor(exporter))
trace.set_tracer_provider(provider)
tracer = trace.get_tracer("support-agent")

class State(TypedDict):
    question: str
    docs: list
    answer: str

def retrieve(state: State) -> dict:
    with tracer.start_as_current_span("node.retrieve") as span:
        time.sleep(0.05)
        docs = ["refund policy", "delivery times"]
        span.set_attribute("retrieve.doc_count", len(docs))
        return {"docs": docs}

def generate(state: State) -> dict:
    with tracer.start_as_current_span("node.generate") as span:
        time.sleep(0.12)
        span.set_attribute("gen_ai.request.model", "fake-model")
        return {"answer": f"Based on {len(state['docs'])} documents: refunds take 5 to 7 days"}

builder = StateGraph(State)
builder.add_node("retrieve", retrieve)
builder.add_node("generate", generate)
builder.add_edge(START, "retrieve")
builder.add_edge("retrieve", "generate")
builder.add_edge("generate", END)
graph = builder.compile()

with tracer.start_as_current_span("POST /chat"):
    result = graph.invoke({"question": "How long do refunds take?", "docs": [], "answer": ""})

spans = exporter.get_finished_spans()
by_id = {s.context.span_id: s for s in spans}
for s in sorted(spans, key=lambda s: s.start_time):
    parent = by_id.get(s.parent.span_id).name if s.parent else "none"
    ms = (s.end_time - s.start_time) / 1e6
    print(f"{s.name:14} parent={parent:10} ~{round(ms, -1):.0f}ms same_trace={s.context.trace_id == spans[-1].context.trace_id}")
print(result["answer"])
```

```text
POST /chat     parent=none       ~180ms same_trace=True
node.retrieve  parent=POST /chat ~50ms same_trace=True
node.generate  parent=POST /chat ~120ms same_trace=True
Based on 2 documents: refunds take 5 to 7 days
```

Both node spans have POST /chat as their parent and share its trace id because the request span was current when graph.invoke ran. The durations come from the sleeps and will differ by a few milliseconds on your machine. This needs the opentelemetry-sdk package and runs fully offline.

---

## 7. Libraries & Ecosystem

- LangSmith from the earlier topic which records runs automatically with no code changes.
- opentelemetry-api and opentelemetry-sdk plus an exporter such as opentelemetry-exporter-otlp for vendor-neutral tracing.
- LANGSMITH_OTEL_ENABLED with langsmith[otel] to export LangChain runs as OTel spans.
- OpenInference and OpenLLMetry instrumentations which create OTel spans for LangChain automatically.
- Backends such as Jaeger Grafana Tempo Honeycomb Datadog and Arize Phoenix that accept OTLP.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Nested spans accurately reflect a composed system's real structure.
- OpenTelemetry lets LangGraph traces join any existing vendor-neutral observability stack.
- Span durations point straight at the slow part of a request.

### 8.2 Limitations

- OpenTelemetry needs more setup than LangSmith's environment variable switch.
- Deep subgraph nesting produces large trees that take care to navigate.
- Spans for model calls can hold prompts and outputs so the same data privacy care as logging applies.

### 8.3 Alternatives to consider

For numeric measurements over time such as average latency or cost per request rather than single trace records Metrics the next topic in this module covers that aggregate view.

---

## 9. Best Practices

- Choose LangSmith for the simplest setup unless you already run an OpenTelemetry stack.
- Use OpenTelemetry when traces must join an established vendor-neutral company-wide stack.
- Open a span for the incoming request so node spans share its trace id.
- Add useful attributes such as model name document count and thread_id to spans.

---

## 10. Real Company Usage

OpenTelemetry is a CNCF project formed in 2019 from the merger of OpenTracing and OpenCensus. Major vendors including Datadog New Relic Honeycomb Grafana and the main cloud providers accept OTLP data.

LangSmith documents OpenTelemetry support in both directions: sending LangChain runs out as OTel spans and receiving OTel traces from other code. This lets teams mix it with an existing stack.

The OpenTelemetry GenAI semantic conventions define shared attribute names for model calls so traces from different frameworks and vendors can be compared in one backend.

---

## 11. Hands-on Project

Here is a working graph with a nested subgraph traced with OpenTelemetry. A small wrapper opens a span per node and the script prints the span tree with durations and the slowest node.

```python
import time
from typing import TypedDict
from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.trace.export.in_memory_span_exporter import InMemorySpanExporter
from langgraph.graph import StateGraph, START, END

exporter = InMemorySpanExporter()
provider = TracerProvider()
provider.add_span_processor(SimpleSpanProcessor(exporter))
trace.set_tracer_provider(provider)
tracer = trace.get_tracer("text-pipeline")

def traced(name, func):
    def wrapper(state):
        with tracer.start_as_current_span(name):
            return func(state)
    return wrapper

class State(TypedDict):
    text: str
    cleaned: str
    word_count: int

def clean_text(state: State) -> dict:
    time.sleep(0.02)
    return {"cleaned": state["text"].strip().lower()}

def count_words(state: State) -> dict:
    time.sleep(0.08)
    return {"word_count": len(state["cleaned"].split())}

def store(state: State) -> dict:
    time.sleep(0.03)
    return {}

sub_builder = StateGraph(State)
sub_builder.add_node("clean_text", traced("clean_text", clean_text))
sub_builder.add_node("count_words", traced("count_words", count_words))
sub_builder.add_edge(START, "clean_text")
sub_builder.add_edge("clean_text", "count_words")
sub_builder.add_edge("count_words", END)
preprocessing = sub_builder.compile()

def run_preprocessing(state: State) -> dict:
    with tracer.start_as_current_span("preprocessing"):
        return preprocessing.invoke(state)

outer = StateGraph(State)
outer.add_node("preprocessing", run_preprocessing)
outer.add_node("store", traced("store", store))
outer.add_edge(START, "preprocessing")
outer.add_edge("preprocessing", "store")
outer.add_edge("store", END)
graph = outer.compile()

with tracer.start_as_current_span("request"):
    result = graph.invoke({"text": "  Tracing Nested Subgraphs  ", "cleaned": "", "word_count": 0})

spans = exporter.get_finished_spans()
parents = {s.context.span_id: (s.parent.span_id if s.parent else None) for s in spans}

def depth(span_id):
    level = 0
    while parents.get(span_id):
        span_id = parents[span_id]
        level += 1
    return level

for s in sorted(spans, key=lambda s: s.start_time):
    ms = (s.end_time - s.start_time) / 1e6
    print("  " * depth(s.context.span_id) + f"{s.name} ({ms:.0f} ms)")

slowest = max((s for s in spans if s.name not in ("request", "preprocessing")), key=lambda s: s.end_time - s.start_time)
print("Slowest node:", slowest.name)
print(result)
```

Running it prints a tree like this. The milliseconds will vary slightly:

```text
request (148 ms)
  preprocessing (111 ms)
    clean_text (25 ms)
    count_words (85 ms)
  store (35 ms)
Slowest node: count_words
{'text': '  Tracing Nested Subgraphs  ', 'cleaned': 'tracing nested subgraphs', 'word_count': 3}
```

clean_text and count_words appear inside preprocessing which is inside request. That is the parent-child structure of the graph. The tree also answers the practical question: count_words took most of the preprocessing time so that is where to optimise first.

---

## 12. Production Tips & Debugging

- Use the nested span structure to jump straight into a subgraph's internal execution when debugging.
- Choose LangSmith or OpenTelemetry based on whether an existing vendor-neutral stack already exists.
- Review span durations to find which node or subgraph is the slowest part of a request.
- Use BatchSpanProcessor with an OTLP exporter in production. SimpleSpanProcessor exports each span one by one and is meant for demos and tests.

> **Common mistake**
> 
> Treating a trace as a flat list of events instead of a nested tree. You then miss the ability to open one subgraph's internal execution when investigating a confusing or slow request. A related mistake is starting graph.invoke outside the request span which splits one request into two unrelated traces.

---

## 13. Summary

Tracing follows one request through a trace made of nested spans one per node. The nesting mirrors Module 15's subgraph composition.

- Choose LangSmith for the simplest setup and OpenTelemetry to join an existing vendor-neutral stack.
- Nested spans and their durations make a complex composed system easier to debug.
- The next topic Metrics covers aggregate numeric measurements over time which complement individual traces.

