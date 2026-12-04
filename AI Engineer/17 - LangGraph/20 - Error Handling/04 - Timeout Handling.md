# Timeout Handling

*AI Engineer › LangGraph › Error Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/timeout-handling

Retry Policies and Fallback Models both assume that a call fails with a clear error. Timeout handling deals with a worse case. The call does not fail at all. It just keeps waiting and neither a retry nor a fallback can start until something forces it to stop.

A hung call is worse than a failed one because nothing downstream knows anything is wrong. A timeout turns an open ended wait into a normal exception that the other patterns in this module can respond to.

![A call that hangs a timeout cutting it off the graph moving on instead of freezing](../images/timeout-handling/1786090819968-715562166.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's custom tool called a partner API with the requests library and no timeout. During a partial network issue the connection stayed open without sending data. The node never returned and the whole graph run froze with no error in the logs. Adding timeout=10 to the request turned the hang into a requests.Timeout exception that the existing retry logic could handle.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A call that hangs indefinitely neither succeeding nor failing silently freezes an entire graph run and no amount of retry or fallback logic can help until something first forces that hang to become an actual catchable error.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A timeout turns a silent indefinite hang into a real catchable failure the necessary first step before retry or fallback logic can do anything useful at all.

---

## 2. Core Concepts

### 2.1 Every external call needs a timeout

Any node that does I/O (an API call a model call or a database query) needs a deliberate time limit. Library defaults vary a lot. The requests library has no timeout at all unless you pass one so a stuck connection can wait forever. httpx defaults to 5 seconds. The OpenAI Python SDK (used by ChatOpenAI) allows up to 10 minutes for a response by default which is far too long for a chat user.

### 2.2 Choosing a reasonable timeout value

Too short a timeout cancels slow but healthy calls. Too long a timeout defeats the purpose. Base the value on measured latency. A common starting point is a little above the p99 latency of that call. LLM calls need more care because a long answer takes longer to generate. Streaming (Module 13) helps here because you can time out on the gap between chunks rather than on the whole answer.

### 2.3 A timeout raises a catchable exception

When a timeout fires you get an exception you can catch. The exact type depends on the library: openai.APITimeoutError for the OpenAI SDK httpx.TimeoutException for httpx requests.Timeout for requests and the built in TimeoutError for asyncio.wait_for. Catch the specific type so you can tell a slow call apart from other failures as Module 20's Try/Catch topic showed.

### 2.4 Timeouts and retries work together

A timed out call is a natural candidate for Retry Policies but check what your policy retries. LangGraph's default retry_on does not retry the built in TimeoutError because it is a kind of OSError. Pass retry_on=TimeoutError (or your library's timeout class) explicitly. Also remember that client side retries multiply the wait. A 10 second timeout with max_retries=2 can take about 30 seconds before you see an error.

| Without a Timeout | With a Timeout |
|---|---|
| A hung call freezes the graph indefinitely | A hung call becomes a catchable error |
| Retry and fallback logic never even triggers | Retry and fallback logic can respond normally |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow adding timeout handling**
> 
> - Identify every node performing I/O with no explicit timeout configured.
> - Set a reasonable timeout value based on real expected latency for that specific call.
> - Let a timeout raise a real catchable exception.
> - Combine with Retry Policies or Fallback Models to actually respond to that timeout.

![A retry addressing a call that fails fast versus a timeout addressing a call that never returns at all](../images/timeout-handling/1786090822954-71052202.png)

---

## 4. Architecture & System Design

### 4.1 The necessary first layer of resilience

Timeouts are the first layer of resilience because retries fallbacks and circuit breakers only react to failures and a hung call never fails on its own. Set a time limit at the client level (the model or HTTP client) for each call. For async nodes recent LangGraph releases also accept a timeout argument on add_node that cancels the whole node attempt. Check that your installed version supports it before relying on it.

---

## 5. Examples

### 5.1 A simple example

asyncio.wait_for puts a time limit on any coroutine. The simulated payment gateway would take 5 seconds but the caller gives up after 0.5 seconds and gets a TimeoutError it can handle.

```python
import asyncio
import time

async def slow_gateway_call():
    await asyncio.sleep(5)
    return "payment confirmed"

async def main():
    start = time.perf_counter()
    try:
        result = await asyncio.wait_for(slow_gateway_call(), timeout=0.5)
        print(result)
    except TimeoutError:
        print(f"Gave up after {time.perf_counter() - start:.1f} seconds")

asyncio.run(main())
```

Output:

```text
Gave up after 0.5 seconds
```

### 5.2 A slightly bigger example

For custom tools that call APIs (Module 9) set the timeout on the HTTP client. httpx lets you give a short connect timeout and a longer overall timeout for reading the response.

```python
import httpx

timeout = httpx.Timeout(10.0, connect=3.0)
print(timeout)

client = httpx.Client(timeout=timeout)
print(client.timeout.read, client.timeout.connect)
client.close()
```

