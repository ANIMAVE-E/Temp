# JSON Serializer

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-json-serializer

*Spring Kafka's JsonSerializer is the specific concrete implementation of the Serializer interface using Jackson already referenced elsewhere in this course and adding a type header by default.*

![The Serializer interface with JsonSerializer as the specific concrete implementation using Jackson already referenced under the hood](../images/spring-boot-microservices-a-to-z-json-serializer/1788154332613-760515130.png)

---

## 1. What is JsonSerializer?

JsonSerializer is Spring Kafka's specific concrete implementation of the Serializer interface.

It uses Jackson already referenced elsewhere in this course under the hood to convert a Java object into JSON bytes.

By default it also attaches a type header to the record naming the exact Java class so the consumer's JsonDeserializer knows exactly what class to deserialize into.

That default behavior can be disabled for genuine cross language compatibility already praised in the general JSON messages topic earlier in this module.

> 💡 **Definition**
> 
> JsonSerializer is Spring Kafka's Jackson already referenced backed implementation of the Serializer interface adding a type header by default naming the Java class.

---

## 2. Why JsonSerializer Matters

Implementing the Serializer interface manually for every message class would be tedious and error prone.

JsonSerializer provides a ready made general purpose implementation that works for essentially any plain Java object without custom code.

### What JsonSerializer Provides

- A ready made general purpose implementation of the Serializer interface
- Automatic conversion of any plain Java object into JSON bytes
- A default type header letting a consumer know exactly what class to expect
- The option to disable that type header for genuine cross language compatibility

---

## 3. Analogy: A Shipping Label With A Contents Tag

Continuing the letter think of the type header like a shipping label including a contents tag naming exactly what item is inside letting the recipient know exactly what box to unpack it into rather than guessing.

> 💡 **Analogy**
> 
> A shipping label with a contents tag lets the recipient know exactly what to expect before even opening the package. Without that tag they would need to guess or open it carefully to find out. JsonSerializer's type header plays that exact same helpful role for a Java consumer.

![A letter with a shipping label including a contents tag naming the item so the recipient knows exactly what box to unpack into](../images/spring-boot-microservices-a-to-z-json-serializer/1788154333176-651815203.png)

---

## 4. Core Concepts

A few core ideas define exactly how JsonSerializer behaves.

### 4.1 Backed By Jackson

JsonSerializer relies on Jackson already referenced elsewhere in this course to perform the underlying object to JSON conversion.

### 4.2 Adds A Type Header By Default

By default JsonSerializer attaches a type header naming the exact Java class the record's value represents.

### 4.3 Can Be Disabled For Cross Language Compatibility

That type header can be disabled for genuine cross language compatibility already praised in the general JSON messages topic when a non Java consumer needs to read the same data.

![Core JSON serializer ideas including backed by Jackson already referenced adds a type header by default and can be disabled for cross language compatibility](../images/spring-boot-microservices-a-to-z-json-serializer/1788154333745-43320.png)

---

## 5. How It Works

A send call with a Java object results in both JSON bytes and a type header attached to the resulting record.

1. The producer calls send with a Java object
2. JsonSerializer converts it into JSON bytes
3. A type header is attached by default naming the exact Java class
4. The record is sent with both the JSON bytes and that type header

![A producer calling send with a Java object converted to JSON bytes by JsonSerializer with a type header attached and sent together as one record](../images/spring-boot-microservices-a-to-z-json-serializer/1788154334325-857243120.png)

---

## 6. Architecture & Components

JsonSerializer sits directly on top of the Serializer interface and Jackson elsewhere.

- Serializer interface as what JsonSerializer implements
- Jackson already referenced elsewhere in this course as the underlying conversion library
- JsonDeserializer covered in the very next topic as the consumer side counterpart
- The general JSON messages topic as the broader concept this Kafka specific class implements

