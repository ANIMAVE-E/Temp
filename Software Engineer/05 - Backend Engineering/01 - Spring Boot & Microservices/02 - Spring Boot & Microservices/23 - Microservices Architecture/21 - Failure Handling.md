# Failure Handling

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-failure-handling

*Failure handling addresses what happens when the call fails beyond what service-to-service authentication secured since distributed systems fail in ways a single process never does.*

![Service to service authentication secured the call with failure handling addressing what happens when the call fails since distributed systems fail in ways a single process never does](../images/spring-boot-microservices-a-to-z-failure-handling/1788163865991-305160773.png)

---

## 1. What is Failure Handling in Microservices?

Timeouts bound how long a caller waits before giving up.

Circuit breakers stop calling a service that keeps failing repeatedly.

Fallbacks provide a degraded but usable response instead of an outright error.

> 💡 **Definition**
> 
> Failure handling in microservices is the discipline of using timeouts circuit breakers and fallbacks together to prevent one failing service from cascading into a broader outage.

---

## 2. Why Failure Handling Matters

In a distributed system any given service can fail slow down or become unreachable at any moment.

Without deliberate failure handling one struggling service can cascade into a system wide outage.

### What Failure Handling Provides

- Bounded wait times through explicit timeouts
- Protection against cascading failures through circuit breakers
- Graceful degradation through fallback responses
- A resilient system that survives partial outages

---

## 3. Analogy: A Bridge With A Backup Route

Picture a bridge that has a backup route when it closes where drivers follow signs to a detour instead of stopping cold and traffic keeps moving even while the main bridge is down.

> 💡 **Analogy**
> 
> A bridge that has a backup route when it closes lets drivers follow signs to a detour instead of stopping cold. Traffic keeps moving even while the main bridge is down thanks to that backup route. Failure handling keeps a system moving the exact same resilient way.

![A bridge that has a backup route when it closes with drivers following signs to a detour instead of stopping cold and traffic keeping moving even while the main bridge is down](../images/spring-boot-microservices-a-to-z-failure-handling/1788163866571-429038379.png)

---

## 4. Core Concepts

A few core ideas define exactly how failure handling protects a system.

### 4.1 Timeouts

Timeouts bound how long a caller waits before giving up on a slow response.

### 4.2 Circuit Breakers

Circuit breakers stop calling a service that keeps failing repeatedly.

### 4.3 Fallbacks

Fallbacks provide a degraded but usable response instead of an outright error.

![Core failure handling ideas including timeouts bound how long a caller waits circuit breakers stop calling a service that keeps failing and fallbacks provide a degraded but usable response instead](../images/spring-boot-microservices-a-to-z-failure-handling/1788163867315-207138549.png)

---

## 5. How It Works

A circuit breaker actively monitors failure rate and reacts automatically once a threshold is crossed.

1. A downstream service starts failing repeatedly
2. A circuit breaker detects the failure rate crossing a threshold
3. The circuit opens and stops sending further requests there
4. The caller receives a fallback response instead of waiting forever

![Downstream service starting to fail repeatedly with circuit breaker detecting the failure rate crossing a threshold circuit opening and stopping sending further requests there and caller receiving a fallback response instead of waiting forever](../images/spring-boot-microservices-a-to-z-failure-handling/1788163867990-184415396.png)

---

## 6. Architecture & Components

Failure handling layers several concrete resilience patterns on top of every synchronous call.

- Resilience4j as the standard Spring Boot resilience library
- Circuit breaker as the failure containment mechanism
- Fallback method as the degraded response path
- Bulkhead as an isolation mechanism limiting concurrent calls per dependency

| Failure Handling Approach | Tradeoff |
|---|---|
| No resilience patterns | Means every failure propagates unchecked so one slow service can cascade into a system wide outage |
| Layered resilience patterns instead | Failures are contained to just the affected interaction |

---

## 7. Setup & Configuration

A circuit breaker is configured with an explicit failure rate threshold and wait duration.

**yaml**

```yaml
resilience4j: circuitbreaker: instances: inventoryService: failure-rate-threshold: 50 wait-duration-in-open-state: 10s sliding-window-size: 10
```

This exact configuration opens the circuit once fifty percent of the last ten calls have failed.

---

## 8. Basic Implementation

A circuit breaker annotation wraps a client call with an explicit fallback method.

**java**

```java
@CircuitBreaker(name = "inventoryService", fallbackMethod = "assumeStockAvailable")
public boolean checkStock(String productId) { return inventoryClient.get().uri("/inventory/{id}", productId).retrieve().body(InventoryResponse.class).isAvailable();
} public boolean assumeStockAvailable(String productId, Throwable throwable) { return true;
}
```

This exact method falls back to a conservative assumption whenever inventory-service is unreachable.

---

## 9. Advanced Concepts

Choosing no resilience patterns versus layered resilience patterns dramatically affects how a system behaves under partial failure.

### 9.1 No Resilience Patterns

No resilience patterns means every failure propagates unchecked so one slow service can cascade into a system wide outage.

### 9.2 Layered Resilience Patterns

Layered resilience patterns instead have failures contained to just the affected interaction.

![No resilience patterns meaning every failure propagates unchecked so one slow service can cascade into a system wide outage compared to layered resilience patterns instead containing failures to just the affected interaction](../images/spring-boot-microservices-a-to-z-failure-handling/1788163868604-759585600.png)

---

## 10. Practical / Real-World Usage

Order service wrapping inventory calls with a circuit breaker shows exactly how graceful degradation plays out.

- Order service wraps inventory calls with a circuit breaker
- During an inventory outage orders fall back to a default assumption
- Customers still complete checkout instead of seeing an error
- The rest of the system stays unaffected by the inventory outage

![Order service wrapping inventory calls with a circuit breaker with during an inventory outage orders falling back to a default assumption so customers still complete checkout instead of seeing an error](../images/spring-boot-microservices-a-to-z-failure-handling/1788163869171-471905659.png)

---

## 11. Error Handling & Troubleshooting

Most failure handling related issues trace back to missing or misconfigured resilience patterns.

| Problem | Likely Cause | Fix |
|---|---|---|
| A slow downstream service causes a full system outage | No circuit breaker or timeout configured on the call | Add explicit timeouts and circuit breakers around every synchronous call |
| A circuit breaker never opens | Threshold configured too high relative to actual failure rates | Tune the failure rate threshold to realistic values |
| A fallback response gives incorrect business behavior | The fallback logic was designed carelessly without domain review | Review fallback behavior carefully against actual business requirements |
| Resilience patterns slow down the happy path unnecessarily | Overly conservative timeout or threshold settings | Tune settings to balance responsiveness and protection |

> **Note**
> 
> A fallback response must be reviewed carefully since a poorly designed fallback can silently corrupt business behavior.

---

## 12. Testing Performance & Security

### Testing

Verify a circuit breaker opens and triggers its fallback under a simulated downstream outage.

### Performance

Resilience patterns add negligible overhead on the happy path while preventing far costlier cascading failures.

### Security

Fallback logic must never bypass authorization checks in the name of graceful degradation.

---

## 13. Best Practices

- Always configure explicit timeouts on every synchronous call
- Layer circuit breakers around every meaningful downstream dependency
- Design fallback behavior carefully against actual business requirements
- Monitor circuit breaker state as a signal of downstream health
- Test resilience patterns explicitly under simulated failure conditions

### Key Takeaway

1. Failure handling prevents one failing service from cascading into a broader outage
2. Timeouts circuit breakers and fallbacks work together as layered protection
3. Distributed systems fail in ways a single process never does
4. Well designed failure handling lets a system degrade gracefully rather than collapsing entirely

