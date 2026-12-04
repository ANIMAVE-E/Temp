# Partitioning

*Spring Boot & Microservices › Spring Cloud Stream*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-35-spring-cloud-stream/spring-boot-microservices-a-to-z-partitioning

*Partitioning routes related messages onto the same partition so ordering stays intact while unrelated messages still spread out for parallel processing.*

![An outbound message having its partition key extracted and hashed to choose a target partition](../images/spring-boot-microservices-a-to-z-partitioning/1788500253173-278598143.png)

---

## 1. What is Partitioning?

Partitioning is the Spring Cloud Stream feature that lets a producer explicitly control which partition a message lands on.

It works on top of whatever native partitioning the broker provides such as Kafka's partitioned topics.

A consistent partition key guarantees messages sharing that key always land on the same partition.

> 💡 **Definition**
> 
> Partitioning is a binding level configuration that computes a partition key for each outbound message and uses it to select a target partition deterministically. Messages sharing the same key always route to the same partition. This preserves relative ordering for messages that belong together while still allowing overall parallelism across the topic.

---

## 2. Why Partitioning Matters

Kafka only guarantees strict ordering within one partition never across an entire topic.

Without deliberate partitioning related messages such as every event for one customer could scatter randomly across partitions and process out of order.

### What Partitioning Enables

- Strict processing order for every message sharing the same business key
- Continued parallelism across unrelated keys spread over many partitions
- Predictable routing that a consumer can reason about explicitly
- A foundation for stateful processing that depends on ordered per key events

---

## 3. Analogy: The Zip Code Sorting Facility

A sorting facility reads a package's zip code and loads it onto the truck for that zone. Packages for the same zone always end up together.

> 💡 **Analogy**
> 
> A sorting facility does not load packages onto trucks randomly. It reads each zip code and consistently routes packages for the same zone onto the same truck. Partitioning works the same way. A message's key is read like a zip code and consistently routes to the same partition every time.

![A sorting facility reading a zip code and loading packages onto the truck for that zone keeping same zone packages together](../images/spring-boot-microservices-a-to-z-partitioning/1788500254234-502280709.png)

---

## 4. Core Concepts

Spring Cloud Stream offers two ways to define how a partition key gets computed.

### 4.1 Partition Key Expression

A SpEL expression configured on the producer binding extracts a field from the payload directly to use as the partition key.

### 4.2 Custom Partition Key Extractor

A PartitionKeyExtractorStrategy bean computes the key programmatically for cases too complex for a simple expression.

![A partition key source split between an explicit partition key expression and a custom partition key extractor strategy both feeding into partition selection](../images/spring-boot-microservices-a-to-z-partitioning/1788500254961-360242797.png)

---

## 5. How It Works

Partition selection happens once per outbound message before it ever reaches the broker.

1. A producer sends a message through a partitioned binding
2. The configured partition key expression is evaluated against the payload
3. The resulting key is hashed and reduced modulo the partition count
4. The message is routed to that partition so a consumer instance assigned to it processes messages for that key in order

![A producer sending a message with its partition key expression evaluated hashed and routed to a partition processed in order by the assigned consumer](../images/spring-boot-microservices-a-to-z-partitioning/1788500255770-766830575.png)

---

## 6. Architecture & Components

Partitioning configuration lives on the producer side of a binding with matching consumer side settings.

- The partitionKeyExpression or partitionKeyExtractorClass property on the producer
- The partitionCount property declaring how many partitions the destination has
- The consumer side partitioned property enabling instance aware partition assignment
- instanceIndex and instanceCount properties telling each consumer instance its assignment

| Property | Side | Purpose |
|---|---|---|
| partitionKeyExpression | Producer | Computes the partition key from the payload |
| partitionCount | Producer | Declares total partitions available for routing |
| instanceIndex | Consumer | Identifies which partition subset this instance owns |

---

## 7. Setup & Configuration

