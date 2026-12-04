# Resume()

*AI Engineer › LangGraph › Human in the Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/resume

The previous topic covered interrupt which pauses a graph from inside a node. This topic covers the other half. A paused graph continues when you invoke it again with a Command object whose resume field carries the human's answer. That answer becomes the return value of the interrupt call.

This is different from Module 11's Resume Execution topic which continued a run after a crash or error by invoking with None. Here the paused node is waiting for a specific value from a person and Command(resume=...) is how you deliver it.

![A graph paused at interrupt a Command with a resume value the interrupt call returning that value and continuing](../images/resume/1786086696228-607779918.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's moderation node paused with interrupt and waited for a moderator to approve or reject. When the moderator clicked a button the app called graph.invoke(Command(resume="rejected"), config) with the same thread_id. The moderation node ran again from its first line and this time interrupt returned "rejected" so the node finished with that decision.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A pause is only useful if the person's answer can get back to the exact place that asked for it. That answer often arrives minutes or days later from a different server process. It must be matched to the right paused run.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Command(resume=...) together with the thread_id is the bridge between your review screen and the paused graph. If you get it right reviews can happen at any time. If you get it wrong the answer goes to the wrong run or starts an empty one.

---

## 2. Core Concepts

### 2.1 Command carries the resume value

Command lives in langgraph.types. You build Command(resume=value) and pass it to graph.invoke or graph.stream in place of the normal input dict. LangGraph sees the resume field and knows this call is answering a pending interrupt rather than starting a new run. The value can be any JSON serialisable thing such as a string or a number or a dict.

### 2.2 The interrupt call itself returns this value

Inside the paused node the interrupt call that first paused execution now returns the value from resume. The node then carries on with that value as if interrupt were an ordinary function call.

### 2.3 Same thread_id required

The resume call must use the same thread_id as the paused run. In the version used in this course a resume sent to a thread with no pending interrupt does not raise a clear error. It starts a fresh run with empty state and usually fails later with a KeyError. Always check graph.get_state(config).interrupts before resuming.

### 2.4 The node re-runs from its first line

Resuming does not jump to the line after interrupt. LangGraph restarts the paused node from the top. Code before the interrupt runs again and when execution reaches interrupt it returns the resume value instead of pausing. Earlier nodes that already finished are not re-run because their results are in the checkpoint. Keep code before interrupt free of side effects.

### 2.5 Resuming several interrupts at once

If two nodes run in parallel and both call interrupt the invoke result holds two items under __interrupt__. Each item has an id. Resume both in one call with Command(resume={id_1: answer_1, id_2: answer_2}). A plain single value works only when exactly one interrupt is pending.

| Component | Role |
|---|---|
| Command(resume=value) | Carries the human's response back into the graph |
| thread_id | Identifies which paused run to resume |
| Interrupt.id | Picks which interrupt an answer is for when several are pending |
| get_state(config).interrupts | Lists the interrupts still waiting on a thread |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow resuming with Command**
> 
> - A run pauses at an interrupt and invoke returns the payload under __interrupt__.
> - Your app stores the thread_id with the pending review and shows the payload to a person.
> - When the person answers check that get_state(config).interrupts is not empty.
> - Call graph.invoke(Command(resume=answer), config) with the same thread_id.
> - The paused node re-runs and interrupt returns the answer. The graph continues to the next node or to another interrupt.

![A Command object carrying resume the value the human provided](../images/resume/1786086702306-189497283.png)

---

## 4. Architecture & System Design

### 4.1 The full pause and resume cycle

The cycle has three parts. interrupt pauses with a payload describing what is needed. Your app collects a real human response outside the graph. Command(resume=...) carries that response back in on the same thread. Between the pause and the resume nothing runs and nothing is held in memory except the checkpoint so the gap can be as long as you like.

---

## 5. Examples

### 5.1 A simple example

A graph that pauses on a refund request and is resumed with the string approved. The code is in section 6.

### 5.2 A slightly bigger example

Two reviews run in parallel and both pause. One Command resumes both by mapping each interrupt id to its answer.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver


class State(TypedDict):
    finance_ok: str
    legal_ok: str


def finance_review(state: State) -> dict:
    return {"finance_ok": interrupt({"team": "finance", "question": "Budget OK?"})}


def legal_review(state: State) -> dict:
    return {"legal_ok": interrupt({"team": "legal", "question": "Contract OK?"})}


builder = StateGraph(State)
builder.add_node("finance_review", finance_review)
builder.add_node("legal_review", legal_review)
builder.add_edge(START, "finance_review")
builder.add_edge(START, "legal_review")
builder.add_edge("finance_review", END)
builder.add_edge("legal_review", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "vendor-onboarding-7"}}
result = graph.invoke({"finance_ok": "", "legal_ok": ""}, config)

pending = result["__interrupt__"]
print("Pending reviews:", len(pending))

answers = {}
for item in pending:
    team = item.value["team"]
    answers[item.id] = "yes" if team == "finance" else "yes with changes"
    print(" ", team, "->", answers[item.id])

final = graph.invoke(Command(resume=answers), config)
print("Final:", final)

