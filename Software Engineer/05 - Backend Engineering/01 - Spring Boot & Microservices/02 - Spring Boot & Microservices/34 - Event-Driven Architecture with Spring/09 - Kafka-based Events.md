# Kafka-based Events

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-kafka-based-events

*Kafka is one concrete broker that stores events as an ordered durable log since events stay on disk for a configured period rather than disappearing after delivery.*

![Event schema covered the machine checkable shape behind every event while kafka is one concrete broker that stores events as an ordered durable log since events stay on disk for a configured period rather than disappearing after delivery](../images/spring-boot-microservices-a-to-z-kafka-based-events/1788419566258-108183733.png)

---

## 1. What are Kafka-based Events?

A topic is an append only log split into one or more partitions.

Events within one partition always stay in the order they were written.

Consumer groups let multiple instances share the work of reading a topic.

> 💡 **Definition**
> 
> Kafka based events are events where a topic is an append only log split into one or more partitions events within one partition always stay in the order they were written and consumer groups let multiple instances share the work of reading a topic.

---

## 2. Why Kafka Based Events Matter

Sending related events without a partition key so they land randomly loses ordering guarantees between events that belong to the same entity.

Sending related events with the same partition key instead keeps those events ordered since they always land in the same partition.

### What Partition Keys Provide

- Guaranteed ordering for events belonging to the same entity
- Durable storage letting new consumers replay historical events
- Horizontal scalability through partitions and consumer groups
- A widely adopted broker with strong tooling and operational maturity

---

## 3. Analogy: A Newspaper Archive

Picture a newspaper archive where every past edition stays available to reread where new subscribers can catch up by reading back issues not just tomorrows paper and the archive keeps editions for as long as the library decides to store them.

> 💡 **Analogy**
> 
> A newspaper archive where every past edition stays available to reread has new subscribers catch up by reading back issues not just tomorrows paper. The archive keeps editions for as long as the library decides to store them before retiring old ones. Kafka gives event streams that same durable archive rather than a fleeting broadcast.

![A newspaper archive where every past edition stays available to reread where new subscribers can catch up by reading back issues not just tomorrows paper and the archive keeps editions for as long as the library decides to store them](../images/spring-boot-microservices-a-to-z-kafka-based-events/1788419566865-33732748.png)

---

## 4. Core Concepts

A few core ideas define exactly how Kafka based events behave.

### 4.1 Topics And Partitions

A topic is an append only log split into one or more partitions.

### 4.2 Ordering Within A Partition

Events within one partition always stay in the order they were written.

### 4.3 Consumer Groups

Consumer groups let multiple instances share the work of reading a topic.

![Core kafka ideas including a topic is an append only log split into one or more partitions events within one partition always stay in the order they were written and consumer groups let multiple instances share the work of reading a topic](../images/spring-boot-microservices-a-to-z-kafka-based-events/1788419567463-608630840.png)

---

## 5. How It Works

An event lands in a specific partition based on its key and stays retrievable there until retention expires.

1. A producer sends an event to a topic optionally with a partition key
2. Kafka appends the event to the end of the chosen partitions log
3. The event stays on disk until its configured retention period expires
4. Any consumer group can read from any offset including old already seen events

![Producer sending an event to a topic optionally with a partition key kafka appending the event to the end of the chosen partitions log the event staying on disk until its configured retention period expires and any consumer group being able to read from any offset including old already seen events](../images/spring-boot-microservices-a-to-z-kafka-based-events/1788419568064-950609610.png)

---

## 6. Architecture & Components

Kafka based events rely on topics partitions retention configuration and consumer group coordination.

- Topics organizing related events into named streams
- Partitions distributing load and preserving order within each one
- A retention policy controlling how long events remain on disk
- Consumer groups coordinating which instance reads which partition

| Partition Key Choice | Tradeoff |
|---|---|
| Sending related events without a partition key so they land randomly | Loses ordering guarantees between events that belong to the same entity |
| Sending related events with the same partition key instead | Keeps those events ordered since they always land in the same partition |

---

## 7. Setup & Configuration

Configuring retention for a topic needs only a single property set at topic creation time.

**bash**

```bash
kafka-topics.sh --create --topic order-completed --partitions 6 --config retention.ms=604800000
```

This exact command creates a topic with six partitions and a seven day retention period for every published event.

---

## 8. Basic Implementation

Sending an event with a partition key keeps related events for the same entity ordered on the same partition.

**java**

```java
kafkaTemplate.send("order-completed", order.getId(), event);
```

This exact call uses the order id as the partition key guaranteeing every event for that order stays in strict order.

---

## 9. Advanced Concepts

Choosing no partition key versus a consistent partition key changes whether related events stay ordered relative to each other.

### 9.1 No Partition Key

Sending related events without a partition key so they land randomly loses ordering guarantees between events that belong to the same entity.

### 9.2 A Consistent Partition Key

Sending related events with the same partition key instead keeps those events ordered since they always land in the same partition.

![Sending related events without a partition key so they land randomly losing ordering guarantees between events that belong to the same entity compared to sending related events with the same partition key instead which keeps those events ordered since they always land in the same partition](../images/spring-boot-microservices-a-to-z-kafka-based-events/1788419568678-707983955.png)

---

## 10. Practical / Real-World Usage

A new analytics service launching late shows exactly how Kafka's durable log enables replaying historical events.

- A new analytics service launches months after order events started flowing
- Because Kafka retains events it reads historical orders from the beginning of retention
- The service builds a complete historical picture without backfilling from anywhere else
- No special export or migration process was needed to bootstrap the new service

![New analytics service launching months after order events started flowing because kafka retains events it reading historical orders from the beginning of retention and the service building a complete historical picture without backfilling from anywhere else](../images/spring-boot-microservices-a-to-z-kafka-based-events/1788419569251-955728137.png)

---

## 11. Error Handling & Troubleshooting

Most Kafka issues trace back to a missing partition key uneven partition load or a retention period too short for the use case.

| Problem | Likely Cause | Fix |
|---|---|---|
| Events for the same entity arrive out of order | No partition key was used so events landed on different partitions | Use a consistent partition key for related events |
| One partition handles far more load than others | The chosen partition key does not distribute evenly | Choose a key with better distribution across partitions |
| A new consumer cannot replay events it needs | The retention period expired before the consumer needed the data | Extend retention or archive events to long term storage separately |
| Consumer lag grows continuously under load | Too few partitions limit how many consumers can process in parallel | Increase partition count to allow more parallel consumers |

> **Note**
> 
> Kafka based ordering only holds within a single partition never across the whole topic as a global guarantee.

---

## 12. Testing Performance & Security

### Testing

Verify events sent with the same key always arrive in order at the consumer for that entity.

### Performance

Partitioning lets Kafka scale horizontally since more partitions allow more consumers to process events in parallel.

### Security

Enable authentication and topic level access control since Kafka topics can carry sensitive business data across the platform.

---

## 13. Best Practices

- Use a consistent partition key for events belonging to the same entity
- Size partition count for expected parallel consumer throughput
- Set retention based on how far back consumers may need to replay
- Monitor consumer lag as a signal of processing health
- Enable authentication and access control on every topic

### Key Takeaway

1. Kafka stores events durably in ordered partitioned logs
2. Partition keys determine ordering guarantees between related events
3. Retention enables replay for new or recovering consumers
4. The next topic covers RabbitMQ as an alternative broker choice

