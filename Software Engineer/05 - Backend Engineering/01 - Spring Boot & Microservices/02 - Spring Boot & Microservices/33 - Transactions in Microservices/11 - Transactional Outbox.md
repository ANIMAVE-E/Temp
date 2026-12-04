# Transactional Outbox

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-transactional-outbox

*The transactional outbox solves an earlier problem publishing events reliably since a database write and a message publish can never truly share one atomic operation.*

![Compensating transactions covered reversing an already committed step while the transactional outbox solves an earlier problem publishing events reliably since a database write and a message publish can never truly share one atomic operation](../images/spring-boot-microservices-a-to-z-transactional-outbox/1788417481313-182695424.png)

---

## 1. What is the Transactional Outbox?

An outbox table lives in the same database as the business data it relates to.

The business change and the outbox row are written in one local transaction.

A separate process reads the outbox and publishes events to the event stream.

> 💡 **Definition**
> 
> The transactional outbox is a pattern where an outbox table lives in the same database as the business data it relates to the business change and the outbox row are written in one local transaction and a separate process reads the outbox and publishes events to the event stream.

---

## 2. Why the Transactional Outbox Matters

Writing to the database then separately calling the message broker afterward risks a committed change with no event if the broker call fails right after.

Writing the event into an outbox table inside the same local transaction instead guarantees the event is never lost since it shares the same commit as the change.

### What The Outbox Pattern Provides

- A guarantee that every committed change eventually produces its event
- No lost events even if the message broker is briefly unavailable
- A single local transaction rather than a fragile two step process
- A reliable foundation other services can build eventual consistency on

---

## 3. Analogy: A Shop Keeper's Ledger

Picture a shop keeper writing an order in the same ledger used to track shipments due where the order and the shipment reminder are recorded together in one book and a courier later reads the ledger and sends each pending shipment.

> 💡 **Analogy**
> 
> A shop keeper writing an order in the same ledger used to track shipments due has the order and the shipment reminder recorded together in one book. A courier later reads the ledger and sends each pending shipment without ever missing one. The transactional outbox gives event publishing that same guaranteed record keeping.

![A shop keeper writing an order in the same ledger used to track shipments due where the order and the shipment reminder are recorded together in one book and a courier later reads the ledger and sends each pending shipment](../images/spring-boot-microservices-a-to-z-transactional-outbox/1788417481913-133195089.png)

---

## 4. Core Concepts

A few core ideas define exactly how the transactional outbox behaves.

### 4.1 A Shared Database Table

An outbox table lives in the same database as the business data it relates to.

### 4.2 One Local Transaction

The business change and the outbox row are written in one local transaction.

### 4.3 A Separate Publishing Process

A separate process reads the outbox and publishes events to the event stream.

![Core outbox ideas including an outbox table lives in the same database as the business data it relates to the business change and the outbox row are written in one local transaction and a separate process reads the outbox and publishes events to the event stream](../images/spring-boot-microservices-a-to-z-transactional-outbox/1788417482496-482270654.png)

---

## 5. How It Works

A local transaction guarantees the outbox row exists and a separate publisher turns that row into a real event later.

1. A service saves an order and an outbox row in the same local transaction
2. Both rows commit together or neither commits at all by database guarantee
3. A separate poller or change stream notices the new outbox row
4. That process publishes the event and marks the outbox row as sent

![Service saving an order and an outbox row in the same local transaction both rows committing together or neither committing at all by database guarantee a separate poller or change stream noticing the new outbox row and that process publishing the event and marking the outbox row as sent](../images/spring-boot-microservices-a-to-z-transactional-outbox/1788417483096-700992455.png)

---

## 6. Architecture & Components

The outbox pattern needs a dedicated table a reliable local transaction and a separate mechanism for reading and publishing.

- An outbox table storing pending events alongside business tables
- A local transaction covering both the business write and the outbox insert
- A poller or change data capture process reading the outbox table
- A publishing step marking each row as sent once it succeeds

