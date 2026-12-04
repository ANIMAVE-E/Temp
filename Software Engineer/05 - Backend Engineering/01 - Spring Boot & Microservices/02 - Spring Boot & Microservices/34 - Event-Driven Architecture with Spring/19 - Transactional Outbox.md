# Transactional Outbox

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-transactional-outbox-m34

*In an event driven pipeline the transactional outbox is the mechanism that reliably turns a local database write into a published event without a distributed transaction.*

![A business write saving to a business table and an outbox table in one transaction with a relay process later publishing the outbox row to an event broker](../images/spring-boot-microservices-a-to-z-transactional-outbox-m34/1788446724104-503351494.png)

---

## 1. What is Transactional Outbox?

A transactional outbox is a database table that stores an event payload inside the same local transaction as the business change that produced it.

A separate relay process reads unpublished outbox rows and forwards each one to the event broker.

The event only ever gets stored if the business change itself committed since both writes share one transaction.

> 💡 **Definition**
> 
> A transactional outbox is a database table that stores an event payload in the same local transaction as the business change that produced it. A separate relay process reads unpublished rows and forwards each one to the event broker. This guarantees an event is recorded if and only if the business change committed.

---

## 2. Why Transactional Outbox Matters

In event driven pipelines downstream services depend entirely on receiving every event a producer commits.

Publishing directly to Kafka right after a database commit leaves a gap where the service could crash between the two steps and silently lose the event.

### What The Outbox Prevents

- An event silently lost when a service crashes right after committing the business write
- A published event with no matching business change because the database write failed
- Manual reconciliation work to detect and replay missing events
- Downstream services falling permanently out of sync with the source of truth

---

## 3. Analogy: A Package Left For Pickup

A shop owner leaves a packed order by the door with a pickup sticker attached. A courier collects it on the next scheduled run.

> 💡 **Analogy**
> 
> A shop owner finishes packing an order and leaves it by the door with a pickup sticker attached in the same motion as sealing the box. The courier does not need to be present at that exact moment. The courier simply collects every sticker marked package on the next scheduled run. The outbox table and its relay work the same way.

![A shop owner leaving a package with a pickup sticker by the door for a courier to collect on a scheduled run](../images/spring-boot-microservices-a-to-z-transactional-outbox-m34/1788446725385-767815167.png)

---

## 4. Core Concepts

Two moving pieces sit on top of the outbox table itself to turn stored rows into delivered events.

### 4.1 The Outbox Row

Each outbox row stores the event payload a destination topic and a published flag or timestamp.

### 4.2 The Polling Publisher

A polling publisher periodically queries for unpublished rows sends each one to the broker then marks it published.

### 4.3 CDC As An Alternative Relay

A change data capture connector such as Debezium can read the outbox table's transaction log directly instead of polling with a scheduled query.

![An outbox row with a payload column and published flag column read by either a polling publisher or a CDC connector alternative](../images/spring-boot-microservices-a-to-z-transactional-outbox-m34/1788446726012-544619657.png)

---

## 5. How It Works

A single order placement shows the full path from business write to a delivered event.

1. A request to place an order saves the order row inside a transaction
2. The same transaction inserts a matching outbox row describing the order created event
3. The transaction commits so both rows exist together or neither does
4. A poller later reads the outbox row publishes it to Kafka and marks it published

![An order row and outbox row saved in one transaction followed by a poller publishing the outbox row to Kafka and marking it published](../images/spring-boot-microservices-a-to-z-transactional-outbox-m34/1788446726664-972225513.png)

---

## 6. Architecture & Components

The outbox pattern needs only a small amount of extra infrastructure beyond the existing database and broker.

- An outbox table living in the same database as the business tables it accompanies
- A scheduled poller or a CDC connector acting as the relay process
- A published flag or timestamp column marking which rows still need delivery
- A cleanup job that removes or archives rows once safely published

| Relay Style | Tradeoff |
|---|---|
| Scheduled polling publisher | Simple to build but adds polling latency and database load |
| Debezium CDC connector | Near real time with no polling but adds an extra infrastructure component |

---

## 7. Setup & Configuration

The outbox table schema needs just enough columns to identify and deliver each event exactly once.

**sql**

