# Circuit Breaker States

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-circuit-breaker-states

*Circuit Breaker States describe the three modes the breaker moves through and each state handles calls completely differently from the others depending on how a dependency is currently behaving.*

![Circuit breaker covered why it stops calling a failing dependency while circuit breaker states describe the three modes the breaker moves through since each state handles calls completely differently from the others](../images/spring-boot-microservices-a-to-z-circuit-breaker-states/1788249998481-261381992.png)

---

## 1. What are Circuit Breaker States?

Closed is the normal state where calls flow through freely.

Open is the protective state where calls are rejected immediately.

Half Open is the testing state that decides where to go next.

> 💡 **Definition**
> 
> Circuit breaker states are the three modes closed open and half open that a breaker cycles through handling calls differently in each one based on the recent success or failure of the protected dependency.

---

## 2. Why Circuit Breaker States Matter

Jumping straight from open back to closed without testing risks flooding a still struggling dependency with full traffic again.

Passing through half open with limited test calls instead confirms recovery before committing to full traffic once more.

### What Three Distinct States Provide

- A cautious recovery path instead of an abrupt full traffic resumption
- Clear separation between normal protective and testing behavior
- A predictable state machine that is easy to reason about and monitor
- Protection against re-flooding a dependency that has not truly recovered

---

## 3. Analogy: A Traffic Light

Picture a traffic light cycling through green red and a yellow test phase where each color means something different for drivers approaching and the light moves between colors based on conditions at the intersection.

> 💡 **Analogy**
> 
> A traffic light cycling through green red and a yellow test phase has each color mean something different for drivers approaching. The light moves between colors based on conditions at the intersection rather than staying fixed. Circuit breaker states move between modes that same responsive way.

![A traffic light cycling through green red and a yellow test phase where each color means something different for drivers approaching and the light moves between colors based on conditions at the intersection](../images/spring-boot-microservices-a-to-z-circuit-breaker-states/1788249999112-218514799.png)

---

## 4. Core Concepts

A few core ideas define exactly what each circuit breaker state means.

### 4.1 Closed

Closed is the normal state where calls flow through freely.

### 4.2 Open

Open is the protective state where calls are rejected immediately.

### 4.3 Half Open

Half Open is the testing state that decides where to go next.

![Core circuit breaker state ideas including closed is the normal state where calls flow through freely open is the protective state where calls are rejected immediately and half open is the testing state that decides where to go next](../images/spring-boot-microservices-a-to-z-circuit-breaker-states/1788249999713-881135414.png)

---

## 5. How It Works

The breaker transitions between its three states based on observed call outcomes.

1. The breaker starts closed and allows every call through
2. Too many failures push it into the open state where calls are blocked
3. After a wait period it moves to half open and allows limited test calls
4. Those test results send it back to closed or back to open accordingly

![Breaker starting closed and allowing every call through too many failures pushing it into the open state where calls are blocked after a wait period it moving to half open and allowing limited test calls and those test results sending it back to closed or back to open accordingly](../images/spring-boot-microservices-a-to-z-circuit-breaker-states/1788250000310-57230454.png)

---

## 6. Architecture & Components

Each state has its own distinct call handling behavior implemented as part of the breaker's state machine.

- A closed state tracking failure rate while allowing calls through
- An open state rejecting calls immediately without attempting them
- A half open state allowing a limited number of test calls
- State transition rules based on thresholds and wait durations

| Recovery Approach | Tradeoff |
|---|---|
| Jumping straight from open back to closed without testing | Risks flooding a still struggling dependency with full traffic again |
| Passing through half open with limited test calls instead | Confirms recovery before committing to full traffic once more |

---

## 7. Setup & Configuration

State transition behavior is controlled through the same circuit breaker configuration covered earlier in this module.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      inventoryDatabase:
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
        permitted-number-of-calls-in-half-open-state: 5
```

This exact configuration opens the breaker at fifty percent failures waits ten seconds then allows five test calls in half open before deciding the next state.

---

## 8. Basic Implementation

Reading the breaker's current state directly is useful for logging or health checks.

**java**

```java
CircuitBreaker breaker = circuitBreakerRegistry.circuitBreaker("inventoryDatabase");
CircuitBreaker.State state = breaker.getState();
System.out.println("Current circuit breaker state: " + state);
```

This exact code reads the live state directly from the registry which reports CLOSED OPEN or HALF_OPEN at any given moment.

---

## 9. Advanced Concepts

Choosing a direct open to closed jump versus a half open test phase dramatically affects recovery safety.

### 9.1 A Direct Jump

Jumping straight from open back to closed without testing risks flooding a still struggling dependency with full traffic again.

### 9.2 A Half Open Test Phase

Passing through half open with limited test calls instead confirms recovery before committing to full traffic once more.

![Jumping straight from open back to closed without testing risking flooding a still struggling dependency with full traffic again compared to passing through half open with limited test calls instead confirming recovery before committing to full traffic once more](../images/spring-boot-microservices-a-to-z-circuit-breaker-states/1788250000893-190407499.png)

---

## 10. Practical / Real-World Usage

A database outage recovering shows exactly how the three states work together safely.

- A database outage opens the circuit breaker for ten minutes
- It moves to half open and sends five cautious test calls through
- All five pass and the breaker closes resuming normal traffic safely
- No sudden flood of traffic ever hit the recovering database

![Database outage opening the circuit breaker for ten minutes with it moving to half open and sending five cautious test calls through so all five pass and the breaker closes resuming normal traffic safely](../images/spring-boot-microservices-a-to-z-circuit-breaker-states/1788250001445-744131267.png)

---

## 11. Error Handling & Troubleshooting

Most circuit breaker state issues trace back to misunderstanding what each state permits.

| Problem | Likely Cause | Fix |
|---|---|---|
| Calls are rejected even though the dependency looks healthy | The breaker is still in the open state waiting for its timer | Wait for the configured open state duration to elapse |
| The breaker flaps between half open and open repeatedly | Test calls in half open keep failing due to a still unstable dependency | Increase the wait duration or investigate the dependency's real health |
| The breaker never seems to close again after opening | Failures during the half open test phase keep resetting it to open | Confirm the dependency has fully recovered before expecting closure |
| Monitoring shows unexpected state transitions | Thresholds were misconfigured relative to real traffic patterns | Review and tune thresholds against observed call outcomes |

> **Note**
> 
> Circuit breaker states only protect a platform correctly when each state's behavior is understood clearly rather than assumed to work like a simple on and off switch.

---

## 12. Testing Performance & Security

### Testing

Verify each state transition happens correctly under simulated failure and recovery scenarios.

### Performance

Rejecting calls immediately in the open state is far cheaper than letting them time out repeatedly against a failing dependency.

### Security

State transitions should be logged and monitored since they reveal important operational signals about dependency health.

---

## 13. Best Practices

- Monitor circuit breaker state transitions as an operational signal
- Tune half open test call counts to balance caution against recovery speed
- Understand exactly what each state permits before debugging behavior
- Test all three states deliberately rather than only the closed happy path
- Log state transitions for later incident review

### Key Takeaway

1. Circuit breaker states are closed open and half open
2. Each state handles calls in a completely distinct way
3. Half open provides a cautious test phase before fully resuming traffic
4. The next three topics explore each individual state in more depth

