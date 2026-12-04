# Loop Edge

*AI Engineer › LangGraph › Edges* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/loop-edge

Every graph shape covered so far moves strictly forward node to node never revisiting an earlier step. A loop edge breaks that pattern deliberately. It routes back to a node the graph already ran letting that node run again exactly the mechanism behind retry logic refinement passes or repeated tool calls.

A loop edge is just a conditional edge from the earlier topic where one of the possible destinations happens to be a node earlier in the graph instead of one further ahead. Nothing new mechanically but the implications are important enough to deserve its own topic.

![A node running a condition not yet met looping back or met and exiting the loop](../images/loop-edge/1786064752431-547087180.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A code generation agent needed to keep refining its output until a validation check passed. A loop edge sent the flow back to the generation node whenever validation failed and only proceeded onward once the code actually passed exactly modeling a real iterative refinement process.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many real tasks are not one-shot. They need repeated attempts refinement or retries until some condition is satisfied something a strictly forward-only graph cannot express.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A loop edge models genuinely iterative work repeating a step until a condition is satisfied instead of forcing every workflow into a strictly one-directional shape.

---

## 2. Core Concepts

### 2.1 A loop is a conditional edge pointing backward

Mechanically a loop edge is add_conditional_edges where one possible destination is a node that already ran earlier in the current graph run.

### 2.2 A clear exit condition is essential

The router function driving a loop must have a reachable condition for leaving the loop. Without one the graph does not literally run forever. It keeps looping until it hits the recursion limit and then fails with GraphRecursionError. By then a loop around an LLM node may already have made a large number of paid calls.

### 2.3 Tracking iteration count in state

A counter field in state incremented each time through the loop both helps debugging and enables a hard safety limit on how many times the loop can run.

### 2.4 A maximum iteration safety limit

Even with a genuine exit condition adding a maximum iteration count as a backup forces an exit if something unexpected keeps the natural condition from ever triggering.

| Component | Purpose |
|---|---|
| Exit condition | The genuine expected reason to stop looping |
| Iteration counter | Tracks how many times the loop has run |
| Maximum iteration limit | A safety net against an infinite loop |

### 2.5 recursion_limit is the outer safety net

recursion_limit is passed in the run config for example graph.invoke(inputs, {"recursion_limit": 10}). It counts steps across the whole graph and not loop passes alone so set it with some room above your own maximum. Older LangGraph releases defaulted to 25 while recent releases use a much higher default. Do not depend on the default. Set it yourself.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a loop edge**
> 
> - Add a counter field to state starting at zero.
> - Increment the counter inside the node that repeats.
> - Write a router function checking both the real exit condition and the counter against a maximum.
> - Route back to the repeating node if neither exit condition is met otherwise proceed onward.

Under the hood LangGraph runs a graph in steps. Each pass through the loop uses up at least one step. Every run has a recursion_limit which is the maximum number of steps allowed. If the graph has not reached END by then LangGraph raises GraphRecursionError instead of running forever.

![A loop edge needing a clear exit condition or it runs forever](../images/loop-edge/1786064754353-949486934.png)

---

## 4. Architecture & System Design

### 4.1 A safety limit backing up the real condition

A maximum iteration count in state acts as a backup safety net forcing an exit even if the intended exit condition somehow never triggers.

![A safety limit a maximum iteration count forcing an exit even if the condition never triggers](../images/loop-edge/1786064756002-611969458.png)

---

## 5. Examples

### 5.1 A simple example

A counter loop that runs add_one until the count reaches 3. The router sends the flow back to the same node or to END.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    count: int

def add_one(state: State) -> dict:
    print("count is now", state["count"] + 1)
    return {"count": state["count"] + 1}

def keep_going(state: State) -> str:
    return "again" if state["count"] < 3 else "stop"

builder = StateGraph(State)
builder.add_node("add_one", add_one)
builder.add_edge(START, "add_one")
builder.add_conditional_edges("add_one", keep_going, {"again": "add_one", "stop": END})

graph = builder.compile()
print(graph.invoke({"count": 0}))

# Output:
# count is now 1
# count is now 2
# count is now 3
# {'count': 3}
```

### 5.2 A slightly bigger example

A payment retry loop. It retries a flaky call up to MAX_ATTEMPTS times and exits early on success. A third outcome give_up runs a separate node. The last part shows recursion_limit acting as an outer safety net.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import GraphRecursionError

MAX_ATTEMPTS = 4

class State(TypedDict):
    attempts: int
    fails_before_success: int
    status: str

def call_payment_api(state: State) -> dict:
    attempt = state["attempts"] + 1
    ok = attempt > state["fails_before_success"]
    return {"attempts": attempt, "status": "success" if ok else "failed"}

def retry_or_stop(state: State) -> str:
    if state["status"] == "success":
        return "done"
    if state["attempts"] >= MAX_ATTEMPTS:
        return "give_up"
    return "retry"

def give_up(state: State) -> dict:
    return {"status": "gave up after max attempts"}

builder = StateGraph(State)
builder.add_node("call_payment_api", call_payment_api)
builder.add_node("give_up", give_up)
builder.add_edge(START, "call_payment_api")
builder.add_conditional_edges("call_payment_api", retry_or_stop, {
    "retry": "call_payment_api",
    "done": END,
    "give_up": "give_up",
})
builder.add_edge("give_up", END)
graph = builder.compile()

for fails in [2, 10]:
    result = graph.invoke({"attempts": 0, "fails_before_success": fails, "status": ""})
    print(fails, result["attempts"], result["status"])

try:
    graph.invoke({"attempts": 0, "fails_before_success": 10, "status": ""}, {"recursion_limit": 3})
except GraphRecursionError:
    print("recursion_limit of 3 stopped the run first")

# Output:
# 2 3 success
# 10 4 gave up after max attempts
# recursion_limit of 3 stopped the run first
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A data cleaning agent looped over rows applying corrections checking after each pass whether any errors remained. The loop continued until a pass found zero remaining errors or until a maximum of five passes was reached whichever came first.

---

## 6. Code Implementation

A loop edge refining a guess until it reaches a target value or hits a maximum attempt count.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    guess: int
    target: int
    attempts: int

def adjust_guess(state: State) -> dict:
    new_guess = state["guess"] + 3
    return {"guess": new_guess, "attempts": state["attempts"] + 1}

def should_continue(state: State) -> str:
    if state["guess"] >= state["target"] or state["attempts"] >= 10:
        return "done"
    return "loop"

builder = StateGraph(State)
builder.add_node("adjust_guess", adjust_guess)
builder.add_edge(START, "adjust_guess")
builder.add_conditional_edges("adjust_guess", should_continue, {
    "loop": "adjust_guess",
    "done": END,
})

graph = builder.compile()
result = graph.invoke({"guess": 0, "target": 20, "attempts": 0})
print(result)

# Output:
# {'guess': 21, 'target': 20, 'attempts': 7}
```

The guess ends at 21 and not 20 because it moves in steps of 3. The router checks greater than or equal to the target so the loop still stops. Had it checked for an exact match with == the natural condition would never be true and only the attempts limit of 10 would end the loop. This is exactly why the backup limit matters.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph using the same add_conditional_edges mechanism from the Conditional Edge topic for looping.
- A plain integer counter field in state the standard way to track and cap iterations.
- LangGraph's recursion_limit set per run in the config such as graph.invoke(inputs, {"recursion_limit": 25}). When the graph takes more steps than this it raises GraphRecursionError from langgraph.errors.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Models genuinely iterative repeat-until-satisfied work naturally.
- Reuses the exact same conditional edge mechanism no new syntax to learn.
- A counter and maximum limit make runaway loops easy to prevent.

### 8.2 Limitations

- A missing or broken exit condition can cause a graph to loop far longer than intended.
- Loops add real cost each iteration through an LLM node means another model call and its associated latency.

### 8.3 Alternatives to consider

For a workflow needing to process many independent items rather than repeat the same step the Dynamic Edge topic covered earlier in this module fits that different shape better.

---

## 9. Best Practices

- Always include a maximum iteration safety limit alongside the intended natural exit condition.
- Track and log the iteration count during development to catch unexpectedly long loops early.
- Keep the repeating node's work focused since it will run multiple times and any inefficiency compounds.

---

## 10. Real Company Usage

The tool calling agent is the best known loop in LangGraph. The model node routes to the tools node when it asks for a tool and a normal edge brings the flow back to the model node. That cycle repeats until the model answers without a tool call. The prebuilt tools_condition router drives the exit.

Self correcting code generation and reflection graphs use the same shape. Generate then check then loop back to generate with the error message in state. Teams keep the maximum low such as three or five attempts and treat hitting it as an alert worth investigating rather than a silent stop.

Cost tracking is usually added early for loop heavy graphs because each extra pass through a model calling node is another billed API call and more waiting time for the user.

---

## 11. Hands-on Project

Here is a working loop edge simulating a self-correcting text cleanup process repeating until no more issues are found or a limit is hit.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    passes: int

def cleanup_pass(state: State) -> dict:
    cleaned = state["text"].replace("  ", " ")
    return {"text": cleaned, "passes": state["passes"] + 1}

def check_done(state: State) -> str:
    if "  " not in state["text"] or state["passes"] >= 5:
        return "done"
    return "loop"

builder = StateGraph(State)
builder.add_node("cleanup_pass", cleanup_pass)
builder.add_edge(START, "cleanup_pass")
builder.add_conditional_edges("cleanup_pass", check_done, {
    "loop": "cleanup_pass",
    "done": END,
})

graph = builder.compile()
result = graph.invoke({"text": "This   text   has    many     extra    spaces", "passes": 0})
print(result["text"])
print("Passes needed:", result["passes"])

# Output:
# This text has many extra spaces
# Passes needed: 3
```

Run this script and check both printed lines. Each pass collapses double spaces into single spaces. The text needed three passes before no double space remained so the loop stopped on its natural condition well before the safety limit of five.

---

## 12. Production Tips & Debugging

- If a run ends with GraphRecursionError look for a loop whose exit condition never triggers for that input. Print the counter and the field the router reads on each pass.
- Always log the iteration counter making it trivial to spot a loop that ran far more times than expected.
- Set the maximum iteration limit deliberately low enough to fail fast high enough for genuinely difficult cases to still succeed.

> **Common mistake**
> 
> Relying only on the natural exit condition and the default recursion limit. In recent LangGraph releases the default limit is very high so a loop around an LLM node can make thousands of paid calls before GraphRecursionError stops it. Keep your own counter with a small maximum and pass a sensible recursion_limit for each run.

---

## 13. Summary

A loop edge is a conditional edge routing back to an earlier node modeling iterative repeat-until-satisfied work.

- Always pair the real exit condition with a maximum iteration safety limit.
- Track iteration count in state for both debugging and safety enforcement.
- The next topic Parallel Edge covers running multiple nodes at the same time instead of one after another.

