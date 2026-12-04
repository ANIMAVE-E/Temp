# Normal Edge

*AI Engineer › LangGraph › Edges* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/normal-edge

The edges topic in Module 1 introduced edges briefly as the connections between nodes. This module goes deeper. It starts with the simplest kind. A normal edge is a fixed connection that always leads to the same next node with no decision involved at all.

Every graph example throughout the earlier modules already used normal edges constantly through builder.add_edge. This topic looks at that exact mechanism closely on its own before the next topic introduces a more flexible kind of edge.

![Node A finishing add_edge connecting it node B running next](../images/normal-edge/1786064589174-88505822.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A document processing graph always needed to extract text before summarizing it in that exact order every single time. A normal edge between the extract node and the summarize node captured this simple fixed sequence with a single line of code.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A workflow with a genuinely fixed sequence of steps needs a simple direct way to express that order without unnecessary decision logic getting in the way.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A normal edge expresses a fixed unconditional sequence clearly keeping simple always-the-same-order workflows easy to read.

---

## 2. Core Concepts

### 2.1 add_edge connects two nodes by name

builder.add_edge takes two node names a source and a target wiring them so the target always runs immediately after the source finishes.

### 2.2 No decision logic involved

A normal edge has no condition to evaluate. Whatever the source node returned the graph moves to the same fixed target node every time.

### 2.3 Chaining several normal edges

A sequence of normal edges A to B B to C builds a straightforward linear chain exactly like most of the graphs built throughout the earlier modules in this course.

### 2.4 START and END are special node names

START and END are constants imported from langgraph.graph. A graph must have at least one edge from START to its first real node or compile() raises an error. An edge into END marks where a path finishes. Strictly speaking a node with no outgoing edge also ends the run but an explicit edge to END makes the stopping point obvious to anyone reading the code.

### 2.5 Several sources one target

add_edge also accepts a list of source names. builder.add_edge(["fetch_a", "fetch_b"], "merge") makes merge wait until both sources have finished. This waiting form only matters when nodes run side by side so the Parallel Edge topic later in this module covers it properly.

### 2.6 add_sequence as a shortcut

builder.add_sequence([step_one, step_two, step_three]) registers the functions as nodes named after them and wires normal edges between them in order. You still add the edge from START and the edge to END yourself.

| Edge Type | Decision Involved? |
|---|---|
| Normal edge | No always the same next node |
| Conditional edge | Yes covered in the next topic |

---

## 3. How It Works

### 3.1 Step-by-step workflow

At runtime the flow is simple. The source node returns a partial update. LangGraph merges it into the state. Then it looks up the outgoing edges of that node and schedules the target to run in the next step. With a normal edge there is nothing to evaluate so the lookup always returns the same target.

> 💡 **Step-by-step workflow wiring normal edges**
> 
> - Register every node with add_node.
> - Connect START to the first node with add_edge.
> - Connect each node to the next fixed node in sequence with add_edge.
> - Connect the final node to END.

![A normal edge always leading to the same next node no decision involved](../images/normal-edge/1786064591097-198337656.png)

### 3.2 What the compiler checks

graph.compile() validates the wiring before anything runs. Knowing exactly what it catches saves a lot of confusion.

| Wiring mistake | What happens |
|---|---|
| No edge from START | compile() raises ValueError: Graph must have an entrypoint |
| add_edge names a node that was never added | compile() raises ValueError: Found edge ending at unknown node |
| A node has no outgoing edge | No error. The run stops after that node |
| Last node wired to END | Clean and explicit. This is the recommended style |

---

## 4. Architecture & System Design

### 4.1 A simple linear chain

Three nodes connected by two normal edges form a straightforward linear chain the most common and simplest graph shape.

![A simple three-node chain connected entirely by normal edges](../images/normal-edge/1786064592658-680943792.png)

---

## 5. Examples

### 5.1 A simple example

Two nodes connected by one normal edge. greet always runs first and shout always runs second.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    greeting: str

def greet(state: State) -> dict:
    return {"greeting": f"Namaste {state['name']}"}

def shout(state: State) -> dict:
    return {"greeting": state["greeting"].upper() + "!"}

builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_node("shout", shout)
builder.add_edge(START, "greet")
builder.add_edge("greet", "shout")
builder.add_edge("shout", END)

graph = builder.compile()
print(graph.invoke({"name": "Priya"})["greeting"])

# Output:
# NAMASTE PRIYA!
```

### 5.2 A slightly bigger example

A four-step order pipeline. When a chain is long LangGraph offers add_sequence which adds the nodes and the normal edges between them in one call. It is only a shortcut. The edges it creates behave exactly like add_edge.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class Order(TypedDict):
    amount: float
    gst: float
    total: float
    message: str

def validate(state: Order) -> dict:
    return {"amount": round(state["amount"], 2)}

def add_gst(state: Order) -> dict:
    return {"gst": round(state["amount"] * 0.18, 2)}

def compute_total(state: Order) -> dict:
    return {"total": state["amount"] + state["gst"]}

def confirm(state: Order) -> dict:
    return {"message": f"Order confirmed for Rs {state['total']}"}

builder = StateGraph(Order)
builder.add_sequence([validate, add_gst, compute_total, confirm])
builder.add_edge(START, "validate")
builder.add_edge("confirm", END)

graph = builder.compile()
print(graph.invoke({"amount": 500})["message"])

# Output:
# Order confirmed for Rs 590.0
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An email processing graph always validated an incoming email then extracted its key details then logged the result in that exact fixed order every time. Three normal edges captured this entire unconditional sequence cleanly.

---

## 6. Code Implementation

A fixed three-step pipeline connected entirely by normal edges.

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

builder = StateGraph(State)
builder.add_node("clean_text", clean_text)
builder.add_node("count_words", count_words)
builder.add_edge(START, "clean_text")
builder.add_edge("clean_text", "count_words")
builder.add_edge("count_words", END)

graph = builder.compile()
result = graph.invoke({"text": "  Hello LangGraph World  ", "cleaned": "", "word_count": 0})
print(result)

# Output:
# {'text': '  Hello LangGraph World  ', 'cleaned': 'hello langgraph world', 'word_count': 3}
```

Notice that the final state holds every key. clean_text returned only cleaned and count_words returned only word_count. LangGraph merged each partial update into the shared state before following the normal edge to the next node.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph providing add_edge as the core wiring mechanism.
- START and END the special sentinel node names marking a graph's entry and exit points.
- No external library needed beyond LangGraph itself for normal edges.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Simple readable one line per connection in a fixed sequence.
- No decision logic to write or test for a genuinely fixed workflow.
- Matches how most straightforward pipelines naturally work.

### 8.2 Limitations

- Cannot express any branching or decision-based routing on its own.
- A genuinely complex workflow needing different paths based on data needs conditional edges instead.

### 8.3 Alternatives to consider

The moment a workflow needs to choose between different next steps based on state the Conditional Edge topic next in this module is the right tool instead.

---

## 9. Best Practices

- Use normal edges for any step that genuinely always follows the same fixed sequence.
- Keep a chain of normal edges readable by naming nodes clearly since the sequence reads top to bottom in the code.
- Reach for a normal edge first and only add a conditional edge when the workflow genuinely needs to branch.

---

## 10. Real Company Usage

Retrieval augmented generation is the clearest everyday case. A basic RAG graph retrieves documents and then generates an answer from them. That retrieve to generate step is a normal edge because generation must always follow retrieval.

Agent graphs mix both kinds. In the classic tool calling loop the step from the tools node back to the model node is a normal edge because after a tool runs the model must always read the result. Only the step out of the model node is conditional because the model may or may not ask for another tool.

Teams usually sketch the fixed backbone of a workflow first with normal edges and then mark only the few points where a real decision happens. A graph that is mostly normal edges is easier to read test and debug than one with branches everywhere.

---

## 11. Hands-on Project

Here is a working four-node pipeline entirely wired with normal edges.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    raw_text: str
    cleaned: str
    word_count: int
    summary: str

def clean_text(state: State) -> dict:
    return {"cleaned": state["raw_text"].strip()}

def count_words(state: State) -> dict:
    return {"word_count": len(state["cleaned"].split())}

def build_summary(state: State) -> dict:
    return {"summary": f"{state['word_count']} words: {state['cleaned'][:40].rstrip()}"}

builder = StateGraph(State)
builder.add_node("clean_text", clean_text)
builder.add_node("count_words", count_words)
builder.add_node("build_summary", build_summary)
builder.add_edge(START, "clean_text")
builder.add_edge("clean_text", "count_words")
builder.add_edge("count_words", "build_summary")
builder.add_edge("build_summary", END)

graph = builder.compile()
result = graph.invoke({"raw_text": "  LangGraph makes building reliable agent workflows much easier  ", "cleaned": "", "word_count": 0, "summary": ""})
print(result["summary"])

# Output:
# 8 words: LangGraph makes building reliable agent
```

Run this script and check the printed summary. Every step ran in exactly the same fixed order every time clean count then summarize with zero decision logic anywhere in the graph.

---

## 12. Production Tips & Debugging

Before reading the list below remember what the compiler actually checks. It refuses a graph with no edge from START and it refuses an edge that names a node that was never added. It does not complain about a node that has no outgoing edge.

- If a graph feels hard to follow check whether some normal edges should really be conditional or vice versa.
- Draw out the graph's shape on paper before wiring edges confirming the sequence matches the real intended workflow.
- A node with no outgoing edge does not crash the graph. The run simply stops after that node. That is easy to miss in review so give every final node an explicit edge to END.

> **Common mistake**
> 
> Misspelling a node name inside add_edge. builder.add_edge("clean_text", "count_word") with a missing letter fails at compile time with ValueError: Found edge ending at unknown node. Copy node names from one place or keep them in constants so a typo cannot slip in.

---

## 13. Summary

A normal edge is a fixed unconditional connection between two nodes always leading to the same next step.

- add_edge is the core mechanism used for START END and every fixed step in between.
- Reach for a normal edge whenever a workflow genuinely always follows the same sequence.
- The next topic Conditional Edge covers routing to different next nodes based on state.

