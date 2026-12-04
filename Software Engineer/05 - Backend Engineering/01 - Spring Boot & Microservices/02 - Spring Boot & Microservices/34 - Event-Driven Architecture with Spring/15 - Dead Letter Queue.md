# Dead Letter Queue

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-dead-letter-queue-m34

*A dead letter queue holds a message that failed processing so many times that retrying it again is no longer useful.*

![A consumer retrying a failed message until retries are exhausted and the message moves to a dead letter queue for review](../images/spring-boot-microservices-a-to-z-dead-letter-queue-m34/1788431907558-20816836.png)

---

## 1. What is Dead Letter Queue?

A dead letter queue is a separate destination that receives a message once every retry attempt for it has been used up.

The message itself is never deleted. It is moved somewhere safe instead of blocking the rest of the stream.

A dead letter queue keeps a poison message from stalling every other message waiting behind it on the same partition.

> 💡 **Definition**
> 
> A dead letter queue is a separate destination that receives a message once every retry attempt for it has been used up. The failing message is moved aside instead of being dropped or left blocking the stream. It stays available for inspection and possible reprocessing later.

---

## 2. Why Dead Letter Queue Matters

A single malformed message can otherwise block an entire partition since Kafka processes messages on a partition strictly in order.

Without a dead letter queue an operator would need to manually skip or delete the stuck message just to let processing continue.

### What A Dead Letter Queue Prevents

- One bad message blocking every healthy message behind it on the same partition
- Silent message loss when a failing message gets dropped instead of stored
- Manual emergency intervention just to unblock a stuck consumer
- Losing the context needed to diagnose why a message failed in the first place

---

## 3. Analogy: Undeliverable Mail

A mail carrier cannot deliver a letter because the address does not exist. The letter goes to a dead letter bin instead of being thrown away.

> 💡 **Analogy**
> 
> A mail carrier tries to deliver a letter to an address that does not exist. Throwing the letter away would lose it forever with no chance to fix the address later. The postal service keeps it in a dead letter bin instead so it can still be traced or returned. A dead letter queue holds a failed message the exact same way.

![A mail carrier failing to deliver a letter to a missing address and returning it to a dead letter bin instead of discarding it](../images/spring-boot-microservices-a-to-z-dead-letter-queue-m34/1788431909022-80401655.png)

---

## 4. Core Concepts

A useful dead letter queue keeps enough information to diagnose and fix the original failure.

### 4.1 Original Payload

The dead letter message keeps the exact original payload so nothing about the failed event is lost.

### 4.2 Failure Headers

Headers attached to the dead letter message record the original topic the exception type and the number of attempts already made.

### 4.3 Dead Letter Topic Naming

Spring Kafka names a dead letter topic after the original topic with a dlt suffix by default.

![A dead letter topic keeping the original payload alongside failure headers describing the source topic and the reason processing failed](../images/spring-boot-microservices-a-to-z-dead-letter-queue-m34/1788431909889-475622822.png)

---

## 5. How It Works

The dead letter step only runs after the normal retry mechanism has already given up on the message.

1. The listener throws an exception while processing a message
2. The retry mechanism checks whether any attempts remain and retries if so
3. Once attempts are exhausted the message is published to the dead letter topic
4. The original consumer commits its offset and moves on to the next message

![A listener exhausting its retry attempts then publishing the message to a dead letter topic and committing the original offset so the partition keeps moving](../images/spring-boot-microservices-a-to-z-dead-letter-queue-m34/1788431910704-412604930.png)

---

## 6. Architecture & Components

Spring Kafka builds dead letter support directly into its error handling layer rather than requiring a hand rolled solution.

- DeadLetterPublishingRecoverer that sends the failed record to a dead letter topic
- A DefaultErrorHandler configured with that recoverer as its final fallback
- A dead letter topic with its own partitions and its own consumer group
- Optional monitoring that alerts when a message lands on the dead letter topic

| Component | Role |
|---|---|
| DeadLetterPublishingRecoverer | Publishes an exhausted message to the dead letter topic |
| DefaultErrorHandler | Runs the recoverer once retries are exhausted |
| Dead letter topic | Stores failed messages separately from the healthy stream |

---

## 7. Setup & Configuration

