# Retry Agent

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/retry-agent

Self-Healing Agent in the previous topic handled a call that was wrong and had to be corrected before trying again. Retry Agent covers a simpler and more common case. The call is correct but it failed because of something temporary such as a network timeout or a rate limit or a brief server error. It wires Module 20's retry policies and fallback models into one complete pattern.

No correction logic is needed here. The agent needs three things: a rule for which errors are worth retrying and exponential backoff with jitter between attempts and a fallback for when the primary provider stays down. Getting those three right is what separates a resilient agent from one that makes an outage worse.

![Retry Agent the same call retried with backoff no correction just persistence](../images/retry-agent/1786095559952-838122169.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An agent called an external weather API as a Module 9 tool and about five percent of calls failed with a read timeout. Each failed call was correct and would have worked a second later. The team first added a plain retry loop that retried any exception immediately. During a provider incident that loop tripled their request rate and they were rate limited even harder. They changed it to retry only timeouts and 429 and 5xx responses with exponential backoff and random jitter and a cap of three attempts. Most transient failures then resolved on the second attempt and requests during incidents fell back to a cached forecast instead of hammering the API.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Transient failures are a normal part of calling LLM providers and external APIs. Without retries a small fraction of users get errors for no good reason. With careless retries a short outage turns into a storm of repeated requests and duplicated side effects.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A Retry Agent retries only errors that can succeed on a later attempt and waits longer after each failure. It stops after a fixed number of attempts. Then it falls back to another model or provider or returns a clear message. The call itself is never changed.

---

## 2. Core Concepts

### 2.1 Distinguishing a transient failure from a wrong call

Transient errors are timeouts and connection resets and HTTP 429 rate limits and HTTP 5xx server errors. Permanent errors are HTTP 400 bad requests and 401 or 403 auth failures and 404 not found and validation errors. Retrying a permanent error only wastes time because it fails the same way every time. Those belong to the Self-Healing Agent from the previous topic or to a human.

### 2.2 Exponential backoff exactly Module 20

Each retry waits longer than the last. A common formula is base times 2 to the power of the attempt number with a maximum cap. Adding random jitter means waiting a random time between zero and that value. Jitter stops thousands of clients that failed at the same moment from all retrying at the same moment again. If the server sends a Retry-After header then wait at least that long.

### 2.3 Falling back to an alternate model exactly Module 20

If retries on the primary model keep failing then Module 20's fallback pattern switches to another model. A fallback on the same provider does not help during a provider wide outage. A useful fallback is a different provider or a different region or deployment. The fallback should only trigger on transient errors. A bad request will fail on the backup too.

### 2.4 A hard ceiling on attempts

A maximum attempt count makes the agent stop cleanly. Count every layer. The OpenAI Python SDK already retries twice by default and ChatOpenAI passes its max_retries setting to the SDK. If you wrap that in your own three attempt loop and a LangGraph RetryPolicy of three you can end up with 27 real requests for one user message. Pick one layer to own retries and set max_retries=0 on the others.

### 2.5 Idempotency for actions with side effects

A timeout does not tell you whether the server did the work. A payment API may have charged the card and then timed out before replying. Retrying that call blindly can charge twice. Generate one idempotency key per logical action and send it with every attempt. A server that supports keys returns the first result for repeats instead of acting again. Read only calls such as search or weather lookups are safe to retry without a key.

| Error | Example | Right response |
|---|---|---|
| Transient | Timeout or 429 or 503 | Retry with backoff then fallback |
| Permanent request error | 400 or 404 or a validation error | Do not retry. Fix the call (Self-Healing Agent) |
| Auth or permission | 401 or 403 | Do not retry. Alert or escalate to a human |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Retry Agent**
> 
> - Make the call exactly as built with no changes.
> - If it fails check whether the error is transient. If not then fail fast.
> - Wait using exponential backoff with jitter and respect any Retry-After header.
> - Retry until the attempt cap is reached.
> - If the primary is still failing call the fallback model or provider.
> - If everything fails return a clear message and log the failure.

![Self-Healing Agent fixing a wrong call versus Retry Agent simply repeating a right call that transiently failed](../images/retry-agent/1786095563192-372479818.png)

---

## 4. Architecture & System Design

### 4.1 A layered fallback chain

Retry with backoff then fallback to an alternate provider then a clean stop forms a layered resilience chain. Each layer only runs after the one before it is exhausted. Only one layer should own retries for a given call so attempts do not multiply.

---

## 5. Examples

### 5.1 A simple example

A retry helper with exponential backoff and full jitter. It retries only transient errors and fails fast on a bad request. The sleep function is passed in so the example records the waits instead of sleeping. A seeded random generator makes the output repeatable.

```python
import random

class TransientError(Exception):
    pass

class BadRequestError(Exception):
    pass

TRANSIENT = (TransientError, TimeoutError, ConnectionError)
rng = random.Random(7)

def call_with_backoff(fn, sleep, max_attempts=4, base=0.5, cap=8.0):
    for attempt in range(1, max_attempts + 1):
        try:
            return fn()
        except TRANSIENT as e:
            if attempt == max_attempts:
                raise
            delay = rng.uniform(0, min(cap, base * 2 ** (attempt - 1)))
            print(f"attempt {attempt} failed ({e}), sleeping {delay:.2f}s")
            sleep(delay)

failures = iter([TimeoutError("read timed out"), TransientError("429 rate limited")])

def weather_api():
    error = next(failures, None)
    if error:
        raise error
    return "Hyderabad: 29C"

slept = []
print(call_with_backoff(weather_api, slept.append))
print(f"total wait {sum(slept):.2f}s")

def bad_call():
    raise BadRequestError("400: unknown parameter 'tempature'")

try:
    call_with_backoff(bad_call, slept.append)
except BadRequestError as e:
    print("not retried:", e)
```

Output:

```text
attempt 1 failed (read timed out), sleeping 0.16s
attempt 2 failed (429 rate limited), sleeping 0.15s
Hyderabad: 29C
total wait 0.31s
not retried: 400: unknown parameter 'tempature'
```

### 5.2 A slightly bigger example

LangChain runnables have with_retry and with_fallbacks built in. Here a fake primary model always returns a 503 style error. It is tried three times and then the backup answers. The same two methods work on ChatOpenAI and any other chat model.

```python
from langchain_core.runnables import RunnableLambda

class ProviderDown(Exception):
    pass

calls = {"primary": 0, "backup": 0}

def primary(question: str) -> str:
    calls["primary"] += 1
    raise ProviderDown("503 from primary provider")

def backup(question: str) -> str:
    calls["backup"] += 1
    return f"backup model answer to: {question}"

resilient = RunnableLambda(primary).with_retry(
    retry_if_exception_type=(ProviderDown,),
    stop_after_attempt=3,
    exponential_jitter_params={"initial": 0.01, "max": 0.05},
).with_fallbacks([RunnableLambda(backup)])

print(resilient.invoke("What is the repo rate?"))
print(calls)
```

Output:

```text
backup model answer to: What is the repo rate?
{'primary': 3, 'backup': 1}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A high volume support agent made one shared resilient model object for the whole service. It disabled SDK retries and used with_retry for transient errors only and added a fallback to a deployment in another region. Retry and fallback counts went to Module 21's metrics. During a regional incident the fallback rate jumped from almost zero to most traffic and users saw slower answers instead of errors. The dashboard showed the incident before the provider's status page did.

---

## 6. Code Implementation

LangGraph can retry a node by itself. Pass a RetryPolicy to add_node with max_attempts and backoff settings and a retry_on function. The default retry_on in LangGraph does not retry common Python errors such as ValueError and it also treats TimeoutError as not retryable because TimeoutError is an OSError. Passing your own retry_on makes the rule explicit. Below the weather call for Kochi fails twice with a 503 and then succeeds. An empty city raises ValueError and fails at once without retries.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

class TransientError(Exception):
    pass

def is_transient(error: Exception) -> bool:
    return isinstance(error, (TransientError, TimeoutError, ConnectionError))

class State(TypedDict, total=False):
    city: str
    forecast: str

outages_left = {"Kochi": 2}

def fetch_forecast(state: State) -> dict:
    city = state["city"]
    print(f"calling weather API for {city!r}")
    if not city:
        raise ValueError("city is required")
    if outages_left.get(city, 0) > 0:
        outages_left[city] -= 1
        raise TransientError("503 Service Unavailable")
    return {"forecast": f"{city}: light rain"}

builder = StateGraph(State)
builder.add_node(
    "fetch_forecast",
    fetch_forecast,
    retry_policy=RetryPolicy(max_attempts=4, initial_interval=0.1, backoff_factor=2.0, jitter=True, retry_on=is_transient),
)
builder.add_edge(START, "fetch_forecast")
builder.add_edge("fetch_forecast", END)
graph = builder.compile()

print(graph.invoke({"city": "Kochi"})["forecast"])

try:
    graph.invoke({"city": ""})
except ValueError as e:
    print("failed fast without retry:", e)
```

Output:

```text
calling weather API for 'Kochi'
calling weather API for 'Kochi'
calling weather API for 'Kochi'
Kochi: light rain
calling weather API for ''
failed fast without retry: city is required
```

With real models the same layering looks like this. SDK retries are switched off so with_retry is the only retry layer. The fallback only handles transient errors and points at a second OpenAI compatible endpoint such as another region or another vendor. It needs API keys to run.

```python
import os
import openai
from langchain_openai import ChatOpenAI

TRANSIENT = (openai.APITimeoutError, openai.APIConnectionError, openai.RateLimitError, openai.InternalServerError)

primary = ChatOpenAI(model="gpt-4o-mini", max_retries=0, timeout=20).with_retry(
    retry_if_exception_type=TRANSIENT,
    stop_after_attempt=3,
    wait_exponential_jitter=True,
)
backup = ChatOpenAI(
    model=os.environ.get("BACKUP_MODEL", "gpt-4o-mini"),
    base_url=os.environ.get("BACKUP_BASE_URL"),
    api_key=os.environ.get("BACKUP_API_KEY"),
    max_retries=0,
    timeout=20,
)
model = primary.with_fallbacks([backup], exceptions_to_handle=TRANSIENT)
```

---

## 7. Libraries & Ecosystem

- RetryPolicy from langgraph.types passed as retry_policy to add_node for node level retries with backoff and jitter.
- with_retry and with_fallbacks on any LangChain runnable including chat models.
- The OpenAI SDK's built in retries controlled by max_retries which default to 2 and also apply inside ChatOpenAI.
- tenacity for declarative retries in plain Python functions with stop and wait and retry conditions.
- Module 21's tracing and metrics for retry counts and fallback rates.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Resolves most transient failures without the user ever seeing an error.
- Simpler than the Self-Healing Agent because it needs no classification model or correction step.
- Backoff with jitter protects a struggling provider instead of making the outage worse.
- A cross provider fallback keeps the product working during a provider outage.

### 8.2 Limitations

- Does nothing for a wrong call. That needs the Self-Healing Agent.
- Retrying an action with side effects such as a payment or a database insert can duplicate it unless the action is idempotent.
- Retries add latency. Three attempts with backoff can add several seconds to a request.
- A fallback model may answer differently or worse so test it with the same prompts.

### 8.3 Alternatives to consider

For a call that is wrong rather than unlucky the Self-Healing Agent from the previous topic is the right pattern. For long outages a circuit breaker from Module 20 stops calling a failing provider for a while instead of retrying every request.

---

## 9. Best Practices

- Retry only transient errors and fail fast on everything else.
- Use exponential backoff with jitter and honour Retry-After headers.
- Let exactly one layer own retries and set max_retries=0 on the others.
- Make side effects idempotent with an idempotency key before retrying them.
- Use a fallback on a different provider or region and test it regularly.

---

## 10. Real Company Usage

The AWS Architecture Blog post Exponential Backoff And Jitter by Marc Brooker (2015) showed with simulations that adding random jitter to backoff greatly reduces the total work clients cause during contention. Full jitter is now the common default.

Stripe's API accepts an Idempotency-Key header so a client can safely retry a payment request without charging twice. The same idea works for agent tools: send a key per logical action and let the server ignore duplicates.

The OpenAI Python SDK retries connection errors and 408 and 409 and 429 and 5xx responses twice by default with short exponential backoff. Knowing that default matters when you add your own retry layer on top.

---

## 11. Hands-on Project

Here is a runnable Retry Agent graph. A primary node retries transient errors with backoff and jitter up to three attempts. If they are all used up a backup node calls a second provider. Permanent errors skip retries and go straight to a clear failure message. Fake providers follow a script so the three scenarios are repeatable.

```python
import random
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class TransientError(Exception):
    pass

class PermanentError(Exception):
    pass

TRANSIENT = (TransientError, TimeoutError, ConnectionError)
MAX_ATTEMPTS = 3
rng = random.Random(42)
waits: list[float] = []

class FakeProvider:
    def __init__(self, name: str, script: list):
        self.name = name
        self.script = iter(script)

    def invoke(self, question: str) -> str:
        outcome = next(self.script, "ok")
        if isinstance(outcome, Exception):
            raise outcome
        return f"[{self.name}] answer to: {question}"

class State(TypedDict, total=False):
    question: str
    answer: str
    status: str
    log: list[str]

def build(primary: FakeProvider, backup: FakeProvider):
    def call_primary(state: State) -> dict:
        log = []
        for attempt in range(1, MAX_ATTEMPTS + 1):
            try:
                answer = primary.invoke(state["question"])
                return {"answer": answer, "status": "ok", "log": log + [f"primary ok on attempt {attempt}"]}
            except TRANSIENT as e:
                log.append(f"primary attempt {attempt}: {e}")
                if attempt < MAX_ATTEMPTS:
                    wait = rng.uniform(0, 0.5 * 2 ** (attempt - 1))
                    waits.append(wait)
                    time.sleep(wait)
            except PermanentError as e:
                return {"status": "failed", "log": log + [f"primary permanent error, no retry: {e}"]}
        return {"status": "use_backup", "log": log}

    def call_backup(state: State) -> dict:
        try:
            answer = backup.invoke(state["question"])
            return {"answer": answer, "status": "ok", "log": state["log"] + ["backup ok"]}
        except Exception as e:
            return {"status": "failed", "log": state["log"] + [f"backup failed: {e}"]}

    def give_up(state: State) -> dict:
        return {"answer": "Sorry, I could not answer that right now. Please try again later."}

    builder = StateGraph(State)
    builder.add_node("primary", call_primary)
    builder.add_node("backup", call_backup)
    builder.add_node("give_up", give_up)
    builder.add_edge(START, "primary")
    builder.add_conditional_edges("primary", lambda s: {"ok": END, "use_backup": "backup"}.get(s["status"], "give_up"), [END, "backup", "give_up"])
    builder.add_conditional_edges("backup", lambda s: END if s["status"] == "ok" else "give_up", [END, "give_up"])
    builder.add_edge("give_up", END)
    return builder.compile()

scenarios = {
    "one timeout then success": (FakeProvider("primary", [TimeoutError("read timed out")]), FakeProvider("backup", [])),
    "primary down": (FakeProvider("primary", [TransientError("503")] * 3), FakeProvider("backup", [])),
    "bad request": (FakeProvider("primary", [PermanentError("400 invalid model name")]), FakeProvider("backup", [])),
}
for name, (primary, backup) in scenarios.items():
    result = build(primary, backup).invoke({"question": "What is the GST rate on mobile phones?"})
    print(f"{name}:")
    for line in result["log"]:
        print(f"  {line}")
    print(f"  -> {result['answer']}")
print(f"backoff waits: {[round(w, 2) for w in waits]}")
```

Output:

```text
one timeout then success:
  primary attempt 1: read timed out
  primary ok on attempt 2
  -> [primary] answer to: What is the GST rate on mobile phones?
primary down:
  primary attempt 1: 503
  primary attempt 2: 503
  primary attempt 3: 503
  backup ok
  -> [backup] answer to: What is the GST rate on mobile phones?
bad request:
  primary permanent error, no retry: 400 invalid model name
  -> Sorry, I could not answer that right now. Please try again later.
backoff waits: [0.32, 0.01, 0.28]
```

In the first scenario one timeout is retried and the second attempt succeeds. In the second the primary fails three times and the backup answers. In the third a 400 error is not retried at all and the user gets a clear message at once. The waits come from the seeded jitter so they repeat exactly. Swap FakeProvider for the real model objects from section 6 to use it in production.

---

## 12. Production Tips & Debugging

- Track retry rate and fallback rate in Module 21's metrics. A rising rate is often the first sign of an upstream problem.
- Log the error type and attempt number for every retry so you can tell 429s from 5xx.
- Set a timeout on every call. A call that hangs forever is never retried.
- Check for idempotency before retrying any tool that writes data.
- Load test with injected failures to confirm that total attempts stay within your limits.

> **Common mistake**
> 
> Wrapping a non idempotent action such as a Module 22 database insert in retry logic without an idempotency key. A timeout can happen after the write succeeded so the retry writes a second record. Every recovered timeout then creates a duplicate.

---

## 13. Summary

A Retry Agent retries correct calls that failed for temporary reasons. It uses exponential backoff with jitter and a hard attempt cap. When the primary keeps failing it falls back to another provider. Permanent errors are never retried.

- Decide which errors are transient and make only those retryable.
- Count retries across every layer including the SDK so attempts do not multiply.
- Idempotency matters for any retried action that writes data.
- The next topic Planner + Executor moves from resilience patterns to a capstone that combines Module 17's planning with Module 16's worker agents.

