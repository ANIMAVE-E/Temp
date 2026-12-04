# Progress Updates

*AI Engineer › LangGraph › Streaming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/progress-updates

Graph Streaming covered combining raw stream events. Progress updates is about presentation. It translates raw node names and technical events into simple text a real user wants to see like Document read instead of a raw dict with a node name key.

This is genuinely the layer that sits between the technical streaming mechanisms covered throughout this module and an actual polished user interface mapping internal node names to friendly readable labels.

![Raw stream events translated into human-friendly text extracting data analyzing](../images/progress-updates/1786087444068-324591529.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's early prototype showed raw node names to users like "extract_data_node complete" which felt technical and confusing. Mapping each internal node name to a friendly label made the same progress information feel polished. They also learned that labels must match timing: a message saying Extracting your data... that appears after extraction has finished just looks broken.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Raw internal node names and technical event structures are not meant for end users to see directly and showing them as-is undermines an otherwise polished product experience.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Progress updates translate raw streaming events into simple friendly text turning technical internals into a genuinely polished user-facing experience.

---

## 2. Core Concepts

### 2.1 A mapping from node name to friendly label

A simple dict mapping each internal node name to a human-readable progress message is the core building block translating a technical event stream into presentable text.

### 2.2 Building on event streaming

Progress updates often consume the node keyed events from stream_mode="updates" from Event Streaming because that structure maps cleanly onto one friendly message per completed step. Sections 2.5 and 2.6 cover two other sources for when that is not enough.

### 2.3 Handling steps not worth mentioning

Not every internal node needs its own user-facing message. A well-designed mapping can also choose to skip minor purely internal steps entirely showing only genuinely meaningful progress.

### 2.4 Keeping messages accurate and current

As a graph's nodes change over time the friendly-label mapping needs updating too or new nodes will silently show no progress message or an old one falls out of sync with what actually happens.

| Source | When it arrives | Label style |
|---|---|---|
| stream_mode="updates" | After a node finishes | Past tense: Payment received |
| stream_mode="tasks" start event | Just before a node runs | In progress: Taking payment... |
| stream_mode="custom" | Whenever the node calls its writer | Whatever the node sends: Indexing part 2 of 3 |

### 2.5 Timing decides the wording

An updates event arrives only after a node has finished. If you print Reading your document... at that moment the reading is already over and the user sees each message one step late. Either use past tense labels with updates or use stream_mode="tasks" which sends an event when a node starts and another when it finishes.

### 2.6 Progress from inside a long node

Some nodes take a long time on their own such as embedding hundreds of chunks. Node level events say nothing until such a node ends. Call get_stream_writer() from langgraph.config inside the node and pass it any dict. Those dicts arrive in the stream under stream_mode="custom" while the node is still running.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building progress updates**
> 
> - Pick the stream: updates for finished steps or tasks for steps that are starting or custom for progress inside a node.
> - Look up each node name in a friendly label mapping dict.
> - Display or send only the friendly label and skip nodes without a meaningful one.
> - Keep the mapping updated as the graph's nodes change.

![A node name mapped to a friendly label for that step](../images/progress-updates/1786087446590-190299761.png)

---

## 4. Architecture & System Design

### 4.1 A clean separation of concerns

Keeping the friendly-label mapping separate from the graph's own node logic keeps presentation concerns cleanly separated from the actual processing logic.

---

## 5. Examples

### 5.1 A simple example

A train ticket booking graph that maps each finished step to a short past tense label with a step counter.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    amount: int
    paid: bool
    ticket: str

def take_payment(state: State) -> dict:
    return {"paid": True}

def book_seat(state: State) -> dict:
    return {"ticket": "PNR 4521873390"}

def send_sms(state: State) -> dict:
    return {}

builder = StateGraph(State)
builder.add_node("take_payment", take_payment)
builder.add_node("book_seat", book_seat)
builder.add_node("send_sms", send_sms)
builder.add_edge(START, "take_payment")
builder.add_edge("take_payment", "book_seat")
builder.add_edge("book_seat", "send_sms")
builder.add_edge("send_sms", END)
graph = builder.compile()

DONE_LABELS = {
    "take_payment": "Payment received",
    "book_seat": "Seat booked",
    "send_sms": "SMS sent",
}

for i, event in enumerate(graph.stream({"amount": 1450, "paid": False, "ticket": ""}, stream_mode="updates"), start=1):
    for node_name in event:
        print(f"Step {i} of {len(DONE_LABELS)} done: {DONE_LABELS[node_name]}")
```

Output: Step 1 of 3 done: Payment received then Step 2 of 3 done: Seat booked then Step 3 of 3 done: SMS sent. The labels use past tense on purpose because each updates event arrives after its node finishes.

### 5.2 A slightly bigger example

A single slow node that reports its own progress while it runs using get_stream_writer and stream_mode="custom".

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.config import get_stream_writer

class State(TypedDict):
    chunks: list[str]
    indexed: int

def index_chunks(state: State) -> dict:
    write = get_stream_writer()
    total = len(state["chunks"])
    for n, chunk in enumerate(state["chunks"], start=1):
        write({"message": f"Indexing part {n} of {total}"})
    return {"indexed": total}

def finish(state: State) -> dict:
    return {}

builder = StateGraph(State)
builder.add_node("index_chunks", index_chunks)
builder.add_node("finish", finish)
builder.add_edge(START, "index_chunks")
builder.add_edge("index_chunks", "finish")
builder.add_edge("finish", END)
graph = builder.compile()

LABELS = {"index_chunks": "Your files are indexed"}

for mode, payload in graph.stream(
    {"chunks": ["intro", "pricing", "faq"], "indexed": 0},
    stream_mode=["custom", "updates"],
):
    if mode == "custom":
        print(payload["message"])
    else:
        for node_name in payload:
            if node_name in LABELS:
                print(LABELS[node_name])
```

Output: Indexing part 1 of 3 then Indexing part 2 of 3 then Indexing part 3 of 3 and then Your files are indexed. The first three lines come from inside the running node through the custom stream. The last one comes from the updates stream after the node finishes. Outside streaming (for example with invoke) the writer silently does nothing so the node still works.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document analysis tool mapped its internal node names parse_pdf extract_entities run_classifier aggregate_results to friendly messages like "Reading document..." "Identifying key details..." "Categorizing content..." "Finalizing results..." giving users a genuinely pleasant understandable progress experience.

---

## 6. Code Implementation

The same mapping idea driven by stream_mode="tasks" so that in progress labels appear when each step starts.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    document: str
    parsed: bool
    validated: bool
    summarized: bool

def parse_document(state: State) -> dict:
    return {"parsed": True}

def validate_content(state: State) -> dict:
    return {"validated": True}

def generate_summary(state: State) -> dict:
    return {"summarized": True}

builder = StateGraph(State)
builder.add_node("parse_document", parse_document)
builder.add_node("validate_content", validate_content)
builder.add_node("generate_summary", generate_summary)
builder.add_edge(START, "parse_document")
builder.add_edge("parse_document", "validate_content")
builder.add_edge("validate_content", "generate_summary")
builder.add_edge("generate_summary", END)

graph = builder.compile()

FRIENDLY_LABELS = {
    "parse_document": "Reading your document...",
    "validate_content": "Checking content quality...",
    "generate_summary": "Preparing your summary...",
}

for task in graph.stream(
    {"document": "sample.pdf", "parsed": False, "validated": False, "summarized": False},
    stream_mode="tasks",
):
    if "input" in task:
        message = FRIENDLY_LABELS.get(task["name"])
        if message:
            print(message)
```

Output: Reading your document... then Checking content quality... then Preparing your summary... This time each label is printed when its node starts because tasks mode sends a start event (it has an input key) before the node runs and a finish event (with a result key) afterwards. That is why in progress wording fits here.

---

## 7. Libraries & Ecosystem

- stream_mode="updates" from Event Streaming gives one event per finished step.
- stream_mode="tasks" gives a start event (with an input key) and a finish event (with a result key) for every node so you can show what is running now.
- get_stream_writer from langgraph.config together with stream_mode="custom" lets a node send its own progress messages while it runs.
- A plain Python dict mapping node names to friendly labels and any WebSocket or server sent events connection to forward them to a real interface.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Turns technical internal details into a genuinely polished user-facing experience.
- Keeps presentation concerns cleanly separated from the graph's own processing logic.
- Simple to implement just a lookup dict layered on top of existing event streaming.

### 8.2 Limitations

- The mapping needs ongoing maintenance as a graph's nodes change over time.
- Choosing which steps deserve a user-facing message versus which to skip is a real design judgment.
- updates events arrive only after a node finishes so on their own they cannot show what is starting now.

### 8.3 Alternatives to consider

For the specific common case of a chat-style interface needing live-typing responses Live Responses the final topic in this module covers that focused complementary pattern.

---

## 9. Best Practices

- Keep the friendly-label mapping in one clear centralized location easy to update alongside the graph's own node changes.
- Only surface genuinely meaningful steps to the user skipping minor internal processing nodes.
- Write friendly messages in plain natural language avoiding technical jargon a real user would not understand.

---

## 10. Real Company Usage

LangGraph supports this directly through stream_mode="custom" and get_stream_writer so a node can push its own progress messages such as Searching 3 sources. Agent interfaces like the open source Agent Chat UI show tool and step activity in a similar friendly way.

Teams usually keep the mapping next to the graph definition so a renamed or new node is caught in code review. A small test that checks every node name has a label or is listed as hidden catches drift automatically.

The pattern is also common outside LangGraph. CI dashboards and food delivery apps show a few friendly stages (Order placed then Preparing then Out for delivery) and hide the many internal steps behind them. A label mapping gives your agent the same feel.

---

## 11. Hands-on Project

Here is a working graph with a friendly-label mapping that deliberately skips a purely internal step only surfacing genuinely meaningful progress to the user.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    order_id: str
    validated: bool
    logged_internally: bool
    confirmed: bool

def validate_order(state: State) -> dict:
    return {"validated": True}

def internal_audit_log(state: State) -> dict:
    return {"logged_internally": True}

def confirm_order(state: State) -> dict:
    return {"confirmed": True}

builder = StateGraph(State)
builder.add_node("validate_order", validate_order)
builder.add_node("internal_audit_log", internal_audit_log)
builder.add_node("confirm_order", confirm_order)
builder.add_edge(START, "validate_order")
builder.add_edge("validate_order", "internal_audit_log")
builder.add_edge("internal_audit_log", "confirm_order")
builder.add_edge("confirm_order", END)

graph = builder.compile()

FRIENDLY_LABELS = {
    "validate_order": "Order details checked",
    "confirm_order": "Order confirmed",
}
hidden_steps = []

for event in graph.stream(
    {"order_id": "ORD-701", "validated": False, "logged_internally": False, "confirmed": False},
    stream_mode="updates",
):
    for node_name in event:
        message = FRIENDLY_LABELS.get(node_name)
        if message:
            print(message)
        else:
            hidden_steps.append(node_name)

print("Developer log, not shown to the user:", hidden_steps)
```

Run this script and the user sees two lines: Order details checked and Order confirmed. The audit step still ran but it only appears in the developer log line at the end: ['internal_audit_log']. The labels are in past tense because updates events arrive after each node has finished.

---

## 12. Production Tips & Debugging

- Review the friendly-label mapping whenever a graph's node structure changes keeping progress messages accurate.
- Deliberately choose which steps deserve user visibility not defaulting to showing every single internal node.
- Match the tense to the timing. An updates event means the step is finished so say Payment received. A tasks start event means the step is starting so say Taking payment...
- Throttle custom events from tight loops. Sending one event per item for ten thousand items floods the client so report every few percent instead.
- In async nodes on Python versions older than 3.11 get_stream_writer cannot find the run context. Add a writer: StreamWriter parameter to the node instead and LangGraph passes the writer in.

> **Common mistake**
> 
> Showing an in progress label such as Reading your document... when an updates event arrives. That event means the step has already finished so the label is always one step behind. Use a past tense label for updates or switch to tasks start events. Showing raw node names such as extract_data_node to end users is the other common slip.

---

## 13. Summary

Progress updates translate raw streaming events into simple human friendly text. They are the presentation layer that sits on top of the streaming mechanisms covered in this module.

- A friendly label mapping on top of the stream is the core building block. Use past tense labels with updates and in progress labels with tasks start events.
- For progress inside one long node emit your own events with get_stream_writer and read them with stream_mode="custom".
- Deliberately choose which steps deserve user-facing visibility keeping the mapping maintained over time.
- The final topic in this module Live Responses covers building a complete chat-style live-typing interface.

