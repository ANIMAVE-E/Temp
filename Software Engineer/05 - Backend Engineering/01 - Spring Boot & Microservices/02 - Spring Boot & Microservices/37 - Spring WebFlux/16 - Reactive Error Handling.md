# Reactive Error Handling

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-reactive-error-handling

*Reactive error handling uses dedicated operators to catch and recover from an error signal since a reactive pipeline cannot use a plain try catch block.*

![A pipeline step throwing an error signal that propagates downstream either recovering gracefully through an error operator or propagating to the subscriber](../images/spring-boot-microservices-a-to-z-reactive-error-handling/1788503526659-692737794.png)

---

## 1. What is Reactive Error Handling?

Reactive error handling is the set of Reactor operators that intercept an error signal flowing through a Mono or Flux pipeline.

A traditional try catch block cannot catch an error that occurs asynchronously later since the surrounding code has already returned by then.

Operators like onErrorResume and onErrorReturn instead sit inside the pipeline itself intercepting the error signal wherever it appears.

> 💡 **Definition**
> 
> Reactive error handling means placing dedicated operators inside a Mono or Flux chain to intercept an error signal and decide how the pipeline should recover. Because reactive execution is asynchronous a surrounding try catch block cannot catch an error emitted later in the pipeline. Operators such as onErrorResume onErrorReturn and onErrorContinue provide equivalent recovery logic reactively.

---

## 2. Why Reactive Error Handling Matters

An unhandled error in a reactive pipeline terminates that pipeline entirely and propagates all the way to the subscriber.

Without deliberate recovery logic a single failed downstream call can turn into a full request failure that a fallback could have avoided.

### What Deliberate Error Handling Enables

- Graceful degradation instead of a full request failure when one dependency fails
- Consistent recovery logic applied at exactly the point an error can occur
- Automatic retry of transient failures without manual loop logic
- Clear visibility into failures through logging operators placed alongside recovery

---

## 3. Analogy: The Airline Pilot

An airline pilot follows a prepared checklist the moment a warning light appears. That checklist leads to a safe landing instead of panic.

> 💡 **Analogy**
> 
> An airline pilot does not improvise when a warning light appears mid flight. A prepared checklist tells them exactly what to check and what to do leading calmly to a safe landing. Reactive error handling gives a pipeline that same preparation. A specific operator is already in place for exactly the failure that might occur reacting calmly instead of crashing the whole request.

![An airline pilot following a prepared checklist when a warning light appears leading to a safe landing instead of panic](../images/spring-boot-microservices-a-to-z-reactive-error-handling/1788503527773-998072460.png)

---

## 4. Core Concepts

Reactor offers several distinct recovery strategies depending on exactly how a pipeline should respond to failure.

### 4.1 Fallback Value Or Publisher

onErrorReturn supplies a static fallback value while onErrorResume switches to an entirely alternate Publisher when the primary source fails.

### 4.2 Skipping Bad Items

onErrorContinue skips just the item that caused the error within a Flux letting the rest of the stream keep processing.

![A recovery strategy split between onErrorReturn supplying a static fallback onErrorResume switching to an alternate publisher and onErrorContinue skipping the bad item all letting the pipeline continue successfully](../images/spring-boot-microservices-a-to-z-reactive-error-handling/1788503528447-820540859.png)

---

## 5. How It Works

An error signal travels downstream through the pipeline until it finds a handler or reaches the subscriber.

1. An upstream Publisher emits an error signal instead of a normal item
2. The Reactor runtime detects that signal
3. It looks for the nearest error handling operator downstream in the chain
4. A handler executes its recovery logic or the error propagates further toward the subscriber if none exists

![An upstream publisher erroring detected by Reactor looking for the nearest error operator and either executing recovery logic or propagating to the next subscriber](../images/spring-boot-microservices-a-to-z-reactive-error-handling/1788503529195-497933784.png)

---

## 6. Architecture & Components

A handful of operators cover the vast majority of reactive error handling needs.

- onErrorReturn for a simple static fallback value
- onErrorResume for switching to an alternate Publisher based on the error type
- onErrorContinue for skipping individual failed items in a Flux
- retry and retryWhen for automatically reattempting a failed operation

