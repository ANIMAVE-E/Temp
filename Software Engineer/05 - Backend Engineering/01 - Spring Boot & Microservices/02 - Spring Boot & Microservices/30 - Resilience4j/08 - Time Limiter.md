# Time Limiter

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-time-limiter

*Time Limiter is the Resilience4j module that bounds asynchronous call duration and it applies specifically to calls returning a future rather than a blocking result.*

![Rate limiter covered bounding how often a method can be called while time limiter is the resilience4j module that bounds asynchronous call duration since it applies specifically to calls returning a future rather than a blocking result](../images/spring-boot-microservices-a-to-z-time-limiter/1788249790328-226775540.png)

---

## 1. What is Time Limiter?

A timeout duration bounds an asynchronous operation's maximum runtime.

Exceeding it completes the future exceptionally with a timeout error.

The underlying task can optionally be cancelled on expiry.

> 💡 **Definition**
> 
> Time Limiter is a Resilience4j module that bounds the maximum runtime of an asynchronous operation returning a future completing it exceptionally with a timeout error if it exceeds the configured duration.

---

## 2. Why Time Limiter Matters

Leaving an asynchronous call with no bound on its completion time lets a caller wait indefinitely on a future that never completes.

Wrapping the asynchronous call with a Time Limiter instead guarantees the caller gets a result or an error within a bounded window.

### What Time Limiter Provides

- A guaranteed bounded window for every asynchronous call
- Protection against a caller waiting indefinitely on a stuck future
- Predictable worst case latency for asynchronous operations
- A clear timeout error calling code can react to explicitly

---

## 3. Analogy: A Taxi Meter With A Fare Cap

Picture a taxi meter that stops the ride at a preset maximum fare where the passenger agreed to a cap before the trip ever started and the trip ends at that cap no matter how far the destination still is.

> 💡 **Analogy**
> 
> A taxi meter that stops the ride at a preset maximum fare has the passenger agree to a cap before the trip ever started. The trip ends at that cap no matter how far the destination still is from being reached. Time Limiter bounds an asynchronous call that same predetermined way.

![A taxi meter that stops the ride at a preset maximum fare where the passenger agreed to a cap before the trip ever started and the trip ends at that cap no matter how far the destination still is](../images/spring-boot-microservices-a-to-z-time-limiter/1788249790979-472039549.png)

---

## 4. Core Concepts

A few core ideas define exactly how Time Limiter behaves.

### 4.1 A Bounded Maximum Runtime

A timeout duration bounds an asynchronous operation's maximum runtime.

### 4.2 Exceptional Completion

Exceeding it completes the future exceptionally with a timeout error.

### 4.3 Optional Cancellation

The underlying task can optionally be cancelled on expiry.

