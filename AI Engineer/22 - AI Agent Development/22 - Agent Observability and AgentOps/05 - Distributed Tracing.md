# Distributed Tracing

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-distributed-tracing

Real agents rarely live alone. The agent service calls a loan service which calls a document service which may call a storage service. Each team runs its own service with its own logs. When a user waits eight seconds for a reply every team looks at its own logs and finds nothing odd. **Distributed tracing** follows one request across all of these services. The first service creates a trace id. Every call it makes passes that id along in a header with the id of the calling span. Each service adds its own spans under the same trace. A tracing tool then joins them into one tree that shows where the time went.

![The agent service starts the trace. Its id is sent in headers. Next the loan service adds a child span. Then the document service adds one too. One tree covers all services](../images/aad-distributed-tracing/overview.png)

*One request followed across every service.*

This lesson covers trace context and how it is passed between services. It also covers how to read time spent inside each service. A Python example then follows a loan status question through three services with and without the trace id.

---

## 1. Understanding Distributed Tracing

These words describe tracing across service boundaries.

- **Distributed trace:** One trace whose spans come from several services.
- **Trace context:** The trace id and parent span id passed with each call.
- **Propagation:** Sending the trace context from one service to the next.
- **traceparent header:** The standard HTTP header that carries trace context.
- **Own time:** Time a span spent itself without its children. Tracing tools often call it self time.
- **OpenTelemetry:** An open standard and set of libraries for traces and metrics and logs.

> 💡 **Think of It Like This**
> 
> Think of a file moving through offices of a cooperative bank in Ambassa. The front desk gives the file a number and writes the time on a cover sheet. The loan section writes its own in and out times on the same sheet before sending it to the records room.
> 
> When a member complains of delay the manager reads one sheet and sees the file sat six days in records.
> 
> **The file number is the trace id. Each office writing on the same sheet is propagation. Reading one sheet is the joined trace.**

---

## 2. A Real Story: Not Our Service

Ambassa is the headquarters of Dhalai district in Tripura. It lies on the highway that links Agartala with the north of the state.

### 2.1 The Setup

A cooperative bank in Ambassa ran an agent that answered members about their loans. The agent called a loan service which fetched the sanction letter from a document service. General manager Bidyut Debbarma wanted members to stop queueing at the branch. Developer Rinku Reang built the agent while two other teams ran the loan and document services.

### 2.2 What Went Wrong

Replies began to take eight seconds. The agent team blamed the loan service. In reply the loan team showed logs where its own work took a fraction of a second. The document team said their service was fine because nobody had complained to them.

Each team looked at a separate set of logs with no shared id. The slow replies went on for a month.

![A member waited eight seconds. Each team saw only its own logs. Every team said not our service. Slow replies went on for a month](../images/aad-distributed-tracing/blame.png)

*Separate logs cannot show a shared delay.*

### 2.3 One Trace for Every Request

Rinku agreed a common tracing setup with the other teams.

> 💡 **Step by Step**
> 
> - The agent service created a trace id for every member question.
> - Each outgoing call carried the trace id and caller span id in a header.
> - The loan and document services read the header and added child spans.
> - All spans were sent to one tracing store.
> - A view of own time per service showed the document service took most of it.
> - The document team found a slow storage call and fixed it.

---

## 3. Trace Context

A small piece of data travels with every call.

![Trace context holds the trace id shared by the request and the parent span id of the caller and flags such as whether the trace is sampled](../images/aad-distributed-tracing/context.png)

*Small enough to send with every call.*

| Part | Example | Purpose |
|---|---|---|
| Trace id | t007 | Groups all spans of one request |
| Parent span id | s008 | Places the new span under its caller |
| Sampled flag | 01 | Says whether to keep this trace |

> **Golden Rule**
> 
> Pass trace context on every hop including queues and background jobs. One service that drops it splits the request into pieces nobody can join.

---

## 4. Passing Context Across Hops

Each kind of hop needs its own way to carry the context.

