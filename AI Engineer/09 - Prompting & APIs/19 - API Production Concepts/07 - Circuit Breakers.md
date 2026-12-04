# Circuit Breakers

*AI Engineer › Prompting & APIs › API Production Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/circuit-breakers

The previous lesson covered retry policies the rules that decide when a failed request deserves another try. This lesson covers circuit breakers that take over once those retries keep failing stopping calls to a service entirely instead of continuing to hammer it.

![A circuit breaker moving between closed calls flowing normally open calls blocked and half-open a trial call testing recovery](../images/circuit-breakers/1785915249665-953190374.png)

*This is exactly what a circuit breaker is: a state machine that blocks calls to a failing service and periodically tests whether it has recovered.*

---

## 1. Introduction

### 1.1 What is it?

A circuit breaker is a safeguard that stops calling a service once it keeps failing instead of letting every request keep hitting it. It tracks failures and once too many happen it blocks further calls for a while and fails fast instead.

### 1.2 Why does it exist?

Circuit breakers exist because retrying a genuinely broken service over and over wastes time adds load to something already struggling and can slow down or overwhelm the caller too. Failing fast protects both sides once a service is clearly down.

### 1.3 Why should you learn it?

Distributed systems depend on many services calling each other and AI apps add LLM providers and vector databases and tool APIs to that list. When an LLM provider has an outage every request to it can hang for 30 seconds before timing out. Knowing how to stop that with a circuit breaker and switch to a fallback model is essential for keeping one broken dependency from taking down everything connected to it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A power grid uses physical circuit breakers that trip and cut power the moment current gets dangerously high protecting the rest of the system from damage. A software circuit breaker does the same thing for a failing service cutting off calls before the failure spreads.

### 2.2 Business problem

> 💡 **Business problem**
> 
> When a downstream service goes down every caller retrying it repeatedly can pile up waiting requests and exhaust connection pools slowing down the entire application even parts that have nothing to do with the failing service. A circuit breaker solves this by failing fast instead of piling up failed attempts.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a circuit breaker one failing dependency can cascade into a system-wide outage as threads and connections pile up waiting on calls that were never going to succeed. Cutting off calls early keeps the failure contained to just the one broken service.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Circuit breaker | A safeguard that blocks calls to a failing service once failures cross a threshold |
| Closed state | The normal state where calls are allowed through as usual |
| Open state | The tripped state where calls are blocked and fail immediately without being attempted |
| Half-open state | A trial state where a limited number of calls are allowed through to test if the service has recovered |

### 3.2 Fundamental principles

A circuit breaker tracks recent failures for one dependency. Once failures cross a configured threshold it trips open and rejects calls at once without attempting them. After a cool down period it moves to half-open and lets a trial call through. Only errors that say the dependency is unhealthy should count. Timeouts and connection errors and 5xx responses count. A 400 caused by a bad prompt says nothing about the provider's health and should not trip the breaker.

![No circuit breaker letting a client keep retrying a failing service into resource exhaustion compared with a circuit breaker failing fast with a fallback response](../images/circuit-breakers/1785915252450-222542316.png)

*This is exactly the protection a circuit breaker provides: failing fast instead of piling up doomed requests against a broken service.*

### 3.3 Important components

- A failure threshold defining how many failures trip the breaker open.
- An open state timeout controlling how long calls stay blocked before a trial is allowed.
- A half-open trial mechanism testing recovery with a small number of calls.
- A fallback response returned immediately while the breaker is open.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Allow a call through while the circuit is closed.
> - Track whether that call succeeds or fails.
> - If failures cross the threshold trip the circuit open and block further calls.
> - After the open state timeout passes allow a single trial call through in the half-open state.
> - Close the circuit again if the trial succeeds or trip back open if it fails.

### 4.2 Internal processing

Internally a circuit breaker keeps a count of recent failures. The simplest version counts consecutive failures and resets on success. Production libraries often use a rolling window and trip when the failure rate over the last N calls or the last few seconds crosses a percentage. On every call it decides whether to allow the call or reject it or send a trial.

