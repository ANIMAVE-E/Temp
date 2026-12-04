# Outbox Pattern Implementation

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-outbox-pattern-implementation

*Implementing the outbox pattern means choosing how the pending rows get published since a polling reader and a change data capture reader are the two common approaches.*

![The transactional outbox covered why events need a reliable commit boundary while implementing it means choosing how the pending rows get published since a polling reader and a change data capture reader are the two common approaches](../images/spring-boot-microservices-a-to-z-outbox-pattern-implementation/1788417602901-221048163.png)

---

## 1. What is Outbox Pattern Implementation?

A polling reader queries the outbox table on a fixed interval for new rows.

A change data capture reader streams row inserts directly from the database log.

Both approaches must mark or delete rows once they are successfully published.

> 💡 **Definition**
> 
> Outbox pattern implementation is the choice between reader styles where a polling reader queries the outbox table on a fixed interval for new rows a change data capture reader streams row inserts directly from the database log and both approaches must mark or delete rows once they are successfully published.

---

## 2. Why Implementation Choice Matters

Polling the outbox table every few seconds regardless of actual write volume adds constant database load even during periods with no new events at all.

Using change data capture to stream rows as they are written instead avoids constant polling load while still delivering events with low latency.

### What Change Data Capture Provides

- Low latency event delivery without a fixed polling interval
- No constant database load during periods with little write activity
- A design that scales cleanly as write volume grows over time
- A clear upgrade path once a simple poller starts to strain

---

## 3. Analogy: Checking The Outbox Versus Watching It Live

Picture a mailroom that either checks the outbox every hour or watches it live where checking every hour is simple but delivers letters a little later and watching live delivers letters faster but needs more specialized equipment.

> 💡 **Analogy**
> 
> A mailroom that either checks the outbox every hour or watches it live has checking every hour be simple but deliver letters a little later. Watching live delivers letters faster but needs more specialized equipment to make that possible. A polling reader and a change data capture reader offer that same tradeoff for publishing events.

![A mailroom that either checks the outbox every hour or watches it live where checking every hour is simple but delivers letters a little later and watching live delivers letters faster but needs more specialized equipment](../images/spring-boot-microservices-a-to-z-outbox-pattern-implementation/1788417603457-391155907.png)

---

## 4. Core Concepts

A few core ideas define exactly how outbox implementation choices behave.

### 4.1 Polling Readers

A polling reader queries the outbox table on a fixed interval for new rows.

### 4.2 Change Data Capture Readers

A change data capture reader streams row inserts directly from the database log.

### 4.3 Marking Rows As Sent

Both approaches must mark or delete rows once they are successfully published.

![Core implementation ideas including a polling reader queries the outbox table on a fixed interval for new rows a change data capture reader streams row inserts directly from the database log and both approaches must mark or delete rows once they are successfully published](../images/spring-boot-microservices-a-to-z-outbox-pattern-implementation/1788417604041-707201828.png)

---

## 5. How It Works

A simple polling loop checks for unsent rows publishes them and only retries the ones that failed.

1. A poller runs on a fixed schedule and queries for unsent outbox rows
2. It publishes each found row to the event stream one at a time
3. On a successful publish it marks the row as sent in the same step
4. If publishing fails the row stays unsent and is retried on the next polling cycle

![Poller running on a fixed schedule and querying for unsent outbox rows it publishing each found row to the event stream one at a time on a successful publish it marking the row as sent in the same step and if publishing fails the row staying unsent and being retried on the next polling cycle](../images/spring-boot-microservices-a-to-z-outbox-pattern-implementation/1788417604643-360349721.png)

---

## 6. Architecture & Components

A production outbox implementation usually starts simple and can migrate to change data capture as volume grows.

- A scheduled poller for simple low volume implementations
- A change data capture tool such as Debezium for higher volume needs
- An idempotent publishing step handling retries safely
- Cleanup logic archiving or deleting rows once confirmed sent

