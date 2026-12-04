# State Inspection

*AI Engineer › LangGraph › Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/state-inspection

Debugging pulled together every tool from this module including a short use of get_state_history. This final topic looks at state inspection itself: get_state and get_state_history from Module 11 treated as observability tools in their own right and not just a side effect of checkpointing.

It closes the module with something available since Module 11: the ability to read a graph's exact state for any thread. That works whether the graph is paused waiting for human input as in Module 12 or has already completed.

![get_state showing the exact current state of a paused or completed run inspected directly no guessing](../images/state-inspection/1786091526777-902237336.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support team had a customer whose conversation had paused at a Module 12 style human review checkpoint. Without state inspection they could not tell what the agent was waiting for and would have had to guess or ask the customer. Calling get_state showed the pending interrupt payload (Approve refund of 9000 rupees?) and the full current state. The inquiry was resolved in seconds.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without reading a paused or completed graph's exact state a team investigating a customer issue or a stuck process is left guessing at what happened.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> get_state and get_state_history give direct visibility into a graph's current or past state for any thread. They replace guesswork with recorded fact.

---

## 2. Core Concepts

### 2.1 get_state for the current snapshot

graph.get_state(config) returns a StateSnapshot for the thread in config. Its fields are values (the state) next (the nodes that would run next and empty when the run has finished) config (including the checkpoint_id) metadata (step and source) created_at parent_config tasks and interrupts. For a thread that does not exist values is an empty dict.

### 2.2 Inspecting a paused graph's pending decision

For a graph paused by Module 12's interrupt() snapshot.next names the paused node and snapshot.interrupts holds the payload passed to interrupt(). That payload is exactly the question the human decision point is waiting on.

### 2.3 get_state_history for the full journey

get_state_history returns every checkpoint for a thread with the newest first. Each one records the state after a step so reading them oldest to newest shows how the graph reached its current point. Passing a checkpoint_id in config to get_state returns the state at that exact past moment.

### 2.4 State inspection as a support and debugging tool

State inspection is useful beyond engineering. A small internal tool built on get_state lets support staff see what a customer's agent conversation looks like right now without asking an engineer.

### 2.5 Inspection needs a checkpointer

get_state only works on a graph compiled with a checkpointer and a config that includes thread_id. Without a checkpointer it raises an error. MemorySaver loses everything when the process restarts so production inspection needs a durable checkpointer such as the SQLite PostgreSQL or Redis ones covered in Module 11 and in the next module Persistence.

| Method or field | Answers |
|---|---|
| get_state(config) | What is the exact state of this thread right now |
| snapshot.next | Which node runs next. Empty means the run finished |
| snapshot.interrupts | What a paused graph is waiting for |
| get_state_history(config) | How state changed across the whole thread |
| get_state with checkpoint_id | What the state was at one past checkpoint |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using state inspection for support and debugging**
> 
> - Find the thread_id for the conversation or run in question.
> - Call get_state to see its current state next node and any pending interrupt.
> - Call get_state_history if you need the full journey and not just the current snapshot.
> - Use the recorded state to answer the support question or debug the issue.

![A paused graph showing exactly what it is waiting on versus a completed graph showing its final result](../images/state-inspection/1786091529022-190013283.png)

---

## 4. Architecture & System Design

### 4.1 State inspection as a first-class debugging tool

This topic treats get_state and get_state_history from Module 11 as first-class observability tools. They are not just an incidental side effect of checkpointing.

Expose them carefully. A support tool should show a filtered view such as ticket id amount status and pending question and not the raw state which may contain full message history and personal data. Put the lookup behind the same authentication and role checks as any other internal admin page.

---

## 5. Examples

### 5.1 A simple example

A tour of the StateSnapshot fields on a completed run plus what an unknown thread returns.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    ticket_id: str
    status: str

def intake(state: State) -> dict:
    return {"status": "received"}

def resolve(state: State) -> dict:
    return {"status": "resolved"}

builder = StateGraph(State)
builder.add_node("intake", intake)
builder.add_node("resolve", resolve)
builder.add_edge(START, "intake")
builder.add_edge("intake", "resolve")
builder.add_edge("resolve", END)
graph = builder.compile(checkpointer=MemorySaver())

config = {"configurable": {"thread_id": "ticket-301"}}
graph.invoke({"ticket_id": "TCK-301", "status": "new"}, config)

snapshot = graph.get_state(config)
print("values:  ", snapshot.values)
print("next:    ", snapshot.next)
print("step:    ", snapshot.metadata["step"])
print("source:  ", snapshot.metadata["source"])
print("has time:", snapshot.created_at is not None)
print("unknown thread values:", graph.get_state({"configurable": {"thread_id": "no-such-thread"}}).values)
```

```text
values:   {'ticket_id': 'TCK-301', 'status': 'resolved'}
next:     ()
step:     2
source:   loop
has time: True
unknown thread values: {}
```

next is an empty tuple because the run finished. step 2 means two node steps ran after the input step. An unknown thread does not raise an error and simply returns empty values so a lookup tool must check for that.

### 5.2 A slightly bigger example

Reading the state at a past checkpoint by passing its checkpoint_id.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    ticket_id: str
    status: str

def intake(state: State) -> dict:
    return {"status": "received"}

def resolve(state: State) -> dict:
    return {"status": "resolved"}

builder = StateGraph(State)
builder.add_node("intake", intake)
builder.add_node("resolve", resolve)
builder.add_edge(START, "intake")
builder.add_edge("intake", "resolve")
builder.add_edge("resolve", END)
graph = builder.compile(checkpointer=MemorySaver())

config = {"configurable": {"thread_id": "ticket-302"}}
graph.invoke({"ticket_id": "TCK-302", "status": "new"}, config)

history = list(graph.get_state_history(config))
after_intake = next(s for s in history if s.next == ("resolve",))
checkpoint_id = after_intake.config["configurable"]["checkpoint_id"]

past_config = {"configurable": {"thread_id": "ticket-302", "checkpoint_id": checkpoint_id}}
past = graph.get_state(past_config)
print("Checkpoints in thread:", len(history))
print("State after intake:", past.values, "next:", past.next)
print("State now:", graph.get_state(config).values)
```

```text
Checkpoints in thread: 4
State after intake: {'ticket_id': 'TCK-302', 'status': 'received'} next: ('resolve',)
State now: {'ticket_id': 'TCK-302', 'status': 'resolved'}
```

The thread has four checkpoints: the empty start the input the state after intake and the state after resolve. Fetching one by checkpoint_id shows what the graph looked like at that moment while the thread's current state is unchanged.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support team can build an internal dashboard that calls get_state for any customer-reported thread_id. Support agents then see what a stuck or paused conversation looks like in real time without involving an engineer for a routine inquiry.

---

## 6. Code Implementation

Inspecting a paused graph to see exactly what it is waiting on and then resuming it and inspecting again.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    request: str
    decision: str

def review_request(state: State) -> dict:
    decision = interrupt({"question": f"Approve this request: {state['request']}?"})
    return {"decision": decision}

builder = StateGraph(State)
builder.add_node("review_request", review_request)
builder.add_edge(START, "review_request")
builder.add_edge("review_request", END)

checkpointer = MemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "support-inquiry-1"}}
graph.invoke({"request": "Refund of 3000 rupees", "decision": ""}, config=config)

