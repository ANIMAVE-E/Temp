# Closed

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-closed

*Closed is where every breaker starts and spends most of its time so calls pass through normally while the breaker quietly watches every outcome in the background.*

![Circuit breaker states covered all three modes at a high level while closed is where every breaker starts and spends most of its time since calls pass through normally while the breaker quietly watches](../images/spring-boot-microservices-a-to-z-closed/1788250090709-213713625.png)

---

## 1. What is the Closed State?

Every call is allowed through without any rejection.

The breaker records each outcome into its sliding window.

The failure rate within that window decides whether to stay closed.

> 💡 **Definition**
> 
> Closed is the normal circuit breaker state where every call is allowed through while the breaker records each outcome into a sliding window and continuously evaluates the failure rate to decide whether it should stay closed.

---

## 2. Why the Closed State Matters

Treating the closed state as if no monitoring is happening at all misses that every call outcome is still being tracked continuously.

Understanding closed as active observation instead explains why the breaker can react quickly once problems begin.

### What The Closed State Provides

- Unrestricted normal traffic flow during healthy operation
- Continuous background monitoring without any added latency
- A foundation for fast reaction once failure conditions emerge
- The default state a breaker returns to once recovery is confirmed

---

## 3. Analogy: An Open Store

Picture an open store with its front door unlocked for business where customers walk in freely without any restriction at the entrance and staff quietly keep an eye out for any developing problem.

> 💡 **Analogy**
> 
> An open store with its front door unlocked for business has customers walk in freely without any restriction at the entrance. Staff quietly keep an eye out for any developing problem while business continues normally. The closed state runs a service that same open and watchful way.

![An open store with its front door unlocked for business where customers walk in freely without any restriction at the entrance and staff quietly keep an eye out for any developing problem](../images/spring-boot-microservices-a-to-z-closed/1788250091276-335798885.png)

---

## 4. Core Concepts

A few core ideas define exactly what the closed state does.

### 4.1 Unrestricted Calls

Every call is allowed through without any rejection.

### 4.2 Sliding Window Recording

The breaker records each outcome into its sliding window.

### 4.3 Continuous Evaluation

The failure rate within that window decides whether to stay closed.

![Core closed state ideas including every call is allowed through without any rejection the breaker records each outcome into its sliding window and the failure rate within that window decides whether to stay closed](../images/spring-boot-microservices-a-to-z-closed/1788250091846-541657914.png)

---

## 5. How It Works

Every call recalculates the current failure rate as it passes through unrestricted.

1. A call reaches a method protected by a breaker in the closed state
2. The breaker lets the call through without any interference
3. The outcome success or failure is recorded into the sliding window
4. The breaker recalculates the failure rate after every recorded call

![Call reaching a method protected by a breaker in the closed state the breaker letting the call through without any interference the outcome success or failure being recorded into the sliding window and the breaker recalculating the failure rate after every recorded call](../images/spring-boot-microservices-a-to-z-closed/1788250092445-18529875.png)

---

## 6. Architecture & Components

The closed state relies on the same sliding window and threshold configuration covered for circuit breakers generally.

- An unrestricted call pass through path
- A sliding window buffer recording recent outcomes
- A configured failure rate threshold triggering transition to open
- No added latency imposed on calls while closed

| Mental Model | Tradeoff |
|---|---|
| Treating the closed state as if no monitoring is happening at all | Misses that every call outcome is still being tracked continuously |
| Understanding closed as active observation instead | Explains why the breaker can react quickly once problems begin |

---

## 7. Setup & Configuration

The sliding window size determines how many recent calls the closed state evaluates at once.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      paymentService:
        sliding-window-type: COUNT_BASED
        sliding-window-size: 50
        minimum-number-of-calls: 20
```

This exact configuration evaluates the last fifty calls but waits for at least twenty before calculating a meaningful failure rate.

---

## 8. Basic Implementation

Checking whether the breaker is currently closed is useful for conditional logic or dashboards.

**java**

```java
CircuitBreaker breaker = circuitBreakerRegistry.circuitBreaker("paymentService");
boolean isHealthy = breaker.getState() == CircuitBreaker.State.CLOSED;
```

This exact check reports whether the payment service breaker is currently in its normal healthy closed state.

---

## 9. Advanced Concepts

Choosing to view closed as inactive versus actively observing dramatically affects how well the state machine's behavior is understood.

### 9.1 Viewing Closed As Inactive

Treating the closed state as if no monitoring is happening at all misses that every call outcome is still being tracked continuously.

### 9.2 Viewing Closed As Active Observation

Understanding closed as active observation instead explains why the breaker can react quickly once problems begin.

![Treating the closed state as if no monitoring is happening at all missing that every call outcome is still being tracked continuously compared to understanding closed as active observation instead explaining why the breaker can react quickly once problems begin](../images/spring-boot-microservices-a-to-z-closed/1788250093045-193022817.png)

---

## 10. Practical / Real-World Usage

A payment service running healthy for weeks shows exactly how quiet and unobtrusive the closed state stays.

- A payment service runs healthy for weeks with its breaker staying closed
- Thousands of calls pass through with no visible intervention at all
- The breaker is silently ready to act the moment failures rise
- No engineer had to think about the breaker during that healthy period

![Payment service running healthy for weeks with its breaker staying closed with thousands of calls passing through with no visible intervention at all so the breaker is silently ready to act the moment failures rise](../images/spring-boot-microservices-a-to-z-closed/1788250093611-159041538.png)

---

## 11. Error Handling & Troubleshooting

Most closed state issues trace back to a sliding window configuration that reacts too slowly or too aggressively.

| Problem | Likely Cause | Fix |
|---|---|---|
| The breaker takes too long to detect a real outage | The sliding window size is too large for fast detection | Reduce the window size or minimum call count for quicker reaction |
| The breaker opens on normal traffic noise | The window is too small and reacts to brief statistical blips | Increase the window size to smooth out normal variance |
| Failure rate calculations seem inaccurate | The minimum number of calls threshold has not been met yet | Understand that the breaker waits for enough calls before acting |
| The closed state never seems to transition at all | The failure rate threshold is set unrealistically high | Lower the threshold to match genuine failure conditions |

> **Note**
> 
> The closed state only detects real problems quickly when its sliding window and threshold are tuned to match the target dependency's real traffic volume.

---

## 12. Testing Performance & Security

### Testing

Verify the breaker correctly stays closed under normal traffic and correctly transitions once a real failure pattern emerges.

### Performance

The closed state adds negligible overhead since it only records outcomes without altering the call path itself.

### Security

Closed state monitoring data can help detect unusual failure patterns that might indicate a targeted attack on a dependency.

---

## 13. Best Practices

- Size the sliding window to match real traffic volume for that dependency
- Set a minimum call count that avoids reacting to too little data
- Monitor closed state failure rate trends even before a transition occurs
- Test both stable and degrading traffic patterns against the closed state
- Treat closed as active monitoring not simply an inactive default

### Key Takeaway

1. Closed is the normal state where calls flow through while being tracked
2. Every outcome feeds into the sliding window used to calculate failure rate
3. It is where a healthy breaker spends the overwhelming majority of its time
4. The next two topics cover what happens once that failure rate crosses a threshold