- **HTTP calls:** The traceparent header.
- **Message queues:** A field in the message metadata.
- **Background jobs:** Saved with the job when it is queued.
- **Model provider calls:** Wrap them as child spans in your own service.
- **Agent to agent calls:** Pass the context with each task you send.

### 4.1 The Real traceparent Header

The W3C Trace Context standard fixes the format of the header. A real value looks like `00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01`. The first part is the version. Next comes the trace id in 32 hex characters and then the parent span id in 16 hex characters. The last part holds flags and its lowest bit says whether the trace is sampled. You rarely build this by hand. OpenTelemetry gives you `inject` to write the context into outgoing headers and `extract` to read it on the other side.

```python
from opentelemetry import trace
from opentelemetry.propagate import extract, inject
from opentelemetry.sdk.trace import TracerProvider

trace.set_tracer_provider(TracerProvider())
tracer = trace.get_tracer("loan-agent")


def loan_service(headers):
    ctx = extract(headers)
    with tracer.start_as_current_span("get loan status", context=ctx) as span:
        return span.get_span_context().trace_id


with tracer.start_as_current_span("answer member") as root:
    headers = {}
    inject(headers)
    version, trace_hex, parent_hex, flags = headers["traceparent"].split("-")
    print("header parts:", version, len(trace_hex), "hex", len(parent_hex), "hex")
    child_trace = loan_service(headers)
    print("same trace id:", child_trace == root.get_span_context().trace_id)
```

Install it with `pip install opentelemetry-sdk` and run the file. The loan service starts its span inside the context it read from the header so both spans share one trace id.

```text
header parts: 00 32 hex 16 hex
same trace id: True
```

In real services you seldom call these two functions yourself either. The OpenTelemetry instrumentation packages for requests and httpx and FastAPI and similar libraries inject and extract the header on every call. Queues and background jobs are where teams most often have to add it by hand.

---

## 5. Reading Time Across Services

Total time and own time answer different questions.

| Measure | Question | Loan Example |
|---|---|---|
| Total span time | How long did this call take with everything under it | Loans 6400 ms |
| Own time | How long did this service itself take | Loans 200 ms |
| Share of request | Which service to fix first | Documents 79 percent |

---

## 6. Distributed Tracing in Python

This example sends one loan question through three services. The agent calls the loan service which calls the document service. Each service starts a span. In the first run no header is passed so each service starts its own trace. In the second the traceparent header carries the trace id and the caller span id. The joined trace then shows own time for each service.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Services are plain functions and a header is a small dictionary. The ids are short labels such as t007 and s008 so the output is easy to read. Section 4.1 shows the real header format.

