# Memory Checkpointing

*AI Engineer › LangGraph › Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/memory-checkpointing

Persistent Memory covered swapping to a durable checkpointer backend. This topic looks specifically at what a checkpoint actually contains in service of memory: not just the messages field but a complete snapshot of the entire state taken after every single node in a graph run.

This is a memory-focused preview of a mechanism that Module 11 Checkpointing covers in full depth. It is worth understanding here because short-term memory and conversation memory from this module both rely on it. Long-term memory is the one exception since it lives in a separate Store that is shared across threads and is not part of any checkpoint.

![A node finishing a checkpoint saving the full state not just messages](../images/memory-checkpointing/1786085839373-261971990.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team assumed only their messages field was being checkpointed and was surprised to find a separate progress-tracking field also survived a restart correctly. Understanding that a checkpoint captures the entire state object not just messages clarified why every field in their conversation state not just chat history was reliably remembered.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without understanding exactly what a checkpoint saves it is easy to either under-trust memory assuming only messages persist or over-trust it assuming something was saved when it actually was not part of state at all.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding that a checkpoint captures the entire state taken after every step clarifies exactly what memory a graph genuinely has available after a restart.

---

## 2. Core Concepts

### 2.1 A checkpoint is a full state snapshot

Every checkpoint captures the complete state object at that moment every field not just the messages list giving a full picture of the conversation's progress.

### 2.2 Saved after every step not just at the end

LangGraph runs a graph in steps called super-steps. In each super-step one node or several parallel nodes run and their updates are merged. A checkpoint is written at the end of every super-step and one extra checkpoint records the input before the first node runs. So a mid-run interruption still leaves the progress of every completed step recoverable.

### 2.3 Every state field is checkpointed

Any field defined in state a progress counter a structured fact a flag gets checkpointed alongside messages exactly the conversation state design from Module 6.

### 2.4 This underlies everything else in this module

Short-term memory and conversation memory assembly both depend on this checkpointing mechanism working correctly underneath. Long-term memory works differently because store.put writes to a separate Store that any thread can read.

### 2.5 How often checkpoints are written

In current LangGraph you can choose how strictly checkpoints are written using the durability argument of invoke or stream. The default async mode saves each checkpoint in the background while the next step starts. The sync mode waits for each save before moving on which is the safest choice. The exit mode saves only when the run finishes or pauses which is fastest but loses mid-run progress if the process crashes.

| What Gets Checkpointed | Timing |
|---|---|
| The input before the first step | Once at the start of each invoke |
| The entire state object every field | After every super-step |
| Which nodes should run next | Stored with the same checkpoint so a run knows where to continue |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow how checkpointing supports memory**
> 
> - A node finishes and returns its state update.
> - LangGraph merges every update from that step into the full state exactly like State Merge from Module 2.
> - A checkpoint saves this complete merged state together with the names of the nodes that should run next. It is tagged with the thread_id.
> - A future call with the same thread_id loads the latest checkpoint and continues from exactly this saved state.

![A checkpoint saved after every single node not just at the end](../images/memory-checkpointing/1786085841806-404139509.png)

---

## 4. Architecture & System Design

### 4.1 A checkpoint's full contents

One checkpoint contains both the messages field and every other field defined in state a complete not partial snapshot at that point in the run.

![One checkpoint containing both the messages field and every other state field](../images/memory-checkpointing/1786085843433-294786505.png)

---

## 5. Examples

### 5.1 A simple example

A graph with a non-message field step_count confirming it survives between two invoke calls exactly like messages does. The full code is in section 6.

### 5.2 A slightly bigger example

Reading the checkpoint history of one run with get_state_history to see one saved snapshot per step.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    order_id: str
    stage: str

def validate(state: State) -> dict:
    return {"stage": "validated"}

def pack(state: State) -> dict:
    return {"stage": "packed"}

builder = StateGraph(State)
builder.add_node("validate", validate)
builder.add_node("pack", pack)
builder.add_edge(START, "validate")
builder.add_edge("validate", "pack")
builder.add_edge("pack", END)

graph = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "order-501"}}
graph.invoke({"order_id": "ORD-501", "stage": "new"}, config=config)

history = list(graph.get_state_history(config))
print("Checkpoints saved in one run:", len(history))
for snap in reversed(history):
    print(snap.metadata["step"], snap.values, "next:", snap.next)
```

Running it prints the following. The run saved four checkpoints: the empty input checkpoint at step -1 then one after the input was applied then one after validate and one after pack. Each snapshot also records which node runs next and the last one has nothing left to run.

```text
Checkpoints saved in one run: 4
-1 {} next: ('__start__',)
0 {'order_id': 'ORD-501', 'stage': 'new'} next: ('validate',)
1 {'order_id': 'ORD-501', 'stage': 'validated'} next: ('pack',)
2 {'order_id': 'ORD-501', 'stage': 'packed'} next: ()
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A multi-step loan application graph tracked a current_step field alongside messages. After a server restart mid-application a returning applicant resumed exactly at their saved step since the checkpoint had captured that field alongside the conversation not just the chat text.

---

## 6. Code Implementation

A graph with a non-message field confirming the checkpoint captures the entire state not just messages.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    messages: Annotated[list, add_messages]
    step_count: int

