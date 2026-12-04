# Timeout

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-timeout

*Timeout is the first concrete tool bounding how long a call can wait so no call waits forever for a response that might never arrive regardless of what goes wrong on the other end.*

![Fault tolerance covered the overall goal of staying up while timeout is the first concrete tool bounding how long a call can wait since no call waits forever for a response that might never arrive](../images/spring-boot-microservices-a-to-z-timeout/1788243147090-254392460.png)

---

## 1. What is a Timeout?

A maximum duration is set for how long a call can take.

Exceeding that duration cancels the call and raises a timeout error.

Calling code can react to that error instead of hanging indefinitely.

> 💡 **Definition**
> 
> A timeout is a maximum duration bound on a call so exceeding it cancels the call and raises an error the calling code can react to instead of waiting indefinitely for a response.

---

## 2. Why Timeout Matters

Leaving a call with no timeout bound at all lets a single hanging dependency tie up threads indefinitely.

Setting an explicit timeout on every remote call instead guarantees every call either succeeds or fails within a bounded window.

### What Timeouts Provide

- A bounded window for every remote call regardless of outcome
- Protection against a single hanging dependency exhausting resources
- Predictable worst case latency for capacity planning
- A clear signal calling code can react to instead of an indefinite wait

---

## 3. Analogy: A Kitchen Timer

Picture a kitchen timer set before checking on food in the oven where the cook does not stand staring at the oven indefinitely and the timer rings and the cook moves on to the next step.

> 💡 **Analogy**
> 
> A kitchen timer set before checking on food in the oven has the cook not stand staring at the oven indefinitely. The timer rings and the cook moves on to the next step at a known point. A timeout bounds a remote call that same predictable way.

![A kitchen timer set before checking on food in the oven where the cook does not stand staring at the oven indefinitely and the timer rings and the cook moves on to the next step](../images/spring-boot-microservices-a-to-z-timeout/1788243147683-165250869.png)

---

## 4. Core Concepts

A few core ideas define exactly how a timeout behaves.

### 4.1 A Maximum Duration

A maximum duration is set for how long a call can take.

### 4.2 Cancellation On Expiry

Exceeding that duration cancels the call and raises a timeout error.

### 4.3 A Reactable Error

Calling code can react to that error instead of hanging indefinitely.

![Core timeout ideas including a maximum duration is set for how long a call can take exceeding that duration cancels the call and raises a timeout error and calling code can react to that error instead of hanging indefinitely](../images/spring-boot-microservices-a-to-z-timeout/1788243148249-764441688.png)

---

## 5. How It Works

A timer bound to each call decides whether it completes normally or gets cancelled.

1. A call starts with a timer bound to its configured timeout value
2. The call proceeds normally if a response arrives in time
3. The timer expiring instead cancels the call immediately
4. Calling code receives a timeout exception it can handle explicitly

![Call starting with a timer bound to its configured timeout value the call proceeding normally if a response arrives in time the timer expiring instead cancelling the call immediately and calling code receiving a timeout exception it can handle explicitly](../images/spring-boot-microservices-a-to-z-timeout/1788243148817-462288335.png)

---

## 6. Architecture & Components

Resilience4j implements timeout as a TimeLimiter module that wraps any call needing a bounded duration.

- A TimeLimiter configuration specifying the maximum duration
- An underlying asynchronous call the limiter wraps
- A cancellation signal fired when the duration is exceeded
- A timeout exception surfaced to calling code on expiry

| Timeout Configuration | Tradeoff |
|---|---|
| Leaving a call with no timeout bound at all | Lets a single hanging dependency tie up threads indefinitely |
| Setting an explicit timeout on every remote call instead | Guarantees every call either succeeds or fails within a bounded window |

---

## 7. Setup & Configuration

A TimeLimiter configuration bounds how long a call is allowed to run.

**yaml**

```yaml
resilience4j:
  timelimiter:
    instances:
      paymentService:
        timeout-duration: 2s
        cancel-running-future: true
```

This exact configuration cancels a payment service call after two seconds and cancels the underlying future as well.

---

## 8. Basic Implementation

The TimeLimiter annotation wraps a method call with the configured timeout bound.

**java**

```java
@TimeLimiter(name = "paymentService")
public CompletableFuture<PaymentResult> chargeAsync(Order order) {
    return CompletableFuture.supplyAsync(() -> paymentClient.charge(order));
}
```

This exact method cancels the payment call and raises a timeout exception if it exceeds the configured two second bound.

---

## 9. Advanced Concepts

Choosing no timeout versus an explicit bound dramatically affects how a single hanging dependency can impact a service.

### 9.1 No Timeout Bound

Leaving a call with no timeout bound at all lets a single hanging dependency tie up threads indefinitely.

### 9.2 An Explicit Timeout

Setting an explicit timeout on every remote call instead guarantees every call either succeeds or fails within a bounded window.

![Leaving a call with no timeout bound at all letting a single hanging dependency tie up threads indefinitely compared to setting an explicit timeout on every remote call instead guaranteeing every call either succeeds or fails within a bounded window](../images/spring-boot-microservices-a-to-z-timeout/1788243149398-983482636.png)

---

## 10. Practical / Real-World Usage

A payment call with a reasonable timeout shows exactly why bounding wait time protects checkout.

- A payment service call normally responds in under two hundred milliseconds
- A two second timeout is configured as a reasonable upper bound
- A hung payment instance fails fast instead of blocking checkout forever
- Customers see a clear error rather than an endless spinner

![Payment service call normally responding in under two hundred milliseconds with a two second timeout configured as a reasonable upper bound so a hung payment instance fails fast instead of blocking checkout forever](../images/spring-boot-microservices-a-to-z-timeout/1788243149948-604483258.png)

---

## 11. Error Handling & Troubleshooting

Most timeout issues trace back to a bound that does not match how the call really behaves.

| Problem | Likely Cause | Fix |
|---|---|---|
| Legitimate slow calls fail too often | The configured timeout is shorter than typical response time | Widen the timeout to match observed normal latency |
| A hanging dependency still blocks a thread for too long | No timeout was configured for that call at all | Add an explicit timeout bound to the call |
| Cancelled calls leave background work still running | The underlying future was not cancelled on timeout | Enable cancellation of the running future in the configuration |
| Timeout exceptions are not handled gracefully | Calling code never catches or maps the timeout exception | Add explicit handling that converts the exception into a useful response |

> **Note**
> 
> A timeout only protects a service when its bound reflects real call latency rather than an arbitrary guess that triggers on normal traffic.

---

## 12. Testing Performance & Security

### Testing

Simulate a slow dependency and verify the timeout cancels the call at the configured duration.

### Performance

A well tuned timeout keeps worst case latency predictable which matters for capacity planning under load.

### Security

Bounded call durations reduce the risk of resource exhaustion from a slow or deliberately delayed dependency.

---

## 13. Best Practices

- Set an explicit timeout on every remote call without exception
- Base timeout values on observed real world latency not guesses
- Enable cancellation of the underlying operation on timeout
- Handle timeout exceptions explicitly rather than letting them propagate raw
- Revisit timeout values as a dependency's performance characteristics change

### Key Takeaway

1. A timeout bounds how long a call can take before it is cancelled
2. It guarantees every call resolves within a predictable window
3. Timeout values should be based on real observed latency
4. It is the first building block the rest of this module's tools build on

