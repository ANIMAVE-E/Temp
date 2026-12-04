# Append vs Replace

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/append-vs-replace

Reducers covered how to make a field accumulate instead of replace. This topic is about the decision itself when a field should append and when it should replace since picking wrong for a given field causes two very different kinds of bugs.

Most state fields fit naturally into one of these two behaviors. A message history should append. A current status should replace. Mixing them up either loses history that mattered or keeps growing a field that should only ever hold one current value.

![Choosing between append keeping full history and replace keeping only the latest value](../images/append-vs-replace/1786063842784-568550526.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an order tracking graph accidentally put operator.add on the order status field which was a plain string. Instead of showing just shipped the field became placedpackedshipped because operator.add joins two strings end to end. Their frontend status badge broke on the first real order.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Picking append when replace was needed leaves a field growing forever cluttering data that should show only the current value. Picking replace when append was needed silently loses history that mattered.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A clear rule for choosing append versus replace per field prevents both kinds of mistakes before they reach production.

---

## 2. Core Concepts

### 2.1 Ask whether old data still matters

The core question for any field: once a new value arrives does the previous value still matter? If yes append. If no replace.

### 2.2 Message history is the classic append case

A conversation needs every prior message to still be visible. That is why message fields always use an append reducer. In LangGraph chat graphs this is usually add_messages which appends new messages and updates a message that has the same id. For a plain list of strings operator.add is enough.

### 2.3 Status and current-value fields are the classic replace case

A status field a current step name or a latest search result only ever needs to show the newest value. Older values genuinely stop mattering.

### 2.4 One state object can mix both freely

Nothing stops a single state definition from having some fields append and others replace. Each field's behavior is decided independently.

| Field Example | Recommended Behavior |
|---|---|
| messages | Append using add_messages |
| status | Replace the default |
| search_results (latest only) | Replace the default |
| findings from multiple agents | Append using operator.add |
| recent_events | Capped append using a custom reducer |

### 2.5 Resetting an append field with Overwrite

An append field sometimes needs a fresh start for example after a long scratchpad is summarised. Returning a new list would just be appended. LangGraph provides Overwrite in langgraph.types for this. Wrapping a value in Overwrite tells LangGraph to skip the reducer and replace the field for that one update.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import Overwrite

class State(TypedDict):
    draft_notes: Annotated[list[str], operator.add]

def collect(state: State) -> dict:
    return {"draft_notes": ["note one", "note two"]}

def start_fresh(state: State) -> dict:
    return {"draft_notes": Overwrite(["clean summary"])}

builder = StateGraph(State)
builder.add_node("collect", collect)
builder.add_node("start_fresh", start_fresh)
builder.add_edge(START, "collect")
builder.add_edge("collect", "start_fresh")
builder.add_edge("start_fresh", END)

graph = builder.compile()
print(graph.invoke({"draft_notes": []}))
```

Expected output:

```text
{'draft_notes': ['clean summary']}
```

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deciding append versus replace**
> 
> - List every field in your state definition.
> - For each field ask if old values still matter once a new one arrives.
> - If yes mark it Annotated with a reducer like operator.add.
> - If no leave it as a plain field using the default replace behavior.

![Deciding per field does old data still matter choosing append with a reducer or plain replace](../images/append-vs-replace/1786063844788-290968567.png)

---

## 4. Architecture & System Design

### 4.1 A state mixing both behaviors

A single state object commonly has a messages field using append sitting right beside a status field using plain replace each behaving independently.

![One state object with a messages field using append and a status field using replace](../images/append-vs-replace/1786063846358-698279072.png)

---

## 5. Examples

### 5.1 A simple example

This is the bug from the story. The status field is a string with operator.add so each new value is glued onto the old one instead of replacing it.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    status: Annotated[str, operator.add]

def pack(state: State) -> dict:
    return {"status": "packed"}

def ship(state: State) -> dict:
    return {"status": "shipped"}

builder = StateGraph(State)
builder.add_node("pack", pack)
builder.add_node("ship", ship)
builder.add_edge(START, "pack")
builder.add_edge("pack", "ship")
builder.add_edge("ship", END)

graph = builder.compile()
print(graph.invoke({"status": "placed"}))
```

Expected output:

```text
{'status': 'placedpackedshipped'}
```

Removing the Annotated wrapper and writing status: str fixes it. The same graph then prints {'status': 'shipped'}. The correct side by side version with one append field and one replace field is the code in section 6.

### 5.2 A slightly bigger example

Sometimes the honest answer is both. You want history but only the recent part of it. A small custom reducer can append and then keep only the last few items so the field never grows without bound.

```python
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

def keep_last_three(old: list, new: list) -> list:
    return (old + new)[-3:]

class State(TypedDict):
    recent_events: Annotated[list[str], keep_last_three]

def make_node(event: str):
    def node(state: State) -> dict:
        return {"recent_events": [event]}
    return node

builder = StateGraph(State)
steps = ["login", "search", "add_to_cart", "apply_coupon", "pay"]
for step in steps:
    builder.add_node(step, make_node(step))
builder.add_edge(START, steps[0])
for first, second in zip(steps, steps[1:]):
    builder.add_edge(first, second)
builder.add_edge(steps[-1], END)

graph = builder.compile()
print(graph.invoke({"recent_events": []}))
```

Expected output:

```text
{'recent_events': ['add_to_cart', 'apply_coupon', 'pay']}
```

Five nodes each appended one event but only the last three survive. This is the capped append pattern that section 8.3 recommends for long running graphs.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support graph used append for its conversation transcript field since the full exchange needed to stay visible and replace for its current-agent-assigned field since only the latest assignment ever mattered for routing.

---

## 6. Code Implementation

A state mixing an append field and a replace field in the same graph.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    messages: Annotated[list, operator.add]
    status: str

def node_one(state: State) -> dict:
    return {"messages": ["Ticket received"], "status": "received"}

def node_two(state: State) -> dict:
    return {"messages": ["Ticket categorized"], "status": "categorized"}

builder = StateGraph(State)
builder.add_node("node_one", node_one)
builder.add_node("node_two", node_two)
builder.add_edge(START, "node_one")
builder.add_edge("node_one", "node_two")
builder.add_edge("node_two", END)

graph = builder.compile()
result = graph.invoke({"messages": [], "status": "new"})
print(result["messages"])
print(result["status"])
```

Expected output:

```text
['Ticket received', 'Ticket categorized']
categorized
```

---

## 7. Libraries & Ecosystem

- operator.add the standard choice for appending to a plain list.
- add_messages from langgraph.graph.message the append reducer built for chat messages.
- Overwrite from langgraph.types for resetting an append field in one update.
- typing.Annotated marking exactly which fields opt into append behavior.
- LangGraph StateGraph applying each field's chosen behavior automatically during merge.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A clear per-field rule prevents both silent data loss and unwanted unbounded growth.
- Mixing append and replace fields freely fits how most real graphs naturally need to behave.
- The decision is made once per field at state definition time not scattered across every node.

### 8.2 Limitations

- An append field with no cleanup grows forever across a very long-running graph.
- Choosing wrong for a field is often not obvious until the graph runs with real data.

### 8.3 Alternatives to consider

For an append field that genuinely must not grow unbounded a custom reducer covered in the previous topic can cap or trim the list instead of using plain operator.add.

---

## 9. Best Practices

- Decide append versus replace explicitly for every field while designing the state not after a bug appears.
- Default to replace unless a field has a clear reason to accumulate.
- Review append fields periodically in a long-running graph to check for unbounded growth.

---

## 10. Real Company Usage

Conversational and multi-agent graphs in the LangGraph docs use append for history fields such as messages and replace for current value fields such as the next agent to run.

When reviewing a new state schema it helps to walk through each field and ask the append or replace question before writing any node code.

Long running chat agents trim or summarise their message history so the prompt does not keep growing. LangChain ships trim_messages for this and the capped reducer in 5.2 is the same idea in its simplest form.

---

## 11. Hands-on Project

Here is a working three-node graph confirming append and replace behavior side by side.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    messages: Annotated[list, operator.add]
    status: str

def intake(state: State) -> dict:
    return {"messages": ["Ticket received"], "status": "received"}

def categorize(state: State) -> dict:
    return {"messages": ["Ticket categorized as billing"], "status": "categorized"}

def assign(state: State) -> dict:
    return {"messages": ["Ticket assigned to agent"], "status": "assigned"}

builder = StateGraph(State)
builder.add_node("intake", intake)
builder.add_node("categorize", categorize)
builder.add_node("assign", assign)
builder.add_edge(START, "intake")
builder.add_edge("intake", "categorize")
builder.add_edge("categorize", "assign")
builder.add_edge("assign", END)

graph = builder.compile()
result = graph.invoke({"messages": [], "status": "new"})
print("Full history:", result["messages"])
print("Current status only:", result["status"])
```

Expected output:

```text
Full history: ['Ticket received', 'Ticket categorized as billing', 'Ticket assigned to agent']
Current status only: assigned
```

Run this script and compare the two printed lines. Messages shows all three steps since it appends. Status shows only assigned the final value since it replaces.

---

## 12. Production Tips & Debugging

- If a field is growing when it should hold only the latest value remove its reducer and let it fall back to plain replace.
- If a field is losing history it should keep add operator.add or a custom reducer.
- Revisit the append versus replace decision whenever a field's real-world usage pattern changes.

> **Common mistake**
> 
> Applying operator.add to every list-typed field out of habit even ones that should only ever hold the latest value like a single most-recent search result wrapped in a list.

---

## 13. Summary

Choosing append versus replace per field comes down to one question: does old data still matter once new data arrives.

- Message history and multi-contributor findings typically need append.
- Status and single-current-value fields typically need replace the default.
- The next topic Immutable State looks at why nodes should return updates instead of changing the state object they receive.

