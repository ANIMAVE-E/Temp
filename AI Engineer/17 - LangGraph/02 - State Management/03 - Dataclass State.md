# Dataclass State

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/dataclass-state

TypedDict gives static type checking with plain dict access. Pydantic adds runtime validation. A Python dataclass sits in between. Nodes read state with dot notation such as state.query and fields can have default values. Type checkers read its hints just as they read a TypedDict. It does not validate anything at runtime unless you add your own check.

This makes a dataclass a good fit for simple and low risk state where state["field"] feels clunky but full Pydantic validation feels like more than you need. It also comes with the Python standard library so there is nothing extra to install.

![A Python dataclass lightweight state with dot notation but no validation by default](../images/dataclass-state/1786063589710-773721605.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Karan built an internal on call helper at his company. With TypedDict his nodes were full of state["service_name"] and state["time_window"] and he kept writing state.get("retries", 0) because some callers left retries out. He switched the state to a dataclass with retries: int = 0. Nodes now read state.service_name and state.retries and the default handled the missing value. Behaviour stayed the same and the code became shorter and easier to read.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Dictionary key access reads awkwardly for teams used to normal Python objects. TypedDict also has no default values so every node must handle missing keys itself. For a small internal tool full Pydantic validation is more ceremony than the risk justifies.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A dataclass gives clean attribute access and real default values with no extra dependency. Knowing its limits matters just as much. It validates nothing and the graph still returns a plain dict. Assigning to a field inside a node does not update the state.

---

## 2. Core Concepts

### 2.1 The dataclass decorator

The @dataclass decorator from the standard library dataclasses module reads the typed class attributes and generates an __init__ method and a readable __repr__. Fields with a value after the equals sign get that value as a default. Fields without one are required.

### 2.2 Dot notation and default values

When the state schema is a dataclass LangGraph builds an instance from the current state before each node runs. The node reads state.query instead of state["query"]. A field the input left out gets its default inside the node. A list or dict default must use field(default_factory=list) so that instances do not share one list.

### 2.3 No built in validation

A plain dataclass does not check types or ranges at runtime. State(query=42) is accepted even though query is annotated as str. A missing required field does fail because __init__ needs it but the error is a TypeError raised when a node is about to run. For light checks you can add a __post_init__ method that raises ValueError.

### 2.4 Nodes return updates and the result is a dict

Nodes return a dict of changed fields exactly as with TypedDict. Assigning state.result = "x" inside a node changes only that node's copy and the change is lost. invoke returns a plain dict and not a dataclass instance. If you pass a dataclass instance to invoke every field including defaults ends up in the result. If you pass a dict only the keys you passed and the keys nodes wrote appear.

| State Type | Access Style | Defaults | Runtime Validation |
|---|---|---|---|
| TypedDict | state["key"] | No | None |
| Dataclass | state.key | Yes | None unless you add __post_init__ |
| Pydantic | state.key | Yes | Yes with Field constraints |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow for dataclass state**
> 
> - Import dataclass and field from the dataclasses module.
> - Define a class with typed attributes and decorate it with @dataclass.
> - Give defaults to fields that callers may leave out and use default_factory for lists and dicts.
> - Pass the class to StateGraph(State).
> - Write nodes that read attributes and return a dict of changed fields.
> - Add a __post_init__ check for any rule that must hold.

![Choosing between TypedDict Pydantic and dataclass state based on validation and access style needs](../images/dataclass-state/1786063591635-251116315.png)

---

## 4. Architecture & System Design

### 4.1 Attribute access pattern

Reading state.query inside a node is plain attribute access. Under the hood the graph still stores each field as a separate channel. LangGraph creates a new dataclass instance from those channels for every node run. That is why defaults appear inside nodes and why assigning to an attribute never reaches the stored state.

![Reading state as a plain attribute dot notation not a dictionary key](../images/dataclass-state/1786063593388-455529803.png)

### 4.2 Choosing between the three styles

Pick by two questions. Does the state come from untrusted input that must be checked at runtime? Then use Pydantic. Do you want defaults and attribute access without a dependency? Then use a dataclass. Otherwise TypedDict is the simplest and the most common choice in LangGraph examples.

---

## 5. Examples

### 5.1 A simple example

A dataclass with one required field and two defaults. The last two lines show that a wrong type is accepted.

```python
from dataclasses import dataclass, field

@dataclass
class State:
    query: str
    result: str = ""
    tags: list[str] = field(default_factory=list)

state = State(query="check server status")
print(state)
print(state.query, repr(state.result), state.tags)

wrong = State(query=42)
print(type(wrong.query).__name__)
```

Output:

```text
State(query='check server status', result='', tags=[])
check server status '' []
int
```

### 5.2 A slightly bigger example

This example compares two nodes. One assigns to an attribute and the other returns an update. Only the returned update reaches the state.

```python
from dataclasses import dataclass
from langgraph.graph import StateGraph, START, END

@dataclass
class State:
    query: str
    result: str = ""

def wrong_way(state: State) -> dict:
    state.result = "set by assignment"
    return {}

def right_way(state: State) -> dict:
    return {"result": "set by returning an update"}

for node in (wrong_way, right_way):
    builder = StateGraph(State)
    builder.add_node("node", node)
    builder.add_edge(START, "node")
    builder.add_edge("node", END)
    print(node.__name__, "->", builder.compile().invoke({"query": "x"}))
```

Output:

```text
wrong_way -> {'query': 'x'}
right_way -> {'query': 'x', 'result': 'set by returning an update'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal documentation search tool runs on trusted input from the company's own chat bot. The team uses dataclass state with defaults for top_k and language and a __post_init__ check that top_k is at least 1. They accept that types are not checked at runtime because the only caller is code they control and their type checker covers it.

---

## 6. Code Implementation

A one node graph invoked four ways. A dataclass instance and a dict both work as input. A wrong type passes through. A missing required field fails with a TypeError before the node runs.

```python
from dataclasses import dataclass
from langgraph.graph import StateGraph, START, END

@dataclass
class State:
    query: str
    result: str = ""

def process(state: State) -> dict:
    print("node got", type(state).__name__, state.query)
    return {"result": f"Processed: {state.query}"}

builder = StateGraph(State)
builder.add_node("process", process)
builder.add_edge(START, "process")
builder.add_edge("process", END)
graph = builder.compile()

print(graph.invoke(State(query="check server status")))
print(graph.invoke({"query": "disk usage"}))
print(graph.invoke({"query": 42}))

try:
    graph.invoke({})
except TypeError as e:
    print("TypeError:", e)
```

Output:

```text
node got State check server status
{'query': 'check server status', 'result': 'Processed: check server status'}
node got State disk usage
{'query': 'disk usage', 'result': 'Processed: disk usage'}
node got State 42
{'query': 42, 'result': 'Processed: 42'}
TypeError: State.__init__() missing 1 required positional argument: 'query'
```

The node always receives a State instance but invoke always returns a dict. The integer 42 reached the node with no complaint.

---

## 7. Libraries & Ecosystem

- dataclasses is part of the Python standard library and needs no install. It provides dataclass and field.
- StateGraph accepts a dataclass directly as its state schema.
- mypy and Pyright check dataclass field types statically just as they do for TypedDict.
- Pydantic from the previous topic is the upgrade path when you need runtime validation.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Clean dot notation access that reads like ordinary Python objects.
- Real default values so nodes do not need state.get with a fallback.
- No extra dependency and very low overhead compared with Pydantic.
- __post_init__ allows a few light checks without a full validation library.

### 8.2 Limitations

- No runtime type validation. Wrong types pass through silently.
- invoke returns a dict and not a dataclass so callers use result["key"] anyway.
- Assigning to attributes inside a node does nothing to the stored state which confuses beginners.
- A mutable default written as a plain list is an error. You must use default_factory.

### 8.3 Alternatives to consider

When state needs real validation go back to Pydantic from the previous topic. When you do not need defaults or attribute access TypedDict is simpler and matches most LangGraph examples.

---

## 9. Best Practices

- Use dataclass state for simple and low risk graphs where clean syntax and defaults help.
- Always return updates from nodes. Never assign to state attributes.
- Use field(default_factory=list) for list and dict fields.
- Add a __post_init__ check for the one or two rules that really matter.
- Switch to Pydantic once untrusted input reaches the graph.

---

## 10. Real Company Usage

The LangGraph documentation lists TypedDict and dataclass and Pydantic as the supported ways to define a state schema. It points to dataclasses when you want default values.

Teams that already model their data with dataclasses elsewhere in a Python codebase find dataclass state a natural fit with nothing new to learn.

User facing systems that receive untrusted input more often choose Pydantic and trade a little speed for runtime safety.

---

## 11. Hands-on Project

Build a two node search graph with dataclass state. top_k has a default and a __post_init__ check. results uses default_factory. The second invoke breaks the check on purpose.

```python
from dataclasses import dataclass, field
from langgraph.graph import StateGraph, START, END

@dataclass
class State:
    query: str
    top_k: int = 3
    results: list[str] = field(default_factory=list)
    summary: str = ""

    def __post_init__(self):
        if self.top_k < 1:
            raise ValueError("top_k must be at least 1")

def search(state: State) -> dict:
    hits = [f"{state.query} doc {i}" for i in range(1, state.top_k + 1)]
    return {"results": hits}

def summarize(state: State) -> dict:
    return {"summary": f"{len(state.results)} docs found for {state.query}"}

builder = StateGraph(State)
builder.add_node("search", search)
builder.add_node("summarize", summarize)
builder.add_edge(START, "search")
builder.add_edge("search", "summarize")
builder.add_edge("summarize", END)
graph = builder.compile()

final_state = graph.invoke(State(query="kafka consumer lag", top_k=2))
print(final_state)

try:
    graph.invoke({"query": "kafka consumer lag", "top_k": 0})
except ValueError as e:
    print("ValueError:", e)
```

Output:

```text
{'query': 'kafka consumer lag', 'top_k': 2, 'results': ['kafka consumer lag doc 1', 'kafka consumer lag doc 2'], 'summary': '2 docs found for kafka consumer lag'}
ValueError: top_k must be at least 1
```

Because the input was a State instance every field appears in the result. Now pass a dict with only query and compare the result. top_k is missing from the output even though search used the default of 3 inside the node.

---

## 12. Production Tips & Debugging

- If a field holds a wrong type that is expected with dataclasses. Add a __post_init__ check or move to Pydantic.
- If a change made in a node disappears check whether the node assigned to an attribute instead of returning an update.
- If a default value is missing from the result remember that defaults live only inside nodes when the input is a dict.
- If Python raises a ValueError about a mutable default for a list field switch it to field(default_factory=list).

> **Common mistake**
> 
> Assuming a dataclass validates types because it has type hints. It does not. A caller can pass a completely wrong type and nothing stops it at runtime.

---

## 13. Summary

A dataclass state gives clean dot notation and real defaults with almost no runtime cost but with no validation.

- Nodes receive a dataclass instance but must return a dict of updates. invoke returns a dict.
- It suits simple and low risk graphs. Use Pydantic when input is untrusted.
- The next topic covers Shared State and how every node reads and writes the same state.

