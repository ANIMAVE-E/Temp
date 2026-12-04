# Consumer Group

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-consumer-group

*A consumer group is the shared identity that ties multiple consumer instances together so each partition ends up owned by exactly one member at a time.*

![A consumer instance needing a group identity with a shared group id tying multiple instances together so each partition is owned by exactly one member](../images/spring-boot-microservices-a-to-z-consumer-group/1788153309293-48266961.png)

---

## 1. What is a Consumer Group in Kafka?

A consumer group is the shared identity a set of consumer instances register under letting Kafka treat them as one coordinated logical group.

This is the fundamental identity mechanic already touched on implicitly in the partition and consumer topics earlier in this module.

Every partition a group is subscribed to ends up owned by exactly one member of that group at any given moment enabling genuine parallelism as the group scales.

The deeper rebalancing mechanics that handle group membership changing over time are covered fully in the dedicated consumer groups topic later in this module.

> 💡 **Definition**
> 
> A consumer group is the shared identity tying multiple consumer instances together so Kafka treats them as one logical group splitting partitions among them.

---

## 2. Why Consumer Groups Matter

A single consumer instance alone can only process as fast as one process allows.

A shared group identity lets multiple instances work together as one coordinated unit splitting the actual workload among themselves.

### What A Consumer Group Provides

- A shared identity letting Kafka treat several instances as one coordinated group
- Genuine parallelism as partitions are split among group members
- A guarantee that exactly one member owns any given partition at a time
- The foundation for the deeper rebalancing mechanics covered fully later in this module

---

## 3. Analogy: A Shift Team Assigned To One Desk

Think of a consumer group like a shift team assigned to one support desk where a shared team name ties every member together and each incoming ticket is handled by exactly one member of that team rather than everyone handling everything.

> 💡 **Analogy**
> 
> A shift team shares one team name that identifies them as working the same desk together. Each ticket that arrives is handled by exactly one team member rather than being duplicated across everyone. A consumer group plays that exact same coordinating identity role for Kafka consumers.

![A shift team assigned to one support desk with a shared team name and each ticket handled by exactly one team member](../images/spring-boot-microservices-a-to-z-consumer-group/1788153309854-366764039.png)

---

## 4. Core Concepts

A few core ideas define exactly what a consumer group's basic identity mechanic does.

### 4.1 Identified By A Shared Group Id

A consumer group is identified by a shared group id string that every member configures identically.

### 4.2 Enables Parallelism Across Instances

Sharing a group id lets multiple consumer instances process a topic's partitions in parallel rather than one instance handling everything alone.

### 4.3 One Partition One Owner At A Time

Within one consumer group each partition is owned by exactly one member at any given moment.

![Core consumer group ideas including identified by a shared group id enables parallelism across instances and one partition owned by one member at a time](../images/spring-boot-microservices-a-to-z-consumer-group/1788153310403-856907909.png)

---

## 5. How It Works

Sharing the exact same group id is what causes several instances to be treated as one coordinated group.

1. Several consumer instances are configured with the exact same group id
2. Kafka treats them as one logical consumer group
3. The topic's partitions are split among those group members
4. Each member processes only its own assigned partitions

![Several instances configured with the same group id treated as one logical group with partitions split among members each processing only its own](../images/spring-boot-microservices-a-to-z-consumer-group/1788153310987-848815009.png)

---

## 6. Architecture & Components

A consumer group's basic identity mechanic connects directly to several pieces earlier in this module.

- Consumer as the individual instance joining a group by configuring its group id
- Partition as what gets split among group members
- Replication covered in the next topic as a related but distinct broker level concept
- Consumer groups covered fully later this module for the deeper rebalancing mechanics

| Scope | Covered |
|---|---|
| Basic group identity and partition splitting | This topic |
| Rebalancing and assignment strategies as membership changes | Consumer groups covered fully later |

---

## 7. Setup & Configuration

Every instance of a logical consumer group configures the exact same group id.

**yaml**

```yaml
spring: kafka: consumer: group-id: inventory-service-group
```

Deploying several instances of this same service each with this identical group id joins them all to the exact same consumer group.

---

## 8. Basic Implementation

A group id can also be specified directly on a listener method rather than only through application wide configuration.

**java**

```java
@GroupListener(topic = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This method explicitly declares the group id it belongs to letting Kafka coordinate this listener alongside any other instance sharing that exact same group.

---

## 9. Advanced Concepts

This topic deliberately stays scoped to the basic identity mechanic rather than the deeper coordination handling group membership changes.

### 9.1 Basic Group Identity As The Foundation

This topic covers the basic group identity mechanic which forms the foundation for the coordination mechanics explored more deeply ahead.

### 9.2 Deeper Rebalancing Covered Later

Handling what happens when group membership changes over time is covered fully as its own dedicated consumer groups topic later in this module.

![Basic group identity covered here as the foundation for coordination with deeper rebalancing mechanics covered fully later as consumer groups handling membership changes](../images/spring-boot-microservices-a-to-z-consumer-group/1788153311569-523187224.png)

---

## 10. Practical / Real-World Usage

An inventory service scaled to four instances shows exactly how a shared group id enables genuine parallel processing.

- The inventory service is scaled to four separate instances
- All four are configured with the exact same group id
- The topic's six partitions are split fairly across those four instances
- Every message is processed by exactly one instance rather than duplicated across all four

![The inventory service scaled to four instances all sharing the same group id with six partitions split fairly across them](../images/spring-boot-microservices-a-to-z-consumer-group/1788153312120-156477029.png)

---

## 11. Error Handling & Troubleshooting

Most consumer group related problems at this basic level come from a mismatched or missing group id.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two instances of the same service both process every message | They were accidentally configured with different group ids | Give every instance of the same logical service the exact same group id |
| Two independent services never receive the same event separately | They were accidentally configured with the same group id | Use a distinct group id for each independent service |
| Scaling out a service does not increase throughput | Instance count already exceeds available partitions | Increase partition count or reduce redundant instances |
| A consumer never joins any group at all | No group id was configured for that specific consumer | Configure a group id explicitly as shown in the setup section |

> **Note**
> 
> Every instance of the same logical service must share the exact same group id to be treated as one coordinated consumer group. A mismatched group id silently turns intended parallelism into unintended duplication.

---

## 12. Testing Performance & Security

### Testing

Verify that scaling instance count within one consumer group distributes work rather than duplicating it.

### Performance

A consumer group's genuine parallelism is directly bounded by the topic's partition count as already flagged in the partition topic.

### Security

Every member of a consumer group needs the same proper authentication to the Kafka cluster as any individual consumer.

---

## 13. Best Practices

- Give every instance of the same logical service the exact same group id
- Use a distinct group id for each independent service
- Keep instance count aligned with partition count for full parallelism
- Document which services belong to which consumer group for future discoverability
- Learn the deeper rebalancing mechanics covered later before operating at genuine scale

### Key Takeaway

1. A consumer group is the shared identity tying multiple consumer instances together
2. It enables genuine parallelism by splitting a topic's partitions among its members
3. Each partition is owned by exactly one member of the group at any given moment
4. The deeper rebalancing mechanics for handling membership changes are covered fully later this module

