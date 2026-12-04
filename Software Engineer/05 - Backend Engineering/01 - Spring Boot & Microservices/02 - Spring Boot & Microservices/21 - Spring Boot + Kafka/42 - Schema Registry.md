# Schema Registry

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-schema-registry

*A schema registry is where the schema that Avro needs shared across services lives providing centralized storage with automatic compatibility checks.*

![Avro needs a schema shared across services with schema registry as where that schema lives through centralized storage with automatic compatibility checks](../images/spring-boot-microservices-a-to-z-schema-registry/1788156801323-330521743.png)

---

## 1. What is a Schema Registry?

A schema registry is a centralized service storing and versioning schemas automatically.

It enforces a configured compatibility mode before any schema registration is accepted.

Producers and consumers fetch schemas by id efficiently rather than embedding the full schema in every message.

> 💡 **Definition**
> 
> A schema registry is a centralized service that stores versions schemas and enforces a configured compatibility mode before accepting any new schema registration.

---

## 2. Why Schema Registries Matter

Manually sharing schemas through files or documentation drifts out of sync easily as services evolve independently.

A schema registry automates that coordination catching a breaking change before it ever reaches production.

### What Schema Registries Provide

- Centralized storage and automatic versioning of every schema
- Automatic compatibility mode enforcement on every registration
- Efficient schema lookup by id rather than full inline schemas
- A single source of truth shared across every producer and consumer

---

## 3. Analogy: A Central Blueprint Office

Picture a central blueprint office for a construction project where every contractor pulls the same approved blueprint and changes are reviewed before anyone builds against them.

> 💡 **Analogy**
> 
> A central blueprint office for a construction project ensures every contractor pulls the same approved blueprint. Changes are reviewed before anyone builds against them avoiding costly mismatches. A schema registry plays that exact same coordinating role for schemas.

![A central blueprint office for a construction project with every contractor pulling the same approved blueprint and changes reviewed before anyone builds against them](../images/spring-boot-microservices-a-to-z-schema-registry/1788156801896-58472320.png)

---

## 4. Core Concepts

A few core ideas define exactly how a schema registry behaves.

### 4.1 Schemas Stored Centrally And Versioned

Schemas are stored centrally and versioned automatically as they evolve over time.

### 4.2 Compatibility Mode Enforced

A compatibility mode is enforced before a registration succeeds preventing breaking changes from being accepted.

### 4.3 Efficient Schema Lookup

Producers and consumers fetch schemas by id efficiently rather than sending the full schema with every record.

![Core schema registry ideas including schemas stored centrally and versioned automatically compatibility mode enforced before a registration succeeds and producers and consumers fetching schemas by id efficiently](../images/spring-boot-microservices-a-to-z-schema-registry/1788156802465-76266085.png)

---

## 5. How It Works

A registration attempt is checked against the configured compatibility mode before it is ever accepted.

1. A producer attempts to register a schema change
2. The registry checks it against the configured compatibility mode
3. A compatible change is accepted and versioned automatically
4. An incompatible change is rejected before anyone can use it

![Producer attempting to register a schema change with registry checking it against the configured compatibility mode compatible change accepted and versioned automatically and incompatible change rejected before anyone can use it](../images/spring-boot-microservices-a-to-z-schema-registry/1788156803047-18644464.png)

---

## 6. Architecture & Components

A schema registry sits alongside the broker as a companion service specifically for Avro users.

- Registry API as the interface for registering and fetching schemas
- Compatibility mode configuration as the enforced rule set
- Schema id as the compact reference embedded in each record
- Version history as the audit trail of every schema change

| Sharing Approach | Outcome |
|---|---|
| Manual schema sharing via files or docs | Error prone and easy to drift out of sync across services |
| Schema registry instead | Automatic enforcement removes that drift entirely |

---

## 7. Setup & Configuration

A registry url and compatibility mode are configured alongside the Avro serializer.

**yaml**

```yaml
spring: kafka: producer: properties: schema.registry.url: http://schema-registry:8081 auto.register.schemas: true
```

This exact configuration points the producer at the schema registry and automatically registers new schema versions.

---

## 8. Basic Implementation

A producer send call works exactly the same as any Avro publish once the registry is configured.

**java**

```java
kafkaTemplate.send("order.events", orderId, avroOrderPlacedMessage);
```

This exact call transparently registers or reuses the schema through the configured schema registry.

---

## 9. Advanced Concepts

Choosing manual sharing versus a schema registry shapes how safely a team can evolve schemas over time.

### 9.1 Manual Schema Sharing

Manual schema sharing via files or docs is error prone and easy to drift out of sync.

### 9.2 Schema Registry

A schema registry instead provides automatic enforcement removing that drift entirely.

![Manual schema sharing via shared files or docs being error prone and easy to drift out of sync compared to schema registry instead providing automatic enforcement removing that drift entirely](../images/spring-boot-microservices-a-to-z-schema-registry/1788156803615-202616351.png)

---

## 10. Practical / Real-World Usage

Twenty microservices sharing order event schemas shows exactly why a schema registry matters at scale.

- Twenty microservices share order event schemas
- The schema registry enforces compatibility automatically
- A breaking change is rejected before it reaches production
- No single team has to manually track every consumer's schema assumptions

![Twenty microservices sharing order event schemas with schema registry enforcing compatibility automatically so a breaking change is rejected before it reaches production](../images/spring-boot-microservices-a-to-z-schema-registry/1788156804230-980337000.png)

---

## 11. Error Handling & Troubleshooting

Most schema registry related issues trace back to a misconfigured compatibility mode or an unreachable registry.

| Problem | Likely Cause | Fix |
|---|---|---|
| A schema registration is unexpectedly rejected | The proposed change violates the configured compatibility mode | Review the change against schema evolution rules and adjust it |
| Producer fails to connect at startup | An unreachable or misconfigured registry url | Verify network connectivity and the configured registry url |
| Different services see inconsistent schema versions | Caching of stale schema lookups client side | Verify client side caching configuration and refresh behavior |
| Auto registration creates unexpected schema versions | auto.register.schemas enabled without team review | Disable automatic registration in production for reviewed rollouts |

> **Note**
> 
> A schema registry's compatibility mode should match the actual deployment order a team follows across producers and consumers.

---

## 12. Testing Performance & Security

### Testing

Verify a deliberately incompatible schema change is rejected by the registry before deployment.

### Performance

Referencing schemas by id rather than inlining them keeps record payloads compact and lookup overhead minimal.

### Security

A schema registry should carry access controls restricting who can register new schema versions.

---

## 13. Best Practices

- Choose a compatibility mode deliberately matching actual deployment order
- Disable automatic registration in production for reviewed rollouts
- Restrict schema registration access through proper access controls
- Monitor registry availability since producers depend on it
- Document every schema's version history and compatibility rationale

### Key Takeaway

1. A schema registry centrally stores and versions schemas
2. It enforces a configured compatibility mode on every registration
3. It removes the drift risk of manual schema sharing entirely
4. It is the standard companion for Avro based Kafka pipelines

