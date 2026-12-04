# Workflow Automation

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/workflow-automation

The previous topic Document Processing Pipeline automated one document's journey from raw file to stored record. Workflow Automation zooms out to a whole business process. Here you wire together conditional routing from Module 5 and tool calling from Module 9. Human approval from Module 12 and checkpointing from Module 11 complete the set. The result is one graph that carries a request from the moment it arrives to the moment the work is done.

A purchase request is a good example. Someone has to read the request and check the budget. Small amounts can be approved straight away while large ones need a manager. Only then can a purchase order be raised. Each of those steps has a pattern you already know. This capstone shows how to join them so that the graph itself becomes a readable picture of the company's process.

![Workflow Automation a real business process end to end tools routing and approval wired together](../images/workflow-automation/1786095859592-183762813.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Think of a 300 person software company in Bengaluru. Purchase requests arrive as emails. An admin person reads each one and checks the department budget in a spreadsheet. She forwards anything above ₹25,000 to the manager and waits for a reply. Then she raises a purchase order in the accounts system. A Workflow Automation agent does the same steps. An LLM reads the email into structured fields. A tool checks the budget and a routing rule decides between auto approval and the manager. An interrupt waits for the manager's decision and another tool raises the order. The admin now only handles the rare odd case.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A real business process spans several decisions tool actions and approvals. When each step lives in a different tool and depends on someone forwarding an email requests get stuck and nobody can tell where a given request is. Rules are also applied inconsistently because each person remembers the policy a little differently.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Writing the process as a graph makes every rule explicit and every step traceable. The LLM handles the messy part which is understanding free text. Plain code handles the decisions that must be exact such as budget checks and approval limits. People step in only where policy says a human must decide.

---

## 2. Core Concepts

### 2.1 Routing by business rule from Module 5

Conditional edges decide which path a request takes. The key design choice is that approval rules are written as plain Python and not left to the model's judgment. A rule like auto approve up to ₹25,000 must give the same answer every time and be easy for an auditor to read. Keep the limits in configuration so that a policy change does not need a code change.

### 2.2 Real actions through tools from Module 9

Tools are how the workflow touches real systems. Checking a budget. Raising a purchase order. Sending a notification. In a fixed workflow your nodes call these tools directly with tool.invoke instead of letting the model choose them. You still get the benefits of the tool abstraction such as typed arguments and a docstring. You can also hand the same tools to a ReAct style agent later if part of the process needs open ended reasoning.

### 2.3 Human approval from Module 12

interrupt pauses the graph and returns a payload to the caller such as the amount and the vendor. The run waits with its state saved by a checkpointer from Module 11 so the manager can reply minutes or days later. Your app then resumes the same thread with Command(resume=...) and the graph continues from the approval node with the manager's decision.

### 2.4 Tracking the whole process from Module 21

Each request runs on its own thread id. With tracing from Module 21 and the saved checkpoints you can answer where is request 102 at any time. You can see which node it is waiting in what the budget check returned and who approved it. That record is also your audit trail.

| Workflow Need | Built In | In This Lesson |
|---|---|---|
| Reading a free text request | Module 19 Structured Output | LLM fills a PurchaseRequest schema |
| Deciding which path a request takes | Module 5 Conditional Routing | Budget and amount rules in plain Python |
| Carrying out real actions | Module 9 Tool Calling | check_budget and create_purchase_order tools |
| Pausing for a person | Module 12 Human in the Loop | interrupt in the manager approval node |
| Waiting safely and resuming | Module 11 Checkpointing | Checkpointer plus thread id per request |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Workflow Automation agent**
> 
> - A request arrives and an LLM node turns the free text into structured fields.
> - A tool checks whether the department has budget left.
> - A routing rule rejects it or auto approves it or sends it to a manager based on the amount.
> - For large amounts interrupt pauses the run until the manager responds.
> - A tool raises the purchase order or the request ends as rejected.
> - Tracing and checkpoints record every step for audit.

![A request routed by conditions tools called human approval where required](../images/workflow-automation/1786095861939-562653997.png)

---

## 4. Architecture & System Design

### 4.1 Business logic expressed as graph structure

Each decision point in the real process becomes a conditional edge. Each action becomes a node. Anyone who can read the policy document can read the graph and check that they match. This is the main reason to build workflows as explicit graphs instead of one long agent prompt.

Split responsibilities clearly. The LLM only does the fuzzy work at the edges such as reading an email or writing a summary for the manager. Deterministic code makes every decision that involves money or permissions. External systems sit behind tools with error handling from Module 20 so one failing integration does not lose the request. A durable checkpointer such as the PostgreSQL one from Module 11 is required in production because approvals can take days.

---

## 5. Examples

### 5.1 A simple example

The smallest useful workflow is one routing rule with two paths and no approval step. Here the router runs straight from START.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict, total=False):
    amount: float
    status: str

