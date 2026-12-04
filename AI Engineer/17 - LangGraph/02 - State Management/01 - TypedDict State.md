# TypedDict State

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/typeddict-state

The Fundamentals module showed state only briefly. This module goes deeper and it starts with TypedDict. Every example so far has used a TypedDict to describe the state that flows through a graph.

TypedDict is the lightest of the three ways to define LangGraph state. The other two are Pydantic models and dataclasses and the next two topics cover them. A TypedDict describes the keys of a dict and the type of each value. At runtime the state is still a plain dict so there is no extra cost and also no runtime checking.

![TypedDict genuinely defining the state shape the default lightweight choice](../images/typeddict-state/1786063383360-930471553.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Sneha's team at a Bengaluru fintech kept agent state in a plain dict. One node wrote state["risk_score"] and another read state["riskscore"]. Nothing complained until a customer got a wrong answer. They moved the state to a TypedDict and turned on Pyright in their editor and in CI. The next time someone typed a wrong key the editor underlined it before the code was even saved. The runtime behaviour did not change at all because a TypedDict is still a dict when the code runs.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A plain dict says nothing about which keys exist or what type each value has. In a graph where five nodes read and write the same state that missing contract turns small typos into wrong answers in production. Teams need a cheap way to document the state shape and catch mistakes early.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A TypedDict gives the state a written contract. Editors and type checkers use it to catch wrong keys and wrong types before the code runs. LangGraph uses it to know which keys are state channels and which reducer each key uses. It does all this with zero runtime overhead.

---

## 2. Core Concepts

### 2.1 Defining fields with type hints

A TypedDict is a class that inherits from TypedDict and lists each key with a type hint such as query: str. Creating one with State(query="hi") returns an ordinary dict. You read fields with state["query"] and nodes return ordinary dicts of updates.

### 2.2 Static checking and not runtime validation

The type hints are read by tools such as mypy and Pyright and by your editor. They are not enforced when the program runs. If you pass {"query": 123} to invoke the graph accepts it and the number flows through every node. The next topic shows how Pydantic adds runtime checks when you need them.

### 2.3 Optional fields with NotRequired and total=False

By default every key in a TypedDict is required as far as a type checker is concerned. Wrap one key in NotRequired to mark just that key optional. Pass total=False to the class to mark every key optional. These settings guide the type checker only. LangGraph itself never insists that every key is present when you call invoke. Unset keys are simply missing until a node writes them.

### 2.4 Why TypedDict is the default choice

The LangGraph docs use TypedDict in most examples. It needs no extra library and it adds no runtime cost. It also supports Annotated fields that attach a reducer to a key. The Reducers topic later in this module explains those in depth and the hands-on project below gives you a first look.

| Approach | Runtime Cost | What Catches Mistakes |
|---|---|---|
| Plain dict | None | Nothing until something breaks |
| TypedDict | None | Type checker and editor before running |
| Pydantic model (next topic) | Validation when nodes receive state | Pydantic at runtime |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow for TypedDict state**
> 
> - Import TypedDict from the typing module.
> - Define a class that lists every state key with its type.
> - Wrap keys that are filled later in NotRequired or use total=False if most keys are optional.
> - Pass the class to StateGraph(State).
> - Run a type checker such as mypy or Pyright so the hints actually catch mistakes.

![A plain dict genuinely offering no field checking at all TypedDict genuinely offering real field name and type checking](../images/typeddict-state/1786063385343-666910613.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows total=False making every field optional. In a graph where different nodes fill different fields this matches how the state really grows. NotRequired gives you the same thing one key at a time and is usually clearer because the required keys stay required.

![total=False genuinely making every field optional](../images/typeddict-state/1786063386940-528449269.png)

### 4.2 TypedDict as the contract between nodes

Think of the TypedDict as the API between your nodes. Each node reads some keys and writes others. Keeping all keys in one class makes it easy to see who depends on what. When a field is renamed the type checker points at every node that still uses the old name.

---

## 5. Examples

### 5.1 A simple example

A TypedDict with two required fields. Creating it returns a plain dict.

```python
from typing import TypedDict

class TicketState(TypedDict):
    ticket_id: str
    priority: int

state = TicketState(ticket_id="T-101", priority=2)
print(type(state).__name__, state)
print(state["priority"])
print(TicketState.__required_keys__ == {"ticket_id", "priority"})
```

Output:

```text
dict {'ticket_id': 'T-101', 'priority': 2}
2
True
```

### 5.2 A slightly bigger example

Two ways to mark fields optional. NotRequired works on single keys and total=False works on the whole class. The class attributes __required_keys__ and __optional_keys__ show what a type checker will treat as required.

```python
from typing import TypedDict, NotRequired

class ResearchState(TypedDict):
    query: str
    search_results: NotRequired[str]
    summary: NotRequired[str]

class LooseState(TypedDict, total=False):
    query: str
    summary: str

print(sorted(ResearchState.__required_keys__), sorted(ResearchState.__optional_keys__))
print(sorted(LooseState.__required_keys__), sorted(LooseState.__optional_keys__))
```

Output:

```text
['query'] ['search_results', 'summary']
[] ['query', 'summary']
```

ResearchState keeps query required which is usually what you want. LooseState makes even query optional so a type checker would not warn if a caller forgot it.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A research assistant graph has a search node and a summarise node and a citations node. Only query is known when the graph starts. The state class keeps query required and wraps search_results and summary and citations in NotRequired. Pyright runs in CI and fails the build if any node reads a key that is not in the class.

---

## 6. Code Implementation

A two node graph using NotRequired for the fields that nodes fill in. The second invoke passes a number as the query to show that nothing checks types at runtime.

```python
from typing import TypedDict, NotRequired
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    query: str
    search_results: NotRequired[str]
    summary: NotRequired[str]

def search(state: State) -> dict:
    return {"search_results": f"Results for: {state['query']}"}

def summarize(state: State) -> dict:
    return {"summary": f"Summary of: {state['search_results']}"}

builder = StateGraph(State)
builder.add_node("search", search)
builder.add_node("summarize", summarize)
builder.add_edge(START, "search")
builder.add_edge("search", "summarize")
builder.add_edge("summarize", END)

graph = builder.compile()
print(graph.invoke({"query": "renewable energy trends"}))
print(graph.invoke({"query": 123}))
```

Output:

```text
{'query': 'renewable energy trends', 'search_results': 'Results for: renewable energy trends', 'summary': 'Summary of: Results for: renewable energy trends'}
{'query': 123, 'search_results': 'Results for: 123', 'summary': 'Summary of: Results for: 123'}
```

The number 123 passed straight through. A type checker would flag a call like that in your own code but data that arrives from a user or an API is never checked by TypedDict.

---

## 7. Libraries & Ecosystem

- typing.TypedDict and typing.NotRequired come from the Python standard library. NotRequired needs Python 3.11 or newer or typing_extensions on older versions.
- mypy and Pyright are static type checkers that read TypedDict hints. Most editors run one of them in the background.
- StateGraph(State) accepts a TypedDict directly as its state schema.
- typing.Annotated attaches a reducer to a key. The Reducers topic in this module covers it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Zero runtime overhead because the state stays a plain dict.
- Editors and type checkers catch wrong keys and wrong types before the code runs.
- NotRequired and total=False describe state that fills in step by step.
- It is the style used in most LangGraph documentation so examples are easy to follow.

### 8.2 Limitations

- No runtime validation. Wrong types from users or APIs pass straight through.
- No default values. A missing key is just missing so nodes must handle that.
- The hints help only if a type checker actually runs in your editor or CI.

### 8.3 Alternatives to consider

When state comes from untrusted input and must be checked at runtime use a Pydantic model as covered in the next topic. When you want default values and attribute access without a dependency use a dataclass as covered in the topic after that.

---

## 9. Best Practices

- Use TypedDict as the default state style unless you have a clear reason for another.
- Prefer NotRequired on specific keys over total=False on the whole class so the truly required keys stay visible.
- Run mypy or Pyright in CI so the type hints actually protect you.
- Read optional keys with state.get("key") in nodes that may run before the key is set.

---

## 10. Real Company Usage

The LangGraph documentation defines state with TypedDict in most of its examples. The built in MessagesState class is itself a TypedDict.

Python teams that already run mypy or Pyright get type checking of their graph state for free once the state is a TypedDict.

Projects that need runtime validation often keep TypedDict for internal state and validate user input with Pydantic at the API boundary before it reaches the graph.

---

## 11. Hands-on Project

Build a small research graph whose state mixes three kinds of fields. query is a normal required field. notes uses Annotated with operator.add so each node's list is appended instead of replacing the old one. summary is NotRequired because only the last node writes it.

```python
import operator
from typing import Annotated, NotRequired, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    query: str
    attempts: int
    notes: Annotated[list[str], operator.add]
    summary: NotRequired[str]

def search(state: State) -> dict:
    return {"notes": [f"searched {state['query']}"], "attempts": state["attempts"] + 1}

def summarize(state: State) -> dict:
    return {"notes": ["summarised"], "summary": " | ".join(state["notes"])}

builder = StateGraph(State)
builder.add_node("search", search)
builder.add_node("summarize", summarize)
builder.add_edge(START, "search")
builder.add_edge("search", "summarize")
builder.add_edge("summarize", END)

graph = builder.compile()
result = graph.invoke({"query": "UPI fraud patterns", "attempts": 0, "notes": []})
for key, value in result.items():
    print(f"{key}: {value}")
```

Output:

```text
query: UPI fraud patterns
attempts: 1
notes: ['searched UPI fraud patterns', 'summarised']
summary: searched UPI fraud patterns
```

notes collected entries from both nodes because of its reducer. summary holds only the first note because summarize read notes before its own update was added. Try removing the Annotated wrapper and run again. notes will then hold only ["summarised"] because the second update replaced the first.

---

## 12. Production Tips & Debugging

- If a key typo reached production check that a type checker really runs in CI and that nodes are annotated with the State type.
- If a node raises KeyError the key was never set. Either pass it to invoke or read it with state.get.
- If bad data from users keeps causing errors deep in the graph validate it at the API boundary or switch that state to Pydantic.
- Keep the state class small and specific. Split unrelated data into separate keys with clear names.

> **Common mistake**
> 
> Assuming TypedDict validates data at runtime because it has type hints. It does not. A wrong type passed to invoke flows through the graph without any error.

---

## 13. Summary

TypedDict defines the state shape with type hints. Type checkers use it to catch mistakes before the code runs while the state stays a plain dict at runtime.

- NotRequired marks single keys optional and total=False marks every key optional. Both affect type checkers only.
- Annotated fields attach reducers that control how updates are merged.
- The next topic covers Pydantic State which adds runtime validation.

