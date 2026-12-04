# Offset

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-offset

*An offset is the sequential position identifier assigned to each message within one partition letting a consumer track exactly where it has read up to.*

![A message appended to a partition assigned a sequential ever increasing offset unique only within that one partition](../images/spring-boot-microservices-a-to-z-offset/1788152979510-586224752.png)

---

## 1. What is an Offset?

An offset is a simple ever increasing integer assigned to each message within one specific partition.

It is unique only within its own partition rather than globally unique across the entire topic.

A consumer tracks its own current offset per partition to know exactly where it has read up to which is precisely the mechanism making replay possible already flagged in the Kafka fundamentals topic's retention discussion.

This offset tracking underlies auto commit and manual commit covered as dedicated topics later in this module.

> 💡 **Definition**
> 
> An offset is a sequential ever increasing integer identifying a message's position within one partition unique only within that partition.

---

## 2. Why Offsets Matter

Without a position marker a consumer would have no reliable way to know exactly where it left off reading a partition.

Offset tracking is precisely what enables Kafka's retention and replay capabilities to function in practice.

### What Offsets Provide

- A precise position marker for exactly where a consumer has read up to
- The concrete mechanism enabling replay already flagged in the fundamentals topic
- Independent tracking per consumer group for the same underlying partition
- The foundation for auto commit and manual commit covered later in this module

---

## 3. Analogy: A Page Number In A Bound Volume

Continuing the newspaper archive from the topic discussion think of an offset like a page number within one specific section's bound volume where two different readers can each bookmark their own page independently without affecting the other's position.

> 💡 **Analogy**
> 
> Two readers of the same bound archive volume can each keep their own separate bookmark without interfering with each other. One reader being on page fifty says nothing about where the other reader's bookmark sits. An offset plays that exact same independent position tracking role for a consumer.

![A bound archive volume for one section with a page number and two different readers bookmarking their own page independently](../images/spring-boot-microservices-a-to-z-offset/1788152980101-159107238.png)

---

## 4. Core Concepts

A few core ideas define exactly how an offset behaves.

### 4.1 Sequential Ever Increasing Integer

An offset is simply a sequential ever increasing integer scoped to one specific partition.

### 4.2 Consumer Tracks Its Own Current Offset

A consumer keeps track of its own current offset for each partition it reads from.

### 4.3 Different Groups Maintain Independent Offsets

Different consumer groups maintain completely independent offsets even when reading the exact same partition.

![Core offset ideas including sequential ever increasing integer per partition consumer tracking its own current offset and different consumer groups maintaining independent offsets](../images/spring-boot-microservices-a-to-z-offset/1788152980690-419517974.png)

---

## 5. How It Works

A consumer's offset advances forward as it successfully processes each message.

1. A consumer reads a message at a given offset
2. Processing completes successfully
3. The offset advances to the next position
4. The next read continues from that new offset

![A consumer reading a message at a given offset with successful processing advancing the offset to the next position for the next read](../images/spring-boot-microservices-a-to-z-offset/1788152981270-553401924.png)

---

## 6. Architecture & Components

An offset is the position tracking mechanism sitting underneath every consumer's interaction with a partition.

- Partition as what an offset is scoped to and tracks position within
- Consumer group as what maintains its own independent set of offsets
- Auto commit and manual commit covered later in this module as how offsets get persisted
- Offset management covered later in this module as a dedicated deeper treatment of this topic

| Scope | Uniqueness |
|---|---|
| Within one partition | Sequential and unique |
| Across the whole topic | Not unique since each partition has its own sequence |

---

## 7. Setup & Configuration

A consumer's starting offset behavior is configured through its consumer properties.

**yaml**

```yaml
spring: kafka: consumer: auto-offset-reset: earliest
```

This tells the consumer to start from the earliest available offset when no previously committed offset exists for it yet.

---

## 8. Basic Implementation

A consumer method can inspect its own current offset directly.

**java**

```java
@GroupListener(topic = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message, @Header(KafkaHeaders.OFFSET) long offset) { inventoryService.reserveStock(message.getOrderId());
}
```

This method receives the exact offset of the message it is currently processing letting it be logged or inspected directly if needed.

---

## 9. Advanced Concepts

Rewinding an offset deliberately unlocks replay while normal forward reading only ever sees new data.

### 9.1 Rewinding To An Earlier Offset

A consumer can rewind to an earlier offset to replay already retained history in the Kafka fundamentals topic.

### 9.2 Normal Forward Only Reading

Normal forward only reading instead processes only new incoming messages without ever revisiting older data.

![A consumer rewinding to an earlier offset replaying already retained history compared to normal forward only reading processing only new incoming messages](../images/spring-boot-microservices-a-to-z-offset/1788152981852-993647706.png)

---

## 10. Practical / Real-World Usage

Two different consumer groups reading the same topic show exactly how independent offset tracking works in practice.

- An analytics group and a fraud group both read the exact same order events topic
- The analytics group's offset sits at fifty
- The fraud group's offset sits at two hundred completely independently
- Neither group's position ever affects the other's independent progress

![An analytics group and fraud group reading the same topic with independent offsets at fifty and two hundred completely unaffected by each other](../images/spring-boot-microservices-a-to-z-offset/1788152982404-73588893.png)

---

## 11. Error Handling & Troubleshooting

Most offset related problems come from confusing per partition scope or committing offsets incorrectly.

| Problem | Likely Cause | Fix |
|---|---|---|
| A message appears to be reprocessed unexpectedly | The offset was not committed properly after successful processing | Verify commit behavior as covered fully in the acknowledgement modes topic later |
| Messages seem skipped entirely for a new consumer group | The auto offset reset was configured to start from the latest rather than earliest | Review the auto offset reset configuration as shown in the setup section |
| A team assumes offsets are globally unique across an entire topic | The per partition scope was not understood | Remember offsets are unique only within their own specific partition |
| Replaying old data fails to return expected results | The retention period had already expired for that older offset range | Verify the retention window still covers the offsets being replayed |

> **Note**
> 
> An offset is unique only within its own partition. The same numeric offset value can appear independently in every other partition of the same topic.

---

## 12. Testing Performance & Security

### Testing

Verify that offset progression behaves correctly across both successful processing and simulated failures.

### Performance

Committing offsets too frequently can add overhead while committing too infrequently risks more reprocessing after a crash.

### Security

Offset data itself carries no sensitive payload but access to manipulate it should still be restricted to authorized consumers.

---

## 13. Best Practices

- Understand offsets are scoped to a single partition rather than an entire topic
- Configure auto offset reset deliberately for how a new consumer group should behave
- Commit offsets only after processing succeeds
- Use offset rewinding deliberately for genuine replay needs rather than by accident
- Monitor consumer group offset lag to detect a struggling consumer

### Key Takeaway

1. An offset is a sequential integer identifying a message's position within one partition
2. It is unique only within that partition rather than across the whole topic
3. A consumer tracks its own offset letting different groups progress independently
4. This mechanism is precisely what makes Kafka's replay capability work

