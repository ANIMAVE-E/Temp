# Event Consumer

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-event-consumer

*An event consumer is the mirroring role that receives and acts on published events since a consumer must handle redelivery ordering and failure on its own side of the chain.*

![The event producer covered publishing events reliably on the sending side while an event consumer is the mirroring role that receives and acts on those events since a consumer must handle redelivery ordering and failure on its own side of the chain](../images/spring-boot-microservices-a-to-z-event-consumer/1788419153417-988233287.png)

---

## 1. What is an Event Consumer?

A consumer deserializes an incoming event before acting on its content.

It applies deduplication since redelivery is a normal expected condition.

It acknowledges only after processing succeeds rather than beforehand.

> 💡 **Definition**
> 
> An event consumer is a role where a consumer deserializes an incoming event before acting on its content it applies deduplication since redelivery is a normal expected condition and it acknowledges only after processing succeeds rather than beforehand.

---

## 2. Why Event Consumer Design Matters

Acknowledging an event immediately upon receipt before processing runs loses the event forever if the consumer crashes during processing afterward.

Acknowledging only after processing fully completes instead lets the broker redeliver the event safely if the consumer crashes midway.

### What Late Acknowledgment Provides

- No lost events even when a consumer crashes mid processing
- Safe redelivery that consumer side deduplication can then handle
- A design that survives real world crashes without manual recovery
- Confidence that acknowledged events truly finished processing

---

## 3. Analogy: A Warehouse Worker Receiving Shipments

Picture a warehouse worker receiving shipments and acting on each one correctly where the worker cannot just assume every box arrives exactly once in perfect order and the worker checks labels handles duplicates and deals with damaged shipments.

> 💡 **Analogy**
> 
> A warehouse worker receiving shipments and acting on each one correctly cannot just assume every box arrives exactly once in perfect order. The worker checks labels handles duplicates and deals with damaged shipments as routine parts of the job. An event consumer plays that same careful checking role for every incoming event.

![A warehouse worker receiving shipments and acting on each one correctly where the worker cannot just assume every box arrives exactly once in perfect order and the worker checks labels handles duplicates and deals with damaged shipments](../images/spring-boot-microservices-a-to-z-event-consumer/1788419154001-380314872.png)

---

## 4. Core Concepts

A few core ideas define exactly how an event consumer behaves.

### 4.1 Deserialization First

A consumer deserializes an incoming event before acting on its content.

### 4.2 Deduplication As Normal

It applies deduplication since redelivery is a normal expected condition.

### 4.3 Late Acknowledgment

It acknowledges only after processing succeeds rather than beforehand.

![Core event consumer ideas including a consumer deserializes an incoming event before acting on its content it applies deduplication since redelivery is a normal expected condition and it acknowledges only after processing succeeds rather than beforehand](../images/spring-boot-microservices-a-to-z-event-consumer/1788419154600-80785815.png)

---

## 5. How It Works

A raw event flows through deserialization deduplication and processing before the consumer ever tells the broker it is done.

1. A consumer receives a raw event from the broker subscription
2. The consumer deserializes the event into a usable object
3. The consumer checks for duplicates and then processes the business logic
4. The consumer acknowledges the event only after processing completes successfully

![Consumer receiving a raw event from the broker subscription the consumer deserializing the event into a usable object the consumer checking for duplicates and then processing the business logic and the consumer acknowledging the event only after processing completes successfully](../images/spring-boot-microservices-a-to-z-event-consumer/1788419155202-22136145.png)

---

## 6. Architecture & Components

A reliable consumer combines deserialization deduplication business logic and careful acknowledgment ordering.

- A deserializer converting the raw event into a usable object
- A deduplication check guarding against redelivered events
- Business logic reacting to the event content
- Manual acknowledgment triggered only after processing succeeds

| Acknowledgment Timing Choice | Tradeoff |
|---|---|
| Acknowledging an event immediately upon receipt before processing runs | Loses the event forever if the consumer crashes during processing afterward |
| Acknowledging only after processing fully completes instead | Lets the broker redeliver the event safely if the consumer crashes midway |

