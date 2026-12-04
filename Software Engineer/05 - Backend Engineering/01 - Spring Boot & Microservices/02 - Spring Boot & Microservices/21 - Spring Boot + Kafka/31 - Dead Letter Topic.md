# Dead Letter Topic

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-dead-letter-topic

*A dead letter topic is Kafka's specific realization of the general dead letter queue concept where a dead letter publishing recoverer handles republishing automatically.*

![Dead letter queue general concept with dead letter topic as the Kafka specific version handled automatically by dead letter publishing recoverer](../images/spring-boot-microservices-a-to-z-dead-letter-topic/1788155372259-641174875.png)

---

## 1. What is a Dead Letter Topic?

A dead letter topic is a dedicated Kafka topic receiving records that exhaust retry or are classified as non retryable.

It is populated automatically by a dead letter publishing recoverer rather than any manual application code.

Original headers are preserved giving operators full context for later investigation.

> 💡 **Definition**
> 
> A dead letter topic is a dedicated Kafka topic automatically populated by a dead letter publishing recoverer with records that could not be processed successfully.

---

## 2. Why Dead Letter Topics Matter

Without a dead letter topic a permanently broken record could block its partition indefinitely.

Routing it aside lets the main partition keep moving forward while preserving the failed record for later review.

### What Dead Letter Topics Provide

- A safe destination for records that cannot be processed
- Continued forward progress on the main partition
- Preserved original context through retained headers
- A clear location for operators to review and replay failures

---

## 3. Analogy: The Undeliverable Mail Bin

Picture an undeliverable mail bin at the post office where bad addresses get set aside rather than discarded and staff can review and correct them later.

> 💡 **Analogy**
> 
> An undeliverable mail bin at the post office keeps bad addresses set aside rather than discarded. Staff can review and correct them later without blocking the rest of the mail. A dead letter topic plays that exact same role for Kafka records.

![An undeliverable mail bin at the post office with bad addresses set aside rather than discarded and staff able to review and correct them later](../images/spring-boot-microservices-a-to-z-dead-letter-topic/1788155372830-119284064.png)

---

## 4. Core Concepts

A few core ideas define exactly how a dead letter topic behaves.

### 4.1 Named By Appending A Dlt Suffix

A dead letter topic is conventionally named by appending a dlt suffix to the original topic's name.

### 4.2 Populated Automatically

It is populated automatically by a dead letter publishing recoverer requiring no manual publish call.

### 4.3 Preserves Original Headers

Original headers are preserved on the republished record giving full context for investigation.

![Core dead letter topic ideas including named by appending a dlt suffix to the original populated automatically by dead letter publishing recoverer and preserves original headers for context](../images/spring-boot-microservices-a-to-z-dead-letter-topic/1788155373398-800218280.png)

---

## 5. How It Works

A dead letter publishing recoverer intercepts a failed record right before it would otherwise be lost.

1. A record exhausts retry or is non retryable
2. The dead letter publishing recoverer intercepts it
3. The original record is republished to the dlt topic
4. The main partition keeps moving forward

![Record exhausting retry or being non retryable with dead letter publishing recoverer intercepting original record republished to the dlt topic and main partition keeps moving forward](../images/spring-boot-microservices-a-to-z-dead-letter-topic/1788155374000-171071407.png)

---

## 6. Architecture & Components

A dead letter topic ties error handling together with a dedicated destination topic.

- DeadLetterPublishingRecoverer as the actual publishing mechanism
- Dlt topic as the destination itself
- Original headers as the preserved investigative context
- Operations tooling as what consumes the dlt topic for review

| Dlt Strategy | Tradeoff |
|---|---|
| Single shared dlt | Simpler operations but less isolation across different source topics |
| Per topic dlt | Better isolation but more topics to manage overall |

---

## 7. Setup & Configuration

A DeadLetterPublishingRecoverer bean is wired into the configured error handler.

**java**

```java
@Bean
public DefaultErrorHandler defaultErrorHandler(KafkaTemplate<Object, Object> template) { DeadLetterPublishingRecoverer recoverer = new DeadLetterPublishingRecoverer(template); return new DefaultErrorHandler(recoverer, new FixedBackOff(1000L, 3));
}
```

This exact bean automatically republishes any exhausted record to its corresponding dlt topic.

---

## 8. Basic Implementation

A listener requires no special code to benefit from this automatic dead letter topic routing.

**java**

```java
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This exact listener's exhausted failures land automatically on order.events.dlt by convention.

---

## 9. Advanced Concepts

Choosing between a shared or per topic dlt depends on how strictly failures across different topics need to stay isolated.

### 9.1 Single Shared Dlt

A single shared dlt across many topics gives simpler operations but less isolation between different failure sources.

### 9.2 Per Topic Dlt

A per topic dlt instead gives better isolation but leaves more topics to manage overall.

![Single shared dlt across many topics giving simpler operations but less isolation compared to per topic dlt instead giving better isolation but more topics to manage](../images/spring-boot-microservices-a-to-z-dead-letter-topic/1788155374599-133733364.png)

---

## 10. Practical / Real-World Usage

A malformed order event exhausting retries shows exactly how this automatic routing plays out.

- A malformed order event exhausts its retries
- It is automatically republished to order events dlt
- An operations team reviews and replays it manually
- The main order processing pipeline never stalls because of it

![Malformed order event exhausting retries automatically republished to order events dlt with operations team reviewing and replaying manually](../images/spring-boot-microservices-a-to-z-dead-letter-topic/1788155375165-319443029.png)

---

## 11. Error Handling & Troubleshooting

Most dead letter topic related issues trace back to a missing recoverer or an unmonitored dlt topic.

| Problem | Likely Cause | Fix |
|---|---|---|
| Exhausted records disappear entirely | No DeadLetterPublishingRecoverer configured | Register a DeadLetterPublishingRecoverer on the error handler |
| A dlt topic grows unbounded without review | No monitoring or alerting configured on the dlt topic | Add monitoring and a regular review process |
| Records on the dlt topic lack useful context | Original headers were stripped before publishing | Verify header preservation configuration on the recoverer |
| A replayed record fails identically again | The underlying root cause was never fixed | Investigate and resolve the root cause before replaying |

> **Note**
> 
> A dead letter topic without active monitoring quietly accumulates failures nobody ever reviews.

---

## 12. Testing Performance & Security

### Testing

Verify a deliberately failing record lands on its expected dlt topic with intact headers.

### Performance

Publishing to a dlt topic adds negligible overhead compared to the cost of a permanently blocked partition.

### Security

A dlt topic should carry the exact same access controls as its source topic since it holds the same sensitive payloads.

---

## 13. Best Practices

- Always configure a DeadLetterPublishingRecoverer rather than letting exhausted records vanish
- Monitor dlt topics actively rather than treating them as write only
- Preserve original headers for meaningful investigation
- Apply the same access controls to a dlt topic as its source
- Fix root causes before replaying records from a dlt topic

### Key Takeaway

1. A dead letter topic is Kafka's specific realization of the dead letter queue concept
2. It is populated automatically by a dead letter publishing recoverer
3. It preserves original headers for later investigation
4. It must be actively monitored rather than left unreviewed