| Type Header Setting | Consequence |
|---|---|
| Enabled default | Convenient within a Java only ecosystem |
| Disabled | Cross language compatible for any consumer |

---

## 7. Setup & Configuration

JsonSerializer is configured directly as the value serializer on the producer.

**yaml**

```yaml
spring: kafka: producer: value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
```

This configures JsonSerializer as the value serializer handling every message's payload automatically through Jackson already referenced elsewhere.

---

## 8. Basic Implementation

The type header can be disabled explicitly for genuine cross language compatibility already praised elsewhere.

**java**

```java
@Bean
public ProducerFactory<String, Object> producerFactory() { Map<String, Object> props = new HashMap<>(); props.put(JsonSerializer.ADD_TYPE_INFO_HEADERS, false); return new DefaultKafkaProducerFactory<>(props);
}
```

This disables the default type header letting the resulting JSON be read by any consumer regardless of implementation language.

---

## 9. Advanced Concepts

The type header's default behavior directly trades convenience against genuine language independence.

### 9.1 Type Header Enabled By Default

The default enabled type header is convenient within a Java only ecosystem letting the consumer infer the exact class automatically.

### 9.2 Type Header Disabled For Cross Language Compatibility

Disabling the type header instead produces cross language compatible output already praised as JSON's core benefit in the general JSON messages topic earlier in this module.

![The type header enabled by default being convenient within a Java only ecosystem compared to disabled being cross language compatible](../images/spring-boot-microservices-a-to-z-json-serializer/1788154334909-773115292.png)

---

## 10. Practical / Real-World Usage

An OrderPlacedMessage sent by the order service shows exactly how the type header helps a Java consumer on the other side.

- The order service sends an OrderPlacedMessage
- JsonSerializer converts it and tags the type by default
- The inventory service's JSON deserializer covered fully in the very next topic knows exactly what class to build
- No manual type mapping configuration is needed on the consuming side

![An OrderPlacedMessage sent by the order service with JsonSerializer converting and tagging the type so the inventory service consumer knows exactly what to build](../images/spring-boot-microservices-a-to-z-json-serializer/1788154335474-749421552.png)

---

## 11. Error Handling & Troubleshooting

Most JsonSerializer related problems come from mismatched type headers or incompatible classes across services.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer fails to find the referenced class | The type header names a class that does not exist on the consumer's classpath | Ensure both sides share a common class or disable the type header entirely |
| A non Java consumer cannot cleanly parse the JSON | The default type header added an unexpected extra field | Disable the type header as shown in the basic implementation |
| Serialization succeeds but produces unexpected extra fields | The type header was left enabled unintentionally | Deliberately decide whether the type header serves this specific use case |
| A schema change breaks deserialization for older messages | The referenced type header no longer matches the current class shape | Plan for schema evolution generally in an earlier module |

> **Note**
> 
> Disable the default type header whenever genuine cross language compatibility already praised in the general JSON messages topic matters more than Java specific convenience.

---

## 12. Testing Performance & Security

### Testing

Verify JsonSerializer produces the expected JSON bytes and type header behavior consistently across representative test data.

### Performance

JsonSerializer's overhead is generally negligible though the extra type header does add a small amount to each record's overall size.

### Security

A type header naming an internal Java class can incidentally reveal implementation details worth considering for externally facing topics.

---

## 13. Best Practices

- Use JsonSerializer as the default choice for most Spring Kafka producer payloads
- Disable the type header explicitly whenever a non Java consumer needs to read the data
- Keep producer and consumer classes aligned to avoid type header mismatches
- Consider whether the type header serves a given use case before relying on it
- Plan for schema evolution when class shapes might change over time

### Key Takeaway

1. JsonSerializer is Spring Kafka's Jackson already referenced backed implementation of Serializer
2. It adds a type header by default naming the exact Java class
3. That header can be disabled for genuine cross language compatibility already praised earlier
4. This sets up JSON deserializer covered as the very next topic in this module

