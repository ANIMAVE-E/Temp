# Event Schema

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-event-schema

*An event schema is the machine checkable definition behind an event contract since a tool can validate an event against a schema without any human reading it.*

![Event versioning covered evolving a contract without breaking consumers while an event schema is the machine checkable definition behind that contract since a tool can validate an event against a schema without any human reading it](../images/spring-boot-microservices-a-to-z-event-schema/1788419458222-217951696.png)

---

## 1. What is an Event Schema?

A schema registry stores every schema version in one central location.

Producers validate an event against the schema before publishing it.

Consumers use the same schema to deserialize incoming events correctly.

> 💡 **Definition**
> 
> An event schema is a machine checkable definition where a schema registry stores every schema version in one central location producers validate an event against the schema before publishing it and consumers use the same schema to deserialize incoming events correctly.

---

## 2. Why Event Schema Matters

Letting each team define its own ad hoc event format without a shared schema creates inconsistent formats that are impossible to validate automatically.

Registering every event schema in a shared registry instead lets the whole platform validate and deserialize events consistently.

### What A Shared Schema Registry Provides

- Automatic validation catching mistakes before an event ever publishes
- Consistent deserialization across every consumer using the same schema
- A central catalog of every event shape used across the platform
- Faster onboarding since new services can discover schemas centrally

---

## 3. Analogy: A Customs Form With Fixed Boxes

Picture a customs form with fixed boxes rather than a blank sheet of paper where an officer can check the form mechanically against the expected fields and a freeform letter would require someone to read and interpret it by hand.

> 💡 **Analogy**
> 
> A customs form with fixed boxes rather than a blank sheet of paper has an officer check the form mechanically against the expected fields. A freeform letter would require someone to read and interpret it by hand every single time. An event schema gives a system that same mechanically checkable structure instead of freeform data.

![A customs form with fixed boxes rather than a blank sheet of paper where an officer can check the form mechanically against the expected fields and a freeform letter would require someone to read and interpret it by hand](../images/spring-boot-microservices-a-to-z-event-schema/1788419458846-455627121.png)

---

## 4. Core Concepts

A few core ideas define exactly how event schemas behave.

### 4.1 A Central Registry

A schema registry stores every schema version in one central location.

### 4.2 Producer Side Validation

Producers validate an event against the schema before publishing it.

### 4.3 Consistent Deserialization

Consumers use the same schema to deserialize incoming events correctly.

![Core schema ideas including a schema registry stores every schema version in one central location producers validate an event against the schema before publishing it and consumers use the same schema to deserialize incoming events correctly](../images/spring-boot-microservices-a-to-z-event-schema/1788419459432-746564267.png)

---

## 5. How It Works

A shared schema checked at publish time and used again at consume time keeps every side of the exchange aligned.

1. A producer registers or references a schema with a schema registry
2. Before publishing the producer validates the event against that schema
3. The broker delivers the validated event to every subscribed consumer
4. Each consumer fetches the same schema to deserialize the event correctly

![Producer registering or referencing a schema with a schema registry before publishing the producer validating the event against that schema the broker delivering the validated event to every subscribed consumer and each consumer fetching the same schema to deserialize the event correctly](../images/spring-boot-microservices-a-to-z-event-schema/1788419460034-334246590.png)

---

## 6. Architecture & Components

A schema registry sits between producers and consumers as the single source of truth for every event shape.

- A schema registry such as Confluent Schema Registry or Apicurio
- Schema formats such as Avro Protobuf or JSON Schema
- Compatibility rules controlling which schema changes are allowed
- Client libraries that validate against the registry automatically

| Schema Governance Choice | Tradeoff |
|---|---|
| Letting each team define its own ad hoc event format without a shared schema | Creates inconsistent formats that are impossible to validate automatically |
| Registering every event schema in a shared registry instead | Lets the whole platform validate and deserialize events consistently |

---

## 7. Setup & Configuration

Configuring a Kafka producer to use a schema registry needs only a registry URL and a schema aware serializer.

**yaml**

```yaml
spring:
  kafka:
    producer:
      value-serializer: io.confluent.kafka.serializers.KafkaAvroSerializer
      properties:
        schema.registry.url: http://localhost:8081
```

This exact configuration validates every published event against its registered Avro schema before it reaches the broker.

---

## 8. Basic Implementation

Defining an Avro schema is a common way to give an event a strict machine checkable structure.

**json**

```json
{"type": "record", "name": "OrderCompleted", "fields": [{"name": "orderId", "type": "string"}, {"name": "totalAmount", "type": "double"}]}
```

This exact schema defines the order completed event structure enforced automatically by both producer and consumer serializers.

---

## 9. Advanced Concepts

Choosing ad hoc formats versus a shared schema registry changes whether the whole platform can validate events consistently.

### 9.1 Ad Hoc Formats

Letting each team define its own ad hoc event format without a shared schema creates inconsistent formats that are impossible to validate automatically.

### 9.2 A Shared Schema Registry

Registering every event schema in a shared registry instead lets the whole platform validate and deserialize events consistently.

![Letting each team define its own ad hoc event format without a shared schema creating inconsistent formats that are impossible to validate automatically compared to registering every event schema in a shared registry instead which lets the whole platform validate and deserialize events consistently](../images/spring-boot-microservices-a-to-z-event-schema/1788419460649-979748376.png)

---

## 10. Practical / Real-World Usage

A missing required field shows exactly how schema validation catches a mistake before it reaches production consumers.

- A developer accidentally publishes an event missing a required field
- The schema registry rejects the publish before it ever reaches the broker
- The developer fixes the mistake locally instead of breaking production consumers
- No downstream service ever sees the malformed event at all

![Developer accidentally publishing an event missing a required field the schema registry rejecting the publish before it ever reaches the broker and the developer fixing the mistake locally instead of breaking production consumers](../images/spring-boot-microservices-a-to-z-event-schema/1788419461229-75464932.png)

---

## 11. Error Handling & Troubleshooting

Most schema issues trace back to a missing registration a compatibility rule violation or a consumer using a stale schema version.

| Problem | Likely Cause | Fix |
|---|---|---|
| A publish fails with a schema validation error | The event does not match the registered schema | Fix the event to match the registered schema or register a new version |
| A schema change is rejected by the registry | The change violates the configured compatibility rule | Adjust the change to satisfy compatibility rules or bump the version |
| A consumer fails to deserialize an incoming event | The consumer is using a stale cached schema version | Refresh the consumer's schema cache from the registry |
| Different services produce inconsistent event shapes | Some services never adopted the shared schema registry | Migrate every producer to validate against the shared registry |

> **Note**
> 
> An event schema only protects the platform when every producer and consumer validates against the shared registry.

---

## 12. Testing Performance & Security

### Testing

Verify a malformed event is rejected by schema validation before it reaches the broker.

### Performance

Schema validation and binary serialization formats like Avro reduce payload size and add minimal processing overhead.

### Security

Restrict who can register new schemas since an unvetted schema could open the door to malformed or malicious event data.

---

## 13. Best Practices

- Register every event schema in a shared central registry
- Enforce compatibility rules to prevent unsafe schema changes
- Keep consumer schema caches fresh to avoid deserialization errors
- Restrict schema registration to reviewed authorized changes
- Migrate every producer onto shared schema validation

### Key Takeaway

1. An event schema is the machine checkable form of an event contract
2. A shared registry enables consistent validation across the platform
3. Compatibility rules protect against unsafe schema changes
4. The next topic covers Kafka based events as one concrete broker choice

