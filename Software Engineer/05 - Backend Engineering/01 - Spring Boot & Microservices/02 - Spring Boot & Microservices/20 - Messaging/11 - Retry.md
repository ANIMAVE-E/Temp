# Retry

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-retry

*Retry gives a failed message another chance to succeed rather than giving up after one negative acknowledgment pacing repeated attempts through a backoff strategy.*

![A negative acknowledgment received with retry attempted instead of giving up paced by a backoff strategy](../images/spring-boot-microservices-a-to-z-retry/1788113018399-621896628.png)

---

## 1. What is Retry?

Retry is the practice of attempting to process a message again after a negative acknowledgment rather than giving up immediately.

A backoff strategy typically paces these attempts using immediate retry a fixed delay or exponential backoff to avoid hammering a downstream dependency that is already struggling.

A maximum retry limit is essential since a permanently broken message would otherwise loop forever without one.

What happens once that retry limit is exhausted is covered fully in the dead letter queue topic right after this one.

> 💡 **Definition**
> 
> Retry is attempting to reprocess a message again after a failure using a backoff strategy and a maximum limit rather than giving up immediately.

---

## 2. Why Retry Matters

Many failures are temporary such as a downstream service being briefly unavailable rather than a permanent problem with the message itself.

Retry gives those transient failures a real chance to succeed once the underlying condition recovers.

### What Retry Provides

- Resilience against transient failures like a temporary downstream outage
- A backoff strategy avoiding overwhelming a dependency that is already struggling
- A maximum limit preventing a permanently broken message from looping forever
- The foundation for the dead letter queue covered in the very next topic

---

## 3. Analogy: A Courier Trying Again Later

Think of retry like a courier who does not give up after no one answers the door on the first attempt trying again later with increasing gaps between attempts before eventually stopping after a reasonable number of tries.

> 💡 **Analogy**
> 
> A courier giving up after exactly one failed attempt would fail unnecessarily whenever someone was simply out briefly. Trying again later with sensible spacing between attempts gives a reasonable chance of success. Retry plays that exact same patient role for a failed message.

![A courier getting no answer at the door trying again later with increasing gaps and stopping after a reasonable number of attempts](../images/spring-boot-microservices-a-to-z-retry/1788113018965-254753488.png)

---

## 4. Core Concepts

A few core ideas define exactly how retry should behave.

### 4.1 Backoff Strategy

A backoff strategy spaces out retry attempts avoiding hammering a struggling downstream dependency with rapid repeated attempts.

### 4.2 Max Retry Limit

A maximum retry limit prevents a permanently broken message from looping through retries forever.

### 4.3 Retryable Versus Permanent Failures

Distinguishing a retryable transient failure from a permanent one that retry can never fix matters for choosing sensible retry behavior.

![Core retry ideas including backoff strategy avoiding hammering a struggling dependency max retry limit preventing an endless loop and retryable versus permanent failures](../images/spring-boot-microservices-a-to-z-retry/1788113019532-143662689.png)

---

## 5. How It Works

A failed message moves through a defined retry sequence before anything else happens to it.

1. A consumer's processing fails
2. A negative acknowledgment is sent
3. A retry is scheduled after a backoff delay
4. The retry count is checked against the configured maximum limit

![A consumer's processing failing with a negative acknowledgment sent scheduling a retry after a backoff delay checked against the configured limit](../images/spring-boot-microservices-a-to-z-retry/1788113020116-180474913.png)

---

## 6. Architecture & Components

Retry sits directly downstream of the acknowledgment mechanism.

- Message acknowledgement as the trigger for a retry attempt
- A backoff strategy such as exponential backoff configured on the broker or consumer
- Dead letter queue covered in the next topic as what happens once retries are exhausted
- Idempotency covered later in this module helping any retry avoid unintended side effects

| Failure Type | Should Retry |
|---|---|
| Transient like a temporary outage | Yes since it may succeed later |
| Permanent like a malformed message | No since it will never succeed |

---

## 7. Setup & Configuration

A retry policy typically configures backoff timing and a maximum attempt count.

**yaml**

```yaml
retry: max-attempts: 5 backoff: initial-interval: 1000 multiplier: 2.0
```

This configures up to five attempts with an exponentially increasing delay between each one avoiding rapid repeated hammering of a struggling dependency.

---

## 8. Basic Implementation

A consumer's own exception handling determines whether a given failure is treated as retryable.

**java**

```java
public void onOrderPlaced(OrderPlacedMessage message, Acknowledgment ack) { try { paymentGateway.charge(message.getOrderId()); ack.acknowledge(); } catch (TransientGatewayException ex) { ack.negativeAcknowledge(); }
}
```

This catches specifically a transient exception type and sends a negative acknowledgment which the retry policy then acts on.

---

## 9. Advanced Concepts

Distinguishing retryable from permanent failures directly determines whether retry is worthwhile.

### 9.1 Transient Failures Benefit

A transient failure such as a temporarily unavailable downstream service benefits from retry once that dependency recovers.

### 9.2 Permanent Failures Never Benefit

A permanent failure such as a malformed message will never succeed no matter how many times it is retried making continued retry pointless for that specific case.

![A transient failure benefiting from retry once the dependency recovers compared to a permanent failure where retry will never help](../images/spring-boot-microservices-a-to-z-retry/1788113020699-431188749.png)

---

## 10. Practical / Real-World Usage

A temporarily down payment gateway shows exactly why retry delivers value for a transient failure.

- The payment gateway becomes temporarily unavailable
- Exponential backoff retries the failed call automatically
- Each retry attempt spaces out further to avoid hammering the recovering gateway
- The call eventually succeeds once the gateway recovers

![A payment gateway temporarily down with exponential backoff retrying the call and succeeding once the gateway recovers](../images/spring-boot-microservices-a-to-z-retry/1788113021262-381837622.png)

---

## 11. Error Handling & Troubleshooting

Most retry related problems come from misclassifying a failure type or a poorly tuned backoff strategy.

| Problem | Likely Cause | Fix |
|---|---|---|
| A permanently broken message retries endlessly | No maximum retry limit was configured | Set a max retry limit as shown in the setup section |
| Rapid retries overwhelm an already struggling dependency | No backoff strategy paces the attempts | Configure exponential backoff as shown in the setup section |
| A transient failure gets treated as permanent | The exception handling did not distinguish retryable from permanent failures | Explicitly catch and retry only transient exception types |
| Retries succeed but leave duplicate side effects behind | The retried operation was not designed to be safely repeatable | Apply idempotency as covered fully in a later dedicated topic |

> **Note**
> 
> Only retry failures that are transient. Retrying a permanent failure such as a malformed message wastes resources without any chance of success.

---

## 12. Testing Performance & Security

### Testing

Simulate both transient and permanent failures to verify retry behaves correctly for each and that the maximum limit is respected.

### Performance

A well tuned backoff strategy protects a downstream dependency from being overwhelmed by rapid repeated retries during an outage.

### Security

Retry logic should avoid logging sensitive payload data repeatedly across multiple attempts elsewhere in this course.

---

## 13. Best Practices

- Always configure a maximum retry limit to prevent an endless loop
- Use a backoff strategy such as exponential backoff to avoid hammering a struggling dependency
- Distinguish retryable transient failures from permanent ones explicitly
- Design retried operations to be safely repeatable through idempotency covered later this module
- Monitor retry rates to catch a growing downstream problem early

### Key Takeaway

1. Retry gives a failed message another chance to succeed
2. A backoff strategy and maximum limit keep retry behavior safe and bounded
3. Only transient failures benefit from retry unlike permanent ones
4. It sets up the dead letter queue covered in the very next topic

