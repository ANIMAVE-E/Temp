# Circuit Breaker

*AI Engineer › LangGraph › Error Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/circuit-breaker

Retry Policies keep calling a failing service in the hope it recovers and Timeout Handling makes each of those calls wait up to its limit. A circuit breaker takes a different stance. Once a service has failed too many times recently you stop calling it for a while. That protects your own system from wasted waiting and protects the struggling service from extra load.

This pattern accepts that retrying has limits. Retrying a service that is down for minutes wastes time on every request and the extra traffic can slow the service's recovery. The name comes from the electrical circuit breaker that trips to stop current flowing when something is wrong.

![Too many recent failures the circuit opening to stop calling entirely then trying again cautiously after a cooldown](../images/circuit-breaker/1786090889312-394374048.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's agent kept retrying a partner API during a long outage. Every user request ran its own retries against the same dead service so each request waited through several timeouts and the partner received a flood of traffic while trying to recover. A circuit breaker that opened after a few failures made later requests fail fast and stopped the flood.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Repeatedly retrying a service that is persistently down wastes real time and resources across every single request and can even slow that service's eventual recovery by adding unnecessary load.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A circuit breaker stops calling a clearly persistently failing service entirely for a while protecting both your own system's performance and the already-struggling service from unnecessary additional load.

---

## 2. Core Concepts

### 2.1 Three states closed open half-open

A circuit breaker has three states. Closed means calls flow normally while failures are counted. Open means calls are rejected immediately without touching the service. Half open means the cooldown has passed and one trial call is allowed through to check whether the service has recovered.

### 2.2 Opening on a failure threshold

The circuit opens once failures within a recent window cross a configured threshold exactly the kind of decision Module 5's State-Based Routing pattern already covers checking accumulated history not just the latest call.

### 2.3 A cooldown before testing recovery

After opening the breaker waits for a cooldown period before it moves to half open. This gives the struggling service time to recover. During the cooldown every call fails fast in microseconds instead of waiting for a timeout.

### 2.4 Closing again after a successful test

If the half open trial call succeeds the breaker closes and normal traffic resumes. If it fails the breaker opens again and a fresh cooldown starts. Some libraries also lengthen the cooldown after repeated failed trials.

| State | Behavior |
|---|---|
| Closed | Calls flow normally |
| Open | Calls blocked immediately no attempt made |
| Half-open | One test call allowed deciding the next state |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow implementing a circuit breaker**
> 
> - Track recent call outcomes as in Module 5's State-Based Routing pattern applied to failure history.
> - Open the circuit once failures cross a configured threshold within a recent window.
> - Block calls immediately while open avoiding wasted attempts against a known-failing service.
> - After a cooldown allow one test call closing the circuit again if it succeeds.

![Closed calls flowing normally open calls blocked immediately half-open allowing one test call cycling between states](../images/circuit-breaker/1786090891299-610986225.png)

---

## 4. Architecture & System Design

### 4.1 Protecting both sides of a failing connection

A circuit breaker protects both sides of a failing connection. Your graph stops wasting time on calls that will fail and the external service is not flooded while it recovers. Keep one breaker per external dependency and share it across requests. A breaker stored inside one graph run's state would reset on every run and never open. In a multi process deployment each process has its own in memory breaker unless you keep the state in a shared store such as Redis.

---

## 5. Examples

### 5.1 A simple example

The smallest possible breaker is a failure counter. Once three calls in a row fail the remaining requests skip the call entirely. This version has no cooldown so it never recovers on its own. The Code Implementation section adds the cooldown and half open state.

```python
failure_threshold = 3
consecutive_failures = 0
calls_made = 0

def flaky_service():
    global calls_made
    calls_made += 1
    raise ConnectionError("Service down")

for request in range(1, 11):
    if consecutive_failures >= failure_threshold:
        continue
    try:
        flaky_service()
        consecutive_failures = 0
    except ConnectionError:
        consecutive_failures += 1

print("Requests handled:", 10)
print("Calls that reached the failing service:", calls_made)
print("Requests failed fast without a call:", 10 - calls_made)
```

Output:

```text
Requests handled: 10
Calls that reached the failing service: 3
Requests failed fast without a call: 7
```

### 5.2 A slightly bigger example

A breaker inside a LangGraph node combined with Module 5's conditional routing. The node records where the result came from and a router sends both failures and open circuit cases to a fallback node that serves a saved profile.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

breaker = {"failures": 0, "threshold": 2}

class State(TypedDict):
    query: str
    result: str
    source: str

def call_crm(query: str) -> str:
    raise ConnectionError("CRM timed out")

def crm_node(state: State) -> dict:
    if breaker["failures"] >= breaker["threshold"]:
        return {"source": "circuit_open"}
    try:
        result = call_crm(state["query"])
        breaker["failures"] = 0
        return {"result": result, "source": "crm"}
    except ConnectionError:
        breaker["failures"] += 1
        return {"source": "crm_failed"}

def route(state: State) -> str:
    return "done" if state["source"] == "crm" else "fallback"

def fallback_node(state: State) -> dict:
    return {"result": "Showing the last saved customer profile"}

builder = StateGraph(State)
builder.add_node("crm_node", crm_node)
builder.add_node("fallback_node", fallback_node)
builder.add_edge(START, "crm_node")
builder.add_conditional_edges("crm_node", route, {"done": END, "fallback": "fallback_node"})
builder.add_edge("fallback_node", END)
graph = builder.compile()

for i in range(1, 4):
    out = graph.invoke({"query": "customer 42", "result": "", "source": ""})
    print(f"Request {i}: source={out['source']} result={out['result']}")
```

Output:

```text
Request 1: source=crm_failed result=Showing the last saved customer profile
Request 2: source=crm_failed result=Showing the last saved customer profile
Request 3: source=circuit_open result=Showing the last saved customer profile
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform can wrap its CRM integration in a circuit breaker. During a CRM outage the breaker opens after a few failures. Conversations then get a saved customer profile straight away instead of each one waiting through timeouts and retries against a system that is already struggling.

---

## 6. Code Implementation

A complete circuit breaker with closed open and half open states. The clock is injectable so the demo can jump time forward instead of sleeping. Watch the trial call at t=31 fail and reopen the circuit and the trial at t=62 succeed and close it.

```python
import time

class CircuitOpenError(Exception):
    pass

class CircuitBreaker:
    def __init__(self, failure_threshold=3, cooldown_seconds=10, clock=time.monotonic):
        self.failure_threshold = failure_threshold
        self.cooldown_seconds = cooldown_seconds
        self.clock = clock
        self.state = "closed"
        self.failure_count = 0
        self.opened_at = 0.0

    def before_call(self):
        if self.state == "open":
            if self.clock() - self.opened_at >= self.cooldown_seconds:
                self.state = "half_open"
            else:
                raise CircuitOpenError("Circuit is open, skipping call")

    def record_success(self):
        self.state = "closed"
        self.failure_count = 0

    def record_failure(self):
        self.failure_count += 1
        if self.state == "half_open" or self.failure_count >= self.failure_threshold:
            self.state = "open"
            self.opened_at = self.clock()

    def call(self, func, *args, **kwargs):
        self.before_call()
        try:
            result = func(*args, **kwargs)
        except Exception:
            self.record_failure()
            raise
        self.record_success()
        return result

now = {"t": 0.0}
breaker = CircuitBreaker(failure_threshold=2, cooldown_seconds=30, clock=lambda: now["t"])
service_up = {"value": False}

def crm_lookup():
    if not service_up["value"]:
        raise ConnectionError("CRM unavailable")
    return "customer found"

def attempt(label):
    try:
        print(label, "->", breaker.call(crm_lookup), "| state:", breaker.state)
    except (ConnectionError, CircuitOpenError) as e:
        print(label, "->", type(e).__name__, "| state:", breaker.state)

attempt("t=0 call 1")
attempt("t=0 call 2")
attempt("t=0 call 3")
now["t"] = 31
attempt("t=31 test call")
now["t"] = 62
service_up["value"] = True
attempt("t=62 test call")
attempt("t=62 next call")
```

Output:

```text
t=0 call 1 -> ConnectionError | state: closed
t=0 call 2 -> ConnectionError | state: open
t=0 call 3 -> CircuitOpenError | state: open
t=31 test call -> ConnectionError | state: open
t=62 test call -> customer found | state: closed
t=62 next call -> customer found | state: closed
```

---

## 7. Libraries & Ecosystem

- Plain Python as in this topic. A small class is enough for one process.
- pybreaker: a maintained Python circuit breaker library with listeners and optional Redis backed shared state.
- Module 5's State-Based Routing which you use to send an open circuit to a fallback node.
- Fallback Models from earlier in this module which give an open circuit a useful alternative path.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Prevents wasted effort repeatedly calling a service that is clearly persistently failing.
- Reduces additional load on an already-struggling external service supporting its recovery.
- Fails fast and predictably once open rather than each call individually waiting through a timeout.

### 8.2 Limitations

- Adds real state-tracking complexity beyond simple retry or fallback logic alone.
- Choosing the right failure threshold and cooldown period needs real tuning against actual service behavior.

### 8.3 Alternatives to consider

For handling a different kind of failure malformed or invalid data rather than a service outage Validation Errors the next topic in this module covers that distinct concern.

---

## 9. Best Practices

- Reserve circuit breakers specifically for external potentially unreliable services not every single call in a graph.
- Tune failure threshold and cooldown period based on real observed behavior of the specific service.
- Combine a circuit breaker with fallback models from earlier in this module so an open circuit still has a graceful path forward.

---

## 10. Real Company Usage

The pattern was popularised by Michael Nygard's book Release It! and Martin Fowler's CircuitBreaker article. Netflix's Hystrix library made it widely known and Resilience4j is its maintained successor in the Java world.

Service meshes such as Istio and Envoy offer circuit breaking at the network level through outlier detection so you may already have one in front of an internal service.

Treat a breaker opening as an operational signal. Log every state change and alert when a breaker stays open so the team learns about the outage from monitoring rather than from users.

---

## 11. Hands-on Project

Here is a LangGraph node protected by the full circuit breaker. The order service is down for the first three calls and comes back before the fourth. The cooldown is only 0.3 seconds so the demo runs quickly.

```python
import time

class CircuitOpenError(Exception):
    pass

class CircuitBreaker:
    def __init__(self, failure_threshold=3, cooldown_seconds=10, clock=time.monotonic):
        self.failure_threshold = failure_threshold
        self.cooldown_seconds = cooldown_seconds
        self.clock = clock
        self.state = "closed"
        self.failure_count = 0
        self.opened_at = 0.0

    def before_call(self):
        if self.state == "open":
            if self.clock() - self.opened_at >= self.cooldown_seconds:
                self.state = "half_open"
            else:
                raise CircuitOpenError("Circuit is open, skipping call")

    def record_success(self):
        self.state = "closed"
        self.failure_count = 0

    def record_failure(self):
        self.failure_count += 1
        if self.state == "half_open" or self.failure_count >= self.failure_threshold:
            self.state = "open"
            self.opened_at = self.clock()

    def call(self, func, *args, **kwargs):
        self.before_call()
        try:
            result = func(*args, **kwargs)
        except Exception:
            self.record_failure()
            raise
        self.record_success()
        return result

from typing import TypedDict
from langgraph.graph import StateGraph, START, END

breaker = CircuitBreaker(failure_threshold=2, cooldown_seconds=0.3)
service = {"up": False}

def fetch_order_status(order_id: str) -> str:
    if not service["up"]:
        raise ConnectionError("Order service unavailable")
    return f"Order {order_id} is out for delivery"

class State(TypedDict):
    order_id: str
    answer: str

def order_node(state: State) -> dict:
    try:
        return {"answer": breaker.call(fetch_order_status, state["order_id"])}
    except CircuitOpenError:
        return {"answer": "Order service is busy. We will SMS you the status shortly."}
    except ConnectionError:
        return {"answer": "Could not reach the order service. Please try again."}

builder = StateGraph(State)
builder.add_node("order_node", order_node)
builder.add_edge(START, "order_node")
builder.add_edge("order_node", END)
graph = builder.compile()

def ask(label):
    out = graph.invoke({"order_id": "A1001", "answer": ""})
    print(f"{label}: [{breaker.state}] {out['answer']}")

ask("Call 1")
ask("Call 2")
ask("Call 3")
time.sleep(0.35)
service["up"] = True
ask("Call 4")
ask("Call 5")
```

Run this script and check the printed results. Calls 1 and 2 reach the service and fail which opens the circuit. Call 3 is rejected immediately with a friendly message and never touches the service. After the cooldown call 4 is the half open trial. It succeeds so the circuit closes and call 5 flows normally.

---

## 12. Production Tips & Debugging

- Tune failure threshold and cooldown period based on real observed behavior of the specific external service.
- Combine circuit breakers with fallback models giving an open circuit a graceful path forward.
- Log every circuit breaker state change and alert when a circuit opens since it usually means a real incident.

> **Common mistake**
> 
> Applying a circuit breaker to every single call in a graph indiscriminately including calls to reliable internal services that rarely fail adding unnecessary complexity where simple retry logic from earlier in this module would have been perfectly sufficient.

---

## 13. Summary

A circuit breaker stops calling a clearly persistently failing service entirely for a cooldown period protecting both your own system and the struggling service from unnecessary additional load.

- It tracks three states closed open and half-open cycling based on recent call outcomes.
- Reserve it specifically for external potentially unreliable services combined with fallback models for a graceful open-circuit path.
- The next topic Validation Errors covers handling malformed or invalid data a distinct failure mode from a service outage.

