# Event Ordering

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-event-ordering-m34

*Event ordering asks whether messages arrive in the same sequence they were published since ordering guarantees are scoped narrowly rather than applied across a whole system.*

![Kafka and rabbitmq covered how two different brokers deliver messages while event ordering asks whether those messages arrive in the same sequence they were published since ordering guarantees are scoped narrowly rather than applied across a whole system](../images/spring-boot-microservices-a-to-z-event-ordering-m34/1788419886511-562207114.png)

---

## 1. What is Event Ordering?

Ordering is guaranteed only within a single partition or a single queue.

Events for the same entity must use the same partition key to stay ordered.

Parallel consumers processing different partitions can finish in any relative order.

> 💡 **Definition**
> 
> Event ordering is a scoped guarantee where ordering is guaranteed only within a single partition or a single queue events for the same entity must use the same partition key to stay ordered and parallel consumers processing different partitions can finish in any relative order.

---

## 2. Why Event Ordering Matters

Assuming ordering holds across the entire topic rather than per partition leads to subtle bugs when events for different entities interleave unexpectedly.

Scoping ordering expectations strictly to one partition key instead matches what the broker guarantees and avoids false assumptions.

### What Correctly Scoped Ordering Provides

- Correct assumptions that match what the broker promises
- Fewer subtle bugs caused by interleaved events across entities
- A design that scales through parallelism without losing per entity order
- Clear guidance for choosing partition keys during implementation

---

## 3. Analogy: A Single Checkout Lane

Picture a single checkout lane where customers are served in the order they lined up where a different lane at the same store has its own separate line and order and nothing guarantees customers across different lanes finish in any particular relative order.

> 💡 **Analogy**
> 
> A single checkout lane where customers are served in the order they lined up has a different lane at the same store have its own separate line and order. Nothing guarantees customers across different lanes finish in any particular relative order compared to each other. Event ordering works that same way scoped to one partition rather than the whole store.

![A single checkout lane where customers are served in the order they lined up where a different lane at the same store has its own separate line and order and nothing guarantees customers across different lanes finish in any particular relative order](../images/spring-boot-microservices-a-to-z-event-ordering-m34/1788419887499-84927983.png)

---

## 4. Core Concepts

A few core ideas define exactly how event ordering behaves.

### 4.1 Scoped To One Partition

Ordering is guaranteed only within a single partition or a single queue.

### 4.2 Consistent Partition Keys

Events for the same entity must use the same partition key to stay ordered.

### 4.3 No Cross Partition Guarantee

Parallel consumers processing different partitions can finish in any relative order.

![Core ordering ideas including ordering is guaranteed only within a single partition or a single queue events for the same entity must use the same partition key to stay ordered and parallel consumers processing different partitions can finish in any relative order](../images/spring-boot-microservices-a-to-z-event-ordering-m34/1788419888206-64956849.png)

---

## 5. How It Works

A shared partition key keeps related events together so the consumer sees them in their original written sequence.

1. Two related events for the same order are published one after another
2. Both events use the order id as their partition key
3. Both events land in the same partition in their original sequence
4. The consumer for that partition processes them strictly in the order they were written

![Two related events for the same order being published one after another both events using the order id as their partition key both events landing in the same partition in their original sequence and the consumer for that partition processing them strictly in the order they were written](../images/spring-boot-microservices-a-to-z-event-ordering-m34/1788419888917-892289267.png)

---

## 6. Architecture & Components

Event ordering depends on choosing a partition key that groups related events onto the same partition consistently.

- A consistent partition key derived from a stable entity identifier
- A single consumer per partition to preserve strict processing order
- Documentation clarifying which entity id defines the ordering scope
- Monitoring for partition skew that could concentrate too much load

| Ordering Assumption Choice | Tradeoff |
|---|---|
| Assuming ordering holds across the entire topic rather than per partition | Leads to subtle bugs when events for different entities interleave unexpectedly |
| Scoping ordering expectations strictly to one partition key instead | Matches what the broker guarantees and avoids false assumptions |

