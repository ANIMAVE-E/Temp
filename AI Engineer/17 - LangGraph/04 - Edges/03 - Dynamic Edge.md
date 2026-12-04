# Dynamic Edge

*AI Engineer › LangGraph › Edges* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/dynamic-edge

A conditional edge from the previous topic picks one path from a fixed known set of labels decided when the graph is built. A dynamic edge goes further. It can send work to a number of destinations that is only known at runtime computed from the actual data in state.

LangGraph implements this through the Send object. Instead of a router function returning a single label it returns a list of Send objects each one specifying a target node and a custom piece of state for that specific run.

![A router returning a list of Send objects each targeting a node with its own state computed at runtime](../images/dynamic-edge/1786064696201-960235664.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A document review graph needed to process every page of an uploaded PDF independently but the number of pages varied per document. A dynamic edge sent one Send object per page to a page-processing node exactly matching however many pages that specific document actually had.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A fixed set of conditional labels cannot handle a genuinely variable number of items like processing every item in a list whose length is not known until the graph actually runs.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A dynamic edge handles a genuinely variable number of destinations computed from real data something a fixed conditional edge cannot express.

---

## 2. Core Concepts

### 2.1 The Send object

Send(node, arg) takes a target node name and the input for one run of that node. The arg is often a small dict like {"item": "apple"} and can follow its own TypedDict that is separate from the main graph state. Import it with from langgraph.types import Send.

### 2.2 A router returning a list of Send objects

Instead of returning one label a dynamic router function returns a list with one Send entry per destination and LangGraph runs the target node once for each entry.

### 2.3 The classic map pattern

This is commonly called the map pattern spreading work for each item in a list out to parallel runs of the same node then typically combining results afterward with a reducer.

### 2.4 Fixed labels versus computed destinations

A conditional edge chooses among labels known when the graph is built. A dynamic edge computes how many destinations exist and what data each one gets purely from runtime data.

| Edge Type | Number of Destinations |
|---|---|
| Conditional edge | Fixed known set of labels |
| Dynamic edge using Send | Computed at runtime can vary |

### 2.5 An empty list is allowed

If the router returns an empty list no worker runs at all and the graph moves on as if that branch did not exist. This is correct behaviour but later nodes must cope with an empty results list.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a dynamic edge**
> 
> - Write a router function reading a list-shaped field from state.
> - For each item in that list build a Send object targeting the worker node with that item's data.
> - Return the full list of Send objects from the router function.
> - LangGraph runs the worker node once per Send and a reducer combines their results.

Three details explain most of the behaviour. First the worker node receives the dict inside the Send as its input instead of the full graph state. Second whatever the worker returns is merged back into the main graph state through that state's reducers. Third all the Send runs created together execute in the same step so they can run in parallel.

![A Send object a target node name paired with custom state for that specific run](../images/dynamic-edge/1786064698186-513015286.png)

---

## 4. Architecture & System Design

### 4.1 Conditional versus dynamic edges

A conditional edge chooses from a fixed set of known labels while a dynamic edge computes the number of destinations at runtime from actual data.

![A conditional edge choosing from fixed known labels versus a dynamic edge with runtime-computed destinations](../images/dynamic-edge/1786064699775-292396454.png)

---

## 5. Examples

### 5.1 A simple example

Sending a rain alert to every city in a list. The worker gets only its own small input {"city": ...} and not the full graph state.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class State(TypedDict):
    cities: list
    alerts: Annotated[list, operator.add]

def send_alerts(state: State) -> list:
    return [Send("alert_city", {"city": c}) for c in state["cities"]]

def alert_city(task: dict) -> dict:
    return {"alerts": [f"Rain alert sent to {task['city']}"]}

builder = StateGraph(State)
builder.add_node("alert_city", alert_city)
builder.add_conditional_edges(START, send_alerts, ["alert_city"])
builder.add_edge("alert_city", END)

graph = builder.compile()
print(graph.invoke({"cities": ["Mumbai", "Pune", "Nagpur"], "alerts": []})["alerts"])
print(graph.invoke({"cities": [], "alerts": []})["alerts"])

# Output:
# ['Rain alert sent to Mumbai', 'Rain alert sent to Pune', 'Rain alert sent to Nagpur']
# []
```

### 5.2 A slightly bigger example

An order bill split into one Send per order line. Each run prices one line. A combine node after the workers adds the line totals. The normal edge from price_order to combine waits for every Send run of that step so combine runs only once.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class State(TypedDict):
    orders: list
    line_totals: Annotated[list, operator.add]
    grand_total: int

class OrderTask(TypedDict):
    name: str
    qty: int
    price: int

def split_orders(state: State) -> list:
    return [Send("price_order", order) for order in state["orders"]]

def price_order(task: OrderTask) -> dict:
    return {"line_totals": [task["qty"] * task["price"]]}

def combine(state: State) -> dict:
    return {"grand_total": sum(state["line_totals"])}

builder = StateGraph(State)
builder.add_node("price_order", price_order)
builder.add_node("combine", combine)
builder.add_conditional_edges(START, split_orders, ["price_order"])
builder.add_edge("price_order", "combine")
builder.add_edge("combine", END)

graph = builder.compile()
result = graph.invoke({
    "orders": [
        {"name": "chai", "qty": 4, "price": 20},
        {"name": "samosa", "qty": 6, "price": 15},
        {"name": "lassi", "qty": 2, "price": 50},
    ],
    "line_totals": [],
    "grand_total": 0,
})
print(result["line_totals"], result["grand_total"])

# Output:
# [80, 90, 100] 270
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A research assistant graph split a broad question into several sub-questions then used a dynamic edge to send each sub-question to a research node in parallel combining every sub-answer into a final report once all of them completed.

---

## 6. Code Implementation

A dynamic edge processing each item in a list with the same worker node.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class State(TypedDict):
    items: list
    results: Annotated[list, operator.add]

def dispatch(state: State) -> list:
    return [Send("process_item", {"item": item}) for item in state["items"]]

def process_item(state: dict) -> dict:
    return {"results": [state["item"].upper()]}

builder = StateGraph(State)
builder.add_node("process_item", process_item)
builder.add_conditional_edges(START, dispatch, ["process_item"])
builder.add_edge("process_item", END)

graph = builder.compile()
result = graph.invoke({"items": ["apple", "banana", "cherry"], "results": []})
print(result["results"])

# Output:
# ['APPLE', 'BANANA', 'CHERRY']
```

The third argument ["process_item"] lists every node the router can send to. LangGraph does not need it to run the graph but it uses it to validate and draw the graph so always pass it.

---

## 7. Libraries & Ecosystem

- langgraph.types.Send the object representing one dynamically targeted node run. Older code imports it from langgraph.constants which is deprecated since LangGraph 1.0.
- operator.add commonly used as the reducer combining results from every dynamic Send.
- LangGraph StateGraph running the target node once per Send object returned by the router.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles a genuinely variable number of items unlike a fixed set of conditional labels.
- Runs each item through the same worker node logic avoiding duplicated code for each case.
- Naturally supports parallel-style processing covered more fully in Module 14 Parallel Execution.

### 8.2 Limitations

- Slightly more complex to reason about than a simple conditional edge with a fixed set of labels.
- Combining results from many dynamic runs needs a properly configured reducer to avoid losing data.

### 8.3 Alternatives to consider

For a genuinely fixed small set of known paths a plain conditional edge from the previous topic is simpler and does not need the Send mechanism at all.

---

## 9. Best Practices

- Use a dynamic edge specifically when the number of destinations is genuinely unknown until runtime.
- Always give the field the worker runs write to a reducer such as operator.add. Without one LangGraph raises InvalidUpdateError as soon as two runs write in the same step.
- Keep the worker node itself simple and focused exactly like the single-responsibility guidance from the Simple Node topic.

---

## 10. Real Company Usage

The map-reduce how-to in the official LangGraph documentation is built on exactly this pattern. One node produces a list of subjects. A Send per subject runs a generation node for each one. A final node picks the best result.

Document pipelines use it per page or per chunk. Research agents use it per sub-question. Evaluation jobs use it per test case. In every case the list length is only known once the data arrives so hardcoding a fixed number of branches is not an option.

Teams running many Send tasks against a paid LLM API usually cap the fan out. The max_concurrency key in the run config limits how many tasks run at the same time so a 300 page PDF does not fire 300 API calls at once.

---

## 11. Hands-on Project

Here is a working graph dynamically dispatching a variable number of review tasks and combining their scores.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class State(TypedDict):
    submissions: list
    scores: Annotated[list, operator.add]

def dispatch_reviews(state: State) -> list:
    return [Send("review_submission", {"submission": s}) for s in state["submissions"]]

def review_submission(state: dict) -> dict:
    length_score = len(state["submission"])
    return {"scores": [{"submission": state["submission"], "score": length_score}]}

builder = StateGraph(State)
builder.add_node("review_submission", review_submission)
builder.add_conditional_edges(START, dispatch_reviews, ["review_submission"])
builder.add_edge("review_submission", END)

graph = builder.compile()
result = graph.invoke({
    "submissions": ["short entry", "a much longer submission text here", "medium length one"],
    "scores": [],
})
for entry in result["scores"]:
    print(entry)

# Output:
# {'submission': 'short entry', 'score': 11}
# {'submission': 'a much longer submission text here', 'score': 34}
# {'submission': 'medium length one', 'score': 17}
```

Run this script and check the printed scores. The submissions list had three items and the dynamic edge started exactly three runs of review_submission with no hardcoded count anywhere in the graph. The results come back in the same order as the Send list because LangGraph applies the writes of one step in a fixed order.

---

## 12. Production Tips & Debugging

- If the graph fails with InvalidUpdateError check that the field the workers write to has a reducer such as operator.add.
- Test the router function returning Send objects directly confirming it builds the expected list for a given input.
- Keep each Send's custom state small and focused exactly what that specific worker run genuinely needs.
- Test with zero items one item and many items. An empty Send list means the worker never runs so make sure later code handles an empty results list.

> **Common mistake**
> 
> Forgetting the reducer on the field the worker runs write to. Without Annotated[list, operator.add] LangGraph raises InvalidUpdateError: At key 'results': Can receive only one value per step. The trap is that a test with a single item passes because only one run writes. The error appears only when two or more Send objects go out in the same step.

---

## 13. Summary

A dynamic edge built with Send objects routes to a number of destinations computed at runtime handling genuinely variable-sized work.

- A router function returns a list of Send objects instead of a single fixed label.
- Always pair dynamic edges with a proper reducer to combine results correctly.
- The next topic Loop Edge covers building a cycle where a graph revisits the same node repeatedly.

