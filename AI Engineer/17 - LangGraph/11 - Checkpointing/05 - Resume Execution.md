# Resume Execution

*AI Engineer › LangGraph › Checkpointing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/resume-execution

Every checkpointer covered so far in this module answers the question of where checkpoints live. Resume execution answers a different question: once a checkpoint exists how does a graph actually pick up and continue from it rather than starting over from the beginning.

This mechanism was already used without much explanation in Module 3's Human Input Node topic resuming a paused graph after a human decision. This topic covers resuming properly since it applies to any interruption not just a deliberate human-review pause.

![A run getting interrupted the last checkpoint still there resuming continuing from exactly that point](../images/resume-execution/1786086410367-577349319.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's server crashed mid-conversation due to an unrelated infrastructure issue and they worried every in-progress conversation had been lost. Because they were using a durable checkpointer every conversation resumed exactly where it left off once the server came back up with no data lost at all.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a way to resume from a saved checkpoint any interruption a crash a deliberate pause a redeploy would force a conversation to restart entirely from scratch losing all prior progress.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Resuming from a checkpoint lets a graph continue exactly where it left off after any interruption making durable checkpointing genuinely useful not just theoretically durable.

---

## 2. Core Concepts

### 2.1 Invoking with None to resume

Calling graph.invoke(None, config=config) with the same thread_id tells LangGraph there is no new input and it should continue from the latest saved checkpoint for that thread. Passing a real input instead starts a fresh run from START on the same thread. Anything that was still pending is skipped. So the None is what makes it a resume.

### 2.2 The checkpoint determines the resume point

The latest checkpoint stores both the state and the list of nodes that should run next. A resumed run starts exactly there. If a step failed then the nodes of that failed step run again. Nodes from earlier steps never run again because their results are already in the checkpoint. If several parallel nodes ran in the failed step the ones that finished had their writes saved as pending writes so only the failed ones run again.

### 2.3 Resuming after any kind of interruption

The same resume mechanism works whether the interruption was a deliberate human-review pause from Module 3 or a genuinely unplanned crash and restart.

### 2.4 Combining with update_state

As seen in Module 3 resuming is often combined with update_state injecting new information like a human's decision into the checkpointed state before continuing.

### 2.5 invoke(None) versus Command(resume=...)

This topic uses static breakpoints set with interrupt_before or interrupt_after at compile time. Current LangGraph also has the interrupt() function which a node calls to pause itself and hand a question to a human. A graph paused by interrupt() is resumed with graph.invoke(Command(resume=value), config) where value becomes the return value of interrupt(). Module 12 Human in the Loop covers that pattern. Both rely on the same checkpoint and thread_id mechanism described here.

| Resume Scenario | How It Works |
|---|---|
| After a static breakpoint | Optionally update_state then invoke(None config) |
| After an unplanned crash or exception | invoke(None config) reruns the failed step and skips completed ones |
| After interrupt() inside a node | invoke(Command(resume=value) config) covered in Module 12 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow resuming a graph run**
> 
> - A graph run is interrupted either deliberately or unexpectedly after at least one checkpoint was saved.
> - Later call graph.invoke with None as the input and the same thread_id in config.
> - LangGraph loads the last saved checkpoint for that thread.
> - Execution continues from exactly that point not from the beginning.

![Calling invoke with None signaling to continue from the checkpoint not start fresh](../images/resume-execution/1786086412370-276121656.png)

---

## 4. Architecture & System Design

### 4.1 Where resuming genuinely matters

Resuming matters both for a deliberate human review pause and for a genuinely unplanned crash letting a graph recover cleanly from either kind of interruption.

![Resuming mattering for a human review pause and for a crashed process being restarted](../images/resume-execution/1786086413979-115644072.png)

---

## 5. Examples

### 5.1 A simple example

A two-step graph paused with interrupt_after then resumed with invoke(None). Section 6 has the full code.

### 5.2 A slightly bigger example

A two-node order graph where the second node fails because an email server is down. The run is resumed after the server comes back.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    order_id: str
    log: list

calls = {"charge": 0, "email": 0}
email_server_up = False

def charge_card(state: State) -> dict:
    calls["charge"] += 1
    return {"log": state["log"] + ["card charged"]}

def send_email(state: State) -> dict:
    calls["email"] += 1
    if not email_server_up:
        raise ConnectionError("email server down")
    return {"log": state["log"] + ["email sent"]}

builder = StateGraph(State)
builder.add_node("charge_card", charge_card)
builder.add_node("send_email", send_email)
builder.add_edge(START, "charge_card")
builder.add_edge("charge_card", "send_email")
builder.add_edge("send_email", END)

graph = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "order-9001"}}

try:
    graph.invoke({"order_id": "ORD-9001", "log": []}, config=config)
except ConnectionError as error:
    print("Run failed:", error)

snapshot = graph.get_state(config)
print("Saved log:", snapshot.values["log"], "next:", snapshot.next)