def route_by_amount(state: State) -> str:
    return "auto_approve" if state["amount"] <= 25000 else "send_to_finance"

def auto_approve(state: State) -> dict:
    return {"status": "approved automatically"}

def send_to_finance(state: State) -> dict:
    return {"status": "sent to finance team"}

builder = StateGraph(State)
builder.add_node("auto_approve", auto_approve)
builder.add_node("send_to_finance", send_to_finance)
builder.add_conditional_edges(START, route_by_amount, ["auto_approve", "send_to_finance"])
builder.add_edge("auto_approve", END)
builder.add_edge("send_to_finance", END)
graph = builder.compile()

for amount in [8000, 140000]:
    print(amount, "->", graph.invoke({"amount": amount})["status"])

# Output:
# 8000 -> approved automatically
# 140000 -> sent to finance team

```

### 5.2 A slightly bigger example

Real policies differ by department and change often. This version reads the limits from the run config instead of hard coding them. The router function asks for config as a second argument and LangGraph passes it in.

```python
from typing import TypedDict
from langchain_core.runnables import RunnableConfig
from langgraph.graph import StateGraph, START, END

class State(TypedDict, total=False):
    department: str
    amount: float
    status: str

def route_by_policy(state: State, config: RunnableConfig) -> str:
    limits = config["configurable"]["auto_approve_limits"]
    limit = limits.get(state["department"], 0)
    return "auto_approve" if state["amount"] <= limit else "send_to_manager"

def auto_approve(state: State) -> dict:
    return {"status": "approved automatically"}

def send_to_manager(state: State) -> dict:
    return {"status": "waiting for manager"}

builder = StateGraph(State)
builder.add_node("auto_approve", auto_approve)
builder.add_node("send_to_manager", send_to_manager)
builder.add_conditional_edges(START, route_by_policy, ["auto_approve", "send_to_manager"])
builder.add_edge("auto_approve", END)
builder.add_edge("send_to_manager", END)
graph = builder.compile()

policy = {"configurable": {"auto_approve_limits": {"engineering": 50000, "marketing": 10000}}}
for dept, amount in [("engineering", 30000), ("marketing", 30000), ("legal", 500)]:
    result = graph.invoke({"department": dept, "amount": amount}, policy)
    print(dept, amount, "->", result["status"])

# Output:
# engineering 30000 -> approved automatically
# marketing 30000 -> waiting for manager
# legal 500 -> waiting for manager

```

legal is not in the policy so its limit falls back to zero and even a ₹500 request goes to a manager. Failing safe like this is the right default for anything involving money.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Employee onboarding follows the same shape. The workflow routes by role. Engineers get a laptop and repository access while sales staff get CRM access. Tools create accounts in each system and an interrupt asks the hiring manager to approve any exception such as extra software. Each new joiner is one thread so HR can see exactly which step is still pending instead of chasing several teams on email.

---

## 6. Code Implementation

The two pieces that make this a workflow agent rather than a plain script are an LLM intake node that understands free text and a routing function that applies the business rule.

```python
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI

class PurchaseRequest(BaseModel):
    department: str = Field(description="One of engineering, marketing or finance")
    vendor: str = Field(description="Supplier the item will be bought from")
    amount: float = Field(gt=0, description="Total amount in rupees")
    reason: str = Field(description="One line business reason")

intake_model = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(PurchaseRequest)