```python
import itertools
import random

IDS = itertools.count(1)
SPANS = []


def new_id(prefix):
    return f"{prefix}{next(IDS):03d}"


class Clock:
    def __init__(self):
        self.ms = 0


CLOCK = Clock()
RNG = random.Random(5)


def start_span(service, name, headers, propagate):
    parent = headers.get("traceparent") if propagate else None
    if parent:
        trace_id, parent_id = parent.split("-")
    else:
        trace_id, parent_id = new_id("t"), None
    span = {"trace": trace_id, "id": new_id("s"), "parent": parent_id,
            "service": service, "name": name, "start": CLOCK.ms}
    SPANS.append(span)
    return span, {"traceparent": f"{trace_id}-{span['id']}"}


def end_span(span):
    span["end"] = CLOCK.ms


def document_service(headers, propagate):
    span, _ = start_span("documents", "fetch sanction letter", headers, propagate)
    CLOCK.ms += 6200 if RNG.random() < 0.8 else 300
    end_span(span)
    return "letter.pdf"


def loan_service(headers, propagate):
    span, out = start_span("loans", "get loan status", headers, propagate)
    CLOCK.ms += 150
    doc = document_service(out, propagate)
    CLOCK.ms += 50
    end_span(span)
    return {"status": "sanctioned", "doc": doc}


def agent(question, propagate):
    span, out = start_span("agent", "answer member", {}, propagate)
    CLOCK.ms += 800
    result = loan_service(out, propagate)
    CLOCK.ms += 600
    end_span(span)
    return result


def show(propagate):
    SPANS.clear()
    CLOCK.ms = 0
    agent("Is my loan sanctioned?", propagate)
    traces = sorted({s["trace"] for s in SPANS})
    print(f"Spans: {len(SPANS)}  separate traces: {len(traces)}")
    by_id = {s["id"]: s for s in SPANS}
    for s in SPANS:
        depth = 0
        p = s["parent"]
        while p:
            depth += 1
            p = by_id[p]["parent"]
        label = "  " * depth + s["service"]
        print(f"  trace {s['trace']}  {label:<14} {s['name']:<22} {s['end'] - s['start']:>5} ms")
    if len(traces) == 1:
        own = {}
        for s in SPANS:
            kids = sum(k["end"] - k["start"] for k in SPANS if k["parent"] == s["id"])
            own[s["service"]] = s["end"] - s["start"] - kids
        worst = max(own, key=own.get)
        total = SPANS[0]["end"] - SPANS[0]["start"]
        print(f"  own time per service: {own}")
        print(f"  slowest part: {worst} with {own[worst] / total:.0%} of the request")


def main():
    print("Without trace context")
    show(False)
    print()
    print("With trace context in headers")
    show(True)


main()
```

### 6.2 What You Will See

Save the file as distributed_tracing.py and run `python distributed_tracing.py`.

```text
Without trace context
Spans: 3  separate traces: 3
  trace t001  agent          answer member           7800 ms
  trace t003  loans          get loan status         6400 ms
  trace t005  documents      fetch sanction letter   6200 ms

With trace context in headers
Spans: 3  separate traces: 1
  trace t007  agent          answer member           7800 ms
  trace t007    loans        get loan status         6400 ms
  trace t007      documents  fetch sanction letter   6200 ms
  own time per service: {'agent': 1400, 'loans': 200, 'documents': 6200}
  slowest part: documents with 79% of the request
```

### 6.3 How the Code Works

1. **start_span.** Reads the trace context from the headers or starts a new trace.
2. **end_span.** Saves the end time of a span.
3. **agent and loan_service and document_service.** Each makes a span and passes new headers on.
4. **show.** Prints the spans with depth and works out own time per service.
5. **propagate.** Switches header passing on or off.

Look at the first run. Three spans landed in three separate traces so no one could tie them together. With the header all three share trace t007 and nest under each other. The document service spent 6200 ms of its own time which is 79 percent of the request. The loan service spent only 200 ms.

### 6.4 Try These Changes Yourself

1. Add a storage service under documents and pass the header.
2. Drop the header only in the loan service and see the split.
3. Add a sampled flag and skip saving spans when it is off.

---

## 7. Common Mistakes

These mistakes break the chain of a request.

### 7.1 Mistakes Teams Make

- One service that does not pass the header on.
- Queues and jobs that lose the context.
- Each team using a different tracing format.
- Looking at total time and blaming the caller.
- Sending spans to different stores.
- Clocks out of sync between machines.

> **Golden Rule**
> 
> Agree on one tracing standard across teams. OpenTelemetry and the traceparent header are the common choice.

---

## 8. Interview Questions

These questions check whether you understand distributed tracing.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is distributed tracing? | Following one request across many services. |
| What is trace context? | The trace id and parent span id passed with calls. |
| Which HTTP header carries it? | The traceparent header. |
| What is own time? | Time a span spent without its children. |
| What breaks a distributed trace? | A hop that does not pass the context. |
| Name an open standard for tracing. | OpenTelemetry. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Create a trace id at the first service.
- Pass context on every hop.
- Send all spans to one store.
- Compare own time across services.
- Use one standard across teams.

### 9.2 What Comes Next

Traces show where time goes in one run. The next lesson **Latency Measurement** covers measuring speed across all runs.

