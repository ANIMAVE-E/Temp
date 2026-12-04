# What is LangGraph?

*AI Engineer › LangGraph › LangGraph Fundamentals* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/what-is-langgraph

This track moves from the general orchestration ideas of the Orchestration Frameworks track and the agents you built in AI Agents & Tool Calling to one specific library used to build them: LangGraph. Everything you already know about LLM APIs, tools and FastAPI still applies, because a LangGraph agent is ordinary Python that often runs behind a FastAPI endpoint.

LangGraph is an open source library from LangChain Inc. for building LLM applications as graphs. Nodes are Python functions that do work, edges decide which node runs next, and a shared state object carries data between them. Because edges can point backwards and depend on results, a LangGraph application can loop, branch, retry and pause for a human in ways a single LLM call cannot. It is available for Python and JavaScript, is MIT licensed, and reached its 1.0 release in late 2025.

![A single LLM call becoming through LangGraph a controllable multi-step agent](../images/what-is-langgraph/1786062578413-108621303.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a customer support assistant for an online electronics store found that one LLM call could not handle a real conversation. The assistant had to look up the order, decide whether a refund applies, ask a clarifying question if the order ID was missing and sometimes hand over to a human. With LangGraph each of these became a node, and edges decided what happens next based on the result of the previous step. When the refund rules changed they edited one node instead of rewriting a giant prompt.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single LLM call takes a prompt and returns text. It cannot call your order database, check the result and call the model again. It cannot remember where it stopped if the server restarts. It cannot wait for a manager's approval before issuing a refund. Teams that tried to do all this with long prompts and hand written while loops ended up with code that was hard to test and harder to change.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> LangGraph gives you the control flow of a normal program (steps, branches, loops) plus features agents need: saved state through checkpointers, pausing for human input, streaming of intermediate steps and per node retries. You decide the structure, and the LLM decides only what you let it decide.

---

## 2. Core Concepts

### 2.1 A graph defined

A graph is a set of nodes connected by edges. In LangGraph you build it with a StateGraph object: you add nodes, add edges, then compile it into a runnable graph. Unlike a fixed chain the graph can contain cycles, so an agent can call a tool, look at the result and go back to the model as many times as needed.

### 2.2 Nodes do the work

A node is a Python function (or async function) that receives the current state and returns a dict of updates. It might call an LLM, run a tool, query a database or apply plain logic. Nodes are covered fully in the Nodes topic later in this module and in the Nodes module.

### 2.3 Edges decide what happens next

An edge connects one node to the next. A normal edge always goes to the same node. A conditional edge runs a small routing function on the state and picks the next node from its return value, which is how loops and branches are built. Edges are covered fully in the Edges topic.

### 2.4 State flows through the whole graph

State is a shared object, usually a TypedDict, that flows through the graph. Each node reads it and returns only the keys it wants to change, and LangGraph merges those updates into the state. State is covered fully in the State topic and in the State Management module.

| Building block | Role | In code |
|---|---|---|
| State | Shared data flowing through the graph | class State(TypedDict) |
| Node | One step of work | builder.add_node("name", function) |
| Edge | Decides what runs next | builder.add_edge("a", "b") |
| Conditional edge | Picks the next node from the state | builder.add_conditional_edges("a", router) |
| START and END | Entry and exit points of the graph | builder.add_edge(START, "a") |
| Compiled graph | The runnable result | graph = builder.compile() |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow understanding a LangGraph application**
> 
> - Define the state: the keys your application needs to remember, such as messages, the order ID or a draft answer.
> - Write each step as a node function that takes the state and returns updates.
> - Connect nodes with edges from START to END, using conditional edges where the next step depends on a result.
> - Compile the builder into a graph, optionally with a checkpointer for memory.
> - Run it with graph.invoke(input) or stream its steps with graph.stream(input).

![One prompt and one response unable to loop branch or retry](../images/what-is-langgraph/1786062580472-176734573.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Every LangGraph application starts at the special START node, runs through one or more nodes and finishes at END. The simplest graph is START, one node, END. Real agents add conditional edges, so the model node can route to a tool node and back again until the model decides it is finished.

![A graph starting at START a node running finishing at END](../images/what-is-langgraph/1786062582257-785030722.png)

---

## 5. Examples

### 5.1 A simple example

The smallest graph has one node between START and END. The code in section 6 builds exactly that: a greet node that turns a name into a greeting. It shows the four steps (state, node, edges, compile) without needing an API key.

### 5.2 A slightly bigger example

This graph uses a conditional edge to loop. The write_draft node adds four words per attempt, and the router sends the flow back to write_draft until the draft has at least 10 words. Replace the node with an LLM call and the router with a quality check and you have the core of a self correcting agent.

```python
from typing import TypedDict

from langgraph.graph import StateGraph, START, END


class State(TypedDict):
    draft: str
    attempts: int


def write_draft(state: State) -> dict:
    attempts = state["attempts"] + 1
    return {"draft": "word " * (attempts * 4), "attempts": attempts}


def check_length(state: State) -> str:
    words = len(state["draft"].split())
    print(f"attempt {state['attempts']}: {words} words")
    return "done" if words >= 10 else "retry"


builder = StateGraph(State)
builder.add_node("write_draft", write_draft)
builder.add_edge(START, "write_draft")
builder.add_conditional_edges("write_draft", check_length, {"retry": "write_draft", "done": END})

graph = builder.compile()
result = graph.invoke({"draft": "", "attempts": 0})
print("final attempts:", result["attempts"])
```

```text
attempt 1: 4 words
attempt 2: 8 words
attempt 3: 12 words
final attempts: 3
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A research assistant can be modelled as a LangGraph graph: a search node gathers sources, a summarise node writes an answer, and a check node decides whether the answer covers the question. If it does not, a conditional edge loops back to search with a refined query. A checkpointer saves state after every step so a long run can resume after a crash, and an interrupt lets an editor approve the final report. A single LLM call could not express this loop.

---

## 6. Code Implementation

A minimal LangGraph application with one node from START to END. Install it with pip install langgraph.

```python
from typing import TypedDict

from langgraph.graph import StateGraph, START, END


class State(TypedDict):
    message: str


def greet(state: State) -> dict:
    return {"message": f"Hello, {state['message']}!"}


builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_edge(START, "greet")
builder.add_edge("greet", END)

graph = builder.compile()
result = graph.invoke({"message": "Priya"})
print(result["message"])
```

```text
Hello, Priya!
```

- State is a TypedDict with one key, message.
- greet receives the state and returns a dict with only the keys it changes. LangGraph merges that dict into the state.
- add_edge(START, "greet") and add_edge("greet", END) define the only path through the graph.
- compile() checks the graph and returns a runnable object. invoke() runs it with the starting state and returns the final state.

---

## 7. Libraries & Ecosystem

- langgraph: the library this track covers, with StateGraph, START, END, checkpointers, interrupts and streaming.
- LangChain: a related library from the same company with model integrations and the high level create_agent function, which is itself built on LangGraph. The two are compared in the LangChain vs LangGraph topic.
- LangSmith: LangChain Inc.'s tracing, evaluation and deployment platform, often used to debug and host LangGraph applications. Covered in the Observability module.
- FastAPI: commonly used to serve a LangGraph agent behind an HTTP endpoint, covered in the APIs module.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Explicit control over loops, branches and retries in an AI workflow.
- Built in persistence through checkpointers, so conversations and long runs can resume.
- Human in the loop through interrupts that pause a graph and resume it later.
- Streaming of tokens and intermediate state for responsive user interfaces.
- A complex multi step agent becomes a graph you can draw, read and test node by node.

### 8.2 Limitations

- Adds structure and a learning curve compared with a single LLM call.
- A tiny one shot use case such as summarising one paragraph does not need it.
- Debugging a large graph needs tracing and care, covered later in the Observability module.
- It is a low level library, so you write more code than with a ready made agent function.

### 8.3 Alternatives to consider

For a single step task call the LLM API directly. For a standard tool calling agent LangChain's create_agent gives you a ready LangGraph based agent in a few lines. Other agent frameworks such as CrewAI, AutoGen and LlamaIndex workflows (seen in the Orchestration Frameworks track) are alternatives with different trade offs.

---

## 9. Best Practices

- Use LangGraph when a workflow needs loops, branches, memory, human approval or several steps.
- Keep each node focused on one clear responsibility.
- Design the state deliberately because it connects every node.
- Return only the keys a node changes rather than copying the whole state.
- Start with a small graph and add nodes as real requirements appear.

---

## 10. Real Company Usage

LangChain's published case studies describe companies such as Klarna, LinkedIn, Uber, Replit and Elastic using LangGraph for production agents such as customer support assistants, internal developer tools and coding agents.

Teams moving from a long prompt chain or a hand written while loop to LangGraph usually cite the same reasons: explicit control over each step, built in persistence and the ability to add human review without rewriting the agent.

LangGraph is maintained by LangChain Inc., the team behind LangChain, and since LangChain 1.0 the standard LangChain agent runs on LangGraph underneath. Learning LangGraph therefore also explains how most LangChain agents work internally.

---

## 11. Hands-on Project

Run the minimal graph yourself and then extend it.

```python
from typing import TypedDict

from langgraph.graph import StateGraph, START, END


class State(TypedDict):
    message: str


def greet(state: State) -> dict:
    return {"message": f"Hello, {state['message']}!"}


builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_edge(START, "greet")
builder.add_edge("greet", END)

graph = builder.compile()
result = graph.invoke({"message": "Priya"})
print(result["message"])
```

Run the script and confirm it prints Hello, Priya! Then change the input name. Next add a second node called shout that upper cases the message, connect greet to shout and shout to END, and confirm the output becomes HELLO, PRIYA! Finally print graph.get_graph().draw_mermaid() to see your graph as a Mermaid diagram.

---

## 12. Production Tips & Debugging

- If a node never runs check that an edge actually leads to it from START.
- If a key is missing from the result check that some node returns it or that it was in the input.
- Keep the state shape simple at first and add keys only when needed.
- While learning print the state inside nodes or use graph.stream() to see each step's update.

> **Common mistake**
> 
> Reaching for LangGraph for a single step LLM call that a direct API call handles just as well, or returning the whole state from every node, which makes bugs harder to trace when several nodes update the same keys.

---

## 13. Summary

LangGraph models an AI application as a graph of nodes, edges and shared state, giving explicit control over looping, branching, retrying and pausing, with persistence and streaming built in.

- Nodes do the work, edges decide what happens next and state flows through everything.
- Build with StateGraph, add nodes and edges, compile, then invoke.
- It fits multi step workflows rather than single shot LLM calls.
- The next topic covers Why LangGraph and goes deeper into when this matters.

