# Retry

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-retry-m21

*Retry in Kafka listener processing means trying a failed record again using Kafka specific retry mechanics rather than the generic retry concepts from an earlier module.*

![KafkaListener processing can fail with retry here meaning trying a failed record again through Kafka specific retry mechanics rather than generic ones](../images/spring-boot-microservices-a-to-z-retry-m21/1788155235274-180945837.png)

---

## 1. What is Retry in Kafka?

Retry in this Kafka context means reattempting a listener method after it throws an exception while processing a record.

A common error handler drives these attempts consulting a configured backoff policy between each try.

A max attempts setting bounds exactly how long retrying continues before giving up on a record.

> 💡 **Definition**
> 
> Retry in Kafka listener processing is the mechanism by which a failed record is redelivered to the same listener again following a configured backoff policy up to a bounded number of attempts.

---

## 2. Why Retry Matters

Many processing failures are transient caused by a brief network blip or a temporarily struggling dependency.

Retrying automatically recovers from those transient failures without any manual intervention or lost records.

### What Retry Provides

- Automatic recovery from transient processing failures
- A configurable backoff policy between attempts
- A bounded max attempts setting preventing infinite retrying
- A clear handoff point once retrying is exhausted

---

## 3. Analogy: A Delivery Driver Knocking Again

Picture a delivery driver knocking again after no answer waiting a bit longer between each attempt and eventually giving up and returning the parcel.

> 💡 **Analogy**
> 
> A delivery driver knocking again after no answer gives the household another chance to respond. Waiting a bit longer between each attempt avoids wasting effort too quickly. Eventually giving up and returning the parcel mirrors exactly what happens once a listener exhausts its retries.

![A delivery driver knocking again after no answer waiting a bit longer between each attempt and eventually giving up and returning the parcel](../images/spring-boot-microservices-a-to-z-retry-m21/1788155235820-809835550.png)

---

## 4. Core Concepts

A few core ideas define exactly how Kafka retry behaves.

### 4.1 Error Handler Drives Attempts

A configured error handler drives every retry attempt on behalf of a listener.

### 4.2 Backoff Policy Controls Wait Time

A backoff policy controls exactly how long to wait between each successive attempt.

### 4.3 Max Attempts Bounds Retrying

A max attempts setting bounds exactly how long retrying continues before a record is considered exhausted.

![Core Kafka retry ideas including RetryTemplate or error handler driving attempts backoff policy controlling wait time between tries and max attempts bounding how long retrying continues](../images/spring-boot-microservices-a-to-z-retry-m21/1788155236370-800239704.png)

---

## 5. How It Works

An error handler intercepts every thrown exception and decides exactly what happens next.

1. A listener method throws an exception
2. An error handler catches it and consults the policy
3. The record is redelivered after the configured backoff
4. After max attempts the record is routed elsewhere

![Listener method throwing an exception with error handler catching it and consulting the policy record redelivered after the configured backoff and after max attempts record routed elsewhere](../images/spring-boot-microservices-a-to-z-retry-m21/1788155236937-673462234.png)

---

## 6. Architecture & Components

Retry sits directly inside the listener error handling layer.

- DefaultErrorHandler as the standard component driving retries
- BackOff policy as the pluggable wait time strategy
- Max attempts setting as the bound on total retry attempts
- Recoverer as what handles a fully exhausted record

| Backoff Style | Behavior |
|---|---|
| Fixed backoff | Waits the same duration every time giving simple predictable spacing |
| Exponential backoff | Grows the delay each attempt reducing pressure on a struggling dependency |

---

## 7. Setup & Configuration

A DefaultErrorHandler bean configures both the backoff policy and max attempts together.

**java**

```java
@Bean
public DefaultErrorHandler defaultErrorHandler() { ExponentialBackOff backOff = new ExponentialBackOff(1000L, 2.0); backOff.setMaxAttempts(5); return new DefaultErrorHandler(backOff);
}
```

This exact bean retries a failing record up to five times with an exponentially growing delay between attempts.

---

## 8. Basic Implementation

A listener method needs no special code to participate in this retry behavior.

**java**

```java
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { pricingClient.fetchCurrentPrice(message.getOrderId());
}
```

This exact listener automatically benefits from the configured error handler's retry behavior whenever an exception is thrown.

---

## 9. Advanced Concepts

Choosing between fixed and exponential backoff depends on exactly how a downstream dependency behaves under pressure.

### 9.1 Fixed Backoff

Fixed backoff waits the same duration every time giving simple predictable spacing between attempts.

### 9.2 Exponential Backoff

Exponential backoff instead grows the delay each attempt reducing pressure on a struggling dependency over time.

![Fixed backoff waiting the same every time giving simple predictable spacing between attempts compared to exponential backoff instead with growing delay reducing pressure on a struggling dependency](../images/spring-boot-microservices-a-to-z-retry-m21/1788155237520-586981412.png)

---

## 10. Practical / Real-World Usage

The inventory service calling a flaky pricing api shows exactly where retry proves valuable.

- The inventory service calls a flaky pricing api
- A listener error handler retries with backoff
- Most transient failures recover within a few attempts
- Only broken records reach the exhausted state

![Inventory service calling a flaky pricing api with listener error handler retrying with backoff so most transient failures recover within a few attempts](../images/spring-boot-microservices-a-to-z-retry-m21/1788155238070-594293908.png)

---

## 11. Error Handling & Troubleshooting

Most retry related issues trace back to a misconfigured backoff or an error handler missing entirely.

| Problem | Likely Cause | Fix |
|---|---|---|
| A permanently broken record blocks the whole partition | No max attempts bound configured on the error handler | Configure a bounded max attempts value explicitly |
| Retries happen far too quickly overwhelming a struggling dependency | Fixed backoff with too short an interval | Switch to exponential backoff instead |
| A listener never retries at all | No DefaultErrorHandler bean registered | Register a DefaultErrorHandler bean with the desired policy |
| Exhausted records silently disappear | No recoverer configured for exhausted attempts | Configure a recoverer such as routing to a dead letter destination |

> **Note**
> 
> Retry without a bounded max attempts can leave a permanently broken record blocking its partition indefinitely.

---

## 12. Testing Performance & Security

### Testing

Verify a listener's actual retry count and eventual outcome against a deliberately failing dependency.

### Performance

Excessive retry attempts against a struggling dependency can worsen its condition rather than helping recovery.

### Security

Retry itself introduces no new security surface beyond the standard listener processing elsewhere in this module.

---

## 13. Best Practices

- Always configure a bounded max attempts value
- Prefer exponential backoff for dependencies sensitive to load
- Always pair retry with a recoverer for exhausted records
- Distinguish transient failures from permanent ones before retrying
- Monitor retry rates as a signal of dependency health

### Key Takeaway

1. Retry redelivers a failed record to the same listener again
2. A backoff policy controls the wait time between attempts
3. Max attempts bounds how long retrying continues
4. A recoverer handles what happens once retrying is exhausted

