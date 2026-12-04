# Retry

*Spring Boot & Microservices › Spring Cloud Stream*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-35-spring-cloud-stream/spring-boot-microservices-a-to-z-retry-m35

*Retry gives a message that failed for a temporary reason another chance to succeed before it gets routed to a dead letter destination.*

![A processing failure moving through three retry attempts with increasing backoff before either success or being sent to a dead letter destination](../images/spring-boot-microservices-a-to-z-retry-m35/1788500051564-225976396.png)

---

## 1. What is Retry?

Retry is the binder feature that automatically reprocesses a failed message a bounded number of times before giving up.

Each retry waits a configurable backoff interval that typically grows longer with each successive attempt.

Once the configured maximum attempts is reached the message is handed off to whatever failure path is configured such as a dead letter destination.

> 💡 **Definition**
> 
> Retry is the mechanism where a consumer or function that throws an exception is automatically invoked again with the same message after a backoff delay. It repeats up to a configured max-attempts count. Once attempts are exhausted the message moves to its configured failure path instead of retrying forever.

---

## 2. Why Retry Matters

Many real failures such as a brief network blip or a momentarily overloaded downstream service resolve themselves within seconds.

Without retry a single transient failure would immediately route a perfectly recoverable message straight to a dead letter destination or fail the whole batch.

### What Retry Improves

- Automatic recovery from short lived transient failures with no manual intervention
- Fewer messages reaching dead letter destinations unnecessarily
- Backoff spacing that avoids hammering an already struggling downstream dependency
- Consistent retry behavior applied uniformly instead of scattered try catch loops

---

## 3. Analogy: The Persistent Visitor

A visitor knocks once and waits. Getting no answer they knock again after a longer pause before finally leaving a note.

> 💡 **Analogy**
> 
> A visitor does not walk away the instant nobody answers the first knock. They wait a moment and knock again giving the household more time to respond. Only after several attempts do they give up and leave a note. Retry behaves the same way giving a struggling dependency time to recover before finally giving up.

![A visitor knocking once waiting then knocking again after a longer wait before leaving a note after repeated attempts](../images/spring-boot-microservices-a-to-z-retry-m35/1788500052491-221869778.png)

---

## 4. Core Concepts

A retry policy is defined by how many attempts it allows and how long it waits between them.

### 4.1 Max Attempts

The max-attempts property bounds how many total tries a message gets including the original attempt before retry gives up.

### 4.2 Backoff Timing

Backoff configuration controls the delay between attempts and commonly increases exponentially to avoid overwhelming a recovering dependency.

![A retry policy split into max attempts count bounding total tries and backoff timing producing an exponentially increasing delay](../images/spring-boot-microservices-a-to-z-retry-m35/1788500053192-735748022.png)

---

## 5. How It Works

A failed message cycles through the same retry loop until it succeeds or attempts run out.

1. A message fails processing and the binder checks remaining retry attempts
2. If attempts remain the binder waits for the configured backoff interval
3. The same message is reprocessed by the same consumer or function
4. Once max attempts is reached the message routes to its configured failure path instead of retrying again

![A message failing checking remaining attempts waiting for backoff and reprocessing in a loop until attempts are exhausted and the message is routed to its failure path](../images/spring-boot-microservices-a-to-z-retry-m35/1788500053927-854721590.png)

---

## 6. Architecture & Components

Retry configuration lives entirely under the consumer binding's properties.

- The max-attempts property setting the total number of tries
- Backoff initial-interval and multiplier properties controlling delay growth
- A default retryable exception classification that can be customized per binding
- The failure path a message follows once retries are exhausted

| Property | Purpose |
|---|---|
| max-attempts | Total number of processing attempts including the first |
| back-off-initial-interval | Delay before the first retry attempt |
| back-off-multiplier | Growth factor applied to the delay on each subsequent retry |

---

## 7. Setup & Configuration

Retry properties are set per consumer binding alongside destination and group.

**yaml**

```yaml
spring:
  cloud:
    stream:
      bindings:
        reserveStock-in-0:
          destination: orders
          group: inventory-service
          consumer:
            max-attempts: 4
            back-off-initial-interval: 1000
            back-off-multiplier: 2.0
```

This configuration means up to four total attempts with the delay doubling after each failed try.

---

## 8. Basic Implementation

The Consumer bean needs no retry aware code since the binder applies retry transparently around it.

**java**

```java
@Bean
public Consumer<OrderEvent> reserveStock() {
    return order -> inventoryService.reserve(order.getOrderId(), order.getItems());
}
```

If inventoryService throws a transient exception the same bean simply gets invoked again automatically per the configured retry policy.

---

## 9. Advanced Concepts

Not every exception deserves a retry and classification lets a binding retry only the failures worth retrying.

### 9.1 Retryable Versus Non Retryable Exceptions

A validation exception caused by malformed data will fail identically on every retry while a network timeout might succeed on a later attempt so distinguishing between them avoids wasted retries.

### 9.2 Custom Retry Template

A custom RetryTemplate bean can express more advanced policies such as retrying only specific exception types or applying a custom backoff strategy.

![A transient failure likely to succeed on retry contrasted with a permanent failure that wastes time retrying both feeding into exception classification](../images/spring-boot-microservices-a-to-z-retry-m35/1788500054629-528706775.png)

---

## 10. Practical / Real-World Usage

A database timeout during stock reservation shows retry recovering automatically from a brief outage.

- The reserveStock consumer calls the database and the connection times out
- The binder waits one second and retries the same message
- The database is still recovering so the binder waits two seconds and retries again
- The database has recovered by the third attempt and the call succeeds

![A reserveStock consumer hitting a database timeout retrying after one second then two seconds until the database recovers and the call succeeds](../images/spring-boot-microservices-a-to-z-retry-m35/1788500055414-898444025.png)

---

## 11. Error Handling & Troubleshooting

Retry misconfiguration usually shows up as either far too many retries or none at all.

| Problem | Likely Cause | Fix |
|---|---|---|
| A message retries only once before failing permanently | max-attempts is left at its low default value | Increase max-attempts to match how transient the expected failures are |
| Retries hammer a struggling dependency without any delay | Backoff properties were left unset or set too low | Set back-off-initial-interval and a reasonable multiplier |
| A permanently invalid message keeps retrying uselessly | No exception classification distinguishes retryable from non retryable failures | Configure retryable exception classification to skip retry for validation errors |
| Retries seem to run but nothing improves | The underlying dependency is fully down not transiently failing | Confirm the dependency's health separately from retry configuration |

> **Note**
> 
> Retry alone does not solve a fully down dependency. It only helps when a later attempt has a realistic chance of succeeding.

---

## 12. Testing Performance & Security

### Testing

Simulate a transient failure that succeeds on a later attempt in a test and assert the message eventually processes successfully.

### Performance

Aggressive retry settings without backoff can amplify load on a struggling dependency making an outage worse rather than better.

### Security

Avoid retrying operations with side effects that are not idempotent since a retry could duplicate an action such as a charge.

---

## 13. Best Practices

- Set max-attempts based on how long a typical transient failure tends to last
- Always configure backoff rather than retrying immediately with no delay
- Classify exceptions so permanently invalid messages skip retry and go straight to dead lettering
- Ensure consumer logic is idempotent before relying on retry for at least once semantics
- Monitor retry counts to catch a dependency that is failing more often than expected

### Key Takeaway

1. Retry automatically reprocesses a failed message up to a bounded number of attempts
2. Backoff spacing between attempts protects a recovering dependency from added load
3. Exception classification keeps permanently invalid messages from wasting retry attempts
4. Idempotent consumer logic is what makes retry safe under at least once delivery