# Output:
# Pending reviews: 2
#   finance -> yes
#   legal -> yes with changes
# Final: {'finance_ok': 'yes', 'legal_ok': 'yes with changes'}
```

The loop reads each pending interrupt's payload to decide which team it belongs to. The dict passed to resume is keyed by interrupt id so each answer reaches the right node. A third case worth knowing is in section 11 where the resume value is a dict that the node unpacks into several state fields.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support escalation system paused with interrupt and showed a support lead the full context of a difficult case. The lead typed instructions in an internal tool. The tool sent them back with Command(resume={...}) on the stored thread_id and the node used those instructions to choose the next automated step.

---

## 6. Code Implementation

A graph that pauses with interrupt and is then resumed with a Command carrying the human's decision.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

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

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "review-1"}}
paused = graph.invoke({"request": "Refund of 2000 rupees", "decision": ""}, config=config)
print("Asked:", paused["__interrupt__"][0].value["question"])

result = graph.invoke(Command(resume="approved"), config=config)
print("Decision:", result["decision"])

# Output:
# Asked: Approve this request: Refund of 2000 rupees?
# Decision: approved
```

The first invoke returns early with the question. The second invoke sends Command(resume="approved") on the same thread. review_request runs again and interrupt returns approved which the node writes into state.

---

## 7. Libraries & Ecosystem

- langgraph.types.Command for resuming with Command(resume=value). The same class also has update and goto fields which nodes use for routing.
- langgraph.types.interrupt from the previous topic for the pausing side.
- graph.get_state(config).interrupts for checking what is still pending before you resume.
- A checkpointer from Module 11 to keep the paused state between the interrupt and the resume.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A clean way to pass a person's answer back to the exact node that asked for it.
- Node code reads naturally because the interrupt call and its result sit where the decision is used.
- Works with any checkpointer from Module 11 so the gap between pause and resume can be hours or days.
- Handles several pending interrupts in one call through the id keyed resume dict.

### 8.2 Limitations

- The thread_id must match exactly. A wrong one starts an empty run instead of failing clearly.
- The shape of the resume value must match what the node expects. LangGraph does not validate it for you.
- The paused node re-runs from the top so any side effect before interrupt happens twice.

### 8.3 Alternatives to consider

Module 11's Resume Execution used invoke(None, config) to continue after a crash and that is still the right call when no interrupt is pending. For the full pattern of approve and reject built from interrupt and Command read Approval Workflow which is the next topic in this module.

---

## 9. Best Practices

- Store the thread_id next to each pending review in your own database and use it for the resume call.
- Check get_state(config).interrupts before resuming so you never resume an empty or finished thread.
- Validate the resume value's shape in your API layer before building the Command. Pydantic works well here.
- When several interrupts are pending resume with a dict keyed by interrupt id.
- Test the pause and the resume halves together as one round trip.

---

## 10. Real Company Usage

LangChain's HumanInTheLoopMiddleware for agents pauses tool calls with interrupt and expects the app to resume with Command(resume=...) carrying the reviewer's decisions. It is the same mechanism shown here wrapped in a ready made component.

Review dashboards and approval screens typically turn a person's click or form submission into a resume value and call invoke on the stored thread_id. LangGraph Studio and Agent Inbox do exactly this when you answer a pending interrupt in their UI.

Tracking which thread_id belongs to which pending review is the plumbing that makes this work. A small table with thread_id and reviewer and status and created time is usually enough.

---

## 11. Hands-on Project

Here is a working graph that pauses with a structured question and resumes with a structured dict.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    ticket_id: str
    resolution: str
    escalated: bool

def handle_ticket(state: State) -> dict:
    response = interrupt({
        "ticket_id": state["ticket_id"],
        "question": "How should this ticket be resolved?",
    })
    return {
        "resolution": response["resolution"],
        "escalated": response.get("escalated", False),
    }

builder = StateGraph(State)
builder.add_node("handle_ticket", handle_ticket)
builder.add_edge(START, "handle_ticket")
builder.add_edge("handle_ticket", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "ticket-501"}}
graph.invoke({"ticket_id": "TCK-501", "resolution": "", "escalated": False}, config=config)
print("Pending:", len(graph.get_state(config).interrupts))

result = graph.invoke(
    Command(resume={"resolution": "Refund processed manually", "escalated": True}),
    config=config,
)
print(result)
print("Pending after resume:", len(graph.get_state(config).interrupts))

# Output:
# Pending: 1
# {'ticket_id': 'TCK-501', 'resolution': 'Refund processed manually', 'escalated': True}
# Pending after resume: 0
```

Before the resume one interrupt is pending. The dict passed to resume fills both the resolution and escalated fields because the node unpacks it. After the resume nothing is pending and the run has reached END.

---

## 12. Production Tips & Debugging

- If a resume seems to start from scratch or throws a KeyError check that the thread_id matches the paused run.
- Validate the resume value before passing it into Command to catch a malformed answer before it reaches the node.
- Log both the interrupt payload and the resume value. This gives a clear audit trail of every human decision.
- If a side effect happens twice look for code placed before the interrupt call in the paused node.

> **Common mistake**
> 
> Resuming with a different thread_id than the paused run. LangGraph cannot find the pending interrupt so it treats the Command as a new run with empty state. A second common mistake is assuming the node continues from the line after interrupt when it actually re-runs from the top.

---

## 13. Summary

Command(resume=...) is how a paused interrupt receives the human's answer. It completes the pause and resume cycle.

- Use the same thread_id as the paused run and check pending interrupts first.
- The resume value becomes the return value of interrupt inside the re-run node.
- For several pending interrupts pass a dict keyed by interrupt id.
- The next topic Approval Workflow builds the common approve and reject pattern from interrupt and Command.

