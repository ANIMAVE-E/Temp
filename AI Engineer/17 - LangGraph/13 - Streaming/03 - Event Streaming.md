# Event Streaming

*AI Engineer › LangGraph › Streaming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/event-streaming

State Streaming yielded the entire state after every step. That is useful but often more data than you need. Event streaming through stream_mode="updates" yields only the delta each node produced which gives a lighter and more precise view of what changed at each step.

This matters most for a graph with a large state object where sending the whole thing after every single node adds real overhead if only one small field actually changed at each step.

![A node finishing stream_mode updates yielding just what that node changed](../images/event-streaming/1786087268638-477394938.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team streaming full state after every node in a graph with a large growing conversation history field found each streamed update repeating that entire growing history wasteful bandwidth for a UI that only actually needed to know which specific field just changed. Switching to stream_mode="updates" cut the data sent dramatically.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Streaming the entire state after every node when a graph's state object is large sends far more data than an interface genuinely needs if it only cares about what specifically just changed.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Event streaming sends only the specific delta each node produced a lighter more precise alternative to streaming the full state after every step.

---

## 2. Core Concepts

### 2.1 stream_mode="updates" yields deltas

Passing stream_mode="updates" yields a dict keyed by node name that holds only the fields that node just returned and not the entire state. Unlike values mode there is no event for the input state.

### 2.2 Node name as the key

Each yielded item has the shape {node_name: {changed_fields}} so it is immediately clear which node produced this update.

### 2.3 Lighter weight than full state streaming

For a graph with a large state object updates mode sends meaningfully less data per step compared to values mode that repeats the entire state every time.

### 2.4 Choosing between values and updates

Use values mode when an interface genuinely needs the full current state at every step. Use updates mode when only knowing what changed and by which node is enough.

| Stream Mode | Data Per Yield |
|---|---|
| "values" | The complete current state every time |
| "updates" | Only the specific fields changed by that node |

### 2.5 Deltas are raw node outputs

The dict you receive is exactly what the node returned. If a field has a reducer (like operator.add for a list) you see only the new part and not the merged value. Keep this in mind if you rebuild state on the client.

### 2.6 Special events inside the stream

When a node calls interrupt the stream yields an event keyed __interrupt__ whose value is a tuple of Interrupt objects. That is how a frontend learns that the graph is waiting for a person. When parallel nodes run in the same step each of them yields its own event so you still see every node separately.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using event streaming**
> 
> - Call graph.stream with stream_mode="updates".
> - Iterate over the returned generator in a for loop.
> - Each iteration yields a dict keyed by the node name that just ran.
> - Read only the specific changed fields from that node's entry.

![values yielding the whole state every time versus updates yielding only the specific delta per node](../images/event-streaming/1786087270672-325148607.png)

---

## 4. Architecture & System Design

### 4.1 Node-keyed delta structure

Every event streamed in updates mode is structured with the node name as the key making the source of each specific change immediately clear.

---

## 5. Examples

### 5.1 A simple example

A grocery cart graph where items uses an operator.add reducer. It shows that an update is the node's raw return value and not the merged state.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    items: Annotated[list[str], operator.add]
    total: int

def add_rice(state: State) -> dict:
    return {"items": ["rice"], "total": 60}

def add_dal(state: State) -> dict:
    return {"items": ["dal"], "total": state["total"] + 110}

builder = StateGraph(State)
builder.add_node("add_rice", add_rice)
builder.add_node("add_dal", add_dal)
builder.add_edge(START, "add_rice")
builder.add_edge("add_rice", "add_dal")
builder.add_edge("add_dal", END)
graph = builder.compile()

for event in graph.stream({"items": ["atta"], "total": 0}, stream_mode="updates"):
    print(event)

print(graph.invoke({"items": ["atta"], "total": 0}))
```

Output: {'add_rice': {'items': ['rice'], 'total': 60}} then {'add_dal': {'items': ['dal'], 'total': 170}} and then the invoke result {'items': ['atta', 'rice', 'dal'], 'total': 170}. The updates show only the new items each node returned. The merged list with atta in it exists only in the real state.

### 5.2 A slightly bigger example

A payment approval graph that keeps its own copy of state from updates and also catches the human in the loop pause from the previous module.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    amount: int
    risk: str
    approved: bool

def score_risk(state: State) -> dict:
    return {"risk": "high" if state["amount"] > 50000 else "low"}

def approve(state: State) -> dict:
    answer = interrupt({"question": f"Approve a {state['risk']} risk payment of Rs {state['amount']}?"})
    return {"approved": answer == "yes"}

builder = StateGraph(State)
builder.add_node("score_risk", score_risk)
builder.add_node("approve", approve)
builder.add_edge(START, "score_risk")
builder.add_edge("score_risk", "approve")
builder.add_edge("approve", END)
graph = builder.compile(checkpointer=MemorySaver())
config = {"configurable": {"thread_id": "pay-7"}}

current = {"amount": 75000, "risk": "", "approved": False}

def run(graph_input):
    for event in graph.stream(graph_input, config=config, stream_mode="updates"):
        for node, changes in event.items():
            if node == "__interrupt__":
                print("paused:", changes[0].value["question"])
            else:
                current.update(changes or {})
                print(f"{node} changed {changes}")

run(current)
run(Command(resume="yes"))
print("rebuilt state:", current)
```

Output: score_risk changed {'risk': 'high'} then paused: Approve a high risk payment of Rs 75000? After resuming it prints approve changed {'approved': True} and rebuilt state: {'amount': 75000, 'risk': 'high', 'approved': True}. Notice that the interrupt from Module 12 arrives in the same stream under the __interrupt__ key. Plain dict.update is safe here only because no field uses a reducer.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A large-scale batch processing agent with a state object holding a growing list of processed items used stream_mode="updates" specifically to avoid sending that entire growing list with every single streamed step keeping monitoring overhead genuinely minimal.

---

## 6. Code Implementation

A three-node graph streamed with stream_mode="updates" showing exactly what each node changed.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    word_count: int
    char_count: int
    summary: str

def count_words(state: State) -> dict:
    return {"word_count": len(state["text"].split())}

def count_chars(state: State) -> dict:
    return {"char_count": len(state["text"])}

def build_summary(state: State) -> dict:
    return {"summary": f"{state['word_count']} words, {state['char_count']} characters"}

builder = StateGraph(State)
builder.add_node("count_words", count_words)
builder.add_node("count_chars", count_chars)
builder.add_node("build_summary", build_summary)
builder.add_edge(START, "count_words")
builder.add_edge("count_words", "count_chars")
builder.add_edge("count_chars", "build_summary")
builder.add_edge("build_summary", END)

graph = builder.compile()

for event in graph.stream(
    {"text": "LangGraph event streaming is lightweight and precise", "word_count": 0, "char_count": 0, "summary": ""},
    stream_mode="updates",
):
    print(event)
```

Output: {'count_words': {'word_count': 7}} then {'count_chars': {'char_count': 52}} then {'build_summary': {'summary': '7 words, 52 characters'}}. Compare this with the values output in the previous topic where the text field was repeated in every snapshot.

---

## 7. Libraries & Ecosystem

- graph.stream and graph.astream with stream_mode="updates" are the core mechanism covered in this topic.
- Standard Python dict access works because each yielded event is a dict keyed by node name.
- stream_mode="values" from the previous topic is the complementary full state alternative.
- astream_events is a separate and older LangChain Runnable API that also emits fine grained events (model start and end and tool calls). It is different from stream_mode="updates" and for LangGraph the stream modes in this module are the recommended route.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Sends meaningfully less data per step especially valuable for a graph with a large state object.
- Makes it immediately clear which node produced each specific change.
- Keeps monitoring or logging overhead genuinely minimal for a high-volume production graph.

### 8.2 Limitations

- Does not give the full current state directly requiring the consumer to track accumulated changes itself if needed.
- Slightly less immediately intuitive than values mode's simple complete state snapshot.
- For fields with reducers the event shows the node's raw return value and not the merged value in state.

### 8.3 Alternatives to consider

For streaming an entire multi-node graph's combined output in a genuinely comprehensive way including nested subgraphs Graph Streaming the next topic in this module covers that fuller picture.

---

## 9. Best Practices

- Use updates mode specifically when a graph's state object is large and only the specific delta matters.
- Use values mode when an interface genuinely needs the complete current state at every step for simplicity.
- Log the node name alongside each delta making a compact but still traceable event log.

---

## 10. Real Company Usage

Agents with large state (long message lists or many retrieved documents) commonly prefer stream_mode="updates" so each event carries only the new message or the new field instead of the whole state again.

The LangGraph JavaScript and Python SDKs expose the same updates mode when you stream a run from a deployed LangGraph server so a frontend can react to each node as it finishes.

LangSmith and other tracing tools record runs as a tree of per node steps with inputs and outputs. The updates stream gives you the same per node view live which is why it is a handy feed for your own lightweight logs and dashboards.

---

## 11. Hands-on Project

Here is a working graph using event streaming to build a compact node-attributed log of a document processing pipeline.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    document_id: str
    extracted_text: str
    is_valid: bool
    category: str

def extract(state: State) -> dict:
    return {"extracted_text": "Sample extracted content from the document"}

def validate(state: State) -> dict:
    return {"is_valid": len(state["extracted_text"]) > 10}

def classify(state: State) -> dict:
    return {"category": "invoice"}

builder = StateGraph(State)
builder.add_node("extract", extract)
builder.add_node("validate", validate)
builder.add_node("classify", classify)
builder.add_edge(START, "extract")
builder.add_edge("extract", "validate")
builder.add_edge("validate", "classify")
builder.add_edge("classify", END)

graph = builder.compile()

event_log = []
for event in graph.stream(
    {"document_id": "DOC-501", "extracted_text": "", "is_valid": False, "category": ""},
    stream_mode="updates",
):
    for node_name, changes in event.items():
        event_log.append(f"{node_name}: {changes}")

for entry in event_log:
    print(entry)
```

Run this script and the log has three lines: extract: {'extracted_text': 'Sample extracted content from the document'} then validate: {'is_valid': True} then classify: {'category': 'invoice'}. Each entry shows which node ran and only what it changed. The document_id field never appears because no node touched it.

---

## 12. Production Tips & Debugging

- Choose updates mode deliberately when data volume genuinely matters not automatically for every graph.
- If you need the full state on the client accumulate the updates yourself and apply the same reducers the graph uses. Otherwise just use values mode.
- Log events with their node name attribution making debugging a specific step's behavior straightforward.
- Handle the special __interrupt__ key in your loop. It is not a node and its value is a tuple of Interrupt objects.
- A node that returns nothing still produces an event with a None value so guard with changes or {} before reading it.

> **Common mistake**
> 
> Rebuilding the full state from updates with a plain dict.update when some fields use reducers. For a list field with operator.add the update holds only the new items so a plain update throws away everything that came before. Apply the same reducer yourself or use values mode for that view.

---

## 13. Summary

Event streaming through stream_mode="updates" yields only the specific delta each node produced a lighter more precise alternative to full state streaming.

- Each event is keyed by node name making the source of every change immediately clear.
- The delta is what the node returned before any reducer ran and an interrupt shows up as an __interrupt__ event.
- Choose it specifically when state size or bandwidth genuinely matters.
- The next topic Graph Streaming covers asking for several stream modes in one call and streaming from nested subgraphs.

