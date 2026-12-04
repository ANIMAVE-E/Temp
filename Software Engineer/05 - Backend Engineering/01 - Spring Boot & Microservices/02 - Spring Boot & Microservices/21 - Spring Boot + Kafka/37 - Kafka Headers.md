# Kafka Headers

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-kafka-headers

*Kafka headers add a third metadata channel to a record's key and value kept entirely separate from the business payload.*

![Record carries a key and a value with headers adding a third metadata channel separate from business payload entirely](../images/spring-boot-microservices-a-to-z-kafka-headers/1788156445131-307872330.png)

---

## 1. What are Kafka Headers?

Kafka headers are key value byte array pairs attached to a record alongside its key and value.

They can be read without deserializing the main payload making them cheap to inspect.

They are commonly used for tracing information and type info such as the headers added by JsonSerializer.

> 💡 **Definition**
> 
> Kafka headers are key value byte array pairs attached to a record as a metadata channel entirely separate from its business payload.

---

## 2. Why Kafka Headers Matter

Mixing metadata into the payload itself would force every consumer to fully deserialize a record just to read routing information.

Headers let that metadata travel alongside the payload without touching or bloating it.

### What Kafka Headers Provide

- A metadata channel separate from the actual business payload
- Cheap inspection without full deserialization
- A natural place for tracing and type info
- Consistent propagation across producer and consumer boundaries

---

## 3. Analogy: A Shipping Label

Picture a shipping label on a package where the label carries tracking info separate from contents and warehouse staff read the label without opening the package.

> 💡 **Analogy**
> 
> A shipping label on a package carries tracking info separate from contents. Warehouse staff read the label without opening the package at every stop along the route. Kafka headers play that exact same role for a record.

![A shipping label on a package with label carrying tracking info separate from contents and warehouse staff reading the label without opening the package](../images/spring-boot-microservices-a-to-z-kafka-headers/1788156445697-578511195.png)

---

## 4. Core Concepts

A few core ideas define exactly how Kafka headers behave.

### 4.1 Key Value Byte Array Pairs

Headers are simple key value byte array pairs attached per record.

### 4.2 Readable Without Full Deserialization

Headers are readable without deserializing the main payload making inspection cheap.

### 4.3 Common Uses

Headers are commonly used for tracing and type info such as JsonSerializer's added headers.

![Core Kafka header ideas including key value byte array pairs attached per record readable without deserializing the main payload and commonly used for tracing and type info already](../images/spring-boot-microservices-a-to-z-kafka-headers/1788156446265-54204326.png)

---

## 5. How It Works

Headers travel intact through the broker exactly like the rest of a record.

1. A producer attaches headers to a record
2. The record travels through the broker intact
3. A consumer reads headers before full deserialization
4. Routing or filtering decisions are made cheaply

![Producer attaching headers to a record with record traveling through the broker intact consumer reading headers before full deserialization and routing or filtering decisions made cheaply](../images/spring-boot-microservices-a-to-z-kafka-headers/1788156446852-652253419.png)

---

## 6. Architecture & Components

Headers are a first class part of the Kafka record format.

- Headers interface as the API surface for reading and writing them
- RecordHeader as a single key value entry
- JsonSerializer as a common producer of type headers
- Consumer record API exposing headers alongside key and value

| Header Use Case | Purpose |
|---|---|
| Type headers | Let a generic consumer deserialize correctly using JsonSerializer's added metadata |
| Custom tracing headers | Carry a request id across service boundaries for full trace reconstruction |

---

## 7. Setup & Configuration

No special configuration is required to use headers beyond the standard producer and consumer setup.

**java**

```java
ProducerRecord<String, OrderPlacedMessage> record = new ProducerRecord<>("order.events", orderId, message);
record.headers().add("correlationId", correlationId.getBytes(StandardCharsets.UTF_8));
kafkaTemplate.send(record);
```

This exact call attaches a correlationId header alongside the standard record fields.

---

## 8. Basic Implementation

A listener method reads a header directly using the Header annotation.

**java**

```java
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(@Payload OrderPlacedMessage message, @Header("correlationId") String correlationId) { log.info("Processing order with correlationId=" + correlationId);
}
```

This exact listener reads the correlationId header directly without touching the main payload.

---

## 9. Advanced Concepts

Headers support both automatically added and manually attached metadata side by side.

### 9.1 Type Headers

JsonSerializer adds type headers automatically letting a generic consumer deserialize correctly.

### 9.2 Custom Tracing Headers

Custom tracing headers instead carry a request id across service boundaries for end to end traceability.

![JsonSerializer adding type headers automatically letting a generic consumer deserialize correctly compared to custom tracing headers instead carrying a request id across service boundaries](../images/spring-boot-microservices-a-to-z-kafka-headers/1788156447430-887398157.png)

---

## 10. Practical / Real-World Usage

The order service attaching a correlation id header shows exactly why headers matter for observability.

- The order service attaches a correlation id header
- Downstream services propagate it automatically
- A full request trace is reconstructed across services
- No business payload field is repurposed for tracing

![Order service attaching a correlation id header with downstream services propagating it automatically and full request trace reconstructed across services](../images/spring-boot-microservices-a-to-z-kafka-headers/1788156447980-789192147.png)

---

## 11. Error Handling & Troubleshooting

Most header related issues trace back to a header being dropped or misread along the pipeline.

| Problem | Likely Cause | Fix |
|---|---|---|
| A downstream service cannot find an expected header | The producer never attached it | Verify the header is added before every relevant send call |
| Header value appears corrupted | An encoding mismatch between the producer and consumer | Standardize on a consistent character encoding for header values |
| Type headers cause deserialization errors across services | Different services using incompatible serializer configurations | Align trusted packages and type header settings across services |
| Excessive header usage bloats record size | Too much data pushed into headers instead of the payload | Reserve headers for lightweight metadata only |

> **Note**
> 
> Headers are meant for lightweight metadata not as a substitute for the actual business payload.

---

## 12. Testing Performance & Security

### Testing

Verify a header attached by a producer arrives intact at the consumer.

### Performance

Reading headers is cheaper than deserializing the full payload making them ideal for early filtering decisions.

### Security

Sensitive data should never be placed in headers since they are often logged or inspected more casually than the payload.

---

## 13. Best Practices

- Reserve headers for lightweight metadata like correlation ids
- Never place sensitive data inside a header
- Keep header naming consistent across an entire organization
- Use headers for cheap early filtering before full deserialization
- Document every custom header a team relies on

### Key Takeaway

1. Kafka headers are a metadata channel separate from a record's payload
2. They are readable cheaply without full deserialization
3. Common uses include type info and tracing
4. They should never carry sensitive business data