| Reader Approach Choice | Tradeoff |
|---|---|
| Polling the outbox table every few seconds regardless of actual write volume | Adds constant database load even during periods with no new events at all |
| Using change data capture to stream rows as they are written instead | Avoids constant polling load while still delivering events with low latency |

---

## 7. Setup & Configuration

A simple scheduled poller needs only a fixed rate task querying for unsent rows.

**java**

```java
@Scheduled(fixedRate = 5000)
public void pollOutbox() {
    List<OutboxEvent> pending = outboxRepository.findUnsent();
    pending.forEach(this::publishAndMark);
}
```

This exact scheduled method checks the outbox table every five seconds and publishes any rows that are still marked unsent.

---

## 8. Basic Implementation

Publishing and marking a row as sent should happen together so a failure between the two steps never loses track of progress.

**java**

```java
private void publishAndMark(OutboxEvent event) {
    eventPublisher.publish(event.getPayload());
    outboxRepository.markSent(event.getId());
}
```

This exact method publishes the event and immediately marks it sent so a retry never republishes an already delivered event.

---

## 9. Advanced Concepts

Choosing fixed interval polling versus change data capture changes both latency and database load under real traffic.

### 9.1 Fixed Interval Polling

Polling the outbox table every few seconds regardless of actual write volume adds constant database load even during periods with no new events at all.

### 9.2 Change Data Capture

Using change data capture to stream rows as they are written instead avoids constant polling load while still delivering events with low latency.

![Polling the outbox table every few seconds regardless of actual write volume adding constant database load even during periods with no new events at all compared to using change data capture to stream rows as they are written instead which avoids constant polling load while still delivering events with low latency](../images/spring-boot-microservices-a-to-z-outbox-pattern-implementation/1788417605242-788702861.png)

---

## 10. Practical / Real-World Usage

Migrating from a simple poller to change data capture shows exactly how the pattern scales as traffic grows.

- A team starts with a simple poller and later hits scaling limits under high volume
- They migrate to change data capture using Debezium without changing producer code
- Event latency drops significantly while database load from polling disappears
- The migration required no changes to how services write outbox rows

![Team starting with a simple poller and later hitting scaling limits under high volume them migrating to change data capture using debezium without changing producer code and event latency dropping significantly while database load from polling disappears](../images/spring-boot-microservices-a-to-z-outbox-pattern-implementation/1788417605822-353180982.png)

---

## 11. Error Handling & Troubleshooting

Most implementation issues trace back to a stuck poller a growing table or duplicate publishing during a race between mark and publish.

| Problem | Likely Cause | Fix |
|---|---|---|
| Events publish with growing delay under load | The poller cannot keep up with a growing backlog | Increase poller frequency or migrate to change data capture |
| The outbox table grows without limit | Sent rows are never archived or deleted | Add a scheduled cleanup job for confirmed sent rows |
| An event publishes twice for the same row | A crash occurred between publish and marking the row sent | Use idempotent publishing so a duplicate publish is harmless |
| Change data capture stops delivering new events | The capture connector lost its position in the database log | Monitor and alert on connector health and log position |

> **Note**
> 
> The right implementation choice depends on write volume with polling suiting low volume and change data capture suiting high volume.

---

## 12. Testing Performance & Security

### Testing

Verify a simulated publish failure leaves the row unsent and correctly retries on the next cycle.

### Performance

Monitor poller lag and database load closely as write volume grows to know when to migrate to change data capture.

### Security

Restrict access to change data capture configuration since it can expose raw database log contents if misconfigured.

---

## 13. Best Practices

- Start with a simple poller for low volume services
- Migrate to change data capture once polling load becomes significant
- Make publishing idempotent to tolerate crashes mid step
- Clean up sent rows on a regular schedule
- Monitor connector health closely when using change data capture

### Key Takeaway

1. Outbox implementation comes down to polling versus change data capture
2. Polling is simple but adds constant database load
3. Change data capture scales better with lower latency and less load
4. The next topic covers idempotency needed to handle retries safely

