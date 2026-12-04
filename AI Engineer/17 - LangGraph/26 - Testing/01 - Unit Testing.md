# Unit Testing

*AI Engineer › LangGraph › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/unit-testing

Up to now every node in this course has been checked by running the whole graph and reading its final output. Unit Testing is more focused. You call a single node function directly with a small state dictionary and assert on exactly what it returns. There is no compiled graph and no LLM call and no other node involved.

This works because Module 3 defined nodes as plain Python functions that take state and return a partial update. The same goes for router functions from Module 5 and reducer functions from Module 2. All three are ordinary functions and all three can be unit tested with pytest like any other Python code.

![Unit Testing tests one node function in isolation no graph no LLM call needed](../images/unit-testing/1786094603105-98342604.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's validation node (like the ones in Module 20's Validation Errors topic) had a subtle bug with one edge case. The team only ever tested it by running the entire graph. Each run took a while and when it failed nobody could tell which node was at fault. A direct unit test for that one node with a crafted state dictionary found the bug in milliseconds.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Testing nodes only through full graph runs is slow. A failure does not say which node caused it. If any node calls a real model it also costs money on every run.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Unit tests call one node or router or reducer directly. They run in milliseconds and point straight at the function that broke. That makes it practical to run them on every commit.

---

## 2. Core Concepts

### 2.1 A node is just a function

As Module 3 showed a node is a plain Python function. It takes state (and optionally a config) and returns a dictionary of updates. You can call it directly in a test with no graph involved. A node that takes config is tested by passing a config dictionary as the second argument.

### 2.2 Crafting a minimal input state

A unit test builds only the state fields the node actually reads. It does not need a full realistic state from a real graph run. Small inputs keep the test readable. They also make clear which fields the node depends on.

### 2.3 Asserting on the returned update

The test asserts on exactly the dictionary the node returns. That is the partial update and not the merged state. Module 2's reducers apply the merge later during a real run. Compare the whole dictionary where you can so an unexpected extra key also fails the test. Use pytest.approx for floats because results like 1001 * 0.1 come out as 100.10000000000001.

### 2.4 What unit tests do not cover

A unit test says nothing about how nodes connect through Module 4's edges. It also cannot tell you whether a router's return value matches a real node name in the graph. That wiring is Integration Testing's job in the next topic.

### 2.5 Routers and reducers are units too

A router function from Module 5 takes state and returns the name of the next node. Test every branch of it directly. A custom reducer from Module 2 takes the old value and the new value and returns the merged value. Test it with duplicates and empty lists and other edge cases. Bugs in these small functions are common and very cheap to catch here.

### 2.6 Testing a node through the compiled graph

Sometimes you want the node exactly as the graph wraps it. A compiled graph exposes each node in graph.nodes. Calling graph.nodes["name"].invoke(state) runs only that node and returns its update. It is still a unit test but it uses the same registered function the graph runs.

| Test Type | Scope | Typical Speed |
|---|---|---|
| Unit test (this topic) | One node or router or reducer called directly | Milliseconds |
| Integration test (next topic) | Several nodes connected through the compiled graph | Milliseconds to seconds with mocks |
| End-to-end test (later in this module) | The full app with real services | Seconds or more |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow unit testing a single node**
> 
> - Import the node function directly without building a new graph.
> - Build a minimal state dictionary with only the fields that node reads.
> - Call the node with that state (and a config dictionary if it takes one).
> - Assert the returned dictionary matches the expected partial update.
> - Repeat with parametrized inputs to cover every edge case and every router branch.

![A plain state dict passed directly to the node function its return value asserted](../images/unit-testing/1786094605201-321180830.png)

---

## 4. Architecture & System Design

### 4.1 Testing the smallest possible unit

Each node stays testable in isolation because of Module 3's plain-function design. Keep it that way. A node that builds its own model client or reads global variables is hard to test. Pass such dependencies in through config or a factory function instead. Mock LLMs later in this module relies on exactly that.

A common layout is one nodes.py module holding node and router and reducer functions and a graph.py module that wires them together. Unit tests import from nodes.py. Integration tests import the compiled graph from graph.py.

---

## 5. Examples

### 5.1 A simple example

A small node that cleans the user's question. The test compares the whole returned dictionary. Run it with pytest -q.

```python
def clean_question(state: dict) -> dict:
    text = " ".join(state["question"].split())
    return {"question": text, "is_empty": text == ""}

def test_collapses_extra_spaces():
    result = clean_question({"question": "  where   is my  order? "})
    assert result == {"question": "where is my order?", "is_empty": False}

def test_flags_blank_question():
    assert clean_question({"question": "   "})["is_empty"] is True
```

