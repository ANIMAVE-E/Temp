# Kafka Consumer

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-kafka-consumer

*A Kafka consumer's poll call returns an entire batch of records at once rather than a single record and must be called again within a configured interval to stay considered alive.*

![The consumer conceptual overview extended with practical poll loop mechanics returning a batch rather than one record at a time](../images/spring-boot-microservices-a-to-z-kafka-consumer/1788153812991-846419838.png)

---

## 1. What are Kafka Consumer Poll Mechanics?

This topic explores the practical hands on mechanics of the poll loop already introduced conceptually in the consumer topic earlier in this module.

Calling poll with a timeout returns an entire batch of new records rather than a single record at a time.

The consumer must call poll again within a configured max poll interval or it is considered dead by the coordination layer triggering a rebalance already touched on conceptually earlier.

The deserializer turns raw bytes back into a usable object individually for every record returned within that batch.

> 💡 **Definition**
> 
> A Kafka consumer's poll call returns a batch of records at once and must be called again within a configured interval to avoid being considered dead and triggering a rebalance.

---

## 2. Why Kafka Consumer Poll Mechanics Matter

Understanding that poll returns a batch rather than one record shapes exactly how consumer processing logic should be structured.

The liveness requirement tied to poll timing directly determines whether a slow processing loop risks triggering an unwanted rebalance.

### What Understanding These Mechanics Provides

- Clarity on exactly what a single poll call returns
- Awareness of the liveness requirement tied to calling poll regularly
- Understanding of how deserialization applies per record within a batch
- The foundation for consumer configuration covered fully in a later topic

---

## 3. Analogy: Grabbing A Whole Stack Of Pages At Once

Continuing the reader checking the shelf from the consumer topic think of poll like grabbing a whole stack of pages at once rather than one page at a time working through that entire stack before checking the shelf again.

> 💡 **Analogy**
> 
> A reader who grabs a whole stack of pages at once can work through them efficiently before needing to go back to the shelf. Checking the shelf too rarely means falling behind while checking too often wastes effort. A poll call plays that exact same batch grabbing role.

![A reader checking the shelf grabbing a whole stack of pages at once and working through that stack before checking the shelf again](../images/spring-boot-microservices-a-to-z-kafka-consumer/1788153813540-788104786.png)

---

## 4. Core Concepts

A few core ideas define exactly how a Kafka consumer's poll loop behaves.

### 4.1 Poll Returns A Batch Of Records

A single poll call returns a batch of records rather than delivering them one call at a time.

### 4.2 Max Poll Interval Governs Liveness

The consumer must call poll again within a configured max poll interval or it is treated as no longer alive.

### 4.3 Deserializer Applied Per Record

The deserializer runs individually against every record returned within a single batch.

![Core Kafka consumer poll ideas including poll returns a batch of records max poll interval governing liveness and deserializer applied per record](../images/spring-boot-microservices-a-to-z-kafka-consumer/1788153814089-298423810.png)

---

## 5. How It Works

A typical poll loop repeatedly fetches and processes a batch before checking in again.

1. The consumer calls poll with a timeout
2. A batch of new records is returned if any are available
3. The application loops over each record in that batch
4. The consumer must call poll again soon to stay considered alive

![A consumer calling poll with a timeout receiving a batch of records looping over each one then needing to call poll again soon to stay alive](../images/spring-boot-microservices-a-to-z-kafka-consumer/1788153814690-254384371.png)

---

## 6. Architecture & Components

Kafka's poll loop ties directly into several concepts earlier in this module.

- Offset as what advances as each record in the batch is processed
- The coordination layer from Kafka architecture tracking consumer liveness
- Partition assignment covered fully later this module as what a rebalance reassigns
- Consumer configuration covered fully later this module for tuning batch size and poll interval

| Behavior | Effect |
|---|---|
| Poll called regularly | Consumer stays alive and keeps its partition assignment |
| Poll not called within max poll interval | Consumer considered dead triggering a rebalance |

---

## 7. Setup & Configuration

Batch size and poll interval can be tuned directly through consumer properties.

**yaml**

```yaml
spring: kafka: consumer: max-poll-records: 50 properties: max.poll.interval.ms: 300000
```

This configures each poll call to return at most fifty records and allows up to five minutes between poll calls before the consumer is considered dead.

---

## 8. Basic Implementation

A listener method processes every record in a batch before Spring's underlying poll loop continues.

**java**

```java
@GroupListener(topic = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This method runs once per record within each returned batch with Spring's Kafka integration handling the underlying poll loop transparently.

---

## 9. Advanced Concepts

Processing time too long directly risks an unwanted rebalance.

### 9.1 Processing Taking Too Long

Processing a single batch that takes too long means no new poll call happens within the configured max poll interval.

### 9.2 The Resulting Rebalance

The coordination layer treats the consumer as dead triggering a rebalance already touched on conceptually earlier reassigning its partitions to another member.

![Processing one batch taking too long causing no new poll call within max poll interval so the consumer is considered dead triggering a rebalance](../images/spring-boot-microservices-a-to-z-kafka-consumer/1788153815273-550052226.png)

---

## 10. Practical / Real-World Usage

The inventory service's poll loop shows exactly how batch based processing works in practice.

- The inventory service's poll loop runs continuously
- Each poll call returns a batch of up to fifty order events
- Each event in that batch is processed before the loop polls again
- This keeps the consumer well within its configured max poll interval

![The inventory service poll loop polling a batch of up to fifty order events and processing each one before polling again](../images/spring-boot-microservices-a-to-z-kafka-consumer/1788153815823-15092826.png)

---

## 11. Error Handling & Troubleshooting

Most Kafka consumer poll related problems come from processing that takes too long or a misconfigured batch size.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer keeps getting unexpectedly rebalanced away from its partitions | Batch processing exceeds the configured max poll interval | Reduce batch size or increase max poll interval as shown in the setup section |
| Throughput is lower than expected | Batch size is configured too small for the workload | Increase max poll records for a larger batch per poll call |
| A single slow record blocks the entire batch | Processing logic does not isolate failures within one record | Handle per record failures individually rather than letting one block the whole batch |
| A consumer appears to stall entirely | The poll loop itself crashed or exited unexpectedly | Verify the listener method is not throwing an unhandled exception outside expected error handling |

> **Note**
> 
> A consumer must call poll again within its configured max poll interval to stay considered alive. Processing a batch that takes too long risks an unwanted rebalance already touched on earlier.

---

## 12. Testing Performance & Security

### Testing

Verify that batch processing completes within the configured max poll interval under realistic load.

### Performance

A larger batch size improves throughput at the cost of a longer individual poll call needing to complete before the next one.

### Security

Deserialization applies the same security considerations per individual record already flagged in the general messaging module.

---

## 13. Best Practices

- Keep batch processing time comfortably within the configured max poll interval
- Tune batch size deliberately based on actual per record processing time
- Isolate per record failures rather than letting one block an entire batch
- Monitor consumer lag and rebalance frequency to catch a struggling consumer early
- Handle deserialization failures explicitly for individual malformed records

### Key Takeaway

1. A Kafka consumer's poll call returns an entire batch of records rather than one at a time
2. The consumer must call poll again within a configured interval to stay considered alive
3. Exceeding that interval triggers an unwanted rebalance already touched on earlier
4. Deserialization applies individually to every record within a returned batch

