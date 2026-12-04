# Combining Timeout + Retry

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-combining-timeout-retry

*Combining Timeout and Retry pairs a bounded wait with repeated attempts so each individual attempt gets its own time budget before the next one starts instead of one unbounded call blocking the whole cycle.*

![Combining retry and circuit breaker covered layering two stateful modules while combining timeout and retry pairs a bounded wait with repeated attempts since each individual attempt gets its own time budget before the next one starts](../images/spring-boot-microservices-a-to-z-combining-timeout-retry/1788280020545-958248454.png)

---

## 1. What is Combining Timeout and Retry?

Timeout bounds each single attempt independently.

Retry decides whether and when another attempt follows a failure.

Total worst case latency is attempts times timeout plus backoff.

> 💡 **Definition**
> 
> Combining timeout and retry pairs a bounded time limit on each individual attempt with the decision logic that governs whether and when another attempt follows so total worst case latency becomes a calculable product of attempts timeout and backoff.

---

## 2. Why This Combination Matters

Combining a long timeout with many retry attempts without doing the math can leave a caller waiting far longer than anyone intended.

Calculating worst case total latency before choosing values instead keeps the full retry cycle within a known acceptable bound.

### What Deliberate Combination Provides

- A calculable worst case total latency for every protected call
- Fresh time budget for each attempt instead of one unbounded wait
- Confidence that combined settings fit an acceptable caller budget
- Fewer surprise timeouts from unaccounted for cumulative latency

---

## 3. Analogy: Timed Sprints With Rest Between

Picture a runner attempting several timed sprints with a rest between each where each sprint has its own clock that stops the attempt if exceeded and the runner gets multiple fresh chances rather than one endless run.

> 💡 **Analogy**
> 
> A runner attempting several timed sprints with a rest between each has each sprint have its own clock that stops the attempt if exceeded. The runner gets multiple fresh chances rather than one endless run with no time limit at all. Combining timeout and retry bounds each attempt that same structured way.

![A runner attempting several timed sprints with a rest between each where each sprint has its own clock that stops the attempt if exceeded and the runner gets multiple fresh chances rather than one endless run](../images/spring-boot-microservices-a-to-z-combining-timeout-retry/1788280021232-726756708.png)

---

## 4. Core Concepts

A few core ideas define exactly how timeout and retry combine.

### 4.1 Per Attempt Timeout

Timeout bounds each single attempt independently.

### 4.2 Retry Decision Logic

Retry decides whether and when another attempt follows a failure.

### 4.3 Calculable Worst Case Latency

Total worst case latency is attempts times timeout plus backoff.

![Core timeout plus retry ideas including timeout bounds each single attempt independently retry decides whether and when another attempt follows a failure and total worst case latency is attempts times timeout plus backoff](../images/spring-boot-microservices-a-to-z-combining-timeout-retry/1788280021942-280561570.png)

---

## 5. How It Works

Every attempt gets a fresh timeout timer and a failed attempt feeds directly into the retry decision.

1. An attempt starts and its timeout timer begins counting down
2. The timer expiring cancels that one attempt and raises a timeout error
3. Retry treats that timeout as a retryable failure and waits its backoff
4. A new attempt starts with its own fresh timeout timer

![Attempt starting and its timeout timer beginning counting down the timer expiring cancelling that one attempt and raising a timeout error retry treating that timeout as a retryable failure and waiting its backoff and a new attempt starting with its own fresh timeout timer](../images/spring-boot-microservices-a-to-z-combining-timeout-retry/1788280022773-74699751.png)

---

## 6. Architecture & Components

Combining timeout and retry stacks two independently configured modules on the same protected call.

- A per attempt timeout duration bounding each individual try
- Retry max attempts and backoff governing the overall cycle
- Timeout exceptions included in the retry eligible exception list
- A predictable formula for calculating combined worst case latency

| Configuration Approach | Tradeoff |
|---|---|
| Combining a long timeout with many retry attempts without doing the math | Can leave a caller waiting far longer than anyone intended |
| Calculating worst case total latency before choosing values instead | Keeps the full retry cycle within a known acceptable bound |

---

## 7. Setup & Configuration

A per attempt timeout and a retry policy are configured together with timeout exceptions listed as retryable.

**yaml**

