# Router Functions

*AI Engineer › LangGraph › Conditional Routing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/router-functions

Module 4 introduced the conditional edge mechanism add_conditional_edges paired with a router function. This module goes deeper into router functions themselves. They hold the decision logic that drives every branch in a LangGraph graph.

A router function is just a plain Python function that takes state and returns a label. This topic covers what makes a router function well designed before the rest of this module walks through common routing patterns one at a time.

![A plain Python function reading state returning a label driving a conditional edge](../images/router-functions/1786064940482-830890161.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's router function grew complicated over several months mixing decision logic with side effects like logging and database writes. Testing it required mocking half the application. Splitting the actual decision into a small pure function with logging moved elsewhere made it testable in isolation again.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A router function tangled up with side effects becomes hard to test and hard to trust since verifying its actual routing decision requires dealing with unrelated behavior too.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A well-designed router function focused purely on deciding stays easy to test easy to read and easy to trust as a graph grows more complex.

---

## 2. Core Concepts

### 2.1 A router function's one job is deciding

A router function reads state and returns where to go next. It should not perform side effects or call external services. It also cannot change state. Even if it edits the dict it receives LangGraph ignores that change because only node return values are merged.

### 2.2 Keep router functions pure

A pure function given the same input always returns the same output with no side effects. This makes a router function trivially easy to unit test.

### 2.3 The label return value must be a real path

Every label a router can return needs a matching entry in the add_conditional_edges mapping or a matching real node name. A missing mapping key raises KeyError. Without a mapping a wrong name only logs a warning and the run stops early. A router can also return END to finish the run.

### 2.4 Router complexity ranges from simple to sophisticated

A router can be a one line if-else check or a decision made by a model. When a model is involved the cleanest design is to let a node call the model and write its answer such as intent: billing into state. The router then only reads that field and stays pure and fast to test. The LLM-Based Routing topic later in this module shows both ways.

| Quality | Why It Matters |
|---|---|
| Pure no side effects | Easy to test directly no mocking needed |
| Every label mapped | Avoids a runtime error on an unexpected path |
| Focused purely on deciding | Keeps the function easy to read and reason about |

### 2.5 Return types and the Literal hint

Annotating the return type with Literal such as -> Literal["fast_track", "standard"] lets you skip the mapping dict. LangGraph reads the hint to know every possible destination and to draw the graph. A router can also be an async def function but then the graph must be run with ainvoke or astream.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a good router function**
> 
> - Identify exactly what field or condition the routing decision depends on.
> - Write a plain function reading only that data from state.
> - Return a clear descriptive label string for each possible outcome.
> - Test the function directly with sample state dicts before wiring it into the graph.

When the source node finishes LangGraph merges its update and then calls the router with the current state. The router's return value can be a label from the mapping or a node name or END. It can also be a list of names or Send objects which the Dynamic Edge topic covered. Anything the router changes in the state dict is thrown away.

![A good router function no side effects easy to test alone](../images/router-functions/1786064942488-888447015.png)

---

## 4. Architecture & System Design

### 4.1 The router complexity spectrum

Router complexity ranges from a simple if-else check up to a fully model-driven decision with this module covering patterns across that entire spectrum.

![Router complexity ranging from a simple if-else check to a model-driven decision](../images/router-functions/1786064944089-514417494.png)

---

## 5. Examples

### 5.1 A simple example

A minimal exam result router tested directly outside any graph. Testing the boundary value 33 is the important case.

```python
from typing import TypedDict

class State(TypedDict):
    marks: int

def route_result(state: State) -> str:
    return "pass" if state["marks"] >= 33 else "fail"

print(route_result({"marks": 72}))
print(route_result({"marks": 33}))
print(route_result({"marks": 12}))

# Output:
# pass
# pass
# fail
```

### 5.2 A slightly bigger example

A support router with four labels and a Literal return type tested with a small table of cases. This table driven style is how router tests are usually written with pytest.mark.parametrize in a real project.

```python
from typing import TypedDict, Literal

class State(TypedDict):
    language: str
    is_premium: bool
    open_tickets: int

def route_support(state: State) -> Literal["premium_desk", "hindi_desk", "busy_queue", "english_desk"]:
    if state["is_premium"]:
        return "premium_desk"
    if state["open_tickets"] > 3:
        return "busy_queue"
    if state["language"] == "hi":
        return "hindi_desk"
    return "english_desk"

cases = [
    ({"language": "hi", "is_premium": True, "open_tickets": 0}, "premium_desk"),
    ({"language": "hi", "is_premium": False, "open_tickets": 1}, "hindi_desk"),
    ({"language": "en", "is_premium": False, "open_tickets": 5}, "busy_queue"),
    ({"language": "en", "is_premium": False, "open_tickets": 0}, "english_desk"),
]

for state, expected in cases:
    got = route_support(state)
    status = "ok" if got == expected else "WRONG"
    print(f"{status:5} {got}")

# Output:
# ok    premium_desk
# ok    hindi_desk
# ok    busy_queue
# ok    english_desk
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A production support graph kept every router function in its own small dedicated file each with its own unit tests. This made the graph's overall branching logic easy to audit since every routing decision lived in one clear testable place.

---

## 6. Code Implementation

A pure router function tested directly before being wired into a graph.

```python
from typing import TypedDict

class State(TypedDict):
    priority: str
    escalate: bool

def route_ticket(state: State) -> str:
    if state["escalate"]:
        return "escalate"
    if state["priority"] == "high":
        return "fast_track"
    return "standard"

# Testing the router directly, no graph needed
assert route_ticket({"priority": "high", "escalate": False}) == "fast_track"
assert route_ticket({"priority": "low", "escalate": True}) == "escalate"
assert route_ticket({"priority": "low", "escalate": False}) == "standard"
print("All router tests passed")

# Output:
# All router tests passed
```

Notice the order of the checks. escalate is tested before priority so an escalated low priority ticket still goes to escalate. Router bugs are usually about this kind of ordering which is why every branch gets its own assert.

---

## 7. Libraries & Ecosystem

- Standard Python functions all that is needed to write and test a router function.
- pytest or Python's built-in assert commonly used to unit test router functions directly.
- LangGraph StateGraph consuming the router function through add_conditional_edges.
- typing.Literal on the router's return type so LangGraph knows every possible destination for validation and drawing.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A pure router function is trivially easy to unit test with no graph or mocking required.
- Keeping router logic focused makes a graph's branching behavior easy to audit and trust.
- Clear descriptive labels make a graph's routing decisions self-documenting.

### 8.2 Limitations

- A router function mixed with side effects becomes hard to test in isolation.
- An unmapped label raises KeyError mid run and without a mapping a wrong node name only logs a warning and stops the run.

### 8.3 Alternatives to consider

The rest of this module walks through specific router patterns in depth if-else routing multi-branch routing confidence-based routing tool selection routing LLM-based routing and state-based routing each a specialization of this same core idea.

---

## 9. Best Practices

- Keep router functions pure no side effects no external calls beyond what the decision genuinely requires.
- Write unit tests for every router function directly covering every possible label it can return.
- Use clear descriptive label names making the graph's branching logic self-explanatory.

---

## 10. Real Company Usage

LangGraph itself follows this design. The prebuilt tools_condition router only reads the last message and returns "tools" or END. It calls nothing and changes nothing which is why it can be reused in almost any agent graph.

In larger codebases router functions often live in their own module next to their tests. Because a routing bug does not crash anything and silently sends work down the wrong path teams treat full label coverage in tests as a basic review check.

Descriptive labels such as escalate or fast_track also show up on the dotted edges when the graph is drawn so good names make the diagram self explanatory.

---

## 11. Hands-on Project

Here is a working graph for an Indian online store. Members and orders of Rs 499 or more get free shipping and everyone else pays Rs 40. The router is tested with asserts before it is wired in.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    order_total: float
    is_member: bool
    shipping_cost: float

def route_shipping(state: State) -> str:
    if state["is_member"]:
        return "free_shipping"
    if state["order_total"] >= 499:
        return "free_shipping"
    return "paid_shipping"

def free_shipping(state: State) -> dict:
    return {"shipping_cost": 0.0}

def paid_shipping(state: State) -> dict:
    return {"shipping_cost": 40.0}

# Testing the router directly first
assert route_shipping({"order_total": 300, "is_member": True, "shipping_cost": 0}) == "free_shipping"
assert route_shipping({"order_total": 600, "is_member": False, "shipping_cost": 0}) == "free_shipping"
assert route_shipping({"order_total": 200, "is_member": False, "shipping_cost": 0}) == "paid_shipping"

builder = StateGraph(State)
builder.add_node("free_shipping", free_shipping)
builder.add_node("paid_shipping", paid_shipping)
builder.add_conditional_edges(START, route_shipping, {
    "free_shipping": "free_shipping",
    "paid_shipping": "paid_shipping",
})
builder.add_edge("free_shipping", END)
builder.add_edge("paid_shipping", END)

graph = builder.compile()
result = graph.invoke({"order_total": 200.0, "is_member": False, "shipping_cost": 0.0})
print(result["shipping_cost"])

# Output:
# 40.0
```

Run this script and check the printed shipping cost. The asserts checked the router's three cases before the graph was built. An order of Rs 200 from a non member pays Rs 40. Notice the router is attached straight to START so the decision happens before any node runs.

---

## 12. Production Tips & Debugging

- Write router function unit tests before wiring the router into the graph catching logic errors early and cheaply.
- Keep a router function's only responsibility as deciding moving any logging or side effect elsewhere.
- Check every label a router can return against the mapping. A missing key raises KeyError only when that branch is taken so a test per label catches it before users do.
- An async def router works only with ainvoke or astream. Calling invoke raises TypeError: No synchronous function provided.

> **Common mistake**
> 
> Changing state inside a router such as state["tag"] = "urgent" and expecting the change to stick. LangGraph ignores it because only node return values are merged into state. The router's return value is only used to pick the next node. If a decision needs to be saved write it from a node.

---

## 13. Summary

A router function is a plain pure function reading state and returning a label driving every conditional edge in a graph.

- Keep it free of side effects easy to test directly with sample state dicts.
- Every possible label needs a matching path in the graph's edge mapping.
- The next topic If-Else Routing covers the simplest and most common router pattern in detail.

