# JSON Messages

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-json-messages

*JSON is the format serialization lands on most often in practice for message payloads thanks to being readable language agnostic and requiring no upfront schema infrastructure.*

![The serialization format choice with JSON winning in practice most often for being human readable and language agnostic](../images/spring-boot-microservices-a-to-z-json-messages/1788113783932-266456794.png)

---

## 1. What are JSON Messages?

A JSON message is a message whose payload is serialized as JSON text rather than a compact binary format.

Despite binary alternatives like Avro and Protobuf being more compact and faster JSON wins in practice for most real world messaging use cases.

It is human readable for direct inspection language agnostic for any consumer in any language and requires no schema registry infrastructure to get started.

Jackson already referenced elsewhere in this course is the default library Spring Boot uses to convert objects to and from JSON.

> 💡 **Definition**
> 
> A JSON message is a message serialized as readable JSON text rather than a compact binary format trading some size and speed for readability and portability.

---

## 2. Why JSON Messages Matter

Being able to directly read a message's contents in broker tooling without any special decoder speeds up debugging enormously.

Being language agnostic also means a consumer written in a completely different language can still parse the exact same message without any special coordination.

### What JSON Messages Provide

- Direct human readability for debugging and inspecting messages
- Language agnostic parsing usable by any consumer regardless of implementation language
- No required schema registry infrastructure to get started quickly
- Wide tooling and library support across the entire ecosystem

---

## 3. Analogy: An International Shipping Label

Think of JSON like an international shipping label written in plain text that anyone in any country can read rather than a proprietary code only one specific company's own systems understand.

> 💡 **Analogy**
> 
> A proprietary shipping code might be more compact but only the company that invented it can read it. A plain text label anyone anywhere can read costs a little more space but works universally. JSON plays that exact same universally readable role for a message.

![An international shipping label written in plain text anyone can read compared to a proprietary code only one company understands](../images/spring-boot-microservices-a-to-z-json-messages/1788113784483-45884012.png)

---

## 4. Core Concepts

A few core ideas define exactly why JSON dominates real world messaging.

### 4.1 Readable For Direct Inspection

A JSON message can be read directly in broker tooling without any special decoder speeding up troubleshooting significantly.

### 4.2 Language Agnostic Parsing

Any consumer regardless of its implementation language can parse standard JSON without coordination on a shared binary schema.

### 4.3 No Schema Registry Required To Start

JSON requires no upfront schema registry infrastructure letting a team get started quickly before considering stricter enforcement later.

![Core JSON message ideas including readable for direct inspection language agnostic parsing and no schema registry infrastructure required to start](../images/spring-boot-microservices-a-to-z-json-messages/1788113785049-221083458.png)

---

## 5. How It Works

Jackson transparently handles the conversion on both the producer and consumer sides.

1. A producer has a Java object ready to send
2. Jackson converts it into JSON text
3. It is sent as UTF eight bytes to the broker
4. A consumer's Jackson instance parses it back into a usable object

![A producer with a Java object converted to JSON text by Jackson sent as UTF eight bytes to the broker and parsed back by the consumer's Jackson instance](../images/spring-boot-microservices-a-to-z-json-messages/1788113785648-831251014.png)

---

## 6. Architecture & Components

JSON messages fit directly into the serialization mechanism.

- Serialization as the broader concept JSON is one concrete choice within
- Jackson already referenced elsewhere in this course as the library performing the conversion
- JsonProperty and similar annotations for controlling exactly how a class maps to JSON
- Event vs command covered in the very next topic as the final conceptual distinction closing this module

| Choice | Trade Off |
|---|---|
| JSON | Readable and portable at some size and speed cost |
| Avro or Protobuf | Compact and fast but needs its own schema infrastructure |

---

## 7. Setup & Configuration

A JSON serializer is configured on the broker client for a given message type.

**yaml**

```yaml
spring: kafka: producer: value-serializer: org.springframework.kafka.support.serializer.JsonSerializer consumer: value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
```

This configures both the producer and consumer sides to use JSON consistently for every message's payload.

---

## 8. Basic Implementation

JsonProperty controls exactly how a field maps into the resulting JSON shape.

**java**

```java
public class OrderPlacedMessage { @JsonProperty("order_id") private final Long orderId;
}
```

This ensures the field serializes using a specific JSON key name rather than the default Java field name giving explicit control over the resulting shape.

---

## 9. Advanced Concepts

JSON's flexibility comes with a real trade off worth understanding honestly.

### 9.1 Verbosity And Lack Of Enforced Schema

JSON has no enforced schema by default which trades verbose text and flexible shape for the simplicity of not needing schema infrastructure.

### 9.2 Adding A Schema Registry Later

A schema registry can be added later on top of JSON for stricter enforcement at some extra infrastructure cost once a team needs it.

![JSON having no enforced schema by default trading verbosity and flexibility compared to a schema registry added later for stricter enforcement at some cost](../images/spring-boot-microservices-a-to-z-json-messages/1788113786231-181239338.png)

---

## 10. Practical / Real-World Usage

A team debugging a stuck message shows exactly why JSON's readability pays off in practice.

- A team notices a message stuck without being processed correctly
- They open the broker's tooling and read the JSON payload directly
- No special decoder or binary schema lookup is needed to understand it
- The root cause is spotted in seconds rather than requiring extra tooling

![A team debugging a stuck message opening broker tooling and reading the JSON directly spotting the root cause in seconds](../images/spring-boot-microservices-a-to-z-json-messages/1788113786795-139491182.png)

---

## 11. Error Handling & Troubleshooting

Most JSON message related problems come from field name mismatches or missing serializer configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| A field appears missing after deserialization | The JSON key name does not match the expected field name | Use JsonProperty as shown in the basic implementation to control the mapping explicitly |
| Deserialization fails immediately at startup | No JsonDeserializer was configured for that message type | Configure the deserializer as shown in the setup section |
| Message size grows unexpectedly large under high volume | JSON's inherent verbosity becomes a genuine cost at scale | Consider a binary format if size matters at that volume |
| No schema enforcement catches a bad payload | JSON has no enforced schema by default as covered in the advanced section | Consider a schema registry if stricter enforcement becomes necessary |

> **Note**
> 
> JSON trades some size and speed for readability and portability. This is usually the right trade off unless a team operates at a scale where those costs become significant.

---

## 12. Testing Performance & Security

### Testing

Verify JSON serialization and deserialization round trips correctly for every message type used in the system.

### Performance

JSON adds a genuine but usually acceptable overhead compared to binary formats which only matters meaningfully at very high message volume.

### Security

Avoid including sensitive data directly in a JSON payload since its readability also means anyone with broker access can read it just as easily.

---

## 13. Best Practices

- Default to JSON for most messaging use cases given its readability and portability
- Use JsonProperty deliberately to control the exact resulting shape
- Consider a binary format only once size or speed becomes a bottleneck
- Add a schema registry only once stricter enforcement becomes necessary
- Avoid sensitive data in a JSON payload given its inherent readability

### Key Takeaway

1. JSON wins in practice for most messaging use cases despite binary formats being more compact
2. It is human readable language agnostic and needs no upfront schema infrastructure
3. Its main cost is verbosity and a lack of enforced schema by default
4. This closes out the serialization discussion before event versus command covered in the final topic of this module