| Event Publishing Choice | Tradeoff |
|---|---|
| Writing to the database then separately calling the message broker afterward | Risks a committed change with no event if the broker call fails right after |
| Writing the event into an outbox table inside the same local transaction instead | Guarantees the event is never lost since it shares the same commit as the change |

---

## 7. Setup & Configuration

Creating an outbox table needs only a few columns tracking the event payload and its sent status.

**sql**

```sql
CREATE TABLE outbox (
    id UUID PRIMARY KEY,
    payload TEXT NOT NULL,
    sent BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT now()
);
```

This exact table gives every service a place to record pending events alongside its own business tables.

---

## 8. Basic Implementation

Writing the business change and the outbox row together is the core mechanic that makes the pattern reliable.

**java**

```java
@Transactional
public void createOrder(Order order) {
    orderRepository.save(order);
    outboxRepository.save(new OutboxEvent(order.toEventPayload()));
}
```

This exact method commits the order and its outbox event together guaranteeing one never exists without the other.

---

## 9. Advanced Concepts

Choosing a separate publish step versus a shared transaction changes whether events can ever be silently lost.

### 9.1 Separate Database Write And Publish

Writing to the database then separately calling the message broker afterward risks a committed change with no event if the broker call fails right after.

### 9.2 Shared Transaction Via Outbox

Writing the event into an outbox table inside the same local transaction instead guarantees the event is never lost since it shares the same commit as the change.

![Writing to the database then separately calling the message broker afterward risking a committed change with no event if the broker call fails right after compared to writing the event into an outbox table inside the same local transaction instead which guarantees the event is never lost since it shares the same commit as the change](../images/spring-boot-microservices-a-to-z-transactional-outbox/1788417483698-539874704.png)

---

## 10. Practical / Real-World Usage

A brief broker outage shows exactly how the outbox pattern prevents a lost event from ever happening.

- An order commits successfully but the message broker is down for thirty seconds
- The outbox row sits unsent until the poller successfully reaches the broker again
- The event publishes successfully once the broker recovers with no data lost
- No manual reconciliation was needed to catch the missed publish

![Order committing successfully but the message broker being down for thirty seconds the outbox row sitting unsent until the poller successfully reaches the broker again and the event publishing successfully once the broker recovers with no data lost](../images/spring-boot-microservices-a-to-z-transactional-outbox/1788417484291-315481712.png)

---

## 11. Error Handling & Troubleshooting

Most outbox issues trace back to a poller falling behind a stuck unsent row or a table growing without any cleanup.

| Problem | Likely Cause | Fix |
|---|---|---|
| Events publish with a noticeable delay | The poller interval is too long for the required freshness | Reduce the poller interval or switch to change data capture |
| An outbox row stays unsent indefinitely | A publishing error is not being retried automatically | Add retry logic around the publishing step for failed rows |
| The outbox table grows without bound | Sent rows are never cleaned up after successful publishing | Archive or delete sent rows on a regular schedule |
| Duplicate events reach downstream consumers | The poller republished a row already marked as sent | Ensure the sent flag update and publish happen atomically |

> **Note**
> 
> The transactional outbox only guarantees no lost events when the outbox insert and business write share the exact same local transaction.

---

## 12. Testing Performance & Security

### Testing

Verify a simulated broker outage still results in the event publishing once the broker becomes available again.

### Performance

Regularly archiving sent rows keeps the outbox table small and query performance predictable.

### Security

Restrict access to the outbox table since it can reveal sensitive business events before they are published.

---

## 13. Best Practices

- Write the outbox row inside the same transaction as the business change
- Retry publishing failures rather than leaving rows stuck unsent
- Archive or delete sent rows on a regular schedule
- Ensure sent flag updates and publishing happen atomically
- Monitor poller lag as a key operational health metric

### Key Takeaway

1. The transactional outbox guarantees events are never lost after a commit
2. It relies on a shared local transaction rather than a separate broker call
3. A separate publishing process turns outbox rows into real events
4. The next topic covers implementing the outbox pattern in detail

