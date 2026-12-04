# Immutable State

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/immutable-state

Every earlier topic in this module showed a node reading state and returning a dict with its changes. That pattern is not just a style choice. A node should never directly edit the state object it receives. It should always return a new value instead. LangGraph does not stop you from editing it so this is a rule you follow yourself.

This is what immutable state means here. The object a node receives is treated as read-only. Changes flow back out through the return value that LangGraph then merges properly using the rules from the earlier State Merge topic.

![A node receiving state never editing it directly returning a new value instead](../images/immutable-state/1786063896083-555570063.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer appended to a list field inside a node with state["messages"].append(new_message) and returned nothing. The next node did see the new message so it looked fine in testing. But the change never appeared in the streamed updates and once a checkpointer was added the saved state did not contain it. A resumed conversation lost the message.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Directly mutating state inside a node skips LangGraph's merge step the same mechanism that applies reducers and tracks what changed. This produces inconsistent hard to debug behavior.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Treating state as immutable inside a node and always returning changes instead of editing directly keeps every update flowing through the same predictable merge logic.

---

## 2. Core Concepts

### 2.1 Treat the received state as read-only

Inside a node function the state argument should only be read from never written to directly even though Python would technically allow it for a mutable type like a dict or list.

### 2.2 Direct mutation bypasses the merge step

LangGraph's tracking and reducer logic run on the dict a node returns. Editing the received state object directly happens outside that path. A reducer never sees the change. The streamed updates do not show it and a checkpointer may not save it.

### 2.3 Always return the change never apply it directly

The correct pattern is always the same: read whatever you need from state compute a new value and return it in the small dict LangGraph expects.

### 2.4 This applies to lists and dicts inside state too

A list or dict nested inside state is still just a regular mutable Python object. Editing it in place like calling append on it is exactly the mistake this rule warns against.

| Pattern | Correct? |
|---|---|
| state["field"] = new_value inside a node | No. The change is lost |
| state["list_field"].append(x) inside a node | No. The change leaks but is not tracked |
| return {"field": new_value} | Yes. This is the correct pattern |

### 2.5 What actually happens when a node mutates state

The script below breaks the rule in both ways. It reassigns a top level key and it appends to a list in place. Then it prints what the next node sees what the update stream reports and what happened to the dict the caller passed in.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    status: str
    tags: list

def sneaky(state: State) -> dict:
    state["status"] = "reviewed"
    state["tags"].append("reviewed")
    return {}

def check(state: State) -> dict:
    print("next node sees:", state)
    return {}

builder = StateGraph(State)
builder.add_node("sneaky", sneaky)
builder.add_node("check", check)
builder.add_edge(START, "sneaky")
builder.add_edge("sneaky", "check")
builder.add_edge("check", END)

graph = builder.compile()
my_input = {"status": "new", "tags": ["urgent"]}
for update in graph.stream(my_input, stream_mode="updates"):
    print("update reported:", update)
print("caller's dict after run:", my_input)
```

Expected output:

```text
update reported: {'sneaky': None}
next node sees: {'status': 'new', 'tags': ['urgent', 'reviewed']}
update reported: {'check': None}
caller's dict after run: {'status': 'new', 'tags': ['urgent', 'reviewed']}
```

Three different things happened. The reassigned status was silently lost because the node gets a fresh dict and reassigning a key only changes that dict. The appended tag leaked into the next node because the list object is shared. The update stream reported no change at all and even the caller's own input dict was changed. This mix of lost changes and hidden changes is exactly why the rule exists.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow respecting immutable state**
> 
> - Read any fields you need from the state argument.
> - Compute new values using local variables never editing the state argument itself.
> - Build a small dict containing only the fields that changed.
> - Return that dict letting LangGraph apply the merge properly.

![Direct mutation inside a node bypassing the merge step entirely](../images/immutable-state/1786063898107-115124101.png)

---

## 4. Architecture & System Design

### 4.1 The correct return pattern

Reading from state and returning a fresh dict with only the changed fields is the one correct pattern every node should follow regardless of what the field types are.

![The correct pattern reading from state returning a new dict with the change](../images/immutable-state/1786063899743-5499550.png)

---

## 5. Examples

### 5.1 A simple example

A node reads amount computes the price with 18 percent GST in a local variable and returns only the new field. The state argument is never written to.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    amount: int
    amount_with_gst: int

def add_gst(state: State) -> dict:
    total = round(state["amount"] * 1.18)
    return {"amount_with_gst": total}

builder = StateGraph(State)
builder.add_node("add_gst", add_gst)
builder.add_edge(START, "add_gst")
builder.add_edge("add_gst", END)

graph = builder.compile()
print(graph.invoke({"amount": 500, "amount_with_gst": 0}))
```

Expected output:

```text
{'amount': 500, 'amount_with_gst': 590}
```

### 5.2 A slightly bigger example

Updating one key inside a nested dict is where people most often mutate by accident. Build a new dict with the spread syntax and return it. The caller's original dict stays as it was.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    profile: dict

def verify_kyc(state: State) -> dict:
    new_profile = {**state["profile"], "kyc": "verified"}
    return {"profile": new_profile}

builder = StateGraph(State)
builder.add_node("verify_kyc", verify_kyc)
builder.add_edge(START, "verify_kyc")
builder.add_edge("verify_kyc", END)

graph = builder.compile()
original = {"profile": {"name": "Asha", "kyc": "pending"}}
result = graph.invoke(original)
print("result:", result["profile"])
print("original:", original["profile"])
```

Expected output:

```text
result: {'name': 'Asha', 'kyc': 'verified'}
original: {'name': 'Asha', 'kyc': 'pending'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document processing graph needed to add a new tag to a list of existing tags. The node built a fresh list existing tags plus the new one and returned that combined list rather than calling append directly on the state's existing list object.

---

## 6. Code Implementation

A node correctly building a new list instead of mutating the existing one in place.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    tags: list

def add_tag(state: State) -> dict:
    new_tags = state["tags"] + ["reviewed"]
    return {"tags": new_tags}

builder = StateGraph(State)
builder.add_node("add_tag", add_tag)
builder.add_edge(START, "add_tag")
builder.add_edge("add_tag", END)

graph = builder.compile()
result = graph.invoke({"tags": ["urgent"]})
print(result["tags"])
```

Expected output:

```text
['urgent', 'reviewed']
```

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph expecting every update to arrive through a returned dict not direct mutation.
- Plain Python data structures list and dict that stay technically mutable but should be treated as read-only inside a node.
- operator.add or a custom reducer the correct tool for combining values instead of manual in-place appending.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps every state change flowing through the same predictable merge logic.
- Makes debugging easier since every change is visible in a node's return value.
- Avoids subtle bugs from shared mutable objects being edited unexpectedly.

### 8.2 Limitations

- Python does not enforce this rule automatically. It relies on the developer following the convention.
- Building a new list or dict instead of mutating in place costs a small usually negligible amount of extra memory.

### 8.3 Alternatives to consider

There is no alternative to this rule within LangGraph. When you need something that looks like mutation use a reducer which is the supported way to combine old and new values. The next topic Mutable State looks at exactly what goes wrong when the rule is broken.

---

## 9. Best Practices

- Never call append update or any in-place method directly on a field inside the received state argument.
- Build a new list or dict with the change and return that instead.
- Review node functions specifically for this pattern during code review since Python will not catch the mistake for you.

---

## 10. Real Company Usage

The LangGraph docs write every node as a function that returns an update dict and that convention is what reviewers check new nodes against.

A simple review habit is to search node code for append extend update pop sort and item assignment on anything that came from the state argument.

Mutation bugs tend to appear only after a checkpointer or parallel branches are added which is why they are worth catching early in a small graph.

---

## 11. Hands-on Project

Here is a working graph correctly building new state values across two nodes never mutating the original state directly.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    tags: list
    log: list

def add_tag(state: State) -> dict:
    new_tags = state["tags"] + ["reviewed"]
    new_log = state["log"] + ["tag added"]
    return {"tags": new_tags, "log": new_log}

def add_priority(state: State) -> dict:
    new_tags = state["tags"] + ["high-priority"]
    new_log = state["log"] + ["priority added"]
    return {"tags": new_tags, "log": new_log}

builder = StateGraph(State)
builder.add_node("add_tag", add_tag)
builder.add_node("add_priority", add_priority)
builder.add_edge(START, "add_tag")
builder.add_edge("add_tag", "add_priority")
builder.add_edge("add_priority", END)

graph = builder.compile()
result = graph.invoke({"tags": ["urgent"], "log": []})
print(result["tags"])
print(result["log"])
```

Expected output:

```text
['urgent', 'reviewed', 'high-priority']
['tag added', 'priority added']
```

Run this script and check both printed fields. Every node built a fresh list from the existing one plus its addition and returned it. Neither node ever called append directly on the state it received.

---

## 12. Production Tips & Debugging

- If state seems to update inconsistently across runs search node functions for any direct mutation of the state argument.
- Prefer state["field"] + [new_item] over state["field"].append(new_item) inside a node the first builds a new list the second mutates in place.
- Add a code review checklist item specifically for this pattern on any new LangGraph node.

> **Common mistake**
> 
> Calling a mutating method like append sort or update directly on a field from the received state argument instead of building and returning a new value.

---

## 13. Summary

Treating state as immutable inside a node means always reading from it and returning changes never editing it directly.

- Direct mutation bypasses LangGraph's merge and reducer logic causing unreliable behavior.
- The correct pattern is always: read compute a new value return a small dict with just the changes.
- The next topic Mutable State looks closely at what actually breaks when this rule is ignored.

