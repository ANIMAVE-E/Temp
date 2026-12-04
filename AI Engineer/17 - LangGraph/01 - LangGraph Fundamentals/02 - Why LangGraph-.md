# Why LangGraph?

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/why-langgraph

The previous topic explained what LangGraph is. This topic makes the case for why you would reach for it instead of plain Python loops and if statements around LLM calls, and when you should not.

The honest answer is that LangGraph earns its place once an application needs more than one straightforward LLM call: loops, branches, memory across requests, human approval or recovery after a crash. Below that level a direct API call is simpler. Match the tool to the need, the same principle you applied when choosing between a script and a full web framework.

![A fragile chain of if statements becoming through LangGraph a structured testable graph](../images/why-langgraph/1786062636996-677952671.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team chained several LLM calls together with nested if statements to build a loan document checker. Within weeks a new engineer could not tell what happened for a given input without running it and guessing. Adding a simple requirement such as asking the user for a missing PAN number and continuing later meant saving half finished state by hand in Redis. Rebuilding the same logic as a LangGraph graph made the flow visible, every step became a named node that could be tested alone, and the pause and resume came from LangGraph's checkpointer instead of custom code.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Plain conditional chaining works for three steps. As soon as the workflow has loops, error paths, memory between requests and a human approval step, the hand written version grows into a tangle of flags, while loops and ad hoc storage. That code is fragile, hard to test and slow to change, and bugs show up as agents that loop forever or forget context.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> LangGraph replaces that tangle with a graph whose structure you can see, plus ready made infrastructure for the hard parts: persistence, interrupts for human input, streaming and retries. It is worth the learning curve once your workflow has that complexity.

---

## 2. Core Concepts

### 2.1 Loops and retries

A manual chain expresses a loop with a while statement, counters and break conditions mixed into the LLM code. LangGraph expresses it as a conditional edge from a check node back to an earlier node, with the stopping rule in one small routing function. The loop is part of the structure, so it shows up in diagrams, traces and tests.

### 2.2 Visual inspectable structure

A compiled graph can be drawn. graph.get_graph().draw_mermaid() returns a Mermaid diagram of nodes and edges, and streaming shows which node produced which update. Anyone can see the flow of the application at a glance instead of reading buried conditional logic. Graph visualisation gets its own topic in the Observability module.

### 2.3 Testability of individual steps

Each node is a plain function that takes state and returns updates, so you can unit test it alone with a hand made state dict, the same unit testing approach used in the earlier FastAPI track. Routing functions are also small pure functions that are easy to test for every branch.

### 2.4 Persistence, human input and streaming

The features that are hardest to build by hand come built in. A checkpointer saves state after every step under a thread ID, so a conversation continues across requests and a crashed run can resume. An interrupt pauses a graph to wait for a human and resumes it later. Streaming sends each node's update or each LLM token to the user as it happens. Each of these has its own module later in this track.

### 2.5 When it is not needed

A single one shot LLM call, such as summarising a paragraph or classifying a ticket, does not need any of this. A short fixed sequence of two or three calls with no loops and no memory is also fine as plain functions. Adding LangGraph there is pure overhead.

| Scenario | Best fit |
|---|---|
| One shot LLM call | Direct API call |
| Fixed sequence of two or three calls | Plain functions |
| Loops, retries or branching on results | LangGraph |
| Conversation memory across requests | LangGraph with a checkpointer |
| Human approval before an action | LangGraph with interrupts |
| Standard tool calling agent | LangChain create_agent, which runs on LangGraph |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deciding whether to reach for LangGraph**
> 
> - Ask whether the workflow needs more than one LLM call.
> - Ask whether it needs to loop, retry or branch based on a result.
> - Ask whether it must remember state across requests, pause for a human or survive a restart.
> - If any answer is yes, model it as a LangGraph graph. If all are no, a direct LLM call or plain functions remain the simpler choice.

![Manual prompt chaining being hard to debug or extend](../images/why-langgraph/1786062639253-879894224.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Loops and retries, visible structure, testable nodes and built in persistence are the concrete benefits LangGraph gives over manual chaining. The diagram below summarises the first two, which you will feel first as a beginner.

![LangGraph benefits loops and retries and visual inspectable structure](../images/why-langgraph/1786062640910-396840234.png)

---

## 5. Examples

### 5.1 A simple example

Here is a code generation retry loop written by hand. It works, but the loop, the attempt counter and the stopping rule are mixed together, and nothing records what happened at each step.

```python
def generate_code(attempt):
    return "print('hi')" if attempt >= 3 else "print('hi'"


def passes_syntax_check(code):
    try:
        compile(code, "<generated>", "exec")
        return True
    except SyntaxError:
        return False


attempt = 0
code = ""
while attempt < 5:
    attempt += 1
    code = generate_code(attempt)
    if passes_syntax_check(code):
        break
print(f"manual loop: {attempt} attempts, valid={passes_syntax_check(code)}")
```

```text
manual loop: 3 attempts, valid=True
```

### 5.2 A slightly bigger example

The same logic as a LangGraph graph. generate_code and syntax_check are separate nodes, the loop is a conditional edge, and graph.stream with stream_mode="updates" prints every node's update so you can see the whole run.

```python
from typing import TypedDict

from langgraph.graph import StateGraph, START, END


class State(TypedDict):
    attempt: int
    code: str
    valid: bool


def generate_code(state: State) -> dict:
    attempt = state["attempt"] + 1
    code = "print('hi')" if attempt >= 3 else "print('hi'"
    return {"attempt": attempt, "code": code}


def syntax_check(state: State) -> dict:
    try:
        compile(state["code"], "<generated>", "exec")
        return {"valid": True}
    except SyntaxError:
        return {"valid": False}


def route(state: State) -> str:
    if state["valid"] or state["attempt"] >= 5:
        return END
    return "generate_code"


builder = StateGraph(State)
builder.add_node("generate_code", generate_code)
builder.add_node("syntax_check", syntax_check)
builder.add_edge(START, "generate_code")
builder.add_edge("generate_code", "syntax_check")
builder.add_conditional_edges("syntax_check", route, ["generate_code", END])

graph = builder.compile()
for step in graph.stream({"attempt": 0, "code": "", "valid": False}, stream_mode="updates"):
    print(step)
```

```text
{'generate_code': {'attempt': 1, 'code': "print('hi'"}}
{'syntax_check': {'valid': False}}
{'generate_code': {'attempt': 2, 'code': "print('hi'"}}
{'syntax_check': {'valid': False}}
{'generate_code': {'attempt': 3, 'code': "print('hi')"}}
{'syntax_check': {'valid': True}}
```

Passing the list ["generate_code", END] to add_conditional_edges tells LangGraph which nodes the router can return, so the graph diagram shows both paths.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant needed to retry code generation up to three times if the first attempt failed a syntax check or a test run. As nested Python the retry logic, logging and error handling were spread across one long function. As a LangGraph graph it became a generate node, a test node and one conditional edge. Because the graph used a checkpointer the team could open any failed run, see the state after each attempt and replay it from a chosen step while debugging.

---

## 6. Code Implementation

This loop retries a task until it succeeds on the third attempt. The conditional edge returns END to stop or the node name to loop.

```python
from langgraph.graph import StateGraph, START, END
from typing import TypedDict

class State(TypedDict):
    attempt: int
    success: bool

def try_task(state: State) -> dict:
    attempt = state["attempt"] + 1
    success = attempt >= 3
    return {"attempt": attempt, "success": success}

def should_retry(state: State) -> str:
    return END if state["success"] else "try_task"

builder = StateGraph(State)
builder.add_node("try_task", try_task)
builder.add_edge(START, "try_task")
builder.add_conditional_edges("try_task", should_retry)

graph = builder.compile()
result = graph.invoke({"attempt": 0, "success": False})
print(result)
```

```text
{'attempt': 3, 'success': True}
```

Persistence is the other big reason to use LangGraph. Compile the graph with a checkpointer and every invoke with the same thread_id continues from the saved state. A different thread_id starts fresh. InMemorySaver keeps data in memory for learning, while SQLite, Postgres and Redis checkpointers are covered in the Checkpointing module.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import StateGraph, START, END


class State(TypedDict):
    visits: int


def count_visit(state: State) -> dict:
    return {"visits": state.get("visits", 0) + 1}


builder = StateGraph(State)
builder.add_node("count_visit", count_visit)
builder.add_edge(START, "count_visit")
builder.add_edge("count_visit", END)
graph = builder.compile(checkpointer=InMemorySaver())

priya = {"configurable": {"thread_id": "priya"}}
print(graph.invoke({}, priya))
print(graph.invoke({}, priya))
print(graph.invoke({}, {"configurable": {"thread_id": "rahul"}}))
```

```text
{'visits': 1}
{'visits': 2}
{'visits': 1}
```

---

## 7. Libraries & Ecosystem

- LangGraph: StateGraph, add_conditional_edges for loops and branches, checkpointers for memory, interrupt for human input and stream for live updates.
- Plain Python: can express all of this, but you must build state storage, resume logic and step logging yourself.
- LangSmith: LangChain Inc.'s platform for tracing and visualising LangGraph runs, covered in the Observability module.
- LangChain create_agent: a ready made tool calling agent built on LangGraph for the common case.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Expresses loops and retries more clearly than nested conditional logic.
- Keeps a complex workflow visible as a graph you can draw and stream.
- Each node and router stays independently testable.
- Persistence, interrupts and streaming come built in instead of being hand written.

### 8.2 Limitations

- Unnecessary overhead for a single call or a short fixed sequence.
- Adds a modest learning curve: state, reducers, edges and compile.
- A poorly designed graph with vague node names can still be as confusing as a bad manual chain.

### 8.3 Alternatives to consider

For a simple linear sequence with no loops, branching or memory, plain sequential function calls are simpler. For a standard tool calling agent LangChain's create_agent gives you a LangGraph agent without writing the graph yourself.

---

## 9. Best Practices

- Reach for LangGraph deliberately once a workflow needs loops, branches, memory or human approval.
- Give nodes short clear names that describe one responsibility.
- Always put a maximum attempt count in retry loops so a bad model response cannot loop forever.
- Draw the graph with draw_mermaid() early to catch confusing structure.

---

## 10. Real Company Usage

LangChain's published case studies describe teams at companies such as Klarna, LinkedIn, Replit and Elastic adopting LangGraph for production agents, citing control over each step and built in persistence.

Coding assistants and research tools commonly need generate, check and retry loops, which map directly to nodes and a conditional edge.

A frequent pattern is a team prototyping with a single prompt or a hand written loop, then moving to LangGraph when they need memory across sessions, human review or reliable retries.

---

## 11. Hands-on Project

Run the retry loop and the checkpointer example, then combine them.

```python
from langgraph.graph import StateGraph, START, END
from typing import TypedDict

class State(TypedDict):
    attempt: int
    success: bool

def try_task(state: State) -> dict:
    attempt = state["attempt"] + 1
    success = attempt >= 3
    return {"attempt": attempt, "success": success}

def should_retry(state: State) -> str:
    return END if state["success"] else "try_task"

builder = StateGraph(State)
builder.add_node("try_task", try_task)
builder.add_edge(START, "try_task")
builder.add_conditional_edges("try_task", should_retry)

graph = builder.compile()
result = graph.invoke({"attempt": 0, "success": False})
print(result)
```

Run the script and confirm it prints {'attempt': 3, 'success': True}. Change the success condition to attempt >= 5 and confirm the attempt count changes. Then add a max_attempts rule in should_retry that stops at 4 even if success is still False, and compile the graph with InMemorySaver so you can call it again on the same thread_id and see the attempt count continue from the saved state.

---

## 12. Production Tips & Debugging

- If a workflow is hard to trace through nested conditionals that is a strong signal to model it as a graph.
- Do not reach for LangGraph out of habit for a single call use case.
- Every loop needs a stopping rule based on a counter as well as on success.
- LangGraph stops a run that exceeds its recursion limit with GraphRecursionError. Recent versions use a very high default (10,007 steps in langgraph 1.2), so a runaway loop can make thousands of LLM calls before stopping. Pass a lower limit such as {"recursion_limit": 25} in the config for agents and keep your own attempt counter.

> **Common mistake**
> 
> Writing a retry loop without a maximum attempt count. If the model never produces a valid answer the graph keeps looping and spending tokens until it hits the recursion limit and raises GraphRecursionError. Always add a counter to the state and check it in the router.

---

## 13. Summary

LangGraph turns fragile manual prompt chaining into a structured, visible and testable graph, and adds persistence, human input and streaming. It is worth the trade off once a workflow has loops, branches or memory.

- It shines for looping, retrying and branching workflows and for memory across requests.
- A simple single call or short fixed sequence does not need it.
- The next topic covers LangChain vs LangGraph and clarifies how the two libraries relate.

