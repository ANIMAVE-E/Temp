# Approval Workflow

*AI Engineer › LangGraph › Human in the Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/approval-workflow

interrupt and Command from the previous two topics are the raw mechanism. An approval workflow is the most common pattern built from them. The graph proposes an action and pauses for a yes or no from a person. It then either carries out the action or takes a rejection path.

This extends Module 3's Human Input Node example. It now uses interrupt and Command in place of the coarser interrupt_before and it handles both the approved and the rejected outcome properly. The golden rule of this pattern is simple. The risky action itself runs only after the approval and in its own node.

![An action proposed paused for approval approved proceeding or rejected stopping or taking an alternate path](../images/approval-workflow/1786086767287-784963415.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A procurement agent could draft purchase orders on its own. Company policy said a manager must approve any order above a set amount before it reached the vendor. The team put an approval node between drafting and sending. It paused with the vendor and amount and line items and only the send node placed the order once the manager said yes.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many business processes need an explicit sign off before a costly or irreversible action such as paying money or deleting data or emailing a customer. An agent needs a reliable gate that cannot be skipped and that records who approved what.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An approval workflow turns a policy like manager approval above 50000 rupees into graph structure. Because the action sits behind the gate the agent cannot take it without a recorded human decision.

---

## 2. Core Concepts

### 2.1 Proposing before pausing

The approval node should receive an action that is already drafted or computed and then call interrupt with the full details of that action. Do the drafting in an earlier node or before the interrupt call. Remember that the node re-runs on resume so anything before interrupt must be safe to repeat. Never perform the action itself before approval.

### 2.2 Handling both outcomes explicitly

Handle the approved path and the rejected path explicitly. Do not assume approval. You can route with a conditional edge as in Module 5's If-Else Routing. You can also have the approval node return Command(goto=...) so the routing decision sits right next to the interrupt call.

### 2.3 Giving the approver enough context

The interrupt payload should include everything the approver needs such as the amount and the vendor and the reason and the risk. A bare approve? prompt leads to rubber stamping or to the approver asking for details outside the system.

### 2.4 Logging the decision for accountability

Resume with a dict such as {"decision": "approve", "reviewer": "priya"} instead of a bare string. Then the graph state records who decided. Combined with checkpoint history from the State Recovery topic this gives a full audit trail of who approved what and when.

### 2.5 Validate the decision value

A check like decision == "approve" quietly treats any typo such as Approve or approved as a rejection. Accept only a known set of values and raise an error for anything else. The bad answer then fails loudly instead of silently taking the wrong branch.

| Outcome | Typical handling |
|---|---|
| Approved | Run the action node such as submit order or send payment |
| Rejected | Record the reason and route to a fallback such as asking for more documents |
| Invalid answer | Raise an error so the app can ask the reviewer again |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building an approval workflow**
> 
> - Draft or compute the proposed action in an earlier node.
> - In the approval node call interrupt with the full details the approver needs.
> - Resume with Command(resume={"decision": ..., "reviewer": ...}).
> - Validate the decision and route with Command(goto=...) or a conditional edge.
> - Run the action only in the approved branch and record the rejection in the other branch.

![Proposing the action interrupt with full details Command resuming with approve or reject](../images/approval-workflow/1786086769868-792501695.png)

---

## 4. Architecture & System Design

### 4.1 Handling a rejection properly

A rejection should be recorded with the reviewer and reason and it should lead somewhere useful. That could be a revision request or a cheaper alternative or a polite message to the user. It should not be silently dropped.

![Rejected logging the rejection routing to an alternate or fallback path](../images/approval-workflow/1786086771862-337480346.png)

---

## 5. Examples

### 5.1 A simple example

A minimal expense approval that pauses and is resumed with reject. The code is in section 6.

### 5.2 A slightly bigger example

A purchase order approval that validates the answer and records the reviewer and routes with Command(goto=...). Two threads show the approve and reject paths.

```python
from typing import Literal, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver


class State(TypedDict):
    vendor: str
    amount: int
    reviewer: str
    outcome: str


def ask_manager(state: State) -> Command[Literal["submit_order", "cancel_order"]]:
    answer = interrupt({
        "question": "Approve this purchase order?",
        "vendor": state["vendor"],
        "amount": state["amount"],
    })
    decision = answer.get("decision")
    if decision not in ("approve", "reject"):
        raise ValueError(f"Unknown decision: {decision}")
    next_node = "submit_order" if decision == "approve" else "cancel_order"
    return Command(goto=next_node, update={"reviewer": answer["reviewer"]})


def submit_order(state: State) -> dict:
    return {"outcome": f"PO for Rs {state['amount']} sent to {state['vendor']}"}


def cancel_order(state: State) -> dict:
    return {"outcome": f"PO cancelled by {state['reviewer']}"}


builder = StateGraph(State)
builder.add_node("ask_manager", ask_manager)
builder.add_node("submit_order", submit_order)
builder.add_node("cancel_order", cancel_order)
builder.add_edge(START, "ask_manager")
builder.add_edge("submit_order", END)
builder.add_edge("cancel_order", END)
graph = builder.compile(checkpointer=InMemorySaver())

order = {"vendor": "Sharma Traders", "amount": 85000, "reviewer": "", "outcome": ""}

for thread, answer in [
    ("po-101", {"decision": "approve", "reviewer": "priya"}),
    ("po-102", {"decision": "reject", "reviewer": "arjun"}),
]:
    config = {"configurable": {"thread_id": thread}}
    graph.invoke(order, config)
    result = graph.invoke(Command(resume=answer), config)
    print(thread, "->", result["outcome"], "| reviewer:", result["reviewer"])

# Output:
# po-101 -> PO for Rs 85000 sent to Sharma Traders | reviewer: priya
# po-102 -> PO cancelled by arjun | reviewer: arjun
```

The return type Command[Literal["submit_order", "cancel_order"]] tells LangGraph which nodes ask_manager can jump to. That is why no conditional edge is needed. The submit_order node runs only on the approved thread so the order is never sent without a yes.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An expense reimbursement agent calculated the amount and paused for a manager's approval with the full expense breakdown in the payload. On rejection it routed to a node that asked the employee for more documents instead of failing the request.

---

## 6. Code Implementation

A small approval workflow with an outcome for both the approved and rejected answers.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    amount: float
    approved: bool
    outcome: str

def propose_expense(state: State) -> dict:
    decision = interrupt({
        "message": f"Approve expense reimbursement of {state['amount']}?",
        "amount": state["amount"],
    })
    return {"approved": decision == "approve"}

def handle_outcome(state: State) -> dict:
    if state["approved"]:
        return {"outcome": f"Reimbursed {state['amount']}"}
    return {"outcome": "Rejected, requesting additional documentation"}

builder = StateGraph(State)
builder.add_node("propose_expense", propose_expense)
builder.add_node("handle_outcome", handle_outcome)
builder.add_edge(START, "propose_expense")
builder.add_edge("propose_expense", "handle_outcome")
builder.add_edge("handle_outcome", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "expense-1"}}
graph.invoke({"amount": 4500.0, "approved": False, "outcome": ""}, config=config)