![An incoming call checked against circuit state attempted and tracked when closed failed fast when open and trialed once when half-open](../images/circuit-breakers/1785915254377-253452009.png)

*This decision sequence is exactly how a circuit breaker decides whether to allow block or trial a call.*

### 4.3 Data flow

A circuit breaker's behavior comes down to three settings working together: how many failures trip it open how long it stays open and how it tests recovery in the half-open state.

![A circuit breaker broken into failure threshold open state timeout and half-open trial rule](../images/circuit-breakers/1785915256412-83605460.png)

*These three settings working together are exactly what define a circuit breaker's behavior.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a full request path the circuit breaker wraps the call to each dependency together with the retry layer covered in the previous lesson. Each failed call after its retries counts as one failure for the breaker. Once the breaker trips open further calls fail fast with a fallback such as a backup model or a cached answer instead of hitting the struggling service at all.

![A client call passing through an API gateway and retry layer into a circuit breaker that routes to the downstream service when closed or a fallback when open](../images/circuit-breakers/1785915258370-897299253.png)

*This is exactly where a circuit breaker sits in a production request path stopping cascading failures once retries are consistently exhausted.*

### 5.2 Component interaction

- Retry policies covered in the previous lesson handle short blips. A circuit breaker handles sustained outages by counting calls that still fail after their retries.
- Rate limiting covered in the next lesson controls how much traffic a service accepts working alongside circuit breakers to protect it from overload.
- Monitoring and alerting covered later in this module notify engineers the moment a circuit breaker trips open.

### 5.3 Scalability considerations

Circuit breakers should be tracked per downstream dependency not globally so one failing service trips its own breaker without blocking calls to unrelated healthy services.

### 5.4 Where it fits in production

Circuit breakers fit into any production system with service-to-service calls sitting between the retry layer and the downstream service to stop cascading failures during an outage.

---

## 6. Examples

### 6.1 Beginner example

Building a simple breaker that trips open after three consecutive failures and blocks calls for thirty seconds.

### 6.2 Intermediate example

Adding a half-open state that allows one trial call after the timeout and closes the circuit again only if that call succeeds. Pair it with a fallback so users still get an answer while the breaker is open.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An AI support assistant calls a primary LLM provider through a circuit breaker. During a provider outage the breaker trips after a few failures. For the next thirty seconds every request goes straight to a backup model from a second provider without waiting for a timeout. A trial call then checks whether the primary has recovered.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable circuit breaker with a primary and a backup LLM function. A fake clock makes the timeline easy to follow and the output identical on every run.

```python
from enum import Enum


class State(Enum):
    CLOSED = "closed"
    OPEN = "open"
    HALF_OPEN = "half_open"


class CircuitOpenError(Exception):
    pass


class CircuitBreaker:
    def __init__(self, name, clock, failure_threshold=3, open_seconds=30):
        self.name = name
        self.clock = clock
        self.failure_threshold = failure_threshold
        self.open_seconds = open_seconds
        self.state = State.CLOSED
        self.failures = 0
        self.opened_at = None

    def _move(self, new_state):
        if new_state != self.state:
            print(f"  [{self.name}] {self.state.value} -> {new_state.value}")
            self.state = new_state

    def call(self, func, *args, **kwargs):
        if self.state == State.OPEN:
            if self.clock() - self.opened_at < self.open_seconds:
                raise CircuitOpenError(f"{self.name} is open")
            self._move(State.HALF_OPEN)
        try:
            result = func(*args, **kwargs)
        except Exception:
            self.failures += 1
            if self.state == State.HALF_OPEN or self.failures >= self.failure_threshold:
                self._move(State.OPEN)
                self.opened_at = self.clock()
            raise
        self.failures = 0
        self._move(State.CLOSED)
        return result


now = [0.0]
primary_up = [False]
primary_calls = [0]


def primary_llm(prompt):
    primary_calls[0] += 1
    if not primary_up[0]:
        raise ConnectionError("503 from primary provider")
    return f"primary: {prompt}"


def backup_llm(prompt):
    return f"backup: {prompt}"


breaker = CircuitBreaker("primary-llm", clock=lambda: now[0], failure_threshold=3, open_seconds=30)


def ask(prompt):
    try:
        return breaker.call(primary_llm, prompt)
    except CircuitOpenError:
        return backup_llm(prompt) + " (fast fail)"
    except ConnectionError:
        return backup_llm(prompt)


if __name__ == "__main__":
    for t in [0, 1, 2, 3, 4]:
        now[0] = t
        print(f"t={t:>2}s", ask("hi"))
    primary_up[0] = True
    now[0] = 40
    print("t=40s", ask("hi"))
    print("calls sent to primary:", primary_calls[0])

```