Output:

```text
Timeout(connect=3.0, read=10.0, write=10.0, pool=10.0)
10.0 3.0
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A checkout agent can set a 10 second timeout on its payment gateway call. A stuck connection then surfaces as a clear exception within seconds. The agent can retry once and then tell the customer to try again instead of leaving them on a spinner.

---

## 6. Code Implementation

A model call with an explicit 10 second timeout and one client retry. The except clause catches openai.APITimeoutError specifically so other errors are not mistaken for a slow call. You need an OPENAI_API_KEY to run it.

```python
import openai
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-4o-mini", timeout=10, max_retries=1)

try:
    response = model.invoke("What is LangGraph?")
    print(response.text)
except openai.APITimeoutError as e:
    print(f"The call did not complete in time: {e}")
```

---

## 7. Libraries & Ecosystem

- The timeout and max_retries parameters on chat models such as ChatOpenAI (Module 7).
- timeout on httpx and requests calls inside custom tools (Module 9). requests waits forever if you leave it out.
- asyncio.wait_for for putting a limit on any async operation.
- RetryPolicy with an explicit retry_on for retrying timeouts and the add_node timeout argument in recent LangGraph releases.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Turns a silent indefinite hang into a real actionable failure the rest of a resilience strategy can respond to.
- Protects an entire graph run from freezing due to one stuck external call.
- Combines naturally with retry and fallback patterns already covered in this module.

### 8.2 Limitations

- Too aggressive a timeout can cancel slow-but-working calls unnecessarily.
- Choosing the right timeout value needs real testing against actual latency data not a guess.

### 8.3 Alternatives to consider

For preventing repeated calls to a service that is clearly persistently failing beyond just timing out individual slow calls Circuit Breaker the next topic in this module covers that additional protective layer.

---

## 9. Best Practices

- Set an explicit timeout on every node performing I/O never leaving a call to wait indefinitely by default.
- Choose timeout values based on real measured latency data for that specific call not an arbitrary guess.
- Combine timeouts with RetryPolicy letting a timed-out call be retried automatically.

---

## 10. Real Company Usage

The requests documentation itself warns that nearly all production code should pass a timeout because requests does not time out by default.

Cloud providers such as AWS describe the same practice in their resilience guidance. Set timeouts on every remote call and pick values from measured latency.

In a review it is worth searching the code for every requests or httpx call and every model constructor and checking that each has a deliberate timeout.

---

## 11. Hands-on Project

Here is a LangGraph node that combines a real timeout with a RetryPolicy. The simulated service is slow on the first attempt (2 seconds) and fast after that. The node allows 0.5 seconds per attempt.

```python
import asyncio
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

attempts = {"n": 0}

async def external_service() -> str:
    attempts["n"] += 1
    delay = 2.0 if attempts["n"] == 1 else 0.1
    await asyncio.sleep(delay)
    return f"Completed on attempt {attempts['n']}"

class State(TypedDict):
    result: str

async def call_with_timeout(state: State) -> dict:
    result = await asyncio.wait_for(external_service(), timeout=0.5)
    return {"result": result}

builder = StateGraph(State)
builder.add_node(
    "call_with_timeout",
    call_with_timeout,
    retry_policy=RetryPolicy(retry_on=TimeoutError, max_attempts=3, initial_interval=0.2),
)
builder.add_edge(START, "call_with_timeout")
builder.add_edge("call_with_timeout", END)
graph = builder.compile()

result = asyncio.run(graph.ainvoke({"result": ""}))
print(result)
print("Attempts needed:", attempts["n"])
```

Run this script and check the printed results. The first attempt was cut off after 0.5 seconds by asyncio.wait_for which raised TimeoutError. Because the policy says retry_on=TimeoutError LangGraph retried and the second attempt finished in time. Without retry_on the default policy would not retry a TimeoutError and the graph would fail on the first attempt.

---

## 12. Production Tips & Debugging

- Audit every I/O-performing node specifically for a missing timeout configuration treating it as a production readiness gap.
- Base timeout values on real measured latency percentiles for the specific call not a generic guess.
- Always pair a timeout with retry or fallback logic since a timeout alone only stops the hang it does not resolve the underlying issue.
- Remember the total wait. Timeout times (retries plus one) is the worst case a user may sit through.

> **Common mistake**
> 
> Leaving a node's external call with no explicit timeout configured assuming the underlying library's default behavior is adequate when a stuck connection could then hang that node and the entire graph run indefinitely with no way for retry or fallback logic to ever even engage.

---

## 13. Summary

Timeout handling turns a silent indefinite hang into a real catchable failure the necessary foundation every other resilience pattern in this module depends on.

- Set explicit timeouts on every I/O-performing node based on real measured latency data.
- Always pair timeouts with retry or fallback logic to actually respond to the resulting failure.
- The next topic Circuit Breaker covers preventing repeated calls to a service that is clearly persistently failing.

