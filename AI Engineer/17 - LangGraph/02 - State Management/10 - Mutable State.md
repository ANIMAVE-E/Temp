# Mutable State

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/mutable-state

The previous topic established the rule: treat state as immutable always return changes instead of editing directly. This topic looks at the other side what mutable state actually is under the hood and exactly what breaks when that rule gets ignored.

Python's list and dict are mutable objects. Nothing stops a node from calling append or update directly on a field from state. The problem is not that Python prevents it. The problem is what happens afterward when LangGraph's merge step expects a returned value that never comes.

![In-place mutation breaking the merge contract leading to inconsistent hard to debug state](../images/mutable-state/1786063951905-40804762.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team spent hours debugging why an order sometimes lost its reviewed tag. The root cause was state["items"].append(x) inside a node with no return for that field. Within one run the next node saw the tag so local tests passed. But the checkpointer saved the list without it so any resumed order came back without the tag.

### 1.2 The business problem

> 💡 **The business problem**
> 
> In-place mutation produces behavior that depends on implementation details a developer should never need to rely on leading to bugs that appear inconsistent and are hard to reproduce.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding exactly why mutation causes problems not just that it is against the rules makes it much easier to spot and fix in real code.

---

## 2. Core Concepts

### 2.1 A node receives a reference not a copy

The state dict a node receives is a fresh dict built for that node. The lists and dicts inside it are not copies. They are the same objects LangGraph holds and often the same objects the caller passed to invoke. Mutating one of them changes that shared object immediately outside of LangGraph's tracking.

### 2.2 Mutation without a return does nothing useful

If a node mutates a field in place and returns an empty dict LangGraph has no idea that field changed. The update stream reports nothing. Later nodes in the same run may still see the change because they share the object. A checkpointer may save the state without it. That gap between what you see and what is saved is the bug.

### 2.3 This is why the immutable convention exists

The previous topic's rule exists precisely to avoid this ambiguity. Returning the changed value explicitly is the only path that reliably goes through the merge step.

### 2.4 Spotting mutation bugs in review

Any call to append extend update sort or a bracket assignment directly on a field pulled from state without also returning that field is a mutation bug waiting to surface.

| Symptom | Likely Cause |
|---|---|
| A change sometimes appears sometimes does not | In-place mutation without a matching return |
| A field seems to affect an unrelated part of the graph | A shared mutable reference being edited unexpectedly |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow diagnosing a mutation bug**
> 
> - Find the node function connected to the field behaving inconsistently.
> - Look for a mutating call append update or similar directly on a state field.
> - Check whether that same field is included in the node's returned dict.
> - Replace the mutation with building a new value and returning it properly.

![A node holding a reference to the original list mutating it changes the shared object directly](../images/mutable-state/1786063953821-770683288.png)

---

## 4. Architecture & System Design

### 4.1 The fix pattern

Once a mutation bug is spotted the fix is always the same replace the in-place edit with building a new value and returning it exactly the pattern from the previous Immutable State topic.

![Spotting a mutation bug replacing the in-place edit with a properly returned new value](../images/mutable-state/1786063955456-614427724.png)

---

## 5. Examples

### 5.1 A simple example

The script in section 6 is the simple example. It runs a broken node and a correct node on the same input and prints what LangGraph reports and what happened to the caller's dict.

### 5.2 A slightly bigger example

Add a checkpointer and the broken node now gives two different answers. invoke returns the mutated list but the checkpoint that LangGraph saved for this thread does not have it.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    items: list

def broken_node(state: State) -> dict:
    state["items"].append("reviewed")
    return {}

builder = StateGraph(State)
builder.add_node("broken_node", broken_node)
builder.add_edge(START, "broken_node")
builder.add_edge("broken_node", END)

graph = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "order-77"}}

print("invoke returned:", graph.invoke({"items": ["submitted"]}, config)["items"])
print("checkpoint saved:", graph.get_state(config).values["items"])
```

Expected output:

```text
invoke returned: ['submitted', 'reviewed']
checkpoint saved: ['submitted']
```

Anything that later reads from the checkpoint such as a resumed run a human in the loop step or time travel will not see the reviewed tag.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A workflow graph had two branches both reading a shared list field. One branch mutated it directly and the change unexpectedly appeared in the other branch too since both were working with the same underlying object not separate copies.

A small version of that story is below. Two branches run in the same step. The discount branch appends to items in place and the invoice branch reads items.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    items: list
    report: str

def discount_branch(state: State) -> dict:
    state["items"].append("FREE-GIFT")
    return {}

def invoice_branch(state: State) -> dict:
    return {"report": f"invoice lines: {state['items']}"}

builder = StateGraph(State)
builder.add_node("discount_branch", discount_branch)
builder.add_node("invoice_branch", invoice_branch)
builder.add_edge(START, "discount_branch")
builder.add_edge(START, "invoice_branch")
builder.add_edge("discount_branch", END)
builder.add_edge("invoice_branch", END)

graph = builder.compile()
print(graph.invoke({"items": ["phone"], "report": ""})["report"])
```

