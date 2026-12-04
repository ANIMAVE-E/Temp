# Graph Visualization

*AI Engineer › LangGraph › Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/graph-visualization

LangSmith Integration covered observing what happened during one specific run. Graph visualization answers a different question. It shows the graph's own static structure: every node and edge before any run even happens.

LangGraph builds this into every compiled graph. Calling get_graph() and then a draw method such as draw_mermaid() or draw_mermaid_png() produces a picture of the graph's actual wiring generated from the code and not a hand drawn approximation.

![A compiled graph get_graph and draw a visual diagram of its actual structure](../images/graph-visualization/1786091201416-634669293.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team inherited a nested graph built with Module 15's composition patterns: subgraphs and conditional routing they had not written themselves. Calling graph.get_graph(xray=True).draw_mermaid_png() produced a diagram of the entire structure in seconds. That was far faster than tracing add_node and add_edge calls across several files.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Understanding a complex graph's structure purely by reading code is slow and error-prone. This is especially true for a graph built by someone else or one that grew over many releases.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Graph visualization produces a diagram of a graph's actual structure directly from the compiled object. It is faster and more reliable than reading the wiring code line by line.

---

## 2. Core Concepts

### 2.1 get_graph returns the structure

Calling get_graph() on any compiled graph returns a drawable Graph object with nodes and edges. It includes the special __start__ and __end__ nodes and marks conditional edges separately from normal ones.

### 2.2 Three ways to draw it

draw_mermaid() returns Mermaid diagram text and works fully offline. draw_mermaid_png() returns PNG bytes. By default it sends the Mermaid text to the public mermaid.ink web service to render so it needs internet access and you should avoid it for graphs whose node names are confidential. draw_ascii() and print_ascii() print a text diagram in the terminal but need the extra grandalf package.

### 2.3 Accurate because it is generated

A hand drawn architecture diagram drifts out of sync with the code. This visualization is generated from the compiled graph so it always shows the current structure. Normal edges appear as solid arrows and conditional edges as dotted arrows.

### 2.4 Visualizing nested subgraphs too

By default a subgraph appears as a single node. Passing xray=True to get_graph() expands it so the subgraph's internal nodes appear with names such as preprocess:clean_text. This gives a complete picture of a system composed with Module 15's patterns.

### 2.5 Conditional edges need known targets

LangGraph cannot run your router function just to draw it. It learns the possible targets from the path_map dictionary you pass to add_conditional_edges or from a Literal return type on the router such as Literal["approve", "reject"]. If neither is given the diagram draws a dotted edge from the router to every node which makes the picture misleading.

| Method | Produces | Needs |
|---|---|---|
| get_graph() | A drawable object of nodes and edges | Nothing extra |
| get_graph(xray=True) | The same with subgraph internals expanded | Nothing extra |
| draw_mermaid() | Mermaid diagram text | Nothing extra and works offline |
| draw_mermaid_png() | PNG image bytes | Internet access for mermaid.ink by default |
| print_ascii() | A text diagram in the terminal | The grandalf package |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow visualizing a graph**
> 
> - Compile your graph exactly as normal.
> - Call graph.get_graph() or get_graph(xray=True) for nested graphs.
> - Call draw_mermaid() for text or draw_mermaid_png() for an image.
> - Save the result or display it in a notebook to see the graph's true current structure.

![LangSmith tracing showing what happened during one run versus graph visualization showing structure before any run](../images/graph-visualization/1786091207036-689999401.png)

---

## 4. Architecture & System Design

### 4.1 Structure versus runtime behavior

Graph visualization and LangSmith tracing answer different questions. The diagram shows every path a run could take. A trace shows the one path a run did take. Comparing the two is a quick way to spot a branch that never fires or a loop that runs more often than the diagram suggests.

---

## 5. Examples

### 5.1 A simple example

The drawable object can be inspected in code as well as drawn. Here a two node linear graph is checked to confirm the edges match what the code intended.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str

def clean(state: State) -> dict:
    return {"text": state["text"].strip()}

def summarise(state: State) -> dict:
    return {"text": state["text"][:50]}

builder = StateGraph(State)
builder.add_node("clean", clean)
builder.add_node("summarise", summarise)
builder.add_edge(START, "clean")
builder.add_edge("clean", "summarise")
builder.add_edge("summarise", END)
graph = builder.compile()

drawable = graph.get_graph()
print(sorted(drawable.nodes))
print([(e.source, e.target) for e in drawable.edges])
```

The output lists the nodes ['__end__', '__start__', 'clean', 'summarise'] and the edges [('__start__', 'clean'), ('clean', 'summarise'), ('summarise', '__end__')]. A unit test can assert on these lists so an accidental rewiring fails the build.

### 5.2 A slightly bigger example

A graph that wraps a compiled subgraph as one node. The default view hides the subgraph internals and xray=True reveals them.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    words: int

def clean_text(state: State) -> dict:
    return {"text": state["text"].strip().lower()}

def count_words(state: State) -> dict:
    return {"words": len(state["text"].split())}

sub = StateGraph(State)
sub.add_node("clean_text", clean_text)
sub.add_node("count_words", count_words)
sub.add_edge(START, "clean_text")
sub.add_edge("clean_text", "count_words")
sub.add_edge("count_words", END)
preprocess = sub.compile()

outer = StateGraph(State)
outer.add_node("preprocess", preprocess)
outer.add_edge(START, "preprocess")
outer.add_edge("preprocess", END)
graph = outer.compile()

print("Default view:", sorted(graph.get_graph().nodes))
print("xray view:", sorted(graph.get_graph(xray=True).nodes))
```

The output is Default view: ['__end__', '__start__', 'preprocess'] and then xray view: ['__end__', '__start__', 'preprocess:clean_text', 'preprocess:count_words']. Use the default view for a high level overview and xray when you need the internals.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team onboarding a new engineer onto a multi-agent LangGraph system can use graph visualization as the first step. The new team member gets an accurate overview of the whole system before reading a single line of implementation code.

---

## 6. Code Implementation

Visualizing a conditional routing graph from Module 5. The router has a Literal return type so the diagram knows both targets.

```python
from typing import Literal, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    score: int
    result: str

def evaluate(state: State) -> dict:
    return {}

def approve(state: State) -> dict:
    return {"result": "approved"}

def reject(state: State) -> dict:
    return {"result": "rejected"}

def route_by_score(state: State) -> Literal["approve", "reject"]:
    return "approve" if state["score"] >= 70 else "reject"

builder = StateGraph(State)
builder.add_node("evaluate", evaluate)
builder.add_node("approve", approve)
builder.add_node("reject", reject)
builder.add_edge(START, "evaluate")
builder.add_conditional_edges("evaluate", route_by_score)
builder.add_edge("approve", END)
builder.add_edge("reject", END)

graph = builder.compile()

print(graph.get_graph().draw_mermaid())

png_bytes = graph.get_graph().draw_mermaid_png()
with open("graph_diagram.png", "wb") as f:
    f.write(png_bytes)
print("Saved graph_diagram.png")
```

draw_mermaid() prints the diagram text below and works offline. The draw_mermaid_png() call then renders the same text through mermaid.ink so it needs internet. In a Jupyter notebook you can show the image directly with IPython.display.Image(png_bytes).

```text
---
config:
  flowchart:
    curve: linear
---
graph TD;
	__start__([<p>__start__</p>]):::first
	evaluate(evaluate)
	approve(approve)
	reject(reject)
	__end__([<p>__end__</p>]):::last
	__start__ --> evaluate;
	evaluate -.-> approve;
	evaluate -.-> reject;
	approve --> __end__;
	reject --> __end__;
	classDef default fill:#f2f0ff,line-height:1.2
	classDef first fill-opacity:0
	classDef last fill:#bfb6fc
```

The two -.-> lines are the conditional edges from evaluate. The --> lines are normal edges.

---

## 7. Libraries & Ecosystem

- graph.get_graph() and get_graph(xray=True) built into every compiled LangGraph graph.
- draw_mermaid() for offline Mermaid text that GitHub Markdown and many docs tools render directly.
- draw_mermaid_png() for a PNG image rendered through mermaid.ink by default.
- print_ascii() for a quick terminal view after pip install grandalf.
- LangGraph Studio which shows the same graph interactively while you run it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Accurate because it is generated from the compiled graph and never drifts from the code.
- Far faster than reading add_node and add_edge calls to understand a complex graph.
- Works for nested subgraphs with xray=True.

### 8.2 Limitations

- Shows structure and not runtime behaviour so it complements LangSmith tracing rather than replacing it.
- A very large graph produces a cluttered diagram. Breaking it into subgraphs as Module 15 suggests keeps each picture readable.
- Conditional edges without a path_map or Literal return type are drawn to every node.

### 8.3 Alternatives to consider

To understand what a graph actually did during execution and not just its static shape Logging the next topic in this module covers capturing runtime information.

---

## 9. Best Practices

- Generate a fresh diagram when documenting a system or onboarding someone.
- Give routers a Literal return type or a path_map so the diagram shows the real branches.
- Use draw_mermaid() in CI to regenerate a docs diagram on every change without needing internet.
- Use graph visualization alongside LangSmith tracing since they answer different questions.

---

## 10. Real Company Usage

The LangGraph documentation and tutorials use get_graph().draw_mermaid_png() as the standard way to show a graph after building it and LangGraph Studio renders the same structure interactively.

GitHub renders Mermaid code blocks in Markdown files so teams can commit draw_mermaid() output to a README and keep it current from a script.

This is an advantage of LangGraph's explicit graph structure. A free form agent loop written as plain Python has no structure object to draw.

---

## 11. Hands-on Project

Here is a working loop graph from Module 4's Loop Edge pattern. It writes its diagram as Mermaid text to a file which works offline and can be committed next to the code.

```python
from typing import Literal, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    guess: int
    target: int
    attempts: int

def adjust_guess(state: State) -> dict:
    return {"guess": state["guess"] + 3, "attempts": state["attempts"] + 1}

def should_continue(state: State) -> Literal["adjust_guess", "__end__"]:
    if state["guess"] >= state["target"] or state["attempts"] >= 10:
        return END
    return "adjust_guess"

builder = StateGraph(State)
builder.add_node("adjust_guess", adjust_guess)
builder.add_edge(START, "adjust_guess")
builder.add_conditional_edges("adjust_guess", should_continue)

graph = builder.compile()

mermaid_text = graph.get_graph().draw_mermaid()
with open("loop_graph.mmd", "w") as f:
    f.write(mermaid_text)
print(mermaid_text)
print(graph.invoke({"guess": 0, "target": 10, "attempts": 0}))
```

Running it prints the Mermaid text and then the final state:

```text
---
config:
  flowchart:
    curve: linear
---
graph TD;
	__start__([<p>__start__</p>]):::first
	adjust_guess(adjust_guess)
	__end__([<p>__end__</p>]):::last
	__start__ --> adjust_guess;
	adjust_guess -.-> __end__;
	adjust_guess -.-> adjust_guess;
	classDef default fill:#f2f0ff,line-height:1.2
	classDef first fill-opacity:0
	classDef last fill:#bfb6fc

{'guess': 12, 'target': 10, 'attempts': 4}
```

The line adjust_guess -.-> adjust_guess is the loop edge and adjust_guess -.-> __end__ is the exit. Both are dotted because they come from the conditional router. The run itself looped four times: the guess went 3 6 9 12 and stopped once it reached the target of 10.

---

## 12. Production Tips & Debugging

- Regenerate diagrams after any structural change so documentation stays accurate.
- Use draw_mermaid() for offline and private graphs and draw_mermaid_png() when internet access is fine.
- Install grandalf before calling print_ascii() or it raises an ImportError.
- Break a very large graph into subgraphs if a single diagram becomes too cluttered to read.

> **Common mistake**
> 
> Maintaining a hand drawn architecture diagram for a LangGraph system and letting it drift from the real code. Generate the diagram from the compiled graph instead. A second mistake is calling print(graph.get_graph().print_ascii()) which prints the diagram and then None because print_ascii() prints and returns nothing.

---

## 13. Summary

Graph visualization through get_graph() and the draw methods produces an accurate diagram directly from a compiled graph's structure. It complements LangSmith's per-run tracing.

- Use xray=True for nested subgraphs and Literal return types or path_map for accurate conditional edges.
- draw_mermaid() works offline while draw_mermaid_png() calls mermaid.ink by default.
- The next topic Logging covers capturing detailed runtime information about what a graph actually did.

