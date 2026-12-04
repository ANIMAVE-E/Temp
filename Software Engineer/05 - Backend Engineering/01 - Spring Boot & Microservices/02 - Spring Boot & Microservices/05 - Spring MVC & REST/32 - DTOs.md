# DTOs

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-dtos

*A DTO short for Data Transfer Object is a plain object used to carry data between your API and its clients. It stays separate from your database entities on purpose.*

![DTO branching into request DTO response DTO and decoupling from entity](../images/spring-boot-microservices-a-to-z-dtos/1787222159898-401903314.png)

---

## 1. What is a DTO?

A DTO is a simple class whose only job is to carry data across a boundary most commonly between your REST API and the outside world. It has fields getters and setters but no persistence annotations and no business logic.

DTOs exist alongside entities not instead of them. An entity models what is stored in the database while a DTO models what is exposed over the wire. The two shapes are often different on purpose.

Spring Boot does not provide a special DTO type. A DTO is just a regular Java class sometimes written as a record that you design to match what a specific API endpoint needs to send or receive.

> 💡 **Definition**
> 
> A DTO is a plain data carrying object used to transfer data between layers or across a network boundary. It stays deliberately separate from your persistence entities.

---

## 2. Why DTOs Matter

Returning entities directly from a controller couples your API contract to your database schema. Any change to a table can silently break every client consuming that endpoint.

### What DTOs give you

- A stable API contract that does not change just because the schema changes
- Control over exactly which fields are exposed to clients
- The ability to shape data differently for different endpoints
- Protection against leaking sensitive or internal only fields
- A safe place to apply request specific validation rules

---

## 3. Analogy: The Shipping Container

Think of a DTO like a shipping container. Goods inside a warehouse are stored however is efficient for the warehouse. When they travel they get packed into a standard container shaped for transport and not for storage.

> 💡 **Analogy**
> 
> The warehouse is your database entity packed for internal efficiency. The shipping container is your DTO packed specifically for the journey to the client.

![DTO analogy as a shipping container packed for transport](../images/spring-boot-microservices-a-to-z-dtos/1787222160546-618433478.png)

---

## 4. Core Concepts

A well designed DTO follows a few simple rules.

- Contains only plain fields relevant to the specific API operation
- Carries no business logic only data and simple accessors
- Often carries validation annotations like NotBlank or Email
- Is independent from the database schema and can evolve separately

![DTO core concepts plain fields no business logic validation annotations](../images/spring-boot-microservices-a-to-z-dtos/1787222161180-601909564.png)

---

## 5. How It Works

A typical flow starts with an entity loaded from the database. Before returning it from a controller that entity is mapped into a DTO shaped exactly the way the API contract expects.

The client never sees the entity directly and only sees the DTO. This mapping step is the boundary where you decide exactly what leaves your service and in what shape.

![Entity mapped through a mapping layer into a DTO returned to the client](../images/spring-boot-microservices-a-to-z-dtos/1787222161982-589098879.png)

---

## 6. Architecture & Components

In a typical layered Spring Boot application DTOs sit at the controller boundary while entities stay confined to the repository and service layers.

- Request DTO carries incoming data from the client to the service layer
- Response DTO carries outgoing data from the service layer to the client
- Entity stays internal used only by the repository and service layers
- A mapper manual or generated converts between entity and DTO

---

## 7. Setup & Configuration

DTOs need no special dependency for basic use. Plain Java classes or records work fine though validation annotations require the validation starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A simple response DTO built from an entity inside a service method.

**java**

```java
public class UserResponseDTO { private Long id; private String name; private String email; // getters and setters
} public UserResponseDTO toDTO(User user) { UserResponseDTO dto = new UserResponseDTO(); dto.setId(user.getId()); dto.setName(user.getName()); dto.setEmail(user.getEmail()); return dto;
}
```

---

## 9. Advanced Concepts

Manual mapping works well for small projects. As the number of DTOs grows though mapping libraries like MapStruct generate mapping code at compile time while ModelMapper does it at runtime through reflection.

Some teams also use nested DTOs to represent related data or nested class hierarchies to share common fields between a create DTO and an update DTO for the same resource.

![MapStruct ModelMapper and manual mapping as DTO mapping options](../images/spring-boot-microservices-a-to-z-dtos/1787222162649-982168909.png)

---

## 10. Practical / Real-World Usage

A very common real world use case is hiding sensitive entity fields such as a password hash so they never appear in an API response even by accident.

![User entity password field excluded producing a safe response DTO](../images/spring-boot-microservices-a-to-z-dtos/1787222163314-526707759.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Sensitive field leaks in response | Entity returned directly instead of a DTO | Always map to a response DTO before returning |
| Validation not triggered | Missing Valid annotation on the controller parameter | Add @Valid before the DTO parameter |
| Mapping code feels repetitive | Manual mapping used across many DTOs | Adopt MapStruct to generate mapping code |
| Extra unwanted fields in output | DTO reused across unrelated endpoints | Create a dedicated DTO per endpoint shape |

> **Note**
> 
> Keep request DTOs and response DTOs separate even for the same resource. Incoming and outgoing data often need different fields and different validation.

---

## 12. Testing, Performance & Security

### Testing

Unit test mapping methods directly. Verify that every expected field transfers correctly from entity to DTO and back.

### Performance

Manual mapping and MapStruct have negligible overhead. Reflection based mappers like ModelMapper are somewhat slower though that rarely matters outside very high throughput endpoints.

### Security

DTOs are one of the simplest and most effective ways to prevent sensitive data exposure. Always double check that new fields added to an entity do not automatically leak through an existing DTO.

---

## 13. Best Practices

- Never return entities directly from a controller
- Keep DTOs focused on one endpoint's specific shape
- Use separate DTOs for create update and read operations
- Put validation annotations on request DTOs not on entities
- Prefer MapStruct once manual mapping becomes repetitive

### Key Takeaway

1. DTOs decouple your API contract from your database schema
2. Request DTOs and response DTOs should usually stay separate
3. Mapping happens at the controller boundary hiding entity internals
4. DTOs are a simple effective safeguard against data leaks

