# Duplicate Events

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-duplicate-events

*Duplicate events happen when the same event gets delivered or processed more than once even though the broker only stored it a single time.*

![Duplicate events arriving when the same event gets delivered or processed more than once even though the broker stored it a single time](../images/spring-boot-microservices-a-to-z-duplicate-events/1788420286816-534277063.png)

---

## 1. What is Duplicate Events?

A duplicate event carries the same event id and payload as an event delivered earlier in the stream.

At least once delivery guarantees no event gets lost but allows the same event to arrive at a consumer more than once.

The most common causes are producer retries consumer offset commit timing and consumer group rebalances.

> 💡 **Definition**
> 
> Duplicate events are repeated deliveries where a duplicate event carries the same event id and payload as an event delivered earlier in the stream. At least once delivery guarantees no event gets lost but allows the same event to arrive at a consumer more than once. The most common causes are producer retries consumer offset commit timing and consumer group rebalances.

---

## 2. Why Duplicate Events Matters

A producer resend after a timeout can retransmit an event that the broker already stored successfully on the first attempt.

A consumer that crashes after processing an event but before committing its offset receives that same event again on restart.

### What Duplicate Delivery Causes

- Producer retries that resend an event the broker already received
- Consumer restarts that replay events between the last commit and the crash
- Consumer group rebalances that reassign a partition before an offset commit lands
- Downstream side effects applied twice when nothing detects the repeat

---

## 3. Analogy: A Package Delivered Twice

A courier drops off a package but never gets a signed delivery confirmation from the app. Assuming the delivery failed the courier brings a second identical package to the same address the next day.

> 💡 **Analogy**
> 
> A courier drops off a package but never gets a signed delivery confirmation from the app and assumes the delivery failed. The courier brings a second identical package to the same address the next day even though the first one arrived fine. Duplicate events happen the same way when a producer or broker cannot confirm an earlier delivery succeeded.

![A courier dropping off a package without getting a signed delivery confirmation then assuming the delivery failed and bringing a second identical package to the same address the next day](../images/spring-boot-microservices-a-to-z-duplicate-events/1788420288739-575602018.png)

---

## 4. Core Concepts

Three sources account for nearly every duplicate event seen in production.

### 4.1 Producer Retry Duplicates

A producer retries a send after a timeout or a transient network error and the broker ends up storing the event twice.

### 4.2 Consumer Offset Duplicates

A consumer processes an event then crashes or restarts before its offset commit reaches the broker so the same event is redelivered.

### 4.3 Rebalance Duplicates

A consumer group rebalance moves a partition to a new consumer before the previous consumer committed its offset for that partition.

![Three sources of duplicate events producer retry duplicates from timeouts consumer offset duplicates from crashes before commit and rebalance duplicates from partition reassignment before commit](../images/spring-boot-microservices-a-to-z-duplicate-events/1788420289436-576430384.png)

---

## 5. How It Works

A single crash at the wrong moment is enough to turn one event into two deliveries at the consumer.

1. A consumer reads an event from its assigned partition
2. The consumer applies the event and updates application state
3. The consumer crashes before its offset commit for that event reaches the broker
4. A new consumer instance starts from the last committed offset and reads the same event again

![A consumer reading and applying an event then crashing before its offset commit reaches the broker and a new consumer instance starting from the last committed offset and reading the same event again](../images/spring-boot-microservices-a-to-z-duplicate-events/1788420290161-539161270.png)

---

## 6. Architecture & Components

Detecting a duplicate requires a stable event id and somewhere durable to remember which ids were already processed.

- A stable unique event id attached by the producer at creation time
- A durable store that records which event ids a consumer already processed
- An offset commit strategy that minimizes the redelivery window after a crash
- Producer idempotence settings that stop the producer itself from creating duplicates

| Duplicate Source | Typical Trigger |
|---|---|
| Producer retry duplicate | A send acknowledgment is lost or delayed, so the producer resends |
| Consumer offset duplicate | A consumer crashes or restarts between processing and committing |
| Rebalance duplicate | A partition is reassigned before the previous owner commits its offset |

