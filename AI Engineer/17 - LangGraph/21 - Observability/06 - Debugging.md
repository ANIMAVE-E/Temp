# Debugging

*AI Engineer › LangGraph › Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/debugging

LangSmith Graph Visualization Logging Tracing and Metrics each covered one observability tool. Debugging is about using them together to diagnose a confusing problem. It is the practical skill the earlier topics in this module have been building toward.

It also brings back Module 11's get_state_history. Seeing exactly how a graph's state changed step by step is often the missing piece that a trace alone does not explain. LangGraph adds two more debugging aids covered here: streaming each node's update as it happens and replaying from an earlier checkpoint.

![A confusing bug every earlier tool combined the actual root cause found](../images/debugging/1786091463599-964061407.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team investigating a customer's confusing report combined three tools. A LangSmith trace showed which nodes ran. get_state_history from Module 11 showed that one field took a wrong value at one particular step. Structured logs showed that a downstream pricing service was slow at the same minute and had returned a stale value. Together they found the root cause that none of the three would have revealed alone.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A confusing production issue rarely reveals its root cause through one observability tool. Several tools are needed to build a complete and accurate picture.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Using the tools of this module in a deliberate order (metrics then traces then state history then logs) diagnoses a confusing production issue far faster than any single tool or random guessing.

---

## 2. Core Concepts

### 2.1 Start with metrics narrow with tracing

As the previous topic explained metrics show that a problem exists and roughly when it started. Tracing then narrows it down to specific requests and the node where it happened.

### 2.2 Use get_state_history for step-by-step detail

Module 11's get_state_history returns one StateSnapshot per checkpoint with newest first. Each snapshot has values next and metadata such as step and source. Reading them oldest to newest shows which node changed which field. A trace shows timing and outcomes but this shows the exact state each node saw.

### 2.3 Correlate with structured logs

Structured logs from earlier in this module filtered by thread_id show whether an issue coincided with something elsewhere in the system such as a slow database or a failed deploy.

### 2.4 Stream updates and replay checkpoints

graph.stream(..., stream_mode="updates") prints what each node returned as it runs which is the quickest way to see a wrong value appear. With a checkpointer you can also go back: take an earlier snapshot's config change state with update_state and invoke(None, config) to resume from there. This is often called time travel and lets you test a fix without rerunning the whole graph.

### 2.5 A systematic debugging workflow

An effective debugging process moves through these tools in order instead of guessing. Write down what you expected at each step then find the first step where reality differs. That first wrong step is almost always where the bug lives.

| Tool | Reveals |
|---|---|
| Metrics | That a problem exists and roughly when |
| Tracing | Which request and node were involved |
| stream_mode="updates" | What each node returned as it ran |
| get_state_history | How state changed step by step |
| update_state and replay | Whether a corrected value fixes the outcome |
| Structured logs | Links to events elsewhere in the system |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow systematic debugging**
> 
> - Use metrics to confirm a problem exists and roughly when it started.
> - Use tracing to find affected requests and the node involved.
> - Use get_state_history to find the first step where state went wrong.
> - Check structured logs for related events elsewhere in the system.
> - Fix the code or replay from the checkpoint with corrected state to confirm the fix.

![A debugging toolkit get_state_history from Module 11 a LangSmith trace and structured logs all combined](../images/debugging/1786091465882-964804021.png)

---

## 4. Architecture & System Design

### 4.1 The complete observability toolkit

Debugging is the synthesis of every observability tool in this module used in a deliberate order rather than any single tool in isolation.

LangGraph Studio puts several of these tools in one screen. It draws the graph shows each step's state lets you edit state and rerun from any checkpoint and pauses at breakpoints. In code the same breakpoints come from compile(interrupt_before=["node_name"]) which pauses before a node so you can inspect state with get_state.

---

## 5. Examples

### 5.1 A simple example

Streaming updates to see each node's output as it runs. No checkpointer is needed.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    order_total: float
    discount_applied: bool

def apply_discount(state: State) -> dict:
    if state["order_total"] > 100:
        return {"order_total": state["order_total"] * 0.9, "discount_applied": True}
    return {"discount_applied": False}

def add_tax(state: State) -> dict:
    return {"order_total": state["order_total"] * 1.18}

builder = StateGraph(State)
builder.add_node("apply_discount", apply_discount)
builder.add_node("add_tax", add_tax)
builder.add_edge(START, "apply_discount")
builder.add_edge("apply_discount", "add_tax")
builder.add_edge("add_tax", END)
graph = builder.compile()

for update in graph.stream({"order_total": 1500.0, "discount_applied": False}, stream_mode="updates"):
    print(update)
```

```text
{'apply_discount': {'order_total': 1350.0, 'discount_applied': True}}
{'add_tax': {'order_total': 1593.0}}
```

Each line names the node and the exact fields it returned. If a total looked wrong you would see immediately whether the discount node or the tax node produced it.

### 5.2 A slightly bigger example

Replaying from a checkpoint. An order of 80 rupees should have received a 10 percent coupon discount but apply_discount only discounts orders above 100. Instead of rerunning everything we take the checkpoint just before add_tax correct the state and resume.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    order_total: float
    discount_applied: bool

def apply_discount(state: State) -> dict:
    if state["order_total"] > 100:
        return {"order_total": state["order_total"] * 0.9, "discount_applied": True}
    return {"discount_applied": False}

def add_tax(state: State) -> dict:
    return {"order_total": round(state["order_total"] * 1.18, 2)}

builder = StateGraph(State)
builder.add_node("apply_discount", apply_discount)
builder.add_node("add_tax", add_tax)
builder.add_edge(START, "apply_discount")
builder.add_edge("apply_discount", "add_tax")
builder.add_edge("add_tax", END)
graph = builder.compile(checkpointer=MemorySaver())
config = {"configurable": {"thread_id": "replay-demo"}}

print("Original:", graph.invoke({"order_total": 80.0, "discount_applied": False}, config)["order_total"])

before_tax = next(s for s in graph.get_state_history(config) if s.next == ("add_tax",))
print("Checkpoint before add_tax:", before_tax.values)

fixed_config = graph.update_state(before_tax.config, {"order_total": 72.0, "discount_applied": True})
print("Replayed with corrected discount:", graph.invoke(None, fixed_config)["order_total"])
```

```text
Original: 94.4
Checkpoint before add_tax: {'order_total': 80.0, 'discount_applied': False}
Replayed with corrected discount: 84.96
```

update_state writes the corrected values as a new checkpoint that forks from the old one. invoke(None, fixed_config) then runs only the remaining add_tax step: 72 x 1.18 = 84.96. The original history is kept so you can compare both runs.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An engineering team chasing an intermittent agent failure can combine LangSmith traces to find affected requests get_state_history to see the exact state progression and thread_id-filtered logs. A common finding in such cases is two requests writing to the same thread_id at once which no single tool would have revealed.

---

## 6. Code Implementation

Using get_state_history from Module 11 to see which node changed order_total at each step. The next field shows which node was about to run from that checkpoint.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    order_total: float
    discount_applied: bool

def apply_discount(state: State) -> dict:
    if state["order_total"] > 100:
        return {"order_total": state["order_total"] * 0.9, "discount_applied": True}
    return {"discount_applied": False}

def add_tax(state: State) -> dict:
    return {"order_total": state["order_total"] * 1.18}

builder = StateGraph(State)
builder.add_node("apply_discount", apply_discount)
builder.add_node("add_tax", add_tax)
builder.add_edge(START, "apply_discount")
builder.add_edge("apply_discount", "add_tax")
builder.add_edge("add_tax", END)

checkpointer = MemorySaver()
graph = builder.compile(checkpointer=checkpointer)
config = {"configurable": {"thread_id": "debug-session-1"}}

result = graph.invoke({"order_total": 150.0, "discount_applied": False}, config=config)
print("Final total:", round(result["order_total"], 2))

print("\nWalking history oldest to newest:")
for snapshot in reversed(list(graph.get_state_history(config))):
    step = snapshot.metadata["step"]
    total = snapshot.values.get("order_total")
    shown = round(total, 2) if total is not None else None
    print(f"  step={step:2} next={snapshot.next} order_total={shown}")
```

```text
Final total: 159.3

Walking history oldest to newest:
  step=-1 next=('__start__',) order_total=None
  step= 0 next=('apply_discount',) order_total=150.0
  step= 1 next=('add_tax',) order_total=135.0
  step= 2 next=() order_total=159.3
```

Step -1 is the empty checkpoint before the input was applied so order_total does not exist yet. Between step 0 and step 1 apply_discount turned 150 into 135. Between step 1 and step 2 add_tax applied 18 percent GST. If the final total were wrong this table shows exactly which node to blame.

---

## 7. Libraries & Ecosystem

- graph.get_state_history and graph.get_state from Module 11 for step-by-step state.
- graph.stream with stream_mode="updates" or "debug" for live node output.
- graph.update_state and invoke(None, config) for replaying from a checkpoint.
- compile(interrupt_before=[...]) for code breakpoints and LangGraph Studio for visual debugging.
- LangSmith traces structured logs and metrics from earlier in this module.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Combining tools reveals root causes no single tool would surface.
- A systematic workflow is far faster than guessing at a fix.
- Replay lets you test a fix on the exact failing state without rerunning expensive model calls before it.

### 8.2 Limitations

- A subtle bug such as a race condition can still take time to diagnose even with every tool.
- State history needs a checkpointer and grows with every step so production setups keep it in a durable store and clean it up.
- Combining tools under pressure requires familiarity with each one beforehand.

### 8.3 Alternatives to consider

For examining what state looks like at any given moment in more depth State Inspection the final topic in this module covers that technique including paused graphs.

---

## 9. Best Practices

- Follow a workflow from metrics to tracing to state history to logs rather than guessing.
- Find the first step where state differs from what you expected.
- Reproduce the bug with replay from a checkpoint before and after the fix.
- Write down confusing bugs and their root causes so the team debugs faster next time.

---

## 10. Real Company Usage

The LangGraph documentation describes time travel as a core debugging feature: browse the checkpoint history replay from any checkpoint and fork from it with update_state.

LangGraph Studio is the LangChain team's visual IDE for agents. It shows each step's state lets you edit it and rerun from that point and connects to LangSmith traces.

Blameless postmortems from Google's SRE practice are a widely used way to record how an incident was diagnosed so the next one is faster. The same habit works for agent bugs.

---

## 11. Hands-on Project

Here is a confusing bug to debug. Each order should reserve 5 units from 100 in stock. The first order shows 95 available as expected but the second order on the same thread shows 90. Structured logs and get_state_history together find out why.

```python
import logging
from typing import TypedDict
from langchain_core.runnables import RunnableConfig
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

logging.basicConfig(level=logging.INFO, format="%(message)s")
logger = logging.getLogger("debug_demo")

class State(TypedDict):
    inventory: int
    reserved: int
    available: int

def reserve_stock(state: State, config: RunnableConfig) -> dict:
    thread_id = config["configurable"]["thread_id"]
    reserved = state["reserved"] + 5
    logger.info(f"thread_id={thread_id} node=reserve_stock reserved_before={state['reserved']} reserved_after={reserved}")
    return {"reserved": reserved}

def compute_available(state: State, config: RunnableConfig) -> dict:
    thread_id = config["configurable"]["thread_id"]
    available = state["inventory"] - state["reserved"]
    logger.info(f"thread_id={thread_id} node=compute_available available={available}")
    return {"available": available}

builder = StateGraph(State)
builder.add_node("reserve_stock", reserve_stock)
builder.add_node("compute_available", compute_available)
builder.add_edge(START, "reserve_stock")
builder.add_edge("reserve_stock", "compute_available")
builder.add_edge("compute_available", END)

graph = builder.compile(checkpointer=MemorySaver())
config = {"configurable": {"thread_id": "warehouse-7"}}

first = graph.invoke({"inventory": 100, "reserved": 0, "available": 0}, config=config)
print("First order:", first)
second = graph.invoke({"inventory": 100}, config=config)
print("Second order:", second)

print("\nWalking state history oldest to newest:")
for snapshot in reversed(list(graph.get_state_history(config))):
    print(f"  step={snapshot.metadata['step']:2} source={snapshot.metadata['source']:6} next={snapshot.next} values={snapshot.values}")
```

Running it prints this (log lines and print lines appear in this order in a terminal):

```text
thread_id=warehouse-7 node=reserve_stock reserved_before=0 reserved_after=5
thread_id=warehouse-7 node=compute_available available=95
First order: {'inventory': 100, 'reserved': 5, 'available': 95}
thread_id=warehouse-7 node=reserve_stock reserved_before=5 reserved_after=10
thread_id=warehouse-7 node=compute_available available=90
Second order: {'inventory': 100, 'reserved': 10, 'available': 90}

Walking state history oldest to newest:
  step=-1 source=input  next=('__start__',) values={}
  step= 0 source=loop   next=('reserve_stock',) values={'inventory': 100, 'reserved': 0, 'available': 0}
  step= 1 source=loop   next=('compute_available',) values={'inventory': 100, 'reserved': 5, 'available': 0}
  step= 2 source=loop   next=() values={'inventory': 100, 'reserved': 5, 'available': 95}
  step= 3 source=input  next=('__start__',) values={'inventory': 100, 'reserved': 5, 'available': 95}
  step= 4 source=loop   next=('reserve_stock',) values={'inventory': 100, 'reserved': 5, 'available': 95}
  step= 5 source=loop   next=('compute_available',) values={'inventory': 100, 'reserved': 10, 'available': 95}
  step= 6 source=loop   next=() values={'inventory': 100, 'reserved': 10, 'available': 90}
```

The log line reserved_before=5 on the second order is the first clue. The history confirms it: at step 4 the second run started with reserved already at 5 because the second invoke only passed inventory and the checkpointer kept the old reserved value on the same thread. The fix is either to pass every field in the input or to give each order its own thread_id. This is exactly the first wrong step method: step 4 is where reality first differs from the expected reserved=0.

---

## 12. Production Tips & Debugging

- Know each observability tool from this module well before a real crisis forces you to use them together.
- Work from broad to narrow instead of jumping between tools.
- Log before and after values for fields that a node changes.
- Remember that a reused thread_id carries old state into the next invoke.

> **Common mistake**
> 
> Reaching for only one tool such as just the logs when investigating a confusing production issue. Combined with get_state_history and traces the cause is usually much easier to see. Another common mistake is typing a node's config parameter as a plain dict: LangGraph then does not pass config and the node fails with a missing argument error.

---

## 13. Summary

Debugging combines every observability tool from this module (metrics tracing streamed updates get_state_history replay and structured logs) in a deliberate order instead of relying on one tool.

- Find the first step where state differs from what you expected.
- Use replay from a checkpoint to confirm a fix on the exact failing state.
- The final topic in this module State Inspection looks more closely at examining state at any point including paused graphs.