---

## 7. Setup & Configuration

Ensuring per entity ordering needs only a consistent partition key applied at every publish call for that entity.

**java**

```java
kafkaTemplate.send("order-status", order.getId(), pendingEvent);
kafkaTemplate.send("order-status", order.getId(), confirmedEvent);
kafkaTemplate.send("order-status", order.getId(), shippedEvent);
```

This exact code uses the order id as the partition key for every status event guaranteeing they land in order on the same partition.

---

## 8. Basic Implementation

A single threaded consumer per partition is the simplest way to guarantee strict in order processing.

**java**

```java
@KafkaListener(topics = "order-status", concurrency = "1")
public void onOrderStatusChanged(OrderStatusEvent event) {
    orderStatusService.applyStatusChange(event);
}
```

This exact listener processes events one at a time in order preserving the sequence guaranteed by the shared partition key.

---

## 9. Advanced Concepts

Choosing a broad ordering assumption versus a correctly scoped one changes whether subtle bugs appear as the system scales.

### 9.1 Assuming Topic Wide Ordering

Assuming ordering holds across the entire topic rather than per partition leads to subtle bugs when events for different entities interleave unexpectedly.

### 9.2 Scoping To One Partition Key

Scoping ordering expectations strictly to one partition key instead matches what the broker guarantees and avoids false assumptions.

![Assuming ordering holds across the entire topic rather than per partition leading to subtle bugs when events for different entities interleave unexpectedly compared to scoping ordering expectations strictly to one partition key instead which matches what the broker guarantees and avoids false assumptions](../images/spring-boot-microservices-a-to-z-event-ordering-m34/1788419889650-512332495.png)

---

## 10. Practical / Real-World Usage

A multi step status change shows exactly how a shared partition key keeps a sequence of related events correctly ordered.

- An order status updates from pending to confirmed then to shipped
- All three events use the same order id as their partition key
- The consumer applies the status changes in the exact original order
- No status update is ever applied out of sequence

![Order status updating from pending to confirmed then to shipped all three events using the same order id as their partition key and the consumer applying the status changes in the exact original order](../images/spring-boot-microservices-a-to-z-event-ordering-m34/1788419890416-757204133.png)

---

## 11. Error Handling & Troubleshooting

Most ordering issues trace back to an inconsistent partition key concurrent processing within one partition or a false assumption about scope.

| Problem | Likely Cause | Fix |
|---|---|---|
| Related events arrive out of order | Events used inconsistent or missing partition keys | Use the same stable entity id as the partition key consistently |
| Ordering breaks under high consumer concurrency | Multiple threads process the same partition concurrently | Limit concurrency to one consumer thread per partition |
| A downstream bug assumes global topic wide ordering | The consuming code was written with an incorrect ordering assumption | Correct the assumption to match per partition ordering only |
| One partition becomes a bottleneck | Too many entities share the same partition key value | Choose a partition key with better distribution while preserving grouping |

> **Note**
> 
> Event ordering only holds within the scope of a single partition or queue and never as a system wide guarantee.

---

## 12. Testing Performance & Security

### Testing

Verify a sequence of related events for the same entity always arrives and processes in their original order.

### Performance

Choosing partition keys with good distribution balances ordering guarantees against even load across partitions.

### Security

Ordering guarantees are not a security control on their own and should never be relied on to prevent replay or tampering.

---

## 13. Best Practices

- Use a consistent stable entity id as the partition key
- Limit concurrency to one consumer per partition where order matters
- Document exactly what ordering scope the system guarantees
- Balance partition key distribution against ordering needs
- Never assume ordering holds beyond a single partition or queue

### Key Takeaway

1. Event ordering is guaranteed only within a single partition or queue
2. Consistent partition keys keep related events correctly sequenced
3. Scoping expectations correctly avoids subtle interleaving bugs
4. The next topic covers duplicate events across both broker types