---

## 7. Setup & Configuration

Enabling producer idempotence removes one entire class of duplicates before they ever reach a consumer.

**yaml**

```yaml
spring:
  kafka:
    producer:
      acks: all
      properties:
        enable.idempotence: true
        max.in.flight.requests.per.connection: 5
```

This exact configuration makes the Kafka producer deduplicate its own retries at the broker so a retried send never creates a second copy of the same message.

---

## 8. Basic Implementation

A simple detection step logs the event id so operators can see when the same id arrives more than once.

**java**

```java
@KafkaListener(topics = "order-events")
public void onOrderEvent(OrderEvent event) {
    log.info("received event id={}", event.getEventId());
    orderEventService.handle(event);
}
```

This exact listener does not yet stop a duplicate from being processed twice. It only makes a duplicate visible in the logs for further investigation.

---

## 9. Advanced Concepts

Two different strategies exist for dealing with duplicates depending on how strict the guarantee needs to be.

### 9.1 Kafka Transactional Producers

A transactional Kafka producer combines idempotent sends with a transaction id so a batch of writes across partitions either all commit or none do.

### 9.2 External Deduplication Store

An external store such as a database unique constraint or a cache keyed by event id can reject a duplicate before it reaches business logic.

![Two duplicate handling strategies a transactional Kafka producer combining idempotent sends with a transaction id and an external deduplication store keyed by event id that rejects repeats before business logic runs](../images/spring-boot-microservices-a-to-z-duplicate-events/1788420290899-944696773.png)

---

## 10. Practical / Real-World Usage

A payment confirmation event shows why an undetected duplicate is more than a cosmetic log line.

- A payment gateway publishes a payment confirmed event
- A network blip delays the acknowledgment so the gateway republishes the same event
- The order service receives both copies of the confirmation
- Without deduplication the order service could charge or ship twice for one payment

![A payment gateway republishing a payment confirmed event after a delayed acknowledgment and an order service receiving both copies of the confirmation](../images/spring-boot-microservices-a-to-z-duplicate-events/1788420291590-577836979.png)

---

## 11. Error Handling & Troubleshooting

Most duplicate related incidents trace back to a missing event id a disabled idempotence setting or a dedup store with too short a retention window.

| Problem | Likely Cause | Fix |
|---|---|---|
| Same business action happens twice | No event id based dedup check before applying the event | Add a dedup check keyed by a stable event id |
| Duplicates appear only after a rebalance | Offset commit interval is too wide for the processing rate | Commit offsets more frequently or after every successful batch |
| Producer creates its own duplicates | Producer idempotence is disabled | Enable enable.idempotence on the producer |
| Dedup check misses older duplicates | Dedup store retention window is shorter than the redelivery window | Extend the retention window past the maximum expected redelivery delay |

> **Note**
> 
> A duplicate event is not a bug in the broker. It is an expected side effect of at least once delivery that the consumer side must handle.

---

## 12. Testing Performance & Security

### Testing

Replay the exact same event twice in a test and verify the observable outcome matches processing it once.

### Performance

A dedup store lookup on every event adds latency so keep it fast with an indexed key or an in memory cache in front of it.

### Security

An attacker who can replay a captured event should never be able to trigger a duplicate side effect such as a repeated payment.

---

## 13. Best Practices

- Attach a stable unique event id to every event at creation time
- Enable producer idempotence to remove producer side duplicates
- Commit consumer offsets as soon as processing safely allows
- Size a dedup store retention window past the worst case redelivery delay
- Treat every consumer as if duplicates can arrive at any time

### Key Takeaway

1. Duplicate events are an expected result of at least once delivery
2. Producer retries consumer crashes and rebalances are the main causes
3. A stable event id is the foundation for detecting any duplicate
4. Idempotent consumers cover how to safely process a duplicate without side effects

