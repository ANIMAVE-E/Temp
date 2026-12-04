# Partition

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-partition

*A partition is the fundamental unit a Kafka topic is split into each an independent strictly ordered append only log distributed across brokers for scale.*

![A topic split into smaller units with each partition an independent strictly ordered log distributed across brokers for scale](../images/spring-boot-microservices-a-to-z-partition/1788152896726-498584740.png)

---

## 1. What is a Partition?

A partition is the fundamental unit a Kafka topic is split into physically.

Each partition is its own independent strictly ordered append only log which is precisely where the per partition ordering guarantee already discussed generally in the message ordering topic of the earlier messaging module comes from concretely.

Partitions are distributed across the brokers in the cluster enabling the horizontal scalability already flagged in the Kafka fundamentals topic.

Each message within a specific partition gets a sequential offset which is covered fully as its own dedicated topic right after this one.

> 💡 **Definition**
> 
> A partition is an independent strictly ordered append only log that a Kafka topic is physically split into and distributed across brokers.

---

## 2. Why Partitions Matter

A single unsplit log could never scale beyond what one broker could handle alone.

Splitting a topic into multiple partitions distributed across brokers directly enables both horizontal scalability and consumer parallelism.

### What Partitions Provide

- Horizontal scalability by spreading a topic across multiple brokers
- The concrete mechanism behind per partition ordering already discussed generally in an earlier module
- Increased consumer parallelism as more partitions allow more instances to work simultaneously
- The physical foundation offset covered in the very next topic tracks position within

---

## 3. Analogy: Lanes On A Multi Lane Highway

Continuing the multi lane highway from the message ordering topic think of a partition like one specific lane where cars within that lane stay in their relative order even though cars across different lanes are not truly ordered relative to each other.

> 💡 **Analogy**
> 
> Cars within a single lane stay in their relative order while cars in different lanes have no guaranteed relationship to each other. A partition plays that exact same role as one lane in Kafka's overall highway keeping strict order only within itself.

![A multi lane highway with each lane an independent strictly ordered queue of cars staying in their relative order](../images/spring-boot-microservices-a-to-z-partition/1788152897270-17210531.png)

---

## 4. Core Concepts

A few core ideas define exactly how a partition behaves.

### 4.1 An Independent Append Only Log

Each partition is its own independent append only log completely separate from every other partition of the same topic.

### 4.2 More Partitions Enable More Parallelism

More partitions allow more members of a consumer group to work simultaneously since each partition is owned by only one member at a time.

### 4.3 Set At Topic Creation Time

Partition count is typically set when a topic is first created and changing it later carries real consequences.

![Core partition ideas including an independent append only log more partitions enabling more consumer parallelism and partition count set at topic creation time](../images/spring-boot-microservices-a-to-z-partition/1788152897820-967876857.png)

---

## 5. How It Works

A message is assigned to exactly one partition and consumer group members split ownership of those partitions among themselves.

1. A producer sends a message
2. It is assigned to one specific partition of the topic
3. It is appended to the end of that partition's own log
4. Consumer group members split the topic's partitions among themselves for parallel processing

![A producer sending a message assigned to one specific partition appended to its log with consumer group members splitting partitions among themselves](../images/spring-boot-microservices-a-to-z-partition/1788152898387-885212668.png)

---

## 6. Architecture & Components

A partition is the physical unit connecting topic broker and consumer group together.

- Topic as what a partition physically belongs to
- Broker as what stores and serves a given partition
- Consumer group as what splits ownership of a topic's partitions
- Offset covered in the very next topic as the position tracking mechanism within one partition

| Concept | Scope |
|---|---|
| Topic | The overall named feed |
| Partition | One independent ordered log within that topic |

---

## 7. Setup & Configuration

Partition count is specified directly when a topic is created.

**java**

```java
@Bean
public NewTopic orderEventsTopic() { return TopicBuilder.name("order.events").partitions(6).replicas(3).build();
}
```

This creates the order events topic with six partitions giving room for up to six consumer instances to work simultaneously within one consumer group.

---

## 8. Basic Implementation

A producer sending to a topic relies on partitioning happening transparently underneath.

**java**

```java
kafkaTemplate.send("order.events", orderId.toString(), orderPlacedMessage);
```

Passing orderId as the key from the message ordering topic ensures every message for that same order consistently lands in the same partition preserving its order.

---

## 9. Advanced Concepts

Changing partition count after a topic is created is trickier than it might first appear.

### 9.1 Increasing Partition Count Later

Increasing partition count later is technically possible but can disrupt the existing key based ordering since previously keyed messages may now hash to a different partition.

### 9.2 Decreasing Partition Count

Decreasing partition count is essentially not supported directly and typically requires recreating the topic entirely.

![Increasing partition count later disrupting existing key based ordering compared to decreasing partition count essentially requiring recreating the topic](../images/spring-boot-microservices-a-to-z-partition/1788152898954-21437891.png)

---

## 10. Practical / Real-World Usage

An order events topic with six partitions shows exactly how partition count directly bounds consumer parallelism.

- The order events topic is configured with six partitions
- Up to six consumer instances in one consumer group can work simultaneously
- Each instance owns exactly one partition giving full parallelism across all six
- A seventh instance in that same group would sit idle since no partition remains unowned

![An order events topic with six partitions with up to six consumer instances in one group working simultaneously each owning exactly one partition](../images/spring-boot-microservices-a-to-z-partition/1788152899519-904480338.png)

---

## 11. Error Handling & Troubleshooting

Most partition related problems come from an undersized partition count or an unexpected effect of changing it later.

| Problem | Likely Cause | Fix |
|---|---|---|
| Adding more consumer instances does not increase throughput | The partition count limits how many can meaningfully work in parallel | Increase the partition count if more parallelism is needed |
| Key based ordering breaks after a partition count change | Increasing partitions changed which partition existing keys hash to | Plan partition count carefully at topic creation to avoid this later disruption |
| A team tries to decrease partition count and fails | Decreasing partition count is essentially not supported directly | Recreate the topic with the desired lower partition count instead |
| Some consumer instances sit idle despite available work | More instances exist than partitions in that consumer group | Match instance count to partition count or reduce instances accordingly |

> **Note**
> 
> Choose partition count deliberately at topic creation time. Increasing it later can disrupt key based ordering while decreasing it essentially requires recreating the topic entirely.

---

## 12. Testing Performance & Security

### Testing

Verify that scaling consumer instance count within a topic's partition limit increases throughput.

### Performance

Partition count directly bounds the maximum genuine parallelism a topic can support across a consumer group.

### Security

Partitions inherit the same access control at the topic level rather than needing their own separate configuration.

---

## 13. Best Practices

- Choose partition count deliberately based on genuine expected parallelism needs
- Plan for future growth carefully since increasing partitions later can disrupt ordering
- Avoid needing to decrease partition count by sizing appropriately from the start
- Match consumer instance count to partition count for full parallelism
- Key messages consistently to preserve per entity ordering across partition changes

### Key Takeaway

1. A partition is an independent strictly ordered append only log within a topic
2. It is the concrete mechanism behind per partition ordering already discussed generally earlier
3. More partitions enable more consumer parallelism within a consumer group
4. Partition count should be chosen carefully since changing it later carries real consequences

