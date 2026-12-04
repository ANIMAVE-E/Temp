# Resilience4j

*Spring Boot & Microservices › Spring Cloud Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-25-spring-cloud-fundamentals/spring-boot-microservices-a-to-z-resilience4j

*This topic surveys Resilience4j as a whole modular toolkit beyond the individual pieces failure handling and retry handling already used since five independent modules can be used alone or stacked together.*

![Failure handling and retry handling used resilience4j pieces with this topic surveying resilience4j as a whole modular toolkit since five independent modules can be used alone or stacked together](../images/spring-boot-microservices-a-to-z-resilience4j/1788178816773-433789313.png)

---

## 1. What is Resilience4j as a Toolkit?

Circuit breaker and retry handle failing or slow downstream calls.

Rate limiter and bulkhead protect a service from being overwhelmed.

Time limiter bounds how long an asynchronous call can run.

> 💡 **Definition**
> 
> Resilience4j is a modular resilience toolkit offering five independent modules circuit breaker retry rate limiter bulkhead and time limiter that can be used alone or composed together.

---

## 2. Why Understanding The Whole Toolkit Matters

Earlier topics used individual pieces of Resilience4j without surveying the full toolkit available.

Understanding every module lets a team choose the exact right combination rather than only reaching for the one module they already know.

### What This Survey Provides

- A complete map of every available resilience module
- Clarity about which module addresses which specific risk
- The ability to compose modules deliberately rather than by habit
- A foundation for choosing precise protection per dependency

---

## 3. Analogy: A Safety Equipment Belt

Picture a safety equipment belt with several independent pouches where a worker clips on only the pouches their task needs and every pouch works independently or combined with any other.

> 💡 **Analogy**
> 
> A safety equipment belt with several independent pouches lets a worker clip on only the pouches their task needs. Every pouch works independently or combined with any other depending on the job. Resilience4j's modules work that exact same modular way.

![A safety equipment belt with several independent pouches with a worker clipping on only the pouches their task needs and every pouch working independently or combined with any other](../images/spring-boot-microservices-a-to-z-resilience4j/1788178817384-722046396.png)

---

## 4. Core Concepts

A few core ideas define exactly how Resilience4j's modules divide responsibility.

### 4.1 Circuit Breaker And Retry

Circuit breaker and retry handle failing or slow downstream calls.

### 4.2 Rate Limiter And Bulkhead

Rate limiter and bulkhead protect a service from being overwhelmed.

### 4.3 Time Limiter

Time limiter bounds how long an asynchronous call can run.

![Core resilience4j module ideas including circuit breaker and retry handle failing or slow downstream calls rate limiter and bulkhead protect a service from being overwhelmed and time limiter bounds how long an asynchronous call can run](../images/spring-boot-microservices-a-to-z-resilience4j/1788178817966-671744524.png)

---

## 5. How It Works

A team stacks only the modules addressing a given call's genuine risk.

1. A team identifies exactly which risk a given call faces
2. They stack only the modules that address that specific risk
3. Annotations or decorators wire each module into the call site
4. The call now runs protected by exactly the right combination

![Team identifying exactly which risk a given call faces with they stacking only the modules that address that specific risk annotations or decorators wiring each module into the call site and the call now running protected by exactly the right combination](../images/spring-boot-microservices-a-to-z-resilience4j/1788178818562-187027721.png)

---

## 6. Architecture & Components

Resilience4j's five modules can be adopted independently based on genuine need.

- CircuitBreaker module as used in failure handling
- Retry module as used in retry handling
- RateLimiter module for bounding call frequency
- Bulkhead module for isolating concurrent call capacity per dependency

| Module Adoption Strategy | Tradeoff |
|---|---|
| Stacking every module on every call | Adds unnecessary overhead since most calls only face one or two real risks |
| Composing only the modules a given call needs instead | Keeps protection precise without wasted complexity |

---

## 7. Setup & Configuration

Each module is configured independently under its own dedicated properties namespace.

**yaml**

```yaml
resilience4j: ratelimiter: instances: inventoryService: limit-for-period: 50 limit-refresh-period: 1s bulkhead: instances: paymentService: max-concurrent-calls: 10
```

This exact configuration adds a rate limiter for inventory calls and a bulkhead for payment calls independently.

---

## 8. Basic Implementation

Multiple annotations can be stacked on the exact same method to compose several modules together.

**java**

```java
@RateLimiter(name = "inventoryService")
@CircuitBreaker(name = "inventoryService", fallbackMethod = "fallback")
public boolean checkStock(String productId) { return inventoryClient.checkAvailability(productId).isAvailable();
}
```

This exact method composes rate limiting and circuit breaking together protecting this single call from two distinct risks.

---

## 9. Advanced Concepts

Choosing to stack every module versus composing only what is needed dramatically affects a service's added complexity.

### 9.1 Stacking Every Module

Stacking every module on every call adds unnecessary overhead since most calls only face one or two real risks.

### 9.2 Composing Only What Is Needed

Composing only the modules a given call needs instead keeps protection precise without wasted complexity.

![Stacking every module on every call adding unnecessary overhead since most calls only face one or two real risks compared to composing only the modules a given call needs instead keeping protection precise without wasted complexity](../images/spring-boot-microservices-a-to-z-resilience4j/1788178819165-647995130.png)

---

## 10. Practical / Real-World Usage

Payment service stacking circuit breaker retry and bulkhead shows exactly how precise composition plays out.

- Payment service stacks circuit breaker retry and bulkhead
- Inventory calls use only a simple retry instead
- Each dependency gets exactly the protection its risk profile needs
- No dependency carries protection it does not need

![Payment service stacking circuit breaker retry and bulkhead with inventory calls using only a simple retry instead so each dependency gets exactly the protection its risk profile needs](../images/spring-boot-microservices-a-to-z-resilience4j/1788178819762-689211753.png)

---

## 11. Error Handling & Troubleshooting

Most Resilience4j toolkit related issues trace back to applying the wrong module for a given risk.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service gets overwhelmed by traffic spikes | No rate limiter or bulkhead was applied to bound incoming load | Add a rate limiter or bulkhead matching the actual traffic risk |
| An async call hangs indefinitely | No time limiter was applied to bound its execution | Add a time limiter wrapping the asynchronous call |
| A service's dependency footprint feels over engineered | Every module was stacked on every call regardless of genuine need | Remove modules that do not address a genuine risk for that call |
| Modules interact unexpectedly when stacked together | No clear understanding of module ordering and interaction existed | Review Resilience4j's documented composition order before stacking modules |

> **Note**
> 
> Each Resilience4j module addresses a distinct risk choosing the wrong module leaves the actual risk completely unaddressed.

---

## 12. Testing Performance & Security

### Testing

Verify each composed module activates under its intended failure or load condition.

### Performance

Composing only needed modules keeps per call overhead minimal while still delivering meaningful protection.

### Security

Rate limiter and bulkhead modules also help protect against certain denial of service scenarios.

---

## 13. Best Practices

- Identify the actual risk a call faces before choosing a module
- Compose only the modules needed per dependency
- Understand module ordering and interaction before stacking several together
- Configure each module's thresholds based on observed actual behavior
- Document which modules protect which dependency and why

### Key Takeaway

1. Resilience4j is a modular toolkit of five independent resilience modules
2. Circuit breaker retry rate limiter bulkhead and time limiter each address a distinct risk
3. Modules can be composed together for precise per dependency protection
4. Deliberate composition beats blanket stacking of every module