Output on our run:

```text
invoice lines: ['phone', 'FREE-GIFT']
```

The invoice branch saw the free gift even though no node ever returned it and the final items field was never updated through LangGraph. Whether the invoice sees it depends on which branch happens to run first so the bug can come and go. The fix is the same as always. Return the new list and if both branches must write to it give the field a reducer.

---

## 6. Code Implementation

A broken node and a correct node run on the same input. The script prints the update each one reports and what happened to the caller's dict.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    items: list

def broken_node(state: State) -> dict:
    state["items"].append("new item")
    return {}

def correct_node(state: State) -> dict:
    new_items = state["items"] + ["new item"]
    return {"items": new_items}

def build(node):
    builder = StateGraph(State)
    builder.add_node("node", node)
    builder.add_edge(START, "node")
    builder.add_edge("node", END)
    return builder.compile()

for name, node in [("broken", broken_node), ("correct", correct_node)]:
    graph = build(node)
    original = {"items": ["existing item"]}
    updates = list(graph.stream(original, stream_mode="updates"))
    print(name, "| update reported:", updates, "| caller's dict:", original["items"])
```

Expected output:

```text
broken | update reported: [{'node': None}] | caller's dict: ['existing item', 'new item']
correct | update reported: [{'node': {'items': ['existing item', 'new item']}}] | caller's dict: ['existing item']
```

The broken node reports no update yet it changed the caller's own list. The correct node reports exactly what it changed and leaves the input alone.

---

## 7. Libraries & Ecosystem

- Plain Python list and dict both mutable by default the root cause of this entire category of bug.
- LangGraph StateGraph expecting changes through return values not in-place edits.
- copy.deepcopy occasionally useful when a node genuinely needs an isolated working copy before building a new value.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding the reference-sharing mechanism makes mutation bugs much faster to diagnose.
- Knowing the exact failure mode reinforces why the immutable convention matters not just as an arbitrary rule.

### 8.2 Limitations

- Python gives no built-in warning when a mutable field is edited in place inside a node.
- A mutation bug can pass testing if the specific test happens not to expose the inconsistency.

### 8.3 Alternatives to consider

There is no alternative to fixing this properly. Use the immutable pattern from the previous topic and when a field truly needs combining logic put that logic in a reducer.

---

## 9. Best Practices

- Search node functions for mutating method calls on state fields as a specific code review step.
- Write a test that runs a node twice with the same input checking state stays consistent both times.
- When a field genuinely needs complex in-place-style logic build the new value in a local variable then return it never edit the original.

---

## 10. Real Company Usage

Mutation bugs usually surface when a graph gains a checkpointer or parallel branches because those are the points where shared objects and saved state start to differ.

A useful review rule is to flag append extend update pop sort and item assignment on anything read from the state argument.

A cheap automated guard is a unit test that calls a node with a state dict and then checks the input dict is unchanged.

---

## 11. Hands-on Project

Here is a working two node pipeline written only with the correct pattern. Section 6 already shows the broken version so this one confirms the fix holds across several nodes.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    items: list

def correct_node(state: State) -> dict:
    new_items = state["items"] + ["reviewed"]
    return {"items": new_items}

def another_correct_node(state: State) -> dict:
    new_items = state["items"] + ["approved"]
    return {"items": new_items}

builder = StateGraph(State)
builder.add_node("correct_node", correct_node)
builder.add_node("another_correct_node", another_correct_node)
builder.add_edge(START, "correct_node")
builder.add_edge("correct_node", "another_correct_node")
builder.add_edge("another_correct_node", END)

graph = builder.compile()
original = {"items": ["submitted"]}
result = graph.invoke(original)
print("Result:", result["items"])
print("Original dict passed in, unchanged:", original["items"])
```

Expected output:

```text
Result: ['submitted', 'reviewed', 'approved']
Original dict passed in, unchanged: ['submitted']
```

Run this script and compare both printed lines. The result shows all three items while the original dict passed into invoke stays completely unchanged exactly what correctly built new values instead of in-place mutation should produce.

---

## 12. Production Tips & Debugging

- If two unrelated parts of a graph seem to affect each other unexpectedly check for a shared mutable object being edited in place.
- Add a quick test invoking the graph twice with the same input dict confirming both runs behave identically.
- Treat any mutating method call on a state field found during review as a bug to fix immediately.

> **Common mistake**
> 
> Believing a mutation bug is harmless because it worked during manual testing. In a single run without a checkpointer it often looks fine. It breaks once state is saved resumed or read from parallel branches.

---

## 13. Summary

Mutable state bugs happen because a node holds a direct reference to a state field and editing it in place bypasses the merge step entirely.

- The fix is always the same: build a new value and return it never mutate the received state directly.
- This category of bug is a common well-documented beginner mistake worth specifically checking for in code review.
- The next topic Nested State covers organizing state fields that themselves contain structured nested data.