def intake_node(state: dict) -> dict:
    request = intake_model.invoke(
        "Read this purchase request email and fill in the fields.\n\n" + state["email"]
    )
    return request.model_dump()

def route_after_budget(state: dict, auto_approve_limit: float = 25000) -> str:
    if not state["has_budget"]:
        return "reject"
    if state["amount"] <= auto_approve_limit:
        return "create_po"
    return "manager_approval"

```

Notice the split. The model only fills a schema. It never decides whether the purchase is allowed. That decision stays in route_after_budget where it is predictable and easy to test with unit tests from Module 26.

---

## 7. Libraries & Ecosystem

- add_conditional_edges from Module 5 for the business decision points.
- The @tool decorator from Module 9 to wrap budget and purchasing systems with typed arguments.
- interrupt and Command(resume=...) from Module 12 for the approval pause and the manager's reply.
- A checkpointer from Module 11. InMemorySaver for learning and PostgresSaver or another durable saver in production.
- with_structured_output from Module 19 for the LLM intake step.
- LangSmith or another tracer from Module 21 for per request visibility.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Turns a multi step manual process into one consistent automated flow.
- Makes business rules visible in the graph so they can be reviewed against the written policy.
- Every request has a thread id and a trace so its status is always known.
- Humans are involved only where policy requires them.

### 8.2 Limitations

- Business rules change and the graph must be kept in sync with the current policy.
- Each external system is a new point of failure and needs retries and fallbacks from Module 20.
- Long waits for approval need a durable checkpointer and a way to remind or escalate when nobody responds.
- Changing the graph while old requests are still paused needs care because resumed threads expect the old node names.

### 8.3 Alternatives to consider

If the process is fixed and has no fuzzy input at all a classic workflow engine or a simple script may be enough without an LLM. If the workflow should start from an external event such as a new file or a webhook rather than a direct user request see the next topic Event-Driven Agents.

---

## 9. Best Practices

- Keep money and permission decisions in deterministic code and use the LLM only for understanding input.
- Read thresholds and limits from configuration so policy changes do not need a redeploy.
- Make tool actions idempotent so a retried node does not raise the same purchase order twice.
- Put human approval only where the policy requires it and not on every step.
- Give every request its own thread id and use the same id in logs and traces.

---

## 10. Real Company Usage

Workflow automation with approvals is an old idea. Tools such as ServiceNow and Zapier have done it for years with fixed rules. What LLMs add is the ability to read unstructured input such as emails and forms and to draft summaries for approvers.

LangGraph's interrupt and checkpointing features were designed for this kind of long running process where a run may wait for a person and resume later. The LangChain team describes human in the loop and durable execution as core reasons to use LangGraph.

Teams that run these workflows in production usually keep the graph small and explicit. They push all external calls behind tools with error handling and review the routing rules whenever the written policy changes.

---

## 11. Hands-on Project

Here is a complete purchase request workflow. It runs offline with no API key because the budget system and the purchase order system are simulated with tools over a Python dictionary. It shows all three paths. Auto approval. A pause for the manager followed by a resume. A rejection for lack of budget.

```python
import os
from typing import TypedDict
from langchain_core.tools import tool
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver

AUTO_APPROVE_LIMIT = float(os.getenv("AUTO_APPROVE_LIMIT", "25000"))
BUDGETS = {"engineering": 200000.0, "marketing": 50000.0}
PURCHASE_ORDERS = []

@tool
def check_budget(department: str, amount: float) -> bool:
    """Return True if the department has enough budget left for this amount."""
    return BUDGETS.get(department, 0) >= amount

@tool
def create_purchase_order(department: str, vendor: str, amount: float) -> str:
    """Create a purchase order, reduce the department budget and return the PO id."""
    po_id = f"PO-{1001 + len(PURCHASE_ORDERS)}"
    PURCHASE_ORDERS.append({"id": po_id, "department": department, "vendor": vendor, "amount": amount})
    BUDGETS[department] -= amount
    return po_id

class State(TypedDict, total=False):
    department: str
    vendor: str
    amount: float
    has_budget: bool
    approved: bool
    note: str
    po_id: str
    status: str

def budget_node(state: State) -> dict:
    ok = check_budget.invoke({"department": state["department"], "amount": state["amount"]})
    return {"has_budget": ok}