### 7.2 Code explanation

- CircuitBreaker takes a clock function so tests can control time. In production you would pass time.monotonic.
- While open it raises CircuitOpenError immediately until open_seconds have passed. Then it moves to half-open and lets one call through.
- Any failure in half-open trips it straight back open. A success resets the count and closes it.
- ask falls back to the backup model both when the primary fails and when the breaker rejects the call. Only the second case is a fast fail with no waiting.
- The output shows three real failures then two fast fails and then recovery at t=40. Only four calls ever reached the primary.

```text
t= 0s backup: hi
t= 1s backup: hi
  [primary-llm] closed -> open
t= 2s backup: hi
t= 3s backup: hi (fast fail)
t= 4s backup: hi (fast fail)
  [primary-llm] open -> half_open
  [primary-llm] half_open -> closed
t=40s primary: hi
calls sent to primary: 4
```

### 7.3 Best coding practices

- Keep one breaker per downstream dependency and never one global breaker across unrelated services.
- Count only failures that reflect the dependency's health such as timeouts and 5xx and not client errors like 400.
- Return a sensible fallback while the breaker is open such as a backup model or a cached answer.
- Log every state transition since open and half-open transitions show exactly when a dependency degraded.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pybreaker and aiobreaker are lightweight Python circuit breaker libraries.
- resilience4j is a Java library implementing circuit breakers alongside retry and rate limiting.
- Polly is a .NET resilience library with a configurable circuit breaker.
- LiteLLM Router can put a model deployment into cooldown after repeated failures and send traffic to fallback models.

### 8.2 Frameworks

Envoy and service meshes built on it such as Istio use outlier detection to eject hosts that return too many errors. This gives circuit breaking at the network level without application code changes.

### 8.3 Tools

Dashboards built on top of monitoring systems like Grafana commonly visualize circuit breaker state per service making degrading dependencies obvious at a glance.

### 8.4 When to use each

Use a circuit breaker for any call to an external or downstream service where a prolonged outage is possible especially calls made frequently enough that piling up failures would hurt the caller too.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Stops cascading failures by failing fast instead of piling up doomed requests.
- Gives a failing service breathing room to recover since it briefly stops receiving traffic.

### 9.2 Drawbacks

- An overly sensitive threshold can trip the breaker open during brief harmless blips.
- Requires a sensible fallback response that is not always easy to define for every call.

### 9.3 Trade-offs

Circuit breakers trade a small chance of unnecessarily blocking a recovering service for a large reduction in the risk of one failing dependency cascading into a wider outage.

### 9.4 Common mistakes

- Setting the failure threshold too low tripping the breaker on normal occasional errors.
- Sharing one breaker across multiple unrelated downstream services letting one bad dependency block calls to healthy ones.
- Forgetting to define a fallback response so the open state still surfaces a raw error to users.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice pairs a circuit breaker with a sensible fallback tracks it per dependency and tunes the failure threshold using real historical error rates rather than guesswork.

### 10.2 Optimization techniques

