# Retry-safe Operations

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-retry-safe-operations

*Retry safe operations are the broader goal deduplication techniques are built to support since any operation that can be retried needs to tolerate partial or repeated execution.*

![Duplicate event handling covered deduplicating incoming messages while retry safe operations are the broader goal those techniques are built to support since any operation that can be retried needs to tolerate partial or repeated execution](../images/spring-boot-microservices-a-to-z-retry-safe-operations/1788418360265-282255687.png)

---

## 1. What are Retry-safe Operations?

A write operation should set a value rather than increment it when possible.

Side effects such as sending an email need their own deduplication mechanism.

Read operations are naturally retry safe since they never change any state.

> 💡 **Definition**
> 
> Retry safe operations are a design goal where a write operation should set a value rather than increment it when possible side effects such as sending an email need their own deduplication mechanism and read operations are naturally retry safe since they never change any state.

---

## 2. Why Retry Safety Matters

Designing a write as increment the balance by this amount makes every retry add another increment rather than staying harmless.

Designing the write as set the balance to this final value instead makes any number of retries land on the exact same final state.

### What Retry Safe Design Provides

- Confidence that retries can run freely without corrupting state
- A simpler mental model where the final value matters not the count
- Fewer production incidents caused by well intentioned retry logic
- A foundation that makes resilience patterns like Resilience4j useful

---

## 3. Analogy: A Restaurant Order Pad

Picture a restaurant order pad designed so resending an order never doubles the meal where the kitchen checks the order number before starting to cook anything and a second copy of the same ticket never results in a second plate being made.

> 💡 **Analogy**
> 
> A restaurant order pad designed so resending an order never doubles the meal has the kitchen check the order number before starting to cook anything. A second copy of the same ticket never results in a second plate being made by mistake. A retry safe operation gives a system that same protection against a resent request.

![A restaurant order pad designed so resending an order never doubles the meal where the kitchen checks the order number before starting to cook anything and a second copy of the same ticket never results in a second plate being made](../images/spring-boot-microservices-a-to-z-retry-safe-operations/1788418360955-503345205.png)

---

## 4. Core Concepts

A few core ideas define exactly how retry safe operations behave.

### 4.1 Set Rather Than Increment

A write operation should set a value rather than increment it when possible.

### 4.2 Side Effects Need Their Own Protection

Side effects such as sending an email need their own deduplication mechanism.

### 4.3 Reads Are Naturally Safe

Read operations are naturally retry safe since they never change any state.

![Core retry safety ideas including a write operation should set a value rather than increment it when possible side effects such as sending an email need their own deduplication mechanism and read operations are naturally retry safe since they never change any state](../images/spring-boot-microservices-a-to-z-retry-safe-operations/1788418361660-650433949.png)

---

## 5. How It Works

A retried request using the same identifiers should land on the exact same final state regardless of how many attempts reached the server.

1. A caller sends a request that times out before a response arrives
2. The caller retries the same logical operation using the same identifiers
3. The receiving service recognizes the repeat using its own retry safe design
4. The final state ends up identical whether the operation ran once or twice

![Caller sending a request that times out before a response arrives the caller retrying the same logical operation using the same identifiers the receiving service recognizing the repeat using its own retry safe design and the final state ending up identical whether the operation ran once or twice](../images/spring-boot-microservices-a-to-z-retry-safe-operations/1788418362289-14291900.png)

---

## 6. Architecture & Components

Retry safety spans idempotency keys deduplication stores and operations designed around a target state rather than a delta.

- Set style writes that target a final value rather than a delta
- Idempotency keys covering endpoints that trigger side effects
- A deduplication store shared across retried attempts
- Retry policies with bounded attempts and sensible backoff

| Write Design Choice | Tradeoff |
|---|---|
| Designing a write as increment the balance by this amount | Makes every retry add another increment rather than staying harmless |
| Designing the write as set the balance to this final value instead | Makes any number of retries land on the exact same final state |

---

## 7. Setup & Configuration

Adding a bounded retry policy around a retry safe operation needs only a small configuration alongside the existing call.

**yaml**

```yaml
resilience4j:
  retry:
    instances:
      stockUpdate:
        max-attempts: 3
        wait-duration: 300ms
```

This exact configuration retries the stock update call up to three times which is safe only because the underlying operation is retry safe by design.

---

## 8. Basic Implementation

Designing an endpoint to set an exact value rather than apply a delta is the core technique behind a retry safe write.

**java**

```java
@PutMapping("/stock/{sku}")
public void setStock(@PathVariable String sku, @RequestBody StockLevel level) {
    inventoryRepository.setStock(sku, level.quantity());
}
```

This exact endpoint sets stock to an exact quantity so repeated calls with the same payload always land on the same result.

---

## 9. Advanced Concepts

Choosing incremental writes versus set style writes changes whether retries stay safe under real network conditions.

### 9.1 Incremental Writes

Designing a write as increment the balance by this amount makes every retry add another increment rather than staying harmless.

### 9.2 Set Style Writes

Designing the write as set the balance to this final value instead makes any number of retries land on the exact same final state.

![Designing a write as increment the balance by this amount making every retry add another increment rather than staying harmless compared to designing the write as set the balance to this final value instead which makes any number of retries land on the exact same final state](../images/spring-boot-microservices-a-to-z-retry-safe-operations/1788418362968-18330530.png)

---

## 10. Practical / Real-World Usage

A flaky network triggering multiple retries shows exactly how a set style design keeps the final result correct.

- A client retries a stock update call three times due to flaky network conditions
- The endpoint is designed to set stock to an exact value rather than decrement it
- Stock ends up correct regardless of how many of the three retries landed
- No monitoring alert or manual correction was ever needed

![Client retrying a stock update call three times due to flaky network conditions the endpoint being designed to set stock to an exact value rather than decrement it and stock ending up correct regardless of how many of the three retries landed](../images/spring-boot-microservices-a-to-z-retry-safe-operations/1788418363689-895718799.png)

---

## 11. Error Handling & Troubleshooting

Most retry safety issues trace back to a delta style write a side effect with no deduplication or an unbounded retry policy.

| Problem | Likely Cause | Fix |
|---|---|---|
| Retries cause a value to drift higher than expected | The write applies a delta rather than setting a final value | Redesign the write to target an exact final value where possible |
| A side effect such as an email fires multiple times | Side effects lack their own deduplication mechanism | Add an idempotency key covering the side effecting call |
| Retries never stop even after repeated failures | The retry policy lacks a bounded maximum attempt count | Set a bounded maximum attempt count with sensible backoff |
| A retry succeeds but produces a different result than expected | The retried request used different identifiers than the original | Ensure retries reuse the exact same identifiers as the original attempt |

> **Note**
> 
> Retry safety only holds up when writes target a final state and every side effect has its own deduplication protection.

---

## 12. Testing Performance & Security

### Testing

Verify sending the same logical request multiple times produces the same final state as sending it once.

### Performance

Set style writes and deduplication checks add negligible overhead compared to the cost of correcting a corrupted retry.

### Security

Bound retry attempts to avoid an attacker exploiting unlimited retries to overwhelm a downstream dependency.

---

## 13. Best Practices

- Design writes to target a final value rather than apply a delta
- Protect side effects with their own deduplication mechanism
- Bound every retry policy with a maximum attempt count
- Reuse the same identifiers across every retried attempt
- Test explicit retry scenarios for every write operation

### Key Takeaway

1. Retry safe operations tolerate repeated execution without corruption
2. Set style writes and side effect deduplication make retries safe
3. This underpins every resilience pattern covered earlier in the course
4. The next topic covers exactly once versus at least once processing

