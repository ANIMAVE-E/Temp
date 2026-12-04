# Message Ordering

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-message-ordering

*Message ordering describes whether messages are processed in the exact sequence they were sent which is commonly guaranteed within a single queue or partition but not globally across parallel ones.*

![A single queue or partition with order commonly preserved within it but not guaranteed across parallel partitions](../images/spring-boot-microservices-a-to-z-message-ordering/1788113352752-739988912.png)

---

## 1. What is Message Ordering?

Message ordering describes whether messages are guaranteed to be processed in the exact same sequence they were originally sent.

Within a single queue ordering is commonly preserved reflecting the first in first out property already briefly mentioned in that earlier topic.

Across multiple partitions or multiple consumers within a consumer group global ordering is generally not guaranteed since different partitions process independently in parallel.

Only ordering within a single partition or per a specific key is typically guaranteed which directly trades off against the parallelism.

> 💡 **Definition**
> 
> Message ordering describes whether messages process in their original sequence commonly guaranteed within one partition but not globally across parallel ones.

---

## 2. Why Message Ordering Matters

Some sequences of events depend on being processed in their original order such as a created event needing to arrive before an update or delete event for the same entity.

Processing those out of order can leave a consumer in a inconsistent state.

### What Understanding Message Ordering Provides

- Clarity on exactly what ordering guarantee a given destination provides
- Awareness that parallelism through consumer groups trades off against strict global ordering
- A practical technique of partitioning by key to preserve order for related events
- Protection against inconsistent consumer state from out of order processing

---

## 3. Analogy: A Single Lane Versus A Multi Lane Highway

Think of a single queue like a single lane road where cars stay in their relative order while multiple parallel partitions are like a multi lane highway where a car in one lane is not truly ordered relative to a car in another lane even though both are moving forward.

> 💡 **Analogy**
> 
> Cars in a single lane naturally stay in the order they entered it. Cars spread across several lanes on a highway have no such guaranteed relationship to each other. Message ordering plays that exact same role where a single partition preserves order but parallel partitions do not guarantee order between them.

![A road with a single lane where cars stay in relative order compared to a multi lane highway where cars in different lanes are not truly ordered](../images/spring-boot-microservices-a-to-z-message-ordering/1788113353304-976694500.png)

---

## 4. Core Concepts

A few core ideas define exactly what ordering guarantee applies where.

### 4.1 Per Partition Ordering Guaranteed

Ordering is commonly guaranteed within a single queue or a single partition.

### 4.2 Global Ordering Not Guaranteed

Ordering across multiple parallel partitions or consumers within a consumer group is generally not guaranteed.

### 4.3 Partition By Key For Related Events

Partitioning by a shared key such as an entity id keeps related events ordered relative to each other while still allowing overall parallelism.

![Core message ordering ideas including per partition ordering commonly guaranteed global ordering not guaranteed and partition by key for related events](../images/spring-boot-microservices-a-to-z-message-ordering/1788113353868-60382519.png)

---

## 5. How It Works

Keying related events by the same value routes them all to the exact same partition preserving their order.

1. Related events for one entity are published in sequence
2. They are keyed by that same entity id
3. All of them land in the exact same partition or queue
4. They are processed in their original order as a direct result

![Related events for one entity keyed by the same entity id landing in the same partition and processed in their original order](../images/spring-boot-microservices-a-to-z-message-ordering/1788113354449-333043531.png)

---

## 6. Architecture & Components

Message ordering interacts directly with several mechanisms earlier in this module.

- Queue as the destination type commonly preserving order
- Consumer groups whose parallelism trades off against strict global ordering
- Partitioning by a shared key as the practical technique for preserving per entity order
- Duplicate messages covered in the next topic as a related but distinct reliability concern

| Scope | Ordering Guarantee |
|---|---|
| Within one partition or queue | Commonly preserved |
| Across multiple parallel partitions | Not guaranteed |

---

## 7. Setup & Configuration

A producer specifies a key when publishing to ensure related messages land in the same partition.

**java**

```java
broker.send("order.events.topic", orderId, orderEventMessage);
```

Passing the orderId as the key ensures every event for that specific order consistently lands in the same partition preserving their relative order.

---

## 8. Basic Implementation

A consumer processing keyed events naturally sees them in their original order for a given entity.

**java**

```java
@GroupListener(topic = "order.events.topic", groupId = "order-lifecycle-group")
public void onOrderEvent(OrderEventMessage event) { orderStateMachine.apply(event);
}
```

Since every event for a given order is keyed to the same partition this state machine already sees created updated and deleted events in their correct original sequence.

---

## 9. Advanced Concepts

Out of order processing can break a consumer's internal state for a specific entity.

### 9.1 The Out Of Order Risk

Processing a deleted event before its corresponding updated event leaves a consumer in a inconsistent state operating on data that should no longer exist.

### 9.2 Keying By Entity Id Prevents It

Keying by the entity id preserves the strict sequence per entity avoiding this exact inconsistency while still allowing overall parallelism across different entities.

![Created updated and deleted events processed out of order leaving an inconsistent state compared to keying by entity id preserving strict sequence per entity](../images/spring-boot-microservices-a-to-z-message-ordering/1788113355017-270032540.png)

---

## 10. Practical / Real-World Usage

An order lifecycle shows exactly why keying by entity id matters for correctness.

- An order goes through created updated and cancelled events over its lifecycle
- Every one of those events is keyed by the same order id
- All of them consistently land in the same partition preserving their order
- The consumer never sees a cancelled event arrive before its corresponding created event

![Order created updated and cancelled events keyed by order id so all land in the same partition and the consumer never sees cancelled before created](../images/spring-boot-microservices-a-to-z-message-ordering/1788113355582-353418504.png)

---

## 11. Error Handling & Troubleshooting

Most message ordering related problems come from missing keys or assuming global ordering that was never guaranteed.

| Problem | Likely Cause | Fix |
|---|---|---|
| Events for the same entity arrive out of their original order | No key was used routing them to different partitions unpredictably | Key related events by a shared entity id as covered in the setup section |
| A team assumes strict global ordering across an entire topic | The distinction between per partition and global ordering was not understood | Design around per partition ordering rather than assuming a global guarantee |
| Adding more consumer instances breaks expected ordering | Increased parallelism spread related events across more partitions | Verify the same key still routes related events to the same partition consistently |
| A consumer ends up in an inconsistent state for one entity | Out of order processing for that specific entity's events | Apply consistent keying to guarantee that entity's own event order |

> **Note**
> 
> Global ordering across a topic is never guaranteed by default. Key related events by a shared identifier to preserve their relative order while still allowing overall parallelism.

---

## 12. Testing Performance & Security

### Testing

Deliberately test a sequence of related events to verify they arrive and process in their original order when keyed consistently.

### Performance

Requiring strict ordering for a broad set of events limits how much parallelism can be applied compared to unordered processing.

### Security

Out of order processing of security relevant events such as a permission change could itself introduce a genuine security gap worth considering carefully.

---

## 13. Best Practices

- Key related events by a shared identifier to preserve their relative order
- Never assume global ordering across an entire topic without an explicit guarantee
- Design consumers to tolerate the ordering guarantee they have
- Balance strict ordering needs against the parallelism a system needs
- Test ordering explicitly for any sequence where correctness depends on it

### Key Takeaway

1. Message ordering is commonly guaranteed within one partition or queue
2. Global ordering across parallel partitions or consumer groups is not guaranteed
3. Keying related events by a shared identifier preserves their per entity order
4. This directly trades off against the parallelism benefit covered in the consumer groups topic