Combine circuit breakers with retry policies carefully: retries should exhaust first and the breaker should trip on sustained failure not on a single retry exhausting.

### 10.3 Performance recommendations

Keep the half-open trial to a small number of calls so recovery detection is fast without risking a flood of requests hitting a service that is still struggling.

---

## 11. Real Company Usage

### 11.1 Netflix

Netflix popularised the circuit breaker pattern in production with its Hystrix library built to stop cascading failures across its microservices. Hystrix is now in maintenance mode and Netflix points users to resilience4j.

### 11.2 Envoy

Envoy which was created at Lyft provides circuit breaking limits and outlier detection that ejects failing hosts from a load balancing pool.

### 11.3 Shopify

Shopify open sourced Semian which is a Ruby library that adds circuit breakers and bulkheads to calls to databases and external services.

### 11.4 Microsoft

Microsoft's Azure Architecture Center documents the Circuit Breaker pattern and the open source Polly library brings it to .NET applications.

### 11.5 Google

Google's Site Reliability Engineering book describes client side adaptive throttling. Clients reject some requests locally when the backend's acceptance rate drops which works much like a circuit breaker.

### 11.6 Production architecture

A typical production system wraps every downstream call including each LLM provider in its own circuit breaker. A fallback model or cached answer is served while a breaker is open and trip events go to monitoring so engineers are alerted when a dependency starts failing broadly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client for a flaky downstream service wrapping every call in a circuit breaker with a sensible fallback response.

### 12.2 Step-by-step implementation

1. Write a function that calls a service which fails under simulated load.
2. Wrap the call in a circuit breaker with a configurable failure threshold.
3. Implement the open state failing fast with a fallback response instead of attempting the call.
4. Implement the half-open state allowing a single trial call after a timeout.
5. Test the full flow: closed tripped open half-open trial and recovery back to closed.

### 12.3 Production-ready approach

A production-ready version tracks a separate breaker per downstream dependency logs every state transition and exposes breaker state through monitoring so a tripped breaker is immediately visible to the team.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is sharing a single circuit breaker instance across multiple unrelated service calls so one failing dependency incorrectly blocks calls to a completely healthy one.

### 13.2 Debugging techniques

When a breaker trips unexpectedly check the failure threshold against the service's actual baseline error rate since a threshold tuned for a different service is a frequent cause.

### 13.3 Monitoring

Track circuit breaker state per dependency continuously since a breaker stuck open is one of the clearest signals that a downstream service needs attention.

### 13.4 Logging

Log every state transition including the failure count that triggered it and the timestamp so incidents can be reconstructed after the fact.

### 13.5 Security

Make sure fallback responses returned while a breaker is open never leak internal error details or stack traces to the end user.

### 13.6 Cost optimization

A well-tuned circuit breaker reduces cost too since it stops wasted compute on calls that were never going to succeed. It also frees server workers that would otherwise sit waiting on timeouts during an outage.

---

## 14. Summary

### 14.1 Key takeaways

- A circuit breaker stops calling a service once it keeps failing protecting both the caller and the struggling service.
- It moves through closed and open and half-open states based on recent failures.
- Only health related errors such as timeouts and 5xx should count toward tripping it.
- Fallback responses such as a backup model keep the caller working while the breaker is open.

### 14.2 Important points to remember

- Track breakers per downstream dependency never share one across unrelated services.
- Always define a sensible fallback response for the open state.
- The next lesson covers rate limiting that controls how much traffic a service accepts in the first place.

### 14.3 Quick revision

A circuit breaker moves between closed open and half-open states blocking calls to a service that keeps failing instead of letting requests pile up against it. The next lesson covers rate limiting exploring how a system controls how much traffic it accepts before problems even start.

![This lesson on circuit breakers leading to the next lesson on rate limiting](../images/circuit-breakers/1785915260521-701280268.png)

*Circuit breakers react to failures already happening. The next lesson covers controlling how much traffic a service accepts in the first place.*

