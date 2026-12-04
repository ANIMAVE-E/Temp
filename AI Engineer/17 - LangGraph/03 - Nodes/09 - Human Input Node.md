# Human Input Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/human-input-node

Every node covered so far runs fully automatically with no person involved. A human input node is different. It pauses the graph at a specific point and waits for a real person to give input or approval. Then the graph resumes with whatever they decided.

This matters for high stakes actions such as sending a payment or deleting data. Full automation is risky there. A person reviewing that one step before it happens keeps a safety net in place. This topic covers the pattern at the node level. Module 12 Human in the Loop covers it in far more depth.

![A graph reaching a checkpoint pausing for a person resuming with their input](../images/human-input-node/1786064513218-524771965.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an agent that could issue refunds decided that any refund above Rs 10000 needed a human review first. They added a node that paused the graph at exactly that point. A support lead approved or rejected the refund before it was processed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Fully automating a high stakes action removes the safety net. One wrong automated decision could cause real financial or reputational harm.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A human input node adds a deliberate pause before high stakes steps. A person reviews or approves before the graph continues.

---

## 2. Core Concepts

### 2.1 Pausing execution at a specific point

Inside a node call interrupt(value) from langgraph.types. The graph stops at that line and the caller receives value under the __interrupt__ key of the result. The value can be any JSON serialisable data such as the question to show the reviewer.

### 2.2 Waiting for external input

While paused the graph is not running at all. Its state is saved by a checkpointer under a thread_id. Your application shows the question to a person and later calls the graph again with Command(resume=answer) and the same thread_id. Inside the node interrupt then returns that answer and the node carries on.

### 2.3 Choosing which steps deserve a pause

Not every node needs human review. Use this pattern for high stakes or irreversible actions and keep routine low risk steps fully automatic.

### 2.4 This is a preview not the full picture

This topic covers the basic pause and resume mechanism at the node level. Module 12 Human in the Loop covers the complete pattern including editing state during a pause and reviewing tool calls before they run.

### 2.5 A resumed node starts again from the top

Resuming does not continue from the exact line inside the node. LangGraph runs the node again from its first line and this time interrupt() returns the resume value instead of pausing. Code before interrupt() therefore runs twice. Keep that code free of side effects.

| Step Type | Human Review Needed? |
|---|---|
| Sending a large payment | Yes. High stakes |
| Formatting a text response | No. Low stakes |
| Deleting a customer record | Yes. High stakes and hard to undo |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow pausing for human input**
> 
> - Identify the node that represents a high stakes action.
> - Add a node before it that calls interrupt() with the question for the reviewer.
> - Compile the graph with a checkpointer and invoke it with a thread_id. It runs up to interrupt() and pauses.
> - When the person decides call the graph again with Command(resume=decision) and the same thread_id. The graph continues from the paused node.

![interrupt_before pausing graph execution waiting for external input before continuing](../images/human-input-node/1786064515240-872557664.png)

---

## 4. Architecture & System Design

### 4.1 High-stakes versus low-stakes steps

A high stakes step gets a human review pause. A low stakes step keeps running automatically without any interruption.

![A high-stakes step needing human review versus a low-stakes step running automatically](../images/human-input-node/1786064516919-504954320.png)

---

## 5. Examples

### 5.1 A simple example

A single node that pauses for a yes or no decision and then resumes. Watch the print statement. It runs twice because a resumed node starts again from its first line.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    draft: str
    status: str

def review_draft(state: State) -> dict:
    print("review_draft is running")
    decision = interrupt({"question": "Publish this draft?", "draft": state["draft"]})
    return {"status": "published" if decision == "yes" else "sent back"}

builder = StateGraph(State)
builder.add_node("review_draft", review_draft)
builder.add_edge(START, "review_draft")
builder.add_edge("review_draft", END)

graph = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "draft-1"}}

