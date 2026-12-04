# Combining Retry + Circuit Breaker

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-combining-retry-circuit-breaker

*Combining Retry and Circuit Breaker layers two modules on the same call and the order they wrap each other in changes how they behave together rather than simply adding independently.*

![Exception filtering covered scoping which failures qualify for retry while combining retry and circuit breaker layers two modules on the same call since the order they wrap each other in changes how they behave together](../images/spring-boot-microservices-a-to-z-combining-retry-circuit-breaker/1788279750405-174939686.png)

---

## 1. What is Combining Retry and Circuit Breaker?

Retry outside circuit breaker lets retries count toward the breaker's failure rate.

Circuit breaker outside retry hides individual attempts from the breaker.

Resilience4j applies annotations in a consistent documented order.

> 💡 **Definition**
> 
> Combining retry and circuit breaker is the layering of both modules on the same protected call where the wrapping order determines whether individual retry attempts are visible to the breaker's failure rate calculation.

---

## 2. Why This Combination Matters

Adding retry and circuit breaker without considering how they interact can make retries keep firing against an already open breaker pointlessly.

Designing the combination deliberately instead lets the breaker short circuit retries once it is already open.

### What A Deliberate Combination Provides

- Automatic recovery from brief blips through retry alone
- Protection from sustained failure through the circuit breaker
- No wasted retry attempts once the breaker has already opened
- A clear understanding of which layer sees which failure signal

---

## 3. Analogy: A Security Guard And A Receptionist

Picture a security guard and a receptionist both screening visitors in sequence where each role checks something different before a visitor proceeds and swapping which one stands closest to the door changes the outcome.

> 💡 **Analogy**
> 
> A security guard and a receptionist both screening visitors in sequence have each role check something different before a visitor proceeds. Swapping which one stands closest to the door changes the outcome for every visitor. Retry and circuit breaker interact based on their order that exact same way.

![A security guard and a receptionist both screening visitors in sequence where each role checks something different before a visitor proceeds and swapping which one stands closest to the door changes the outcome](../images/spring-boot-microservices-a-to-z-combining-retry-circuit-breaker/1788279751031-274271115.png)

---

## 4. Core Concepts

A few core ideas define exactly how retry and circuit breaker interact when combined.

### 4.1 Retry Outside Circuit Breaker

Retry outside circuit breaker lets retries count toward the breaker's failure rate.

### 4.2 Circuit Breaker Outside Retry

Circuit breaker outside retry hides individual attempts from the breaker.

### 4.3 A Documented Default Order

Resilience4j applies annotations in a consistent documented order.

