# State Merge

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/state-merge

State updates explained that a node returns a partial dict and LangGraph merges it into state. Merge is the actual mechanism that does this and it works key by key not as one all-or-nothing replacement of the whole object.

Each key in the returned dict is merged into state using its own rule. Most fields use plain replacement but a field marked with Annotated and a reducer function uses that reducer instead. This key-by-key behavior is what makes reducers possible at all.

![Old state and a returned dict combining through a merge step into new state](../images/state-merge/1786063741107-178634024.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer assumed returning one field from a node would wipe out the rest of the state since that is how replacing a whole object usually works elsewhere. Testing showed otherwise. Only the returned field changed every other field survived untouched because merge happens key by key.

### 1.2 The business problem

> 💡 **The business problem**
> 
> If merging replaced the entire state object instead of individual fields every node would need to return the complete state every time even fields it never touched.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Key-by-key merging lets a node return only what changed and lets different fields use completely different update rules plain replace for most a custom reducer for a few.

---

## 2. Core Concepts

### 2.1 Merge happens one key at a time

LangGraph looks at each key in a node's returned dict separately and applies that specific key's update rule rather than swapping the entire state object.

### 2.2 The default rule per key is replace

Without any special annotation a key's update rule is simple replacement the new value fully replaces the old one for that key only.

### 2.3 Annotated marks a field with a custom reducer

Wrapping a field type with Annotated and a reducer function tells LangGraph to use that function's logic for merging instead of plain replacement only for that one field.

### 2.4 Other fields are unaffected by one field's reducer

Giving one field a custom reducer changes nothing about how any other field merges. Each field's merge rule is fully independent.

| Field Setup | Merge Rule Used |
|---|---|
| Plain type no Annotated | Replace |
| Annotated with a reducer function | That reducer's logic |

### 2.5 Merge is shallow

Key by key merging applies to the top level keys of the state only. If a field holds a dict and a node returns a new dict for it the whole inner dict is replaced. Keys that existed inside the old dict but not in the new one are gone. To merge inside a nested dict either build the full new dict in the node or give that field a reducer. The Nested State topic later in this module covers this in detail.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow the merge step in detail**
> 
> - A node returns a dict with some subset of state keys.
> - LangGraph looks at each key in that dict one at a time.
> - If the key's field has a reducer that reducer combines the old and new value.
> - If not the new value simply replaces the old one for that key.

![Merge working key by key across the state not as one all-or-nothing swap](../images/state-merge/1786063743026-821525175.png)

---

## 4. Architecture & System Design

### 4.1 Reducer fields versus plain fields

A field wrapped with Annotated and a reducer uses that reducer during merge while every other plain field continues using simple replacement side by side in the same state object.

![A field with Annotated and a reducer merging through that reducer a plain field merging through replace](../images/state-merge/1786063744704-835315486.png)

---

## 5. Examples

### 5.1 A simple example

A state with two plain fields. The node returns only score so name is never touched by the merge.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    score: int

def grade(state: State) -> dict:
    return {"score": 92}

builder = StateGraph(State)
builder.add_node("grade", grade)
builder.add_edge(START, "grade")
builder.add_edge("grade", END)

graph = builder.compile()
print(graph.invoke({"name": "Riya", "score": 0}))
```

Expected output:

```text
{'name': 'Riya', 'score': 92}
```

### 5.2 A slightly bigger example

A state with three fields that each merge differently. status is a plain string. profile is a plain dict. log is a list with the operator.add reducer. One node returns all three.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    status: str
    profile: dict
    log: Annotated[list[str], operator.add]

def update_profile(state: State) -> dict:
    return {"status": "profile updated", "profile": {"city": "Indore"}, "log": ["profile step"]}

builder = StateGraph(State)
builder.add_node("update_profile", update_profile)
builder.add_edge(START, "update_profile")
builder.add_edge("update_profile", END)

graph = builder.compile()
result = graph.invoke({
    "status": "new",
    "profile": {"name": "Asha", "city": "Pune"},
    "log": ["start"],
})
print(result)
```

Expected output:

```text
{'status': 'profile updated', 'profile': {'city': 'Indore'}, 'log': ['start', 'profile step']}
```

Two details stand out. The log list grew because its reducer joined the old and new lists. The profile dict lost the name key because merge is key by key only at the top level of state. A plain dict field is replaced as one value and LangGraph does not deep merge the keys inside it.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support graph kept a plain status field alongside a reducer-backed messages field. Every node updated status with plain replace while every node appending to the conversation used the messages reducer both merge rules working independently inside the same state object.

---

## 6. Code Implementation

A state confirming that returning one field leaves every other field untouched during merge.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    a: str
    b: str
    c: str

def update_a(state: State) -> dict:
    return {"a": "changed"}

builder = StateGraph(State)
builder.add_node("update_a", update_a)
builder.add_edge(START, "update_a")
builder.add_edge("update_a", END)

graph = builder.compile()
result = graph.invoke({"a": "start", "b": "untouched", "c": "untouched"})
print(result)
```

Expected output:

```text
{'a': 'changed', 'b': 'untouched', 'c': 'untouched'}
```

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph running the key-by-key merge step after every node.
- typing.Annotated the mechanism used to attach a reducer to one specific field.
- operator or a custom function commonly used as the reducer logic itself covered in the next topic.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a node return only what changed without needing to repeat unrelated fields.
- Allows different fields to use completely different merge rules in the same state.
- Keeps merge behavior predictable and easy to reason about one key at a time.

### 8.2 Limitations

- A field without a reducer is always replaced. This surprises anyone who expects lists or dicts to merge automatically.
- Merge is shallow so a dict field loses inner keys that the node did not include.
- Understanding a graph's full behavior means checking every field's reducer status individually.

### 8.3 Alternatives to consider

Within LangGraph the per key merge is the only mechanism and you shape it with reducers. The next topic Reducers covers how to write them. When a node must reset a reducer field instead of adding to it LangGraph also provides Overwrite in langgraph.types which skips the reducer for that one update. The Append vs Replace topic shows it in use.

---

## 9. Best Practices

- Document which fields use a reducer and which use plain replace especially in a graph with many fields.
- Keep the number of reducer-backed fields small and intentional most fields should use plain replace.
- Test merge behavior directly by printing state before and after a node runs.

---

## 10. Real Company Usage

The LangGraph docs build chat agents on MessagesState which pairs a messages field using the add_messages reducer with any number of plain replace fields you add yourself.

A frequent cause of strange state values is a field that needed a reducer but did not have one or a node that returned more keys than it changed.

Listing each field's merge rule next to the state schema is a cheap habit that makes a large graph much easier to review.

---

## 11. Hands-on Project

Here is a working graph confirming key-by-key merge one field changing two fields staying untouched.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    query: str
    status: str
    notes: str

def step_one(state: State) -> dict:
    return {"status": "processing"}

def step_two(state: State) -> dict:
    return {"notes": f"Handled query: {state['query']}", "status": "done"}

builder = StateGraph(State)
builder.add_node("step_one", step_one)
builder.add_node("step_two", step_two)
builder.add_edge(START, "step_one")
builder.add_edge("step_one", "step_two")
builder.add_edge("step_two", END)

graph = builder.compile()
result = graph.invoke({"query": "refund request", "status": "new", "notes": ""})
print(result)
```

Expected output:

```text
{'query': 'refund request', 'status': 'done', 'notes': 'Handled query: refund request'}
```

Run this script and check the final state dict. Notice query never appears in either node's returned dict yet it survives unchanged all the way through exactly what key-by-key merge guarantees.

---

## 12. Production Tips & Debugging

- If a field vanishes unexpectedly check whether some node is returning that key with an unintended value.
- Remember merge is per key so debugging one field's behavior never requires checking unrelated fields.
- Use Annotated with a reducer deliberately only on fields that genuinely need to accumulate rather than replace.

> **Common mistake**
> 
> Returning the entire state dict from every node. For plain fields it only adds noise but for a field with a reducer it is a real bug. The reducer runs again on the whole old value so an operator.add list gets duplicated.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    status: str
    log: Annotated[list[str], operator.add]

def first(state: State) -> dict:
    return {"status": "first done", "log": ["first"]}

def returns_everything(state: State) -> dict:
    return dict(state)

builder = StateGraph(State)
builder.add_node("first", first)
builder.add_node("returns_everything", returns_everything)
builder.add_edge(START, "first")
builder.add_edge("first", "returns_everything")
builder.add_edge("returns_everything", END)

graph = builder.compile()
print(graph.invoke({"status": "new", "log": ["start"]}))
```

Expected output:

```text
{'status': 'first done', 'log': ['start', 'first', 'start', 'first']}
```

The second node returned log unchanged yet the list doubled. Return only the keys a node actually changes.

---

## 13. Summary

State merge combines a node's returned dict into the full state one key at a time not as one all-or-nothing swap.

- A field without Annotated and a reducer merges through plain replace.
- A field with Annotated and a reducer merges through that reducer's own logic instead.
- The next topic Reducers covers writing and using these custom merge functions properly.

