# Recovery Flow

*AI Engineer › LangGraph › Error Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/recovery-flow

Every earlier topic in this module covered one resilience pattern on its own. Recovery flow is the capstone. It pulls try-catch retry policies fallback models timeout handling circuit breakers and validation error handling together into one layered strategy for a resilient graph.

No single pattern from this module handles every failure mode alone. A resilient node layers them on purpose: a timeout bounds how long to wait. A retry policy handles transient issues. A circuit breaker stops you hammering a service that keeps failing. A fallback gives a path forward when everything else has failed.

![Every pattern from this module layered together deliberately into one coherent genuinely resilient graph](../images/recovery-flow/1786091022173-717121003.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had added each resilience pattern from this module in different nodes but had never combined them in the node that made their most critical external call: the payment gateway. One evening the gateway slowed down. Calls hung for 60 seconds each and the retries made it worse. Redesigning that one node with a timeout then retry then circuit breaker then fallback meant later slowdowns cost a few seconds and a queued payment instead of a stuck checkout.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Knowing every resilience pattern on its own does not produce a resilient system. Real failures arrive in combinations: a slow service that also errors or an outage that lasts longer than any retry window. Only layers that work together cover them.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A layered recovery flow gives each failure mode its own defence and decides the order in which those defences run. That order decides the worst case latency and how many calls hit a struggling provider.

---

## 2. Core Concepts

### 2.1 Layering not choosing one pattern

A resilient node combines several patterns from this module. Each one addresses a different failure mode. Picking just one and hoping it covers everything leaves gaps.

### 2.2 The natural layering order

Timeout bounds each individual call. Retry handles transient failures inside that bound. The circuit breaker stops wasted effort against a service that keeps failing. The fallback provides the final path forward. Reading the layers from inside out tells you what each attempt costs.

### 2.3 Distinguishing failure types throughout

The Validation Errors topic earlier in this module showed that a malformed model output is not a service failure. Retrying the same prompt against the same model rarely fixes it and switching providers only hides it. A complete recovery flow sends validation failures to a repair or re-prompt path and keeps retry and fallback for service failures such as timeouts and connection errors.

### 2.4 Retries multiply across layers

Layers are not free. ChatOpenAI uses the OpenAI SDK default of 2 automatic retries. If the node also has RetryPolicy(max_attempts=3) a single failing request can reach the provider up to 3 x 3 = 9 times. The worst case wait grows the same way: with a 10 second timeout and RetryPolicy's default backoff of 0.5 and then 1 second the node can take about 31.5 seconds before it gives up. Decide which layer owns retries. Many teams set max_retries low on the client and let RetryPolicy do the retrying so the count is visible in one place.

### 2.5 Not every node needs every layer

A low-stakes internal node such as a logging step may only need basic try-catch. A business critical external call such as a payment or a model call on the main user path justifies the full layered treatment. Match the effort to the actual risk.

| Layer | Addresses | Typical tool in LangGraph |
|---|---|---|
| Timeout | A call that never returns | The timeout argument on the model or HTTP client |
| Retry | A transient temporary failure | RetryPolicy on the node |
| Circuit breaker | A service that keeps failing | A small custom class or a library such as pybreaker |
| Fallback | A sustained outage | with_fallbacks or a fallback branch in the node |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a complete recovery flow**
> 
> - Set an explicit timeout bounding how long any single call can take.
> - Add RetryPolicy for transient failures within that timeout and decide whether the client library also retries.
> - Wrap the call with a circuit breaker so a service that keeps failing is not called again and again.
> - Configure a fallback model or path for when the circuit is open or retries are exhausted.
> - Send validation failures to a separate repair path instead of the retry loop.

![Timeout retry circuit breaker and fallback layered together in sequence](../images/recovery-flow/1786091025322-285821446.png)

---

## 4. Architecture & System Design

### 4.1 Matching resilience effort to real risk

The right amount of layering depends on how critical and how unreliable a specific call is. A uniform maximal treatment everywhere adds latency and code with little gain.

Write down a latency budget for each critical node. If a checkout page must answer in 8 seconds then a 10 second timeout with three retries cannot fit. Either the timeout shrinks or the fallback must kick in sooner. The layers you choose must fit inside the time the user will actually wait.

---

## 5. Examples

### 5.1 A simple example

A node combining timeout and retry is the minimal layered treatment for a moderately important call. The fake service below hangs on its first call. The timeout turns the hang into a TimeoutError and RetryPolicy runs the node again.

```python
import time
from concurrent.futures import ThreadPoolExecutor, TimeoutError as FutureTimeout
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

executor = ThreadPoolExecutor(max_workers=4)
calls = {"n": 0}

def slow_then_fast_service(query: str) -> str:
    calls["n"] += 1
    if calls["n"] == 1:
        time.sleep(1.0)
    return f"Answer for {query}"

def call_with_timeout(func, arg, seconds: float):
    future = executor.submit(func, arg)
    try:
        return future.result(timeout=seconds)
    except FutureTimeout:
        raise TimeoutError(f"No reply within {seconds}s")

class State(TypedDict):
    query: str
    answer: str

def lookup(state: State) -> dict:
    return {"answer": call_with_timeout(slow_then_fast_service, state["query"], 0.3)}

builder = StateGraph(State)
builder.add_node("lookup", lookup, retry_policy=RetryPolicy(max_attempts=3, initial_interval=0.1, jitter=False, retry_on=TimeoutError))
builder.add_edge(START, "lookup")
builder.add_edge("lookup", END)
graph = builder.compile()

print(graph.invoke({"query": "order 42", "answer": ""}))
print("Service calls made:", calls["n"])
```

The output shows the answer plus Service calls made: 2. The first call timed out after 0.3 seconds and the retry succeeded. Without the timeout the node would simply have waited. Note that a timed out thread keeps running in the background. In real code prefer the timeout built into your HTTP or model client because it actually closes the connection. The example passes retry_on=TimeoutError on purpose. Python's built-in TimeoutError is a subclass of OSError and the default retry_on skips OSError so without it the node would fail on the first timeout.

### 5.2 A slightly bigger example

Fallback is where the failure type matters. with_fallbacks lets you choose which exceptions trigger the backup. Below a connection error moves to the backup model while a validation error is left to surface so it can go to a repair path.

```python
from langchain_core.runnables import RunnableLambda

def primary_model(prompt: str) -> str:
    raise ConnectionError("Primary provider is down")

def backup_model(prompt: str) -> str:
    return f"[backup] short answer to: {prompt}"

resilient = RunnableLambda(primary_model).with_fallbacks(
    [RunnableLambda(backup_model)],
    exceptions_to_handle=(ConnectionError, TimeoutError),
)

print(resilient.invoke("What is a circuit breaker?"))

def bad_input_model(prompt: str) -> str:
    raise ValueError("Prompt failed validation")

strict = RunnableLambda(bad_input_model).with_fallbacks(
    [RunnableLambda(backup_model)],
    exceptions_to_handle=(ConnectionError, TimeoutError),
)
try:
    strict.invoke("")
except ValueError as e:
    print("Not sent to fallback:", e)
```

The first call prints the backup answer. The second prints Not sent to fallback: Prompt failed validation. Passing exceptions_to_handle keeps the fallback for service failures only. The default of (Exception,) would have silently sent bad input to the backup model too.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A payment processing agent can apply the full layered recovery flow of timeout retry circuit breaker and fallback to its payment gateway call while a simple internal logging node uses only basic try-catch. The depth of resilience matches the real stakes of each call.

---

## 6. Code Implementation

A layered recovery flow for a mission-critical model call. The model client owns the timeout. The node owns the retries. with_fallbacks provides the backup provider.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langchain_anthropic import ChatAnthropic
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

primary_model = ChatOpenAI(model="gpt-4o-mini", timeout=10, max_retries=0)
fallback_model = ChatAnthropic(model="claude-sonnet-4-5", timeout=10, max_retries=0)
resilient_model = primary_model.with_fallbacks([fallback_model])

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = resilient_model.invoke(state["question"])
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node, retry_policy=RetryPolicy(max_attempts=2))
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"question": "Why does layered resilience matter?", "answer": ""})
print(result["answer"])
```

This needs OPENAI_API_KEY and ANTHROPIC_API_KEY and the langchain-openai and langchain-anthropic packages. Setting max_retries=0 on both clients means RetryPolicy is the only layer that retries. Each node attempt tries OpenAI first and then Anthropic so two attempts make at most four provider calls. RetryPolicy's default retry_on retries provider errors such as openai.APITimeoutError but skips ValueError TypeError and OSError so a bug in your own code is not retried. A circuit breaker is not shown here. The hands-on project adds it.

---

## 7. Libraries & Ecosystem

- Timeout arguments on model clients such as ChatOpenAI(timeout=...) and on HTTP clients such as httpx.
- RetryPolicy from langgraph.types for node level retries with backoff.
- with_fallbacks on any LangChain runnable for a backup model or chain.
- A small custom circuit breaker class or a library such as pybreaker.
- Module 17's Self-Correction for the validation-error branch of a complete recovery flow.
- Module 21's Observability next in this course for monitoring how often each resilience layer actually engages in production.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Provides comprehensive resilience that no single pattern from this module could provide alone.
- Matches the depth of protection to the real risk and importance of a specific call.
- Composes cleanly from mechanisms already covered in this module.

### 8.2 Limitations

- Full layering for every single node is overkill and wastes effort on low-stakes reliable internal calls.
- Layers multiply attempts and worst case latency so they need a deliberate design and not a copy-paste default.
- A circuit breaker kept in process memory is per worker. Several servers each keep their own count unless the state lives in a shared store such as Redis.

### 8.3 Alternatives to consider

To see how these layers behave under real traffic you need numbers on retries fallbacks and open circuits. Module 21 Observability next in this course covers the monitoring tools that confirm a recovery flow works as designed.

---

## 9. Best Practices

- Match the depth of layering to the importance and risk of each specific call and not a uniform maximum everywhere.
- Design the layers in their natural order: timeout then retry then circuit breaker then fallback.
- Let one layer own retries so a single request cannot hit a provider nine times.
- Test the complete recovery flow by simulating each failure mode on its own and confirming graceful handling.

---

## 10. Real Company Usage

The circuit breaker pattern was made popular by Michael Nygard's book Release It! and by Netflix's Hystrix library. Hystrix is now in maintenance mode and Netflix points users to resilience4j which still provides circuit breakers retries and time limiters for Java services.

The AWS Builders' Library article Timeouts retries and backoff with jitter describes how Amazon layers timeouts and capped retries with jitter so that retries do not overload a recovering service. RetryPolicy in LangGraph uses the same idea with backoff_factor max_interval and jitter.

The official OpenAI and Anthropic Python SDKs both retry connection errors and rate limit or server errors twice by default with exponential backoff. That is the first layer you get for free and the reason to think about how it stacks with RetryPolicy.

---

## 11. Hands-on Project

Here is a working payment node that combines every layer from this module: a timeout on each gateway call RetryPolicy for transient errors a circuit breaker and a fallback that queues the payment. It runs three requests: one against a flaky gateway and two against a gateway that is down.

```python
import time
from concurrent.futures import ThreadPoolExecutor, TimeoutError as FutureTimeout
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