```text
..                                                                       [100%]
2 passed in 0.00s
```

### 5.2 A slightly bigger example

A validation node and its router tested across many edge cases with pytest.mark.parametrize. One test function becomes seven test cases. The boundary values 100 and 101 and wrong types like "5" and None are where bugs usually hide.

```python
import pytest

def validate_order(state: dict) -> dict:
    qty = state.get("quantity")
    if not isinstance(qty, int):
        return {"valid": False, "error": "quantity must be a whole number"}
    if qty <= 0:
        return {"valid": False, "error": "quantity must be positive"}
    if qty > 100:
        return {"valid": False, "error": "quantity above 100 needs approval"}
    return {"valid": True, "error": None}

def route_after_validation(state: dict) -> str:
    return "place_order" if state["valid"] else "ask_user_to_fix"

@pytest.mark.parametrize(
    "quantity, valid, error",
    [
        (5, True, None),
        (100, True, None),
        (0, False, "quantity must be positive"),
        (-3, False, "quantity must be positive"),
        (101, False, "quantity above 100 needs approval"),
        ("5", False, "quantity must be a whole number"),
        (None, False, "quantity must be a whole number"),
    ],
)
def test_validate_order(quantity, valid, error):
    assert validate_order({"quantity": quantity}) == {"valid": valid, "error": error}

@pytest.mark.parametrize("valid, expected", [(True, "place_order"), (False, "ask_user_to_fix")])
def test_router(valid, expected):
    assert route_after_validation({"valid": valid}) == expected
```

```text
.........                                                                [100%]
9 passed in 0.00s
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team with dozens of nodes kept one test file per node module. The whole unit suite ran in under a second on every commit with no API keys set. When a refactor changed a router's return value from "review" to "needs_review" the router's unit test failed at once. The integration test that would have caught it indirectly took far longer to run.

---

## 6. Code Implementation

A unit test calling a node function directly. Comparing the full returned dictionary also catches extra or missing keys.

```python
def validate_order(state: dict) -> dict:
    if state["quantity"] <= 0:
        return {"valid": False, "error": "quantity must be positive"}
    return {"valid": True, "error": None}

def test_validate_order_rejects_zero_quantity():
    result = validate_order({"quantity": 0})
    assert result == {"valid": False, "error": "quantity must be positive"}

def test_validate_order_accepts_positive_quantity():
    result = validate_order({"quantity": 5})
    assert result == {"valid": True, "error": None}
```

```text
..                                                                       [100%]
2 passed in 0.00s
```

---

## 7. Libraries & Ecosystem

- pytest as the standard test runner with parametrize and approx and fixtures.
- pytest-cov for measuring which node branches the tests actually execute.
- pytest-asyncio or plain asyncio.run for testing async nodes from Module 3.
- Mock LLMs and Mock Tools later in this module (topics 3 and 4) for unit testing nodes that call a model or a tool.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Runs in milliseconds so the whole suite can run on every commit.
- Points directly at the node or router or reducer that broke.
- Needs no API keys or network for nodes without a model call so it is free and reliable.

### 8.2 Limitations

- Says nothing about whether nodes are wired correctly through Module 4's edges. That is Integration Testing's job.
- A node that calls an LLM or a tool still needs the Mock LLMs and Mock Tools topics later in this module.

### 8.3 Alternatives to consider

To check that nodes work together through the graph's real edges and routing use Integration Testing in the next topic. The two layers complement each other.

---

## 9. Best Practices

- Write a unit test for every node and router and custom reducer that has real logic.
- Keep each test's input state minimal and compare the whole returned dictionary.
- Use parametrize for edge cases and pytest.approx for floats.
- Pass models and clients in through config or a factory so nodes stay testable.

---

## 10. Real Company Usage

The LangChain open-source repositories keep tests/unit_tests and tests/integration_tests in separate folders. Unit tests run on every pull request without provider API keys. Tests that call real services are kept separate and run with credentials.

Google's testing blog post "Just Say No to More End-to-End Tests" (2015) suggested a split of roughly 70 percent unit tests and 20 percent integration tests and 10 percent end-to-end tests. The idea of a testing pyramid with many fast unit tests at the base applies directly to LangGraph nodes.

The LangGraph documentation's testing guide shows the same pattern taught here. Individual nodes are invoked through the compiled graph's nodes mapping and checked with pytest assertions.

---

## 11. Hands-on Project

Here is a working pytest suite for a small order graph. It tests a node that reads config and a custom reducer and an async node. It also tests one node through graph.nodes. Save the first block as nodes.py.

```python
import asyncio
from typing import Annotated, TypedDict
from langchain_core.runnables import RunnableConfig
from langgraph.graph import StateGraph, START, END

