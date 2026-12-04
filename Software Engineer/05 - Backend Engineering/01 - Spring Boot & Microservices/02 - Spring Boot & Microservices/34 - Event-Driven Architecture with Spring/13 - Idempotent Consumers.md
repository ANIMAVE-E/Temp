# Idempotent Consumers

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-idempotent-consumers

*An idempotent consumer produces the same end result no matter how many times the same event gets delivered to it.*

![An event sent twice reaching an idempotent consumer that checks whether it was already seen before applying a business change so the final result stays the same](../images/spring-boot-microservices-a-to-z-idempotent-consumers/1788431707624-860683113.png)

---

## 1. What is Idempotent Consumers?

An idempotent consumer is a message handler built so that processing the same event once or ten times leaves the system in the exact same state.

The consumer does not prevent duplicate delivery from happening. It absorbs a duplicate safely once one arrives.

Idempotency here is a property of the handler rather than a property of the event itself.

> 💡 **Definition**
> 
> An idempotent consumer is a message handler that produces the same end result no matter how many times the same event gets delivered. It does not stop duplicates from arriving. It makes sure a duplicate never changes the outcome a second time.

---

## 2. Why Idempotent Consumers Matters

At least once delivery is the normal guarantee for Kafka and RabbitMQ so every consumer must expect duplicates sooner or later.

A consumer that is not idempotent turns a routine duplicate into a real bug such as a double charge or a duplicate shipment.

### What Idempotency Prevents

- A payment getting captured twice for one order
- An email or notification going out more than once for one event
- A stock count getting reduced twice for one reservation
- A downstream system receiving conflicting versions of the same update

---

## 3. Analogy: An Elevator Button Already Lit

A rider presses the call button for an elevator that is already on its way up. The button is already lit so the press changes nothing.

> 💡 **Analogy**
> 
> A rider presses a call button that is already lit because an elevator has already been summoned. The extra press does not call a second elevator. Only one elevator arrives no matter how many times the button gets pressed. An idempotent consumer treats a duplicate event the exact same way.

![A rider pressing an elevator call button that is already lit so the press has no extra effect and only one elevator arrives](../images/spring-boot-microservices-a-to-z-idempotent-consumers/1788431709855-395571295.png)

---

## 4. Core Concepts

Three ideas sit underneath every idempotent consumer design regardless of the broker in use.

### 4.1 Idempotency Key

The idempotency key is the value a consumer uses to recognize a duplicate. It is usually the event id but can be a business key such as an order number.

### 4.2 Dedup Store

The dedup store is a durable place that remembers which idempotency keys were already processed successfully.

### 4.3 Natural Versus Enforced Idempotency

Natural idempotency comes from an operation that is already safe to repeat such as an upsert. Enforced idempotency adds an explicit dedup check in front of an operation that is not naturally safe to repeat.

![An event id and idempotency key feeding a dedup store that decides whether a key is already present and recognizes a duplicate or records a new event](../images/spring-boot-microservices-a-to-z-idempotent-consumers/1788431710809-512755421.png)

---

## 5. How It Works

A working idempotent consumer checks before it acts and records in the same step it acts.

1. The consumer receives an event and reads its idempotency key
2. The consumer looks up that key in the dedup store
3. A key already present means the event is acknowledged without reapplying the business change
4. A key not present means the business write and the dedup record are written together before the offset is acknowledged

![A consumer looking up an event id in the dedup store then either acknowledging only or writing the business change and dedup record together before acknowledging the offset](../images/spring-boot-microservices-a-to-z-idempotent-consumers/1788431711555-187746625.png)

---

## 6. Architecture & Components

The hardest part of an idempotent consumer is making the check and the write behave as a single atomic step.

- A dedup store such as a database table or a Redis key that supports an atomic check and set
- A business data store where the actual side effect gets written
- A single transaction boundary that covers both the business write and the dedup write together
- A retention or expiry policy that eventually clears old dedup records

| Approach | Atomicity Source |
|---|---|
| Same relational database | One database transaction covers both writes |
| Redis based dedup | A single SETNX style command claims the key atomically |
| Unique constraint upsert | The database itself rejects a second insert with the same key |

---

## 7. Setup & Configuration

