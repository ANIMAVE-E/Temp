# Retry Configuration

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-retry-configuration

*Retry configuration lets a Spring Boot application automatically try a failed operation again instead of giving up after the very first failure.*

![A failed call being checked for remaining retries leading to the call being retried](../images/spring-boot-microservices-a-to-z-retry-configuration/1788694576278-810179159.png)

---

## 1. What is Retry Configuration?

Many failures in a distributed system are brief and transient rather than permanent.

A dropped connection or a momentary spike in latency often resolves itself within a second or two.

Retry configuration automates trying the same call again rather than forcing every caller to handle that logic by hand.

This topic depends directly on the timeout configuration covered previously since a retry only makes sense once a call has actually been given a fair chance to fail cleanly.

Spring supports this through Resilience4j's @Retry annotation as well as the older Spring Retry project.

> 💡 **Definition**
> 
> Retry configuration is the set of rules that control whether and how a Spring Boot application automatically attempts a failed call again before surfacing the failure to its caller.

---

## 2. Why Retry Configuration Matters

Surfacing every transient blip as a hard failure creates a worse experience than briefly trying again.

At the same time retrying blindly can make an already struggling downstream system even worse.

### What Retry Configuration Provides

- Automatic recovery from brief transient failures
- Configurable backoff so retries do not hammer a struggling dependency
- A hard limit on attempts so a call cannot retry forever
- A declarative way to apply retry behavior without duplicating logic everywhere

---

## 3. Analogy: A Delivery Driver Trying The Doorbell Again

Think of retry logic like a delivery driver who tries the doorbell a second time before giving up and leaving.

> 💡 **Analogy**
> 
> A delivery driver rings a doorbell and gets no answer. Rather than assuming nobody is home forever the driver waits a moment and tries again since the resident might simply have been in another room. After a few reasonable attempts spaced a little further apart each time the driver finally gives up and leaves a note. Retry configuration gives a Spring Boot application that exact same patient but bounded persistence when a downstream call fails.

![A doorbell being rung and checked for an answer leading to waiting and trying again or a completed delivery](../images/spring-boot-microservices-a-to-z-retry-configuration/1788694576894-426505211.png)

---

## 4. Core Concepts

A small set of parameters shapes the entire retry behavior.

### 4.1 Max Attempts

This caps the total number of tries including the original call before giving up for good.

### 4.2 Backoff

A fixed or exponential backoff spaces retries further apart over time instead of firing them immediately back to back.

### 4.3 Retryable Exceptions

Retry logic should only fire for exceptions that genuinely represent a transient condition rather than a permanent one.

### 4.4 Idempotency

A retried operation must be safe to repeat. Retrying a non idempotent write can cause duplicate side effects.

---

## 5. How It Works

A retry wraps a call in a loop that respects the configured limits.

1. The application calls a method wrapped with retry logic
2. The call fails with an exception configured as retryable
3. The retry mechanism waits according to the configured backoff policy
4. It attempts the call again up to the configured maximum number of attempts
5. Once an attempt succeeds or attempts are exhausted the final result or failure returns to the caller

---

## 6. Architecture & Components

Retry logic wraps around a specific call site rather than being a global setting.

- Resilience4j's @Retry annotation or Spring Retry's @Retryable annotation
- A backoff policy controlling the delay between attempts
- A defined list of exceptions considered retryable
- The underlying call itself which must tolerate being invoked more than once

| Aspect | Resilience4j @Retry | Spring Retry @Retryable |
|---|---|---|
| Ecosystem | Part of the broader Resilience4j resilience suite | A standalone project predating Resilience4j |
| Backoff configuration | Configured through resilience4j.retry properties | Configured through @Backoff on the annotation itself |
| Common pairing | Often combined with TimeLimiter and CircuitBreaker | Typically used standalone |

---

## 7. Setup & Configuration

Resilience4j retry behavior is usually defined through named instance properties.

**yaml**

```yaml
resilience4j:
  retry:
    instances:
      inventoryLookup:
        max-attempts: 3
        wait-duration: 500ms
        exponential-backoff-multiplier: 2
        retry-exceptions:
          - java.io.IOException
          - org.springframework.web.client.ResourceAccessException
```

---

## 8. Basic Implementation

A service method can apply the named retry instance with a single annotation.

**java**

```java
@Service
public class InventoryClient {

    private final RestTemplate restTemplate;

    public InventoryClient(RestTemplate restTemplate) {
        this.restTemplate = restTemplate;
    }

    @Retry(name = "inventoryLookup", fallbackMethod = "fallbackStock")
    public int checkStock(String sku) {
        return restTemplate.getForObject("/stock/" + sku, Integer.class);
    }

    private int fallbackStock(String sku, Throwable throwable) {
        return -1;
    }
}
```

A transient failure now retries automatically up to three times before finally falling back to a safe default value.

---

## 9. Advanced Concepts

Two refinements matter once retries run against real production traffic.

### 9.1 Combining Retry With A Circuit Breaker

Retrying against a dependency that is completely down just adds load without helping. Pairing retry with a circuit breaker prevents that waste once failures become sustained rather than brief.

### 9.2 Respecting Timeout Boundaries

Every retry attempt still needs to respect the timeout configuration covered in the previous topic so a chain of retries cannot silently exceed the caller's own overall budget.

---

## 10. Practical / Real-World Usage

An order service retries a flaky call to a payment gateway during a brief network blip.

- A payment authorization call fails with a connection reset
- The retry mechanism waits five hundred milliseconds and tries again
- The second attempt succeeds because the blip has already cleared
- The customer never notices anything happened beyond a slightly longer wait

---

## 11. Error Handling & Troubleshooting

Retry misconfiguration often makes a struggling system worse rather than better.

| Problem | Likely Cause | Fix |
|---|---|---|
| A struggling dependency gets even more overloaded | Retries fire immediately with no backoff | Add an exponential backoff between attempts |
| A write happens twice for one logical request | A non idempotent operation was retried | Make the operation idempotent or exclude it from retry entirely |
| Retries hide a real permanent failure for too long | Every exception type was configured as retryable | Limit retryable exceptions to genuinely transient failure types |

> **Note**
> 
> Never retry a payment or order creation call unless it is provably idempotent. A retry that duplicates a charge is far worse than the original transient failure it was trying to smooth over.

---

## 12. Testing Performance & Security

### Testing

Use a mock that fails a fixed number of times before succeeding to confirm the retry count and backoff behave as configured.

### Performance

Excessive retries under sustained failure can multiply load on an already struggling dependency so always cap attempts conservatively.

### Security

Avoid retrying authentication failures blindly since that pattern resembles a credential stuffing attempt against a downstream system.

---

## 13. Best Practices

- Only mark genuinely transient exceptions as retryable
- Always use backoff instead of retrying immediately back to back
- Keep every retried operation idempotent or exclude it from retry entirely
- Pair retry with a circuit breaker for dependencies prone to sustained outages
- Cap total retry time so it never exceeds the caller's own timeout budget

### Key Takeaway

1. Retry configuration automates recovering from brief transient failures
2. Backoff and a maximum attempt count keep retries from making things worse
3. Only idempotent operations should ever be safely retried
4. Retry logic depends on the timeout boundaries covered in the previous topic