![Core time limiter ideas including a timeout duration bounds an asynchronous operation's maximum runtime exceeding it completes the future exceptionally with a timeout error and the underlying task can optionally be cancelled on expiry](../images/spring-boot-microservices-a-to-z-time-limiter/1788249791565-621176585.png)

---

## 5. How It Works

The returned future is watched against the configured duration for the entire time it runs.

1. An asynchronous method wrapped with Time Limiter starts running
2. The returned future is monitored against the configured duration
3. A future completing in time returns its result normally
4. A future still pending at the deadline completes exceptionally instead

![Asynchronous method wrapped with time limiter starting running the returned future being monitored against the configured duration a future completing in time returning its result normally and a future still pending at the deadline completing exceptionally instead](../images/spring-boot-microservices-a-to-z-time-limiter/1788249792161-912736423.png)

---

## 6. Architecture & Components

Time Limiter wraps a CompletableFuture or similar asynchronous return type with a bounded watch.

- A configured timeout duration for the maximum allowed runtime
- A cancel running future setting controlling task cancellation behavior
- A fallback method invoked when the timeout is reached
- Integration with an executor supplying the underlying asynchronous task

| Asynchronous Call Bound | Tradeoff |
|---|---|
| Leaving an asynchronous call with no bound on its completion time | Lets a caller wait indefinitely on a future that never completes |
| Wrapping the asynchronous call with a Time Limiter instead | Guarantees the caller gets a result or an error within a bounded window |

---

## 7. Setup & Configuration

A named Time Limiter configuration sets the timeout duration for an asynchronous operation.

**yaml**

```yaml
resilience4j:
  timelimiter:
    instances:
      reportGeneration:
        timeout-duration: 30s
        cancel-running-future: true
```

This exact configuration bounds report generation to thirty seconds and cancels the underlying task if that duration is exceeded.

---

## 8. Basic Implementation

The TimeLimiter annotation applies the named configuration to an asynchronous method.

**java**

```java
@TimeLimiter(name = "reportGeneration", fallbackMethod = "reportFallback")
public CompletableFuture<Report> generateReportAsync(String reportId) {
    return CompletableFuture.supplyAsync(() -> reportingEngine.generate(reportId));
}

public CompletableFuture<Report> reportFallback(String reportId, Throwable t) {
    return CompletableFuture.completedFuture(Report.deferred(reportId));
}
```

This exact method bounds report generation to the configured thirty second timeout and falls back to a deferred report on expiry.

---

## 9. Advanced Concepts

Choosing no bound versus a Time Limiter dramatically affects whether a stuck asynchronous call can hang a caller forever.

### 9.1 No Bound On Completion Time

Leaving an asynchronous call with no bound on its completion time lets a caller wait indefinitely on a future that never completes.

### 9.2 A Time Limiter Wrapper

Wrapping the asynchronous call with a Time Limiter instead guarantees the caller gets a result or an error within a bounded window.

![Leaving an asynchronous call with no bound on its completion time letting a caller wait indefinitely on a future that never completes compared to wrapping the asynchronous call with a time limiter instead guaranteeing the caller gets a result or an error within a bounded window](../images/spring-boot-microservices-a-to-z-time-limiter/1788249792762-743894790.png)

---

## 10. Practical / Real-World Usage

An async report job occasionally hanging on a large dataset shows exactly why Time Limiter matters for asynchronous work.

- An async report generation job occasionally hangs on a large dataset
- Its future is wrapped with a Time Limiter set to thirty seconds
- The caller receives a timeout error instead of waiting forever
- The calling service stays responsive even during a hung report job

![Async report generation job occasionally hanging on a large dataset with its future wrapped with a time limiter set to thirty seconds so the caller receives a timeout error instead of waiting forever](../images/spring-boot-microservices-a-to-z-time-limiter/1788249793327-358219272.png)

---

## 11. Error Handling & Troubleshooting

Most Time Limiter issues trace back to a duration mismatched with real asynchronous task behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| Legitimate slow asynchronous tasks fail too often | The configured timeout is shorter than typical completion time | Widen the timeout to match observed normal task duration |
| A hung task keeps consuming resources after timeout | Cancel running future was disabled in the configuration | Enable cancel running future so the task stops |
| Timeout exceptions are not handled gracefully | No fallback method was defined for the asynchronous call | Add a fallback method returning a useful degraded result |
| Time Limiter has no effect on a blocking call | It was applied to a synchronous method instead of one returning a future | Convert the call to return a future or use a plain timeout mechanism instead |

> **Note**
> 
> Time Limiter only protects a caller when its configured duration reflects real observed task completion time rather than an arbitrary guess.

---

## 12. Testing Performance & Security

### Testing

Simulate a slow asynchronous task and verify Time Limiter cancels it and returns a fallback at the configured duration.

### Performance

Bounding asynchronous call duration keeps worst case latency predictable for capacity planning purposes.

### Security

Cancelling a stuck asynchronous task on timeout prevents it from consuming resources indefinitely during an incident.

---

## 13. Best Practices

- Set timeout durations based on real observed task completion time
- Enable cancel running future so timed out tasks stop consuming resources
- Pair Time Limiter with a fallback that provides a useful degraded result
- Apply Time Limiter specifically to methods returning a future
- Test timeout behavior against simulated hung asynchronous tasks

### Key Takeaway

1. Time Limiter bounds the maximum runtime of an asynchronous call
2. It completes a stuck future exceptionally instead of leaving callers waiting forever
3. Cancelling the underlying task on expiry frees up resources
4. It is the asynchronous counterpart to the timeout covered earlier for blocking calls