def track_step(state: State) -> dict:
    return {"step_count": state["step_count"] + 1}

builder = StateGraph(State)
builder.add_node("track_step", track_step)
builder.add_edge(START, "track_step")
builder.add_edge("track_step", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "step-thread"}}
graph.invoke({"messages": [HumanMessage(content="start")], "step_count": 0}, config=config)
graph.invoke({"messages": [HumanMessage(content="continue")]}, config=config)

snapshot = graph.get_state(config)
print("Messages saved:", [m.content for m in snapshot.values["messages"]])
print("step_count saved:", snapshot.values["step_count"])
```

Output: Messages saved: ['start', 'continue'] and step_count saved: 2. Notice the second invoke passes only a new message. If it passed step_count 0 again that input would overwrite the saved value because step_count has no reducer and the count would never go past 1.

---

## 7. Libraries & Ecosystem

- graph.get_state returns a StateSnapshot for a thread with values next config metadata and created_at.
- graph.get_state_history lists every saved checkpoint for a thread newest first.
- InMemorySaver (also importable under its older name MemorySaver) SqliteSaver PostgresSaver and RedisSaver all store the same full-state snapshots.
- Module 11 Checkpointing covers the underlying mechanism including replay and state recovery in much greater depth.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Any field defined in state is automatically remembered not just the messages list.
- Checkpointing after every step means even a mid-run interruption preserves genuine progress.
- Underlies short-term memory and conversation memory consistently across every checkpointer backend.

### 8.2 Limitations

- A very large state object means a correspondingly larger checkpoint saved after every step. Each checkpoint stores the full state so history grows with every turn.
- Understanding exactly what is and is not checkpointed requires knowing state design not just assuming.
- Old checkpoints are not deleted automatically by most backends so a long-running thread keeps accumulating history.

### 8.3 Alternatives to consider

For the full mechanics of checkpoint history replay and time travel through past states Module 11 Checkpointing covers this entire subject comprehensively.

---

## 9. Best Practices

- Design state fields deliberately knowing every one of them will be checkpointed and persisted alongside messages.
- Use get_state during development to directly inspect exactly what a checkpoint currently holds.
- Keep state reasonably sized avoiding storing genuinely large redundant data that does not need per-node checkpointing.

---

## 10. Real Company Usage

Multi-step workflows applications onboarding flows complex forms rely on checkpointing capturing every tracked field not just conversation text to resume correctly after an interruption.

Teams inspect checkpoint contents directly during debugging using get_state to confirm exactly what state a stuck or resumed conversation actually has.

Understanding the full-state-snapshot nature of checkpointing is considered foundational knowledge for any team building genuinely stateful multi-step LangGraph applications.

---

## 11. Hands-on Project

Here is a working example showing a multi-field state fully preserved after a simulated restart. A second graph is compiled from the same builder and the same checkpointer to stand in for a restarted server.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    messages: Annotated[list, add_messages]
    application_step: str
    documents_submitted: int

def process_step(state: State) -> dict:
    next_step = {"start": "documents", "documents": "review", "review": "complete"}
    return {
        "application_step": next_step.get(state["application_step"], "complete"),
        "documents_submitted": state["documents_submitted"] + 1,
    }

builder = StateGraph(State)
builder.add_node("process_step", process_step)
builder.add_edge(START, "process_step")
builder.add_edge("process_step", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)
config = {"configurable": {"thread_id": "application-77"}}

graph.invoke(
    {"messages": [HumanMessage(content="starting application")], "application_step": "start", "documents_submitted": 0},
    config=config,
)

restarted_graph = builder.compile(checkpointer=checkpointer)
restarted_graph.invoke({"messages": [HumanMessage(content="submitting more docs")]}, config=config)

snapshot = restarted_graph.get_state(config)
print("Current step:", snapshot.values["application_step"])
print("Documents submitted so far:", snapshot.values["documents_submitted"])
print("Messages so far:", len(snapshot.values["messages"]))
```

Run this script and you get Current step: review then Documents submitted so far: 2 then Messages so far: 2. The second call sent only a new message yet both application_step and documents_submitted continued from the saved values. That confirms the checkpoint captured the full state not just the messages field. With InMemorySaver this only works inside one process. A durable checkpointer from Module 11 makes it work across a real restart.

---

## 12. Production Tips & Debugging

- Use get_state directly when debugging an unexpected memory gap confirming exactly what the current checkpoint actually contains.
- Remember every state field gets checkpointed so avoid storing anything genuinely too large or sensitive without deliberate consideration.
- Test multi-field state persistence explicitly not just the messages field before trusting a graph's full memory behavior.

> **Common mistake**
> 
> Assuming only the messages field is checkpointed and persisted missing that every field defined in state including custom progress trackers or structured facts is captured in exactly the same checkpoint.

---

## 13. Summary

A checkpoint captures the entire state object every field saved after every step of a run not just the messages list at the end.

- This full-state-snapshot behaviour underlies short-term memory and conversation memory in this module.
- Re-sending a plain field in the input overwrites its saved value so send only what is new.
- Use get_state directly to inspect exactly what a checkpoint currently holds.
- The next topic Context Compression covers managing a conversation that has grown too large for a single prompt.

