# Schema Evolution

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-schema-evolution

*Schema evolution adds controlled change over time to what json messages otherwise leave with no enforced structure ensuring producers and consumers stay safely compatible.*

![Json messages have no enforced structure with schema evolution adding controlled change over time so producers and consumers must stay safely compatible](../images/spring-boot-microservices-a-to-z-schema-evolution/1788156654391-841952544.png)

---

## 1. What is Schema Evolution?

Schema evolution is the discipline of changing a message's structure over time without breaking existing producers or consumers.

Backward compatible changes let new consumers read data written by old producers.

Forward compatible changes instead let old consumers keep reading data written by new producers.

> 💡 **Definition**
> 
> Schema evolution is the practice of changing a message's structure over time in a way that keeps existing producers and consumers working correctly together.

---

## 2. Why Schema Evolution Matters

In a distributed system producers and consumers deploy independently making a synchronized schema change impossible.

Following compatibility rules lets teams evolve a schema safely without ever requiring every service to deploy at once.

### What Schema Evolution Provides

- A framework for safely changing a message's structure over time
- Independent deployability of producers and consumers
- A clear distinction between safe and breaking changes
- A foundation the Avro and schema registry topics build on next

---

## 3. Analogy: A Renovated Building

Picture a renovated building while tenants still live in it where changes are made carefully without locking anyone out and old and new floor plans must stay walkable together.

> 💡 **Analogy**
> 
> A renovated building while tenants still live in it makes changes carefully without locking anyone out. Old and new floor plans must stay walkable together during the transition. Schema evolution manages message changes the exact same careful way.

![A renovated building while tenants still live in it with changes made carefully without locking anyone out and old and new floor plans staying walkable together](../images/spring-boot-microservices-a-to-z-schema-evolution/1788156655240-826008011.png)

---

## 4. Core Concepts

A few core ideas define exactly how schema evolution decisions are classified.

### 4.1 Backward Compatible Changes

Backward compatible changes let new consumers read old data written before the change.

### 4.2 Forward Compatible Changes

Forward compatible changes let old consumers read new data written after the change.

### 4.3 Breaking Changes

Breaking changes require coordinated migration instead since neither direction of compatibility holds.

![Core schema evolution ideas including backward compatible changes letting new consumers read old data forward compatible changes letting old consumers read new data and breaking changes requiring coordinated migration instead](../images/spring-boot-microservices-a-to-z-schema-evolution/1788156656025-212859177.png)

---

## 5. How It Works

A proposed schema change is checked against compatibility rules before it is ever deployed.

1. A team proposes a field addition on a message
2. Compatibility is checked against existing consumers
3. A safe change is added as an optional field with a default
4. Old and new consumers both keep working correctly

![Team proposing a field addition on a message with compatibility checked against existing consumers safe change added as an optional field with a default and old and new consumers both keeping working correctly](../images/spring-boot-microservices-a-to-z-schema-evolution/1788156656819-641523272.png)

---

## 6. Architecture & Components

Schema evolution relies on disciplined change practices rather than any single Kafka feature alone.

- Optional fields with sensible defaults as the safest change type
- Compatibility mode as the enforced rule set for a schema
- Schema registry as what enforces these rules automatically in practice
- Consumer deserialization logic as what exercises compatibility

| Change Type | Compatibility Outcome |
|---|---|
| Adding an optional field with a default | Safe and non breaking for every existing consumer |
| Renaming or removing a field | Breaks existing consumers without careful migration |

---

## 7. Setup & Configuration

A message class adds a new field as optional with a sensible default value.

**java**

```java
public class OrderPlacedMessage { private String orderId; private double totalAmount; private double discountAmount = 0.0;
}
```

This exact discountAmount field defaults to zero keeping older consumers fully compatible even if they never expect it.

---

## 8. Basic Implementation

An older listener can safely ignore a newly added field entirely.

**java**

```java
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This exact listener still works correctly even after discountAmount was added since it simply never references that new field.

---

## 9. Advanced Concepts

Understanding exactly which changes stay safe versus which break compatibility is the core skill of schema evolution.

### 9.1 Adding An Optional Field

Adding an optional field with a default is safe and non breaking for every existing consumer.

### 9.2 Renaming Or Removing A Field

Renaming or removing a field instead breaks existing consumers without a carefully coordinated migration.

![Adding an optional field with a default being safe and non breaking for every existing consumer compared to renaming or removing a field instead breaking existing consumers without careful migration](../images/spring-boot-microservices-a-to-z-schema-evolution/1788156657484-809419318.png)

---

## 10. Practical / Real-World Usage

The order placed message needing a new discount field shows exactly how safe schema evolution plays out.

- The order placed message needs a new discount field
- The field is added as optional with a zero default
- Older consumers still deserialize the message without error
- No coordinated deployment across every service was required

![Order placed message needing a new discount field with field added as optional with a zero default so older consumers still deserialize the message without error](../images/spring-boot-microservices-a-to-z-schema-evolution/1788156658331-330214649.png)

---

## 11. Error Handling & Troubleshooting

Most schema evolution related issues trace back to a change that was assumed safe but was not.

| Problem | Likely Cause | Fix |
|---|---|---|
| An older consumer fails to deserialize new messages | A required field was removed without a coordinated migration | Treat field removal as a breaking change requiring careful rollout |
| A field rename silently breaks downstream logic | Consumers still referencing the old field name | Add the new field alongside the old one before eventually deprecating it |
| Inconsistent behavior across service versions | No shared compatibility mode agreed upon by the team | Adopt a schema registry to enforce compatibility automatically |
| A breaking change reaches production unnoticed | No compatibility check performed before deployment | Add automated compatibility checks to the deployment pipeline |

> **Note**
> 
> The safest schema evolution changes only ever add optional fields with sensible defaults.

---

## 12. Testing Performance & Security

### Testing

Verify both old and new message versions deserialize correctly against both old and new consumer code.

### Performance

Schema evolution itself adds no runtime overhead beyond the standard serialization elsewhere in this module.

### Security

A poorly evolved schema can inadvertently expose or misinterpret sensitive fields so review changes carefully.

---

## 13. Best Practices

- Prefer adding optional fields with sensible defaults over renaming or removing existing ones
- Treat field removal as a breaking change requiring careful coordinated migration
- Adopt a schema registry to enforce compatibility mode automatically
- Test both old and new consumer code against both old and new message versions
- Document every schema change and its compatibility classification

### Key Takeaway

1. Schema evolution lets a message's structure change safely over time
2. Backward and forward compatibility define which changes stay safe
3. Adding optional fields with defaults is the safest kind of change
4. Breaking changes require careful coordinated migration rather than a silent deploy

