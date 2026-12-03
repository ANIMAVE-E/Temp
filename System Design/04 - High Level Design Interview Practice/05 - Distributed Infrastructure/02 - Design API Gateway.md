# Design API Gateway

*High Level Design Interview Practice › Distributed Infrastructure*

Difficulty: **Medium** · Asked: **High** · Companies: Amazon, Kong, Apigee · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-api-gateway

## 1. Problem Statement

Design an API gateway, the single entry point sitting in front of a large collection of backend microservices, handling authentication, rate limiting, and routing centrally so no individual backend service has to reimplement any of it. This project already has dedicated designs for rate limiting and load balancing, and this gateway reuses both directly rather than re-deriving them. What is genuinely new here is resilience: when one backend service starts failing, the gateway must actively stop hammering it with more requests, giving it room to recover, rather than blindly forwarding traffic to an already-struggling service.

![A request is authenticated and routed, and only forwarded to its target backend if that backend's circuit is currently closed; an open circuit fails the request fast instead](../images/design-api-gateway/1785207945849-610697237.png)

The technique that provides this resilience is the circuit breaker pattern, a per-backend state machine that trips open after repeated failures, refuses to forward further requests while open, and only cautiously tests recovery with a small number of trial requests before fully trusting that backend again.

---

## 2. Functional Requirements

The gateway should authenticate and authorize every incoming request before it reaches any backend service. It should route a request to the correct backend service based on its path or host. It should rate limit requests, reusing this project's existing rate limiter design. It should detect a backend service that is failing repeatedly and stop forwarding requests to it temporarily, automatically resuming once that service appears to have recovered.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the second is the genuinely new problem this design centers on.

![Centralized cross-cutting concerns, resilience to a failing backend, low added latency, consistent enforced security at the edge, and flexible routing across many services](../images/design-api-gateway/1785207955138-654433383.png)

Centralized cross-cutting concerns means every backend service should not have to reimplement its own authentication, rate limiting, and routing logic. Resilience to a failing backend means one struggling service must never be hammered even harder by a gateway that keeps blindly forwarding to it. Low added latency means sitting in front of every single request has to add only minimal overhead. Consistent, enforced security at the edge means authentication and authorization happen the same way for every request, not left to each backend's own discretion. And flexible routing means the gateway adapts smoothly as backend services are added, removed, or restructured over time.

---

## 4. Clarifying Questions

- Should this design assume the rate limiter and load balancer already covered elsewhere in this project, or re-derive them here as well?
- What failure signal should trip a circuit open, consecutive failures, a failure rate over a rolling window, or both?
- How long should a circuit stay open before attempting recovery, and is that duration fixed or does it grow on repeated failed recovery attempts?
- Should authentication support multiple schemes, such as API keys and JWTs, or a single, uniform scheme?
- Is request or response transformation, such as aggregating several backend calls into one client-facing response, in scope for this design?

---

## 5. Assumptions & Constraints

This design assumes rate limiting and backend instance load balancing reuse this project's own dedicated designs directly, and focuses instead on what is genuinely new here, circuit breaking for backend resilience. A circuit is assumed to trip open after a small, fixed number of consecutive failures, and to allow a single trial request after a fixed cooldown period, rather than a more elaborate rolling-window failure-rate calculation. Authentication is assumed centralized at the gateway, with backend services trusting requests that have already passed through it rather than re-validating identity themselves.

---

## 6. Capacity Estimation

A platform at real scale might route hundreds of thousands of requests per second across potentially hundreds of distinct backend services sitting behind one gateway. The gateway's own added latency needs to stay a small fraction of total request time, since it sits on the critical path of every single request regardless of which backend eventually serves it. Even a genuinely well-run platform sees individual backend services fail, degrade, or restart routinely, which is exactly the everyday condition circuit breaking exists to handle gracefully.

![Hundreds of thousands of requests per second across potentially hundreds of backend services, minimal added gateway latency, and individual backend failures as a routine, expected condition](../images/design-api-gateway/1785207967335-149918506.png)

---

## 7. High-Level Architecture

An incoming request passes through authentication and authorization, then the rate limiter, before the request router determines its target backend service. Each backend service has its own dedicated circuit breaker; a request only reaches that service if its circuit is currently closed, otherwise it fails fast at the gateway itself, never reaching the already-struggling backend.

![A request is authenticated, rate limited, and routed; each backend service has its own circuit breaker, and only a closed, healthy circuit actually forwards traffic to it](../images/design-api-gateway/1785207976347-236988837.png)

### 7.1 The Circuit Breaker State Machine

A circuit starts closed, forwarding requests normally. Once failures reach a configured threshold, it trips open, and every request destined for that backend fails immediately at the gateway rather than being forwarded. After a cooldown period elapses, the circuit moves to half-open, cautiously allowing a small number of trial requests through; a successful trial closes the circuit fully, while a failed one reopens it for another full cooldown.

![A circuit moves from closed to open once failures reach a threshold, and from open to half-open after a cooldown, closing again only if a trial request actually succeeds](../images/design-api-gateway/1785207986282-150197601.png)

### 7.2 Failing Fast

While a circuit is open, a request destined for that backend is rejected immediately at the gateway itself, never actually reaching the struggling service, which is exactly what gives that backend room to recover rather than being kept under continuous load.

![A request destined for a backend whose circuit is open is rejected immediately at the gateway, never forwarded to the already-struggling service](../images/design-api-gateway/1785207996344-485140620.png)

### 7.3 Half-Open Recovery Trials

Once a circuit's cooldown has elapsed, rather than assuming full recovery outright, only a small number of trial requests are allowed through. A successful trial is real evidence the backend has genuinely recovered, closing the circuit fully; a failed one means it has not, and the circuit reopens for another full cooldown before trying again.

![After a cooldown elapses, a small number of trial requests test genuine recovery, closing the circuit on success or reopening it on failure](../images/design-api-gateway/1785208013222-619391784.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Authentication and Authorization | Verifies a request's identity and permissions before anything else | Security enforcement needs to happen once, consistently, at the edge | Scales horizontally, stateless |
| Rate Limiter | Enforces per-client request limits, reusing this project's own design | Protects backend capacity from being overwhelmed by any single client | Shared infrastructure with the rate limiter design |
| Request Router | Determines which backend service a request targets | A single entry point has to know how to reach every backend service | Scales with request volume, stateless |
| Circuit Breaker | Tracks failure state per backend service and decides whether to forward or fail fast | This is where backend resilience is actually enforced | One instance per backend service, lightweight state |
| Backend Service Instances | The actual microservices doing real work behind the gateway | The gateway exists to sit in front of these, not replace them | Scales and load balances independently, reusing this project's load balancer design |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /* | ANY | Every client-facing request, authenticated, rate limited, routed, and circuit-checked before forwarding |
| /admin/circuits | GET | Inspect the current circuit state of every backend service |

The gateway deliberately exposes almost no API surface of its own beyond the pass-through routing itself, its real job is transparently sitting in front of every backend service's existing API, not defining a new one.

---

## 10. Database Design

![Route mapping a path to its backend service, BackendService, and CircuitState tracking each service current failure count and circuit state](../images/design-api-gateway/1785396017184-866285167.png)

CircuitState is deliberately lightweight, in-memory state per gateway instance rather than a heavily durable, cross-instance-synchronized record, since a brief inconsistency in circuit state across gateway instances during recovery is an acceptable trade for keeping the check itself extremely fast.

---

## 11. Data Modeling Decisions

Circuit state is kept per gateway instance rather than in a shared, centrally-coordinated store, since the whole point of a circuit breaker is a fast, local decision made on every single request, and requiring cross-instance coordination on that hot path would undermine the low-latency requirement the entire design centers on. Routes are modeled as a simple, small lookup table, path to backend service, kept in memory and updated far less often than requests are actually routed.

---

## 12. High-Level Data Flow

### 12.1 Normal Flow

![An authenticated, rate-limited, routed request passes through a closed circuit to a healthy backend service](../images/design-api-gateway/1785209360606-419298536.png)

### 12.2 Circuit Open Flow

![Repeated backend failures trip the circuit open, subsequent requests fail fast without reaching the struggling backend, and a later trial request succeeding closes the circuit again](../images/design-api-gateway/1785396866291-818313796.png)

---

## 13. Detailed Workflows

The happy path is the normal flow above, a healthy backend behind a closed circuit serving requests cleanly. The workflow worth walking through separately is a backend degrading and recovering, several consecutive failures trip its circuit open, every subsequent request for that specific backend fails immediately at the gateway rather than adding to its load, and only once the cooldown elapses does a single trial request cautiously test whether the backend has genuinely recovered, closing the circuit for real only once that trial actually succeeds.

---

## 14. Caching Strategy

![A very recently validated authentication token is reused from a brief cache; a token not recently seen is validated fresh, then cached](../images/design-api-gateway/1785208048929-398275042.png)

Caching token validation briefly avoids re-running a potentially expensive authentication check on every single request from the same, already-verified client within a short window, without meaningfully weakening the security guarantee itself.

---

## 15. Message Queues & Async Processing

![Every request the gateway handles is logged and measured asynchronously through a queue, rather than on the request's own critical path](../images/design-api-gateway/1785208057010-773044910.png)

Queuing access logging and metrics collection keeps that bookkeeping work from ever adding latency to the actual request being served, which matters given how directly gateway latency affects every single request on the platform.

---

## 16. Load Balancing Strategy

![Once a request is routed to a specific backend service, this project's own load balancer design handles selecting a healthy instance of that service](../images/design-api-gateway/1785208067162-680600671.png)

The gateway's routing decision, which service, is a distinct concern from load balancing, which specific instance of that service, and this design deliberately reuses the existing load balancer design for the latter rather than re-deriving instance selection here.

---

## 17. Scaling Strategy

![Rising gateway latency or CPU usage triggers adding more stateless gateway instances](../images/design-api-gateway/1785208078651-920563954.png)

Because the gateway itself is stateless, aside from each instance's own lightweight, locally-converging circuit state, scaling out is simply a matter of adding more instances behind its own load balancer, exactly like scaling any other stateless service in this project.

---

## 18. Database Scaling

The route table is small and read far more often than written, easily replicated across every gateway instance. Circuit state deliberately does not scale as a shared, centrally-consistent store at all, each instance maintains its own, converging to a consistent view of a backend's health within a few request cycles.

---

## 19. Consistency & Availability

![Whether a request is genuinely authenticated and authorized is strongly enforced, never a soft check; a specific backend's circuit state is per-instance and converges quickly, with a brief cross-instance inconsistency acceptable](../images/design-api-gateway/1785208093052-800793346.png)

Security enforcement cannot tolerate any ambiguity, an unauthenticated request must never slip through, while a circuit briefly disagreeing across two gateway instances about one backend's exact health is a harmless, self-correcting inconsistency given how quickly each instance's own view converges from real, ongoing traffic.

---

## 20. Reliability & Fault Tolerance

![One backend service failing heavily trips only its own circuit open, while a completely unrelated backend service keeps serving its own requests entirely normally](../images/design-api-gateway/1785208099602-746226137.png)

Per-backend circuit isolation is what keeps one service's outage from ever becoming a platform-wide one, a failing payment service, for instance, should never drag down an entirely unrelated search service just because they happen to share the same gateway.

---

## 21. Security Considerations

![A request failing authentication or authorization is rejected immediately at the gateway, never reaching any backend service at all](../images/design-api-gateway/1785208107208-84965745.png)

Centralizing security enforcement at the edge, rather than trusting each backend service to independently and correctly implement its own, is this design's defining security contribution, a single, consistently-enforced gate is far harder to accidentally get wrong than dozens of separate, backend-specific implementations of the same check.

---

## 22. Monitoring & Observability

Per-backend circuit state and trip frequency are the clearest signals of which services are genuinely healthy right now, and how often a given backend has recently needed protecting. Gateway-added latency, tracked separately from total backend response time, is worth its own dedicated monitoring, since it directly reflects the overhead this single choke point adds to every request on the platform.

---

## 23. Bottlenecks & Single Points of Failure

![The gateway itself becoming a single point of failure if not scaled and made redundant, one backend service degrading and needing circuit isolation, and authentication validation cost added to every single request](../images/design-api-gateway/1785208113378-210081616.png)

The first of these is why the gateway itself is designed to be entirely stateless and horizontally scalable, a single, non-redundant gateway instance would recreate exactly the kind of single point of failure this design otherwise protects backend services from.

---

## 24. Trade-Offs

| Approach | Backend protection under failure | Recovery speed | Where it breaks down |
|---|---|---|---|
| Circuit breaker with fail-fast and half-open trials | Strong, a failing backend stops receiving traffic almost immediately | Moderate, gated by a deliberate cooldown and cautious trial | A too-short cooldown risks repeatedly re-triggering on a backend that needs more recovery time |
| No circuit breaking, always forward and let requests time out | None, a struggling backend keeps receiving full load | Immediate once the backend recovers on its own | Continues piling load onto an already-failing service, often making its recovery slower or impossible |
| A fixed, unconditional backoff with no half-open testing | Strong while backed off | Slow, resumes on a timer regardless of actual recovery | Either resumes too early against a still-broken backend, or waits needlessly long past actual recovery |

> The circuit breaker pattern is the right default because it is the only approach that actively protects a struggling backend while still recovering as soon as genuine evidence of recovery actually exists, rather than either ignoring the problem or waiting on a fixed timer disconnected from real backend health.

---

## 25. Cost Optimization

Circuit breaking itself is a real cost optimization as much as a resilience feature, failing fast at the gateway avoids the wasted compute and connection resources a struggling backend would otherwise spend on requests it was never going to successfully serve anyway. Caching authentication validation briefly avoids repeating an identity check far more often than a client's own token actually changes.

---

## 26. Edge Cases

- A backend fails just once, isolated and non-repeating, correctly staying below the failure threshold rather than needlessly tripping the circuit open.
- A circuit's single half-open trial request happens to be an unusually slow but ultimately successful one, correctly closing the circuit rather than treating slowness alone as a failure.
- Two different backend services are both degraded at the same time, correctly resulting in two independent, isolated open circuits rather than one interfering with the other.
- A gateway instance restarts, correctly starting with a fresh, closed circuit for every backend rather than assuming the worst from before the restart.

---

## 27. Production Considerations

A change to circuit breaker thresholds or cooldown durations needs careful, gradual rollout with real monitoring of trip frequency, since overly aggressive settings can start needlessly isolating backends that were only briefly, harmlessly slow. Authentication logic changes deserve particular caution, since a bug here either wrongly locks out genuine users or, far worse, wrongly lets an unauthenticated request through to a backend service.

---

## 28. Future Improvements

A rolling-window failure-rate calculation, rather than a simple consecutive-failure count, would let the circuit breaker distinguish a genuinely degraded backend from one that merely had a brief, isolated blip. Request and response transformation, letting the gateway aggregate several backend calls into a single, client-facing response, would extend this design beyond pure routing and resilience into a fuller API composition layer.

---

## 29. Follow-Up Questions

- How would you extend the circuit breaker from a simple consecutive-failure count to a rolling-window failure-rate calculation?
- How would you handle circuit state consistency across many gateway instances without adding meaningful latency to the request path?
- How would you design request and response transformation, such as aggregating multiple backend calls into one response, on top of this architecture?

---

## 30. Final Architecture Diagram

![The complete system: a request is authenticated, rate limited, and routed, with a dedicated circuit breaker per backend service protecting each one independently, all watched by monitoring](../images/design-api-gateway/1785208119385-960382187.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the circuit breaker state machine, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a circuit tripping open after repeated failures, failing fast while open, and both possible half-open outcomes, a successful trial closing it and a failed trial reopening it.

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Scenario 1: the circuit opens after 3 failures, then recovers via a successful trial.
        CircuitBreaker breaker1 = new CircuitBreaker(3, 5000, 1);
        breaker1.recordFailure(0);
        breaker1.recordFailure(100);
        breaker1.recordFailure(200); // 3rd consecutive failure: circuit should trip open here
        System.out.println("Breaker1 state after 3 failures: " + breaker1.state());

        System.out.println("Breaker1 allowRequest(300) while open, cooldown not yet elapsed: " + breaker1.allowRequest(300));

        boolean trialAllowed = breaker1.allowRequest(5300); // cooldown (5000ms) has now elapsed since it opened at 200
        System.out.println("Breaker1 allowRequest(5300) after cooldown elapses (a trial): " + trialAllowed);
        System.out.println("Breaker1 state during the trial: " + breaker1.state());

        breaker1.recordSuccess(); // the trial request succeeds
        System.out.println("Breaker1 state after a successful trial: " + breaker1.state());
        System.out.println("Breaker1 allowRequest(5400) now that it is closed again: " + breaker1.allowRequest(5400));

        // Scenario 2: the circuit opens the same way, but its half-open trial fails, reopening it.
        CircuitBreaker breaker2 = new CircuitBreaker(3, 5000, 1);
        breaker2.recordFailure(0);
        breaker2.recordFailure(100);
        breaker2.recordFailure(200);
        System.out.println("Breaker2 state after 3 failures: " + breaker2.state());

        boolean trialAllowed2 = breaker2.allowRequest(5300);
        System.out.println("Breaker2 allowRequest(5300), a trial: " + trialAllowed2);
        breaker2.recordFailure(5300); // the trial request fails
        System.out.println("Breaker2 state after a failed trial: " + breaker2.state());
        System.out.println("Breaker2 allowRequest(5400) immediately after reopening: " + breaker2.allowRequest(5400));
    }
}

// A circuit breaker for one backend service: closed under normal operation,
// open and failing fast after repeated failures, and half-open to cautiously
// test recovery after a cooldown period.
class CircuitBreaker {
    private enum State { CLOSED, OPEN, HALF_OPEN }

    private State state = State.CLOSED;
    private int failureCount = 0;
    private long openedAt = -1;
    private int halfOpenTrialsUsed = 0;

    private final int failureThreshold;
    private final long cooldownMillis;
    private final int halfOpenTrialsAllowed;

    CircuitBreaker(int failureThreshold, long cooldownMillis, int halfOpenTrialsAllowed) {
        this.failureThreshold = failureThreshold;
        this.cooldownMillis = cooldownMillis;
        this.halfOpenTrialsAllowed = halfOpenTrialsAllowed;
    }

    // Returns whether a request destined for this backend should be forwarded
    // right now, transitioning from open to half-open once the cooldown has elapsed.
    boolean allowRequest(long now) {
        if (state == State.OPEN) {
            if (now - openedAt >= cooldownMillis) {
                state = State.HALF_OPEN; // cooldown elapsed: cautiously start testing recovery
                halfOpenTrialsUsed = 0;
            } else {
                return false; // still cooling down: fail fast, never forwarded
            }
        }

        if (state == State.HALF_OPEN) {
            if (halfOpenTrialsUsed >= halfOpenTrialsAllowed) {
                return false; // already used up this window's trial allowance
            }
            halfOpenTrialsUsed++;
            return true; // this is a trial request
        }

        return true; // CLOSED: forward normally
    }

    // Call after a forwarded request actually succeeds.
    void recordSuccess() {
        if (state == State.HALF_OPEN) {
            state = State.CLOSED; // the trial succeeded: genuine recovery confirmed
        }
        failureCount = 0; // any success resets the failure count
    }

    // Call after a forwarded request actually fails.
    void recordFailure(long now) {
        if (state == State.HALF_OPEN) {
            state = State.OPEN; // the trial failed: still broken, reopen for another full cooldown
            openedAt = now;
            return;
        }
        failureCount++;
        if (failureCount >= failureThreshold) {
            state = State.OPEN; // too many consecutive failures: trip the circuit open
            openedAt = now;
        }
    }

    String state() {
        return state.name();
    }
}
```

**python**

```python
class CircuitBreaker:
    # A circuit breaker for one backend service: closed under normal operation,
    # open and failing fast after repeated failures, and half-open to
    # cautiously test recovery after a cooldown period.
    CLOSED = "CLOSED"
    OPEN = "OPEN"
    HALF_OPEN = "HALF_OPEN"

    def __init__(self, failure_threshold, cooldown_millis, half_open_trials_allowed):
        self.state = self.CLOSED
        self.failure_count = 0
        self.opened_at = -1
        self.half_open_trials_used = 0
        self.failure_threshold = failure_threshold
        self.cooldown_millis = cooldown_millis
        self.half_open_trials_allowed = half_open_trials_allowed

    def allow_request(self, now):
        if self.state == self.OPEN:
            if now - self.opened_at >= self.cooldown_millis:
                self.state = self.HALF_OPEN  # cooldown elapsed: cautiously start testing recovery
                self.half_open_trials_used = 0
            else:
                return False  # still cooling down: fail fast, never forwarded

        if self.state == self.HALF_OPEN:
            if self.half_open_trials_used >= self.half_open_trials_allowed:
                return False  # already used up this window's trial allowance
            self.half_open_trials_used += 1
            return True  # this is a trial request

        return True  # CLOSED: forward normally

    def record_success(self):
        if self.state == self.HALF_OPEN:
            self.state = self.CLOSED  # the trial succeeded: genuine recovery confirmed
        self.failure_count = 0  # any success resets the failure count

    def record_failure(self, now):
        if self.state == self.HALF_OPEN:
            self.state = self.OPEN  # the trial failed: still broken, reopen for another full cooldown
            self.opened_at = now
            return
        self.failure_count += 1
        if self.failure_count >= self.failure_threshold:
            self.state = self.OPEN  # too many consecutive failures: trip the circuit open
            self.opened_at = now


def main():
    # Scenario 1: the circuit opens after 3 failures, then recovers via a successful trial.
    breaker1 = CircuitBreaker(3, 5000, 1)
    breaker1.record_failure(0)
    breaker1.record_failure(100)
    breaker1.record_failure(200)  # 3rd consecutive failure: circuit should trip open here
    print("Breaker1 state after 3 failures:", breaker1.state)

    print("Breaker1 allowRequest(300) while open, cooldown not yet elapsed:", breaker1.allow_request(300))

    trial_allowed = breaker1.allow_request(5300)  # cooldown (5000ms) has now elapsed since it opened at 200
    print("Breaker1 allowRequest(5300) after cooldown elapses (a trial):", trial_allowed)
    print("Breaker1 state during the trial:", breaker1.state)

    breaker1.record_success()  # the trial request succeeds
    print("Breaker1 state after a successful trial:", breaker1.state)
    print("Breaker1 allowRequest(5400) now that it is closed again:", breaker1.allow_request(5400))

    # Scenario 2: the circuit opens the same way, but its half-open trial fails, reopening it.
    breaker2 = CircuitBreaker(3, 5000, 1)
    breaker2.record_failure(0)
    breaker2.record_failure(100)
    breaker2.record_failure(200)
    print("Breaker2 state after 3 failures:", breaker2.state)

    trial_allowed_2 = breaker2.allow_request(5300)
    print("Breaker2 allowRequest(5300), a trial:", trial_allowed_2)
    breaker2.record_failure(5300)  # the trial request fails
    print("Breaker2 state after a failed trial:", breaker2.state)
    print("Breaker2 allowRequest(5400) immediately after reopening:", breaker2.allow_request(5400))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// A circuit breaker for one backend service: closed under normal operation,
// open and failing fast after repeated failures, and half-open to cautiously
// test recovery after a cooldown period.
class CircuitBreaker {
public:
    enum State { CLOSED, OPEN, HALF_OPEN };

    CircuitBreaker(int failureThreshold, long cooldownMillis, int halfOpenTrialsAllowed)
        : state(CLOSED), failureCount(0), openedAt(-1), halfOpenTrialsUsed(0),
          failureThreshold(failureThreshold), cooldownMillis(cooldownMillis),
          halfOpenTrialsAllowed(halfOpenTrialsAllowed) {}

    bool allowRequest(long now) {
        if (state == OPEN) {
            if (now - openedAt >= cooldownMillis) {
                state = HALF_OPEN; // cooldown elapsed: cautiously start testing recovery
                halfOpenTrialsUsed = 0;
            } else {
                return false; // still cooling down: fail fast, never forwarded
            }
        }

        if (state == HALF_OPEN) {
            if (halfOpenTrialsUsed >= halfOpenTrialsAllowed) {
                return false; // already used up this window's trial allowance
            }
            halfOpenTrialsUsed++;
            return true; // this is a trial request
        }

        return true; // CLOSED: forward normally
    }

    void recordSuccess() {
        if (state == HALF_OPEN) {
            state = CLOSED; // the trial succeeded: genuine recovery confirmed
        }
        failureCount = 0; // any success resets the failure count
    }

    void recordFailure(long now) {
        if (state == HALF_OPEN) {
            state = OPEN; // the trial failed: still broken, reopen for another full cooldown
            openedAt = now;
            return;
        }
        failureCount++;
        if (failureCount >= failureThreshold) {
            state = OPEN; // too many consecutive failures: trip the circuit open
            openedAt = now;
        }
    }

    string stateName() {
        if (state == CLOSED) return "CLOSED";
        if (state == OPEN) return "OPEN";
        return "HALF_OPEN";
    }

private:
    State state;
    int failureCount;
    long openedAt;
    int halfOpenTrialsUsed;
    int failureThreshold;
    long cooldownMillis;
    int halfOpenTrialsAllowed;
};

int main() {
    // Scenario 1: the circuit opens after 3 failures, then recovers via a successful trial.
    CircuitBreaker breaker1(3, 5000, 1);
    breaker1.recordFailure(0);
    breaker1.recordFailure(100);
    breaker1.recordFailure(200); // 3rd consecutive failure: circuit should trip open here
    cout << "Breaker1 state after 3 failures: " << breaker1.stateName() << endl;

    cout << "Breaker1 allowRequest(300) while open, cooldown not yet elapsed: " << (breaker1.allowRequest(300) ? "true" : "false") << endl;

    bool trialAllowed = breaker1.allowRequest(5300); // cooldown (5000ms) has now elapsed since it opened at 200
    cout << "Breaker1 allowRequest(5300) after cooldown elapses (a trial): " << (trialAllowed ? "true" : "false") << endl;
    cout << "Breaker1 state during the trial: " << breaker1.stateName() << endl;

    breaker1.recordSuccess(); // the trial request succeeds
    cout << "Breaker1 state after a successful trial: " << breaker1.stateName() << endl;
    cout << "Breaker1 allowRequest(5400) now that it is closed again: " << (breaker1.allowRequest(5400) ? "true" : "false") << endl;

    // Scenario 2: the circuit opens the same way, but its half-open trial fails, reopening it.
    CircuitBreaker breaker2(3, 5000, 1);
    breaker2.recordFailure(0);
    breaker2.recordFailure(100);
    breaker2.recordFailure(200);
    cout << "Breaker2 state after 3 failures: " << breaker2.stateName() << endl;

    bool trialAllowed2 = breaker2.allowRequest(5300);
    cout << "Breaker2 allowRequest(5300), a trial: " << (trialAllowed2 ? "true" : "false") << endl;
    breaker2.recordFailure(5300); // the trial request fails
    cout << "Breaker2 state after a failed trial: " << breaker2.stateName() << endl;
    cout << "Breaker2 allowRequest(5400) immediately after reopening: " << (breaker2.allowRequest(5400) ? "true" : "false") << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a centralized gateway handling authentication, rate limiting (reused), routing, and a per-backend circuit breaker protecting each service independently.
- Capacity: hundreds of thousands of requests per second across potentially hundreds of backend services, with minimal added gateway latency.
- The core technique: the circuit breaker state machine, closed, open, and half-open, worked through with a real, verified implementation in Java, Python, and C++.
- Database: a small, widely-replicated route table alongside lightweight, per-gateway-instance circuit state.
- End-to-end workflows: a normal request flow and a circuit-open-then-recovery flow, both traced as sequence diagrams.
- Consistency: strongly enforced authentication paired with per-instance, quickly-converging circuit state.
- Trade-offs: circuit breaking with half-open trials versus no circuit breaking at all versus a fixed, unconditional backoff, compared directly on backend protection and recovery speed.