executor = ThreadPoolExecutor(max_workers=4)

class CircuitBreaker:
    def __init__(self, failure_threshold=3, cooldown_seconds=30):
        self.failure_threshold = failure_threshold
        self.cooldown_seconds = cooldown_seconds
        self.failure_count = 0
        self.opened_at = None

    def is_open(self) -> bool:
        if self.opened_at is None:
            return False
        if time.monotonic() - self.opened_at > self.cooldown_seconds:
            self.opened_at = None
            self.failure_count = 0
            return False
        return True

    def record_failure(self):
        self.failure_count += 1
        if self.failure_count >= self.failure_threshold:
            self.opened_at = time.monotonic()

    def record_success(self):
        self.failure_count = 0

breaker = CircuitBreaker(failure_threshold=3, cooldown_seconds=30)
service = {"mode": "flaky", "calls": 0}

def payment_gateway(order_id: str) -> str:
    service["calls"] += 1
    if service["mode"] == "down":
        time.sleep(1.0)
    if service["mode"] == "flaky" and service["calls"] == 1:
        raise ConnectionError("Connection reset")
    return f"Payment for {order_id} captured"

def call_with_timeout(order_id: str, seconds: float = 0.2) -> str:
    future = executor.submit(payment_gateway, order_id)
    try:
        return future.result(timeout=seconds)
    except FutureTimeout:
        raise TimeoutError(f"Gateway gave no reply in {seconds}s")

