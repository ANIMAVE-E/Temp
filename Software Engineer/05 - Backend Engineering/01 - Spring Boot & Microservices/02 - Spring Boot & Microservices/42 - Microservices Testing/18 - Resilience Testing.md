# Resilience Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-resilience-testing

*Resilience testing verifies that patterns like circuit breakers retries and timeouts actually protect a system the way they were designed to.*

![Repeated failures reaching a circuit breaker leading to the circuit opening and a fallback being returned](../images/spring-boot-microservices-a-to-z-resilience-testing/1788695325956-478225219.png)

---

## 1. What is Resilience Testing?

It builds directly on the failure testing covered in the previous topic by focusing specifically on the protective patterns rather than the failure itself.

A circuit breaker or a retry policy is only actually useful if it behaves correctly under the exact conditions it was originally designed to handle.

Resilience testing exercises those exact conditions deliberately rather than trusting the configuration alone.

Resilience4j is the most common library used for these patterns in a modern Spring Boot application.

> 💡 **Definition**
> 
> Resilience testing verifies that protective patterns such as circuit breakers retries and timeouts actually behave correctly when the conditions they were designed for genuinely occur.

---

## 2. Why Resilience Testing Matters

A misconfigured circuit breaker can either trip far too easily or never trip at all leaving the exact problem it was meant to solve unsolved.

Resilience testing catches these misconfigurations before they surface during a real production incident.

### What Resilience Testing Provides

- Confidence that a circuit breaker actually opens under sustained failure
- Verification that a retry policy behaves correctly including backoff timing
- Assurance that a timeout genuinely prevents a slow dependency from blocking everything else
- Protection against silently broken resilience configuration

---

## 3. Analogy: A Ship's Watertight Compartments

Think of resilience testing like flooding one compartment of a ship on purpose to confirm the watertight doors actually contain the damage.

> 💡 **Analogy**
> 
> A ship is built with separate watertight compartments so damage to one section does not sink the entire vessel. Nobody actually knows those doors work correctly until one compartment is deliberately flooded during a controlled test. If water spreads into the next compartment the design has failed at the one job it was meant to perform. Resilience testing plays that same role for a software system. It deliberately stresses one failing part to confirm the protective boundary around it actually holds.

![A compartment flooded reaching a watertight door leading to the damage being contained and the ship staying afloat](../images/spring-boot-microservices-a-to-z-resilience-testing/1788695326558-470300103.png)

---

## 4. Core Concepts

### 4.1 Circuit Breakers

A circuit breaker stops calling a failing dependency after a threshold of failures is reached and opens temporarily to give that dependency time to recover.

### 4.2 Retries With Backoff

A retry policy attempts a failed call again often with an increasing delay between attempts rather than retrying immediately every time.

### 4.3 Timeouts

A timeout bounds how long a caller waits for a response before giving up rather than waiting indefinitely.

### 4.4 Bulkheads

A bulkhead limits how many concurrent calls can be made to a specific dependency preventing one slow dependency from exhausting every available thread.

---

## 5. How It Works

A resilience test exercises a protective pattern under the exact condition it was designed to handle.

1. A resilience pattern such as a circuit breaker is configured on a specific call
2. A failure or a slow response is deliberately introduced repeatedly
3. The test observes whether the circuit breaker actually opens after the configured threshold
4. Calls made while the circuit is open are confirmed to fail fast instead of waiting
5. The failure is removed and the circuit breaker is confirmed to eventually close again

---

## 6. Architecture & Components

- Resilience4j or a similar library providing the actual protective patterns
- A fault injection mechanism such as WireMock simulating repeated failures
- Metrics or state inspection confirming the circuit breaker's actual state
- The calling component whose behavior under protection is being verified

| Pattern | Purpose | What a Test Confirms |
|---|---|---|
| Circuit Breaker | Stops calling a failing dependency temporarily | It opens after the configured failure threshold |
| Retry | Attempts a failed call again | It retries the correct number of times with correct backoff |
| Timeout | Bounds how long a call waits | A slow dependency does not block indefinitely |

---

## 7. Setup & Configuration

Resilience4j configuration typically lives in application properties alongside the rest of the service configuration.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      inventoryService:
        failure-rate-threshold: 50
        sliding-window-size: 10
        wait-duration-in-open-state: 5s
```

These settings define exactly when the circuit breaker for the inventory service call should open and how long it should stay open before testing recovery.

---

## 8. Basic Implementation

A test repeatedly calls a protected method against a failing dependency until the circuit breaker opens.

**java**

```java
@Test
void circuitBreakerOpensAfterRepeatedFailures() {
    stubFor(get("/inventory/SKU-100").willReturn(serverError()));

    for (int i = 0; i < 10; i++) {
        try {
            inventoryClient.checkStock("SKU-100");
        } catch (Exception ignored) {
        }
    }

    CircuitBreaker.State state = circuitBreakerRegistry
        .circuitBreaker("inventoryService")
        .getState();

    assertEquals(CircuitBreaker.State.OPEN, state);
}
```

The loop of repeated failing calls forces the sliding window threshold to be crossed confirming the circuit breaker genuinely opens as configured.

---

## 9. Advanced Concepts

### 9.1 Testing Fallback Methods

Resilience4j allows a fallback method to run automatically once a circuit breaker opens. A dedicated test confirms that fallback returns a sensible degraded response.

### 9.2 Testing Recovery

A complete resilience test also removes the simulated failure and confirms the circuit breaker eventually transitions back to a closed state and normal calls resume.

---

## 10. Practical / Real-World Usage

A recommendation service team wants confidence their circuit breaker genuinely protects the checkout flow during an outage.

1. The recommendation dependency is stubbed to fail repeatedly during the test
2. The circuit breaker is confirmed to open once the configured threshold is crossed
3. The checkout flow is confirmed to continue completing orders using a fallback response
4. Once the simulated outage ends the circuit breaker is confirmed to close again

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Circuit breaker never opens during a test | The configured failure threshold or window size does not match the test scenario | Align the test scenario with the actual configured threshold |
| Fallback method is never invoked | The fallback method signature does not match what the library expects | Match the fallback method signature exactly to the protected method |
| Circuit breaker stays open longer than expected | The wait duration in the open state is longer than the test accounts for | Wait the full configured duration or use a shorter value in test configuration |

> **Note**
> 
> Always test the exact threshold values configured in production rather than assuming a resilience pattern works correctly from configuration alone.

---

## 12. Testing Performance & Security

### Testing

Test every resilience pattern under the exact failure condition it exists to handle rather than only in theory.

### Performance

Well tuned timeouts and circuit breakers actually improve overall system performance by failing fast instead of piling up blocked calls.

### Security

Confirm a fallback response never leaks internal details about why the primary call actually failed.

---

## 13. Best Practices

- Test circuit breakers under the exact failure pattern they are configured to detect
- Verify fallback methods return a sensible degraded response
- Confirm recovery back to a closed state once the failure ends
- Match test thresholds to the real production configuration
- Pair resilience testing directly with the failure testing covered in the previous topic

### Key Takeaway

1. Resilience testing verifies that protective patterns like circuit breakers and retries actually work
2. Resilience4j provides the most common implementation of these patterns in Spring Boot
3. A test should exercise the exact failure condition threshold and recovery a pattern is configured for
4. The next topics in this module shift toward testing authentication and gateway behavior specifically