def merge_tags(existing: list[str], new: list[str]) -> list[str]:
    return existing + [t for t in new if t not in existing]

class State(TypedDict):
    total: float
    discount: float
    final_total: float
    tags: Annotated[list[str], merge_tags]

def calculate_discount(state: State, config: RunnableConfig) -> dict:
    rate = config["configurable"].get("discount_rate", 0.1)
    if state["total"] > 100:
        return {"discount": state["total"] * rate, "tags": ["discounted"]}
    return {"discount": 0.0, "tags": []}

def apply_discount(state: State) -> dict:
    return {"final_total": state["total"] - state["discount"]}

async def lookup_loyalty(state: State) -> dict:
    await asyncio.sleep(0)
    return {"tags": ["loyal"] if state["total"] > 500 else []}

builder = StateGraph(State)
builder.add_node("calculate_discount", calculate_discount)
builder.add_node("apply_discount", apply_discount)
builder.add_edge(START, "calculate_discount")
builder.add_edge("calculate_discount", "apply_discount")
builder.add_edge("apply_discount", END)
graph = builder.compile()
```

Save the second block as test_nodes.py in the same folder and run pytest -v test_nodes.py.

```python
import asyncio
import pytest
from nodes import apply_discount, calculate_discount, graph, lookup_loyalty, merge_tags

CONFIG = {"configurable": {"discount_rate": 0.1}}

def test_discount_for_large_order_uses_approx():
    result = calculate_discount({"total": 1001}, CONFIG)
    assert result["discount"] != 100.1
    assert result["discount"] == pytest.approx(100.1)
    assert result["tags"] == ["discounted"]

def test_no_discount_for_small_order():
    assert calculate_discount({"total": 50}, CONFIG) == {"discount": 0.0, "tags": []}

def test_discount_rate_comes_from_config():
    result = calculate_discount({"total": 200}, {"configurable": {"discount_rate": 0.25}})
    assert result["discount"] == pytest.approx(50.0)

def test_apply_discount_subtracts():
    assert apply_discount({"total": 200, "discount": 20}) == {"final_total": 180}

def test_reducer_skips_duplicates():
    assert merge_tags(["discounted"], ["discounted", "loyal"]) == ["discounted", "loyal"]

def test_async_node():
    assert asyncio.run(lookup_loyalty({"total": 900})) == {"tags": ["loyal"]}

def test_node_through_compiled_graph():
    node = graph.nodes["apply_discount"]
    assert node.invoke({"total": 300, "discount": 30}) == {"final_total": 270}
```

Running pytest shows all seven tests passing in a fraction of a second. Your timing will differ slightly. Notice the first test. 1001 * 0.1 is not exactly 100.1 in floating point so a plain == would fail and pytest.approx is needed.

```text
test_nodes.py::test_discount_for_large_order_uses_approx PASSED          [ 14%]
test_nodes.py::test_no_discount_for_small_order PASSED                   [ 28%]
test_nodes.py::test_discount_rate_comes_from_config PASSED               [ 42%]
test_nodes.py::test_apply_discount_subtracts PASSED                      [ 57%]
test_nodes.py::test_reducer_skips_duplicates PASSED                      [ 71%]
test_nodes.py::test_async_node PASSED                                    [ 85%]
test_nodes.py::test_node_through_compiled_graph PASSED                   [100%]

============================== 7 passed in 0.19s ===============================
```

---

## 12. Production Tips & Debugging

- Run the unit suite on every commit because it takes only seconds.
- Name tests by behaviour so a failure explains itself. A good example is test_no_discount_for_small_order.
- Add a unit test whenever you fix a node bug so the same bug cannot return.
- Move on to Integration Testing once nodes are covered to check how they work together.

> **Common mistake**
> 
> Testing nodes only by running the full graph. When a ten-node graph returns a wrong answer you cannot tell which node caused it. Each run is also slower and may call a real model.

---

## 13. Summary

Unit testing calls a single node or router or reducer directly with a small input. It catches bugs in that one function quickly without running the whole graph.

- It works because Module 3 made nodes plain functions that can be called and tested directly.
- Use parametrize for edge cases and pytest.approx for floats and graph.nodes when you want the registered node.
- The next topic Integration Testing checks that these tested nodes work correctly together through the graph's edges and routing.

