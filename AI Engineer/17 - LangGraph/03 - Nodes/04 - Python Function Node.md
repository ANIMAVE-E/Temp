# Python Function Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/python-function-node

LLM nodes call a model. Tool nodes run a function the model asked for. A Python function node is neither. It is plain ordinary computation. There is no model and no tool. It is just Python logic working directly on state.

This is the most common kind of node in most real graphs even ones built around an LLM. Validating input and formatting a result and filtering a list and computing a score need no model call. These are exactly the plain functions the Simple Node topic introduced. Here we look at them as their own category and learn when to choose them.

![State going into plain computation no model no tool involved state coming back out](../images/python-function-node/1786064235395-847976394.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a document processing graph counted their nodes after finishing the design. Out of eight nodes only two called a model. The other six were plain Python function nodes handling validation and cleanup and formatting. They did most of the actual work.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Sending every small computation through a language model would be slow and expensive. It would also be unreliable for tasks that a plain function already handles perfectly.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing which steps need a model and which are plain computation keeps a graph fast and cheap and predictable.

---

## 2. Core Concepts

### 2.1 Not every node needs intelligence

A model call is for judgement or for understanding and generating language. A large share of real work such as checking a field or formatting text needs none of that.

### 2.2 Fast cheap and predictable

A plain Python function node runs in microseconds. It costs nothing beyond compute. It always gives the same output for the same input which a model call does not.

### 2.3 Common categories of Python function nodes

Validation and formatting and filtering and aggregation and simple business rules are all typical jobs for a plain Python function node.

### 2.4 Mixing function nodes with model nodes freely

A well designed graph places plain function nodes and model or tool nodes exactly where each is needed. No step uses a model unless it truly needs one.

| Task | Right Node Type |
|---|---|
| Checking if a field is empty | Python function node |
| Generating a natural language reply | LLM node |
| Formatting a date string | Python function node |
| Deciding which tool to call | LLM node |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deciding when to use a Python function node**
> 
> - Ask whether this step needs language understanding or generation.
> - If it does not write it as a plain Python function.
> - Register it with add_node exactly like any other node.
> - Keep LLM and tool nodes for the steps that truly need them.

![A graph's nodes some calling a model some calling a tool many just plain computation](../images/python-function-node/1786064237350-916894623.png)

---

## 4. Architecture & System Design

### 4.1 Common function node categories

Validation and formatting and filtering are three of the most common jobs handled entirely by plain Python function nodes in real graphs.

![Common Python function node categories validation formatting filtering](../images/python-function-node/1786064239028-396222513.png)

---

## 5. Examples

### 5.1 A simple example

A validation node that lists which required fields are empty. No model is involved.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    customer_name: str
    phone: str
    missing_fields: list

def check_required(state: State) -> dict:
    missing = [field for field in ("customer_name", "phone") if not state[field].strip()]
    return {"missing_fields": missing}

builder = StateGraph(State)
builder.add_node("check_required", check_required)
builder.add_edge(START, "check_required")
builder.add_edge("check_required", END)

graph = builder.compile()
print(graph.invoke({"customer_name": "Asha", "phone": "", "missing_fields": []}))
```

```text
{'customer_name': 'Asha', 'phone': '', 'missing_fields': ['phone']}
```

### 5.2 A slightly bigger example

A formatting node that cleans two text fields and combines them with a number into one display string.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    city: str
    order_total: float
    display: str

def format_display(state: State) -> dict:
    name = state["name"].strip().title()
    city = state["city"].strip().title()
    return {"display": f"{name} from {city} ordered items worth Rs {state['order_total']:.2f}"}

builder = StateGraph(State)
builder.add_node("format_display", format_display)
builder.add_edge(START, "format_display")
builder.add_edge("format_display", END)

graph = builder.compile()
result = graph.invoke({"name": "  ravi kumar ", "city": "indore", "order_total": 1249.5, "display": ""})
print(result["display"])
```

```text
Ravi Kumar from Indore ordered items worth Rs 1249.50
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An order processing graph had a Python function node that checked whether an order total crossed a threshold. It set a flag that a conditional edge used later. The whole decision was plain arithmetic and comparison with no model call.

---

## 6. Code Implementation

A plain validation node checking an email field before the rest of the graph runs. This is a deliberately simple check. It is not a full email validator.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    email: str
    is_valid: bool

def validate_email(state: State) -> dict:
    email = state["email"]
    is_valid = "@" in email and "." in email.split("@")[-1]
    return {"is_valid": is_valid}

builder = StateGraph(State)
builder.add_node("validate_email", validate_email)
builder.add_edge(START, "validate_email")
builder.add_edge("validate_email", END)

graph = builder.compile()
result = graph.invoke({"email": "user@example.com", "is_valid": False})
print(result["is_valid"])
```

```text
True
```

---

## 7. Libraries & Ecosystem

- Standard Python string methods and comparisons and basic logic. No extra library is needed.
- LangGraph StateGraph which treats a plain function node exactly like any other node.
- Any general purpose Python library such as re for pattern matching or datetime for dates when a function node needs it.
- pytest for unit testing function nodes by calling them directly with a state dict.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Runs in microseconds with no external API call latency.
- Costs nothing beyond ordinary compute. There is no per call model pricing.
- Fully deterministic. The same input always produces the same output.

### 8.2 Limitations

- Cannot handle open ended language understanding or generation.
- Complex business logic inside one function node becomes hard to read if it is not kept focused.

### 8.3 Alternatives to consider

The moment a step needs to understand free form text or write a natural reply an LLM node from earlier in this module is the right choice instead.

---

## 9. Best Practices

- Default to a plain Python function node unless the step really needs a model.
- Keep function nodes small and focused following the single responsibility idea from the Simple Node topic.
- Write unit tests for function nodes directly. Their deterministic behaviour makes testing simple.

---

## 10. Real Company Usage

In typical LLM applications the model call is only one step. Input checks and data cleanup and output formatting around it are plain code. In LangGraph each of those steps naturally becomes a Python function node.

A common cost review is to look for model calls doing work that plain logic could do such as classifying an input by a keyword or checking a number against a limit.

Deterministic function nodes are also easy to unit test thoroughly. That is a big reason teams prefer them wherever a model is not required.

---

## 11. Hands-on Project

Here is a working graph with three plain Python function nodes for validation and filtering and formatting. There is no model call anywhere.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    raw_scores: list
    valid_scores: list
    summary: str

def validate_scores(state: State) -> dict:
    valid = [s for s in state["raw_scores"] if isinstance(s, (int, float)) and s >= 0]
    return {"valid_scores": valid}

def filter_top_scores(state: State) -> dict:
    top = sorted(state["valid_scores"], reverse=True)[:3]
    return {"valid_scores": top}

def format_summary(state: State) -> dict:
    return {"summary": f"Top scores: {state['valid_scores']}"}

builder = StateGraph(State)
builder.add_node("validate_scores", validate_scores)
builder.add_node("filter_top_scores", filter_top_scores)
builder.add_node("format_summary", format_summary)
builder.add_edge(START, "validate_scores")
builder.add_edge("validate_scores", "filter_top_scores")
builder.add_edge("filter_top_scores", "format_summary")
builder.add_edge("format_summary", END)

graph = builder.compile()
result = graph.invoke({"raw_scores": [85, -5, 92, "bad", 78, 95], "valid_scores": [], "summary": ""})
print(result["summary"])
```

```text
Top scores: [95, 92, 85]
```

Run this script and check the printed summary. The validation node dropped -5 and the string bad. The filter node kept the top three. The formatting node built the final text. None of it needed a model.

---

## 12. Production Tips & Debugging

- Write unit tests for each Python function node on its own. Call the function with a state dict and compare the returned dict.
- Review a graph from time to time for model calls doing work a plain function could do. This saves cost and latency.
- Break complex business logic into several small function nodes rather than one large one.

Because a function node is just a function you can test it without building a graph at all. This test checks the email validator from section 6 with three inputs.

```python
from typing import TypedDict

class State(TypedDict):
    email: str
    is_valid: bool

def validate_email(state: State) -> dict:
    email = state["email"]
    is_valid = "@" in email and "." in email.split("@")[-1]
    return {"is_valid": is_valid}

assert validate_email({"email": "user@example.com", "is_valid": False}) == {"is_valid": True}
assert validate_email({"email": "user@localhost", "is_valid": False}) == {"is_valid": False}
assert validate_email({"email": "no-at-sign.com", "is_valid": False}) == {"is_valid": False}
print("All node tests passed")
```

```text
All node tests passed
```

> **Common mistake**
> 
> Sending a step through an LLM node out of habit when the task is simple deterministic logic such as checking a number against a threshold. A plain function node does it faster and cheaper and more reliably.

---

## 13. Summary

A Python function node is plain deterministic computation with no model or tool involved. It handles a large share of the work in most real graphs.

- It runs fast and costs little and always produces the same output for the same input.
- Keep LLM and tool nodes for steps that need language understanding or external action.
- The next topic Async Node covers writing a node that does its work asynchronously.

