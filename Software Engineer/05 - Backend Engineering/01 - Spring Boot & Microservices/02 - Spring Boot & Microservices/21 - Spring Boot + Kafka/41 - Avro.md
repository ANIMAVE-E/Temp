# Avro

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-avro

*Avro is a compact binary format with a schema giving schema evolution enforced programmatically rather than the loose structure json leaves in place.*

![Json is human readable but loose with Avro instead as a compact binary format with a schema enforcing schema evolution programmatically](../images/spring-boot-microservices-a-to-z-avro/1788156727737-944272503.png)

---

## 1. What is Avro?

Avro is a data serialization format defining its schema separately in a json descriptor file rather than inline with each message.

It encodes records compactly in binary making payloads noticeably smaller than plain json.

A consumer needs the matching schema to correctly deserialize an Avro binary payload.

> 💡 **Definition**
> 
> Avro is a binary serialization format that pairs a compact encoded payload with a separately defined schema enabling both compactness and enforced structure.

---

## 2. Why Avro Matters

Json's loose structure leaves schema enforcement entirely up to application discipline.

Avro instead makes the schema an explicit first class artifact letting schema evolution be enforced programmatically rather than by convention alone.

### What Avro Provides

- A compact binary encoding smaller than equivalent json
- An explicit schema artifact separate from the payload
- Programmatic enforcement of schema evolution rules
- A natural pairing with a schema registry covered next

---

## 3. Analogy: A Standardized Shipping Container

Picture a standardized shipping container with fixed dimensions where every port handles it predictably worldwide and loose cardboard boxes instead vary wildly in size.

> 💡 **Analogy**
> 
> A standardized shipping container with fixed dimensions lets every port handle it predictably worldwide. Loose cardboard boxes instead vary wildly in size making handling inconsistent. Avro brings that exact same predictability to message payloads.

![A standardized shipping container with fixed dimensions with every port handling it predictably worldwide and loose cardboard boxes instead varying wildly in size](../images/spring-boot-microservices-a-to-z-avro/1788156728382-827917101.png)

---

## 4. Core Concepts

A few core ideas define exactly how Avro behaves.

### 4.1 Schema Defined Separately

An Avro schema is defined separately in a json descriptor file rather than embedded per record.

### 4.2 Compact Binary Encoding

Records are encoded compactly in binary making payloads smaller than plain json.

### 4.3 Schema Required To Deserialize

A matching schema is required to correctly deserialize the binary payload.

![Core Avro ideas including schema defined separately in a json descriptor file compact binary encoding smaller than plain json and schema required to deserialize the binary payload](../images/spring-boot-microservices-a-to-z-avro/1788156729016-340435321.png)

---

## 5. How It Works

A shared avsc schema file drives both serialization and deserialization consistently.

1. An Avro schema is defined once in an avsc file
2. A producer serializes a record using that schema
3. Compact binary bytes are sent to the broker
4. A consumer deserializes using the matching schema

![Avro schema defined once in an avsc file with producer serializing a record using that schema compact binary bytes sent to the broker and consumer deserializing using the matching schema](../images/spring-boot-microservices-a-to-z-avro/1788156729705-363813263.png)

---

## 6. Architecture & Components

Avro introduces a new serialization layer distinct from JsonSerializer used earlier in this module.

- Avsc schema file as the schema's actual definition
- AvroSerializer and AvroDeserializer as the producer and consumer side implementations
- Generated Java classes from the schema for type safe usage
- Schema registry as the typical companion for distributing schemas

| Format Choice | Tradeoff |
|---|---|
| JsonSerializer | Simpler setup but no automatic compatibility enforcement |
| Avro | Stronger guarantees but adds coordination overhead through a shared schema |

---

## 7. Setup & Configuration

An avsc file defines the schema before any serializer configuration happens.

**json**

```json
{ "type": "record", "name": "OrderPlacedMessage", "fields": [ { "name": "orderId", "type": "string" }, { "name": "totalAmount", "type": "double" } ]
}
```

This exact schema defines the OrderPlacedMessage record's exact field structure for Avro serialization.

---

## 8. Basic Implementation

A KafkaTemplate configured for Avro serializes generated model classes directly.

**java**

```java
kafkaTemplate.send("order.events", orderId, avroOrderPlacedMessage);
```

This exact call publishes an already generated Avro record exactly like any other typed producer send call.

---

## 9. Advanced Concepts

Choosing between JsonSerializer and Avro depends on how much a workload values compactness and enforced schema structure.

### 9.1 JsonSerializer

JsonSerializer needs no shared schema file giving simpler setup but no automatic compatibility enforcement.

### 9.2 Avro

Avro instead requires a shared schema file giving stronger guarantees but adding coordination overhead.

![JsonSerializer needing no shared schema file being simpler setup but no automatic compatibility enforcement compared to Avro instead requiring a shared schema file with stronger guarantees but added coordination overhead](../images/spring-boot-microservices-a-to-z-avro/1788156730517-968361734.png)

---

## 10. Practical / Real-World Usage

A high volume analytics pipeline needing compactness shows exactly why Avro was chosen.

- A high volume analytics pipeline needs compactness
- Avro is chosen over json for smaller payloads
- Network and storage costs drop noticeably
- Enforced schema structure catches mistakes earlier than json would

![High volume analytics pipeline needing compactness with Avro chosen over json for smaller payloads so network and storage costs drop noticeably](../images/spring-boot-microservices-a-to-z-avro/1788156731185-284564720.png)

---

## 11. Error Handling & Troubleshooting

Most Avro related issues trace back to a schema mismatch between producer and consumer.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer fails to deserialize a record | Producer and consumer using mismatched schema versions | Ensure both sides reference the exact same registered schema |
| Binary payload appears corrupted | A serializer and deserializer mismatch across formats | Confirm both sides consistently use Avro rather than mixing formats |
| Generated classes fail to compile | An invalid avsc schema definition | Validate the avsc file against Avro's schema specification |
| Schema changes break existing consumers | A breaking change made without following compatibility rules | Apply schema evolution rules from the previous topic |

> **Note**
> 
> Avro's compactness comes specifically from relying on an external schema rather than embedding field names in every record.

---

## 12. Testing Performance & Security

### Testing

Verify a record serialized with Avro deserializes correctly using the exact matching schema.

### Performance

Avro's compact binary encoding meaningfully reduces network and storage costs compared to plain json.

### Security

Avro introduces no new security surface beyond the standard serialization mechanics elsewhere in this module.

---

## 13. Best Practices

- Choose Avro for high volume workloads valuing compactness and structure
- Keep avsc schema files under version control alongside application code
- Pair Avro with a schema registry for automatic compatibility enforcement
- Apply schema evolution rules to every Avro schema change
- Prefer generated model classes over manual field access for type safety

### Key Takeaway

1. Avro is a compact binary format paired with an explicit schema
2. It encodes records smaller than equivalent plain json
3. A matching schema is required for correct deserialization
4. It naturally pairs with a schema registry covered next

