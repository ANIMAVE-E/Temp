# Reusable Graphs

*AI Engineer › LangGraph › Subgraphs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/reusable-graphs

Nested Graphs covered the mechanism of using a compiled graph as a node. Reusable Graphs is about designing a subgraph on purpose so the same compiled graph can be dropped into several different outer graphs.

This is the graph level version of the idea from the Register Tools topic in Module 9. A focused building block with a clear scope can be shared by many systems.

![One subgraph built once used in both graph A and graph B](../images/reusable-graphs/1786088081349-296059484.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A company built a PII redaction subgraph with three nodes that found and masked phone numbers Aadhaar numbers and emails for one agent. Six months later another team building a different agent needed the same thing. The subgraph used generic keys called text and redacted_text so the second team plugged it in through a small wrapper node without rewriting it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Rebuilding the same capability for every new graph wastes engineering time. The separate copies also drift apart so the same input gets treated differently in different products.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A subgraph built once with a clean generic schema saves effort and keeps behaviour the same everywhere it is used.

---

## 2. Core Concepts

### 2.1 Designing with a generic focused schema

A reusable subgraph's state should use generic key names that describe what it needs such as text value or amount. Names tied to one app such as review_body or shopping_cart_total make reuse awkward.

### 2.2 A single clear responsibility

Like a well designed tool from Module 9 a reusable subgraph should do one thing well. A subgraph that cleans text and also sends emails is hard to reuse because most callers only want one of the two.

### 2.3 Two ways to plug it in

If the outer graph's state has the same key names as the subgraph you can add the compiled subgraph directly with add_node. LangGraph passes the shared keys in and writes them back out and the outer graph can have extra keys of its own. If the outer graph uses different names add a small wrapper node. The wrapper maps the outer keys to the subgraph's input calls invoke and maps the result back. The wrapper way is the most flexible because the outer graph never has to rename its own keys.

### 2.4 A documented and tested interface

Treat the input and output keys of a reusable subgraph as a small API and write them down in a docstring. Test the subgraph on its own with plain invoke calls so it is known to work before any outer graph uses it.

| Design Choice | Why It Helps Reuse |
|---|---|
| Generic key names | Not tied to one application vocabulary |
| One clear responsibility | Fits naturally into many contexts |
| Documented and tested interface | Other teams can adopt it with confidence |
| Wrapper node in each caller | Callers keep their own key names |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a reusable subgraph**
> 
> - Pick a capability that more than one graph really needs.
> - Design its state with generic key names.
> - Build it and test it on its own with invoke.
> - Document its input and output keys.
> - In each outer graph add it directly if the keys match or through a wrapper node if they do not.

![A reusable subgraph using a generic focused state schema not tied to one specific application](../images/reusable-graphs/1786088083612-339180036.png)

---

## 4. Architecture & System Design

### 4.1 A shared library of subgraphs

Several reusable subgraphs with clear jobs and generic schemas form a shared library. Put them in a normal Python package with a function that builds and returns each compiled subgraph. Each team imports the package and pins a version so a change in the library does not surprise anyone.

---

## 5. Examples

### 5.1 A simple example

A generic text cleaning subgraph is tested on its own and then added directly to a review graph and a search graph. Both outer graphs have the shared keys raw_input and cleaned_output plus their own extra keys.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class CleaningState(TypedDict):
    raw_input: str
    cleaned_output: str

def clean(state: CleaningState) -> dict:
    return {"cleaned_output": " ".join(state["raw_input"].split()).lower()}

cleaning_builder = StateGraph(CleaningState)
cleaning_builder.add_node("clean", clean)
cleaning_builder.add_edge(START, "clean")
cleaning_builder.add_edge("clean", END)
text_cleaning = cleaning_builder.compile()

assert text_cleaning.invoke({"raw_input": "  A   B ", "cleaned_output": ""})["cleaned_output"] == "a b"

class ReviewState(TypedDict):
    raw_input: str
    cleaned_output: str
    stars: int

class SearchState(TypedDict):
    raw_input: str
    cleaned_output: str
    results: list

def rate(state: ReviewState) -> dict:
    return {"stars": 5 if "great" in state["cleaned_output"] else 3}

def search(state: SearchState) -> dict:
    catalogue = ["red kurta", "blue jeans", "red saree"]
    words = state["cleaned_output"].split()
    return {"results": [item for item in catalogue if all(w in item for w in words)]}

review = StateGraph(ReviewState)
review.add_node("cleaning", text_cleaning)
review.add_node("rate", rate)
review.add_edge(START, "cleaning")
review.add_edge("cleaning", "rate")
review.add_edge("rate", END)
review_graph = review.compile()

search_builder = StateGraph(SearchState)
search_builder.add_node("cleaning", text_cleaning)
search_builder.add_node("search", search)
search_builder.add_edge(START, "cleaning")
search_builder.add_edge("cleaning", "search")
search_builder.add_edge("search", END)
search_graph = search_builder.compile()

print(review_graph.invoke({"raw_input": "  This product is GREAT ", "cleaned_output": "", "stars": 0}))
print(search_graph.invoke({"raw_input": " RED  ", "cleaned_output": "", "results": []})["results"])
```

Output:

```text
{'raw_input': '  This product is GREAT ', 'cleaned_output': 'this product is great', 'stars': 5}
['red kurta', 'red saree']
```

### 5.2 A slightly bigger example

A generic length check subgraph is reused in a signup graph and a payment graph whose keys are called password and upi_id. Each outer graph uses a small wrapper node that maps its own keys to the subgraph's value and min_length.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class ValidationState(TypedDict):
    value: str
    min_length: int
    is_valid: bool

def check_length(state: ValidationState) -> dict:
    return {"is_valid": len(state["value"]) >= state["min_length"]}

builder = StateGraph(ValidationState)
builder.add_node("check_length", check_length)
builder.add_edge(START, "check_length")
builder.add_edge("check_length", END)
length_check = builder.compile()

class SignupState(TypedDict):
    email: str
    password: str
    password_ok: bool

def validate_password(state: SignupState) -> dict:
    out = length_check.invoke({"value": state["password"], "min_length": 8, "is_valid": False})
    return {"password_ok": out["is_valid"]}

class PaymentState(TypedDict):
    upi_id: str
    upi_ok: bool

def validate_upi(state: PaymentState) -> dict:
    out = length_check.invoke({"value": state["upi_id"], "min_length": 6, "is_valid": False})
    return {"upi_ok": out["is_valid"] and "@" in state["upi_id"]}

signup = StateGraph(SignupState)
signup.add_node("validate_password", validate_password)
signup.add_edge(START, "validate_password")
signup.add_edge("validate_password", END)

payment = StateGraph(PaymentState)
payment.add_node("validate_upi", validate_upi)
payment.add_edge(START, "validate_upi")
payment.add_edge("validate_upi", END)

print(signup.compile().invoke({"email": "a@b.in", "password": "chai123", "password_ok": False}))
print(payment.compile().invoke({"upi_id": "ravi@okaxis", "upi_ok": False}))
```

Output:

```text
{'email': 'a@b.in', 'password': 'chai123', 'password_ok': False}
{'upi_id': 'ravi@okaxis', 'upi_ok': True}
```

chai123 has only seven characters so it fails the eight character rule. The UPI id passes the length check and the wrapper adds its own rule that it must contain @.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A platform team can keep a shared library of reusable subgraphs such as PII redaction audit logging and input validation. Each one is tested and documented once. Product teams then use the same subgraphs in their own agents so every product redacts and logs in the same way.

---

## 6. Code Implementation

A generic reusable text cleaning subgraph used as a node in a review processing graph. The same compiled object can be added to any other graph with the same keys.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class CleaningState(TypedDict):
    raw_input: str
    cleaned_output: str

def strip_and_lower(state: CleaningState) -> dict:
    return {"cleaned_output": state["raw_input"].strip().lower()}

def remove_extra_spaces(state: CleaningState) -> dict:
    return {"cleaned_output": " ".join(state["cleaned_output"].split())}

cleaning_builder = StateGraph(CleaningState)
cleaning_builder.add_node("strip_and_lower", strip_and_lower)
cleaning_builder.add_node("remove_extra_spaces", remove_extra_spaces)
cleaning_builder.add_edge(START, "strip_and_lower")
cleaning_builder.add_edge("strip_and_lower", "remove_extra_spaces")
cleaning_builder.add_edge("remove_extra_spaces", END)
text_cleaning_subgraph = cleaning_builder.compile()

review_builder = StateGraph(CleaningState)
review_builder.add_node("cleaning", text_cleaning_subgraph)
review_builder.add_edge(START, "cleaning")
review_builder.add_edge("cleaning", END)
review_graph = review_builder.compile()

result = review_graph.invoke({"raw_input": "  This   product  is  great!!  ", "cleaned_output": ""})
print(result["cleaned_output"])
```

Output:

```text
this product is great!!
```

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph and compile produce every subgraph whether generic or specific.
- A shared internal Python package with builder functions is a common way to distribute reusable subgraphs.
- Docstrings that list the input and output keys describe the interface for other teams.
- pytest or plain assert based tests check each subgraph on its own.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Saves effort by not rebuilding the same capability again and again.
- Keeps behaviour consistent across every graph that uses the subgraph.
- A fix in the shared subgraph helps every graph that uses it.

### 8.2 Limitations

- Generic design needs more upfront thought than a quick one off graph.
- A change to a widely used subgraph must be tested against every graph that depends on it.
- Wrapper nodes add a little mapping code in each caller.

### 8.3 Alternatives to consider

If only one graph will ever need the capability a plain subgraph or even a single node is enough. For how several subgraphs fit together in one system see Graph Composition the next topic in this module.

---

## 9. Best Practices

- Make a subgraph generic once a second real use appears and not for every subgraph by default.
- Keep its scope narrow and its job clear as with tool design in Module 9.
- Use a wrapper node when the caller's key names differ.
- Version and test changes carefully once several production graphs depend on it.

---

## 10. Real Company Usage

Organizations with several LangGraph agents commonly keep shared reusable subgraphs for common jobs such as redaction validation and retrieval.

Teams treat a widely reused subgraph's keys as an internal contract and coordinate changes with every team that depends on it.

Extracting a reusable subgraph is a natural step once the same need appears in a second graph much like extracting a shared human decision node from Module 12.

---

## 11. Hands-on Project

Here is a generic length validation subgraph reused in two outer graphs with different purposes. Both outer graphs use the subgraph's own schema so it can be added directly.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class ValidationState(TypedDict):
    value: str
    min_length: int
    is_valid: bool

def check_length(state: ValidationState) -> dict:
    return {"is_valid": len(state["value"]) >= state["min_length"]}

validation_builder = StateGraph(ValidationState)
validation_builder.add_node("check_length", check_length)
validation_builder.add_edge(START, "check_length")
validation_builder.add_edge("check_length", END)
length_validation_subgraph = validation_builder.compile()

signup_builder = StateGraph(ValidationState)
signup_builder.add_node("validate_password", length_validation_subgraph)
signup_builder.add_edge(START, "validate_password")
signup_builder.add_edge("validate_password", END)
signup_graph = signup_builder.compile()

comment_builder = StateGraph(ValidationState)
comment_builder.add_node("validate_comment", length_validation_subgraph)
comment_builder.add_edge(START, "validate_comment")
comment_builder.add_edge("validate_comment", END)
comment_graph = comment_builder.compile()

signup_result = signup_graph.invoke({"value": "short", "min_length": 8, "is_valid": False})
comment_result = comment_graph.invoke({"value": "This is a thoughtful comment", "min_length": 10, "is_valid": False})

print("Signup password valid:", signup_result["is_valid"])
print("Comment length valid:", comment_result["is_valid"])
```

Output:

```text
Signup password valid: False
Comment length valid: True
```

The same length_validation_subgraph handled password validation and comment moderation. The password short has five characters and fails the minimum of eight. The comment passes its minimum of ten.

---

## 12. Production Tips & Debugging

- Keep a reusable subgraph's key names generic.
- Document its interface like a stable internal API.
- Test changes against every known dependent graph before releasing an update.
- If an outer graph gets an unexpected value check whether its key names really match the subgraph's keys or whether it needs a wrapper node.

> **Common mistake**
> 
> Naming a subgraph's keys after one application such as shopping_cart_total instead of amount. Reuse in another context then needs renaming or a rewrite.

---

## 13. Summary

A reusable subgraph is designed with a generic schema and one clear job so the same compiled graph can be used in many outer graphs.

- Add it directly when key names match or through a wrapper node when they do not.
- It saves effort and keeps behaviour consistent everywhere it is used.
- The next topic Graph Composition covers how several subgraphs fit together in one larger system.

