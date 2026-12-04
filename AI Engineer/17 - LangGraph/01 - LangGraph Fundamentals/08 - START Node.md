# START Node

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/start-node

Every example in this module has used START without explaining it. This topic does that. START marks where a graph run begins.

START is not a node you write. It is a special constant from langgraph.graph whose value is the string __start__. It runs no code of its own. Its edges tell LangGraph which node or nodes to run first when you call invoke.

![graph.invoke called START identified the genuine defined first real node running](../images/start-node/1786062966893-899682398.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Aman added three nodes to a new graph and called compile. He assumed the first node he added would run first. Instead compile raised ValueError saying the graph must have an entrypoint. LangGraph never guesses the starting point from the order of add_node calls. One line add_edge(START, "intake") fixed it and made the entry point visible to anyone reading the code.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A graph with many nodes needs one clear answer to the question where does this begin? If the answer depends on the order of lines in a file a harmless refactor can change the behaviour of the whole app. An explicit entry point removes that risk.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> START gives every graph an explicit entry point. It is also where the input to invoke enters the graph. Later modules use START for routing and for parallel first steps so it is worth understanding properly now.

---

## 2. Core Concepts

### 2.1 START is a marker and not a node

You never write a function for START. When you call graph.invoke(input) LangGraph writes your input into the state at START and then follows the edges leaving START. The first real node sees the input as its state.

### 2.2 A graph needs at least one edge from START

add_edge(START, "first_node") tells LangGraph which node runs first. Most graphs have exactly one such edge. You may add more. Two fixed edges from START make both target nodes run in parallel in the first step. You can also use add_conditional_edges(START, route) so that a routing function picks the first node based on the input.

### 2.3 Importing START

START is imported from langgraph.graph together with StateGraph and END. The older helper builder.set_entry_point("node") still works and does the same thing as add_edge(START, "node"). Current docs prefer the START edge because it reads like every other edge.

### 2.4 What happens without a START edge

If no edge leaves START then compile() raises ValueError with the message Graph must have an entrypoint. The mistake is caught before anything runs which is far better than a silent failure. The Graph Compilation topic later in this module covers the other checks compile() runs.

| Way to set the entry | Code | When to use |
|---|---|---|
| One fixed edge | add_edge(START, "intake") | Almost every graph |
| Several fixed edges | add_edge(START, "a") and add_edge(START, "b") | Independent first steps that can run in parallel |
| Conditional edge | add_conditional_edges(START, route) | The first step depends on the input |
| Older helper | set_entry_point("intake") | Old code. Same as one fixed edge |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using START correctly**
> 
> - Import START from langgraph.graph.
> - Register your nodes with add_node.
> - Add an edge from START to the first node or a conditional edge from START if the first step depends on the input.
> - Compile. LangGraph checks that at least one edge leaves START.
> - Call invoke. Your input enters at START and flows to the first node.

![START being genuinely a marker not real executable code](../images/start-node/1786062969042-487214628.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

In the compiled graph START appears as a node named __start__. You will see it in draw_mermaid() output and in traces. It is the source of every run. Most graphs keep one clear edge from START to an intake or router node. That gives readers one obvious place to begin reading the flow.

---

## 5. Examples

### 5.1 A simple example

START and END are plain string constants. Printing them shows the reserved names LangGraph uses inside the graph. This is also why you cannot name your own node __start__ or __end__.

```python
from langgraph.graph import START, END

print(START)
print(END)

# Output:
# __start__
# __end__
```

### 5.2 A slightly bigger example

Here the START edge is missing on purpose. compile() fails with a clear message that tells you exactly what to add.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    message: str

def intake(state: State) -> dict:
    return {"message": f"Received: {state['message']}"}

builder = StateGraph(State)
builder.add_node("intake", intake)
builder.add_edge("intake", END)

try:
    builder.compile()
except ValueError as err:
    print("ValueError:", err)

# Output:
# ValueError: Graph must have an entrypoint: add at least one edge from START to another node
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A multilingual support bot gets questions in Hindi and English. Instead of a fixed first node the team routes straight from START with a conditional edge. A small function looks at the input and picks the Hindi or English flow. No extra router node is needed and the trace starts directly in the right branch. Section 11 builds a small version.

---

## 6. Code Implementation

A minimal graph with the START edge in place. The input dict enters at START and the intake node is the first to see it.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    message: str

def intake(state: State) -> dict:
    return {"message": f"Received: {state['message']}"}

builder = StateGraph(State)
builder.add_node("intake", intake)
builder.add_edge(START, "intake")
builder.add_edge("intake", END)

graph = builder.compile()
print(graph.invoke({"message": "hello"}))

# Output:
# {'message': 'Received: hello'}
```

---

## 7. Libraries & Ecosystem

- langgraph.graph provides START and END and StateGraph.
- StateGraph.add_edge and add_conditional_edges both accept START as the source.
- set_entry_point and set_conditional_entry_point are older helpers that do the same as the START edges.
- graph.get_graph() shows START as the __start__ node in diagrams.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The entry point is explicit and never depends on the order of add_node calls.
- A missing entry point fails at compile time with a clear message.
- START works with fixed edges and conditional edges and parallel edges so it covers every way a graph can begin.

### 8.2 Limitations

- Beginners often forget it on their first graph though compile catches it at once.
- Several edges from START run in parallel. If you meant only one of them to run you need a conditional edge instead.

### 8.3 Alternatives to consider

There is no replacement for an entry point but there are several ways to set it. Use a plain START edge in most graphs. Use a conditional edge from START when the very first step depends on the input. You may still meet set_entry_point in older tutorials and it means the same thing.

---

## 9. Best Practices

- Add the START edge right after registering nodes so you never forget it.
- Point START at a clearly named first node such as intake or router.
- Use a conditional edge from START only when the first step truly depends on the input.
- Prefer add_edge(START, ...) over set_entry_point in new code.

---

## 10. Real Company Usage

Every LangGraph app has at least one edge from START. The official tutorials begin every graph with add_edge(START, ...) right after the nodes are added.

Teams often name the first node intake or router so that a reader of the code or a trace knows exactly where requests enter.

The missing entrypoint error is one of the first errors most newcomers see. Its message tells you the exact fix.

---

## 11. Hands-on Project

Build a bot that routes straight from START. The routing function detect_language looks for a few common Hindi words and returns the name of the node to run first. Passing the list of possible targets helps LangGraph draw the graph correctly.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    reply: str

def detect_language(state: State) -> str:
    hindi_words = {"namaste", "kaise", "kya", "hai"}
    words = set(state["text"].lower().split())
    return "reply_hindi" if words & hindi_words else "reply_english"

def reply_hindi(state: State) -> dict:
    return {"reply": "Namaste! Main aapki kya madad kar sakta hoon?"}

def reply_english(state: State) -> dict:
    return {"reply": "Hello! How can I help you?"}

builder = StateGraph(State)
builder.add_node("reply_hindi", reply_hindi)
builder.add_node("reply_english", reply_english)
builder.add_conditional_edges(START, detect_language, ["reply_hindi", "reply_english"])
builder.add_edge("reply_hindi", END)
builder.add_edge("reply_english", END)

graph = builder.compile()
print(graph.invoke({"text": "Namaste aap kaise ho"})["reply"])
print(graph.invoke({"text": "Hi there"})["reply"])

# Output:
# Namaste! Main aapki kya madad kar sakta hoon?
# Hello! How can I help you?
```

Now replace the conditional edge with two fixed edges add_edge(START, "reply_hindi") and add_edge(START, "reply_english"). Both nodes now run in parallel in the first step and both try to write reply. LangGraph stops with InvalidUpdateError saying At key reply: Can receive only one value per step. That shows why a conditional edge is the right tool when only one first step should run. Reducers in the State Management module handle the case where parallel writes to one key are intended.

---

## 12. Production Tips & Debugging

- If compile() fails with Graph must have an entrypoint add an edge from START.
- If two first nodes run when you expected one or you see InvalidUpdateError on the first step check whether you added two fixed edges from START by mistake.
- Remember that the input to invoke is the state the first node sees. Missing keys in the input stay unset.
- Do not name your own nodes __start__ or __end__. Those names are reserved.

> **Common mistake**
> 
> Adding every node correctly and then forgetting add_edge(START, ...). compile() stops you with a ValueError. A related mistake is expecting the first add_node call to be the entry point. LangGraph never uses the order of add_node calls for that.

---

## 13. Summary

START is a special marker with the value __start__. Its edges decide which node runs first and it is where the input to invoke enters the graph.

- Every graph needs at least one edge from START or compile() raises ValueError.
- One fixed edge is the usual case. Several fixed edges run in parallel and a conditional edge picks the first node at runtime.
- set_entry_point is an older helper that does the same as add_edge(START, node).
- The next topic covers the END Node which marks where a run finishes.

