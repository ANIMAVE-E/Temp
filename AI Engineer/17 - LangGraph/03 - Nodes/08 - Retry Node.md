# Retry Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/retry-node

The Error Handling Node topic covered catching a failure and recording it in state. A retry node goes one step further. It tries the risky call again automatically because many real failures such as a brief network glitch or a rate limit succeed on the second or third attempt.

Not every failure deserves a retry. A timeout is often worth retrying. A clearly invalid input is not because sending the same bad input again fails the same way. Knowing the difference matters as much as the retry mechanism itself.

![A call failing retrying up to a limit then either succeeding or giving up and recording the error](../images/retry-node/1786064455073-376202899.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A production agent sometimes got a rate limit error from its model provider during traffic spikes such as a big sale day. Adding a retry with a short wait between attempts fixed most of these automatically. The limit usually cleared within a second or two and the user never saw an error.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Treating every failure as final turns temporary problems such as a brief timeout into a visible failure that the user has to deal with.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A retry node recovers from temporary failures automatically. Fewer brief glitches turn into errors the user sees.

---

## 2. Core Concepts

### 2.1 A retry loop with a maximum attempt count

A retry node wraps the risky call in a loop. It tries again on failure up to a fixed maximum number of attempts and then gives up.

### 2.2 Backoff waiting longer between attempts

Instead of retrying instantly it waits a little longer before each new attempt. This is called backoff. Exponential backoff doubles the wait each time such as 1 then 2 then 4 seconds. A small random extra wait called jitter stops many clients from retrying at the same moment.

### 2.3 Deciding what deserves a retry

Temporary failures such as a timeout or a rate limit or a 5xx server error are usually worth retrying. Permanent failures such as invalid input or a wrong API key fail the same way every time and should not be retried.

### 2.4 Giving up gracefully after the limit

Once the maximum attempts are used up a retry node should behave like the Error Handling Node pattern. It records the final failure in state instead of crashing.

### 2.5 LangGraph's built in RetryPolicy

You do not always need a hand written loop. add_node accepts retry_policy=RetryPolicy(...) from langgraph.types. By default it makes up to 3 attempts with a first wait of 0.5 seconds that doubles each time plus jitter. Its default retry_on check skips common programming errors such as ValueError and TypeError and KeyError. For HTTP errors from requests or httpx it retries only 5xx responses. The whole node runs again on each attempt.

| RetryPolicy field | Default | Meaning |
|---|---|---|
| max_attempts | 3 | Total attempts including the first |
| initial_interval | 0.5 | Seconds to wait before the first retry |
| backoff_factor | 2.0 | Multiplier applied to the wait after each retry |
| max_interval | 128.0 | Upper limit on any single wait |
| jitter | True | Adds a random extra wait of up to one second |
| retry_on | default_retry_on | Exception types or a function deciding what to retry |

| Failure Type | Worth Retrying? |
|---|---|
| Network timeout or connection error | Yes |
| Rate limit error (HTTP 429) | Yes with backoff |
| Server error (HTTP 5xx) | Yes |
| Invalid input or bad request (HTTP 400) | No. It will fail the same way again |
| Wrong API key (HTTP 401) | No. Fix the configuration |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing a retry node**
> 
> - Set a maximum number of attempts.
> - Wrap the risky call in a loop that tries up to that many times.
> - Retry only exception types that are likely temporary.
> - On each failure wait before trying again and make the wait longer each time.
> - If every attempt fails record the final error in state instead of crashing.

![Retry attempts waiting a little longer each time avoiding hammering a struggling service](../images/retry-node/1786064457037-525816713.png)

---

## 4. Architecture & System Design

### 4.1 Deciding what to retry

A temporary failure such as a timeout or a rate limit is worth retrying. A permanent failure such as bad input will fail the same way again and should not be retried.

![Temporary failures worth retrying versus permanent failures that should not be retried](../images/retry-node/1786064458682-935725455.png)

---

## 5. Examples

### 5.1 A simple example

A small retry helper with exponential backoff. It retries a ConnectionError but lets a ValueError through at once because bad input will never succeed.

```python
import time

def call_with_retry(func, max_attempts=3, base_delay=0.1):
    for attempt in range(1, max_attempts + 1):
        try:
            return func(attempt)
        except ConnectionError as e:
            print(f"Attempt {attempt} failed: {e}")
            if attempt == max_attempts:
                raise
            time.sleep(base_delay * 2 ** (attempt - 1))

def flaky_service(attempt: int) -> str:
    if attempt < 3:
        raise ConnectionError("server busy")
    return "data received"

def bad_input_service(attempt: int) -> str:
    raise ValueError("PIN code must have 6 digits")

print(call_with_retry(flaky_service))
try:
    call_with_retry(bad_input_service)
except ValueError as e:
    print("Not retried:", e)
```

```text
Attempt 1 failed: server busy
Attempt 2 failed: server busy
data received
Not retried: PIN code must have 6 digits
```

### 5.2 A slightly bigger example

LangGraph has retries built in. Pass a RetryPolicy to add_node and LangGraph reruns the whole node when it raises. Here the node fails twice and succeeds on the third attempt.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

calls = {"count": 0}

class State(TypedDict):
    result: str

def fetch_rates(state: State) -> dict:
    calls["count"] += 1
    if calls["count"] < 3:
        raise ConnectionError(f"Simulated failure on attempt {calls['count']}")
    return {"result": f"Rates fetched on attempt {calls['count']}"}

builder = StateGraph(State)
builder.add_node(
    "fetch_rates",
    fetch_rates,
    retry_policy=RetryPolicy(max_attempts=3, initial_interval=0.1, backoff_factor=2.0),
)
builder.add_edge(START, "fetch_rates")
builder.add_edge("fetch_rates", END)

graph = builder.compile()
print(graph.invoke({"result": ""}))
```

```text
{'result': 'Rates fetched on attempt 3'}
```

The node body has no try block at all. LangGraph caught the two ConnectionErrors and ran the node again each time. It waited 0.1 and then 0.2 seconds plus up to one second of random jitter. If the third attempt had failed too the exception would have reached the caller. Combine it with the Error Handling Node pattern when you want a clean error field instead.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A data enrichment graph called a third party API that sometimes timed out under load. Wrapping that call in a retry with three attempts and growing backoff fixed most of these timeouts. A real error was recorded only in the rare case when all three attempts failed.

---

## 6. Code Implementation

A retry loop around a model call. It retries only temporary OpenAI errors with exponential backoff and jitter and records anything else at once. The model is created with max_retries=0 so the SDK's own retries do not stack on top of this loop. Set OPENAI_API_KEY before running it.

```python
import random
import time
from typing import TypedDict
import openai
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini", max_retries=0, timeout=30)

RETRYABLE = (
    openai.RateLimitError,
    openai.APITimeoutError,
    openai.APIConnectionError,
    openai.InternalServerError,
)

class State(TypedDict):
    question: str
    answer: str
    error: str

def answer_with_retry(state: State) -> dict:
    max_attempts = 3
    for attempt in range(1, max_attempts + 1):
        try:
            response = model.invoke(state["question"])
            return {"answer": response.text, "error": ""}
        except RETRYABLE as e:
            if attempt == max_attempts:
                return {"answer": "", "error": f"Failed after {max_attempts} attempts: {e}"}
            time.sleep(2 ** (attempt - 1) + random.uniform(0, 0.5))
        except openai.APIError as e:
            return {"answer": "", "error": f"Not retried: {e}"}
    return {"answer": "", "error": "Unreachable"}

builder = StateGraph(State)
builder.add_node("answer_with_retry", answer_with_retry)
builder.add_edge(START, "answer_with_retry")
builder.add_edge("answer_with_retry", END)

graph = builder.compile()
result = graph.invoke({"question": "What is a retry node?", "answer": "", "error": ""})
print(result)
```

---

## 7. Libraries & Ecosystem

- RetryPolicy from langgraph.types which adds retries to any node through add_node(..., retry_policy=...).
- time.sleep or asyncio.sleep in an async node to wait between attempts in a hand written loop.
- tenacity a popular Python library with ready made retry decorators and backoff often used instead of a hand rolled loop.
- The max_retries setting on chat models such as ChatOpenAI which retries API calls inside the SDK.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Recovers from temporary failures automatically without any error reaching the user.
- Backoff avoids making a struggling service worse by hammering it with instant retries.
- Builds directly on the error handling pattern from the previous topic.

### 8.2 Limitations

- Retrying a permanent failure such as bad input wastes time without ever succeeding.
- Many retries with long backoff can push a node's worst case latency very high.
- Retrying a step that has side effects such as sending a payment or an email can do it twice. Make such steps idempotent before adding retries.

### 8.3 Alternatives to consider

When a failure needs a person to look at it and decide what to do next instead of an automatic retry the next topic Human Input Node covers that pattern.

---

## 9. Best Practices

- Only retry failure types that are likely to be temporary and not every exception.
- Cap the maximum attempts and the total wait so a struggling call cannot stall the whole graph.
- Retry in one layer only. If the SDK already retries set its max_retries to 0 or keep your own loop small.
- Log every retry attempt to see how often retries are needed in production.

---

## 10. Real Company Usage

The official OpenAI and Anthropic Python SDKs retry connection errors and rate limits and server errors a few times with backoff by default. So even a plain model call already has some retry logic underneath.

Teams usually set retry counts and backoff once in shared configuration such as a common RetryPolicy rather than inventing the pattern again in every node.

Tracking how often retries succeed versus run out is a useful production signal. A sudden rise usually means an external dependency is failing.

---

## 11. Hands-on Project

Here is a working retry node that simulates an unreliable call. It fails twice and succeeds on the third attempt.

```python
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    attempts_made: int
    result: str
    error: str

def unreliable_call(attempt_number: int) -> str:
    if attempt_number < 3:
        raise ConnectionError(f"Simulated failure on attempt {attempt_number}")
    return "Success on attempt 3"

def call_with_retry(state: State) -> dict:
    max_attempts = 3
    for attempt in range(1, max_attempts + 1):
        try:
            result = unreliable_call(attempt)
            return {"attempts_made": attempt, "result": result, "error": ""}
        except ConnectionError as e:
            if attempt == max_attempts:
                return {"attempts_made": attempt, "result": "", "error": str(e)}
            time.sleep(0.1 * 2 ** (attempt - 1))
    return {"attempts_made": 0, "result": "", "error": "Unreachable"}

builder = StateGraph(State)
builder.add_node("call_with_retry", call_with_retry)
builder.add_edge(START, "call_with_retry")
builder.add_edge("call_with_retry", END)

graph = builder.compile()
result = graph.invoke({"attempts_made": 0, "result": "", "error": ""})
print(result)
```

```text
{'attempts_made': 3, 'result': 'Success on attempt 3', 'error': ''}
```

Run this script and check the printed result. The simulated call failed on the first two attempts and succeeded on the third. attempts_made confirms this and the error field is empty because the retry finally succeeded.

---

## 12. Production Tips & Debugging

- Separate exceptions worth retrying from those that will always fail the same way. Catch only the first kind in the retry loop.
- Cap total retry time in production so a slow failing dependency cannot stall a whole graph run.
- With RetryPolicy the whole node runs again. Keep the risky call near the start of the node or in a node of its own so earlier work is not repeated.
- Log the number of attempts made and the final outcome. This helps spot flaky dependencies over time.

> **Common mistake**
> 
> Retrying every exception type including invalid input that fails the same way on every attempt. This wastes time with no chance of success.

---

## 13. Summary

A retry node tries a risky call again on failure up to a limit. It uses backoff to avoid overwhelming a struggling service.

- Only retry failures that are likely to be temporary.
- Use RetryPolicy on add_node for a whole node or a hand written loop for one specific call.
- Give up gracefully after the limit and record the final error just like the Error Handling Node pattern.
- The next topic Human Input Node covers pausing a graph so a real person can give input or make a decision.