Wiring a DeadLetterPublishingRecoverer into the error handler enables dead lettering with very little code.

**java**

```java
@Bean
public DefaultErrorHandler errorHandler(KafkaTemplate<Object, Object> template) {
    DeadLetterPublishingRecoverer recoverer = new DeadLetterPublishingRecoverer(template);
    ExponentialBackOff backOff = new ExponentialBackOff(1000L, 2.0);
    backOff.setMaxElapsedTime(15000L);
    return new DefaultErrorHandler(recoverer, backOff);
}
```

This exact handler retries with exponential backoff first then hands the message to the recoverer once the backoff window ends.

---

## 8. Basic Implementation

The consumer for the dead letter topic itself is a plain listener like any other.

**java**

```java
@KafkaListener(topics = "payment-events.DLT")
public void onDeadLetter(ConsumerRecord<String, PaymentEvent> record) {
    log.error("dead letter received key={} value={}", record.key(), record.value());
    deadLetterAuditService.record(record);
}
```

This exact listener does not fix anything on its own. It records the failure for a human or an automated process to act on later.

---

## 9. Advanced Concepts

A dead letter queue becomes truly useful only once a process exists for acting on what lands there.

### 9.1 Manual Replay

Once the root cause is fixed a dead letter message can be republished to the original topic for reprocessing.

### 9.2 Multi Level Dead Lettering

A dead letter topic can itself have a retry policy that forwards a message to a second level dead letter topic after further failed attempts.

![A dead letter consumer inspecting the failure reason then either republishing the message to the original topic or archiving it for further investigation](../images/spring-boot-microservices-a-to-z-dead-letter-queue-m34/1788431911459-947791086.png)

---

## 10. Practical / Real-World Usage

A payment events dead letter topic shows dead lettering catching a real production problem.

- A payment consumer receives a malformed payload from an upstream producer bug
- Every retry attempt for the malformed payload fails with the exact same parsing error
- The message lands on the payment events dead letter topic once retries are exhausted
- An alert fires so the team can fix the producer and replay the affected messages

![A payment consumer failing on a malformed payload after exhausting retries then routing the message to a payment events dead letter queue and sending an alert to the team](../images/spring-boot-microservices-a-to-z-dead-letter-queue-m34/1788431912204-218798356.png)

---

## 11. Error Handling & Troubleshooting

Most dead letter queue problems come from either missing configuration or a dead letter topic nobody watches.

| Problem | Likely Cause | Fix |
|---|---|---|
| Failed messages disappear instead of dead lettering | No DeadLetterPublishingRecoverer configured on the error handler | Wire a DeadLetterPublishingRecoverer into the DefaultErrorHandler |
| Dead letter topic fills up with no one noticing | No monitoring or alert on the dead letter topic consumer lag | Add an alert on message count or lag for the dead letter topic |
| Replayed message fails again immediately | The root cause was never fixed before replay | Confirm the underlying bug is fixed before republishing |
| Dead letter topic missing partitions or wrong config | The dead letter topic was never explicitly created with matching settings | Create the dead letter topic explicitly with an appropriate partition count |

> **Note**
> 
> A dead letter queue with no consumer watching it is just a slower way to lose messages. Someone or something must own it.

---

## 12. Testing Performance & Security

### Testing

Force a listener to throw on every attempt in a test and confirm the message lands on the dead letter topic with the expected failure headers.

### Performance

Publishing to a dead letter topic is a normal produce call so it adds only the overhead of one extra send per exhausted message.

### Security

A dead letter topic often contains sensitive payloads from failed messages so it needs the same access controls as the original topic.

---

## 13. Best Practices

- Always pair retry with a dead letter destination for exhausted messages
- Attach failure headers so the original cause is visible without guessing
- Monitor the dead letter topic actively instead of letting it grow silently
- Confirm the root cause is fixed before replaying a dead lettered message
- Restrict access to dead letter topics that may carry sensitive payloads

### Key Takeaway

1. A dead letter queue holds a message once every retry attempt is exhausted
2. It prevents one poison message from blocking an entire partition
3. DeadLetterPublishingRecoverer wires dead lettering into Spring Kafka error handling
4. A dead letter queue only helps when something actively watches and acts on it

