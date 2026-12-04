# Retry Handling

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-retry-handling

*Retry handling decides what happens after that bound is hit beyond what timeout handling bounded as how long a call waits since idempotency from Module 23 is what makes retrying safe.*

![Timeout handling bounded how long a call waits with retry handling deciding what happens after that bound is hit since idempotency from module 23 is what makes retrying safe](../images/spring-boot-microservices-a-to-z-retry-handling/1788171645231-110227158.png)

---

## 1. What is Retry Handling?

Only transient failures like timeouts should ever be retried.

Exponential backoff spaces out successive attempts progressively.

Retry only makes sense when the operation is idempotent.

> 💡 **Definition**
> 
> Retry handling for service-to-service calls is the discipline of reattempting only transient failures using exponential backoff and only on operations that are idempotent.

---

## 2. Why Retry Handling Matters

Many failures between services are transient such as a brief network blip.

Retrying those transient failures automatically recovers without any manual intervention or customer facing disruption.

### What Retry Handling Provides

- Automatic recovery from transient network failures
- Reduced customer facing impact from brief downstream blips
- A bounded attempt count preventing infinite retry loops
- Safety guaranteed by the underlying idempotency guarantee

---

## 3. Analogy: Knocking Again

Picture knocking again after no one answers the first knock where you wait a bit longer before trying a second time and eventually you give up and try a different approach.

> 💡 **Analogy**
> 
> Knocking again after no one answers the first knock has you wait a bit longer before trying a second time. Eventually you give up and try a different approach rather than knocking forever. Retry handling follows that exact same patient escalation.

![Knocking again after no one answers the first knock with you waiting a bit longer before trying a second time and eventually giving up and trying a different approach](../images/spring-boot-microservices-a-to-z-retry-handling/1788171645803-904682966.png)

---

## 4. Core Concepts

A few core ideas define exactly how retry handling should be applied between services.

### 4.1 Only Transient Failures

Only transient failures like timeouts should ever be retried.

### 4.2 Exponential Backoff

Exponential backoff spaces out successive attempts progressively.

### 4.3 Requires Idempotency

Retry only makes sense when the operation is idempotent.

![Core retry handling ideas including only transient failures like timeouts should ever be retried exponential backoff spaces out successive attempts progressively and retry only makes sense when the operation is idempotent](../images/spring-boot-microservices-a-to-z-retry-handling/1788171646373-610224057.png)

---

## 5. How It Works

A backoff interval elapses before every retry attempt fires.

1. A call to a downstream service fails with a transient error
2. Retry logic waits a configured backoff interval first
3. The call is reattempted automatically up to a max count
4. A successful attempt or exhausted retries ends the loop

![Call to a downstream service failing with a transient error with retry logic waiting a configured backoff interval first the call reattempted automatically up to a max count and a successful attempt or exhausted retries ending the loop](../images/spring-boot-microservices-a-to-z-retry-handling/1788171646971-242234620.png)

---

## 6. Architecture & Components

Retry handling relies on Resilience4j's retry module layered on top of every client from earlier in this module.

- @Retry annotation as the Resilience4j declaration
- Max attempts as the bound on total retry attempts
- Exponential backoff as the wait time strategy
- Idempotency keys from Module 23 as the safety guarantee

| Operation Type | Retry Safety |
|---|---|
| Retrying a non idempotent write | Risks duplicating its effect so a retried charge could bill a customer multiple times |
| Retrying a idempotent operation instead | Is safe no matter how many times it runs |

---

## 7. Setup & Configuration

A retry instance is configured with an exponential backoff strategy.

**yaml**

```yaml
resilience4j: retry: instances: inventoryService: max-attempts: 3 wait-duration: 500ms exponential-backoff-multiplier: 2
```

This exact configuration retries a failing call up to three times doubling the wait between each attempt.

---

## 8. Basic Implementation

A @Retry annotation wraps a method scoped to a idempotent operation.

**java**

```java
@Retry(name = "inventoryService")
public boolean checkStock(String productId) { return inventoryClient.checkAvailability(productId).isAvailable();
}
```

This exact method automatically retries a failed check following the configured backoff strategy since a stock check is inherently idempotent.

---

## 9. Advanced Concepts

Understanding exactly which operations are safe to retry is the single most important decision in this discipline.

### 9.1 Retrying A Non Idempotent Write

Retrying a non idempotent write risks duplicating its effect so a retried charge could bill a customer multiple times.

### 9.2 Retrying A Idempotent Operation

Retrying a idempotent operation instead is safe no matter how many times it runs.

![Retrying a non idempotent write risking duplicating its effect so a retried charge could bill a customer multiple times compared to retrying a idempotent operation instead being safe no matter how many times it runs](../images/spring-boot-microservices-a-to-z-retry-handling/1788171647553-441079834.png)

---

## 10. Practical / Real-World Usage

The inventory check retried up to three times shows exactly how automatic recovery plays out.

- The inventory check is retried up to three times
- Each attempt waits longer than the last one before trying
- A brief network blip recovers without the customer noticing
- No manual intervention was ever needed for this transient failure

![Inventory check retried up to three times with each attempt waiting longer than the last one before trying so a brief network blip recovers without the customer noticing](../images/spring-boot-microservices-a-to-z-retry-handling/1788171648120-460320620.png)

---

## 11. Error Handling & Troubleshooting

Most retry handling related issues trace back to retrying an operation that was never idempotent.

| Problem | Likely Cause | Fix |
|---|---|---|
| A customer is charged multiple times | A non idempotent payment call was retried without an idempotency key | Add an idempotency key before enabling retry on that call |
| Retries happen too quickly overwhelming a struggling dependency | No exponential backoff was configured only a fixed interval | Switch to exponential backoff for growing wait times |
| A permanently broken call retries forever | No max attempts bound was configured | Configure an explicit max attempts value |
| Retry logic fires on non transient errors | No exception classification distinguished retryable from fatal failures | Configure retry to trigger only on transient exception types |

> **Note**
> 
> Retry handling must never be applied to a non idempotent operation without also adding idempotency protection first.

---

## 12. Testing Performance & Security

### Testing

Verify a deliberately failing call retries the expected number of times following its configured backoff.

### Performance

Excessive retry attempts against a struggling dependency can worsen its condition rather than helping recovery.

### Security

Retry handling itself introduces no new security surface beyond the standard client configuration elsewhere in this module.

---

## 13. Best Practices

- Only enable retry on idempotent operations
- Prefer exponential backoff over a fixed retry interval
- Always configure a bounded max attempts value
- Classify exceptions explicitly as retryable or fatal
- Combine retry with idempotency keys for safe write operations

### Key Takeaway

1. Retry handling reattempts only transient failures using exponential backoff
2. It only makes sense on idempotent operations
3. A bounded max attempts value prevents infinite retry loops
4. It works alongside timeout handling and idempotency from earlier topics