def fallback(order_id: str) -> str:
    return f"Payment for {order_id} queued for later capture"

class State(TypedDict):
    order_id: str
    result: str

def capture_payment(state: State) -> dict:
    if breaker.is_open():
        return {"result": "Circuit open: " + fallback(state["order_id"])}
    try:
        reply = call_with_timeout(state["order_id"])
    except (ConnectionError, TimeoutError):
        breaker.record_failure()
        if breaker.is_open():
            return {"result": "Retries used up: " + fallback(state["order_id"])}
        raise
    breaker.record_success()
    return {"result": reply}

builder = StateGraph(State)
builder.add_node(
    "capture_payment",
    capture_payment,
    retry_policy=RetryPolicy(max_attempts=3, initial_interval=0.1, jitter=False, retry_on=(ConnectionError, TimeoutError)),
)
builder.add_edge(START, "capture_payment")
builder.add_edge("capture_payment", END)
graph = builder.compile()

for mode, order_id in [("flaky", "ORD-1"), ("down", "ORD-2"), ("down", "ORD-3")]:
    service["mode"] = mode
    before = service["calls"]
    result = graph.invoke({"order_id": order_id, "result": ""})
    print(f"{mode:5} -> {result['result']} | gateway calls: {service['calls'] - before}")
```

Run it and you get this output:

```text
flaky -> Payment for ORD-1 captured | gateway calls: 2
down  -> Retries used up: Payment for ORD-2 queued for later capture | gateway calls: 3
down  -> Circuit open: Payment for ORD-3 queued for later capture | gateway calls: 0
```

ORD-1 failed once with a connection reset and RetryPolicy's second attempt succeeded. ORD-2 timed out three times. On the third failure the breaker opened and the node returned the fallback instead of raising. ORD-3 never touched the gateway at all because the circuit was open. The breaker threshold equals max_attempts on purpose so the last retry always ends in the fallback and not in an error.

---

## 12. Production Tips & Debugging

- Design layered resilience for your most critical nodes and match depth to real risk.
- Test each layer's behaviour on its own before trusting the combined flow.
- Count retries fallbacks and open circuits in production. Module 21's Observability shows how to check the design works as intended.

> **Common mistake**
> 
> Treating one resilience pattern such as RetryPolicy alone as enough protection for a mission-critical call. Real production failures span several modes: timeouts sustained outages and services that keep failing. No single pattern covers them all.

---

## 13. Summary

A complete recovery flow layers timeout retry circuit breaker and fallback together. It gives comprehensive resilience that no single pattern from this module could provide alone.

- Match the depth of layering to the real importance and risk of each specific call.
- Keep retries in one layer and route validation failures to a repair path and not the retry loop.
- This completes the Error Handling module. The next module Observability covers seeing how a graph actually behaves in production.

