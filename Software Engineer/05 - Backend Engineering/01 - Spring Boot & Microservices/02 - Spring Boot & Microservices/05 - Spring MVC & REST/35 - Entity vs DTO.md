# Entity vs DTO

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-entity-vs-dto

*Entity and DTO look similar on the surface. Both are plain Java classes with fields but they exist for completely different reasons and should almost never be the same class.*

![Entity at the DB layer mapped through to DTO at the API layer](../images/spring-boot-microservices-a-to-z-entity-vs-dto/1787222168482-350467075.png)

---

## 1. What is the Difference?

An Entity is a class mapped to a database table using JPA annotations like @Entity and @Id. Its shape is dictated by how data is stored and how relationships between tables work.

A DTO is a class shaped for a specific API interaction. Its shape is dictated by what a client needs to send or receive and not by how the database is structured.

The two often look similar for simple resources which tempts developers to skip DTOs entirely. That similarity breaks down quickly as an application grows though.

> 💡 **Definition**
> 
> An Entity represents persisted data shaped for storage while a DTO represents transferred data shaped for an API contract. The two should be kept as separate classes.

---

## 2. Why the Distinction Matters

Mixing entity and DTO responsibilities into one class couples your API to your database schema and often forces awkward compromises on both sides.

### What keeping them separate gives you

- Database schema changes without breaking the API contract
- API contract changes without touching how data is stored
- No accidental exposure of internal only fields like passwords
- Freedom to shape the same entity differently for different endpoints
- Cleaner validation since request rules do not leak into persistence

---

## 3. Analogy: Blueprint vs Brochure

Think of an Entity like a building's master blueprint full of technical detail meant for engineers. A DTO is like the printed brochure handed to a buyer simplified and focused only on what the buyer cares about.

> 💡 **Analogy**
> 
> The blueprint and the brochure describe the same building. They are built for completely different audiences though just like an Entity and a DTO describe the same data for different consumers.

![Entity as a master blueprint and DTO as a simplified brochure](../images/spring-boot-microservices-a-to-z-entity-vs-dto/1787222169182-464923576.png)

---

## 4. Core Concepts

The clearest way to tell Entity and DTO apart is by the annotations and responsibilities each one carries.

- Entity carries JPA annotations like Entity Id and relationship mappings
- DTO carries validation and serialization related annotations
- Entity is managed by the persistence context and JPA lifecycle
- DTO is a plain object with no framework managed lifecycle

![Entity with JPA annotations and DTO with validation annotations connected by a mapper](../images/spring-boot-microservices-a-to-z-entity-vs-dto/1787222169814-521737417.png)

---

## 5. How It Works

An Entity is loaded from and saved to the database by JPA. It lives entirely within the repository and service layers of your application.

At the boundary where the service layer hands data to the controller or the controller hands data to the service layer a mapping step converts between Entity and DTO in each direction.

![Entity persisted by JPA mapped at the boundary into a DTO exposed via the API](../images/spring-boot-microservices-a-to-z-entity-vs-dto/1787222170533-450349272.png)

---

## 6. Architecture & Components

In a clean layered architecture Entities never cross into the controller layer. DTOs never cross into the repository layer either.

- Repository layer works exclusively with Entities
- Service layer converts between Entities and DTOs as needed
- Controller layer works exclusively with Request and Response DTOs
- A mapper class or library keeps the conversion logic in one place

---

## 7. Setup & Configuration

No special setup separates the two since both are plain Java classes. JPA and validation starters are typically both present in a project that uses them though.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

An Entity and its corresponding DTO kept as two distinct classes with a mapping method between them.

**java**

```java
@Entity
public class User { @Id @GeneratedValue private Long id; private String name; private String email; private String passwordHash;
} public class UserDTO { private Long id; private String name; private String email; public static UserDTO from(User user) { UserDTO dto = new UserDTO(); dto.id = user.getId(); dto.name = user.getName(); dto.email = user.getEmail(); return dto; }
}
```

---

## 9. Advanced Concepts

A single Entity commonly maps to several different DTOs. A lightweight summary DTO handles list views and a fuller detail DTO handles single resource views each shaped for its own use case.

Entities can also carry lazy loaded relationships that must never be serialized directly. This is another strong reason DTOs exist since a DTO can safely flatten or omit those relationships.

![One entity mapped into a list view DTO and a separate detail view DTO](../images/spring-boot-microservices-a-to-z-entity-vs-dto/1787222171285-877746473.png)

---

## 10. Practical / Real-World Usage

A password hash stored on a User entity is the textbook real world example. It must exist in the database but must never appear in any API response and a DTO enforces that naturally.

![User entity password hash excluded during mapping into UserDTO](../images/spring-boot-microservices-a-to-z-entity-vs-dto/1787222172073-799196407.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| LazyInitializationException on serialization | Entity with lazy relationships returned directly as JSON | Map to a DTO before returning, outside the persistence context |
| Sensitive field exposed in API response | Entity reused as both persistence model and API model | Introduce a dedicated DTO excluding sensitive fields |
| Validation annotations on entity feel wrong | Entity mixing persistence rules with request validation rules | Move validation annotations to a Request DTO instead |
| Schema change breaks API clients | No DTO layer, entity fields exposed directly | Introduce DTOs so schema and contract can evolve independently |

> **Note**
> 
> If you find yourself hesitating over whether a field belongs on the entity or the DTO ask whether it describes storage or describes the API contract. That answers it.

---

## 12. Testing, Performance & Security

### Testing

Test entity persistence and DTO mapping separately. A repository test verifies storage behavior while a mapper test verifies the entity to DTO conversion is correct.

### Performance

Mapping between Entity and DTO is cheap compared to the database access around it. It also avoids the much larger cost of accidentally serializing lazy relationships.

### Security

Treat every new entity field as private by default. Require a deliberate decision and a corresponding DTO change before it becomes visible through the API.

---

## 13. Best Practices

- Never let an Entity cross the controller boundary in either direction
- Keep mapping logic centralized in mapper classes not scattered around
- Create separate DTOs for list and detail views when they truly differ
- Keep persistence annotations off DTOs and validation annotations off entities
- Review DTO mappings whenever the entity schema changes

### Key Takeaway

1. Entity models storage while DTO models the API contract
2. The two should be separate classes mapped at the service boundary
3. Separation protects against data leaks and schema coupling
4. One entity can map to multiple DTOs shaped for different use cases