paused = graph.invoke({"draft": "Diwali sale starts Friday", "status": ""}, config=config)
print("Paused with:", paused["__interrupt__"][0].value)

result = graph.invoke(Command(resume="yes"), config=config)
print(result)
```

```text
review_draft is running
Paused with: {'question': 'Publish this draft?', 'draft': 'Diwali sale starts Friday'}
review_draft is running
{'draft': 'Diwali sale starts Friday', 'status': 'published'}
```

### 5.2 A slightly bigger example

LangGraph also has an older static style. You compile with interrupt_before naming a node and the graph stops just before that node. You then write the decision into state with update_state and resume by invoking with None. The LangGraph docs now recommend interrupt() for human input and keep static breakpoints mainly for debugging. You will still see this style in older code.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    amount: float
    approved: bool
    status: str

def request_review(state: State) -> dict:
    return {"status": "pending review"}

def process_payment(state: State) -> dict:
    if state["approved"]:
        return {"status": f"Payment of Rs {state['amount']:.0f} processed"}
    return {"status": "Payment rejected"}

builder = StateGraph(State)
builder.add_node("request_review", request_review)
builder.add_node("process_payment", process_payment)
builder.add_edge(START, "request_review")
builder.add_edge("request_review", "process_payment")
builder.add_edge("process_payment", END)

graph = builder.compile(checkpointer=InMemorySaver(), interrupt_before=["process_payment"])
config = {"configurable": {"thread_id": "payment-1"}}

graph.invoke({"amount": 5000.0, "approved": False, "status": ""}, config=config)
print("Next node:", graph.get_state(config).next)

graph.update_state(config, {"approved": True})
result = graph.invoke(None, config=config)
print(result["status"])
```

```text
Next node: ('process_payment',)
Payment of Rs 5000 processed
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content moderation graph paused before publishing any post that an earlier automated check marked as borderline. A moderator approved or rejected it. Clearly safe posts were published automatically with no pause at all.

---

## 6. Code Implementation

A graph that pauses for approval before a payment and resumes once a decision arrives. It runs without any API key.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    amount: float
    approved: bool
    status: str

def approval(state: State) -> dict:
    decision = interrupt({"question": f"Approve payment of Rs {state['amount']:.0f}?"})
    return {"approved": decision == "approve"}

def process_payment(state: State) -> dict:
    if state["approved"]:
        return {"status": f"Payment of Rs {state['amount']:.0f} processed"}
    return {"status": "Payment rejected"}

builder = StateGraph(State)
builder.add_node("approval", approval)
builder.add_node("process_payment", process_payment)
builder.add_edge(START, "approval")
builder.add_edge("approval", "process_payment")
builder.add_edge("process_payment", END)

graph = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "payment-1"}}

paused = graph.invoke({"amount": 5000.0, "approved": False, "status": ""}, config=config)
print(paused["__interrupt__"][0].value["question"])

result = graph.invoke(Command(resume="approve"), config=config)
print(result["status"])
```

```text
Approve payment of Rs 5000?
Payment of Rs 5000 processed
```

---

## 7. Libraries & Ecosystem

- interrupt and Command from langgraph.types to pause a node and later resume it with the person's answer.
- langgraph.checkpoint.memory.InMemorySaver which keeps paused state in memory for development. Production graphs use a database backed saver. Module 11 Checkpointing covers both. MemorySaver is the older name of the same class.
- interrupt_before and update_state for the older static breakpoint style.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Adds a real safety net for high stakes or irreversible actions.
- Keeps low risk steps running automatically without extra friction.
- Uses LangGraph's own checkpointing so a pause can last minutes or days without keeping a process waiting.

### 8.2 Limitations

- Needs a checkpointer and a thread_id for every run which adds setup.
- A paused graph needs surrounding application code to notify a person and later resume it.
- A resumed node runs again from its first line. Any side effect placed before interrupt() in that node happens twice.

### 8.3 Alternatives to consider

