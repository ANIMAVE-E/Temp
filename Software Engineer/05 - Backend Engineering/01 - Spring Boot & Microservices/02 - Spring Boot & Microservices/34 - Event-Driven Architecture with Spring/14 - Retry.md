# Retry

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-retry-m34

*Retry is the mechanism that gives a failed message a fresh attempt instead of treating every failure as final.*

![A consumer processing an event that fails then waiting a backoff interval before trying again until the event is processed successfully](../images/spring-boot-microservices-a-to-z-retry-m34/1788431822257-303563684.png)

---

## 1. What is Retry?

Retry is a controlled second attempt at processing a message after the first attempt threw an exception.

A retry does not change the message. It only changes how many times the consumer is willing to try handling it.

A well built retry mechanism separates a temporary glitch from a permanent failure that retrying can never fix.

> 💡 **Definition**
> 
> Retry is a controlled second attempt at processing a message after the first attempt fails. It waits for a chosen interval between attempts and stops after a maximum number of tries. A temporary glitch often succeeds on a later attempt while a permanent failure never will.

---

## 2. Why Retry Matters

Networks drop connections databases briefly lock rows and downstream services occasionally return a five hundred error for no lasting reason.

Without retry every one of these ordinary blips would fail a message permanently even though the exact same call would succeed a second later.

### What Retry Prevents

- A single dropped connection sending a healthy message straight to the dead letter queue
- A brief downstream outage failing every message that happened to arrive during it
- Manual replay work for failures that would have resolved on their own
- Alert fatigue from transient errors that do not need a human response

---

## 3. Analogy: A Dropped Phone Call

A caller dials a number and the call drops before anyone answers. The caller waits a moment and dials again instead of giving up.

> 💡 **Analogy**
> 
> A caller dials a number and the call drops before it connects. Giving up after one dropped call would be strange when the line is usually fine. The caller waits a short moment and dials again and the second attempt usually connects. Retry gives a failed message the exact same second chance.

![A caller dialing a number that fails to connect then waiting a moment and dialing again until the call connects](../images/spring-boot-microservices-a-to-z-retry-m34/1788431824305-140377499.png)

---

## 4. Core Concepts

A retry policy is built from three settings that together decide how forgiving the consumer is.

### 4.1 Max Attempts

Max attempts caps how many times a single message gets retried before it is treated as a permanent failure.

### 4.2 Backoff Interval

The backoff interval is the wait time between attempts. It gives a transient problem time to clear before the next try.

### 4.3 Retryable Versus Non Retryable Exceptions

A retryable exception such as a timeout deserves another attempt. A non retryable exception such as a validation failure will fail identically every single time.

![A retry policy made of max attempts backoff interval and a check for retryable exceptions that either attempts again or fails immediately](../images/spring-boot-microservices-a-to-z-retry-m34/1788431825239-661145899.png)

---

## 5. How It Works

Each failed attempt moves the message one step closer to either success or the dead letter queue.

1. The consumer attempts to process the message and the attempt fails
2. The retry mechanism checks whether the exception is retryable and whether attempts remain
3. The consumer waits for the backoff interval and tries the message again
4. Attempts continue until the message succeeds or the maximum attempt count is exhausted

![Three failed attempts each followed by a wait before the next attempt with a successful attempt moving on and an exhausted set of attempts routing to a dead letter queue](../images/spring-boot-microservices-a-to-z-retry-m34/1788431826557-46098054.png)

---

## 6. Architecture & Components

Spring exposes retry through two related but separate mechanisms depending on where the failure happens.

- DefaultErrorHandler on a Kafka listener container for message level retry
- A BackOff implementation such as FixedBackOff or ExponentialBackOffWithMaxRetries
- The Retryable annotation from Spring Retry for method level retry outside messaging
- A retry listener hook that can log or record metrics on each retry attempt

| Component | Role |
|---|---|
| DefaultErrorHandler | Wraps a Kafka listener and drives retries on a thrown exception |
| BackOff implementation | Decides how long to wait before each retry attempt |
| Retryable annotation | Adds retry behaviour to a plain method call outside messaging |

---

