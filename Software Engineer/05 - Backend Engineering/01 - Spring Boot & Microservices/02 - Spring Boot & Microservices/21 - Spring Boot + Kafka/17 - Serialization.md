# Serialization

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-serialization-m21

*Kafka defines its own Serializer interface applied completely independently to a record's key and its value letting each side use a different concrete implementation.*

![General serialization concepts with Kafka defining its own Serializer interface applied separately to key and value](../images/spring-boot-microservices-a-to-z-serialization-m21/1788154141947-310185583.png)

---

## 1. What is a Kafka Serializer?

A Kafka serializer is a concrete implementation of the Serializer interface Kafka itself defines converting a specific piece of data into bytes.

This differs from the general messaging serialization and from cache serialization in an earlier module since Kafka applies this interface separately to a record's key and its value.

The key serializer and value serializer are configured completely independently often using two entirely different concrete implementations.

JSON serializer covered as the very next topic is the specific common implementation most Spring Boot applications use for the value side.

> 💡 **Definition**
> 
> A Kafka serializer implements the Serializer interface Kafka defines converting either a key or a value independently into bytes for transmission.

---

## 2. Why Kafka Serializers Matter

A record's key and value often have different shapes and different serialization needs.

Configuring them independently lets a simple string key use a lightweight serializer while a complex payload uses something like JSON generally elsewhere in this course.

### What Understanding Kafka Serializers Provides

- Clarity on Kafka's own specific Serializer interface distinct from general messaging serialization
- Awareness that key and value serialization are configured completely independently
- The foundation for JSON serializer and deserializer covered as the very next two topics
- Insight into when a custom serializer becomes necessary

---

## 3. Analogy: An Address Written In One Format And A Letter In Another

Continuing the letter from the earlier messaging module think of the key serializer and value serializer like the address being written in one specific format on the envelope while the letter contents inside are written in an entirely separate format.

> 💡 **Analogy**
> 
> An address follows one specific standardized format for routing purposes while the letter contents inside can be written in a completely different way for the actual reader. Kafka's separate key and value serializers play that exact same independent role for one record.

![A letter with the address written in one specific format and the letter contents written in an entirely separate format](../images/spring-boot-microservices-a-to-z-serialization-m21/1788154142511-210670510.png)

---

## 4. Core Concepts

A few core ideas define exactly how Kafka's own serializer interface behaves.

### 4.1 A Serializer Interface Defined By Kafka

Kafka defines its own specific Serializer interface which every concrete implementation satisfies.

### 4.2 Key And Value Configured Separately

A record's key and value are each serialized by their own independently configured serializer.

### 4.3 Custom Serializers Are Possible

A custom serializer can be built directly by implementing the interface for a specialized need beyond the common built in choices.

![Core Kafka serializer ideas including a serializer interface defined by Kafka key and value configured separately and custom serializers possible](../images/spring-boot-microservices-a-to-z-serialization-m21/1788154143075-286001468.png)

---

## 5. How It Works

A single send call runs two entirely independent serialization steps for the same record.

1. The producer calls send with both a key and a value
2. The configured key serializer converts the key into bytes
3. The configured value serializer converts the payload into bytes entirely independently
4. Both sets of bytes are sent together as one complete record

![A producer calling send with a key and value with the key serializer and value serializer converting each independently into bytes sent together as one record](../images/spring-boot-microservices-a-to-z-serialization-m21/1788154143665-789090957.png)

---

## 6. Architecture & Components

Kafka serializers connect directly to the message and producer concepts covered throughout this module.

- Message from the general messaging module as the underlying payload being serialized
- Producer as what invokes the serializer for every send call
- JSON serializer covered in the very next topic as the specific common value implementation
- Deserializer covered right after that as the consumer side mirror of this exact process

| Component | Typical Serializer |
|---|---|
| Key | StringSerializer for a simple identifier |
| Value | JSON serializer covered next for a complex payload |

---

## 7. Setup & Configuration

Key and value serializers are configured completely independently in producer properties.

**yaml**

```yaml
spring: kafka: producer: key-serializer: org.apache.kafka.common.serialization.StringSerializer value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
```

This configures a simple StringSerializer for the key while the value uses the JSON serializer covered fully in the very next topic.

---

## 8. Basic Implementation

A send call passing both key and value automatically invokes both configured serializers.

**java**

```java
kafkaTemplate.send("order.events", orderId.toString(), orderPlacedMessage);
```

This single call triggers the configured key serializer for orderId as a string and the value serializer for the entire orderPlacedMessage object independently.

---

## 9. Advanced Concepts

Choosing the right serializer per side depends entirely on the actual shape of the data involved.

### 9.1 A Simple String Key Needs Little

A simple string key used purely for partitioning purposes is well served by the lightweight built in StringSerializer alone.

### 9.2 A Complex Value Needs More

A complex domain object used as the value instead needs a richer serializer such as JSON or a custom implementation entirely.

![A simple string key used for partitioning suiting StringSerializer entirely compared to a complex domain object as the value needing JSON or a custom serializer instead](../images/spring-boot-microservices-a-to-z-serialization-m21/1788154144242-46961255.png)

---

## 10. Practical / Real-World Usage

An order event sent with an order id key shows exactly how the two configured serializers work together on one record.

- An order event is sent with the order id as its key
- StringSerializer handles that simple key independently
- JSON serializer covered in the very next topic handles the full payload independently
- Both bytes are transmitted together as one complete record to the broker

![An order event sent with order id as the key with StringSerializer handling the key and JSON serializer covered next handling the full payload](../images/spring-boot-microservices-a-to-z-serialization-m21/1788154144792-395472126.png)

---

## 11. Error Handling & Troubleshooting

Most Kafka serializer related problems come from a mismatched key or value serializer configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| A class cast exception occurs when sending | The configured serializer does not match the actual key or value type | Verify the key serializer and value serializer configurations match the actual data types |
| Only the key or only the value fails to serialize | The two independently configured serializers were confused with each other | Remember key and value serialization are configured completely separately |
| A custom serializer never gets applied | The custom class was not correctly referenced in the configuration | Verify the fully qualified class name is correct in the configuration |
| Serialization succeeds but the consumer cannot deserialize | Producer and consumer sides use mismatched formats | Align serializer and deserializer covered next formats on both sides |

> **Note**
> 
> Kafka's key and value serialization are configured completely independently. A mismatch on either side alone can break a record without affecting the other.

---

## 12. Testing Performance & Security

### Testing

Verify both key and value serialization independently produce correct byte output for representative test data.

### Performance

A lightweight key serializer such as StringSerializer adds negligible overhead compared to a heavier value serializer for a complex payload.

### Security

The same sensitive data considerations generally apply independently to whatever a custom or JSON serializer encodes into the key or value.

---

## 13. Best Practices

- Use a lightweight serializer such as StringSerializer for simple keys
- Reserve a richer serializer like JSON for complex payloads
- Keep key and value serializer configuration explicit rather than relying on defaults
- Align serializer and deserializer covered next configuration consistently across producers and consumers
- Build a custom serializer only when the common built in options fall short

### Key Takeaway

1. Kafka defines its own Serializer interface distinct from general messaging serialization
2. Key and value are serialized completely independently by their own configured serializers
3. A simple string key often needs only StringSerializer while a complex value needs more
4. This sets up JSON serializer and deserializer covered as dedicated topics right after this one