For the complete picture including editing state during a pause and handling many paused conversations at once see Module 12 Human in the Loop.

---

## 9. Best Practices

- Use human input nodes for high stakes or hard to reverse actions only.
- Always compile with a checkpointer and pass the same thread_id when resuming.
- Keep the interrupt() call at the start of its node or in a small node of its own. Do side effects in a later node.
- Let the surrounding application notify the person and resume the graph. The graph itself only pauses and waits.

---

## 10. Real Company Usage

LangChain 1.x ships a HumanInTheLoopMiddleware for create_agent that pauses before chosen tool calls using this same interrupt mechanism. Approving risky tool calls such as sending email or running SQL is one of the most common uses.

Content moderation and publishing systems often pause on borderline cases while clearly safe or clearly unsafe cases proceed automatically.

Teams treat the choice of which steps pause as ongoing tuning. As they gain confidence in the automated parts they raise thresholds so fewer cases need review.

---

## 11. Hands-on Project

Here is a working three node graph. Only the middle node pauses. It runs two delete requests on separate threads. The admin approves one and rejects the other.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    record_id: str
    approved: bool
    status: str

def flag_for_review(state: State) -> dict:
    return {"status": f"Delete request for {state['record_id']} awaiting approval"}

def ask_admin(state: State) -> dict:
    decision = interrupt({"record_id": state["record_id"], "message": state["status"]})
    return {"approved": decision == "approve"}

def delete_record(state: State) -> dict:
    if state["approved"]:
        return {"status": f"Record {state['record_id']} deleted"}
    return {"status": f"Delete of {state['record_id']} cancelled"}

builder = StateGraph(State)
builder.add_node("flag_for_review", flag_for_review)
builder.add_node("ask_admin", ask_admin)
builder.add_node("delete_record", delete_record)
builder.add_edge(START, "flag_for_review")
builder.add_edge("flag_for_review", "ask_admin")
builder.add_edge("ask_admin", "delete_record")
builder.add_edge("delete_record", END)

graph = builder.compile(checkpointer=InMemorySaver())

for thread_id, decision in [("delete-1", "approve"), ("delete-2", "reject")]:
    config = {"configurable": {"thread_id": thread_id}}
    paused = graph.invoke({"record_id": f"user-{thread_id[-1]}", "approved": False, "status": ""}, config=config)
    print("Waiting:", paused["__interrupt__"][0].value["message"])
    result = graph.invoke(Command(resume=decision), config=config)
    print("Admin said", decision, "->", result["status"])
```

```text
Waiting: Delete request for user-1 awaiting approval
Admin said approve -> Record user-1 deleted
Waiting: Delete request for user-2 awaiting approval
Admin said reject -> Delete of user-2 cancelled
```

Run this script and read the four printed lines. Each thread paused at ask_admin with the message from flag_for_review. The resume value decided what delete_record did. The two threads were independent because each had its own thread_id.

---

## 12. Production Tips & Debugging

- Confirm a checkpointer is configured. Without one the graph still stops at interrupt() but there is no saved state to resume from.
- Use a clear unique thread_id per paused conversation so you resume the right one.
- Check graph.get_state(config).next to see which node a paused thread is waiting at.
- Test both the approved and rejected paths since a human review node always has at least two outcomes.

> **Common mistake**
> 
> Placing a side effect such as sending a notification or charging a card before interrupt() in the same node. When the graph resumes the node starts again from the top and the side effect runs a second time.

---

## 13. Summary

A human input node pauses a graph at a high stakes step and waits for a person's decision before continuing.

- interrupt() inside a node plus a checkpointer and Command(resume=...) is the current way to pause and resume.
- interrupt_before with update_state is the older static style you will still see.
- Use this pattern for actions that truly need review and keep routine steps automatic.
- This completes the Nodes module. Module 12 Human in the Loop covers this pattern in depth. The next module Edges covers how nodes connect together.

