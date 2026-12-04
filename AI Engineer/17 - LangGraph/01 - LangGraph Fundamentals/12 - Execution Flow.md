# Execution Flow

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/execution-flow-2

The earlier topics in this module covered the individual pieces of a graph: nodes and edges and state and the START and END markers. This topic ties them together. It walks through exactly what LangGraph does from the moment you call invoke to the moment you get the final state back.

A clear picture of this sequence makes debugging much easier. It also prepares you for the last two topics of the module. Graph Compilation explains how the builder becomes a runnable graph and Graph Invocation looks at the invoke call itself.

![graph.invoke called running node by node following genuine edges until END](../images/execution-flow-2/1786063188441-900659990.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Rohit built a loan helper graph with a check node and two branches. For a small amount he expected auto_approve to run but his logs showed manual_review. He had been reading the add_edge lines and guessing the order. Once he printed each node name as it ran he saw the router function was comparing the amount as a string. The string "900" was greater than "5000" in text order so the router sent it to review. The bug took five minutes to find once he traced the real execution instead of guessing it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A graph with branches and loops can take a different path for every input. If you cannot say which nodes ran and in what order then a wrong answer from an agent turns into guesswork. Support tickets pile up and nobody can explain why one customer got a different result from another.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Once you understand the execution loop you can predict what a graph will do. You know which node runs next and what state it will see. You know why two parallel nodes cannot see each other's output and why a loop can stop with a recursion error. Every later topic on routing and parallel nodes and checkpoints builds on this loop.

---

## 2. Core Concepts

### 2.1 Execution starts at START

When you call graph.invoke(input) LangGraph first writes your input into the state. Then it looks at every edge that leaves START. The nodes at the end of those edges are scheduled to run first. Usually there is one such node but there can be several.

### 2.2 The graph runs in steps called supersteps

LangGraph runs a graph as a series of steps. In each step every node that is scheduled runs once. If two nodes are scheduled together they run in the same step and LangGraph may run them in parallel. The official docs call each of these steps a superstep. The name comes from the Pregel system at Google that inspired this design.

### 2.3 Updates are merged at the end of each step

A node reads the state as it was at the start of the step and returns a partial update such as {"value": 6}. LangGraph collects the updates from every node in that step and merges them into the state when the step ends. This has a direct consequence. Two nodes in the same step cannot see each other's updates. A node only sees what earlier steps wrote.

### 2.4 Edges pick the next step and execution stops when nothing is left

After the merge LangGraph follows the edges of the nodes that just ran. A normal edge always schedules its target. A conditional edge calls your router function with the new state and schedules whatever node name it returns. An edge to END schedules nothing. When a step finishes and no node is scheduled the run is over and invoke returns the final state.

### 2.5 The recursion limit stops runaway loops

A loop that never reaches END would run forever. LangGraph counts steps and raises GraphRecursionError when the count passes the recursion_limit in the run config. You can set it per call with config={"recursion_limit": 50}. The default value has changed across LangGraph versions so set it yourself when a loop is expected.

| Execution Moment | What LangGraph Does |
|---|---|
| invoke is called | Writes the input into the state and schedules the nodes after START |
| A step runs | Runs every scheduled node once with the state from the start of the step |
| A step ends | Merges all returned updates into the state |
| Edges are followed | Normal edges schedule their target and conditional edges call the router |
| Nothing is scheduled | The run ends and invoke returns the final state |
| Too many steps | GraphRecursionError is raised |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow of one graph run**
> 
> - invoke writes the input into the state.
> - The nodes connected from START are scheduled for the first step.
> - Each scheduled node runs once and returns a partial update.
> - At the end of the step all updates are merged into the state.
> - Edges from the nodes that ran decide which nodes are scheduled next.
> - Steps repeat until no node is scheduled or the recursion limit is hit.
> - invoke returns the final merged state.

![START then node one running then node two running then END a genuine exact sequence](../images/execution-flow-2/1786063190451-251444106.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows one step of the loop. The current state goes into the running node. The node returns only the keys it changed. The merge happens before the next node starts so the next node always sees a complete and up to date state.

![At every step the genuine current state passed in an update genuinely merged out](../images/execution-flow-2/1786063192015-885270031.png)

### 4.2 Why the step model is useful

Merging at step boundaries gives LangGraph clean points where the whole state is consistent. The Checkpointing module saves the state at these points so a run can pause and resume. The Human in the Loop module interrupts between steps. The Parallel Execution module runs nodes of the same step at the same time. All three features depend on the loop described here.

---

## 5. Examples

### 5.1 A simple example

A straight line graph with a print statement inside each node. This is the quickest way to watch the execution order.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    value: int

def step_one(state: State) -> dict:
    print("Running step_one, value:", state["value"])
    return {"value": state["value"] + 1}

def step_two(state: State) -> dict:
    print("Running step_two, value:", state["value"])
    return {"value": state["value"] * 2}

builder = StateGraph(State)
builder.add_node("step_one", step_one)
builder.add_node("step_two", step_two)
builder.add_edge(START, "step_one")
builder.add_edge("step_one", "step_two")
builder.add_edge("step_two", END)

graph = builder.compile()
result = graph.invoke({"value": 5})
print("Final result:", result)
```

Output:

```text
Running step_one, value: 5
Running step_two, value: 6
Final result: {'value': 12}
```

step_one saw 5 and returned 6. The merge happened before step_two ran so step_two saw 6 and returned 12.

### 5.2 A slightly bigger example

A branching graph where a conditional edge picks one of two paths. The same graph is invoked twice with different amounts so you can see each path. Note that amount is an integer here. Comparing numbers as strings was the bug in Rohit's story.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    amount: int
    route: str

def check(state: State) -> dict:
    print("check: amount is", state["amount"])
    return {}

def auto_approve(state: State) -> dict:
    print("auto_approve ran")
    return {"route": "auto"}

def manual_review(state: State) -> dict:
    print("manual_review ran")
    return {"route": "manual"}

def pick(state: State) -> str:
    return "auto_approve" if state["amount"] <= 5000 else "manual_review"

builder = StateGraph(State)
builder.add_node("check", check)
builder.add_node("auto_approve", auto_approve)
builder.add_node("manual_review", manual_review)
builder.add_edge(START, "check")
builder.add_conditional_edges("check", pick)
builder.add_edge("auto_approve", END)
builder.add_edge("manual_review", END)

graph = builder.compile()
print(graph.invoke({"amount": 1200, "route": ""}))
print(graph.invoke({"amount": 25000, "route": ""}))
```

Output:

```text
check: amount is 1200
auto_approve ran
{'amount': 1200, 'route': 'auto'}
check: amount is 25000
manual_review ran
{'amount': 25000, 'route': 'manual'}
```

Only one branch runs per invoke. The node on the other branch is never scheduled so it never runs at all.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> In production print statements are replaced by structured logs. A common pattern is to log the node name and a request ID at the start of every node using the habits from the Logging module of the FastAPI part of this course. When a user reports a strange answer the team filters the logs by that request ID and reads the exact path the run took. Tracing tools such as LangSmith show the same path visually and the Observability module covers them.

---

## 6. Code Implementation

You do not need print statements to see the execution order. graph.stream with stream_mode="updates" yields one item per node run. Each item maps the node name to the update that node returned.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    value: int

def step_one(state: State) -> dict:
    return {"value": state["value"] + 1}

def step_two(state: State) -> dict:
    return {"value": state["value"] * 2}

builder = StateGraph(State)
builder.add_node("step_one", step_one)
builder.add_node("step_two", step_two)
builder.add_edge(START, "step_one")
builder.add_edge("step_one", "step_two")
builder.add_edge("step_two", END)
graph = builder.compile()

for update in graph.stream({"value": 5}, stream_mode="updates"):
    print(update)
```

Output:

```text
{'step_one': {'value': 6}}
{'step_two': {'value': 12}}
```

This is the same run as in 5.1 but the trace now comes from LangGraph itself. The Streaming module covers the other stream modes in detail.

---

## 7. Libraries & Ecosystem

- CompiledStateGraph.invoke runs the full loop and returns the final state.
- CompiledStateGraph.stream with stream_mode="updates" yields each node's update as the run progresses.
- langgraph.errors.GraphRecursionError is raised when a run passes its recursion_limit.
- Python logging and LangSmith tracing help you follow execution in production. The Observability module covers both.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The step model is predictable. Given the state and the edges you can say which nodes run next.
- Merging at step boundaries keeps the state consistent and makes checkpoints and interrupts possible.
- Nodes in the same step can run in parallel with no extra code from you.

### 8.2 Limitations

- Nodes in the same step cannot see each other's updates. Code that expects to read a sibling's output will see the old value.
- The order in which parallel nodes print or log can change from run to run so never depend on it.
- Large graphs with many branches and loops are hard to trace by reading code alone. You need logs or a tracing tool.

### 8.3 Alternatives to consider

For learning print statements and stream_mode="updates" are enough. For production use structured logging inside nodes and a tracing tool such as LangSmith. These show every step with timings and inputs for each run.

---

## 9. Best Practices

- Trace a new graph with stream_mode="updates" before trusting it with real traffic.
- Return only the keys a node changed so the trace shows clearly what each node did.
- Set recursion_limit explicitly on any graph that contains a loop.
- If one node needs the output of another put them in different steps with an edge between them.

---

## 10. Real Company Usage

The LangGraph documentation describes this execution model directly. It explains supersteps and the Pregel inspiration in its section on the graph runtime.

LangSmith which is built by the same company as LangGraph displays a graph run as a tree of node runs. This is the step by step path described in this lesson.

Teams that run agents in production usually attach a request ID to every log line so they can rebuild the execution path of a single user request when something goes wrong.

---

## 11. Hands-on Project

This project shows three behaviours of the execution loop in one script. Two nodes run in the same step and cannot see each other. A loop runs three times through a conditional edge. A recursion limit stops a loop that would take too long.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import GraphRecursionError

class State(TypedDict):
    query: str
    web: str
    docs: str
    answer: str

def web(state: State) -> dict:
    print(f"web sees docs={state.get('docs')!r}")
    return {"web": f"web hits for {state['query']}"}

def docs(state: State) -> dict:
    print(f"docs sees web={state.get('web')!r}")
    return {"docs": f"doc hits for {state['query']}"}

def merge(state: State) -> dict:
    return {"answer": f"{state['web']} + {state['docs']}"}

builder = StateGraph(State)
builder.add_node("web", web)
builder.add_node("docs", docs)
builder.add_node("merge", merge)
builder.add_edge(START, "web")
builder.add_edge(START, "docs")
builder.add_edge("web", "merge")
builder.add_edge("docs", "merge")
builder.add_edge("merge", END)
graph = builder.compile()
print(graph.invoke({"query": "GST rates"})["answer"])

class Counter(TypedDict):
    attempts: int

def try_again(state: Counter) -> dict:
    return {"attempts": state["attempts"] + 1}

def route(state: Counter) -> str:
    return END if state["attempts"] >= 3 else "try_again"

loop = StateGraph(Counter)
loop.add_node("try_again", try_again)
loop.add_edge(START, "try_again")
loop.add_conditional_edges("try_again", route)
loop_graph = loop.compile()

for update in loop_graph.stream({"attempts": 0}, stream_mode="updates"):
    print(update)

try:
    loop_graph.invoke({"attempts": -100}, config={"recursion_limit": 10})
except GraphRecursionError as e:
    print("Stopped:", str(e).splitlines()[0])
```

Output:

```text
docs sees web=None
web sees docs=None
web hits for GST rates + doc hits for GST rates
{'try_again': {'attempts': 1}}
{'try_again': {'attempts': 2}}
{'try_again': {'attempts': 3}}
Stopped: Recursion limit of 10 reached without hitting a stop condition. You can increase the limit by setting the `recursion_limit` config key.
```

The first two lines can appear in either order because web and docs run in the same step. Both print None because neither can see the other's update. merge runs once in the next step and sees both. In the loop each update is one step. The last invoke starts at minus 100 so it would need over a hundred steps and the limit of 10 stops it.

---

## 12. Production Tips & Debugging

- If a result looks wrong trace the run with stream_mode="updates" or with logs before changing any code.
- If a node reads None for a key that another node writes check whether both nodes run in the same step.
- If you see GraphRecursionError look for a router that never returns END. Raise the limit only when the loop really needs more steps.
- Check the types your router compares. Numbers stored as strings compare in text order and send runs down the wrong branch.

> **Common mistake**
> 
> Assuming the execution order from reading the add_edge lines without tracing a real run. A conditional edge can send some inputs down a branch you did not expect and two parallel nodes never see each other's output.

---

## 13. Summary

A LangGraph run starts at START and proceeds in steps. In each step the scheduled nodes run and their updates are merged at the end of the step. Edges then pick the next nodes until nothing is left to run.

- Nodes in the same step see the state from the start of that step and not each other's updates.
- stream_mode="updates" shows the path a run took and recursion_limit stops runaway loops.
- The next topic covers Graph Compilation which turns the builder into the runnable graph that executes this loop.

