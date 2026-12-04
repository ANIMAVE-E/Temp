# Retry

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-retry-m30

*Retry as a Resilience4j module automates resending a failed call and it lives inside application code as a wrapper around one method rather than as a separate infrastructure layer.*

![Timeout covered bounding how long a call is allowed to run while retry as a resilience4j module automates resending a failed call since it lives inside application code as a wrapper around one method](../images/spring-boot-microservices-a-to-z-retry-m30/1788243260182-474612631.png)

---

## 1. What is the Retry Module?

Max attempts bounds how many times a call is retried.

Wait duration spaces out each attempt from the previous.

Retryable exceptions scope which failures are eligible for retry.

> 💡 **Definition**
> 
> The Resilience4j Retry module wraps a method call so an eligible failure is automatically retried up to a configured max attempts with a wait duration spacing out each attempt.

---

## 2. Why the Retry Module Matters

Retrying any failure including non idempotent write operations risks duplicate side effects like a double charge.

Scoping retry to transient and idempotent failures instead recovers from blips without introducing duplicate effects.

### What The Retry Module Provides

- Automatic recovery from brief transient failures
- No custom retry loop code scattered across the codebase
- Explicit scoping to avoid retrying unsafe operations
- Configurable wait duration to space out repeated attempts

---

## 3. Analogy: Knocking Again

Picture knocking again when the first knock gets no answer where a person does not assume nobody is home after one quiet moment and a second knock often gets the door answered.

> 💡 **Analogy**
> 
> Knocking again when the first knock gets no answer has a person not assume nobody is home after one quiet moment. A second knock often gets the door answered since the first one may have simply gone unnoticed. The Retry module tries a call again that same reasonable way.

![Knocking again when the first knock gets no answer where a person does not assume nobody is home after one quiet moment and a second knock often gets the door answered](../images/spring-boot-microservices-a-to-z-retry-m30/1788243261269-154298930.png)

---

## 4. Core Concepts

A few core ideas define exactly how the Retry module behaves.

### 4.1 Max Attempts

Max attempts bounds how many times a call is retried.

### 4.2 Wait Duration

Wait duration spaces out each attempt from the previous.

### 4.3 Retryable Exceptions

Retryable exceptions scope which failures are eligible for retry.

![Core retry module ideas including max attempts bounds how many times a call is retried wait duration spaces out each attempt from the previous and retryable exceptions scope which failures are eligible for retry](../images/spring-boot-microservices-a-to-z-retry-m30/1788243261894-35115521.png)

---

## 5. How It Works

Eligibility checking and wait duration together decide whether and when a failed call gets retried.

1. A method wrapped with Retry is called and fails
2. Resilience4j checks if that failure type is retryable
3. An eligible failure waits the configured duration then retries
4. Retries stop once max attempts is reached or a call succeeds

![Method wrapped with retry being called and failing resilience4j checking if that failure type is retryable an eligible failure waiting the configured duration then retrying and retries stopping once max attempts is reached or a call succeeds](../images/spring-boot-microservices-a-to-z-retry-m30/1788243262610-570782988.png)

---

## 6. Architecture & Components

The Retry module combines a configuration profile with an annotation applied to the target method.

- A named Retry instance configuration in application properties
- The Retry annotation applied to the method needing protection
- A retryable exception list scoping eligible failures
- A fallback method invoked once retries are exhausted

| Retry Scope | Tradeoff |
|---|---|
| Retrying any failure including non idempotent write operations | Risks duplicate side effects like a double charge |
| Scoping retry to transient and idempotent failures instead | Recovers from blips without introducing duplicate effects |

---

## 7. Setup & Configuration

A named Retry instance configuration sets max attempts and wait duration.

**yaml**

```yaml
resilience4j:
  retry:
    instances:
      inventoryService:
        max-attempts: 3
        wait-duration: 200ms
        retry-exceptions:
          - java.io.IOException
```

This exact configuration retries up to three times with a two hundred millisecond wait only for IOException failures.

---

## 8. Basic Implementation

The Retry annotation applies the named configuration directly to a target method.

**java**

```java
@Retry(name = "inventoryService", fallbackMethod = "inventoryFallback")
public InventoryStatus checkInventory(String sku) {
    return inventoryClient.getStatus(sku);
}

public InventoryStatus inventoryFallback(String sku, Throwable t) {
    return InventoryStatus.unknown(sku);
}
```

This exact method retries a failed inventory lookup automatically and falls back to an unknown status only after exhausting all attempts.

---

## 9. Advanced Concepts

Choosing broad retry versus scoped retry dramatically affects whether retrying introduces new problems of its own.

### 9.1 Broad Retry

Retrying any failure including non idempotent write operations risks duplicate side effects like a double charge.

### 9.2 Scoped Retry

Scoping retry to transient and idempotent failures instead recovers from blips without introducing duplicate effects.

![Retrying any failure including non idempotent write operations risking duplicate side effects like a double charge compared to scoping retry to transient and idempotent failures instead recovering from blips without introducing duplicate effects](../images/spring-boot-microservices-a-to-z-retry-m30/1788243263295-440352311.png)

---

## 10. Practical / Real-World Usage

A brief network blip on an inventory lookup shows exactly how the Retry module recovers transparently.

- A brief network blip causes one inventory lookup to fail
- The Retry module automatically resends that read only request
- The second attempt succeeds without any visible impact to the user
- No custom retry logic was ever written inside the calling code

![Brief network blip causing one inventory lookup to fail with the retry module automatically resending that read only request so the second attempt succeeds without any visible impact to the user](../images/spring-boot-microservices-a-to-z-retry-m30/1788243263879-387511791.png)

---

## 11. Error Handling & Troubleshooting

Most Retry module issues trace back to retrying an unsafe operation or a wait duration that is too aggressive.

| Problem | Likely Cause | Fix |
|---|---|---|
| A payment gets processed more than once | A non idempotent operation had retry enabled without safeguards | Scope retry to idempotent operations or add an idempotency key |
| Retries make an already struggling dependency worse | Wait duration is too short or max attempts is too high | Widen the wait duration and lower max attempts for that instance |
| A retried call never succeeds | The underlying failure is not transient so retry cannot help | Investigate the root cause rather than relying on retry alone |
| Retry never triggers for a known transient failure | The exception type is missing from the retryable exceptions list | Add the relevant exception type to the retry configuration |

> **Note**
> 
> The Retry module only helps when it is scoped to truly transient and idempotent operations rather than applied uniformly to every method.

---

## 12. Testing Performance & Security

### Testing

Simulate a transient failure followed by success and verify the Retry module recovers the call as expected.

### Performance

Wait duration between attempts prevents adding extra load onto an already struggling dependency.

### Security

Retry should never wrap a non idempotent operation without additional safeguards such as an idempotency key.

---

## 13. Best Practices

- Scope retry strictly to idempotent operations and transient exception types
- Combine wait duration with a reasonable max attempts limit
- Add idempotency keys before ever retrying a write operation
- Monitor retry rates as an early signal of degrading dependencies
- Pair Retry with a fallback method for when attempts are exhausted

### Key Takeaway

1. The Retry module automatically resends eligible failed calls
2. Scoping it to idempotent operations avoids dangerous duplicate effects
3. Wait duration protects a struggling dependency from repeated hammering
4. It pairs naturally with the timeout and circuit breaker covered elsewhere in this module

