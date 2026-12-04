# Duplicate Event Handling

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-duplicate-event-handling

*Duplicate event handling applies idempotency specifically to event consumers since message brokers often guarantee at least once delivery not exactly once.*

![Idempotency covered making an operation safe to repeat while duplicate event handling applies that same idea specifically to event consumers since message brokers often guarantee at least once delivery not exactly once](../images/spring-boot-microservices-a-to-z-duplicate-event-handling/1788418231141-786270970.png)

---

## 1. What is Duplicate Event Handling?

Every event carries a unique identifier assigned at produce time.

A consumer records processed event ids before or during handling.

An event with an already seen id is skipped without reprocessing.

> 💡 **Definition**
> 
> Duplicate event handling is a consumer practice where every event carries a unique identifier assigned at produce time a consumer records processed event ids before or during handling and an event with an already seen id is skipped without reprocessing.

---

## 2. Why Duplicate Event Handling Matters

Assuming a message broker will never redeliver the same event twice leaves consumers exposed to duplicate processing when redelivery eventually happens.

Tracking processed event ids in every consumer regardless of broker guarantees instead protects against duplicates no matter what the broker delivers in practice.

### What Consumer Side Deduplication Provides

- Protection that does not depend on broker delivery guarantees alone
- Safety against redelivery caused by consumer crashes or timeouts
- Consistent behavior regardless of which broker technology is used
- A defense that works even when at least once delivery is the only option

---

## 3. Analogy: A Mail Carrier Delivering Twice To Be Safe

Picture a mail carrier who sometimes delivers the same letter twice to be safe where the household keeps a record of letters already opened by their tracking number and a second copy of the same letter is set aside rather than acted on again.

> 💡 **Analogy**
> 
> A mail carrier who sometimes delivers the same letter twice to be safe has the household keep a record of letters already opened by their tracking number. A second copy of the same letter is set aside rather than acted on again since it was already handled. Duplicate event handling gives a consumer that same protective record keeping.

![A mail carrier who sometimes delivers the same letter twice to be safe where the household keeps a record of letters already opened by their tracking number and a second copy of the same letter is set aside rather than acted on again](../images/spring-boot-microservices-a-to-z-duplicate-event-handling/1788418231791-351283891.png)

---

## 4. Core Concepts

A few core ideas define exactly how duplicate event handling behaves.

### 4.1 Unique Event Identifiers

Every event carries a unique identifier assigned at produce time.

### 4.2 Recording Processed Ids

A consumer records processed event ids before or during handling.

### 4.3 Skipping Known Duplicates

An event with an already seen id is skipped without reprocessing.

![Core duplicate handling ideas including every event carries a unique identifier assigned at produce time a consumer records processed event ids before or during handling and an event with an already seen id is skipped without reprocessing](../images/spring-boot-microservices-a-to-z-duplicate-event-handling/1788418232462-394356007.png)

---

## 5. How It Works

A check against a processed events store decides whether an incoming event is new or a redelivered duplicate.

1. A consumer receives an event carrying a unique event id
2. The consumer checks a processed events store for that id
3. If the id is new the consumer processes the event and records the id
4. If the id was already seen the consumer skips processing entirely

![Consumer receiving an event carrying a unique event id the consumer checking a processed events store for that id if the id is new the consumer processing the event and recording the id and if the id was already seen the consumer skipping processing entirely](../images/spring-boot-microservices-a-to-z-duplicate-event-handling/1788418233108-371882246.png)

---

## 6. Architecture & Components

Consumer side deduplication needs a store of processed ids checked atomically alongside the actual processing step.

- A unique event id assigned by the producer for every event
- A processed events store recording ids the consumer has already handled
- An atomic check and process step preventing a race between duplicates
- An expiry policy for old event ids no longer needed for deduplication

| Delivery Assumption Choice | Tradeoff |
|---|---|
| Assuming a message broker will never redeliver the same event twice | Leaves consumers exposed to duplicate processing when redelivery eventually happens |
| Tracking processed event ids in every consumer regardless of broker guarantees instead | Protects against duplicates no matter what the broker delivers in practice |

