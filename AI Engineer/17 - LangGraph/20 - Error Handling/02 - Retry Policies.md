# Retry Policies

*AI Engineer › LangGraph › Error Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/retry-policies-2

Module 3's Retry Node built a retry loop by hand inside the node function. LangGraph also has a built in declarative option. You pass a RetryPolicy to add_node and the framework retries that node for you. No loop code goes inside the node.

For the common case this is cleaner. Instead of writing a for loop with try and except inside every node that calls an API you configure retry_policy once when you register the node. If a retried attempt fails its partial state updates are thrown away so only the successful attempt writes to state.

![add_node with retry_policy LangGraph retrying automatically no manual retry loop code needed](../images/retry-policies-2/1786090699301-876261602.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had hand written retry loops (Module 3's pattern) copied across five nodes that called external APIs. Each copy had slightly different attempt counts and sleep times and one even retried on KeyError. Switching to RetryPolicy on each node removed the duplicated loops and made the retry rules easy to review in one place.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Hand-writing a retry loop inside every node that needs one duplicates the same logic repeatedly and small inconsistencies between each hand-rolled version can creep in over time.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A declarative RetryPolicy configured once at add_node eliminates duplicated retry loop code and keeps retry behavior consistent across every node using it.

---

## 2. Core Concepts

### 2.1 RetryPolicy as a node configuration

Passing retry_policy=RetryPolicy(...) to add_node tells LangGraph to run that node again when it raises an exception that the policy says is retryable. The node function itself contains no retry code. You can also pass a list of policies. LangGraph then uses the first policy whose retry_on matches the exception.

### 2.2 Configuring max attempts and backoff

RetryPolicy is a small config object with these defaults: max_attempts=3 (this count includes the first try) initial_interval=0.5 seconds backoff_factor=2.0 max_interval=128 seconds and jitter=True. So by default LangGraph waits about 0.5 seconds before the second attempt and about 1 second before the third with a little random jitter added so many runs do not retry at the same instant.

### 2.3 The node function stays simple

The most important field is retry_on. Its default function retries network style failures: ConnectionError and HTTP 5xx errors from httpx or requests plus most other unknown exceptions. It does not retry programming and data errors such as ValueError TypeError KeyError RuntimeError or other OSError types including TimeoutError. Those would fail the same way again. You can pass your own exception class a tuple of classes or a function that returns True for errors worth retrying.

### 2.4 When to still use a manual retry loop

RetryPolicy repeats the same node with the same input. When the next attempt must be different, such as feeding a validation error back to the model as in Module 17's Self-Correction pattern, a manual loop or a conditional edge back to the node is still the right tool. Module 3's Retry Node covers that.

| Approach | Best Fit |
|---|---|
| RetryPolicy (this topic) | Simple automatic retry on any exception |
| Manual retry loop (Module 3) | Custom logic like feeding errors back into each attempt |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using RetryPolicy**
> 
> - Import RetryPolicy from langgraph.types.
> - Write the node function normally with no manual retry loop.
> - Pass retry_policy=RetryPolicy(max_attempts=3) to add_node for that specific node.
> - LangGraph automatically retries the node on failure up to the configured limit.

![Module 3's hand-written retry loop inside the node versus RetryPolicy declared at add_node time](../images/retry-policies-2/1786090701138-867662412.png)

---

## 4. Architecture & System Design

### 4.1 Keeping node logic clean

Declarative retry keeps a node focused on its actual work. It also gives you one place to review retry behaviour across the graph. Be careful about stacking retries. ChatOpenAI already retries failed requests twice by default (its max_retries) so a RetryPolicy with max_attempts=3 around a model call can mean up to 9 HTTP requests. Decide which layer owns retries for each call.

---

## 5. Examples

### 5.1 A simple example

This example prints the RetryPolicy defaults and shows that the default retry_on does not retry a ValueError. Parsing the words "five hundred" as a float will never work so LangGraph fails after one attempt instead of wasting two more.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

p = RetryPolicy()
print(p.max_attempts, p.initial_interval, p.backoff_factor, p.max_interval, p.jitter)

calls = {"n": 0}

class State(TypedDict):
    amount: str

def parse_amount(state: State) -> dict:
    calls["n"] += 1
    return {"amount": str(float(state["amount"]))}

builder = StateGraph(State)
builder.add_node("parse_amount", parse_amount, retry_policy=RetryPolicy(max_attempts=3))
builder.add_edge(START, "parse_amount")
builder.add_edge("parse_amount", END)
graph = builder.compile()

try:
    graph.invoke({"amount": "five hundred"})
except ValueError as e:
    print("Failed with", type(e).__name__, "after", calls["n"], "attempt")
```

Output:

```text
3 0.5 2.0 128.0 True
Failed with ValueError after 1 attempt
```

### 5.2 A slightly bigger example

A node with two policies in a list. Rate limit errors get up to 5 attempts with their own backoff. Anything else falls to the second policy. The custom RateLimitError class stands in for a provider's 429 error.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

class RateLimitError(Exception):
    pass

attempts = {"n": 0}

class State(TypedDict):
    answer: str

def call_model(state: State) -> dict:
    attempts["n"] += 1
    if attempts["n"] <= 3:
        raise RateLimitError(f"429 Too Many Requests (attempt {attempts['n']})")
    return {"answer": f"Answered on attempt {attempts['n']}"}

policies = [
    RetryPolicy(retry_on=RateLimitError, max_attempts=5, initial_interval=0.2, backoff_factor=2.0),
    RetryPolicy(max_attempts=2),
]

builder = StateGraph(State)
builder.add_node("call_model", call_model, retry_policy=policies)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)
graph = builder.compile()

print(graph.invoke({"answer": ""}))
```

Output:

```text
{'answer': 'Answered on attempt 4'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A weather data agent can register its external API node with retry_policy=RetryPolicy(max_attempts=3). An occasional dropped connection is retried with backoff while the node itself stays a plain API call.

---

## 6. Code Implementation

A node configured with a declarative RetryPolicy. The simulated ConnectionError is retryable under the default retry_on so LangGraph tries again until the third attempt succeeds.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

call_count = {"attempts": 0}

class State(TypedDict):
    result: str

def unreliable_call(state: State) -> dict:
    call_count["attempts"] += 1
    if call_count["attempts"] < 3:
        raise ConnectionError(f"Simulated failure, attempt {call_count['attempts']}")
    return {"result": f"Succeeded on attempt {call_count['attempts']}"}

builder = StateGraph(State)
builder.add_node("unreliable_call", unreliable_call, retry_policy=RetryPolicy(max_attempts=3))
builder.add_edge(START, "unreliable_call")
builder.add_edge("unreliable_call", END)

graph = builder.compile()
result = graph.invoke({"result": ""})
print(result)
```

Output:

```text
{'result': 'Succeeded on attempt 3'}
```

---

## 7. Libraries & Ecosystem

- langgraph.types.RetryPolicy: the config class for automatic node level retries (max_attempts initial_interval backoff_factor max_interval jitter retry_on).
- add_node's retry_policy parameter which takes one policy or a list of policies.
- Client level retries such as max_retries on ChatOpenAI and other chat models. Remember they stack with RetryPolicy.
- The tenacity library for retrying plain Python functions outside LangGraph.
- Module 3's Retry Node pattern for custom retry logic that changes the input between attempts.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Eliminates duplicated hand-written retry loop code across multiple nodes.
- Keeps retry behavior consistent configured once per node rather than reimplemented each time.
- Keeps node functions simple and focused as in Module 3's Simple Node principle.

### 8.2 Limitations

- It repeats the same input. It cannot feed a specific error back into the next attempt.
- Waiting between attempts adds latency. With the defaults a node that fails three times adds about 1.5 seconds of sleeping before the final error.

### 8.3 Alternatives to consider

For switching to an entirely different model provider after repeated failures rather than just retrying the same one Fallback Models the next topic in this module covers that complementary resilience pattern.

---

## 9. Best Practices

- Use RetryPolicy as the default for simple automatic retry needs reserving Module 3's manual loop for custom logic.
- Configure max_attempts thoughtfully balancing resilience against a node that could hang on repeated failures.
- Apply RetryPolicy consistently to every node performing I/O exactly this module's systematic coverage discipline.

---

## 10. Real Company Usage

LangGraph's documentation recommends RetryPolicy for transient failures such as network errors and rate limits on nodes that call LLMs or external APIs.

The same split shows up in most retry libraries. Retry transient errors automatically. Treat data and programming errors as real bugs to fix or route to correction.

When you add RetryPolicy also log each failed attempt (LangSmith from Module 21 shows them in the trace). A node that always needs its second attempt is a sign of a deeper problem.

---

## 11. Hands-on Project

Here is a graph with two nodes that each have their own RetryPolicy. The weather API fails once and the currency API fails twice before succeeding.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

api_attempts = {"weather": 0, "currency": 0}

class State(TypedDict):
    weather: str
    exchange_rate: str

def fetch_weather(state: State) -> dict:
    api_attempts["weather"] += 1
    if api_attempts["weather"] < 2:
        raise ConnectionError("Weather API timeout")
    return {"weather": "Sunny, 28C"}

def fetch_exchange_rate(state: State) -> dict:
    api_attempts["currency"] += 1
    if api_attempts["currency"] < 3:
        raise ConnectionError("Exchange rate API timeout")
    return {"exchange_rate": "1 USD = 83.1 INR"}

builder = StateGraph(State)
builder.add_node("fetch_weather", fetch_weather, retry_policy=RetryPolicy(max_attempts=3))
builder.add_node("fetch_exchange_rate", fetch_exchange_rate, retry_policy=RetryPolicy(max_attempts=4))
builder.add_edge(START, "fetch_weather")
builder.add_edge("fetch_weather", "fetch_exchange_rate")
builder.add_edge("fetch_exchange_rate", END)

graph = builder.compile()
result = graph.invoke({"weather": "", "exchange_rate": ""})
print(result)
print("Weather attempts needed:", api_attempts["weather"])
print("Currency attempts needed:", api_attempts["currency"])
```

Output:

```text
{'weather': 'Sunny, 28C', 'exchange_rate': '1 USD = 83.1 INR'}
Weather attempts needed: 2
Currency attempts needed: 3
```

Run this script and check the printed results. Both simulated transient failures were resolved by their own RetryPolicy with no retry loop inside either node. The currency node needed its third attempt which is within its max_attempts of 4.

---

## 12. Production Tips & Debugging

- Apply RetryPolicy consistently to every node performing I/O exactly this module's systematic coverage discipline.
- Choose max_attempts thoughtfully per node based on the likelihood and cost of a transient failure for that specific call.
- Reserve manual retry loops as in Module 3's pattern for custom logic RetryPolicy cannot express.
- Do not rely on the default retry_on for every error type. A built in TimeoutError is an OSError and is not retried by default so pass retry_on explicitly when you want timeouts retried.

> **Common mistake**
> 
> Continuing to hand-write duplicated retry loops inside every node needing retry behavior as in Module 3's pattern applied without exception missing that LangGraph's built-in RetryPolicy handles the common simple case more cleanly with less duplicated code.

---

## 13. Summary

RetryPolicy configured declaratively at add_node lets LangGraph handle automatic node-level retries without duplicated hand-written retry loop code.

- It is the cleaner default for simple automatic retry needs reserving Module 3's manual loop for custom logic.
- Apply it consistently across every I/O-performing node for systematic reliability.
- The next topic Fallback Models covers switching to an entirely different model provider after repeated failures.

