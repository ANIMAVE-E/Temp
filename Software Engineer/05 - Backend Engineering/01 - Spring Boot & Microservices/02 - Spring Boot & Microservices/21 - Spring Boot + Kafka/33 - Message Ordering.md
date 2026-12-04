# Message Ordering

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-message-ordering-m21

*Message ordering as a general guarantee narrows in Kafka to strict order only within a single partition where key choice determines exactly what scope stays ordered.*

![Message ordering general guarantee with Kafka ordering only within a partition where key choice determines ordering scope](../images/spring-boot-microservices-a-to-z-message-ordering-m21/1788156167326-148213632.png)

---

## 1. What is Message Ordering in Kafka?

Kafka guarantees strict ordering only within a single partition never across an entire topic.

Records sharing the same key always land on the same partition preserving their relative order.

Records with different keys or a null key carry no ordering guarantee relative to each other.

> 💡 **Definition**
> 
> Message ordering in Kafka is the guarantee that records within a single partition are delivered in the exact order they were produced with no such guarantee across different partitions.

---

## 2. Why Message Ordering Matters

Many workflows depend on seeing events in the correct sequence such as an order created before it can be cancelled.

Understanding partition scoped ordering lets a team design keys that preserve the sequences that matter.

### What Message Ordering Provides

- Strict sequential delivery within a single partition
- A predictable way to preserve order for a specific entity via its key
- Parallelism across partitions without cross partition ordering claims
- A clear mental model for designing correct event driven workflows

---

## 3. Analogy: A Single File Line

Picture a single file line at one counter where strict order is guaranteed within that one line but multiple counters running in parallel have no shared order.

> 💡 **Analogy**
> 
> A single file line at one counter guarantees strict order within that one line. Multiple counters running in parallel have no shared order between them even though each individual line stays perfectly ordered. Kafka partitions behave the exact same way.

![A single file line at one counter with strict order guaranteed within that one line but multiple counters running in parallel having no shared order](../images/spring-boot-microservices-a-to-z-message-ordering-m21/1788156167900-254908322.png)

---

## 4. Core Concepts

A few core ideas define exactly how message ordering behaves in Kafka.

### 4.1 Ordering Is Strict Only Within A Partition

Ordering is strict only within a single partition never spanning the whole topic.

### 4.2 Same Key Lands On Same Partition

Records with the same key always land on the same partition preserving their relative order.

### 4.3 Non Blocking Retry Can Loosen Ordering

Non blocking retry topics can loosen strict ordering since a retried record moves to a different topic temporarily.

![Core message ordering ideas including ordering is strict only within a single partition records with the same key land on the same partition and non blocking retry can loosen ordering](../images/spring-boot-microservices-a-to-z-message-ordering-m21/1788156168465-358623892.png)

---

## 5. How It Works

Key based partitioning is what delivers the ordering guarantee for a given entity.

1. A producer sends records with a key
2. The same partition is assigned for every matching key
3. A consumer reads that partition sequentially
4. Order is preserved for that specific key

![Producer sending records with a key with same partition assigned for every matching key consumer reading that partition sequentially and order preserved for that specific key](../images/spring-boot-microservices-a-to-z-message-ordering-m21/1788156169048-359055669.png)

---

## 6. Architecture & Components

Ordering sits directly on top of the partitioning mechanics elsewhere in this module.

- Partitioner as what maps a key to a partition
- Partition as the actual unit of strict ordering
- Consumer as what reads a partition sequentially
- Retry topics as a mechanism that can loosen strict ordering

| Key Choice | Ordering Outcome |
|---|---|
| Null key | Records round robin across partitions giving no ordering guarantee |
| Consistent key per entity | Strict ordering preserved for that entity |

---

## 7. Setup & Configuration

No special configuration is needed beyond choosing a consistent key when producing records.

**java**

```java
kafkaTemplate.send("order.events", orderId, orderPlacedMessage);
```

This exact call uses orderId as the key guaranteeing every event for that order lands on the exact same partition.

---

## 8. Basic Implementation

A listener consuming an ordered stream needs no special code beyond trusting the partition's natural sequence.

**java**

```java
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.applyInOrder(message);
}
```

This exact listener relies entirely on the partition's sequential delivery rather than any manual ordering logic.

---

## 9. Advanced Concepts

Key choice is the single most important decision affecting exactly what ordering guarantee an application gets.

### 9.1 Null Key Records

Null key records round robin across partitions giving no ordering guarantee across those records.

### 9.2 Consistent Key

A consistent key instead preserves strict ordering for that entity across every related record.

![Null key records round robin across partitions giving no ordering guarantee compared to consistent key instead giving strict ordering preserved for that entity](../images/spring-boot-microservices-a-to-z-message-ordering-m21/1788156169619-570586273.png)

---

## 10. Practical / Real-World Usage

Order events keyed by order id shows exactly how correct ordering is achieved in practice.

- Order events are keyed by order id
- Created updated and cancelled events always land on the same partition
- The inventory service never sees them out of order
- Different orders can still process fully in parallel across other partitions

![Order events keyed by order id with created updated and cancelled always same partition so inventory service never sees them out of order](../images/spring-boot-microservices-a-to-z-message-ordering-m21/1788156170181-301318231.png)

---

## 11. Error Handling & Troubleshooting

Most ordering related issues trace back to an inconsistent or missing key choice.

| Problem | Likely Cause | Fix |
|---|---|---|
| Related events appear processed out of order | A null key or inconsistent key choice | Use a consistent key representing the actual entity |
| Ordering breaks after a retry | Non blocking retry topics moving a record temporarily elsewhere | Switch to blocking retry if strict ordering is essential |
| Ordering seems fine locally but breaks under load | Multiple partitions were assumed to share ordering | Confirm the workflow only depends on ordering within one partition |
| Scaling consumers appears to reorder events | A misunderstanding about partition level scope | Clarify that ordering is per partition not per consumer instance |

> **Note**
> 
> Kafka never guarantees ordering across an entire topic only within a single partition.

---

## 12. Testing Performance & Security

### Testing

Verify a sequence of related events sharing a key arrive and process in the correct order.

### Performance

Choosing a low cardinality key can create hot partitions limiting the very parallelism Kafka is designed to offer.

### Security

Message ordering introduces no new security surface beyond the standard partitioning mechanics elsewhere in this module.

---

## 13. Best Practices

- Choose a key that represents the actual entity needing ordering
- Avoid null keys whenever any ordering guarantee is needed
- Document which workflows depend on partition level ordering
- Prefer blocking retry when strict ordering is truly essential
- Balance key cardinality against the risk of hot partitions

### Key Takeaway

1. Kafka guarantees strict ordering only within a single partition
2. Records sharing the same key land on the same partition
3. Key choice is the primary lever for achieving correct ordering
4. Non blocking retry can loosen that ordering under certain configurations

