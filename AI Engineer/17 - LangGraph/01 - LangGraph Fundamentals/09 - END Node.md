# END Node

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/end-node

START from the previous topic marks where a graph begins. END is its mirror. It marks where a run finishes. When the run reaches END graph.invoke returns the final state to your code.

Like START it is not a node you write. END is a constant from langgraph.graph whose value is the string __end__. An edge or a routing function that points to END tells LangGraph that this path is done.

![The last real node finishing END reached graph.invoke genuinely returning](../images/end-node/1786063023226-241758214.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Sneha built a support graph with two outcomes. Simple issues were resolved by the bot and hard ones went to a human. She connected the resolve node to END and the escalate node to END. On a busy Monday the bot answered thousands of chats and every one of them finished cleanly no matter which path it took. Her teammate later added a retry loop and forgot to give it a way out. That graph ran until LangGraph stopped it with GraphRecursionError. A clear path to END is what makes a run finish.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An AI workflow that never finishes is worse than one that fails fast. It burns model credits and holds a user waiting and may hit a timeout without a useful message. Every path through a graph must have a clear and reachable finish.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> END marks where a run stops and invoke returns. Branching graphs and looping graphs both depend on it. A loop is only safe when some condition sends it to END.

---

## 2. Core Concepts

### 2.1 END is a marker and not a node

END runs no code. When the only nodes scheduled next are END the run is over. LangGraph then returns the full final state from invoke. In diagrams and traces END appears as __end__.

### 2.2 Many paths can lead to END

A branching graph can have several final nodes and each one can have its own edge to END. A routing function can also return END directly. That is how a loop decides to stop. One graph has one END but any number of arrows may point to it.

### 2.3 What if a path has no edge to END?

Older tutorials say compile fails when a node has no path to END. That is not how current LangGraph behaves. A node with no outgoing edge is a dead end and the run simply stops after it. The real danger is a loop where no condition ever routes to END. That run keeps going until it hits the recursion limit and LangGraph raises GraphRecursionError. You can set a lower limit per call with the config key recursion_limit.

### 2.4 What graph.invoke returns

When the run ends invoke returns the final state as a dict. Fields a path never wrote are simply missing from it. So code that reads the result should use result.get("field") for fields that only some paths set.

| Situation | What happens |
|---|---|
| Node has an edge to END | Run finishes after that node and invoke returns the state |
| Routing function returns END | Run finishes and invoke returns the state |
| Node has no outgoing edge at all | Run also finishes there but the intent is not visible in the code |
| Loop never routes to END | GraphRecursionError when the recursion limit is reached |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using END correctly**
> 
> - Import END from langgraph.graph alongside START.
> - List every final node on every branch of your sketch.
> - Add an edge from each final node to END.
> - For every loop write a routing function that returns END once a stop condition is true such as enough attempts.
> - Run the graph and read the final state returned by invoke.

![Path one and path two both genuinely leading to END](../images/end-node/1786063025215-46553966.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Picture every path in the graph as a road. Some roads are straight and some branch and some loop back. Every road must end at the same exit called END. When you design a graph trace each road with your finger. If one goes round in circles with no exit you have found a bug before writing any code. The recursion limit is LangGraph's safety net for the case you missed.

---

## 5. Examples

### 5.1 A simple example

One node with an edge to END. invoke returns the final state with both the input field and the field the node wrote.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    amount: int
    status: str

def pay(state: State) -> dict:
    return {"status": f"Paid Rs {state['amount']}"}

builder = StateGraph(State)
builder.add_node("pay", pay)
builder.add_edge(START, "pay")
builder.add_edge("pay", END)

result = builder.compile().invoke({"amount": 499})
print(result)

# Output:
# {'amount': 499, 'status': 'Paid Rs 499'}
```

### 5.2 A slightly bigger example

A loop that stops itself. The routing function keep_going sends the run back to tick until the count reaches 3 and then returns END. Passing the list of targets tells LangGraph that END is one of the possible next steps.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    count: int

def tick(state: State) -> dict:
    return {"count": state["count"] + 1}

def keep_going(state: State) -> str:
    return END if state["count"] >= 3 else "tick"

builder = StateGraph(State)
builder.add_node("tick", tick)
builder.add_edge(START, "tick")
builder.add_conditional_edges("tick", keep_going, ["tick", END])

print(builder.compile().invoke({"count": 0}))

# Output:
# {'count': 3}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support agent has two distinct finishes. One path resolves the issue directly. The other escalates to a human. Both final nodes have an edge to END so invoke always returns a clean final state and the calling API can send the right message to the customer. Section 6 shows this graph in code.

---

## 6. Code Implementation

A branching graph with two paths that both end at END. The route function picks the path and each final node has its own edge to END.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    issue: str
    resolved: bool
    outcome: str

def check_issue(state: State) -> dict:
    return {"resolved": "simple" in state["issue"]}

def resolve(state: State) -> dict:
    return {"outcome": "Resolved automatically"}

def escalate(state: State) -> dict:
    return {"outcome": "Escalated to a human agent"}

def route(state: State) -> str:
    return "resolve" if state["resolved"] else "escalate"

builder = StateGraph(State)
builder.add_node("check_issue", check_issue)
builder.add_node("resolve", resolve)
builder.add_node("escalate", escalate)
builder.add_edge(START, "check_issue")
builder.add_conditional_edges("check_issue", route, ["resolve", "escalate"])
builder.add_edge("resolve", END)
builder.add_edge("escalate", END)

graph = builder.compile()
print(graph.invoke({"issue": "simple password reset"}))
print(graph.invoke({"issue": "complex billing dispute"}))

# Output:
# {'issue': 'simple password reset', 'resolved': True, 'outcome': 'Resolved automatically'}
# {'issue': 'complex billing dispute', 'resolved': False, 'outcome': 'Escalated to a human agent'}
```

---

## 7. Libraries & Ecosystem

- langgraph.graph provides END together with START and StateGraph.
- Routing functions used with add_conditional_edges may return END to stop a loop or branch.
- langgraph.errors.GraphRecursionError is raised when a run hits its recursion limit without reaching END.
- set_finish_point("node") is an older helper that does the same as add_edge("node", END).

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives every run a clear and explicit finish point.
- Many branches can share one END which keeps diagrams simple.
- Routing to END from a function makes loop exits easy to read and test.

### 8.2 Limitations

- compile() does not check that every path reaches END. A missing exit in a loop only shows up at runtime as GraphRecursionError.
- Graphs with many branches need care so that every branch has a deliberate finish.
- Fields that only some paths write will be missing from the result of the other paths.

### 8.3 Alternatives to consider

A dead end node with no outgoing edge also stops the run but it hides your intent. Prefer an explicit edge to END. For loops the alternative to a good stop condition is only the recursion limit and that should be a safety net rather than the plan. Later modules on human in the loop show a third way a run can pause before END using an interrupt and resume later.

---

## 9. Best Practices

- Give every final node an explicit edge to END even though a dead end would also stop.
- Give every loop a stop condition based on state such as a counter or a quality check.
- Pass a sensible recursion_limit in the config for graphs with loops so a bug fails fast.
- Read optional fields from the result with result.get() because not every path sets them.

---

## 10. Real Company Usage

Agent loops in the official LangGraph examples follow this pattern. A routing function checks whether the model asked for another tool call and returns END when it did not. That single check is how a typical tool calling agent decides it is done.

Support and triage agents commonly have several outcome nodes such as resolved and escalated and refunded. Each one connects to END.

GraphRecursionError reports in forums and issue threads usually trace back to a loop whose stop condition can never become true.

---

## 11. Hands-on Project

Build the same retry loop twice. good_rule sends the run to END once the answer is good. broken_rule never does. The first graph stops after three attempts. The second runs until the recursion limit of 10 set in the config and then raises GraphRecursionError which the code catches.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import GraphRecursionError

class State(TypedDict):
    attempts: int
    answer: str

def try_answer(state: State) -> dict:
    attempts = state["attempts"] + 1
    return {"attempts": attempts, "answer": "good" if attempts == 3 else "weak"}

def good_rule(state: State) -> str:
    return END if state["answer"] == "good" else "try_answer"

def broken_rule(state: State) -> str:
    return "try_answer"

def build(rule):
    builder = StateGraph(State)
    builder.add_node("try_answer", try_answer)
    builder.add_edge(START, "try_answer")
    builder.add_conditional_edges("try_answer", rule, ["try_answer", END])
    return builder.compile()

print(build(good_rule).invoke({"attempts": 0}))

try:
    build(broken_rule).invoke({"attempts": 0}, {"recursion_limit": 10})
except GraphRecursionError:
    print("GraphRecursionError: END was never reached")

# Output:
# {'attempts': 3, 'answer': 'good'}
# GraphRecursionError: END was never reached
```

Change good_rule to also return END once attempts reaches 5 even if the answer is still weak. Then make try_answer always return weak and run it. The graph now stops at 5 attempts. That is the shape of a safe retry loop.

---

## 12. Production Tips & Debugging

- If you see GraphRecursionError look for a loop whose routing function can never return END.
- List every branch in your sketch and confirm each one reaches END.
- Print draw_mermaid() and check that every path leads to __end__.
- Remember END is only a marker. You never write a function for it and it never appears inside a node.

> **Common mistake**
> 
> Writing a retry loop that only exits when the answer is good. When the model keeps giving weak answers the loop never ends and burns credits until the recursion limit stops it. Always add a maximum attempts check that routes to END.

---

## 13. Summary

END is a special marker with the value __end__. When a run reaches it invoke returns the final state.

- Final nodes connect to END with add_edge and routing functions can return END.
- compile() does not force every path to reach END. A loop with no exit fails at runtime with GraphRecursionError.
- Every loop needs a stop condition and every branch needs a deliberate finish.
- The next topic covers StateGraph which is the builder class that ties nodes and edges and START and END together.