def route_after_budget(state: State) -> str:
    if not state["has_budget"]:
        return "reject"
    if state["amount"] <= AUTO_APPROVE_LIMIT:
        return "create_po"
    return "manager_approval"

def manager_approval_node(state: State) -> dict:
    decision = interrupt({
        "question": "Approve this purchase?",
        "department": state["department"],
        "vendor": state["vendor"],
        "amount": state["amount"],
    })
    return {"approved": decision["approved"], "note": decision.get("note", "")}

def route_after_approval(state: State) -> str:
    return "create_po" if state["approved"] else "reject"

def create_po_node(state: State) -> dict:
    po_id = create_purchase_order.invoke({
        "department": state["department"], "vendor": state["vendor"], "amount": state["amount"],
    })
    return {"po_id": po_id, "status": "ordered"}

def reject_node(state: State) -> dict:
    return {"status": "rejected"}

builder = StateGraph(State)
builder.add_node("check_budget", budget_node)
builder.add_node("manager_approval", manager_approval_node)
builder.add_node("create_po", create_po_node)
builder.add_node("reject", reject_node)
builder.add_edge(START, "check_budget")
builder.add_conditional_edges("check_budget", route_after_budget, ["create_po", "manager_approval", "reject"])
builder.add_conditional_edges("manager_approval", route_after_approval, ["create_po", "reject"])
builder.add_edge("create_po", END)
builder.add_edge("reject", END)
graph = builder.compile(checkpointer=InMemorySaver())

small = {"configurable": {"thread_id": "req-101"}}
r = graph.invoke({"department": "marketing", "vendor": "PrintHub", "amount": 8000}, small)
print("Small request:", r["status"], r["po_id"])

big = {"configurable": {"thread_id": "req-102"}}
r = graph.invoke({"department": "engineering", "vendor": "TechMart Supplies", "amount": 140000}, big)
print("Paused for manager:", r["__interrupt__"][0].value)
r = graph.invoke(Command(resume={"approved": True, "note": "Laptops for new joiners"}), big)
print("After approval:", r["status"], r["po_id"])

too_big = {"configurable": {"thread_id": "req-103"}}
r = graph.invoke({"department": "marketing", "vendor": "AdWorks", "amount": 90000}, too_big)
print("Over budget request:", r["status"])
print("Budgets left:", BUDGETS)

# Output:
# Small request: ordered PO-1001
# Paused for manager: {'question': 'Approve this purchase?', 'department': 'engineering', 'vendor': 'TechMart Supplies', 'amount': 140000}
# After approval: ordered PO-1002
# Over budget request: rejected
# Budgets left: {'engineering': 60000.0, 'marketing': 42000.0}

```

The ₹1,40,000 request stops at interrupt and the result contains an __interrupt__ entry with the payload the manager needs to see. Calling invoke again on the same thread with Command(resume=...) continues from the approval node. Try resuming with approved set to False and the request ends as rejected without touching the budget. In a real system the tools would call your budget and accounts APIs and the resume would come from a button in an approval screen.

---

## 12. Production Tips & Debugging

- Wrap every tool that calls an external system in retries and a fallback from Module 20 and log the request thread id with every error.
- List paused threads regularly and escalate approvals that have waited too long.
- Use tracing from Module 21 to see exactly which node a stuck request is in.
- Write unit tests for every routing function with amounts just below and just above each limit.

> **Common mistake**
> 
> Hard coding a business threshold such as the ₹25,000 auto approval limit deep inside node code. When the policy changes someone has to find and edit code and redeploy. Read limits from configuration as in example 5.2 or from a settings table instead.

---

## 13. Summary

A Workflow Automation agent joins routing tools human approval and checkpointing into one graph that carries a business request from arrival to completion. The LLM reads messy input while plain code makes the decisions that must be exact.

- The graph's structure mirrors the business process so it is easy to review and audit.
- interrupt with a checkpointer lets a request wait for a person and resume safely later.
- Limits belong in configuration and tool actions should be idempotent.
- The next topic Event-Driven Agents covers workflows that start from an external event rather than a direct user request.

