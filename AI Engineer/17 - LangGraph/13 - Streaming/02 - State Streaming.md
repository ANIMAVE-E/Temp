# State Streaming

*AI Engineer › LangGraph › Streaming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/state-streaming

Token Streaming covered watching one model's reply appear word by word. State streaming works at a different level. It yields the graph's full state after every step so an application can watch a multi step graph progress node by node instead of token by token.

This is genuinely useful for a graph with several distinct steps where showing "extracting data... now analyzing... now summarizing" gives a user meaningful progress visibility that token streaming alone focused on just one model call cannot provide.

![Each node finishing stream_mode values yielding the full state after every node](../images/state-streaming/1786087214734-690586827.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A document processing agent with five sequential steps extract validate analyze summarize format gave users no visibility into which step was currently running making a genuinely fast pipeline feel opaque and slow. State streaming let the interface show exactly which step was active at any moment dramatically improving perceived transparency.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A multi-step graph with no progress visibility feels like a black box to a user even when it is working correctly and reasonably fast since there is no way to see what stage it has actually reached.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> State streaming shows a multi-step graph's progress node by node giving genuine visibility into which stage is currently running not just the final result.

---

## 2. Core Concepts

### 2.1 stream_mode="values" yields full state

Passing stream_mode="values" to graph.stream yields the complete current state and not just the changed fields. The first item is the input state you passed in. After that you get one snapshot each time a step finishes.

### 2.2 Different from token streaming's granularity

Where token streaming operates inside one model call yielding pieces of one node's output state streaming operates between nodes yielding a snapshot after each one completes across the whole graph.

### 2.3 Useful for multi-step progress visibility

State streaming is the natural fit for showing which step a multi-node graph has currently reached exactly the "extracting... analyzing... summarizing" progress indicator pattern.

### 2.4 Combining with token streaming

A sophisticated interface often combines both: state streaming for overall step progress and token streaming from the previous topic for the live text within whichever step is an LLM node.

| Stream Mode | What It Yields |
|---|---|
| "messages" | (message_chunk, metadata) tuples for tokens inside a model call |
| "values" | The full state once at the start and again after every step |
| "updates" | Only what each node changed (next topic) |

### 2.5 A step is not always one node

LangGraph runs in steps (often called supersteps). In a straight line graph each step runs one node so you get one snapshot per node. When two nodes run in parallel in the same step you get a single snapshot after both finish. You will meet parallel steps in Module 14 Parallel Execution.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using state streaming**
> 
> - Call graph.stream with stream_mode="values".
> - Iterate over the returned generator in a for loop.
> - The first item is the input state. Each later item is the complete state after one more step has finished.
> - Use these snapshots to display or log progress and keep the last one as the final result.

![Token streaming operating inside one model's generation versus state streaming operating between nodes across the whole graph](../images/state-streaming/1786087216776-675098607.png)

---

## 4. Architecture & System Design

### 4.1 A multi-step pipeline's progress

State streaming naturally fits showing a multi-step pipeline's progress one update per completed node rather than one update per generated token.

---

## 5. Examples

### 5.1 A simple example

A two node order graph streamed with stream_mode="values". enumerate numbers each snapshot so you can see that the first one is the input.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    order_id: str
    paid: bool
    packed: bool

def take_payment(state: State) -> dict:
    return {"paid": True}

def pack(state: State) -> dict:
    return {"packed": True}

builder = StateGraph(State)
builder.add_node("take_payment", take_payment)
builder.add_node("pack", pack)
builder.add_edge(START, "take_payment")
builder.add_edge("take_payment", "pack")
builder.add_edge("pack", END)
graph = builder.compile()

start = {"order_id": "A-101", "paid": False, "packed": False}
for i, snapshot in enumerate(graph.stream(start, stream_mode="values")):
    print(i, snapshot)
```

Output: 0 {'order_id': 'A-101', 'paid': False, 'packed': False} then 1 with paid True then 2 with paid and packed both True. Snapshot 0 is the input. Snapshots 1 and 2 arrive after take_payment and pack.

### 5.2 A slightly bigger example

A progress counter for a resume screening graph. It reads a done list from each snapshot and keeps the last snapshot as the final result.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

STEPS = ["fetch_profile", "score", "summarise"]

class State(TypedDict):
    candidate: str
    done: Annotated[list[str], operator.add]
    score: int
    summary: str

def fetch_profile(state: State) -> dict:
    return {"done": ["fetch_profile"]}

def score(state: State) -> dict:
    return {"done": ["score"], "score": 82}

def summarise(state: State) -> dict:
    return {"done": ["summarise"], "summary": f"{state['candidate']} scored {state['score']}"}

builder = StateGraph(State)
for name, fn in [("fetch_profile", fetch_profile), ("score", score), ("summarise", summarise)]:
    builder.add_node(name, fn)
builder.add_edge(START, "fetch_profile")
builder.add_edge("fetch_profile", "score")
builder.add_edge("score", "summarise")
builder.add_edge("summarise", END)
graph = builder.compile()

final = None
for snapshot in graph.stream({"candidate": "Ananya", "done": [], "score": 0, "summary": ""}, stream_mode="values"):
    finished = snapshot["done"]
    label = finished[-1] if finished else "starting"
    print(f"[{len(finished)}/{len(STEPS)}] {label}")
    final = snapshot

print("Final summary:", final["summary"])
```

Output: [0/3] starting then [1/3] fetch_profile then [2/3] score then [3/3] summarise and finally Final summary: Ananya scored 82. The done list uses an operator.add reducer from Module 2 so each node appends its own name and the full list appears in every snapshot. The last snapshot is the final state so you do not need a separate invoke call.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A resume screening pipeline streamed state after every step letting a recruiter-facing dashboard show a live progress bar "parsing resume... extracting skills... scoring candidate... generating summary" giving genuine visibility into a process that would otherwise feel like a silent black box.

---

## 6. Code Implementation

A three-step graph streamed with stream_mode="values" showing state progress after every node.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    word_count: int
    summary: str

def count_words(state: State) -> dict:
    return {"word_count": len(state["text"].split())}

def extract_summary(state: State) -> dict:
    return {"summary": state["text"][:40] + "..."}

def finalize(state: State) -> dict:
    return {"summary": f"{state['summary']} ({state['word_count']} words)"}

builder = StateGraph(State)
builder.add_node("count_words", count_words)
builder.add_node("extract_summary", extract_summary)
builder.add_node("finalize", finalize)
builder.add_edge(START, "count_words")
builder.add_edge("count_words", "extract_summary")
builder.add_edge("extract_summary", "finalize")
builder.add_edge("finalize", END)

graph = builder.compile()

for state_snapshot in graph.stream(
    {"text": "LangGraph makes building reliable, stateful agent workflows genuinely straightforward", "word_count": 0, "summary": ""},
    stream_mode="values",
):
    print(state_snapshot)
```

Output: four dicts. The first is the input with word_count 0. The second has word_count 9. The third adds the cut summary LangGraph makes building reliable, state... and the fourth ends with (9 words). Each dict is the whole state and not only the changed field.

---

## 7. Libraries & Ecosystem

- graph.stream and graph.astream with stream_mode="values" are the core mechanism covered in this topic.
- Each yielded value is a plain dict of the current state so normal Python dict access works.
- stream_mode="messages" from the previous topic is often combined with this mode. Graph Streaming later in this module shows how to ask for both in one call.
- The useStream hook in the LangGraph JavaScript SDK reads this stream on the frontend.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives genuine node-by-node visibility into a multi-step graph's progress.
- Simple to use each yielded item is just the current complete state dict.
- Works for any graph regardless of whether it contains LLM nodes at all.

### 8.2 Limitations

- Yields the full state each time potentially more data than needed if only one specific field matters.
- Does not show progress within a single long-running node only between completed nodes.
- The first yielded item is just your input which surprises many people the first time.
- When several nodes run in parallel in one step you get one snapshot for that step and not one per node.

### 8.3 Alternatives to consider

For a lighter-weight stream showing only what specifically changed at each step rather than the entire state Event Streaming the next topic in this module offers a more granular alternative.

---

## 9. Best Practices

- Use state streaming specifically for multi-step graphs where progress visibility genuinely matters to the user.
- Combine with token streaming for a richer interface showing both step progress and live text generation.
- Extract only the specific fields your interface actually needs to display rather than dumping the entire state.

---

## 10. Real Company Usage

Document processing and multi step analysis and pipeline style agents use state streaming to show users which stage a long run has reached.

The LangGraph SDK for JavaScript uses this mode in its useStream React hook. The hook keeps the latest full state from the values stream so a frontend can always render the current messages and fields of a running graph.

The open source Agent Chat UI from LangChain is a good example to study. It shows the full message list from the values stream and adds live text from the messages stream on top.

---

## 11. Hands-on Project

Here is a working graph streaming state to power a simple readable progress display across a four-step pipeline.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    document: str
    parsed: bool
    validated: bool
    analyzed: bool
    current_step: str

def parse(state: State) -> dict:
    return {"parsed": True, "current_step": "parsing complete"}

def validate(state: State) -> dict:
    return {"validated": True, "current_step": "validation complete"}

def analyze(state: State) -> dict:
    return {"analyzed": True, "current_step": "analysis complete"}

builder = StateGraph(State)
builder.add_node("parse", parse)
builder.add_node("validate", validate)
builder.add_node("analyze", analyze)
builder.add_edge(START, "parse")
builder.add_edge("parse", "validate")
builder.add_edge("validate", "analyze")
builder.add_edge("analyze", END)

graph = builder.compile()

initial_state = {"document": "sample.pdf", "parsed": False, "validated": False, "analyzed": False, "current_step": "starting"}
for state_snapshot in graph.stream(initial_state, stream_mode="values"):
    print(f"Progress update: {state_snapshot['current_step']}")
```

Run this script and you get four lines: Progress update: starting then parsing complete then validation complete then analysis complete. The first line is the input state you passed in and each later line arrives as soon as its node finishes.

---

## 12. Production Tips & Debugging

- Track a dedicated current_step or status field in state specifically for clean progress display exactly like the example above.
- Combine state and token streaming thoughtfully using each for what it is genuinely best suited to show.
- Test streaming against a real multi step graph and count the snapshots. You should get one for the input plus one per step.
- If state holds a long message list then sending the full state to a browser after every step is wasteful. Send only the fields the screen needs or switch to stream_mode="updates".

> **Common mistake**
> 
> Using state streaming to show progress inside one long running node. State streaming only yields between steps so a slow node shows nothing until it finishes. Use token streaming for a slow model call or emit your own progress events from inside the node as shown in Progress Updates later in this module.

---

## 13. Summary

State streaming through stream_mode="values" yields the graph's complete state once at the start and then after every step. This gives clear visibility into a multi step graph's progress.

- The first snapshot is the input state so skip or label it when you build a progress display.
- It operates at the node level distinct from token streaming's within-one-generation granularity.
- It combines naturally with token streaming for a richer more complete progress interface.
- The next topic Event Streaming covers stream_mode="updates" which sends only what each node changed instead of the whole state.

