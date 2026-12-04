# State Testing

*AI Engineer › LangGraph › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/state-testing

Unit Testing covered individual node functions and Mock LLMs and Mock Tools covered the model and tool calls inside them but none of those directly test Module 2's reducers the functions actually responsible for merging a node's returned update into the graph's overall state. State Testing covers exactly that calling a reducer function directly with an old value and an update asserting on the merged result.

A reducer bug is easy to miss in a normal test since the graph often still runs successfully end to end just with subtly wrong accumulated state exactly the kind of bug this topic's direct approach catches quickly.

![State Testing tests reducers and merges directly no node no graph just the state logic](../images/state-testing/1786094847394-721224598.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's custom reducer similar to Module 2's reducers topic was meant to keep only the five most recent messages in state but a subtle off-by-one bug kept six instead. Every integration test still passed since the graph produced a reasonable-looking response regardless and the bug went unnoticed until a much later message accumulation issue surfaced in production. A direct test of the reducer function itself asserting on the exact length and contents of its merged output would have caught it in seconds.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A reducer bug from Module 2's state merging logic can produce subtly wrong accumulated state while the graph still appears to run successfully making it easy to miss without a dedicated direct test.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> State testing calls a reducer function directly with an old value and an update asserting on the exact merged result catching subtle state-merging bugs that a normal graph run might not surface.

---

## 2. Core Concepts

### 2.1 A reducer is also just a function

Module 2 showed that a reducer is a plain function. Whether it is the built-in operator.add or your own function it takes the current value and the update a node returned and gives back the merged value. Because it is a plain function a test can import it and call it directly with no graph at all.

### 2.2 Testing edge cases in accumulation

State tests shine at edge cases an empty initial state a very large accumulated list or the truncation logic from this topic's real-life example.

### 2.3 Testing Module 6's message reducers specifically

Module 6's add_messages reducer is a common target. It does more than append: it turns tuples like ("user", "hi") into HumanMessage objects gives each message an id and replaces an existing message when an update carries the same id. A few direct tests pin down that behaviour so a later change to how your nodes build messages cannot silently break history.

### 2.4 Complementing not replacing node and graph tests

State testing targets a different layer than the earlier topics in this module node logic tool calls and state merging are each worth testing directly and separately.

| Test Focus | Covered By |
|---|---|
| A node's own logic | Unit Testing earlier in this module |
| How one update merges into state | State Testing this topic calling the reducer directly |
| How state builds up across nodes and turns | State Testing this topic using a compiled graph with a checkpointer and get_state |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow testing a reducer directly**
> 
> - Import the reducer function directly exactly like Unit Testing imports a node function.
> - Construct an old state value and an update covering a genuine edge case.
> - Call the reducer directly with both.
> - Assert the merged result matches exactly what Module 2's state design intends.

![An old state and an update passed into a reducer function the new merged state asserted directly](../images/state-testing/1786094849491-215467694.png)

---

## 4. Architecture & System Design

### 4.1 Testing the merge logic in isolation

A reducer can be tested with no node or graph because Module 2 defines it as a standalone function. One detail is worth a graph level state test as well: LangGraph also passes the input you give to invoke through the reducer. So a capped or deduplicating reducer shapes both the user's input and every node update and a small compiled graph is the easiest way to see the real accumulated state.

---

## 5. Examples

### 5.1 A simple example

Testing operator.add and Module 6's add_messages reducer directly. The second call shows add_messages replacing a message that has the same id and the third shows it converting a tuple into a HumanMessage.

```python
from operator import add
from langchain_core.messages import AIMessage, HumanMessage
from langgraph.graph.message import add_messages

assert add(["a"], ["b"]) == ["a", "b"]

old = [HumanMessage("Hi", id="1"), AIMessage("Hello", id="2")]

merged = add_messages(old, [AIMessage("Hello! How can I help?", id="2")])
print(len(merged), "|", merged[-1].content)

merged = add_messages(old, [("user", "Book a cab to the airport")])
print(len(merged), "|", type(merged[-1]).__name__, "|", merged[-1].content)
```

Output:

```text
2 | Hello! How can I help?
3 | HumanMessage | Book a cab to the airport
```

### 5.2 A slightly bigger example

Testing the truncating reducer from the real-life example inside a compiled graph. An InMemorySaver checkpointer keeps state across four turns on one thread and get_state reads the saved values so the test checks exactly what a real conversation would carry forward.

```python
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

def keep_last_five(old: list, new: list) -> list:
    return (old + new)[-5:]

class State(TypedDict):
    history: Annotated[list, keep_last_five]

def add_turn(state: State) -> dict:
    last = state["history"][-1]
    return {"history": [last.replace("user", "reply")]}

builder = StateGraph(State)
builder.add_node("add_turn", add_turn)
builder.add_edge(START, "add_turn")
builder.add_edge("add_turn", END)
graph = builder.compile(checkpointer=InMemorySaver())

def test_history_stays_capped_across_turns():
    config = {"configurable": {"thread_id": "test-thread"}}
    for i in range(4):
        graph.invoke({"history": [f"user_{i}"]}, config)

    saved = graph.get_state(config).values["history"]
    print(saved)
    assert saved == ["reply_1", "user_2", "reply_2", "user_3", "reply_3"]

test_history_stays_capped_across_turns()
print("test passed")
```

Output:

```text
['reply_1', 'user_2', 'reply_2', 'user_3', 'reply_3']
test passed
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team maintaining several custom reducers across their state schema wrote a dedicated test file specifically for state-merging logic catching a genuine regression when a refactor accidentally changed how a deduplication reducer handled a specific edge case a bug their node-level and graph-level tests alone had not caught.

---

## 6. Code Implementation

Directly testing a custom reducer function asserting on its exact merged output.

```python
def keep_last_five(old: list, new: list) -> list:
    combined = old + new
    return combined[-5:]

def test_keep_last_five_truncates_correctly():
    old = ["msg1", "msg2", "msg3", "msg4", "msg5"]
    new = ["msg6"]

    result = keep_last_five(old, new)

    assert len(result) == 5
    assert result == ["msg2", "msg3", "msg4", "msg5", "msg6"]

def test_keep_last_five_handles_empty_old_state():
    result = keep_last_five([], ["msg1"])
    assert result == ["msg1"]
```

---

## 7. Libraries & Ecosystem

- pytest from earlier in this module reused here for testing reducer functions directly.
- operator.add Python's built-in reducer used throughout this course for simple list accumulation from Module 2.
- langgraph.graph.message.add_messages the message reducer from Module 6 which appends converts tuples to messages and replaces messages by id.
- InMemorySaver and graph.get_state from Module 11 for reading the real accumulated state after several turns in a test.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches subtle state-merging bugs exactly this topic's real-life example that a normal graph run might not surface at all.
- Runs instantly exactly like Unit Testing since a reducer is just a plain function.
- Directly verifies edge cases in accumulation logic that are easy to overlook in broader graph-level testing.

### 8.2 Limitations

- Does not verify that a node actually returns updates in the shape the reducer expects that gap needs Unit Testing earlier in this module on the node itself.
- A correctly tested reducer still needs Integration Testing to confirm it is wired to the right state field in the graph's schema.

### 8.3 Alternatives to consider

For verifying that a reducer is applied correctly within a real graph run Integration Testing earlier in this module remains the complementary broader check.

---

## 9. Best Practices

- Write a direct test for every custom reducer exactly like any node with real logic deserves a Unit Test.
- Cover genuine boundary conditions explicitly exactly this topic's exact-five-messages truncation example.
- Test both an empty initial state and a well-populated one catching edge cases at both extremes.

---

## 10. Real Company Usage

Teams with custom reducers managing important accumulated state like conversation history from Module 6 commonly maintain dedicated tests for that merging logic specifically.

State-merging bugs are considered a easy class of bug to miss without direct testing since the graph often still runs successfully with subtly wrong accumulated state.

Testing boundary conditions explicitly exactly this topic's truncation example is considered essential given how easily off-by-one errors hide in accumulation logic.

---

## 11. Hands-on Project

Here is a working test suite directly testing a custom reducer used to deduplicate accumulated tool results catching a genuine edge case at its exact boundary.

```python
def dedupe_results(old: list, new: list) -> list:
    combined = old + new
    seen = set()
    deduped = []
    for item in combined:
        if item not in seen:
            seen.add(item)
            deduped.append(item)
    return deduped

def test_dedupe_results_removes_exact_duplicates():
    old = ["result_a", "result_b"]
    new = ["result_b", "result_c"]

    result = dedupe_results(old, new)

    assert result == ["result_a", "result_b", "result_c"]

def test_dedupe_results_preserves_order():
    old = ["result_c", "result_a"]
    new = ["result_b"]

    result = dedupe_results(old, new)

    assert result == ["result_c", "result_a", "result_b"]

def test_dedupe_results_handles_all_duplicates():
    result = dedupe_results(["result_a"], ["result_a"])
    assert result == ["result_a"]

# Run with: pytest test_reducer.py -v
```

Running this suite confirms the deduplication reducer handles overlapping ordered and fully duplicate inputs correctly exactly the kind of precise edge-case-focused verification this topic establishes for state-merging logic that graph-level and node-level tests alone would likely miss.

---

## 12. Production Tips & Debugging

- Write a direct test for every custom reducer with genuine merging logic beyond simple list append.
- Explicitly test boundary conditions empty state single-item state and the exact truncation or dedup threshold.
- Pair with Integration Testing earlier in this module to confirm the reducer is correctly wired to the right state field.

> **Common mistake**
> 
> Assuming a reducer works correctly because the graph produces a reasonable-looking final response when the actual accumulated state underneath is subtly wrong in a way no single graph run happens to expose.

---

## 13. Summary

State testing calls a reducer function directly with an old value and an update asserting on the exact merged result catching subtle state-merging bugs that a normal graph run might not surface.

- It targets Module 2's reducer functions specifically a different layer than node logic or tool calls.
- It excels at catching boundary condition bugs exactly this topic's truncation and deduplication examples.
- The final topic in this module End-to-End Testing zooms back out to verify the entire deployed system from Module 23's API through the graph works correctly together.

