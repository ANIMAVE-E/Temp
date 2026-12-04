# Simple Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/simple-node

Module 1 already introduced nodes briefly as one of the two building blocks of a graph alongside edges. This module goes deeper starting here with the simplest possible node a plain Python function taking state and returning a partial update.

There is genuinely nothing exotic about a LangGraph node at its core. It is a function. LangGraph calls it with the current state and expects a dict back with whatever fields changed exactly the pattern used throughout the State Management module.

![State going into a plain Python function a partial update coming back out](../images/simple-node/1786064079200-738334216.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer new to LangGraph expected nodes to need some special base class or decorator. Writing the first node as just a plain function def my_node(state): return {...} worked immediately with no extra ceremony.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A framework requiring heavy boilerplate for the simplest unit of work slows down development and adds unnecessary friction for a straightforward step in a workflow.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A simple node just a plain function keeps the barrier to adding a new step in a graph as low as possible.

---

## 2. Core Concepts

### 2.1 A node is a plain function

Any regular Python function taking a state argument and returning a dict qualifies as a valid LangGraph node no special inheritance or decorator needed.

### 2.2 Registering a node with a name

builder.add_node takes a string name and a function reference connecting them so edges can refer to that node by name later. If you pass only the function as in builder.add_node(greet) LangGraph uses the function's own name greet as the node name. Each name must be unique in a graph. Adding the same name twice raises ValueError with the message Node `step` already present.

### 2.3 Keep a node focused on one job

A well-designed node does one clear thing like formatting text or calling one function rather than several unrelated tasks bundled together.

### 2.4 A node can be reused across graphs

Since a node is just a plain function it can be imported and reused in more than one graph exactly like any other Python function.

| Node Property | Requirement |
|---|---|
| Input | The current state |
| Output | A dict with the fields that changed |
| Base class needed | None a plain function works |

### 2.5 An optional second argument for settings

A node usually takes only state. It can also take a second parameter named config typed as RunnableConfig. LangGraph then passes the run settings in that argument. This is useful for values that are not part of the data such as a limit or a user id that the caller sets per run. Later topics also use a runtime argument for the same kind of job. Both are optional and a plain one argument function is still the normal case.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing a simple node**
> 
> - Write a plain Python function taking one argument the state.
> - Inside the function read whatever fields you need.
> - Compute a result and return it as a small dict.
> - Register the function with builder.add_node giving it a name string.

![Registering a node a name string paired with a function reference](../images/simple-node/1786064081254-252122232.png)

---

## 4. Architecture & System Design

### 4.1 One node one job

Keeping each node focused on a single responsibility makes it easier to test in isolation and easier to reuse across different graphs.

![A node with one clear job easy to test and easy to reuse](../images/simple-node/1786064082857-448658771.png)

---

## 5. Examples

### 5.1 A simple example

The smallest possible node. Because it is a plain function you can call it directly to test it and then register it with the single argument form of add_node.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    greeting: str

def greet(state: State) -> dict:
    return {"greeting": f"Namaste {state['name']}"}

print(greet({"name": "Kabir", "greeting": ""}))

builder = StateGraph(State)
builder.add_node(greet)
builder.add_edge(START, "greet")
builder.add_edge("greet", END)

graph = builder.compile()
print(graph.invoke({"name": "Kabir", "greeting": ""}))
```

Expected output:

```text
{'greeting': 'Namaste Kabir'}
{'name': 'Kabir', 'greeting': 'Namaste Kabir'}
```

The first line is the node called by hand. It returns only the changed field. The second line is the full state after LangGraph merged that update.

### 5.2 A slightly bigger example

A node doing light text processing by uppercasing a field and returning the result. This is the code in section 6 below.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content moderation graph had a simple node just checking text length against a limit and setting a flag field. No LLM call no external service just a plain function doing a plain check exactly the right scope for a simple node.

Here is that moderation check as a simple node. The character limit comes from config so the same node can run with different limits.

```python
from typing import TypedDict
from langchain_core.runnables import RunnableConfig
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    comment: str
    too_long: bool

def check_length(state: State, config: RunnableConfig) -> dict:
    limit = config["configurable"].get("max_chars", 50)
    return {"too_long": len(state["comment"]) > limit}

builder = StateGraph(State)
builder.add_node(check_length)
builder.add_edge(START, "check_length")
builder.add_edge("check_length", END)

graph = builder.compile()
comment = {"comment": "Great course. The LangGraph module finally made state click for me.", "too_long": False}
print(graph.invoke(comment)["too_long"])
print(graph.invoke(comment, {"configurable": {"max_chars": 100}})["too_long"])
```

Expected output:

```text
True
False
```

The comment has 67 characters. With the default limit of 50 it is flagged. With max_chars set to 100 for that run it passes.

---

## 6. Code Implementation

A simple node performing light text processing standing alone as a single-node graph.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    processed: str

def uppercase_node(state: State) -> dict:
    return {"processed": state["text"].upper()}

builder = StateGraph(State)
builder.add_node("uppercase_node", uppercase_node)
builder.add_edge(START, "uppercase_node")
builder.add_edge("uppercase_node", END)

graph = builder.compile()
result = graph.invoke({"text": "hello world", "processed": ""})
print(result["processed"])
```

Expected output:

```text
HELLO WORLD
```

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph providing add_node to register any plain function.
- TypedDict Pydantic or dataclass defining the state a node receives and returns.
- Standard Python no extra library needed just to write a basic node function.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No boilerplate. Any plain function with the right signature works as a node.
- Easy to test in isolation just call the function directly with a sample state dict.
- Easy to reuse across multiple graphs since it is ordinary Python code.

### 8.2 Limitations

- A node doing too many unrelated things becomes hard to test and hard to reuse.
- A plain node offers no built-in error handling. That is covered separately in the Error Handling Node topic later in this module.

### 8.3 Alternatives to consider

For a node calling an LLM a tool or needing async support the more specialized node types covered later in this module LLM Node Tool Node and Async Node build on this same simple foundation.

---

## 9. Best Practices

- Keep each node focused on one clear responsibility.
- Name a node clearly describing what it does since that name appears in every edge referencing it.
- Test a node function directly with a sample state dict before wiring it into a full graph.

---

## 10. Real Company Usage

Even agent graphs that call an LLM have plenty of simple nodes around those calls such as cleaning input parsing output checking limits and formatting a final answer.

A practical way to prototype a new graph is to write every node as a simple function that returns fake data then swap in real LLM or tool calls one node at a time.

Because each node is a plain function it can be unit tested with pytest by passing a sample state dict and checking the returned dict without compiling the graph.

---

## 11. Hands-on Project

Here is a working two-node graph each node a simple focused function.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    word_count: int
    processed: str

def count_words(state: State) -> dict:
    return {"word_count": len(state["text"].split())}

def format_result(state: State) -> dict:
    return {"processed": f"{state['text']} ({state['word_count']} words)"}

builder = StateGraph(State)
builder.add_node("count_words", count_words)
builder.add_node("format_result", format_result)
builder.add_edge(START, "count_words")
builder.add_edge("count_words", "format_result")
builder.add_edge("format_result", END)

graph = builder.compile()
result = graph.invoke({"text": "LangGraph makes building agents simpler", "word_count": 0, "processed": ""})
print(result["processed"])
```

Expected output:

```text
LangGraph makes building agents simpler (5 words)
```

Run this script and check the printed result. Both count_words and format_result are plain focused functions each doing exactly one job chained together into a working two-step graph.

---

## 12. Production Tips & Debugging

- Test a node function on its own first calling it directly with a sample dict before adding it to a graph.
- If a node feels hard to name clearly it might be doing more than one job and could be worth splitting.
- Keep node functions small enough to read in a few seconds aiding both debugging and code review.

> **Common mistake**
> 
> Cramming several unrelated steps into one node function instead of splitting them into separate focused nodes connected by edges. This makes both testing and debugging significantly harder.

---

## 13. Summary

A simple node is just a plain Python function taking state and returning a partial update with no special base class or decorator required.

- Register it with builder.add_node giving it a clear descriptive name.
- Keep each node focused on one job for easier testing and reuse.
- The next topic LLM Node covers the specific pattern for a node that calls a language model.