## 7. Setup & Configuration

A Kafka listener container factory can be configured with a DefaultErrorHandler and a backoff policy.

**java**

```java
@Bean
public DefaultErrorHandler errorHandler() {
    ExponentialBackOff backOff = new ExponentialBackOff(1000L, 2.0);
    backOff.setMaxInterval(10000L);
    backOff.setMaxElapsedTime(30000L);
    return new DefaultErrorHandler(backOff);
}
```

This exact bean starts at a one second wait and doubles it on each attempt up to a ten second ceiling.

---

## 8. Basic Implementation

The listener code itself needs no retry logic at all once the error handler is registered on its container factory.

**java**

```java
@KafkaListener(topics = "order-events", containerFactory = "retryableContainerFactory")
public void onOrderEvent(OrderEvent event) {
    shippingClient.createShipment(event.getOrderId());
}
```

A thrown exception from createShipment triggers the configured backoff and retry sequence automatically.

---

## 9. Advanced Concepts

A fixed backoff interval works for simple cases but exponential backoff with jitter handles overload far better.

### 9.1 Exponential Backoff With Jitter

Jitter adds a small random offset to each wait interval so many consumers retrying the same downstream service do not all hit it at the exact same instant.

### 9.2 Classifying Exceptions

addNotRetryableExceptions on the error handler tells Spring to send a message straight to failure handling instead of wasting attempts on an error that will never change.

**java**

```java
errorHandler.addNotRetryableExceptions(IllegalArgumentException.class);
```

![A sequence of retry attempts where the wait interval grows from one second to two seconds to four seconds plus jitter before a final attempt](../images/spring-boot-microservices-a-to-z-retry-m34/1788431827553-116473287.png)

---

## 10. Practical / Real-World Usage

An order consumer calling a shipping service shows retry solving a real transient failure.

- The order consumer calls the shipping service to create a shipment
- The shipping service returns a five hundred error during a brief deployment
- Retry waits and calls the shipping service again a few seconds later
- The second call succeeds once the shipping service deployment finishes

![An order consumer calling a shipping service that returns a timeout or server error then retrying and eventually creating the shipment successfully](../images/spring-boot-microservices-a-to-z-retry-m34/1788431828455-460708069.png)

---

## 11. Error Handling & Troubleshooting

Retry configuration mistakes usually show up as either wasted attempts on hopeless errors or messages stuck in an endless retry loop.

| Problem | Likely Cause | Fix |
|---|---|---|
| Message retried forever with no dead letter | No maximum attempt count or elapsed time is configured | Set a maximum attempt count or max elapsed time on the backoff |
| Validation errors get retried needlessly | The exception was not marked non retryable | Add the exception type to addNotRetryableExceptions |
| Retries overwhelm a recovering downstream service | No jitter and a short fixed interval between attempts | Switch to exponential backoff with jitter |
| Retry delays block other partitions from processing | A blocking retry runs on the same consumer thread as normal processing | Use a non blocking retry setup or a separate retry topic |

> **Note**
> 
> A retry without a maximum attempt count is not a safety net. It is a slow way to hide a permanent failure.

---

## 12. Testing Performance & Security

### Testing

Force a downstream call to fail a fixed number of times in a test and confirm the consumer eventually succeeds within the configured attempt count.

### Performance

A blocking retry ties up a consumer thread for the entire backoff wait so size thread pools with worst case retry duration in mind.

### Security

Retrying a call that carries sensitive data should never log the payload on every failed attempt.

---

## 13. Best Practices

- Set a maximum attempt count or a maximum elapsed time on every retry policy
- Classify exceptions explicitly instead of retrying every failure the same way
- Prefer exponential backoff with jitter over a short fixed interval
- Route exhausted retries to a dead letter queue instead of dropping them silently
- Log each retry attempt with enough context to diagnose the root cause later

### Key Takeaway

1. Retry gives a failed message a controlled second chance instead of failing it outright
2. Max attempts and backoff interval together define how forgiving a retry policy is
3. Only retryable exceptions deserve another attempt
4. Exhausted retries should hand off to a dead letter queue rather than vanish