A dedicated table with a unique constraint on the idempotency key is the simplest reliable dedup store.

**sql**

```sql
CREATE TABLE processed_events (
    event_id VARCHAR(64) PRIMARY KEY,
    processed_at TIMESTAMP NOT NULL
);
```

This exact constraint means a second insert attempt for the same event id fails at the database level instead of relying on application logic alone.

---

## 8. Basic Implementation

A repository backed check is enough to build a first working idempotent consumer.

**java**

```java
@KafkaListener(topics = "payment-events")
@Transactional
public void onPaymentConfirmed(PaymentConfirmedEvent event) {
    if (processedEventRepository.existsById(event.getEventId())) {
        return;
    }
    orderService.markPaid(event.getOrderId());
    processedEventRepository.save(new ProcessedEvent(event.getEventId(), Instant.now()));
}
```

The Transactional annotation here ties the order update and the dedup record into one commit so a crash between the two writes cannot happen.

---

## 9. Advanced Concepts

A check followed by a separate write is not safe under concurrency without a transaction wrapping both steps.

### 9.1 Race Between Check And Write

Two threads can both pass the exists check before either one inserts a dedup record letting a duplicate slip through.

### 9.2 Upsert Based Natural Idempotency

An upsert keyed by a business id applies the same final state regardless of how many times it runs so no separate dedup table is needed at all.

**sql**

```sql
INSERT INTO order_status (order_id, status)
VALUES (:orderId, 'PAID')
ON CONFLICT (order_id)
DO UPDATE SET status = 'PAID';
```

![A consumer handler writing to an order table and a processed events table inside one database transaction so the outcome stays crash safe](../images/spring-boot-microservices-a-to-z-idempotent-consumers/1788431712488-561136632.png)

---

## 10. Practical / Real-World Usage

A payment confirmation flow shows exactly why an idempotent consumer earns its place in production.

- A payment gateway publishes a payment confirmed event with a stable payment id
- A network delay causes the gateway to republish the same event a second time
- The order service consumer checks a unique constraint on the payment id before marking the order paid
- The second delivery is rejected by the constraint so the order gets marked paid exactly once

![A payment gateway publishing a payment confirmed event twice and an order service consumer using a unique constraint on the payment id to mark the order paid exactly once](../images/spring-boot-microservices-a-to-z-idempotent-consumers/1788431713272-621534959.png)

---

## 11. Error Handling & Troubleshooting

Most idempotency bugs come from the check and the write happening outside of one transaction.

| Problem | Likely Cause | Fix |
|---|---|---|
| Duplicate still applies the business change | The exists check and the write are not in the same transaction | Wrap both the check and the write in one transaction boundary |
| Dedup table grows without bound | No retention or cleanup policy on old dedup records | Add a scheduled cleanup for records past the maximum redelivery window |
| Concurrent duplicates both pass the check | The check and insert are two separate non atomic steps under load | Rely on a unique constraint or an atomic key claim instead of a plain exists check |
| Idempotency key missing on some events | The producer does not attach a stable event id to every message | Require every published event to carry a stable unique id |

> **Note**
> 
> A dedup table with a unique constraint is simpler to reason about than an application level check and insert. Let the database enforce the guarantee whenever possible.

---

## 12. Testing Performance & Security

### Testing

Deliver the same event twice in a test and assert the business state after both deliveries matches the state after just one.

### Performance

A dedup lookup on every event adds a database round trip so index the idempotency key column and keep the table lean with cleanup.

### Security

A replayed or forged event should never be able to trigger a business side effect more than once through the same idempotency key.

---

## 13. Best Practices

- Wrap the dedup check and the business write in a single transaction
- Prefer a unique constraint or atomic key claim over a plain exists check
- Reach for a natural upsert based approach whenever the operation allows it
- Give every dedup record a retention window instead of keeping it forever
- Treat idempotency as a required property of every consumer not an optional extra

### Key Takeaway

1. An idempotent consumer produces the same result no matter how many times an event is delivered
2. A dedup store keyed by a stable idempotency key is the most common building block
3. The dedup check and the business write must commit as a single atomic step
4. Natural upsert based idempotency avoids a separate dedup table entirely

