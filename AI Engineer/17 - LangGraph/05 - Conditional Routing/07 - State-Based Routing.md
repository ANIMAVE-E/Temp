# State-Based Routing

*AI Engineer › LangGraph › Conditional Routing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/state-based-routing

Every routing pattern so far in this module checked essentially one current value such as a category or a confidence score or a classification. State-based routing looks at more than just the latest value. It considers the accumulated history in state like an iteration count or a list of prior attempts or several fields together.

This is the most general routing pattern in this module. It draws directly on the earlier State Management module and especially on reducers and accumulated fields. The decision reflects the graph's whole journey so far and not just its current snapshot.

![Accumulated state a router checking history not just the latest value reflecting the whole journey](../images/state-based-routing/1786065280673-681720442.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A code generation agent needed to know not just whether the latest attempt passed validation but how many attempts had already happened and whether the same error kept recurring. A state-based router checking both the attempt count and the error history decided whether to keep retrying try a different approach or give up entirely.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A decision based only on the latest value misses important context like whether this is the first attempt or the tenth or whether the same failure keeps repeating.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> State-based routing uses the graph's accumulated history not just its current snapshot to make a more informed decision about what happens next.

---

## 2. Core Concepts

### 2.1 Routing on accumulated fields

A state-based router reads a field that has been building up over multiple nodes like a growing list of attempts or a running counter rather than a value set fresh by the immediately preceding node.

### 2.2 Combining several fields into one decision

A state-based router can weigh multiple pieces of state together like both an attempt count and whether the same error type keeps recurring for a more nuanced decision than checking any single field alone.

### 2.3 This builds directly on reducers

The accumulated fields a state-based router reads are usually built with reducers from the Reducers topic in the State Management module. A field declared as Annotated[list, operator.add] grows each time a node returns a new item instead of being replaced. Without a reducer each node's update would overwrite the list and the router would only ever see the latest error.

### 2.4 Common use giving up after repeated failure

A very common state-based routing case is deciding to stop retrying not just because the latest attempt failed but because a maximum number of attempts tracked across the whole run has been reached.

| Routing Style | What It Considers |
|---|---|
| Single-value routing | Just the latest field |
| State-based routing | Accumulated fields reflecting the whole run so far |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building state-based routing**
> 
> - Design state fields that accumulate across nodes like a counter or a growing list using reducers where needed.
> - Update these fields consistently in every relevant node.
> - Write a router function reading these accumulated fields not just the latest single value.
> - Base the routing decision on the fuller picture these fields provide.

![Checking a retry count under the limit trying again at the limit giving up](../images/state-based-routing/1786065282532-656558790.png)

---

## 4. Architecture & System Design

### 4.1 Single value versus accumulated history

Single-value routing checks just the latest field while state-based routing considers the accumulated journey drawing a genuinely more complete picture for the decision.

![Single-value routing checking just the latest field versus state-based routing considering the whole accumulated journey](../images/state-based-routing/1786065284141-669835529.png)

---

## 5. Examples

### 5.1 A simple example

A router checking an accumulated attempt counter against a maximum and deciding whether to retry or give up.

```python
MAX_ATTEMPTS = 3

def route_retry(state: dict) -> str:
    if state["passed"]:
        return "done"
    if state["attempts"] >= MAX_ATTEMPTS:
        return "give_up"
    return "retry"

print(route_retry({"passed": False, "attempts": 1}))
print(route_retry({"passed": False, "attempts": 3}))
print(route_retry({"passed": True, "attempts": 2}))

# retry
# give_up
# done

```

### 5.2 A slightly bigger example

A router considering both an attempt count and an accumulated list of error types. It changes approach early if the same error keeps recurring and gives up only when the attempt limit is reached.

```python
from collections import Counter

def route_with_history(state: dict) -> str:
    if state["passed"]:
        return "done"
    counts = Counter(state["errors"])
    times = counts.most_common(1)[0][1]
    if times >= 2:
        return "change_approach"
    if state["attempts"] >= 5:
        return "give_up"
    return "retry"

print(route_with_history({"passed": False, "attempts": 2, "errors": ["SyntaxError", "TypeError"]}))
print(route_with_history({"passed": False, "attempts": 3, "errors": ["SyntaxError", "TypeError", "SyntaxError"]}))
print(route_with_history({"passed": False, "attempts": 5, "errors": ["A", "B", "C", "D", "E"]}))

# retry
# change_approach
# give_up

```

The second call is the interesting one. Only three attempts have happened but SyntaxError has appeared twice so trying the same thing again is unlikely to help. A plain counter could never notice that.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A negotiation agent tracked every offer and counteroffer in an accumulated list. Its router checked this whole history not just the latest offer to decide whether the negotiation was genuinely converging or stuck in a repeating pattern routing to escalation in the stuck case.

---

## 6. Code Implementation

A state-based router considering both an accumulated attempt count and an accumulated error history.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END

SIMULATED_ERRORS = ["timeout", "rate_limit", "timeout", "timeout"]
MAX_ATTEMPTS = 5

class State(TypedDict):
    attempts: int
    error_log: Annotated[list, operator.add]
    result: str

def try_operation(state: State) -> dict:
    attempt = state["attempts"] + 1
    if attempt > len(SIMULATED_ERRORS):
        return {"attempts": attempt, "result": "success"}
    return {"attempts": attempt, "error_log": [SIMULATED_ERRORS[attempt - 1]]}

def route_next(state: State) -> str:
    if state["result"] == "success":
        return "done"
    log = state["error_log"]
    same_error_twice_in_a_row = len(log) >= 2 and log[-1] == log[-2]
    if state["attempts"] >= MAX_ATTEMPTS or same_error_twice_in_a_row:
        return "give_up"
    return "retry"

def give_up(state: State) -> dict:
    return {"result": f"gave up after {state['attempts']} attempts, last error {state['error_log'][-1]}"}

builder = StateGraph(State)
builder.add_node("try_operation", try_operation)
builder.add_node("give_up", give_up)
builder.add_edge(START, "try_operation")
builder.add_conditional_edges("try_operation", route_next, {
    "retry": "try_operation",
    "give_up": "give_up",
    "done": END,
})
builder.add_edge("give_up", END)

graph = builder.compile()
result = graph.invoke({"attempts": 0, "error_log": [], "result": ""})
print(result)

```

Running it prints the final state below. Attempts one and two fail with different errors so the router retries. Attempts three and four both hit timeout so the router gives up after four attempts without waiting for the limit of five.

```text
{'attempts': 4, 'error_log': ['timeout', 'rate_limit', 'timeout', 'timeout'], 'result': 'gave up after 4 attempts, last error timeout'}
```

---

## 7. Libraries & Ecosystem

- operator.add or a custom reducer building the accumulated fields a state-based router reads.
- LangGraph StateGraph consuming a state-based router through the same add_conditional_edges mechanism as any other routing pattern.
- Standard Python list and counter logic everything needed to analyze accumulated history.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes a genuinely more informed decision by considering the whole run's history not just the latest step.
- Naturally supports sophisticated patterns like giving up after a repeating failure not just a raw count.
- Builds directly on reducers and state management concepts already covered earlier in this course.

### 8.2 Limitations

- Accumulated fields growing unbounded across a very long run can add real memory overhead.
- A router considering many accumulated fields together can become harder to test exhaustively.

### 8.3 Alternatives to consider

For a decision that genuinely only depends on the current step's immediate output the simpler if-else or multi-branch routing patterns covered earlier in this module are the more appropriate easier to reason about choice.

---

## 9. Best Practices

- Only accumulate the specific fields a state-based router genuinely needs avoiding unnecessary state growth.
- Test a state-based router with several different accumulated histories not just a single snapshot.
- Combine state-based routing with a hard iteration cap exactly like the safety limit from the earlier Loop Edge topic.

---

## 10. Real Company Usage

Agentic workflows involving retries refinement or negotiation commonly rely on state-based routing to make smarter decisions than a simple attempt counter alone could provide.

Teams building genuinely resilient retry logic frequently track not just how many times something failed but what specifically failed each time exactly the accumulated error history pattern shown here.

Agent frameworks expose the same idea in their own APIs. LangGraph's recursion_limit is a hard cap on total steps and the retry logic in many coding agents looks at which tests failed on earlier attempts before deciding whether another attempt is worth it.

---

## 11. Hands-on Project

Here is a working graph using state-based routing to decide whether a data validation process should keep retrying try a different strategy or give up.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    planned_errors: list
    attempts: int
    error_types: Annotated[list, operator.add]
    outcome: str

def validate_data(state: State) -> dict:
    attempt = state["attempts"] + 1
    if attempt > len(state["planned_errors"]):
        return {"attempts": attempt, "outcome": "validated successfully"}
    return {"attempts": attempt, "error_types": [state["planned_errors"][attempt - 1]]}

def route_next(state: State) -> str:
    if state["outcome"]:
        return "done"
    if state["error_types"].count("format_error") >= 2:
        return "try_different_strategy"
    if state["attempts"] >= 5:
        return "give_up"
    return "retry"

def try_different_strategy(state: State) -> dict:
    return {"outcome": "switched to manual validation after repeated format errors"}

def give_up(state: State) -> dict:
    return {"outcome": "validation abandoned after too many attempts"}

builder = StateGraph(State)
builder.add_node("validate_data", validate_data)
builder.add_node("try_different_strategy", try_different_strategy)
builder.add_node("give_up", give_up)
builder.add_edge(START, "validate_data")
builder.add_conditional_edges("validate_data", route_next, {
    "retry": "validate_data",
    "try_different_strategy": "try_different_strategy",
    "give_up": "give_up",
    "done": END,
})
builder.add_edge("try_different_strategy", END)
builder.add_edge("give_up", END)

graph = builder.compile()

scenarios = {
    "recovers": ["format_error", "missing_field"],
    "same error again": ["format_error", "missing_field", "format_error"],
    "keeps failing": ["missing_field", "timeout", "missing_field", "timeout", "missing_field"],
}
for name, planned in scenarios.items():
    result = graph.invoke({"planned_errors": planned, "attempts": 0, "error_types": [], "outcome": ""})
    print(f"{name}: {result['outcome']} (attempts: {result['attempts']})")

```

Run this script and it prints one line per scenario. The router reads the same accumulated error_types list each time but reaches three different decisions.

```text
recovers: validated successfully (attempts: 3)
same error again: switched to manual validation after repeated format errors (attempts: 3)
keeps failing: validation abandoned after too many attempts (attempts: 5)
```

In the second scenario format_error appears for the second time on attempt three so the router switches strategy before the attempt limit. In the third scenario no error repeats twice as format_error so the router keeps retrying until the hard limit of five attempts.

---

## 12. Production Tips & Debugging

- Log the full accumulated state a router considers during development making its eventual decision easy to trace.
- Keep accumulated fields bounded where possible trimming very long histories in an especially long-running graph.
- Test a state-based router against multiple different accumulated histories not just one since its whole value lies in handling varied situations well.

> **Common mistake**
> 
> Building a state-based router but testing it with only one accumulated history. A router whose decision depends on history must be tested with several different histories or some of its branches may never run as you saw in the hands-on project.

---

## 13. Summary

State-based routing considers accumulated history in state not just the latest value for a more informed routing decision.

- It builds directly on reducers and accumulated fields from the earlier State Management module.
- Reserve it for decisions genuinely needing more context than a single current value provides.
- This completes the Conditional Routing module. The next module Messages covers how conversational message history is structured and managed in LangGraph.

