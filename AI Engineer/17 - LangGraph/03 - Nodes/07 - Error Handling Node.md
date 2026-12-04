# Error Handling Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/error-handling-node

Every node in this module so far assumed things go right. A real graph must handle failure too. A model call can time out. A tool can throw an exception. An API can return an unexpected error.

The basic pattern is simple. Wrap the risky work in a try block. Catch the failure in an except block and record what happened as a state field instead of letting the whole graph crash. One failed step then cannot take down the entire run.

![A node running inside a try block an except block catching a failure and recording it in state](../images/error-handling-node/1786064395436-518950684.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A production agent sometimes hit a model provider timeout during peak load. Without error handling the exception crashed the whole graph run and the user got nothing. Wrapping the model call in try and except let the graph record the failure and send the user a polite fallback message instead.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An unhandled exception in any single node stops the whole graph run. Work done by earlier nodes is lost for that request and the user gets no useful response.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Handling errors inside a node lets a graph fail gracefully. It records what went wrong instead of losing the entire run to one failed step.

---

## 2. Core Concepts

### 2.1 Wrapping risky work in try and except

Any node doing I/O such as a model call or a tool call or an API request should wrap that specific call in a try block. The matching except block names the exception types you expect such as openai.APIError for OpenAI calls or ValueError for parsing.

### 2.2 Recording the error as state

Instead of letting an exception escape and stop the graph the node catches it and returns an error field describing what happened. The graph keeps running.

### 2.3 Deciding what happens after an error

A node handling its own error is only half the picture. Later a conditional edge from Module 5 usually checks this error field to decide whether to retry or fall back or stop.

### 2.4 Not every exception should be swallowed silently

Catching an error to record it is different from ignoring it. The error should still be logged with its full traceback and stay visible and actionable.

### 2.5 Node level error handlers in newer LangGraph

From LangGraph 1.2 add_node accepts an error_handler argument. If the node raises the handler is called with the state and a NodeError holding the node name and the exception. Whatever the handler returns becomes the state update. This keeps the try and except pattern out of the node body. The plain try and except pattern works on every version so this lesson teaches it first.

| Failure Point | Common Cause |
|---|---|
| Model call | Network timeout or rate limit or provider outage |
| Tool call | Bad input or an external service failure |
| Data parsing | Unexpected format from an earlier step |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling an error inside a node**
> 
> - Identify the specific risky call inside the node such as a model or tool or API call.
> - Wrap that call in a try block.
> - In the matching except block log the error and capture a short message.
> - Return an error field in the state update instead of letting the exception crash the graph.

![Common failure points a model call failing on network issues a tool call failing on bad input](../images/error-handling-node/1786064397372-291143514.png)

---

## 4. Architecture & System Design

### 4.1 An error field in state

A dedicated error field in state stays empty during normal operation and is filled only when a node fails. It gives the rest of the graph one clear and consistent place to check for problems.

![An error field in state empty when healthy filled in when a node fails](../images/error-handling-node/1786064398964-436040358.png)

---

## 5. Examples

### 5.1 A simple example

A node catching a ZeroDivisionError and recording it in an error field instead of crashing.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    total_cost: float
    people: int
    share: float
    error: str

def split_bill(state: State) -> dict:
    try:
        share = state["total_cost"] / state["people"]
        return {"share": round(share, 2), "error": ""}
    except ZeroDivisionError:
        return {"share": 0.0, "error": "Cannot split a bill between zero people"}

builder = StateGraph(State)
builder.add_node("split_bill", split_bill)
builder.add_edge(START, "split_bill")
builder.add_edge("split_bill", END)

graph = builder.compile()
print(graph.invoke({"total_cost": 1200.0, "people": 4, "share": 0.0, "error": ""}))
print(graph.invoke({"total_cost": 1200.0, "people": 0, "share": 0.0, "error": ""}))
```

```text
{'total_cost': 1200.0, 'people': 4, 'share': 300.0, 'error': ''}
{'total_cost': 1200.0, 'people': 0, 'share': 0.0, 'error': 'Cannot split a bill between zero people'}
```

### 5.2 A slightly bigger example

Newer LangGraph releases (1.2 and later) also let you attach an error_handler to a node in add_node. When the node raises the handler runs instead and receives the exception as a NodeError. The node body stays free of try and except.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import NodeError

class State(TypedDict):
    raw_number: str
    result: int
    error: str

def parse_and_double(state: State) -> dict:
    return {"result": int(state["raw_number"]) * 2, "error": ""}

def on_parse_error(state: State, error: NodeError) -> dict:
    return {"result": 0, "error": f"{error.node} failed: {error.error}"}

builder = StateGraph(State)
builder.add_node("parse_and_double", parse_and_double, error_handler=on_parse_error)
builder.add_edge(START, "parse_and_double")
builder.add_edge("parse_and_double", END)

graph = builder.compile()
print(graph.invoke({"raw_number": "21", "result": 0, "error": ""}))
print(graph.invoke({"raw_number": "abc", "result": 0, "error": ""}))
```

```text
{'raw_number': '21', 'result': 42, 'error': ''}
{'raw_number': 'abc', 'result': 0, 'error': "parse_and_double failed: invalid literal for int() with base 10: 'abc'"}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document processing graph wrapped its PDF parsing node in try and except. A malformed upload set an error field instead of crashing. The graph then sent a friendly failure message for that one document while the other uploads carried on.

---

## 6. Code Implementation

A node wrapping a model call in error handling and recording either the reply or an error message. It catches openai.APIError which covers timeouts and connection failures and rate limits and other API errors from the OpenAI SDK. Set OPENAI_API_KEY before running it.

```python
import logging
from typing import TypedDict
import openai
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

logger = logging.getLogger(__name__)
model = ChatOpenAI(model="gpt-5-mini", timeout=30)

class State(TypedDict):
    question: str
    answer: str
    error: str

def answer_node(state: State) -> dict:
    try:
        response = model.invoke(state["question"])
    except openai.APIError as e:
        logger.exception("Model call failed")
        return {"answer": "", "error": f"{type(e).__name__}: {e}"}
    return {"answer": response.text, "error": ""}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"question": "What is LangGraph?", "answer": "", "error": ""})