snapshot = graph.get_state(config)
print("Current state:", snapshot.values)
print("Next node waiting to run:", snapshot.next)
print("Waiting on:", snapshot.interrupts[0].value)

graph.invoke(Command(resume="approved"), config=config)
after = graph.get_state(config)
print("After resume:", after.values, "next:", after.next)
```

```text
Current state: {'request': 'Refund of 3000 rupees', 'decision': ''}
Next node waiting to run: ('review_request',)
Waiting on: {'question': 'Approve this request: Refund of 3000 rupees?'}
After resume: {'request': 'Refund of 3000 rupees', 'decision': 'approved'} next: ()
```

While paused next is ('review_request',) and interrupts holds the question. After Command(resume="approved") from Module 12 the node finishes and next becomes empty.

---

## 7. Libraries & Ecosystem

- graph.get_state and graph.get_state_history from Module 11.
- StateSnapshot fields values next interrupts metadata and config.
- Command(resume=...) from Module 12 for continuing a paused thread after inspecting it.
- Durable checkpointers such as the SQLite PostgreSQL and Redis savers so state can be inspected after a restart.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Replaces guesswork with recorded fact about a graph's current or past state.
- Supports customer support use cases as well as engineering debugging.
- Needs no new mechanism since it reuses Module 11's checkpointing.

### 8.2 Limitations

- Requires the correct thread_id from Module 11 to inspect the right conversation.
- Raw state can contain personal data and long message lists so non-technical staff need a filtered readable view.
- Only works with a checkpointer and only for as long as the checkpoints are kept.

### 8.3 Alternatives to consider

To understand a graph's behaviour across many threads rather than one the earlier Metrics and Debugging topics in this module cover that broader view.

---

## 9. Best Practices

- Build a lightweight internal tool around get_state so support staff can inspect a conversation without engineering help.
- Check snapshot.interrupts and snapshot.next to tell paused running and completed threads apart.
- Use get_state_history when the full step-by-step journey is needed.
- Show support staff a filtered readable view and not raw state.

---

## 10. Real Company Usage

The LangGraph documentation presents get_state get_state_history and update_state as the core persistence API for human-in-the-loop flows and time travel.

The LangGraph Platform server exposes the same information over HTTP through thread state and history endpoints so web dashboards can show a thread's state without importing the graph.

LangGraph Studio shows the same snapshots visually for each step of a thread which is the interactive version of what this topic does in code.

---

## 11. Hands-on Project

Here is a working support lookup tool. It runs two refund tickets: a small one that completes automatically and a large one that pauses for a manager. The tool then reports each thread's status in plain language and handles an unknown ticket.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    ticket_id: str
    amount: int
    status: str

def intake(state: State) -> dict:
    return {"status": "received"}

def manager_review(state: State) -> dict:
    if state["amount"] > 5000:
        answer = interrupt({"question": f"Approve refund of {state['amount']} rupees?"})
        return {"status": f"manager said {answer}"}
    return {"status": "auto approved"}

def finalize(state: State) -> dict:
    return {"status": state["status"] + " and closed"}

builder = StateGraph(State)
builder.add_node("intake", intake)
builder.add_node("manager_review", manager_review)
builder.add_node("finalize", finalize)
builder.add_edge(START, "intake")
builder.add_edge("intake", "manager_review")
builder.add_edge("manager_review", "finalize")
builder.add_edge("finalize", END)
graph = builder.compile(checkpointer=MemorySaver())

graph.invoke({"ticket_id": "TCK-701", "amount": 1200, "status": "new"}, {"configurable": {"thread_id": "ticket-701"}})
graph.invoke({"ticket_id": "TCK-702", "amount": 9000, "status": "new"}, {"configurable": {"thread_id": "ticket-702"}})

def support_lookup(thread_id: str) -> None:
    config = {"configurable": {"thread_id": thread_id}}
    current = graph.get_state(config)
    if not current.values:
        print(f"{thread_id}: no conversation found")
        return
    if current.interrupts:
        state_label = "WAITING: " + current.interrupts[0].value["question"]
    elif current.next:
        state_label = f"RUNNING: next step {current.next[0]}"
    else:
        state_label = "COMPLETED"
    print(f"{thread_id}: {state_label}")
    print(f"  ticket={current.values['ticket_id']} amount={current.values['amount']} status={current.values['status']}")
    steps = [s.metadata["step"] for s in graph.get_state_history(config)]
    print(f"  checkpoints={len(steps)} last_step={max(steps)}")

for thread_id in ["ticket-701", "ticket-702", "ticket-999"]:
    support_lookup(thread_id)
```

