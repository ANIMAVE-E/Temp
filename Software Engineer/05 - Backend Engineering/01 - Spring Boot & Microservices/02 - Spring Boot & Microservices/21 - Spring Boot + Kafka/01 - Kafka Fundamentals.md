# Kafka Fundamentals

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-kafka-fundamentals

*Kafka is the concrete distributed event streaming platform this module dives deep into built around an append only log that retains data rather than removing it the moment it is consumed.*

![General messaging concepts with Kafka as a concrete broker implementation built around an append only distributed log](../images/spring-boot-microservices-a-to-z-kafka-fundamentals/1788152528822-915946186.png)

---

## 1. What is Kafka?

Kafka is a concrete broker implementation this module explores in depth following the general messaging concepts.

Rather than being a traditional message queue in the strict sense Kafka is built around an append only distributed log.

It offers high throughput horizontal scalability through partitioning and the ability to retain and replay data rather than discarding it immediately after a consumer reads it.

Originally built at LinkedIn Kafka has since become a widely adopted industry standard for event streaming and messaging at genuine scale.

> 💡 **Definition**
> 
> Kafka is a distributed event streaming platform built around an append only log offering high throughput horizontal scalability and configurable data retention and replay.

---

## 2. Why Kafka Matters

Many systems need more than a traditional queue can offer such as replaying historical data or supporting many independent consumers reading the exact same stream.

Kafka's log based design delivers exactly that while still supporting every core messaging concept earlier in this course.

### What Kafka Provides

- High throughput handling for large volumes of messages
- Horizontal scalability through partitioning covered as a dedicated topic soon
- Retention and replay letting data be read again long after it was first published
- A widely adopted industry standard used at genuine production scale

---

## 3. Analogy: A Continuously Updated Public Archive

Think of a traditional queue like a letter that gets delivered and is then gone while Kafka is more like a continuously updated public archive where a published entry stays readable for anyone even much later rather than disappearing the moment it is first read.

> 💡 **Analogy**
> 
> A letter delivered once and then gone matches the traditional queue's removal on consumption. A public archive instead keeps every entry available for anyone to read again even long afterward. Kafka plays that exact same lasting archive role for messages.

![A traditional queue like a letter delivered then gone compared to Kafka like a continuously updated public archive where entries stay readable](../images/spring-boot-microservices-a-to-z-kafka-fundamentals/1788152529386-860788730.png)

---

## 4. Core Concepts

A few core ideas define exactly what makes Kafka distinct from the general messaging concepts.

### 4.1 High Throughput And Horizontal Scalability

Kafka is designed for high throughput and scales horizontally as more capacity is needed.

### 4.2 Retention And Replay

Kafka retains messages for a configurable period letting data be replayed rather than being removed immediately after a single consumer reads it.

### 4.3 A Distributed Event Streaming Platform

Kafka is fundamentally a distributed event streaming platform rather than only a message queue in the traditional sense.

![Core Kafka ideas including high throughput and horizontal scalability retention and replay and being a distributed event streaming platform not just a queue](../images/spring-boot-microservices-a-to-z-kafka-fundamentals/1788152529933-412564203.png)

---

## 5. How It Works

A message written to Kafka becomes part of a durable log rather than a transient item removed after delivery.

1. A producer appends a message to Kafka
2. It is written to the end of an append only log
3. It is retained for a configurable period
4. Multiple consumers can each read it independently at their own pace

![A producer appending a message to the end of an append only log retained for a configurable period read independently by multiple consumers](../images/spring-boot-microservices-a-to-z-kafka-fundamentals/1788152530521-591993825.png)

---

## 6. Architecture & Components

This module explores each piece of Kafka's architecture as a dedicated topic building on the general concepts earlier.

- Kafka architecture covered in the next topic as the overall structural picture
- Broker from the general messaging module now revisited specifically for Kafka
- Partition and offset covered soon as Kafka specific concepts unique to its log based design
- Producer and consumer from the general module now revisited with Kafka specific mechanics

| Traditional Queue | Kafka |
|---|---|
| Removes a message once consumed | Retains messages for a configurable period |
| Typically one genuine read per message | Many independent consumers can replay the same data |

---

## 7. Setup & Configuration

A Spring Boot application connects to Kafka through standard connection properties.

**yaml**

```yaml
spring: kafka: bootstrap-servers: localhost:9092
```

This configures the application to connect to a Kafka broker running locally with the deeper mechanics covered across the remaining topics in this module.

---

## 8. Basic Implementation

A simple send shows Kafka accepting a message exactly like any broker in the general messaging model.

**java**

```java
kafkaTemplate.send("order.events", orderPlacedMessage);
```

This appends the message to the order events log where it stays retained and available for every interested consumer rather than disappearing after one read.

---

## 9. Advanced Concepts

The retention model is precisely what sets Kafka apart from the traditional queue in the general messaging module.

### 9.1 Traditional Queues Remove On Consumption

A traditional queue removes a message once it is consumed allowing only one real read of that specific message.

### 9.2 Kafka Retains For Replay

Kafka retains the message instead letting many independent consumers replay the exact same data over time rather than only one.

![A traditional queue removing a message once consumed allowing only one read compared to Kafka retaining it for many consumers to replay over time](../images/spring-boot-microservices-a-to-z-kafka-fundamentals/1788152531104-36345239.png)

---

## 10. Practical / Real-World Usage

Order events published to Kafka show exactly why retention and replay matter for real world systems.

- Order events are published to Kafka continuously
- An analytics service replays weeks of history when building a new report
- A fraud detection service independently reads the same data fresh every day
- Neither service affects the other's ability to read that same retained data

![Order events published to Kafka with an analytics service replaying history and a fraud service reading the same data fresh each day independently](../images/spring-boot-microservices-a-to-z-kafka-fundamentals/1788152531654-469534624.png)

---

## 11. Error Handling & Troubleshooting

Most problems at this foundational level come from confusing Kafka's retention model with a traditional queue's removal on consumption.

| Problem | Likely Cause | Fix |
|---|---|---|
| A team expects data to disappear after being consumed | Kafka's retention model was not understood | Recognize Kafka retains data for a configurable period rather than removing it |
| Storage grows unexpectedly large over time | Retention period was configured longer than needed | Review and tune the retention period for the actual replay needs |
| A new consumer cannot see older historical data | The retention window already expired for that older data | Extend retention if replaying that far back matters |
| A team assumes Kafka behaves exactly like a traditional queue | The fundamental architectural difference was not yet understood | Review this topic's core concepts before designing around Kafka specifically |

> **Note**
> 
> Kafka retains messages for a configurable period rather than removing them the instant they are consumed. This is the single most important distinction from the traditional queue earlier in this course.

---

## 12. Testing Performance & Security

### Testing

Verify a message remains readable by a new consumer even after an earlier consumer already processed it.

### Performance

Kafka is specifically engineered for high throughput and horizontal scalability making it well suited for high volume messaging workloads.

### Security

Kafka needs the same broker level authentication generally in the previous module applied to its own specific connection configuration.

---

## 13. Best Practices

- Understand Kafka's retention model as fundamentally different from a traditional queue
- Tune retention period deliberately based on genuine replay needs
- Take advantage of replay for scenarios like analytics or rebuilding derived state
- Apply the general messaging concepts while learning Kafka specific mechanics
- Secure Kafka connections with proper authentication

### Key Takeaway

1. Kafka is a distributed event streaming platform built around an append only log
2. It retains messages for a configurable period rather than removing them on consumption
3. This retention enables replay by multiple independent consumers over time
4. This module builds up Kafka's specific architecture piece by piece starting with the next topic

