# Nested Graphs

*AI Engineer › LangGraph › Subgraphs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/nested-graphs

Every graph so far in this course has been one flat structure. All its nodes and edges lived in a single StateGraph. This module introduces subgraphs. A compiled graph can itself be used as a node inside a bigger outer graph.

This first topic covers the core idea of nesting. The rest of the module builds on it with reusable graphs composition patterns parent and child graphs and how state moves between the levels.

![A compiled graph used as a node in a bigger graph the outer graph calling it like any node](../images/nested-graphs/1786088017965-407842985.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's customer support agent grew to more than twenty nodes in one flat graph. Nobody could read the whole diagram any more. They moved the five document retrieval nodes into their own compiled subgraph and added it to the main graph as one node. The top level graph became short enough to explain in a minute.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A large flat graph becomes hard to read test and change as it grows even when every single node is simple.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Nested graphs split a complex system into smaller pieces. Each piece is a complete graph that can be understood and tested on its own.

---

## 2. Core Concepts

### 2.1 A compiled graph is usable as a node

Calling compile on a StateGraph returns a CompiledStateGraph. That object can be passed straight to the outer graph's add_node in the same way as a plain function node.

### 2.2 The subgraph runs its full internal logic

When the outer graph reaches that node the whole subgraph runs. All its internal nodes and edges execute and only then does control return to the outer graph. To the outer graph the subgraph's final state is the node's update.

### 2.3 State needs to align between levels

Adding a compiled subgraph directly as a node works when the subgraph and the outer graph share state keys. The outer state is passed in and the subgraph's output is written back through those shared keys. When the schemas are different you instead call the subgraph inside a normal node function and map the keys yourself. The Shared State Between Graphs topic later in this module covers both ways in detail.

### 2.4 Subgraphs are still just graphs

A subgraph is not a special kind of object. It is built tested and invoked like any other graph in this course. You can call phone_check.invoke on its own before you ever nest it as the 5.1 example shows. If the parent graph has a checkpointer the subgraph uses it automatically so you do not pass one to the subgraph's compile.

| Aspect | Without Nesting | With Nested Graphs |
|---|---|---|
| Shape | One large flat graph | Several smaller focused graphs |
| Reading | Hard to understand as a whole | Each piece understandable alone |
| Testing | Only the whole graph | Each subgraph can be invoked and tested alone |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow nesting a graph**
> 
> - Build and compile a smaller graph like any graph in this course.
> - Test it on its own with invoke.
> - In the outer graph's builder call add_node with the compiled subgraph.
> - Wire edges to and from that node like any other node.
> - Compile the outer graph. It now runs the subgraph as one step.

![One giant flat graph being hard to read versus nested graphs being smaller independently understandable pieces](../images/nested-graphs/1786088020535-785841370.png)

---

## 4. Architecture & System Design

### 4.1 A graph within a graph

The outer graph treats the subgraph as one unit and does not care how many nodes it has inside. This is the same benefit a well named function gives in ordinary code. When you need to see inside stream with subgraphs=True or call get_state with subgraphs=True.

---

## 5. Examples

### 5.1 A simple example

A two node phone number check is compiled and tested on its own. Then the same compiled object is used as one node in an outer graph that replies to the user.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    phone: str
    is_valid: bool
    message: str

def normalise(state: State) -> dict:
    digits = "".join(ch for ch in state["phone"] if ch.isdigit())
    return {"phone": digits[-10:]}

def validate(state: State) -> dict:
    return {"is_valid": len(state["phone"]) == 10 and state["phone"][0] in "6789"}

sub = StateGraph(State)
sub.add_node("normalise", normalise)
sub.add_node("validate", validate)
sub.add_edge(START, "normalise")
sub.add_edge("normalise", "validate")
sub.add_edge("validate", END)
phone_check = sub.compile()

print("subgraph alone:", phone_check.invoke({"phone": "+91 98765-43210", "is_valid": False, "message": ""}))

def reply(state: State) -> dict:
    return {"message": "OTP sent" if state["is_valid"] else "Please enter a valid mobile number"}

outer = StateGraph(State)
outer.add_node("phone_check", phone_check)
outer.add_node("reply", reply)
outer.add_edge(START, "phone_check")
outer.add_edge("phone_check", "reply")
outer.add_edge("reply", END)
graph = outer.compile()

print("inside outer:", graph.invoke({"phone": "+91 98765-43210", "is_valid": False, "message": ""})["message"])
```

Output:

```text
subgraph alone: {'phone': '9876543210', 'is_valid': True, 'message': ''}
inside outer: OTP sent
```

### 5.2 A slightly bigger example

Continue from the 5.1 code. Streaming with subgraphs=True shows the updates from inside the subgraph as well as the outer graph. Each update comes with a namespace that says which level it came from.

```python
inputs = {"phone": "040 2345 6789", "is_valid": False, "message": ""}
for namespace, update in graph.stream(inputs, stream_mode="updates", subgraphs=True):
    level = namespace[0].split(":")[0] if namespace else "outer"
    print(level, "->", update)
```

Output:

```text
phone_check -> {'normalise': {'phone': '4023456789'}}
phone_check -> {'validate': {'is_valid': False}}
outer -> {'phone_check': {'phone': '4023456789', 'is_valid': False, 'message': ''}}
outer -> {'reply': {'message': 'Please enter a valid mobile number'}}
```

The namespace is empty for the outer graph. For inner nodes it holds the subgraph node name followed by a task id which the code trims off.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A loan processing agent could nest a document verification subgraph and a credit assessment subgraph inside one outer graph. The top level then reads as three or four high level steps. Each subgraph keeps its own detailed logic and its own tests.

---

## 6. Code Implementation

A minimal subgraph compiled and used directly as a node inside a larger outer graph.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    cleaned: str
    word_count: int

def clean_text(state: State) -> dict:
    return {"cleaned": state["text"].strip().lower()}

def count_words(state: State) -> dict:
    return {"word_count": len(state["cleaned"].split())}

sub_builder = StateGraph(State)
sub_builder.add_node("clean_text", clean_text)
sub_builder.add_node("count_words", count_words)
sub_builder.add_edge(START, "clean_text")
sub_builder.add_edge("clean_text", "count_words")
sub_builder.add_edge("count_words", END)
preprocessing_subgraph = sub_builder.compile()

def summarize(state: State) -> dict:
    return {"cleaned": f"{state['cleaned']} ({state['word_count']} words)"}

outer_builder = StateGraph(State)
outer_builder.add_node("preprocessing", preprocessing_subgraph)
outer_builder.add_node("summarize", summarize)
outer_builder.add_edge(START, "preprocessing")
outer_builder.add_edge("preprocessing", "summarize")
outer_builder.add_edge("summarize", END)

graph = outer_builder.compile()
result = graph.invoke({"text": "  LangGraph Nested Graphs  ", "cleaned": "", "word_count": 0})
print(result["cleaned"])
```

Output:

```text
langgraph nested graphs (3 words)
```

The subgraph cleaned the text and counted three words. The outer summarize node then read both values from the shared state.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph whose compile method returns a CompiledStateGraph that can be a node.
- add_node accepts a compiled subgraph directly like a plain function.
- stream and astream with subgraphs=True show updates from inside nested graphs.
- get_state with subgraphs=True shows the saved state of nested graphs when a checkpointer is used.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Breaks a complex system into smaller pieces that are easy to understand.
- Each subgraph can be built and tested on its own.
- The top level graph stays readable as the system grows.

### 8.2 Limitations

- Direct nesting needs shared state keys between the outer and inner graph.
- Debugging across a nested boundary needs subgraphs=True in streaming or state inspection.
- Too many levels of nesting make the flow hard to follow again.

### 8.3 Alternatives to consider

If a group of steps is small a single well written node may be enough without a subgraph. To design a subgraph so several different outer graphs can use it see Reusable Graphs the next topic in this module.

---

## 9. Best Practices

- Extract a subgraph when a clear logical group of nodes appears and not before.
- Test each subgraph on its own before nesting it.
- Keep nesting shallow. Two levels is usually enough.
- Write down which state keys a subgraph reads and writes.

---

## 10. Real Company Usage

Teams building multi stage LangGraph agents commonly use nested graphs once a flat graph grows beyond what fits on one screen. LangGraph's own multi agent examples build each agent as a subgraph.

Subgraphs often mirror the stages of a real business process such as intake checks pricing and approval.

Nesting is the basic organising tool for any LangGraph system that grows past a prototype.

---

## 11. Hands-on Project

Here is a working outer graph with two nested subgraphs each handling a distinct stage of an order processing workflow.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    order_total: float
    is_valid: bool
    discount_applied: bool
    final_total: float

def validate_order(state: State) -> dict:
    return {"is_valid": state["order_total"] > 0}

def check_eligibility(state: State) -> dict:
    return {"discount_applied": state["order_total"] > 100}

validation_builder = StateGraph(State)
validation_builder.add_node("validate_order", validate_order)
validation_builder.add_node("check_eligibility", check_eligibility)
validation_builder.add_edge(START, "validate_order")
validation_builder.add_edge("validate_order", "check_eligibility")
validation_builder.add_edge("check_eligibility", END)
validation_subgraph = validation_builder.compile()

def apply_discount(state: State) -> dict:
    total = state["order_total"] * 0.9 if state["discount_applied"] else state["order_total"]
    return {"final_total": total}

pricing_builder = StateGraph(State)
pricing_builder.add_node("apply_discount", apply_discount)
pricing_builder.add_edge(START, "apply_discount")
pricing_builder.add_edge("apply_discount", END)
pricing_subgraph = pricing_builder.compile()

outer_builder = StateGraph(State)
outer_builder.add_node("validation", validation_subgraph)
outer_builder.add_node("pricing", pricing_subgraph)
outer_builder.add_edge(START, "validation")
outer_builder.add_edge("validation", "pricing")
outer_builder.add_edge("pricing", END)

graph = outer_builder.compile()
result = graph.invoke({"order_total": 150.0, "is_valid": False, "discount_applied": False, "final_total": 0.0})
print(result)
```

Output:

```text
{'order_total': 150.0, 'is_valid': True, 'discount_applied': True, 'final_total': 135.0}
```

The outer graph reads as two high level steps. Validation sets is_valid and discount_applied and pricing applies a 10 percent discount because the total is above 100. So 150 becomes 135.

---

## 12. Production Tips & Debugging

- Test each subgraph on its own before nesting it so bugs are found at the right level.
- Align subgraph boundaries with real stages of the process and not arbitrary splits.
- Document the state keys a subgraph expects and produces like a small API.
- Use subgraphs=True when streaming to see which inner node produced an update.

> **Common mistake**
> 
> Extracting a subgraph only to reduce the outer graph's node count when there is no real logical group behind the split. The boundary becomes arbitrary and the system gets harder to understand.

---

## 13. Summary

A compiled graph can be used directly as a node in a bigger outer graph. This splits a complex system into smaller pieces that are each easy to understand and test.

- Each subgraph is built and tested like a standalone graph.
- Direct nesting works through shared state keys. Different schemas need a wrapper node covered later in this module.
- The next topic Reusable Graphs covers designing a subgraph that many outer graphs can use.

