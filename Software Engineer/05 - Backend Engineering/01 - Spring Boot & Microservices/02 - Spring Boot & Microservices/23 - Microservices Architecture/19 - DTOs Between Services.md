# DTOs Between Services

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-dtos-between-services

*DTOs between services are where the contract API contracts described at a spec level becomes actual code with the rule to never reuse an internal entity as the wire format.*

![Api contracts described the contract at a spec level with dtos between services as where that contract becomes actual code so never reuse an internal entity as the wire format](../images/spring-boot-microservices-a-to-z-dtos-between-services/1788163652302-25825979.png)

---

## 1. What are DTOs Between Services?

A cross service DTO is separate from the JPA entity completely.

Changing an entity's column never breaks another service's client.

A DTO exposes only what consumers need.

> 💡 **Definition**
> 
> A cross service DTO is a dedicated data transfer object kept completely separate from a service's internal JPA entity exposing only the fields other services need.

---

## 2. Why DTOs Between Services Matter

Exposing an internal entity directly ties another service's client to implementation details that were never meant to be a public contract.

A dedicated cross service DTO keeps that internal structure free to change without ever breaking a consumer.

### What Cross Service DTOs Provide

- Complete separation from internal persistence structure
- Freedom to refactor internal entities safely
- Exposure limited to exactly what a consumer needs
- A stable concrete realization of the service contract

---

## 3. Analogy: A Brochure Versus An Operations Manual

Picture a public facing brochure versus an internal operations manual where the brochure shares only what outsiders need to know and the internal manual can change freely without reprinting the brochure.

> 💡 **Analogy**
> 
> A public facing brochure versus an internal operations manual has the brochure share only what outsiders need to know. The internal manual can change freely without reprinting the brochure since they are entirely separate documents. A cross service DTO plays that exact same brochure role.

![A public facing brochure versus an internal operations manual with brochure sharing only what outsiders need to know and internal manual able to change freely without reprinting the brochure](../images/spring-boot-microservices-a-to-z-dtos-between-services/1788163653191-289783789.png)

---

## 4. Core Concepts

A few core ideas define exactly how cross service DTOs behave.

### 4.1 Separate From The Entity

A DTO is separate from the JPA entity completely never reused directly.

### 4.2 Internal Changes Stay Isolated

Changing an entity's column never breaks another service's client.

### 4.3 Exposes Only What Is Needed

A DTO exposes only what consumers need.

![Core cross service dto ideas including dto is separate from the jpa entity completely changing an entitys column never breaks another services client and dto exposes only what consumers need](../images/spring-boot-microservices-a-to-z-dtos-between-services/1788163654010-429243461.png)

---

## 5. How It Works

An explicit mapping step translates an internal entity into its public DTO before anything crosses the network.

1. A service loads its internal entity from its own database
2. The entity is mapped into a dedicated response DTO before returning
3. The DTO is sent over the network to the caller
4. The caller never sees any internal entity field directly

![Service loading its internal entity from its own database with entity mapped into a dedicated response dto before returning dto sent over the network to the caller and caller never seeing any internal entity field directly](../images/spring-boot-microservices-a-to-z-dtos-between-services/1788163654656-529388622.png)

---

## 6. Architecture & Components

Cross service DTOs rely on an explicit mapping layer separate from the persistence layer.

- JPA entity as the internal persistence representation
- Dedicated response DTO as the public contract
- A mapper translating between the two representations
- The service contract as what the DTO's shape must satisfy

| DTO Strategy | Tradeoff |
|---|---|
| Exposing the entity directly | Couples consumers to internals so any internal refactor can silently break every consumer |
| Dedicated cross service DTO instead | Internal refactoring stays completely invisible to consumers |

---

## 7. Setup & Configuration

A dedicated DTO class is declared entirely separate from the JPA entity class.

**java**

```java
@Entity
public class InventoryItem { @Id private String productId; private int stockCount; private String warehouseLocation; private LocalDateTime lastRestockedAt;
} public class InventoryResponse { private String productId; private boolean isAvailable;
}
```

This exact pair shows the internal entity's full column set staying entirely hidden behind a narrow InventoryResponse DTO.

---

## 8. Basic Implementation

A mapper method translates the entity into its public DTO before returning it.

**java**

```java
public InventoryResponse toResponse(InventoryItem item) { return new InventoryResponse(item.getProductId(), item.getStockCount() > 0);
}
```

This exact mapper exposes only isAvailable rather than the entity's actual stockCount field or its warehouseLocation.

---

## 9. Advanced Concepts

Choosing whether to expose an entity directly versus a dedicated DTO dramatically affects how safely a service can evolve.

### 9.1 Exposing The Entity Directly

Exposing the entity directly couples consumers to internals so any internal refactor can silently break every consumer.

### 9.2 Dedicated Cross Service DTO

A dedicated cross service DTO instead keeps internal refactoring completely invisible to consumers.

![Exposing the entity directly coupling consumers to internals so any internal refactor can silently break every consumer compared to dedicated cross service dto instead keeping internal refactoring completely invisible to consumers](../images/spring-boot-microservices-a-to-z-dtos-between-services/1788163655239-613814052.png)

---

## 10. Practical / Real-World Usage

Inventory service renaming an internal column shows exactly why this separation matters.

- Inventory service renames an internal column
- Its public DTO field names stay exactly the same
- Order service never notices the internal change happened
- No coordination was needed with any consuming team

![Inventory service renaming an internal column with its public dto field names staying exactly the same so order service never notices the internal change happened](../images/spring-boot-microservices-a-to-z-dtos-between-services/1788163655806-148807912.png)

---

## 11. Error Handling & Troubleshooting

Most cross service DTO related issues trace back to an entity being exposed accidentally.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer breaks after an unrelated database migration | The JPA entity was returned directly instead of a DTO | Introduce a dedicated DTO and mapper layer |
| Sensitive internal fields leak to another service | A DTO was generated automatically from the entity without review | Manually define DTO fields limited to genuine consumer needs |
| Serialization errors from lazy loaded JPA associations | An entity with lazy proxies was serialized directly | Always map to a DTO before serialization |
| DTO drifts out of sync with the actual service contract | No shared source of truth between DTO and OpenAPI spec | Generate DTOs from the OpenAPI spec or vice versa consistently |

> **Note**
> 
> Returning a JPA entity directly from a controller is one of the most common ways internal coupling accidentally leaks across service boundaries.

---

## 12. Testing Performance & Security

### Testing

Verify a DTO never accidentally exposes an internal entity field that was never intended to be public.

### Performance

A narrow DTO reduces payload size compared to serializing an entire entity's fields.

### Security

A dedicated DTO is the primary defense against accidentally leaking sensitive internal fields across a service boundary.

---

## 13. Best Practices

- Never return a JPA entity directly from a controller
- Always map through a dedicated DTO before crossing a service boundary
- Expose only fields a consumer needs
- Keep DTOs aligned with the published OpenAPI specification
- Review DTO field additions for accidental sensitive data exposure

### Key Takeaway

1. A cross service DTO is entirely separate from a service's internal entity
2. Internal refactoring stays invisible to consumers when a DTO boundary exists
3. A DTO should expose only what a consumer needs
4. This separation is essential to safely evolving a service's internals

