# Producer

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-producer-m21

*A Kafka producer is a client application publishing messages to a specific named topic with each message landing in a partition chosen by key or round robin.*

![The general producer concept narrowed to a client application publishing to a specific topic with the partition chosen by key or round robin](../images/spring-boot-microservices-a-to-z-producer-m21/1788153119496-684180536.png)

---

## 1. What is a Producer in Kafka?

A Kafka producer is a client application that publishes messages to a specific named topic narrowing the general producer concept in the earlier messaging module.

Kafka or a custom partitioner decides which specific partition a message lands in based on its key or a round robin strategy if no key is provided.

KafkaTemplate is the Spring abstraction wrapping the raw Kafka producer client and is covered fully as its own dedicated topic later in this module.

Deeper producer mechanics and tuning are covered in the Kafka producer and producer configuration topics coming later in this module.

> 💡 **Definition**
> 
> A Kafka producer is a client application publishing messages to a named topic with partition placement determined by a key or round robin strategy.

---

## 2. Why Understanding The Kafka Producer Matters

Every message entering Kafka starts with a producer deciding what to send and how it should be placed among the topic's partitions.

Understanding exactly how partition placement works clarifies the ordering discussion carried over from the earlier messaging module.

### What Understanding The Kafka Producer Provides

- Clarity on how a message enters Kafka in the first place
- Understanding of exactly how partition placement gets decided
- Awareness of KafkaTemplate as the Spring abstraction covered fully later
- The foundation for consumer covered as the very next topic in this module

---

## 3. Analogy: A Drop Off Clerk At The Depot

Continuing the postal depot from the earlier architecture topic think of a Kafka producer like a specific drop off clerk handling outgoing mail at that depot with the address label on each item deciding which lane it enters.

> 💡 **Analogy**
> 
> The drop off clerk at a depot does not personally decide every routing detail. The address label on each item determines which lane it enters just as consistently as a key determines which partition a message lands in. A Kafka producer plays that exact same handing off role.

![A sorting depot with a specific drop off clerk handling outgoing mail with the address label deciding which lane it enters](../images/spring-boot-microservices-a-to-z-producer-m21/1788153120080-310508158.png)

---

## 4. Core Concepts

A few core ideas define exactly how a Kafka producer behaves.

### 4.1 Publishes To A Specific Named Topic

A producer always publishes to a specific named topic rather than a broker directly.

### 4.2 A Partitioner Decides Placement

A partitioner decides which specific partition a message lands in whenever no explicit key is given.

### 4.3 KafkaTemplate As The Spring Wrapper

KafkaTemplate wraps the raw Kafka producer client giving Spring applications a convenient abstraction covered fully in a dedicated topic later this module.

![Core Kafka producer ideas including publishes to a specific named topic a partitioner deciding placement and KafkaTemplate as the Spring wrapper covered fully later](../images/spring-boot-microservices-a-to-z-producer-m21/1788153120658-343616213.png)

---

## 5. How It Works

Whether a key is provided directly determines how partition placement happens.

1. The producer calls send with a message
2. Kafka checks whether a key was provided
3. A keyed message is hashed consistently to the same partition every time
4. An unkeyed message is instead spread round robin across the available partitions

![A producer calling send checking whether a key was provided hashing keyed messages consistently or spreading unkeyed messages round robin](../images/spring-boot-microservices-a-to-z-producer-m21/1788153121228-664383852.png)

---

## 6. Architecture & Components

A producer connects several pieces earlier in this module together.

- Topic as the named destination every producer publishes to
- Partition as the physical unit a partitioner routes into
- Offset as what a newly appended message immediately receives
- KafkaTemplate covered fully later this module as the Spring abstraction over this raw client

| Key Provided | Partition Placement |
|---|---|
| Yes | Consistently hashed to the same partition every time |
| No | Spread round robin across available partitions |

---

## 7. Setup & Configuration

A producer connects through the standard bootstrap servers configuration in the Kafka architecture topic.

**yaml**

```yaml
spring: kafka: bootstrap-servers: localhost:9092 producer: key-serializer: org.apache.kafka.common.serialization.StringSerializer value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
```

This configures the producer to serialize keys as strings and message payloads as JSON in the earlier messaging module.

---

## 8. Basic Implementation

Sending with an explicit key ensures consistent partition placement.

**java**

```java
kafkaTemplate.send("order.events", orderId.toString(), orderPlacedMessage);
```

Passing orderId as the key guarantees every event for that same order lands in the same partition preserving their relative order.

---

## 9. Advanced Concepts

Choosing whether to provide a key shapes how load and ordering behave together.

### 9.1 No Key Spreads Load Evenly

Not providing a key lets round robin spread load evenly across every available partition which suits data with no genuine ordering requirement.

### 9.2 A Key Preserves Related Message Order

Providing a consistent key ensures every related message lands in the same partition preserving their relative order at the cost of potentially uneven load if that key is skewed.

![No key provided spreading load evenly across partitions compared to a key provided ensuring a consistent partition for every related message](../images/spring-boot-microservices-a-to-z-producer-m21/1788153121804-557500416.png)

---

## 10. Practical / Real-World Usage

The order service producing order events shows exactly why keying matters for correctness.

- The order service produces a stream of order related events
- Every event is keyed by order id for ordering
- All events for one specific order consistently land in the same partition
- A consumer processing that partition sees them in their original correct order

![The order service producing order events keyed by order id with all events for one order landing in the same partition](../images/spring-boot-microservices-a-to-z-producer-m21/1788153122353-561213454.png)

---

## 11. Error Handling & Troubleshooting

Most Kafka producer related problems come from missing keys or misconfigured serializers.

| Problem | Likely Cause | Fix |
|---|---|---|
| Related events arrive out of order | No key was provided so they were spread round robin across partitions | Provide a consistent key as shown in the basic implementation |
| Sending fails immediately with a serialization error | The configured serializer does not match the actual payload type | Verify the value serializer configuration matches the message class |
| One partition receives far more load than others | A skewed key distribution routes too many messages to one partition | Reconsider the key choice for a more even distribution |
| A producer connects but sends never succeed | The bootstrap servers configuration does not point to a reachable broker | Verify connectivity to the configured Kafka cluster |

> **Note**
> 
> Provide a consistent key whenever related messages need to stay in order. Leaving the key unset trades that ordering guarantee for more evenly spread load.

---

## 12. Testing Performance & Security

### Testing

Verify that keyed messages consistently land in the same partition across multiple sends.

### Performance

An even load distribution across partitions directly determines how well throughput scales across the cluster.

### Security

A producer needs proper authentication to the Kafka cluster exactly like any broker connection in the general messaging model.

---

## 13. Best Practices

- Provide a consistent key whenever related messages need to stay in order
- Leave the key unset when even load distribution matters more than ordering
- Configure serializers deliberately matching the actual payload types being sent
- Monitor partition load distribution to catch a skewed key choice early
- Secure producer connections with proper authentication to the cluster

### Key Takeaway

1. A Kafka producer publishes messages to a specific named topic
2. Partition placement is determined by a key or round robin distribution
3. KafkaTemplate wraps the raw client giving Spring applications a convenient abstraction
4. This sets up consumer covered as the very next topic in this module

