# Nested State

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/nested-state

Most state definitions so far in this module used flat fields such as a plain string or list sitting directly at the top level. The State Merge topic briefly showed that a dict field is replaced whole. This topic builds on that. A state field can hold a nested structure such as a TypedDict or Pydantic model inside another one grouping related data together.

Nested state is useful once a graph has many fields that naturally belong together like a group of fields describing a user or a group describing a request's metadata. Grouping them keeps the top-level state from turning into one long flat list of loosely related fields.

![Top-level state containing a nested field that itself contains its own group of fields](../images/nested-state/1786064005584-385012934.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A graph tracking a support ticket had grown to fifteen flat top-level fields several clearly about the customer several clearly about the ticket itself. Grouping them into a customer nested field and a ticket nested field made the state definition far easier to read and reason about.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A large flat state with many unrelated fields becomes hard to navigate as a graph grows making it unclear which fields logically belong together.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Nested state groups related fields together keeping a large state definition organized and easier to understand at a glance.

---

## 2. Core Concepts

### 2.1 A nested field is just another TypedDict or model

Nesting works by using a TypedDict Pydantic model or dataclass as the type of a field inside another TypedDict Pydantic model or dataclass.

### 2.2 Grouping fields that belong together

Fields describing one logical concept like a customer's name and email fit naturally inside their own nested structure rather than sitting flat alongside unrelated fields.

### 2.3 Merge behavior for a nested field without a reducer

Without a reducer returning a nested field replaces the entire nested structure not just the specific inner field that changed. This is an important detail to plan around.

### 2.4 Keep nesting shallow

One level of nesting usually covers most needs well. Nesting several levels deep tends to make state harder to read working against the exact clarity nesting was meant to provide.

| State Shape | Best Fit |
|---|---|
| Flat | A small number of loosely related fields |
| Nested one level | Several fields naturally grouped by concept |

### 2.5 A merge reducer for partial nested updates

Section 12 suggests a reducer when whole structure replacement becomes painful. The simplest one merges the old dict with the new dict. Nodes can then return only the inner keys they changed. Mark the nested TypedDict with total=False so partial dicts are valid for type checkers.

```python
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

def merge_dicts(old: dict, new: dict) -> dict:
    return {**old, **new}

class Ticket(TypedDict, total=False):
    subject: str
    status: str
    assignee: str

class State(TypedDict):
    ticket: Annotated[Ticket, merge_dicts]

def assign(state: State) -> dict:
    return {"ticket": {"assignee": "Ravi"}}

def close_ticket(state: State) -> dict:
    return {"ticket": {"status": "done"}}

builder = StateGraph(State)
builder.add_node("assign", assign)
builder.add_node("close_ticket", close_ticket)
builder.add_edge(START, "assign")
builder.add_edge("assign", "close_ticket")
builder.add_edge("close_ticket", END)

graph = builder.compile()
print(graph.invoke({"ticket": {"subject": "Login issue", "status": "new"}}))
```

Expected output:

```text
{'ticket': {'subject': 'Login issue', 'status': 'done', 'assignee': 'Ravi'}}
```

This merge is still one level deep. A dict nested inside ticket would again be replaced whole by this reducer.

### 2.6 Nested Pydantic models

With a Pydantic state the node reads fields with dot access and builds the new inner model with model_copy which returns a copy with the given fields changed and leaves the original untouched.

```python
from pydantic import BaseModel
from langgraph.graph import StateGraph, START, END

class Customer(BaseModel):
    name: str
    tier: str = "standard"

class State(BaseModel):
    customer: Customer

def upgrade_tier(state: State) -> dict:
    return {"customer": state.customer.model_copy(update={"tier": "priority"})}

builder = StateGraph(State)
builder.add_node("upgrade_tier", upgrade_tier)
builder.add_edge(START, "upgrade_tier")
builder.add_edge("upgrade_tier", END)

graph = builder.compile()
result = graph.invoke({"customer": {"name": "Asha"}})
print(result["customer"])
```

Expected output:

```text
name='Asha' tier='priority'
```

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using nested state**
> 
> - Identify a group of fields that logically belong together.
> - Define a separate TypedDict or model for that group.
> - Use it as the type of one field inside the top-level state.
> - A node returning that nested field must return the entire updated nested structure not just one inner field.

![Choosing between a flat state one level of fields and a nested state grouping sub-structures](../images/nested-state/1786064007569-609331569.png)

---

## 4. Architecture & System Design

### 4.1 Whole nested structure replacement

Without a reducer updating one inner field inside a nested structure means returning the entire nested object since the top level treats it as one single field.

![A nested field without a reducer the whole sub-structure replaced not merged field by field internally](../images/nested-state/1786064009222-591083697.png)

---

## 5. Examples

### 5.1 A simple example

A state with one nested TypedDict field address that groups city and pincode. The node changes only the pincode so it copies the old address with the spread syntax and overrides one key.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class Address(TypedDict):
    city: str
    pincode: str

class State(TypedDict):
    order_id: str
    address: Address

def fix_pincode(state: State) -> dict:
    new_address = {**state["address"], "pincode": "452001"}
    return {"address": new_address}

builder = StateGraph(State)
builder.add_node("fix_pincode", fix_pincode)
builder.add_edge(START, "fix_pincode")
builder.add_edge("fix_pincode", END)

graph = builder.compile()
print(graph.invoke({"order_id": "OD-9", "address": {"city": "Indore", "pincode": "000000"}}))
```

Expected output:

```text
{'order_id': 'OD-9', 'address': {'city': 'Indore', 'pincode': '452001'}}
```

### 5.2 A slightly bigger example

Two nested groups customer and ticket sitting side by side are shown in section 6 and section 11. Here is the mistake from the common mistake note in action. The node returns only the inner key it changed.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class Ticket(TypedDict):
    subject: str
    status: str

class State(TypedDict):
    ticket: Ticket

def close_ticket(state: State) -> dict:
    return {"ticket": {"status": "done"}}

builder = StateGraph(State)
builder.add_node("close_ticket", close_ticket)
builder.add_edge(START, "close_ticket")
builder.add_edge("close_ticket", END)

graph = builder.compile()
print(graph.invoke({"ticket": {"subject": "Login issue", "status": "new"}}))
```

Expected output:

```text
{'ticket': {'status': 'done'}}
```

The subject is gone. Without a reducer the whole ticket value is replaced by the small dict the node returned. LangGraph does not check nested TypedDict keys at runtime so nothing warns you.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An onboarding graph grouped all form-submission fields under one nested applicant structure and all internal review fields under a separate nested review structure keeping the top-level state to just two clearly named groups instead of a dozen flat fields.

---

## 6. Code Implementation

A state with two nested groups customer and ticket kept cleanly separated.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class Customer(TypedDict):
    name: str
    email: str

class Ticket(TypedDict):
    subject: str
    status: str

class State(TypedDict):
    customer: Customer
    ticket: Ticket

def update_status(state: State) -> dict:
    updated_ticket = {**state["ticket"], "status": "in progress"}
    return {"ticket": updated_ticket}

builder = StateGraph(State)
builder.add_node("update_status", update_status)
builder.add_edge(START, "update_status")
builder.add_edge("update_status", END)

graph = builder.compile()
result = graph.invoke({
    "customer": {"name": "Asha", "email": "asha@example.com"},
    "ticket": {"subject": "Login issue", "status": "new"},
})
print(result)
```

Expected output:

```text
{'customer': {'name': 'Asha', 'email': 'asha@example.com'}, 'ticket': {'subject': 'Login issue', 'status': 'in progress'}}
```

---

## 7. Libraries & Ecosystem

- TypedDict Pydantic BaseModel or dataclass any of the three can nest inside each other.
- The dict spread syntax {**old, "key": new_value} the usual way to copy a nested dict with one field changed.
- Pydantic model_copy(update=...) the same idea for a nested Pydantic model.
- LangGraph StateGraph treating a nested field as one single unit unless a reducer says otherwise.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Groups related fields together keeping a large state definition organized.
- Makes it clear at a glance which fields describe the same concept.
- Scales better than a flat state as a graph grows to cover more concerns.

### 8.2 Limitations

- Updating one inner field means rebuilding and returning the entire nested structure.
- Too many levels of nesting makes state harder to read working against the goal of clarity.

### 8.3 Alternatives to consider

For a genuinely small state with only a handful of fields a flat structure covered throughout the earlier topics in this module stays simpler and needs no nesting at all.

---

## 9. Best Practices

- Group fields into a nested structure only once there is a clear logical grouping not preemptively.
- Keep nesting to one level wherever possible avoiding deeply nested state.
- Use the dict spread pattern to update one inner field while preserving the rest of a nested structure.

---

## 10. Real Company Usage

Graphs that track more than one kind of thing such as a customer and a ticket or an applicant and a review often group each concern under its own nested field.

A common trigger for nesting is a flat state that has grown past ten or fifteen fields where several clearly share a prefix such as customer_name customer_email and customer_tier.

When nested fields are updated by many nodes a small merge reducer like the one in 2.5 saves every node from rebuilding the full structure.

---

## 11. Hands-on Project

Here is a working graph using two nested groups updating one inner field inside each across two nodes.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class Customer(TypedDict):
    name: str
    email: str
    tier: str

class Ticket(TypedDict):
    subject: str
    status: str

class State(TypedDict):
    customer: Customer
    ticket: Ticket

def upgrade_tier(state: State) -> dict:
    updated_customer = {**state["customer"], "tier": "priority"}
    return {"customer": updated_customer}

def update_status(state: State) -> dict:
    updated_ticket = {**state["ticket"], "status": "in progress"}
    return {"ticket": updated_ticket}

builder = StateGraph(State)
builder.add_node("upgrade_tier", upgrade_tier)
builder.add_node("update_status", update_status)
builder.add_edge(START, "upgrade_tier")
builder.add_edge("upgrade_tier", "update_status")
builder.add_edge("update_status", END)

graph = builder.compile()
result = graph.invoke({
    "customer": {"name": "Asha", "email": "asha@example.com", "tier": "standard"},
    "ticket": {"subject": "Login issue", "status": "new"},
})
print(result["customer"])
print(result["ticket"])
```

Expected output:

```text
{'name': 'Asha', 'email': 'asha@example.com', 'tier': 'priority'}
{'subject': 'Login issue', 'status': 'in progress'}
```

Run this script and check both printed groups. Customer shows the upgraded tier with name and email preserved and ticket shows the updated status with subject preserved both built using the spread pattern instead of losing sibling fields.

---

## 12. Production Tips & Debugging

- If updating one inner field accidentally wipes out sibling fields check whether the spread pattern was used correctly when building the new nested value.
- Keep each nested group focused on one clear concept avoiding a nested structure that itself grows too large.
- Consider a reducer for a nested field only if the whole-structure replacement behavior genuinely causes problems for your graph.

> **Common mistake**
> 
> Returning a nested field with only the changed inner key like {"ticket": {"status": "done"}} accidentally dropping every other field that nested structure had since without a reducer the whole structure is replaced not merged internally.

---

## 13. Summary

Nested state groups related fields into their own sub-structure keeping a large state definition organized and easier to read.

- Without a reducer updating a nested field means returning the entire nested structure not just one inner key.
- Keep nesting to one level wherever possible for clarity.
- This completes the State Management module. The next module Nodes covers the building blocks that actually read and update this state.