if result["error"]:
    print("Failed:", result["error"])
else:
    print("Answer:", result["answer"])
```

---

## 7. Libraries & Ecosystem

- Standard Python try and except which is the core mechanism for catching failures inside a node.
- The exception classes of each SDK such as openai.APIError and openai.RateLimitError and openai.APITimeoutError.
- LangGraph StateGraph which treats an error field exactly like any other piece of state. Newer releases also accept an error_handler in add_node.
- Python's logging module to keep a full record of every failure.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Stops one failed step from crashing the entire graph run.
- Gives later nodes or edges one clear field to check for problems.
- Keeps the failure visible and actionable instead of silently disappearing.

### 8.2 Limitations

- Catching exceptions too broadly can hide real bugs that should crash and be fixed.
- Error handling adds code to every risky node. It is worth it but it is still extra work.

### 8.3 Alternatives to consider

For a failure that should be retried automatically instead of just recorded the next topic Retry Node builds directly on this pattern.

---

## 9. Best Practices

- Wrap only the specific risky call in try and except and not the entire node body. This keeps the error source clear.
- Include a dedicated error field in state for any graph with nodes making external calls.
- Log the full exception with logger.exception even when the error field only stores a short message.

---

## 10. Real Company Usage

Any agent that calls external models and APIs will see timeouts and rate limits in production. Catching them in the node and returning a clear error field is the standard way to keep one bad call from failing the whole request.

Teams usually agree on one error field name and shape across all their graphs. Every conditional edge and every dashboard then checks errors the same way.

Tracing tools such as LangSmith record exceptions per node. Together with a clear error field this makes failure patterns easy to spot. Module 21 covers observability in depth.

---

## 11. Hands-on Project

Here is a working graph with error handling around a risky parsing step. Bad input produces an error field instead of a crash.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    raw_number: str
    result: int
    error: str

def parse_and_double(state: State) -> dict:
    try:
        number = int(state["raw_number"])
        return {"result": number * 2, "error": ""}
    except ValueError as e:
        return {"result": 0, "error": f"Could not parse number: {e}"}

builder = StateGraph(State)
builder.add_node("parse_and_double", parse_and_double)
builder.add_edge(START, "parse_and_double")
builder.add_edge("parse_and_double", END)

graph = builder.compile()

good_result = graph.invoke({"raw_number": "21", "result": 0, "error": ""})
bad_result = graph.invoke({"raw_number": "not a number", "result": 0, "error": ""})

print("Good input:", good_result)
print("Bad input:", bad_result)
```

```text
Good input: {'raw_number': '21', 'result': 42, 'error': ''}
Bad input: {'raw_number': 'not a number', 'result': 0, 'error': "Could not parse number: invalid literal for int() with base 10: 'not a number'"}
```

Run this script and compare both printed results. The bad input did not crash the graph. It produced a clear error field instead which is exactly the graceful failure this pattern is meant to provide.

---

## 12. Production Tips & Debugging

- Catch specific exception types such as ValueError or openai.APIError rather than every Exception. A broad catch hides unrelated bugs.
- Always log the full exception even when the state field only stores a short summary message.
- Add a test that feeds bad input to a node and confirms it returns an error field instead of crashing.

> **Common mistake**
> 
> Using a bare except or except Exception that catches every possible exception including real programming bugs such as a KeyError from a typo. Catch only the exception types the node realistically expects.

---

## 13. Summary

Error handling inside a node wraps risky work in try and except. It records a failure as a state field instead of crashing the whole graph.

- A dedicated error field gives later nodes or edges a consistent way to check for problems.
- Catch specific exceptions log full details and keep failures visible rather than silently swallowed.
- The next topic Retry Node covers automatically retrying a failed step instead of just recording the failure.

