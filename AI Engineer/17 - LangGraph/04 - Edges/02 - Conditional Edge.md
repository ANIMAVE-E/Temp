# Conditional Edge

*AI Engineer › LangGraph › Edges* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/conditional-edge

The edges topic in Module 1 briefly introduced conditional edges as edges that branch based on a router function. This topic covers the mechanism in depth because branching is what turns a fixed pipeline into a real decision making workflow.

Where a normal edge always leads to the same next node a conditional edge calls a router function after a node finishes and that function's return value decides which of several possible next nodes actually runs.

![A node finishing a router function deciding one of several possible next nodes running](../images/conditional-edge/1786064641716-601589264.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support ticket graph needed to route billing questions to one specialized node and technical questions to a completely different one. A conditional edge checking a category field set by an earlier node sent each ticket down the correct path automatically.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A workflow needing different handling depending on the actual data not just a fixed sequence cannot be expressed with normal edges alone.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A conditional edge lets a graph make a real decision about what happens next based on the actual current state not a fixed predetermined order.

---

## 2. Core Concepts

### 2.1 add_conditional_edges wires the decision

builder.add_conditional_edges(source, path, path_map) takes the source node name and a router function called path in the API. After the source node finishes LangGraph calls the router and follows whichever destination it picks.

### 2.2 A router function reads state returns a label

A router function takes the current state and returns a string a label identifying which path to take next exactly like any other plain Python function.

### 2.3 Mapping labels to actual node names

The third argument path_map is optional. A dict maps each label the router returns to a node name. This is useful when labels are short words like billing while node names are longer like handle_billing. A plain list of node names also works. With no mapping at all the router must return exact node names.

### 2.4 Every possible path needs a real destination

Every label a router can return needs a destination. With a mapping dict a missing key raises KeyError at runtime. Without a mapping the router must return exact node names and a wrong name only logs a warning while the run stops early. A router may also return END to finish the run straight away which the END Edge topic later in this module covers.

| How the router is wired | Router returns | Unknown value at runtime |
|---|---|---|
| Mapping dict | Your own labels | KeyError |
| List of node names | Node names | Warning logged and the run stops |
| No mapping with Literal return hint | Node names or END | Warning logged and the run stops |

| Component | Role |
|---|---|
| Router function | Reads state returns a label |
| Label to node mapping | Connects each label to an actual node |
| add_conditional_edges | Wires the source node to this whole decision |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow wiring a conditional edge**
> 
> - Write a router function taking state returning a label string.
> - Register every possible destination node with add_node.
> - Call add_conditional_edges with the source node and the router function.
> - Optionally provide a mapping from each label to its actual destination node name.

The order matters. The source node returns its update and LangGraph merges it into state first. Only then is the router called with the updated state. So a router can safely read a field that its own source node just wrote. Whatever the router returns is treated as a destination and is never merged into state so a router should only read and decide.

![add_conditional_edges taking the source node and a router function](../images/conditional-edge/1786064643755-317550595.png)

---

## 4. Architecture & System Design

### 4.1 A router splitting into two paths

A router function returning a label chooses between two distinct paths each leading to a different node handling that specific case.

![A router returning a label choosing between path one and path two](../images/conditional-edge/1786064645388-147232882.png)

---

## 5. Examples

### 5.1 A simple example

A router choosing between two paths based on a boolean flag. The mapping dict turns the labels True and False into node names.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    is_member: bool
    price: int

def start(state: State) -> dict:
    return {}

def member_price(state: State) -> dict:
    return {"price": 90}

def regular_price(state: State) -> dict:
    return {"price": 100}

def route_member(state: State) -> bool:
    return state["is_member"]

builder = StateGraph(State)
builder.add_node("start", start)
builder.add_node("member_price", member_price)
builder.add_node("regular_price", regular_price)
builder.add_edge(START, "start")
builder.add_conditional_edges("start", route_member, {True: "member_price", False: "regular_price"})
builder.add_edge("member_price", END)
builder.add_edge("regular_price", END)

graph = builder.compile()
print(graph.invoke({"is_member": True, "price": 0})["price"])
print(graph.invoke({"is_member": False, "price": 0})["price"])

# Output:
# 90
# 100
```

### 5.2 A slightly bigger example

Three categories with a Literal return type and no mapping dict. The router returns real node names or END. The Literal hint tells LangGraph every possible destination so the drawn graph shows all the dotted branches.

```python
from typing import TypedDict, Literal
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    amount: int
    decision: str

def check(state: State) -> dict:
    return {}

def approve(state: State) -> dict:
    return {"decision": "auto approved"}

def manager_review(state: State) -> dict:
    return {"decision": "sent to manager"}

def route_refund(state: State) -> Literal["approve", "manager_review", "__end__"]:
    if state["amount"] <= 0:
        return END
    if state["amount"] <= 2000:
        return "approve"
    return "manager_review"

builder = StateGraph(State)
builder.add_node("check", check)
builder.add_node("approve", approve)
builder.add_node("manager_review", manager_review)
builder.add_edge(START, "check")
builder.add_conditional_edges("check", route_refund)
builder.add_edge("approve", END)
builder.add_edge("manager_review", END)

graph = builder.compile()
for amount in [500, 15000, 0]:
    print(amount, graph.invoke({"amount": amount, "decision": "none"})["decision"])

# Output:
# 500 auto approved
# 15000 sent to manager
# 0 none
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content review graph routed a submission to an auto-approve node if a confidence score was high a manual-review node if it was borderline and a reject node if a clear policy violation was detected all through one router function reading the score and violation flag.

---

## 6. Code Implementation

A support ticket graph routing to a billing or technical node based on category.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    question: str
    category: str
    response: str

def categorize(state: State) -> dict:
    text = state["question"].lower()
    category = "billing" if "payment" in text or "invoice" in text else "technical"
    return {"category": category}

def handle_billing(state: State) -> dict:
    return {"response": "Routed to billing support"}

def handle_technical(state: State) -> dict:
    return {"response": "Routed to technical support"}

def route_by_category(state: State) -> str:
    return state["category"]

builder = StateGraph(State)
builder.add_node("categorize", categorize)
builder.add_node("handle_billing", handle_billing)
builder.add_node("handle_technical", handle_technical)
builder.add_edge(START, "categorize")
builder.add_conditional_edges("categorize", route_by_category, {
    "billing": "handle_billing",
    "technical": "handle_technical",
})
builder.add_edge("handle_billing", END)
builder.add_edge("handle_technical", END)

graph = builder.compile()
result = graph.invoke({"question": "I have a question about my invoice", "category": "", "response": ""})
print(result["response"])

# Output:
# Routed to billing support
```

The router route_by_category does no work of its own. It only reads the category that categorize already wrote. Keeping the deciding in the router and the work in the nodes makes both easy to test.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph providing add_conditional_edges as the core branching mechanism.
- Standard Python functions and string logic all that is needed to write a router function.
- No external library needed beyond LangGraph itself for basic conditional routing.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a graph make real data-driven decisions about what happens next.
- A router function is just a plain function easy to test in isolation.
- Scales cleanly to any number of possible paths through the label mapping dict.

### 8.2 Limitations

- A label returned by the router with no entry in the mapping dict raises KeyError at runtime and only when that branch is actually taken.
- Too many branches in one router function can get hard to follow worth splitting into a clearer structure.

### 8.3 Alternatives to consider

Module 5 Conditional Routing right after this module goes deeper into router function patterns such as if-else routing multi-branch routing confidence based routing and LLM based routing.

---

## 9. Best Practices

- Test a router function directly with sample state dicts confirming it returns the expected label for each case.
- Always provide the label mapping explicitly making every possible path visible in the code.
- Keep router functions focused purely on deciding leaving actual work to the nodes themselves.

---

## 10. Real Company Usage

The most common conditional edge in agent code ships with LangGraph itself. tools_condition in langgraph.prebuilt is a router function. It looks at the last message in state and returns "tools" when the model asked for a tool call and END otherwise. Most tool calling agents wire it with builder.add_conditional_edges("agent", tools_condition).

Support desks and ticket triage systems use the same idea with a category field. An earlier node classifies the message and the router only reads that field. Teams write unit tests for router functions because a routing bug does not crash anything. It silently sends data down the wrong path.

Clear labels such as billing or escalate in a router's return values make a graph's branching easy to read in code and in the drawn graph.

---

## 11. Hands-on Project

Here is a working three-way conditional routing graph sorting requests by urgency.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    message: str
    urgency: str
    response: str

def assess_urgency(state: State) -> dict:
    text = state["message"].lower()
    if "emergency" in text or "urgent" in text:
        urgency = "high"
    elif "soon" in text or "this week" in text:
        urgency = "medium"
    else:
        urgency = "low"
    return {"urgency": urgency}

def handle_high(state: State) -> dict:
    return {"response": "Escalated immediately to on-call team"}

def handle_medium(state: State) -> dict:
    return {"response": "Scheduled for this week"}

def handle_low(state: State) -> dict:
    return {"response": "Added to the regular queue"}

def route_by_urgency(state: State) -> str:
    return state["urgency"]

builder = StateGraph(State)
builder.add_node("assess_urgency", assess_urgency)
builder.add_node("handle_high", handle_high)
builder.add_node("handle_medium", handle_medium)
builder.add_node("handle_low", handle_low)
builder.add_edge(START, "assess_urgency")
builder.add_conditional_edges("assess_urgency", route_by_urgency, {
    "high": "handle_high",
    "medium": "handle_medium",
    "low": "handle_low",
})
builder.add_edge("handle_high", END)
builder.add_edge("handle_medium", END)
builder.add_edge("handle_low", END)

graph = builder.compile()
result = graph.invoke({"message": "This is an emergency, server is down", "urgency": "", "response": ""})
print(result["response"])

# Output:
# Escalated immediately to on-call team
```

Run this script and check the printed response. The router identified the message as high urgency and sent it to the escalation path out of three possible routes wired through one conditional edge. Change the message to Please fix this soon and run it again to see the medium path.

---

## 12. Production Tips & Debugging

- If a graph seems to always take the same path regardless of input check the router function's logic directly outside the graph.
- Confirm every label a router function can return has a matching entry in the mapping. A missing key raises KeyError only when that branch is actually taken so a quick test per label catches it early.
- Log the router's decision during development making it easy to trace exactly why a given path was chosen.

> **Common mistake**
> 
> Leaving out the mapping and returning a name that is not a real node. A missing key in a mapping dict at least raises KeyError. Without a mapping LangGraph 1.x only logs a warning such as wrote to unknown channel branch:to:zzz and the run quietly stops after the source node. The output looks normal but the handler never ran. Pass an explicit mapping or a Literal return type so every destination is checked.

---

## 13. Summary

A conditional edge routes to one of several possible next nodes based on a router function reading the current state.

- add_conditional_edges wires the source node router function and label-to-node mapping together.
- Test router functions directly and keep every possible path explicitly mapped.
- The next topic Dynamic Edge covers routing where the number of destinations is only known at runtime using the Send object.

