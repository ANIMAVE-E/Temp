# Edges

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/edges

Nodes from the previous topic do the work. Edges connect them. After a node finishes LangGraph looks at the edges leaving that node to decide what runs next.

This topic covers the fixed edge created with add_edge. A fixed edge always goes to the same next node. Edges that choose the next node at runtime are called conditional edges and the Conditional Routing module covers them in depth. You have already seen one in the earlier spam example.

![A node finishing an edge deciding the next node running](../images/edges/1786062858888-795673407.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Karan built his first LangGraph app with three nodes called fetch and summarise and email. The summary never arrived. There was no error either. He had registered the email node with add_node but never added an edge from summarise to email. The run simply finished after summarise. One missing add_edge line was the whole bug. After that day he always printed the graph diagram before running anything new.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A list of steps is not a workflow until you say what happens after each one. Without explicit connections the order of work lives in someone's head. Edges write that order down in code where it can be read and checked and drawn.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Edges are the arrows of your graph sketch. Nodes decide what to do and edges decide when. Every graph in this track from a two step pipeline to a multi agent system is wired together with edges.

---

## 2. Core Concepts

### 2.1 add_edge is a fixed connection

builder.add_edge("a", "b") means every time node a finishes node b runs next. The path never changes. Use it when the next step does not depend on the data such as extract then summarise then save.

### 2.2 Edges trigger execution

A node only runs if an edge leads to it. If you register a node and no edge points at it the graph still compiles but that node never runs. LangGraph does not warn you about this. An edge that points to a name you never registered is different. compile() raises ValueError with the message Found edge ending at unknown node.

What about a node with no edge leaving it? In current LangGraph versions the run simply stops after that node and invoke returns the state. Adding an explicit edge to END is still the clear way to show that you meant it to stop there.

### 2.3 START and END as special points

START and END are not nodes you write. They are markers for where the run begins and ends. A graph needs at least one edge from START or compile fails. Edges into END mark the finish. The next two topics cover each marker in detail.

### 2.4 Fixed edges and conditional edges

A fixed edge always picks the same next node. A conditional edge added with add_conditional_edges calls a small routing function that reads the state and returns the name of the next node. If one node has two fixed edges going out such as a to b and a to c then b and c both run in the same step in parallel. The Parallel Execution module covers that pattern.

| Edge type | How you add it | What runs next |
|---|---|---|
| Fixed edge | add_edge("a", "b") | Always node b |
| Several fixed edges from one node | add_edge("a", "b") and add_edge("a", "c") | b and c in parallel |
| Conditional edge | add_conditional_edges("a", route) | Whatever route returns at runtime |
| Edge to END | add_edge("a", END) | Nothing. The run finishes |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow connecting nodes with edges**
> 
> - Register every node with add_node.
> - Add an edge from START to the first node.
> - Add an edge from each node to the node that should run after it.
> - Add an edge from the last node to END.
> - Compile and print graph.get_graph().draw_mermaid() to check the arrows match your sketch.

![add_edge being genuinely always the same next node add_conditional_edges being genuinely decided at runtime](../images/edges/1786062860892-512278008.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A linear graph flows from START through each node in order to END. Each arrow is one add_edge call. Under the hood LangGraph runs the graph in steps called supersteps. In each step it runs every node that an edge has triggered and then follows the edges out of those nodes to pick the next set. For a straight line that means exactly one node per step.

![START connected through node one and node two ending at END a genuine complete linear graph](../images/edges/1786062862569-514525270.png)

---

## 5. Examples

### 5.1 A simple example

Two nodes joined by fixed edges. The steps field shows the order in which they ran.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    steps: str

def first(state: State) -> dict:
    return {"steps": "first"}

def second(state: State) -> dict:
    return {"steps": state["steps"] + " -> second"}

builder = StateGraph(State)
builder.add_node("first", first)
builder.add_node("second", second)
builder.add_edge(START, "first")
builder.add_edge("first", "second")
builder.add_edge("second", END)

print(builder.compile().invoke({"steps": ""}))

# Output:
# {'steps': 'first -> second'}
```

### 5.2 A slightly bigger example

This example shows the two classic edge mistakes. The forgotten node has no edge into it so it never runs and the result stays 2 rather than 999. Then an edge to a node name that does not exist makes compile() fail with a clear error.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    x: int

def add_one(state: State) -> dict:
    return {"x": state["x"] + 1}

def forgotten(state: State) -> dict:
    return {"x": 999}

builder = StateGraph(State)
builder.add_node("add_one", add_one)
builder.add_node("forgotten", forgotten)
builder.add_edge(START, "add_one")
builder.add_edge("add_one", END)
print(builder.compile().invoke({"x": 1}))

broken = StateGraph(State)
broken.add_node("add_one", add_one)
broken.add_edge(START, "add_one")
broken.add_edge("add_one", "add_two")
try:
    broken.compile()
except ValueError as err:
    print("ValueError:", err)

# Output:
# {'x': 2}
# ValueError: Found edge ending at unknown node `add_two`
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company that processes vendor invoices runs every PDF through the same steps. Extract the text then pull out the fields then validate the totals then save the record. Every invoice needs the same sequence so fixed edges are the right tool. When the team later added a branch to send bad totals to a human reviewer they replaced only the edge after validate with a conditional edge and kept the rest unchanged.

---

## 6. Code Implementation

A three node pipeline joined entirely with fixed edges. The save node prints a message and sets a saved flag.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    saved: bool

def extract(state: State) -> dict:
    return {"text": state["text"].strip()}

def summarize(state: State) -> dict:
    return {"text": f"Summary: {state['text'][:20]}"}

def save(state: State) -> dict:
    print(f"Saved: {state['text']}")
    return {"saved": True}

builder = StateGraph(State)
builder.add_node("extract", extract)
builder.add_node("summarize", summarize)
builder.add_node("save", save)
builder.add_edge(START, "extract")
builder.add_edge("extract", "summarize")
builder.add_edge("summarize", "save")
builder.add_edge("save", END)

graph = builder.compile()
print(graph.invoke({"text": "  A long document about renewable energy trends  "}))

# Output:
# Saved: Summary: A long document abou
# {'text': 'Summary: A long document abou', 'saved': True}
```

---

## 7. Libraries & Ecosystem

- StateGraph.add_edge adds a fixed edge and add_conditional_edges adds a routing edge.
- StateGraph.add_sequence takes a list of functions and adds them as nodes joined by fixed edges in order. It saves typing for long straight pipelines.
- START and END are constants imported from langgraph.graph.
- graph.get_graph().draw_mermaid() prints the wired graph so you can check every arrow.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fixed edges make the order of work obvious just by reading the add_edge lines.
- Wiring mistakes that point at unknown nodes are caught by compile() before anything runs.
- Fan out from one node to several gives you parallel steps with no extra code.

### 8.2 Limitations

- A fixed edge cannot make a decision. Any branch or loop that depends on data needs a conditional edge.
- A node with no incoming edge is silently skipped. compile() does not warn you.
- Long graphs with many edges get hard to read without good node names and a diagram.

### 8.3 Alternatives to consider

When the next step depends on the data use add_conditional_edges from the Conditional Routing module. For a long straight pipeline add_sequence is a shorter way to write the same fixed edges. LangGraph also lets a node return a Command object that updates state and chooses the next node together. Later modules cover that option.

---

## 9. Best Practices

- Check that every node has an edge leading into it. Otherwise it will never run.
- End every path with an explicit edge to END even though a dead end also stops the run. It shows intent.
- Use fixed edges for steps that always happen in the same order and keep decisions in conditional edges.
- Print the Mermaid diagram after wiring a new graph and compare it with your sketch.

---

## 10. Real Company Usage

Document and data pipelines built with LangGraph often use fixed edges for most of their steps and add a few conditional edges only where a decision is needed.

A node that never runs is one of the most common beginner bugs in LangGraph forums and issue threads. The cause is nearly always a missing edge.

Teams that review LangGraph code often ask for the draw_mermaid() output in the pull request so reviewers can check the wiring as a picture.

---

## 11. Hands-on Project

Build a keyword extractor with add_sequence. It creates three nodes named after the functions and joins them with fixed edges. You only add the START and END edges yourself. The loop at the end prints the arrows so you can see the edges add_sequence created.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    raw: str
    clean: str
    words: list
    keywords: list

def clean(state: State) -> dict:
    return {"clean": state["raw"].lower().replace(".", "")}

def split_words(state: State) -> dict:
    return {"words": state["clean"].split()}

def pick_keywords(state: State) -> dict:
    stop = {"the", "a", "of", "in", "and", "is"}
    return {"keywords": [w for w in state["words"] if w not in stop and len(w) > 4]}

builder = StateGraph(State)
builder.add_sequence([clean, split_words, pick_keywords])
builder.add_edge(START, "clean")
builder.add_edge("pick_keywords", END)

graph = builder.compile()
result = graph.invoke({"raw": "The monsoon season in Kerala brings heavy rainfall."})
print(result["keywords"])

for line in graph.get_graph().draw_mermaid().splitlines():
    if "-->" in line:
        print(line.strip())

# Output:
# ['monsoon', 'season', 'kerala', 'brings', 'heavy', 'rainfall']
# __start__ --> clean;
# clean --> split_words;
# split_words --> pick_keywords;
# pick_keywords --> __end__;
```

Now rewrite the same graph with three add_node calls and four add_edge calls and confirm the output is identical. Then remove the edge into pick_keywords and watch the keywords field disappear from the result.

---

## 12. Production Tips & Debugging

- If a node never runs look for a missing edge into it first.
- If the order of steps looks wrong trace the add_edge calls from START and compare them with the diagram.
- If compile() raises Found edge ending at unknown node check the spelling of node names in your edges.
- Switch to a conditional edge the moment the next step depends on the data. Do not hide if checks inside a node to skip work.

> **Common mistake**
> 
> Registering a node with add_node and forgetting to connect it with add_edge. The graph compiles and runs without any error but that node is silently skipped. Print the diagram to catch it.

---

## 13. Summary

Edges connect nodes and decide what runs next. A fixed edge added with add_edge always leads to the same next node.

- A node runs only if an edge leads into it. Unknown node names in edges fail at compile time.
- Several fixed edges from one node run their targets in parallel. Conditional edges choose at runtime.
- add_sequence is a shortcut for a straight line of nodes.
- The next topic covers State which is the shared data that flows along these edges from node to node.