email_server_up = True
result = graph.invoke(None, config=config)
print("Final log:", result["log"])
print("charge_card ran", calls["charge"], "time and send_email ran", calls["email"], "times")
```

```text
Run failed: email server down
Saved log: ['card charged'] next: ('send_email',)
Final log: ['card charged', 'email sent']
charge_card ran 1 time and send_email ran 2 times
```

The card was charged only once. The checkpoint saved after charge_card recorded that send_email was next so the resumed run started there. send_email ran twice because the failed attempt is retried. This is why a node with side effects must be safe to run again.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A multi-step loan application graph interrupted by a routine server redeploy midway through a lengthy applicant interaction resumed correctly once the new server instance started continuing from exactly the step the applicant had reached with no need to restart the entire application process.

---

## 6. Code Implementation

A two-step graph paused after step_one with interrupt_after and resumed with invoke(None) using SqliteSaver from the langgraph-checkpoint-sqlite package. Because the checkpoints are in a file the resume would work even from a new process.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.sqlite import SqliteSaver

class State(TypedDict):
    step: str
    progress: int

def step_one(state: State) -> dict:
    return {"step": "step_one_done", "progress": 1}

def step_two(state: State) -> dict:
    return {"step": "step_two_done", "progress": 2}

builder = StateGraph(State)
builder.add_node("step_one", step_one)
builder.add_node("step_two", step_two)
builder.add_edge(START, "step_one")
builder.add_edge("step_one", "step_two")
builder.add_edge("step_two", END)

with SqliteSaver.from_conn_string("resume_demo.db") as checkpointer:
    graph = builder.compile(checkpointer=checkpointer, interrupt_after=["step_one"])
    config = {"configurable": {"thread_id": "resume-demo-1"}}

    graph.invoke({"step": "", "progress": 0}, config=config)
    print("After interrupt:", graph.get_state(config).values)

    result = graph.invoke(None, config=config)
    print("After resume:", result)
```

Output: After interrupt: {'step': 'step_one_done', 'progress': 1} then After resume: {'step': 'step_two_done', 'progress': 2}. Note that interrupt_before and interrupt_after are static breakpoints. LangGraph's docs now present them mainly as a debugging tool while interrupt() is the usual way to pause for a human.

---

## 7. Libraries & Ecosystem

- graph.invoke(None, config=config) the core resume mechanism covered in this topic.
- interrupt_before or interrupt_after on compile or invoke for static breakpoints.
- interrupt() and Command(resume=...) from langgraph.types for pausing inside a node covered in Module 12.
- InMemorySaver for resuming within one process and SqliteSaver PostgresSaver or RedisSaver for resuming across a real restart.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a graph recover cleanly from any interruption deliberate or unplanned without losing progress.
- A simple consistent mechanism invoke with None works the same way regardless of interruption cause.
- Combines naturally with update_state for injecting new information before resuming.

### 8.2 Limitations

- Only genuinely works with a durable checkpointer MemorySaver cannot resume across an actual process restart.
- The step that failed runs again on resume so a node with side effects needs idempotent design exactly like Module 9's Tool Execution topic.

### 8.3 Alternatives to consider

For understanding thread_id scoping specifically that resume execution relies on entirely Thread IDs the next topic in this module covers that mechanism in more depth.

---

## 9. Best Practices

- Always use a durable checkpointer for any deployment where resuming across a real restart genuinely matters.
- Design nodes with real side effects to be idempotent so a resumed run does not accidentally repeat an already-completed action.
- Test resume behavior explicitly simulating an interruption and confirming the graph continues correctly.

---

## 10. Real Company Usage

Production systems relying on durable checkpointing treat resume execution as a genuine reliability feature letting a routine deploy or an unexpected crash recover gracefully instead of losing in-progress work.

Teams building multi-step longer-running workflows specifically test their resume behavior as part of standard reliability testing not just conversational memory persistence.

Idempotent node design from Module 9 is treated as a hard requirement for any node that might genuinely run again after a resumed interruption.

---

## 11. Hands-on Project

Here is a working example combining a human-review pause with resuming exactly the pattern from Module 3's Human Input Node now fully understood.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    amount: float
    approved: bool
    status: str

def request_review(state: State) -> dict:
    return {"status": "pending review"}

def process_payment(state: State) -> dict:
    if state["approved"]:
        return {"status": f"Payment of {state['amount']} processed"}
    return {"status": "Payment rejected"}

builder = StateGraph(State)
builder.add_node("request_review", request_review)
builder.add_node("process_payment", process_payment)
builder.add_edge(START, "request_review")
builder.add_edge("request_review", "process_payment")
builder.add_edge("process_payment", END)

checkpointer = MemorySaver()
graph = builder.compile(checkpointer=checkpointer, interrupt_before=["process_payment"])

config = {"configurable": {"thread_id": "payment-resume-demo"}}
graph.invoke({"amount": 2500.0, "approved": False, "status": ""}, config=config)
print("Paused, current state:", graph.get_state(config).values["status"])

graph.update_state(config, {"approved": True})
result = graph.invoke(None, config=config)
print("Resumed and completed:", result["status"])
```

Run this script and you get Paused, current state: pending review then Resumed and completed: Payment of 2500.0 processed. The graph paused before process_payment. update_state changed approved to True in the saved checkpoint and invoke(None, config) then ran the remaining node with the updated state.

---

## 12. Production Tips & Debugging

- Test resuming explicitly during development simulating both a deliberate pause and a genuine crash-and-restart scenario.
- Verify a durable checkpointer not MemorySaver is in place for any deployment where surviving a real restart matters.
- Review any node performing a real side effect for idempotency protecting against it running twice if a resume happens to overlap with a partially completed action.

> **Common mistake**
> 
> Assuming graph.invoke(None, config=config) works with InMemorySaver across a real process restart. InMemorySaver loses every checkpoint when the process exits so resuming is only possible inside the same running process.

---

## 13. Summary

Resuming a graph run through invoke(None config=config) continues execution from the last saved checkpoint recovering cleanly from any interruption.

- It requires a genuinely durable checkpointer to survive a real process restart.
- Completed steps are never repeated but the failed step runs again so keep side effects idempotent.
- It combines naturally with update_state for injecting new information like a human decision before continuing.
- The next topic Thread IDs covers the scoping mechanism resume execution depends on in more depth.

