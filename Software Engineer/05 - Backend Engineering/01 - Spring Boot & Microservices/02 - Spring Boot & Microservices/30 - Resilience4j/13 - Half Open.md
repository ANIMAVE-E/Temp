# Half Open

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-half-open

*Half Open is the cautious test phase that follows that wait since a small number of calls get through to check on real current health before the breaker commits to a full reopening.*

![Open covered blocking every call for a fixed wait duration while half open is the cautious test phase that follows that wait since a small number of calls get through to check on real current health](../images/spring-boot-microservices-a-to-z-half-open/1788250343511-243168203.png)

---

## 1. What is the Half Open State?

A permitted number of calls setting bounds how many test calls run.

Those test call outcomes decide whether to close or reopen the breaker.

Calls beyond the permitted count are still rejected during this phase.

> 💡 **Definition**
> 
> Half Open is the cautious circuit breaker state entered after the open wait duration expires where a permitted number of test calls decide whether the breaker closes again or reopens based on their outcomes.

---

## 2. Why the Half Open State Matters

Allowing too many test calls through during half open risks overwhelming a dependency that has only partially recovered.

Permitting only a small carefully bounded number of test calls instead lets the breaker judge recovery without risking a second collapse.

### What Half Open Provides

- A cautious step between full protection and full traffic
- Evidence based recovery decisions instead of a blind guess
- Protection against a second collapse from premature full traffic
- A clean path back to either the closed or open state depending on results

---

## 3. Analogy: A Lifeguard Testing The Water

Picture a lifeguard sending one swimmer back in after a storm where only one carefully watched person tests the water first and the beach only reopens to everyone once that test goes well.

> 💡 **Analogy**
> 
> A lifeguard sending one swimmer back in after a storm has only one carefully watched person test the water first. The beach only reopens to everyone once that test goes well and conditions prove safe. Half open tests a dependency's recovery that same cautious way.

![A lifeguard sending one swimmer back in after a storm where only one carefully watched person tests the water first and the beach only reopens to everyone once that test goes well](../images/spring-boot-microservices-a-to-z-half-open/1788250344127-612018481.png)

---

## 4. Core Concepts

A few core ideas define exactly what the half open state does.

### 4.1 A Permitted Test Call Count

A permitted number of calls setting bounds how many test calls run.

### 4.2 Outcome Based Transition

Those test call outcomes decide whether to close or reopen the breaker.

### 4.3 Excess Calls Still Rejected

Calls beyond the permitted count are still rejected during this phase.

![Core half open ideas including a permitted number of calls setting bounds how many test calls run those test call outcomes decide whether to close or reopen the breaker and calls beyond the permitted count are still rejected during this phase](../images/spring-boot-microservices-a-to-z-half-open/1788250344725-365248680.png)

---

## 5. How It Works

A limited batch of test calls determines whether the breaker returns to normal or reverts to protection.

1. The open state wait timer expires and the breaker enters half open
2. A limited number of calls are allowed through as tests
3. If most test calls succeed the breaker transitions back to closed
4. If test calls keep failing the breaker returns to open instead

![Open state wait timer expiring and the breaker entering half open a limited number of calls being allowed through as tests if most test calls succeed the breaker transitioning back to closed and if test calls keep failing the breaker returning to open instead](../images/spring-boot-microservices-a-to-z-half-open/1788250345325-672081283.png)

---

## 6. Architecture & Components

The half open state adds a controlled test window between full protection and full traffic resumption.

- A permitted number of calls in half open state setting
- A rejection path for any calls beyond that permitted count
- Outcome tracking specific to the half open test batch
- Transition logic sending the breaker back to closed or open

| Test Call Volume | Tradeoff |
|---|---|
| Allowing too many test calls through during half open | Risks overwhelming a dependency that has only partially recovered |
| Permitting only a small carefully bounded number of test calls instead | Lets the breaker judge recovery without risking a second collapse |

---

## 7. Setup & Configuration

The permitted number of calls in half open state setting bounds the size of the test batch.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      inventoryDatabase:
        permitted-number-of-calls-in-half-open-state: 5
        wait-duration-in-open-state: 15s
```

This exact configuration allows exactly five test calls after fifteen seconds of being open before deciding the breaker's next state.

---

## 8. Basic Implementation

Reading the breaker's state directly can help distinguish half open behavior in logs or dashboards.

**java**

```java
CircuitBreaker breaker = circuitBreakerRegistry.circuitBreaker("inventoryDatabase");
if (breaker.getState() == CircuitBreaker.State.HALF_OPEN) {
    log.info("Circuit breaker is testing recovery for inventoryDatabase");
}
```

This exact check surfaces exactly when a breaker is running its cautious test batch rather than operating in either extreme state.

---

## 9. Advanced Concepts

Choosing a large test batch versus a small bounded one dramatically affects how safely recovery gets confirmed.

### 9.1 A Large Test Batch

Allowing too many test calls through during half open risks overwhelming a dependency that has only partially recovered.

### 9.2 A Small Bounded Batch

Permitting only a small carefully bounded number of test calls instead lets the breaker judge recovery without risking a second collapse.

![Allowing too many test calls through during half open risking overwhelming a dependency that has only partially recovered compared to permitting only a small carefully bounded number of test calls instead letting the breaker judge recovery without risking a second collapse](../images/spring-boot-microservices-a-to-z-half-open/1788250345924-270773018.png)

---

## 10. Practical / Real-World Usage

A database finishing a failover shows exactly how half open confirms recovery before resuming full traffic.

- A database finishes a failover and the open wait timer expires
- The breaker moves to half open and sends five careful test queries
- All five succeed and the breaker confidently closes again
- Full traffic resumes only after that evidence based confirmation

![Database finishing a failover and the open wait timer expiring with the breaker moving to half open and sending five careful test queries so all five succeed and the breaker confidently closes again](../images/spring-boot-microservices-a-to-z-half-open/1788250346491-470611163.png)

---

## 11. Error Handling & Troubleshooting

Most half open issues trace back to a test batch size that does not match real recovery confirmation needs.

| Problem | Likely Cause | Fix |
|---|---|---|
| The breaker reopens even though the dependency recovered | Too few test calls were permitted to confirm real recovery | Increase the permitted number of calls in half open state |
| A partially recovered dependency collapses again | Too many test calls were permitted during half open | Reduce the permitted call count to test more cautiously |
| The breaker seems stuck cycling between open and half open | The dependency has not stabilized between attempts | Investigate the underlying dependency rather than tuning the breaker further |
| Half open transitions are hard to observe | No logging or metrics track state transitions | Add explicit logging or metrics around circuit breaker state changes |

> **Note**
> 
> Half open only judges recovery reliably when its test batch size is tuned to give a meaningful signal without risking a fresh overload.

---

## 12. Testing Performance & Security

### Testing

Simulate both a fully recovered and a still struggling dependency and verify half open transitions correctly in each case.

### Performance

A small bounded test batch keeps half open's impact on a recovering dependency minimal compared to a full traffic resumption.

### Security

Half open testing should not be exploitable by an attacker deliberately timing failures to keep a breaker permanently open.

---

## 13. Best Practices

- Size the test batch large enough to give a meaningful recovery signal
- Keep the test batch small enough to avoid risking a second collapse
- Log and monitor half open transitions for operational visibility
- Investigate the underlying dependency if cycling persists
- Test both recovery and continued failure scenarios deliberately

### Key Takeaway

1. Half open runs a small bounded batch of test calls after the open wait expires
2. Test outcomes decide whether the breaker closes or reopens
3. It balances caution against the need to confirm real recovery
4. This completes the three state cycle every circuit breaker moves through