Running it prints:

```text
ticket-701: COMPLETED
  ticket=TCK-701 amount=1200 status=auto approved and closed
  checkpoints=5 last_step=3
ticket-702: WAITING: Approve refund of 9000 rupees?
  ticket=TCK-702 amount=9000 status=received
  checkpoints=3 last_step=1
ticket-999: no conversation found
```

ticket-701 passed all three nodes so it is completed with five checkpoints. ticket-702 stopped inside manager_review so the tool shows the pending question from interrupts. ticket-999 was never created so values is empty. A support agent gets all three answers without reading raw state.

---

## 12. Production Tips & Debugging

- Build lightweight tooling around get_state and get_state_history for both engineering and support.
- Present a filtered readable view for non-technical staff and protect it with proper access control.
- Use a durable checkpointer in production so state survives restarts.
- Combine state inspection with the other tools from this module for the fullest debugging picture.

> **Common mistake**
> 
> Treating get_state and get_state_history purely as engineering tools and missing their value for customer support. Staff could answer a routine what is happening with my request question directly instead of escalating to engineering every time. A second mistake is treating empty values as an error when it simply means the thread_id does not exist.

---

## 13. Summary

State inspection through get_state and get_state_history gives direct recorded visibility into a graph's current or past state. It is useful for both engineering debugging and customer support.

- snapshot.next and snapshot.interrupts tell you whether a thread is running paused or done.
- Build filtered lookup tools on these methods for both technical and support use.
- This completes the Observability module. The next module Persistence covers durable storage for LangGraph applications beyond in-memory checkpointing.

