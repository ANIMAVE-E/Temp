# Consumer

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-consumer-m21

*A Kafka consumer is a pull based client application that actively polls its assigned partitions for new messages rather than waiting for the broker to push them.*

![The general consumer concept narrowed to a pull based client application polling its assigned partitions for new messages](../images/spring-boot-microservices-a-to-z-consumer-m21/1788153200318-252428702.png)

---

## 1. What is a Consumer in Kafka?

A Kafka consumer is a client application that subscribes to and reads from one or more topics narrowing the general consumer concept in the earlier messaging module.

Kafka is fundamentally pull based meaning the consumer actively polls its assigned partitions rather than the broker pushing messages to it.

Each consumer tracks its own offset per partition and belongs to a consumer group covered fully as the very next topic in this module.

The KafkaListener annotation is Spring's abstraction for defining a consumer and is covered fully as its own dedicated topic later in this module.

> 💡 **Definition**
> 
> A Kafka consumer is a pull based client application polling its assigned partitions for new messages tracking its own offset and belonging to a consumer group.

---

## 2. Why Understanding The Kafka Consumer Matters

Kafka's pull based model differs from the push model generally in the earlier messaging module and directly shapes how a consumer's own pace works.

Understanding this distinction clarifies why a slow consumer simply falls behind rather than overwhelming the broker.

### What Understanding The Kafka Consumer Provides

- Clarity on Kafka's pull based model as distinct from the push model generally
- Understanding of exactly how offset tracking works per assigned partition
- Awareness that every consumer belongs to a consumer group covered fully next topic
- The foundation for KafkaListener covered fully as a dedicated topic later in this module

---

## 3. Analogy: A Reader Checking The Shelf Themselves

Continuing the bound archive volume from the offset topic think of a Kafka consumer like a reader who checks the shelf themselves rather than waiting for delivery reading forward from their own bookmarked page whenever they are ready.

> 💡 **Analogy**
> 
> A reader who checks the shelf themselves controls their own pace entirely rather than being handed pages on someone else's schedule. They pick up exactly where their own bookmark left off whenever they are ready to continue. A Kafka consumer plays that exact same self paced role.

![A reader checking the shelf themselves reading forward from their own bookmarked page rather than waiting for delivery](../images/spring-boot-microservices-a-to-z-consumer-m21/1788153200888-660558476.png)

---

## 4. Core Concepts

A few core ideas define exactly how a Kafka consumer behaves.

### 4.1 Pull Based Polling

A Kafka consumer actively polls for new messages rather than the broker pushing them as generally in the earlier messaging module.

### 4.2 Tracks Its Own Offset Per Partition

Each consumer tracks its own offset independently for every partition it is assigned to.

### 4.3 Belongs To A Consumer Group

Every consumer belongs to a consumer group which is covered fully as the very next topic in this module.

![Core Kafka consumer ideas including pull based polling rather than push tracking its own offset per partition and belonging to a consumer group covered next](../images/spring-boot-microservices-a-to-z-consumer-m21/1788153201437-626147305.png)

---

## 5. How It Works

A consumer's own polling loop repeatedly checks for new work at its own pace.

1. The consumer actively polls its assigned partitions
2. New messages are returned if any are available
3. They are processed and the offset is advanced
4. The consumer polls again on its own schedule

![A consumer actively polling its assigned partitions receiving new messages processing them advancing the offset and polling again on its own schedule](../images/spring-boot-microservices-a-to-z-consumer-m21/1788153202037-971003407.png)

---

## 6. Architecture & Components

A consumer connects several pieces earlier in this module together.

- Partition as what a consumer is assigned to read from
- Offset as what a consumer tracks independently for each partition
- Consumer group covered fully in the very next topic as what a consumer always belongs to
- KafkaListener covered fully later this module as the Spring abstraction for defining a consumer

| Model | Who Controls Timing |
|---|---|
| Push generally | The broker decides when to deliver |
| Kafka pull | The consumer controls its own pace entirely |

---

## 7. Setup & Configuration

A consumer connects through the same bootstrap servers plus its own deserializer settings.

**yaml**

```yaml
spring: kafka: bootstrap-servers: localhost:9092 consumer: key-deserializer: org.apache.kafka.common.serialization.StringDeserializer value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
```

This configures the consumer to deserialize keys as strings and message payloads back from JSON.

---

## 8. Basic Implementation

A basic consumer method reacts to messages arriving on a specific topic.

**java**

```java
@GroupListener(topic = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This method runs whenever a new message becomes available on this consumer's assigned partitions.

---

## 9. Advanced Concepts

Kafka's pull model differs meaningfully from the push model generally in the earlier messaging module.

### 9.1 Push Puts The Broker In Control

Under a push model generally the broker decides exactly when to deliver a message to a consumer.

### 9.2 Pull Puts The Consumer In Control

Kafka's pull model instead lets the consumer control its own pace entirely deciding exactly when to ask for more work.

![The push model generally with the broker deciding delivery timing compared to Kafka pull model where the consumer controls its own pace](../images/spring-boot-microservices-a-to-z-consumer-m21/1788153202638-952502926.png)

---

## 10. Practical / Real-World Usage

The inventory service consuming order events shows exactly how a Kafka consumer's polling loop operates.

- The inventory service acts as a consumer for order related events
- It polls its assigned partitions continuously
- It processes each event as it arrives and tracks its own offset
- It operates entirely at its own pace rather than being pushed data by the broker

![The inventory service consumer polling its assigned partitions continuously processing each event and tracking its own offset](../images/spring-boot-microservices-a-to-z-consumer-m21/1788153203186-575141024.png)

---

## 11. Error Handling & Troubleshooting

Most Kafka consumer related problems come from misconfigured deserializers or a slow polling loop falling behind.

| Problem | Likely Cause | Fix |
|---|---|---|
| Deserialization fails immediately on receipt | The configured deserializer does not match the actual producer's serializer | Align serializer and deserializer configuration on both sides |
| A consumer falls further and further behind over time | Processing takes longer than new messages arrive | Scale out more consumer instances within the same consumer group covered next topic |
| A consumer never receives any messages at all | It was never assigned any partitions | Verify group membership and partition assignment covered fully later this module |
| Polling appears to hang indefinitely | No new messages are available yet | This is expected pull based behavior rather than an error |

> **Note**
> 
> Kafka's pull model means a consumer controls its own pace entirely. A slow consumer simply falls behind rather than overwhelming the broker the way a push model generally might behave differently.

---

## 12. Testing Performance & Security

### Testing

Verify a consumer's polling loop picks up new messages promptly and processes them correctly.

### Performance

A consumer's polling frequency and batch size directly affect how quickly it can keep up with incoming volume.

### Security

A consumer needs proper authentication to the Kafka cluster exactly like any consumer connection in the general messaging model.

---

## 13. Best Practices

- Configure deserializers to match exactly what the producer sends
- Scale out additional consumer instances rather than only optimizing one
- Monitor consumer lag to catch a struggling consumer early
- Remember Kafka's pull model puts the consumer in control of its own pace
- Secure consumer connections with proper authentication to the cluster

### Key Takeaway

1. A Kafka consumer actively polls its assigned partitions rather than being pushed to
2. It tracks its own offset independently for each partition it reads
3. Every consumer belongs to a consumer group covered fully as the very next topic
4. KafkaListener wraps this behavior as a convenient Spring abstraction covered fully later