```yaml
resilience4j:
  timelimiter:
    instances:
      checkoutService:
        timeout-duration: 1s
  retry:
    instances:
      checkoutService:
        max-attempts: 3
        wait-duration: 300ms
        retry-exceptions:
          - java.util.concurrent.TimeoutException
```

This exact configuration bounds each attempt at one second and retries up to three times with a three hundred millisecond wait between attempts.

---

## 8. Basic Implementation

Both annotations decorate the same asynchronous method to combine timeout and retry behavior.

**java**

```java
@Retry(name = "checkoutService", fallbackMethod = "checkoutFallback")
@TimeLimiter(name = "checkoutService")
public CompletableFuture<CheckoutResult> submitCheckout(Order order) {
    return CompletableFuture.supplyAsync(() -> checkoutClient.submit(order));
}

public CompletableFuture<CheckoutResult> checkoutFallback(Order order, Throwable t) {
    return CompletableFuture.completedFuture(CheckoutResult.pending(order));
}
```

This exact method bounds each checkout attempt and retries a timed out attempt automatically before falling back to a pending result.

---

## 9. Advanced Concepts

Choosing unaccounted for combined settings versus a calculated worst case dramatically affects caller experience.

### 9.1 Unaccounted For Combined Settings

Combining a long timeout with many retry attempts without doing the math can leave a caller waiting far longer than anyone intended.

### 9.2 A Calculated Worst Case

Calculating worst case total latency before choosing values instead keeps the full retry cycle within a known acceptable bound.

![Combining a long timeout with many retry attempts without doing the math leaving a caller waiting far longer than anyone intended compared to calculating worst case total latency before choosing values instead keeping the full retry cycle within a known acceptable bound](../images/spring-boot-microservices-a-to-z-combining-timeout-retry/1788280023750-959187464.png)

---

## 10. Practical / Real-World Usage

A checkout call with calculated worst case latency shows exactly how the combination stays within an acceptable budget.

- A checkout call uses a one second timeout with three retry attempts
- Worst case total wait stays under four seconds including backoff
- That bounded worst case fits comfortably within the checkout page's budget
- The team chose these values only after calculating the full cycle

![Checkout call using a one second timeout with three retry attempts with worst case total wait staying under four seconds including backoff so that bounded worst case fits comfortably within the checkout page's budget](../images/spring-boot-microservices-a-to-z-combining-timeout-retry/1788280024587-299706181.png)

---

## 11. Error Handling & Troubleshooting

Most combined timeout and retry issues trace back to values chosen without calculating their combined effect.

| Problem | Likely Cause | Fix |
|---|---|---|
| Callers wait far longer than expected | Timeout and max attempts were combined without calculating worst case | Recalculate and adjust values to fit an acceptable latency budget |
| Timeouts are never retried | The timeout exception type is missing from the retry exceptions list | Add the timeout exception type to the retry eligible list |
| Retries seem to happen instantly with no timeout applied | The TimeLimiter and Retry annotations were ordered incorrectly | Verify the annotation order matches the intended wrapping behavior |
| A downstream call still runs after its attempt is marked timed out | Cancel running future was not enabled for the timeout configuration | Enable cancellation so a timed out attempt stops running |

> **Note**
> 
> Combining timeout and retry only stays predictable when their combined worst case latency is calculated deliberately rather than assembled from independently chosen defaults.

---

## 12. Testing Performance & Security

### Testing

Verify total call latency under repeated timeouts matches the calculated worst case bound.

### Performance

Per attempt timeouts keep each try bounded which protects overall throughput even when a dependency is intermittently slow.

### Security

Bounded combined latency prevents an attacker from exploiting unbounded retry cycles to tie up resources indefinitely.

---

## 13. Best Practices

- Calculate combined worst case latency before finalizing configuration
- Include timeout exceptions in the retry eligible exception list
- Enable cancellation so timed out attempts stop running
- Keep the combined worst case within an acceptable caller budget
- Test the full cycle under repeated timeout conditions

### Key Takeaway

1. Combining timeout and retry bounds each attempt while allowing multiple tries
2. Total worst case latency is a calculable product of attempts timeout and backoff
3. Deliberate calculation keeps the combination within an acceptable budget
4. It closes out the module's coverage of combining multiple resilience mechanisms

