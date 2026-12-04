# Kafka Producer

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-kafka-producer

*The Kafka producer send call is asynchronous by default returning a future with record metadata while internally batching records for network efficiency.*

![The producer conceptual overview extended with practical send mechanics returning a future with record metadata](../images/spring-boot-microservices-a-to-z-kafka-producer/1788153733610-622283213.png)

---

## 1. What are Kafka Producer Send Mechanics?

This topic explores the practical hands on mechanics of the send call already introduced conceptually in the producer topic earlier in this module.

Calling send returns a future from the asynchronous processing module earlier in this course rather than blocking by default.

On success that future completes with record metadata describing exactly which partition and offset the message landed at.

Internally Kafka batches records together before sending them over the network with deeper tuning of that batching behavior covered fully in the producer configuration topic right after this one.

> 💡 **Definition**
> 
> The Kafka producer send call is asynchronous by default returning a future that completes with record metadata describing the partition and offset a message landed at.

---

## 2. Why Kafka Producer Send Mechanics Matter

Understanding exactly what send returns and how batching works clarifies both the performance and reliability characteristics of publishing to Kafka.

Choosing between blocking and callback based handling directly affects whether an application benefits from Kafka's asynchronous design.

### What Understanding These Mechanics Provides

- Clarity on exactly what a successful send call returns
- Awareness of the trade off between blocking confirmation and callback based handling
- Understanding of how internal batching improves network efficiency
- The foundation for producer configuration covered fully in the very next topic

---

## 3. Analogy: A Receipt Stub Handed Over Immediately

Continuing the drop off clerk from the producer topic think of the send call like the clerk handing over a receipt stub immediately rather than making the customer wait letting them check that stub later for confirmation of actual delivery.

> 💡 **Analogy**
> 
> A drop off clerk handing over an immediate receipt stub lets a customer walk away right away rather than waiting at the counter. That stub can be checked later to confirm the item got where it needed to go. A send call's returned future plays that exact same immediate handoff role.

![A drop off clerk handing over a receipt stub immediately that can be checked later for confirmation of actual delivery](../images/spring-boot-microservices-a-to-z-kafka-producer/1788153734169-786552170.png)

---

## 4. Core Concepts

A few core ideas define exactly how a Kafka producer's send call behaves.

### 4.1 Async By Default Returning A Future

Calling send returns a future immediately rather than blocking the calling thread by default.

### 4.2 Callback Based Handling

A callback can be registered to handle success or failure without ever blocking the caller waiting for confirmation.

### 4.3 Internal Batching For Efficiency

Kafka batches records internally before sending them over the network improving throughput compared to sending each one individually.

![Core Kafka producer send ideas including async by default returning a future callback based handling and internal batching for network efficiency](../images/spring-boot-microservices-a-to-z-kafka-producer/1788153734736-368118528.png)

---

## 5. How It Works

A record moves through internal buffering before reaching the network as part of a batch.

1. The application calls send with a message
2. The record is buffered internally as part of a growing batch
3. That batch is flushed to the leader once ready
4. The returned future is completed with record metadata including partition and offset

![An application calling send with the record buffered internally flushed to the leader as a batch and the future completed with partition and offset metadata](../images/spring-boot-microservices-a-to-z-kafka-producer/1788153735319-453567611.png)

---

## 6. Architecture & Components

The send call ties directly into several concepts earlier in this module and course.

- CompletableFuture from the asynchronous processing module as what send returns
- Partition and offset as what the resulting record metadata describes
- Leader as where a batch is ultimately flushed to
- Producer configuration covered fully in the very next topic for tuning batching behavior

| Approach | Behavior |
|---|---|
| Blocking on the future | Waits for confirmation defeating some async benefit |
| Registering a callback | Stays non blocking while still handling the result |

---

## 7. Setup & Configuration

Batching behavior can be tuned directly through producer properties.

**yaml**

```yaml
spring: kafka: producer: batch-size: 16384 properties: linger.ms: 5
```

This configures the producer to wait briefly for more records to accumulate before flushing improving throughput at the cost of a small deliberate delay.

---

## 8. Basic Implementation

A callback attached to the returned future handles success and failure without ever blocking the caller.

**java**

```java
kafkaTemplate.send("order.events", orderId.toString(), orderPlacedMessage).whenComplete((result, ex) -> { if (ex == null) { log.info("Sent to partition {} offset {}", result.getRecordMetadata().partition(), result.getRecordMetadata().offset()); } else { alertingService.notify(ex); } });
```

This registers a callback that logs the partition and offset on success or triggers an alert on failure entirely without blocking the calling thread.

---

## 9. Advanced Concepts

Choosing to block versus register a callback carries a genuine trade off worth understanding.

### 9.1 Blocking For Synchronous Confirmation

Blocking on the returned future by calling get gives a synchronous confirmation but defeats much of the asynchronous benefit generally.

### 9.2 Callback Based Handling Preserves Async Benefit

Registering a callback instead stays fully non blocking while still handling the eventual success or failure result.

![Blocking on get for synchronous confirmation defeating much of the async benefit compared to callback based handling staying non blocking while still getting confirmation](../images/spring-boot-microservices-a-to-z-kafka-producer/1788153735905-448495191.png)

---

## 10. Practical / Real-World Usage

An order service sending an OrderPlacedMessage shows exactly how callback based handling delivers visibility without blocking.

- The order service sends an OrderPlacedMessage
- A callback logs the resulting partition and offset on success
- That same callback triggers an alert instead if the send fails
- The order service's own request handling thread never waits on this outcome

![An order service sending an OrderPlacedMessage with a callback logging partition and offset on success or triggering an alert on failure](../images/spring-boot-microservices-a-to-z-kafka-producer/1788153736503-222850233.png)

---

## 11. Error Handling & Troubleshooting

Most Kafka producer send related problems come from ignoring the returned future or misconfigured batching.

| Problem | Likely Cause | Fix |
|---|---|---|
| A send failure goes completely unnoticed | The returned future was never inspected at all | Register a callback as shown in the basic implementation |
| Sending slows down the calling code | The future is being blocked on unnecessarily | Switch to callback based handling as covered in the advanced section |
| Throughput is lower than expected under high volume | Batching is configured too conservatively | Tune batch size and linger time as shown in the setup section |
| Latency for an individual message feels too high | Batching is configured too aggressively for latency sensitive data | Reduce linger time for data where individual latency matters more than throughput |

> **Note**
> 
> Never call send and simply ignore the returned future. Register a callback to handle both success and failure without blocking the calling thread.

---

## 12. Testing Performance & Security

### Testing

Verify a send callback fires for both successful and failing scenarios during testing.

### Performance

Batching directly trades a small deliberate delay for meaningfully improved network throughput under real load.

### Security

Record metadata returned from a successful send carries no sensitive payload data itself and is safe to log freely.

---

## 13. Best Practices

- Always register a callback to handle both success and failure outcomes
- Avoid blocking on the returned future unless a synchronous result is required
- Tune batch size and linger time deliberately for the actual workload's needs
- Log record metadata on success for easier troubleshooting
- Trigger alerting explicitly on send failures rather than letting them go unnoticed

### Key Takeaway

1. A Kafka producer's send call returns a future asynchronously by default
2. Record metadata on success reveals exactly which partition and offset a message reached
3. Callback based handling preserves the async benefit better than blocking does
4. Internal batching trades a small delay for meaningfully improved throughput

