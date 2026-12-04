# State Updates

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/state-updates

The previous topic established that a node returns only a partial update not the whole state. This topic looks closer at exactly what happens during that update how LangGraph takes the small dict a node returns and merges it into the larger state object.

Getting this mechanism clear matters because the default merge behavior is simple replacement and that default surprises people the first time two nodes need to combine values instead of overwrite them.

![A node returning a dict LangGraph merging it into the updated state](../images/state-updates/1786063687382-562574601.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer expected a list field to keep growing as multiple nodes appended to it. Instead each node's return value replaced the list entirely and only the last node's items survived. The default update behavior is replacement not combination.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a predictable update rule it would be unclear what happens to a state field when two different nodes both return a value for it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing that the default update behavior replaces a field not merges its contents prevents confusing bugs with list or dict fields.

---

## 2. Core Concepts

### 2.1 A node returns a dict not the full state

A node function returns a small dict containing only the fields it wants to change leaving every other field in the state untouched.

### 2.2 Default behavior is replacement

For any field without a custom reducer the value a node returns simply replaces the old value. There is no automatic merging of lists or dicts by default.

### 2.3 Untouched fields stay exactly as they were

Any field a node does not include in its returned dict is left completely alone keeping whatever value it already had.

### 2.4 Custom merge behavior needs a reducer

To make a field accumulate instead of replace like a growing list of messages you need a reducer function covered in the next few topics.

### 2.5 Two nodes in the same step cannot both replace a field

Replacement only works when updates arrive one after another. If two nodes run in parallel in the same step and both return the same plain field LangGraph does not silently pick one. It stops the run with an InvalidUpdateError because a plain field can receive only one value per step.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    status: str

def fraud_check(state: State) -> dict:
    return {"status": "fraud checked"}

def stock_check(state: State) -> dict:
    return {"status": "stock checked"}

builder = StateGraph(State)
builder.add_node("fraud_check", fraud_check)
builder.add_node("stock_check", stock_check)
builder.add_edge(START, "fraud_check")
builder.add_edge(START, "stock_check")
builder.add_edge("fraud_check", END)
builder.add_edge("stock_check", END)

graph = builder.compile()
try:
    graph.invoke({"status": "new"})
except Exception as error:
    print(type(error).__name__)
    print(str(error).splitlines()[0])
```

Expected output:

```text
InvalidUpdateError
At key 'status': Can receive only one value per step. Use an Annotated key to handle multiple values.
```

The error message itself points to the fix. A field that many parallel nodes write to needs a reducer declared with Annotated which the Reducers topic covers.

### 2.6 Returning an empty dict

A node that only reads state or only logs something can return an empty dict. LangGraph then has nothing to apply and the state passes on unchanged.

```python
def log_only(state: State) -> dict:
    print("current status:", state["status"])
    return {}
```

| Return Behavior | Result |
|---|---|
| Field included in return dict | Old value replaced by new value |
| Field not included in return dict | Old value stays unchanged |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow applying a state update**
> 
> - A node function runs receiving the current full state.
> - The node returns a dict with only the fields it wants to change.
> - LangGraph takes each key in that dict and replaces the matching field in state.
> - Every field not mentioned in the returned dict stays exactly as it was.

![Default update behavior the new returned value replaces the old value](../images/state-updates/1786063689423-964424691.png)

---

## 4. Architecture & System Design

### 4.1 Partial updates leave the rest of state alone

Out of five fields in a full state object a node returning just one changed field leaves the other four exactly as they were before that node ran.

![A full state with five fields a node returning only one changed field the rest staying untouched](../images/state-updates/1786063691085-739683015.png)

---

## 5. Examples

### 5.1 A simple example

A single node returns only the temperature field. The city field is not in the returned dict so it stays as it was while temperature is overwritten.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    city: str
    temperature: int

def update_temperature(state: State) -> dict:
    return {"temperature": 31}

builder = StateGraph(State)
builder.add_node("update_temperature", update_temperature)
builder.add_edge(START, "update_temperature")
builder.add_edge("update_temperature", END)

graph = builder.compile()
print(graph.invoke({"city": "Pune", "temperature": 24}))
```

Expected output:

```text
{'city': 'Pune', 'temperature': 31}
```

### 5.2 A slightly bigger example

Two chained nodes both return the same eta field. Each node reads the value left by the node before it and the second node's value wins because it runs last.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    order_id: str
    eta: str

def warehouse(state: State) -> dict:
    print("warehouse sees eta:", state["eta"])
    return {"eta": "2 days"}

def courier(state: State) -> dict:
    print("courier sees eta:", state["eta"])
    return {"eta": "tomorrow by 6 PM"}

builder = StateGraph(State)
builder.add_node("warehouse", warehouse)
builder.add_node("courier", courier)
builder.add_edge(START, "warehouse")
builder.add_edge("warehouse", "courier")
builder.add_edge("courier", END)

graph = builder.compile()
print(graph.invoke({"order_id": "OD-1042", "eta": "unknown"}))
```

Expected output:

```text
warehouse sees eta: unknown
courier sees eta: 2 days
{'order_id': 'OD-1042', 'eta': 'tomorrow by 6 PM'}
```

Notice that the courier node sees 2 days and not unknown. LangGraph applies the warehouse update before the courier node starts so every node in a chain always reads the latest state.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support ticket triage graph had a status field. Each node in the flow intake categorize and assign returned an updated status value and each new value simply replaced the previous one exactly the default behavior expected for a single current status.

---

## 6. Code Implementation

A graph showing default replacement behavior on a shared status field.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    ticket: str
    status: str

def intake(state: State) -> dict:
    return {"status": "received"}

def categorize(state: State) -> dict:
    return {"status": "categorized"}

def assign(state: State) -> dict:
    return {"status": "assigned"}

builder = StateGraph(State)
builder.add_node("intake", intake)
builder.add_node("categorize", categorize)
builder.add_node("assign", assign)
builder.add_edge(START, "intake")
builder.add_edge("intake", "categorize")
builder.add_edge("categorize", "assign")
builder.add_edge("assign", END)

graph = builder.compile()
print(graph.invoke({"ticket": "login failing", "status": "new"}))
```

Expected output:

```text
{'ticket': 'login failing', 'status': 'assigned'}
```

The ticket field never appears in any node's return value so it survives untouched. The status field is replaced three times and only assigned remains.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph applying the default replace-on-return update rule.
- TypedDict or Pydantic defining which fields exist and can be updated.
- Python dict return values the mechanism every node uses to signal a change.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Simple predictable default. A returned value always wins over the old one.
- Matches how a single current value like a status field should behave naturally.
- No extra configuration needed for fields that should just be replaced.

### 8.2 Limitations

- A list or dict field loses its earlier items if you forget that replacement is the default.
- Two nodes that run in parallel in the same step cannot both write a plain field. LangGraph raises InvalidUpdateError until you add a reducer.

### 8.3 Alternatives to consider

For any field that should accumulate values instead of replacing them use a reducer covered fully in the upcoming Reducers topic.

---

## 9. Best Practices

- Use plain replacement for fields representing one current value like status or a latest result.
- Watch for list or dict fields that need accumulation and add a reducer for those specifically.
- Test a multi-node graph by printing state after each node to confirm updates behave as expected.

---

## 10. Real Company Usage

Workflow graphs that track a single evolving value such as a ticket status or an order ETA rely on default replacement because only the latest value matters.

Conversational agents need the opposite. A chat history must keep every message so the LangGraph docs pair the messages field with the add_messages reducer instead of plain replacement.

Deciding upfront which fields replace and which fields accumulate is a sensible first step when designing any LangGraph state.

---

## 11. Hands-on Project

Here is a working graph demonstrating default replacement across a three-node status flow.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    ticket: str
    status: str
    history: str

def intake(state: State) -> dict:
    return {"status": "received", "history": state["history"] + " -> received"}

def categorize(state: State) -> dict:
    return {"status": "categorized", "history": state["history"] + " -> categorized"}

def assign(state: State) -> dict:
    return {"status": "assigned", "history": state["history"] + " -> assigned"}

builder = StateGraph(State)
builder.add_node("intake", intake)
builder.add_node("categorize", categorize)
builder.add_node("assign", assign)
builder.add_edge(START, "intake")
builder.add_edge("intake", "categorize")
builder.add_edge("categorize", "assign")
builder.add_edge("assign", END)

graph = builder.compile()
result = graph.invoke({"ticket": "login failing", "status": "new", "history": "start"})
print(result["status"])
print(result["history"])
```

Expected output:

```text
assigned
start -> received -> categorized -> assigned
```

Run this script and check both printed fields. Notice status only ever shows the last value while history shows every step since each node manually appended to the string before returning it.

---

## 12. Production Tips & Debugging

- If a field seems to lose earlier data check whether it needs a reducer instead of plain replacement.
- Remember a node can manually combine old and new values itself like the history field above without needing a reducer for simple cases.
- Log the returned dict from each node during development to see exactly what update is being applied.
- If you see InvalidUpdateError with the message Can receive only one value per step look for two parallel nodes writing the same plain field.

> **Common mistake**
> 
> Assuming a list field automatically grows across multiple nodes. Without a reducer each node's returned list fully replaces the previous one.

---

## 13. Summary

A state update is LangGraph merging a node's returned dict into the full state replacing each mentioned field by default.

- Fields not included in the returned dict are left completely untouched.
- Plain replacement fits a single current value well but not an accumulating field.
- The next topic State Merge looks even closer at exactly how this merge step is implemented.