---

## 7. Setup & Configuration

Storing processed event ids needs only a small table keyed by the event identifier assigned at produce time.

**sql**

```sql
CREATE TABLE processed_events (
    event_id VARCHAR PRIMARY KEY,
    processed_at TIMESTAMP DEFAULT now()
);
```

This exact table gives a consumer a place to record which event ids it has already handled before processing a new one.

---

## 8. Basic Implementation

Checking the processed events table before handling an incoming message is the core mechanic behind consumer side deduplication.

**java**

```java
@KafkaListener(topics = "order-events")
public void onOrderEvent(OrderEvent event) {
    if (processedEventsRepository.exists(event.eventId())) return;
    handleOrderEvent(event);
    processedEventsRepository.save(event.eventId());
}
```

This exact listener checks for an already processed event id before handling the message preventing duplicate processing on redelivery.

---

## 9. Advanced Concepts

Choosing to trust broker guarantees versus tracking duplicates in the consumer changes whether redelivery ever causes real harm.

### 9.1 Trusting Broker Guarantees

Assuming a message broker will never redeliver the same event twice leaves consumers exposed to duplicate processing when redelivery eventually happens.

### 9.2 Consumer Side Tracking

Tracking processed event ids in every consumer regardless of broker guarantees instead protects against duplicates no matter what the broker delivers in practice.

![Assuming a message broker will never redeliver the same event twice leaving consumers exposed to duplicate processing when redelivery eventually happens compared to tracking processed event ids in every consumer regardless of broker guarantees instead which protects against duplicates no matter what the broker delivers in practice](../images/spring-boot-microservices-a-to-z-duplicate-event-handling/1788418233792-467903530.png)

---

## 10. Practical / Real-World Usage

A consumer crash right before acknowledgment shows exactly how deduplication prevents a redelivered event from causing harm.

- A consumer crashes right after processing an event but before acknowledging it
- The broker redelivers the same event once the consumer restarts
- The consumer recognizes the event id and skips reprocessing it again
- No duplicate side effect occurs despite the redelivered message

![Consumer crashing right after processing an event but before acknowledging it the broker redelivering the same event once the consumer restarts and the consumer recognizing the event id and skipping reprocessing it again](../images/spring-boot-microservices-a-to-z-duplicate-event-handling/1788418234407-985940555.png)

---

## 11. Error Handling & Troubleshooting

Most duplicate handling issues trace back to a missing event id a race condition or a store that grows without cleanup.

| Problem | Likely Cause | Fix |
|---|---|---|
| An event is processed twice despite deduplication logic | The check and process steps are not performed atomically | Make the check and process steps atomic against the same event id |
| Some events lack a usable unique identifier | The producer never assigns a stable id to published events | Require every producer to assign a stable unique event id |
| The processed events store grows without limit | Old event ids are never expired or cleaned up | Add an expiry policy for event ids past a reasonable retention window |
| Two consumer instances both process the same event | A race condition exists between concurrent consumer instances | Use a database constraint to guarantee only one instance wins the check |

> **Note**
> 
> Duplicate event handling only protects a consumer reliably when the id check and the processing step happen as one atomic unit.

---

## 12. Testing Performance & Security

### Testing

Verify sending the same event twice results in exactly one processed effect rather than two.

### Performance

A single indexed lookup against processed event ids adds negligible overhead per message.

### Security

Validate event content even after deduplication since a duplicate check alone does not confirm the event is trustworthy.

---

## 13. Best Practices

- Require every producer to assign a stable unique event id
- Make the check and process step atomic against duplicates
- Expire old processed event ids past a reasonable retention window
- Never assume broker delivery guarantees alone prevent duplicates
- Test explicit redelivery scenarios for every event consumer

### Key Takeaway

1. Duplicate event handling protects consumers from redelivered events
2. A unique event id and a processed events store make deduplication possible
3. Consumer side tracking works regardless of broker delivery guarantees
4. The next topic covers designing retry safe operations more broadly