| Operator | Behavior |
|---|---|
| onErrorReturn | Emits a static fallback value then completes |
| onErrorResume | Switches to an alternate Publisher on error |
| retryWhen | Reattempts the original operation based on a policy |

---

## 7. Setup & Configuration

No special configuration is required beyond Reactor being available through the WebFlux starter.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

Every error handling operator used in application code comes directly from Reactor's core API with no extra setup needed.

---

## 8. Basic Implementation

onErrorResume provides a cached fallback when a live pricing call fails.

**java**

```java
public Mono<Price> getPrice(String sku) {
    return pricingClient.getLivePrice(sku)
        .onErrorResume(ex -> cacheService.getCachedPrice(sku));
}
```

onErrorReturn handles a simpler case where a plain default value is sufficient.

**java**

```java
public Mono<Integer> getInventoryCount(String sku) {
    return inventoryClient.getCount(sku)
        .onErrorReturn(0);
}
```

---

## 9. Advanced Concepts

Retry logic and logging operators add resilience and visibility on top of basic fallback handling.

### 9.1 Retry With Backoff

retryWhen configured with an exponential backoff policy reattempts a transient failure a bounded number of times before finally propagating the error.

### 9.2 Logging Without Interrupting The Pipeline

doOnError logs an error for observability purposes without altering the pipeline's outcome letting a later operator still handle the actual recovery.

![A transient downstream failure applying retryWhen with an exponential backoff policy either succeeding and completing normally or exhausting retries and propagating a final error](../images/spring-boot-microservices-a-to-z-reactive-error-handling/1788503529994-11284791.png)

---

## 10. Practical / Real-World Usage

A pricing service call shows onErrorResume keeping a response usable despite a downstream outage.

- A WebClient call to the pricing service is attempted
- The pricing service is temporarily unreachable
- onErrorResume falls back to a cached price instead of failing outright
- The response is still returned successfully with slightly degraded but usable data

![A WebClient call to a pricing service that is unreachable falling back through onErrorResume to a cached price returning a response with degraded but usable data](../images/spring-boot-microservices-a-to-z-reactive-error-handling/1788503530767-790717687.png)

---

## 11. Error Handling & Troubleshooting

Reactive error handling bugs usually come from a missing operator or one placed in the wrong position in the chain.

| Problem | Likely Cause | Fix |
|---|---|---|
| An error still propagates despite adding a handler | The error operator was placed upstream of where the failure occurs | Move the error operator downstream of the operation that can fail |
| A recovered pipeline silently hides real bugs | A broad onErrorResume swallows every exception type indiscriminately | Match recovery logic to specific exception types rather than catching everything blindly |
| Retries hammer a struggling dependency with no delay | retryWhen was configured without any backoff | Add exponential backoff to the retry policy |
| A logged error never surfaces because doOnError was expected to stop the pipeline | doOnError only observes the error and does not alter pipeline flow | Add an explicit recovery operator alongside doOnError if the pipeline should not fail |

> **Note**
> 
> A plain try catch block placed around reactive pipeline construction code never catches an error emitted asynchronously later. Error handling must live inside the pipeline itself as an operator.

---

## 12. Testing Performance & Security

### Testing

Use StepVerifier's expectError and verifyThenAssertThat methods to test both the failure and recovery paths of a pipeline explicitly.

### Performance

A fallback such as a cached value avoids repeatedly hitting a failing dependency keeping overall latency lower than retrying indefinitely.

### Security

Avoid leaking internal exception details into a fallback response returned to an external client.

---

## 13. Best Practices

- Place error handling operators as close as possible to the operation that can fail
- Match recovery logic to specific exception types rather than catching everything broadly
- Add backoff to any retry policy protecting a struggling dependency
- Combine doOnError for logging with an explicit recovery operator for actual handling
- Test both the success and failure paths of every reactive pipeline explicitly

### Key Takeaway

1. Reactive error handling uses operators inside the pipeline rather than a surrounding try catch block
2. onErrorReturn onErrorResume and onErrorContinue offer different levels of recovery granularity
3. retryWhen with backoff automatically reattempts transient failures safely
4. Well placed error handling turns a single dependency failure into graceful degradation instead of a full outage