```sql
CREATE TABLE outbox_event (
    id UUID PRIMARY KEY,
    aggregate_type VARCHAR(100) NOT NULL,
    aggregate_id VARCHAR(100) NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    payload JSONB NOT NULL,
    published BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT now()
);
```

This exact schema keeps enough context in each row for the relay to build and route the correct event without touching the original business tables.

---

## 8. Basic Implementation

A transactional service method writes both the business row and the outbox row before returning.

**java**

```java
@Transactional
public void placeOrder(Order order) {
    orderRepository.save(order);
    OutboxEvent event = OutboxEvent.of("Order", order.getId(), "OrderCreated", order.toEventPayload());
    outboxRepository.save(event);
}
```

A scheduled poller then reads unpublished rows and forwards them to Kafka on a fixed interval.

**java**

```java
@Scheduled(fixedDelay = 1000)
public void relayOutboxEvents() {
    List<OutboxEvent> pending = outboxRepository.findByPublishedFalse();
    pending.forEach(event -> {
        kafkaTemplate.send(event.getEventType(), event.getAggregateId(), event.getPayload());
        event.markPublished();
    });
    outboxRepository.saveAll(pending);
}
```

---

## 9. Advanced Concepts

A polling relay works well at moderate scale but two refinements matter as volume grows.

### 9.1 CDC Based Relay With Debezium

Debezium reads the database transaction log directly and emits an event the moment a row is inserted removing polling delay and database read load entirely.

### 9.2 Cleaning Up Published Rows

A scheduled cleanup job should delete or archive published rows past a retention window so the outbox table does not grow without bound.

![A Debezium connector reading the database transaction log and pushing events through Kafka Connect without needing application level polling](../images/spring-boot-microservices-a-to-z-transactional-outbox-m34/1788446727383-597466698.png)

---

## 10. Practical / Real-World Usage

An order service publishing to shipping and inventory shows the outbox guaranteeing delivery of a critical event.

- An order service saves an order row and an outbox row in one transaction
- The relay poller picks up the unpublished outbox row seconds later
- The event lands on the order events topic exactly once even after a mid transaction crash and restart
- Shipping and inventory services both react to the same reliably delivered event

![An order placed saving an order row and outbox row together then a relay poller publishing the event so shipping and inventory services are notified](../images/spring-boot-microservices-a-to-z-transactional-outbox-m34/1788446728062-261523501.png)

---

## 11. Error Handling & Troubleshooting

Most outbox problems trace back to a relay that stopped running or a business write that bypassed the shared transaction.

| Problem | Likely Cause | Fix |
|---|---|---|
| Events never get published | The scheduled poller stopped running or crashed silently | Add monitoring and alerting on relay health and outbox backlog size |
| Business change committed but no event exists | The outbox insert happened outside the same transaction as the business write | Wrap both writes in a single Transactional method |
| Outbox table grows without bound | No cleanup job removes published rows | Add a scheduled job that archives or deletes old published rows |
| Duplicate events published for one row | The relay marks a row published after a crash mid publish leaves it unmarked | Rely on consumer side idempotency since outbox delivery is at least once |

> **Note**
> 
> The outbox pattern guarantees at least once delivery not exactly once. Consumers still need their own idempotency check.

---

## 12. Testing Performance & Security

### Testing

Force a crash between the business write and the relay run in a test and confirm the event still gets published once the relay resumes.

### Performance

A polling relay adds a repeated query load proportional to its interval so index the published flag column and tune the interval to real event volume.

### Security

An outbox table often holds the same sensitive payload as its business tables so it needs matching access controls and encryption at rest.

---

## 13. Best Practices

- Always write the outbox row in the exact same transaction as the business change
- Index the published flag column so the relay query stays fast at scale
- Clean up published rows on a schedule instead of letting the table grow forever
- Treat outbox delivery as at least once and design consumers to be idempotent
- Consider a CDC based relay such as Debezium once polling load becomes significant

### Key Takeaway

1. The transactional outbox stores an event in the same transaction as the business write it describes
2. A relay process either polling or CDC based delivers outbox rows to the broker
3. Delivery guarantees are at least once so consumers must still be idempotent
4. Cleanup and monitoring keep the outbox table and relay healthy at scale