result = graph.invoke(Command(resume="reject"), config=config)
print(result["outcome"])

# Output:
# Rejected, requesting additional documentation
```

The reject answer made approved False so handle_outcome returned the rejection text. Note the weakness discussed in 2.5. Resuming with Approve with a capital A would also count as a rejection because it does not equal approve exactly.

---

## 7. Libraries & Ecosystem

- langgraph.types.interrupt and Command which together form this pattern.
- Command(goto=...) with a Literal return type for routing straight from the approval node.
- A checkpointer from Module 11 so the pause survives restarts.
- LangChain's HumanInTheLoopMiddleware which adds approve or edit or reject review to an agent's tool calls without writing the graph by hand.
- Your own audit table or logging system for long-term records of decisions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Turns a business policy into graph structure that cannot be skipped.
- Handles approval and rejection explicitly instead of only the happy path.
- Gives a natural audit point because every decision passes through one interrupt and resume cycle.

### 8.2 Limitations

- A wait that can span hours or days needs a durable checkpointer.
- The approver interface such as a dashboard or a Slack or email notification is separate work outside the graph.
- Too many approvals cause fatigue and people start approving without reading. Gate only the actions that really need it.

### 8.3 Alternatives to consider

For low risk actions consider an automatic threshold so only large amounts pause as shown in the interrupt topic. For open-ended input from a person rather than a yes or no read User Feedback which is the next topic in this module.

---

## 9. Best Practices

- Put the risky action in its own node after the approval node and never before the interrupt call.
- Give the payload enough context for an informed decision.
- Resume with a dict that includes the reviewer and validate the decision value.
- Always handle the rejection path with a sensible next step.
- Use thresholds so small low risk actions skip the approval.

---

## 10. Real Company Usage

LangChain's HumanInTheLoopMiddleware is a ready made version of this pattern for agents. You list which tools need review and it pauses before those tool calls and lets a reviewer approve or edit or reject each one.

Approval gates around payments and refunds and publishing and production deployments are a common use of agent frameworks. The value depends on the reviewer interface. If reviewing is slow or confusing people approve without reading and the gate stops protecting anything.

Regulated and accountability-sensitive deployments treat a decision log as a requirement. Recording the reviewer in state as shown in section 5.2 and keeping checkpoint history covers most of what an auditor asks for.

---

## 11. Hands-on Project

Here is a working publish approval that routes a rejected document to a revision node through a conditional edge instead of stopping.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    document_title: str
    approved: bool
    outcome: str

def propose_publish(state: State) -> dict:
    decision = interrupt({
        "message": f"Approve publishing '{state['document_title']}'?",
    })
    return {"approved": decision == "approve"}

def route_decision(state: State) -> str:
    return "publish" if state["approved"] else "request_revision"

def publish(state: State) -> dict:
    return {"outcome": f"'{state['document_title']}' published"}

def request_revision(state: State) -> dict:
    return {"outcome": f"'{state['document_title']}' sent back for revision"}

builder = StateGraph(State)
builder.add_node("propose_publish", propose_publish)
builder.add_node("publish", publish)
builder.add_node("request_revision", request_revision)
builder.add_edge(START, "propose_publish")
builder.add_conditional_edges("propose_publish", route_decision, {
    "publish": "publish",
    "request_revision": "request_revision",
})
builder.add_edge("publish", END)
builder.add_edge("request_revision", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "publish-1"}}
graph.invoke({"document_title": "Q3 Product Roadmap", "approved": False, "outcome": ""}, config=config)

result = graph.invoke(Command(resume="reject"), config=config)
print(result["outcome"])

# Output:
# 'Q3 Product Roadmap' sent back for revision
```

The reject answer routed the graph to request_revision rather than publish. Try resuming with approve on a new thread_id and the outcome becomes 'Q3 Product Roadmap' published. Both paths end cleanly at END.

---

## 12. Production Tips & Debugging

- Test the rejection path as carefully as the approval path.
- Include what the approver needs to see in the payload and nothing they do not need.
- Build the decision log from day one instead of adding it when an audit arrives.
- If an action ran without approval check whether it was placed before the interrupt call or in the same node.

> **Common mistake**
> 
> Doing the risky action in the same node before calling interrupt. The action runs before anyone approves it and runs again on resume. Keep the action in a separate node that is reachable only through the approved branch.

---

## 13. Summary

An approval workflow combines interrupt and Command into the propose then pause then decide pattern. It handles approval and rejection explicitly and runs the action only after a yes.

- Give the approver real context and validate the decision value.
- Route with Command(goto=...) or a conditional edge and handle rejection with a sensible next step.
- Record the reviewer for accountability especially in regulated or high stakes work.
- The next topic User Feedback covers open-ended human input beyond approve or reject.