---

## 7. Setup & Configuration

Configuring manual acknowledgment mode needs only a single setting on the Kafka listener configuration.

**yaml**

```yaml
spring:
  kafka:
    listener:
      ack-mode: manual_immediate
```

This exact configuration requires the consumer to acknowledge each message explicitly rather than relying on automatic acknowledgment.

---

## 8. Basic Implementation

Acknowledging only after processing succeeds is the core mechanic behind a safe event consumer.

**java**

```java
@KafkaListener(topics = "order-completed")
public void onOrderCompleted(OrderCompletedIntegrationEvent event, Acknowledgment ack) {
    if (!processedEventsRepository.exists(event.orderId())) {
        shippingService.startShipping(event.orderId());
        processedEventsRepository.save(event.orderId());
    }
    ack.acknowledge();
}
```

This exact listener deduplicates and processes the event before acknowledging it guaranteeing safe redelivery if a crash happens mid processing.

---

## 9. Advanced Concepts

Choosing early acknowledgment versus late acknowledgment changes whether a crash mid processing can permanently lose an event.

### 9.1 Early Acknowledgment

Acknowledging an event immediately upon receipt before processing runs loses the event forever if the consumer crashes during processing afterward.

### 9.2 Late Acknowledgment

Acknowledging only after processing fully completes instead lets the broker redeliver the event safely if the consumer crashes midway.

![Acknowledging an event immediately upon receipt before processing runs losing the event forever if the consumer crashes during processing afterward compared to acknowledging only after processing fully completes instead which lets the broker redeliver the event safely if the consumer crashes midway](../images/spring-boot-microservices-a-to-z-event-consumer/1788419155802-190968291.png)

---

## 10. Practical / Real-World Usage

A mid processing crash shows exactly how late acknowledgment protects against permanent event loss.

- A consumer crashes halfway through handling a shipping event
- Because acknowledgment never happened the broker redelivers the same event
- The restarted consumer processes it cleanly this time with no data lost
- No manual intervention was needed to recover the missed shipment

![Consumer crashing halfway through handling a shipping event because acknowledgment never happened the broker redelivering the same event and the restarted consumer processing it cleanly this time with no data lost](../images/spring-boot-microservices-a-to-z-event-consumer/1788419156441-765047427.png)

---

## 11. Error Handling & Troubleshooting

Most consumer issues trace back to early acknowledgment a missing deduplication check or deserialization failures left unhandled.

| Problem | Likely Cause | Fix |
|---|---|---|
| An event is lost after a consumer crash | The event was acknowledged before processing completed | Move acknowledgment to after processing fully succeeds |
| A redelivered event causes a duplicate side effect | The consumer lacks a deduplication check | Add a deduplication check before running business logic |
| A malformed event crashes the consumer repeatedly | Deserialization failures are not caught and handled | Catch deserialization errors and route bad events to a dead letter queue |
| Processing silently hangs without ever acknowledging | A downstream dependency call blocks indefinitely | Add timeouts to downstream calls made during event processing |

> **Note**
> 
> An event consumer only stays safe when acknowledgment happens strictly after processing succeeds rather than before it.

---

## 12. Testing Performance & Security

### Testing

Verify a simulated crash before acknowledgment results in a safe redelivery and correct eventual processing.

### Performance

Manual acknowledgment adds a small amount of coordination overhead but is essential for correctness under failure.

### Security

Validate deserialized event content before acting on it since a compromised producer could send malicious payloads.

---

## 13. Best Practices

- Acknowledge events only after processing fully succeeds
- Always check for duplicates since redelivery is expected
- Handle deserialization failures explicitly rather than crashing repeatedly
- Add timeouts to any downstream calls made during processing
- Validate event content before acting on it

### Key Takeaway

1. An event consumer must handle redelivery ordering and failure safely
2. Late acknowledgment prevents permanent event loss on crash
3. Deduplication and validation protect against real world failure modes
4. The next topic covers event contracts binding producers and consumers

