# Multi-Branch Routing

*AI Engineer › LangGraph › Conditional Routing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/multi-branch-routing

If-else routing handles two outcomes cleanly. Multi-branch routing extends the same idea to three or more outcomes. A router function checks a category or value and returns one of several possible labels.

The underlying mechanism is identical to everything covered so far. You still call add_conditional_edges with a label mapping dict. What changes is the router function's internal logic and the mapping dict growing to cover more than two possible paths.

![A router checking a category branching into path one path two or path three](../images/multi-branch-routing/1786065047061-719795075.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support ticket graph needed to route by department billing technical sales or general inquiry four distinct categories. A multi-branch router checking the ticket's classified category returned one of four labels sending each ticket to its correct specialized node.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A decision genuinely involving more than two possible outcomes needs a routing pattern that scales cleanly rather than nesting multiple binary if-else checks awkwardly.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Multi-branch routing handles a genuine multi-way decision directly and clearly matching the actual shape of the decision instead of forcing it into nested binary checks.

---

## 2. Core Concepts

### 2.1 One condition three or more outcomes

A multi-branch router checks a value often a category or classification field and returns one of several possible labels based on that value.

### 2.2 An if-elif-else chain or a dict lookup

A multi-branch router's internal logic can be a chain of if-elif-else checks or for a direct value-to-label mapping a plain Python dict lookup often cleaner.

### 2.3 Every branch needs its own destination

Just like if-else routing every possible label the router can return needs a matching entry in the edge mapping dict passed to add_conditional_edges.

### 2.4 Keeping many branches readable

As the number of branches grows keeping the router function's logic simple ideally a clean lookup rather than deeply nested conditions keeps it easy to follow.

| Implementation Style | Best Fit |
|---|---|
| if-elif-else chain | A few branches with genuinely different conditions |
| Dict lookup | A direct value-to-label mapping cleaner for many branches |

### 2.5 Skipping the mapping dict with Literal

LangGraph also accepts a router without a mapping dict. If the router returns node names directly you can annotate its return type with typing.Literal listing every possible node. LangGraph reads that annotation to know the possible destinations and to draw the graph correctly.

```python
from typing import Literal, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    category: str
    response: str

def route(state: State) -> Literal["handle_billing", "handle_technical", "handle_general"]:
    if state["category"] == "billing":
        return "handle_billing"
    if state["category"] == "technical":
        return "handle_technical"
    return "handle_general"

builder = StateGraph(State)
builder.add_node("handle_billing", lambda s: {"response": "billing"})
builder.add_node("handle_technical", lambda s: {"response": "technical"})
builder.add_node("handle_general", lambda s: {"response": "general"})
builder.add_conditional_edges(START, route)
for node in ["handle_billing", "handle_technical", "handle_general"]:
    builder.add_edge(node, END)

graph = builder.compile()
print(graph.invoke({"category": "technical", "response": ""})["response"])
# technical
```

The mapping dict style keeps short labels separate from node names. The Literal style removes one layer of indirection. Both are correct. Pick one style per project and stay consistent.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing a multi-branch router**
> 
> - Identify every distinct outcome the decision can produce.
> - Write the router function returning a clear label for each outcome.
> - Register every destination node with add_node.
> - Wire add_conditional_edges with all labels mapped to their nodes.

![An if-elif-else chain checking cases in order ending with a final else case](../images/multi-branch-routing/1786065049023-56464459.png)

---

## 4. Architecture & System Design

### 4.1 Dict-based dispatch as a cleaner alternative

For a router that maps a category value directly to a label a dict lookup often reads more cleanly than a long chain of elif statements.

![A label-to-node mapping dict often cleaner than a long elif chain for many branches](../images/multi-branch-routing/1786065050606-767069274.png)

---

## 5. Examples

### 5.1 A simple example

A three-way router using a simple if-elif-else chain based on a priority field. The last return acts as the fallback so every input gets a label.

```python
def route_priority(state: dict) -> str:
    priority = state["priority"]
    if priority == "high":
        return "urgent"
    elif priority == "medium":
        return "normal"
    else:
        return "later"

for p in ["high", "medium", "low", "unknown"]:
    print(p, "->", route_priority({"priority": p}))

# high -> urgent
# medium -> normal
# low -> later
# unknown -> later
```

Notice that an unknown priority still lands on a valid label. Without that final else the function would return None and LangGraph would fail when it looks up that value in the mapping dict.

### 5.2 A slightly bigger example

A four-way router using a dict lookup instead of a long elif chain. The dict maps many raw category words to a small set of labels and dict.get supplies the fallback.

```python
CATEGORY_TO_LABEL = {
    "refund": "billing",
    "invoice": "billing",
    "bug": "technical",
    "login": "technical",
    "pricing": "sales",
    "demo": "sales",
}

def route_ticket(state: dict) -> str:
    return CATEGORY_TO_LABEL.get(state["category"], "general")

for c in ["invoice", "login", "demo", "feedback"]:
    print(c, "->", route_ticket({"category": c}))

# invoice -> billing
# login -> technical
# demo -> sales
# feedback -> general
```

Adding a new keyword is now a one line change to the dict. The router function itself never grows.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content classification graph routed articles into one of five topic categories technology sports politics entertainment or other using a dict-based router that mapped a classifier's output category directly to the matching handler node.

---

## 6. Code Implementation

A four-way support ticket router. The router uses a dict lookup with a fallback so any unrecognised department goes to the general node.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    department: str
    response: str

DEPARTMENT_LABELS = {
    "billing": "billing",
    "payments": "billing",
    "technical": "technical",
    "sales": "sales",
}

def route_department(state: State) -> str:
    return DEPARTMENT_LABELS.get(state["department"], "general")

def handle_billing(state: State) -> dict:
    return {"response": "Routed to billing team"}

def handle_technical(state: State) -> dict:
    return {"response": "Routed to technical team"}

def handle_sales(state: State) -> dict:
    return {"response": "Routed to sales team"}

def handle_general(state: State) -> dict:
    return {"response": "Routed to general inquiries"}

builder = StateGraph(State)
builder.add_node("handle_billing", handle_billing)
builder.add_node("handle_technical", handle_technical)
builder.add_node("handle_sales", handle_sales)
builder.add_node("handle_general", handle_general)
builder.add_conditional_edges(START, route_department, {
    "billing": "handle_billing",
    "technical": "handle_technical",
    "sales": "handle_sales",
    "general": "handle_general",
})
for node in ["handle_billing", "handle_technical", "handle_sales", "handle_general"]:
    builder.add_edge(node, END)

graph = builder.compile()
for dept in ["technical", "payments", "hr"]:
    result = graph.invoke({"department": dept, "response": ""})
    print(dept, "->", result["response"])
```

Running it prints the following. The unknown value hr falls back to the general node instead of crashing the graph.

```text
technical -> Routed to technical team
payments -> Routed to billing team
hr -> Routed to general inquiries
```

---

## 7. Libraries & Ecosystem

- Standard Python dict and set lookups the cleanest tool for many-way category dispatch.
- LangGraph StateGraph consuming any number of labels through the same add_conditional_edges mechanism.
- pytest or assert for testing every branch of a multi-way router directly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Matches a genuine multi-way decision directly without awkward nested binary checks.
- Scales cleanly as new categories or outcomes are added over time.
- A dict-based lookup keeps even a large number of branches readable.

### 8.2 Limitations

- Testing grows with the number of branches needing coverage for every possible outcome.
- A very large number of branches can be a sign the decision itself needs restructuring not just cleaner code.

### 8.3 Alternatives to consider

For a decision where the exact routing confidence matters not just the category itself the Confidence-Based Routing topic next in this module builds on this same multi-branch foundation.

---

## 9. Best Practices

- Use a dict lookup over a long elif chain once branches grow past three or four cases.
- Always include a sensible default or fallback label for an unexpected or unrecognized value.
- Test every branch explicitly since a multi-way router has more paths to verify than a binary one.

---

## 10. Real Company Usage

Classification-driven agents that sort support tickets content or requests into several categories rely on multi-branch routing as a core structural pattern. The LangGraph documentation and tutorials use the same shape for customer support bots that hand a conversation to a billing or technical sub-agent.

Teams commonly build a fallback or default branch into every multi-way router avoiding a runtime error on a genuinely unexpected category value.

Dict-based dispatch is a widely favored style for multi-branch routers in production codebases valued for staying readable even as the category list grows.

---

## 11. Hands-on Project

Here is a working graph routing feedback into one of four categories using a multi-branch router built from an if chain. Ranges such as ratings suit an if chain better than a dict because a dict only matches exact values.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    rating: int
    response: str

def route_by_rating(state: State) -> str:
    rating = state["rating"]
    if rating >= 5:
        return "excellent"
    if rating >= 4:
        return "good"
    if rating >= 2:
        return "poor"
    return "critical"

def handle_excellent(state: State) -> dict:
    return {"response": "Thank you, request a public review"}

def handle_good(state: State) -> dict:
    return {"response": "Thank you for the feedback"}

def handle_poor(state: State) -> dict:
    return {"response": "Escalate to support for follow-up"}

def handle_critical(state: State) -> dict:
    return {"response": "Immediate escalation to management"}

builder = StateGraph(State)
builder.add_node("handle_excellent", handle_excellent)
builder.add_node("handle_good", handle_good)
builder.add_node("handle_poor", handle_poor)
builder.add_node("handle_critical", handle_critical)
builder.add_conditional_edges(START, route_by_rating, {
    "excellent": "handle_excellent",
    "good": "handle_good",
    "poor": "handle_poor",
    "critical": "handle_critical",
})
for node in ["handle_excellent", "handle_good", "handle_poor", "handle_critical"]:
    builder.add_edge(node, END)

graph = builder.compile()
result = graph.invoke({"rating": 1, "response": ""})
print(result["response"])
```

Run this script and it prints Immediate escalation to management. A rating of one triggered the critical path out of four possible branches all wired through a single multi-branch router. Try ratings of 5 then 4 then 3 to see the other three paths.

---

## 12. Production Tips & Debugging

- Always add a fallback branch for a value the router did not anticipate avoiding a hard crash on unexpected data.
- Test every single branch since a multi-way router with an untested path can hide a routing bug for a long time.
- Keep label names consistent between the router's return values and the edge mapping dict. A mapping dict that points to a node that does not exist fails at compile time with a ValueError. A router that returns a label missing from the dict only fails at runtime with a KeyError when that path is taken so test every branch.

> **Common mistake**
> 
> Missing a fallback or default branch in a multi-way router. An unexpected input value then makes the router return a label that is not in the mapping dict (or None) and LangGraph raises a KeyError instead of degrading gracefully to a reasonable default path.

---

## 13. Summary

Multi-branch routing extends the router pattern to three or more outcomes using either an if-elif-else chain or a cleaner dict lookup.

- Every possible branch needs both a clear label and a matching destination node.
- Always include a sensible fallback for unexpected values.
- The next topic Confidence-Based Routing covers routing decisions driven by a numeric confidence score.

