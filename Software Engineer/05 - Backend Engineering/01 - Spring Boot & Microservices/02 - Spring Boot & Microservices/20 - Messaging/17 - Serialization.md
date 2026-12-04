# Serialization

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-serialization

*Serialization for messaging converts a message's payload into bytes to cross the broker carrying the same schema evolution risk already flagged for caching but with an even longer window for it to bite.*

![A message payload in application memory serialized to bytes to cross the broker and deserialized back on the consumer side](../images/spring-boot-microservices-a-to-z-serialization/1788113696934-566784234.png)

---

## 1. What is Serialization for Messaging?

Serialization for messaging converts an application object into bytes so it can cross the broker and reach a consumer on the other side.

This is the direct counterpart to cache serialization in an earlier module though here the destination is the broker rather than a cache like Redis.

Common formats include JSON covered as its own dedicated topic right after this one alongside binary alternatives such as Avro and Protobuf.

The schema evolution concern already introduced for cache serialization applies here too and arguably even more critically since a message can sit in a broker for far longer before being consumed.

> 💡 **Definition**
> 
> Serialization for messaging converts a message payload into bytes to cross the broker carrying the same schema risks for caching but over a potentially longer delay.

---

## 2. Why Messaging Serialization Matters

A broker has no concept of a live application object and can only store and transmit raw bytes.

The choice of serialization format directly affects portability readability and how gracefully producer and consumer schemas can drift apart over time.

### What Understanding Messaging Serialization Provides

- A clear picture of how a message crosses the broker boundary
- Awareness of the schema evolution risk now applied to a longer lived message
- A foundation for choosing between JSON covered next and binary alternatives
- The final piece of context before the practical JSON messages topic right after this one

---

## 3. Analogy: A Jar Versus A Postal Network

Cache serialization kept data briefly in a single Redis jar while messaging serialization instead sends that same kind of data through an entire postal network where it might sit in transit or storage for far longer before anyone opens it.

> 💡 **Analogy**
> 
> Something sitting briefly in a jar rarely has time to become stale or mismatched with what opens it later. Something traveling through an entire postal network can sit in transit for a long time during which the recipient's expectations might have changed. Messaging serialization carries that exact same extended risk window.

![Cache serialization stored briefly in a Redis jar compared to messaging serialization traveling through a whole postal network](../images/spring-boot-microservices-a-to-z-serialization/1788113697495-355860145.png)

---

## 4. Core Concepts

A few core ideas define what makes messaging serialization distinct from the cache serialization.

### 4.1 JSON Covered Next

JSON is the most common human readable format for messages and gets its own fully dedicated topic right after this one.

### 4.2 Avro And Protobuf As Binary Alternatives

Avro and Protobuf offer compact binary formats trading readability for size and speed while requiring their own schema management.

### 4.3 Schema Evolution Even More Critical

The schema evolution risk for caching becomes even more critical here since a message might sit in the broker for a long time.

![Core messaging serialization ideas including JSON covered as its own dedicated topic next Avro or Protobuf as compact binary alternatives and schema evolution being even more critical here](../images/spring-boot-microservices-a-to-z-serialization/1788113698063-769272454.png)

---

## 5. How It Works

The configured serializer runs transparently on every send and receive against the broker.

1. A producer has an application object ready to send
2. A serializer converts that object into bytes
3. The broker transmits and stores those raw bytes
4. A consumer deserializes them back into a usable object

![A producer with an application object converted to bytes by a serializer transmitted and stored by the broker and deserialized back by a consumer](../images/spring-boot-microservices-a-to-z-serialization/1788113698641-317159987.png)

---

## 6. Architecture & Components

Messaging serialization ties together message producer consumer and broker.

- The message as what gets serialized
- Producer and consumer as the two sides needing compatible serialization
- Cache serialization from an earlier module as the closely related concept
- JSON messages covered in the very next topic as the concrete common format

| Format | Trade Off |
|---|---|
| JSON covered next | Human readable and widely portable |
| Avro or Protobuf | Compact and fast but needs schema management |

---

## 7. Setup & Configuration

A JSON serializer is commonly configured for the value type sent through the broker.

**yaml**

```yaml
spring: kafka: producer: value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
```

This configures every message's payload to be serialized as JSON before being handed to the broker.

---

## 8. Basic Implementation

The exact same message class elsewhere in this module works transparently with this serializer.

**java**

```java
public class OrderPlacedMessage { private final Long orderId; private final Long customerId;
}
```

This class is serialized automatically by the configured serializer without any explicit conversion code inside the producer's own logic.

---

## 9. Advanced Concepts

A message sitting in the broker for an extended period raises the stakes of the schema evolution risk.

### 9.1 Extended Time In Transit

A message can sit unconsumed in the broker for hours or even days depending on consumer availability.

### 9.2 Producer And Consumer Schema Drift

During that delay a producer's schema can evolve leaving an older consumer expecting a shape that no longer matches which is exactly the same risk for caching but with a realistically longer window.

![A message sitting in the broker for days with producer and consumer schemas drifting apart carrying an even greater risk than the same issue for cache serialization](../images/spring-boot-microservices-a-to-z-serialization/1788113699226-445337165.png)

---

## 10. Practical / Real-World Usage

An order placed message serialized to JSON shows exactly why format choice matters when a consumer might not arrive for a while.

- An OrderPlacedMessage is serialized to JSON
- It is stored in the broker until an interested consumer is ready
- A slower consumer picks it up correctly even days later
- The readable JSON format makes it easy to inspect during any troubleshooting in the meantime

![An OrderPlacedMessage serialized to JSON stored in the broker until consumed correctly deserialized even days later by a slower consumer](../images/spring-boot-microservices-a-to-z-serialization/1788113699793-946126082.png)

---

## 11. Error Handling & Troubleshooting

Most messaging serialization problems come from schema drift or format mismatches between producer and consumer.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer fails to deserialize an older message | The message's class definition changed after it was originally produced | Plan for backward compatible schema changes as covered in the advanced section |
| Serialization fails immediately for a new message type | The serializer was never configured for that specific class | Verify the serializer configuration matches every message class |
| Debugging a stored message is difficult | A binary format was chosen where readability mattered more | Consider JSON covered next for easier inspection during troubleshooting |
| Storage or bandwidth costs are higher than expected | A verbose format was chosen where a compact binary alternative would fit better | Consider Avro or Protobuf as covered in the core concepts section |

> **Note**
> 
> Plan for schema evolution deliberately whenever messages might sit unconsumed for a meaningful time. This risk is greater here than for the cache serialization in an earlier module.

---

## 12. Testing Performance & Security

### Testing

Test deserialization specifically against messages produced by an older schema version to catch compatibility issues early.

### Performance

Binary formats generally offer better throughput and smaller payload size compared to JSON at high message volume.

### Security

The same Java native serialization risks for caching apply here too making JSON or a schema based binary format the generally safer default choice.

---

## 13. Best Practices

- Choose JSON covered next by default for readability and portability
- Consider Avro or Protobuf when throughput and payload size matter more
- Plan for schema evolution given the realistically long delay a message can experience
- Avoid Java native serialization given its known security considerations
- Test deserialization against older message versions deliberately

### Key Takeaway

1. Messaging serialization converts a message payload into bytes to cross the broker
2. It mirrors the cache serialization from an earlier module but for a different destination
3. Schema evolution risk is even more critical here given how long a message can sit unconsumed
4. This sets up JSON messages covered as the concrete common format in the very next topic

