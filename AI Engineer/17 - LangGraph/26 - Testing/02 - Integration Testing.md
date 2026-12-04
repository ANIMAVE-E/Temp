# Integration Testing

*AI Engineer › LangGraph › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/integration-testing

Unit Testing in the previous topic checked individual node functions in isolation. It said nothing about whether those nodes work together through Module 4's edges and Module 5's conditional routing. Integration Testing covers exactly that. You compile the real graph and call graph.invoke or graph.stream and check that the whole thing behaves correctly.

Every node can pass its own unit test and the graph can still be broken. A conditional edge may route to the wrong node. Two parallel nodes may write the same key with no reducer. A retry loop may never end. Integration tests catch these wiring bugs.

![Integration Testing runs the whole compiled graph verifies nodes and edges work together](../images/integration-testing/1786094661426-78850386.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had passing unit tests for every node in their graph. Then a user report showed certain requests going to the wrong node entirely. The bug was in a Module 5 conditional edge mapping and not inside any node. No unit test could have caught it. An integration test that ran the compiled graph with the user's input reproduced the bug at once and now guards against it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Passing unit tests do not prove the graph as a whole is correct. Edges and routing and reducers and loops only exist once the graph is compiled. Bugs there reach users unless something tests the compiled graph.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Integration tests compile the real graph and run it. They confirm the right nodes run in the right order and the final state is correct for every important path.

---

## 2. Core Concepts

### 2.1 Testing the compiled graph not individual nodes

Unlike the previous topic's direct function calls an integration test builds and compiles the actual StateGraph. Import the same compiled graph your app uses instead of rebuilding a copy in the test. A copy can drift from the real wiring and then the test checks the wrong thing.

### 2.2 Asserting on the final state

The simplest assertion is on the final state returned by graph.invoke. It confirms the whole path produced the correct result. Compare the keys that matter. When a key is set by several nodes through a reducer check its full value so a duplicated or missing entry is caught.

### 2.3 Testing specific paths through conditional routing

The final state does not always show which nodes ran. graph.stream with stream_mode="updates" yields one dictionary per step keyed by the node name. Collecting those names gives the exact path. You can then assert that an urgent order went through the priority node or that a retry loop ran three times.

### 2.4 Where mocking still matters

Real graphs call models and tools. An integration test still needs Mock LLMs and Mock Tools (the next two topics) so it runs fast and gives the same result every time. The graph structure stays real and only the external calls are replaced.

### 2.5 Wiring bugs only a compiled graph shows

Some mistakes only appear when the graph runs. Two parallel nodes that write the same key without a reducer raise InvalidUpdateError. A router that returns a name not in the graph fails at run time. A loop with a wrong exit condition hits the recursion limit and raises GraphRecursionError. Each of these deserves a test.

| Test Type | Catches |
|---|---|
| Unit test (previous topic) | A bug inside one node or router or reducer |
| Integration test (this topic) | Wrong routing and missing reducers and endless loops and wrong final state |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow integration testing a compiled graph**
> 
> - Import the compiled graph exactly as production builds it.
> - Swap any real model or tool for a mock (next two topics).
> - Invoke it with an input that triggers one specific path through Module 5's routing.
> - Assert on the final state and on the path from stream_mode="updates".
> - Repeat with parametrized inputs for every branch and boundary value and failure case.

![A unit test calling one node function alone versus an integration test calling graph.invoke through every node and edge](../images/integration-testing/1786094663693-606569944.png)

---

## 4. Architecture & System Design

### 4.1 Testing the graph as production actually runs it

Build the graph in one module and import it in both the app and the tests. If a graph needs dependencies such as a model or a checkpointer then wrap the build in a function that takes them as arguments. Tests can then pass mocks and an in-memory checkpointer while production passes the real ones.

In CI run unit tests first because they are fastest. Integration tests run next with mocks. A small set of real-model tests can run nightly. That ordering finds cheap bugs quickly and keeps the expensive tests for last.

---

## 5. Examples

### 5.1 A simple example

Invoking a two-node graph and checking both the final state and the order in which nodes ran.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    words: int
    summary: str

def count_words(state: State) -> dict:
    return {"words": len(state["text"].split())}

def summarise(state: State) -> dict:
    return {"summary": f"{state['words']} words received"}

builder = StateGraph(State)
builder.add_node("count_words", count_words)
builder.add_node("summarise", summarise)
builder.add_edge(START, "count_words")
builder.add_edge("count_words", "summarise")
builder.add_edge("summarise", END)
graph = builder.compile()

def test_final_state_combines_both_nodes():
    result = graph.invoke({"text": "please track my order"})
    assert result == {"text": "please track my order", "words": 4, "summary": "4 words received"}

def test_nodes_run_in_expected_order():
    steps = [list(update)[0] for update in graph.stream({"text": "hi"}, stream_mode="updates")]
    assert steps == ["count_words", "summarise"]
```

```text
..                                                                       [100%]
2 passed in 0.11s
```

### 5.2 A slightly bigger example

Two nodes run in parallel from START and both write sources. With an operator.add reducer the results merge. Without it LangGraph raises InvalidUpdateError. Each node would pass its unit test. Only an integration test catches the missing reducer.

```python
import operator
from typing import Annotated, TypedDict
import pytest
from langgraph.errors import InvalidUpdateError
from langgraph.graph import StateGraph, START, END

def build(with_reducer: bool):
    if with_reducer:
        class State(TypedDict):
            sources: Annotated[list[str], operator.add]
    else:
        class State(TypedDict):
            sources: list[str]

    builder = StateGraph(State)
    builder.add_node("search_docs", lambda s: {"sources": ["docs"]})
    builder.add_node("search_web", lambda s: {"sources": ["web"]})
    builder.add_edge(START, "search_docs")
    builder.add_edge(START, "search_web")
    builder.add_edge("search_docs", END)
    builder.add_edge("search_web", END)
    return builder.compile()

def test_parallel_branches_merge_with_reducer():
    result = build(with_reducer=True).invoke({"sources": []})
    assert sorted(result["sources"]) == ["docs", "web"]

def test_missing_reducer_is_caught():
    with pytest.raises(InvalidUpdateError):
        build(with_reducer=False).invoke({"sources": []})
```

```text
..                                                                       [100%]
2 passed in 0.11s
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team kept an integration test for each routing path through several conditional edges. A refactor accidentally swapped two routing conditions. Every unit test still passed because each node and the router's helper functions were fine on their own. Two integration tests failed in CI and pointed to the swapped mapping before the change was merged.

---

## 6. Code Implementation

An integration test that compiles a graph with conditional routing and checks every branch. Parametrize keeps one test function for all cases and includes the empty string edge case.

```python
from typing import TypedDict
import pytest
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    order_type: str
    handled_by: str

def route(state: State) -> str:
    return "priority" if state["order_type"] == "urgent" else "standard"

def priority_handler(state: State) -> dict:
    return {"handled_by": "priority_handler"}

def standard_handler(state: State) -> dict:
    return {"handled_by": "standard_handler"}

builder = StateGraph(State)
builder.add_node("priority", priority_handler)
builder.add_node("standard", standard_handler)
builder.add_conditional_edges(START, route, {"priority": "priority", "standard": "standard"})
builder.add_edge("priority", END)
builder.add_edge("standard", END)
graph = builder.compile()

@pytest.mark.parametrize(
    "order_type, expected",
    [("urgent", "priority_handler"), ("normal", "standard_handler"), ("", "standard_handler")],
)
def test_order_routes_to_correct_handler(order_type, expected):
    result = graph.invoke({"order_type": order_type})
    assert result["handled_by"] == expected
```

```text
...                                                                      [100%]
3 passed in 0.12s
```

---

## 7. Libraries & Ecosystem

- pytest from the previous topic for running integration tests and parametrizing inputs.
- langgraph.graph.StateGraph compiled exactly as production compiles it.
- graph.stream with stream_mode="updates" for asserting the path through the graph.
- langgraph.errors for asserting expected failures such as InvalidUpdateError and GraphRecursionError.
- Mock LLMs and Mock Tools (the next two topics) for replacing real model and tool calls.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches wiring bugs in Module 4's edges and Module 5's routing that unit tests cannot see.
- Tests the same compiled graph production runs.
- Can check the exact path and loop counts as well as the final state.

### 8.2 Limitations

- Slower than unit tests because it runs the whole graph.
- Without Mock LLMs a test with a real model call is slow and costly and gives different answers on different runs.
- When it fails you may still need unit tests to find which node is at fault.

### 8.3 Alternatives to consider

For fast focused checks of one node's logic unit testing from the previous topic remains the first line of defence. Use integration tests for wiring and paths.

---

## 9. Best Practices

- Write at least one integration test per distinct path through Module 5's routing including boundary values.
- Assert on the path with stream_mode="updates" as well as on the final state.
- Test loops for correct exit and set a recursion_limit in tests so a broken loop fails fast.
- Import the real compiled graph and pass mocks through a build function.

---

## 10. Real Company Usage

The LangGraph documentation's testing guide recommends building the graph in a function so tests can compile it with an in-memory checkpointer and invoke it with pytest. That is the setup this lesson uses.

The LangChain open-source repositories keep unit tests and integration tests in separate folders. Unit tests run on every pull request. Integration tests that need real services run separately with credentials. Splitting by speed and cost this way is a common pattern for agent projects.

Google's testing blog suggested a rough 70 percent unit and 20 percent integration and 10 percent end-to-end split. For LangGraph that means many fast node tests and a focused set of graph-level tests for every routing path.

---

## 11. Hands-on Project

Here is a working integration test suite for an approval graph with conditional routing and a retry loop. Save the first block as approval_graph.py.

```python
from typing import Annotated, TypedDict
import operator
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    amount: float
    attempts: int
    approved: bool
    reason: str
    log: Annotated[list[str], operator.add]

def check_documents(state: State) -> dict:
    attempts = state.get("attempts", 0) + 1
    return {"attempts": attempts, "log": [f"check {attempts}"]}

def route_after_check(state: State) -> str:
    if state["amount"] < 0 and state["attempts"] < 3:
        return "check_documents"
    if state["amount"] < 0:
        return "reject"
    return "auto_approve" if state["amount"] < 100 else "needs_review"

def auto_approve(state: State) -> dict:
    return {"approved": True, "reason": "under threshold, auto-approved", "log": ["auto_approve"]}

def needs_review(state: State) -> dict:
    return {"approved": False, "reason": "requires manual review", "log": ["needs_review"]}

def reject(state: State) -> dict:
    return {"approved": False, "reason": "invalid amount", "log": ["reject"]}

builder = StateGraph(State)
builder.add_node("check_documents", check_documents)
builder.add_node("auto_approve", auto_approve)
builder.add_node("needs_review", needs_review)
builder.add_node("reject", reject)
builder.add_edge(START, "check_documents")
builder.add_conditional_edges("check_documents", route_after_check)
builder.add_edge("auto_approve", END)
builder.add_edge("needs_review", END)
builder.add_edge("reject", END)
graph = builder.compile()
```

Save the second block as test_approval_graph.py next to it and run pytest -v test_approval_graph.py.

```python
import pytest
from approval_graph import graph

def run(amount: float) -> dict:
    return graph.invoke({"amount": amount, "log": []})

def path(amount: float) -> list[str]:
    return [list(u)[0] for u in graph.stream({"amount": amount, "log": []}, stream_mode="updates")]

def test_small_amount_is_auto_approved():
    result = run(50)
    assert result["approved"] is True
    assert result["log"] == ["check 1", "auto_approve"]

def test_large_amount_needs_review():
    result = run(500)
    assert result["approved"] is False
    assert "review" in result["reason"]

def test_boundary_value_goes_to_review():
    assert path(100) == ["check_documents", "needs_review"]

def test_invalid_amount_retries_three_times_then_rejects():
    assert path(-1) == ["check_documents"] * 3 + ["reject"]
    assert run(-1)["attempts"] == 3

def test_retry_loop_stays_under_recursion_limit():
    result = graph.invoke({"amount": -1, "log": []}, {"recursion_limit": 5})
    assert result["reason"] == "invalid amount"
```

Running the suite shows all five tests passing. The tests cover the auto-approve path and the review path and the exact boundary at 100. They also confirm that an invalid amount retries three times and then rejects. The last test proves the loop ends well within a recursion limit of 5. Your timing will differ slightly.

```text
test_approval_graph.py::test_small_amount_is_auto_approved PASSED        [ 20%]
test_approval_graph.py::test_large_amount_needs_review PASSED            [ 40%]
test_approval_graph.py::test_boundary_value_goes_to_review PASSED        [ 60%]
test_approval_graph.py::test_invalid_amount_retries_three_times_then_rejects PASSED [ 80%]
test_approval_graph.py::test_retry_loop_stays_under_recursion_limit PASSED [100%]

============================== 5 passed in 0.12s ===============================
```

---

## 12. Production Tips & Debugging

- Write one integration test per routing path and add one for each bug a user reports.
- Keep integration tests deterministic by mocking model and tool calls as the next two topics show.
- Run fast unit tests first in CI and the integration suite after them.
- When a test fails print the stream_mode="updates" path to see exactly where the run went wrong.

> **Common mistake**
> 
> Testing only the happy path through a graph's routing. The rarer branch or the boundary value or the retry loop stays untested until a real user hits it in production.

---

## 13. Summary

Integration testing compiles the real graph and runs it. It checks that nodes and edges and routing and reducers work correctly together. Unit tests alone cannot confirm that.

- It catches wiring bugs in Module 4's edges and Module 5's routing and missing reducers and endless loops.
- Assert on both the final state and the path from stream_mode="updates" for every meaningful branch.
- The next topic Mock LLMs shows how to keep these tests fast and deterministic when a graph calls a real model.