Producer side configuration sets the key expression and total partition count.

**yaml**

```yaml
spring:
  cloud:
    stream:
      bindings:
        placeOrder-out-0:
          destination: orders
          producer:
            partition-key-expression: payload.customerId
            partition-count: 6
```

On Kafka this configuration is often unnecessary at the consumer level since the binder relies on Kafka's native partition assignment across consumer group members.

---

## 8. Basic Implementation

A Supplier or StreamBridge send needs no code change since partitioning is entirely configuration driven.

**java**

```java
@RestController
public class CheckoutController {

    private final StreamBridge streamBridge;

    public CheckoutController(StreamBridge streamBridge) {
        this.streamBridge = streamBridge;
    }

    @PostMapping("/checkout")
    public void checkout(@RequestBody Order order) {
        streamBridge.send("orders", order);
    }
}
```

The partitionKeyExpression payload.customerId reads directly off this same Order object without any code change in the controller.

---

## 9. Advanced Concepts

A poorly chosen partition key can create uneven load across partitions even though ordering is preserved correctly.

### 9.1 Key Skew

A key with highly uneven distribution such as a single dominant customer id can overload one partition while others sit nearly idle.

### 9.2 Choosing A Balanced Key

Picking a key with high cardinality and roughly even distribution such as an order id rather than a customer id avoids concentrating load on one partition.

![Uneven key distribution overloading one partition while other partitions sit underused prompting a revisit of key design](../images/spring-boot-microservices-a-to-z-partitioning/1788500256486-894482194.png)

---

## 10. Practical / Real-World Usage

Using customerId as a partition key keeps one customer's order history in strict processing order.

- Every order event for a given customer uses customerId as its partition key
- All of that customer's events consistently land on the same partition
- A single consumer instance owning that partition processes the customer's events strictly in order
- Other customers' events spread across other partitions and process fully in parallel

![Orders for the same customer using customerId as a partition key always landing on the same partition keeping order history in sequence](../images/spring-boot-microservices-a-to-z-partitioning/1788500257219-344413098.png)

---

## 11. Error Handling & Troubleshooting

Partitioning bugs usually surface as unexpected ordering or an unbalanced load across instances.

| Problem | Likely Cause | Fix |
|---|---|---|
| Related messages process out of order | No partition key expression is configured so messages spread randomly | Set partitionKeyExpression to a field that identifies the related group |
| One consumer instance handles far more load than others | The chosen partition key has highly skewed distribution | Choose a higher cardinality more evenly distributed key |
| Consumer instances step on each other's partitions | instanceIndex and instanceCount are misconfigured or inconsistent across instances | Verify each instance has a correct unique index and matching total count |
| Increasing partition count breaks existing ordering guarantees | Existing keys now hash to different partitions than before the change | Plan partition count changes carefully since they can reshuffle key to partition mapping |

> **Note**
> 
> Changing partition count after a topic is in production use can change which partition existing keys hash to. Plan capacity ahead of time where possible.

---

## 12. Testing Performance & Security

### Testing

Send several messages sharing a key in a test and assert they all land on the same partition using the test binder.

### Performance

Partition count sets the real ceiling on consumer parallelism so undersized partition count limits scaling regardless of instance count.

### Security

Avoid using directly identifiable sensitive data as a raw partition key value visible in broker metadata and logs.

---

## 13. Best Practices

- Choose a partition key based on what truly needs ordered processing
- Favor high cardinality keys to avoid concentrating load on a few partitions
- Size partition count for expected peak consumer scale from the start
- Test partition assignment explicitly rather than assuming configuration is correct
- Document which fields are used as partition keys across services sharing a destination

### Key Takeaway

1. Partitioning routes messages sharing a key onto the same partition for ordered processing
2. A partition key expression or custom extractor computes the key from the payload
3. Key distribution quality directly determines whether load spreads evenly across partitions
4. Partition count and key design should both be planned ahead of production scale