![Core retry plus circuit breaker ideas including retry outside circuit breaker lets retries count toward the breaker's failure rate circuit breaker outside retry hides individual attempts from the breaker and resilience4j applies annotations in a consistent documented order](../images/spring-boot-microservices-a-to-z-combining-retry-circuit-breaker/1788279751617-872701253.png)

---

## 5. How It Works

The default wrapping order determines exactly what the circuit breaker sees from a retried call.

1. A call is annotated with both Retry and CircuitBreaker
2. Resilience4j applies them in its documented wrapping order
3. Each individual attempt is recorded by the circuit breaker as it happens
4. Enough failed attempts across many calls eventually open the breaker

![Call being annotated with both retry and circuit breaker resilience4j applying them in its documented wrapping order each individual attempt being recorded by the circuit breaker as it happens and enough failed attempts across many calls eventually opening the breaker](../images/spring-boot-microservices-a-to-z-combining-retry-circuit-breaker/1788279752329-433308598.png)

---

## 6. Architecture & Components

Resilience4j applies a documented default order when multiple annotations decorate the same method.

- The Retry annotation controlling attempt count and backoff
- The CircuitBreaker annotation controlling state and rejection
- A documented default wrapping order for combined annotations
- A shared fallback method invoked once both mechanisms are exhausted

| Combination Approach | Tradeoff |
|---|---|
| Adding retry and circuit breaker without considering how they interact | Can make retries keep firing against an already open breaker pointlessly |
| Designing the combination deliberately instead | Lets the breaker short circuit retries once it is already open |

---

## 7. Setup & Configuration

Both configurations are declared independently but combine automatically when both annotations target the same method.

**yaml**

```yaml
resilience4j:
  retry:
    instances:
      inventoryService:
        max-attempts: 3
        wait-duration: 200ms
  circuitbreaker:
    instances:
      inventoryService:
        failure-rate-threshold: 50
        sliding-window-size: 20
```

This exact configuration lets three retry attempts happen per call while the breaker tracks the last twenty individual attempts across all calls.

---

## 8. Basic Implementation

Both annotations are applied to the same method sharing a single fallback.

**java**

```java
@CircuitBreaker(name = "inventoryService", fallbackMethod = "inventoryFallback")
@Retry(name = "inventoryService", fallbackMethod = "inventoryFallback")
public InventoryStatus checkInventory(String sku) {
    return inventoryClient.getStatus(sku);
}

public InventoryStatus inventoryFallback(String sku, Throwable t) {
    return InventoryStatus.unknown(sku);
}
```

This exact method retries transient failures automatically while the circuit breaker still opens if the underlying failure rate stays high across many calls.

---

## 9. Advanced Concepts

Choosing to combine mechanisms carelessly versus deliberately dramatically affects whether retries waste effort against an already failing dependency.

### 9.1 Careless Combination

Adding retry and circuit breaker without considering how they interact can make retries keep firing against an already open breaker pointlessly.

### 9.2 Deliberate Combination

Designing the combination deliberately instead lets the breaker short circuit retries once it is already open.

![Adding retry and circuit breaker without considering how they interact making retries keep firing against an already open breaker pointlessly compared to designing the combination deliberately instead letting the breaker short circuit retries once it is already open](../images/spring-boot-microservices-a-to-z-combining-retry-circuit-breaker/1788279753012-643632779.png)

---

## 10. Practical / Real-World Usage

An inventory call recovering from a blip shows exactly how the two mechanisms complement each other.

- An inventory call fails once due to a brief network blip
- Retry recovers it without the circuit breaker ever noticing a problem
- During a real outage the breaker opens and skips further retry attempts
- Each mechanism handles the failure pattern it is best suited for

![Inventory call failing once due to a brief network blip with retry recovering it without the circuit breaker ever noticing a problem so during a real outage the breaker opens and skips further retry attempts](../images/spring-boot-microservices-a-to-z-combining-retry-circuit-breaker/1788279753684-653427294.png)

---

## 11. Error Handling & Troubleshooting

Most combined retry and circuit breaker issues trace back to a misunderstood wrapping order.

| Problem | Likely Cause | Fix |
|---|---|---|
| Retries keep firing after the breaker has opened | The wrapping order lets retry bypass the open breaker check | Verify the documented default order or adjust annotation placement |
| The breaker never opens despite constant failures | Retries mask individual failures from the breaker's counting | Confirm the breaker observes each individual retry attempt |
| Total call latency becomes unpredictable | Retry attempts and circuit breaker timing were not calculated together | Calculate combined worst case latency across both mechanisms |
| Fallback behavior differs from what was expected | Two separate fallback methods conflict for the same call | Use one consistent fallback method shared by both annotations |

> **Note**
> 
> Combining retry and circuit breaker only works well when their wrapping order and interaction are understood rather than assumed automatically correct.

---

## 12. Testing Performance & Security

### Testing

Verify both a brief transient failure and a sustained outage produce the expected combined behavior.

### Performance

An open breaker short circuiting retry attempts saves significant latency compared to exhausting a full retry cycle every time.

### Security

Combined mechanisms reduce the risk of retries amplifying load during an attack targeting a struggling dependency.

---

## 13. Best Practices

- Understand the documented wrapping order before combining mechanisms
- Share one fallback method between combined annotations for consistency
- Calculate combined worst case latency across retry and circuit breaker
- Test both transient and sustained failure scenarios together
- Monitor whether the breaker short circuits retries once open

### Key Takeaway

1. Combining retry and circuit breaker layers two complementary mechanisms
2. Wrapping order determines what the breaker observes
3. A well designed combination lets the breaker short circuit pointless retries
4. Each mechanism handles the specific failure pattern it fits best

