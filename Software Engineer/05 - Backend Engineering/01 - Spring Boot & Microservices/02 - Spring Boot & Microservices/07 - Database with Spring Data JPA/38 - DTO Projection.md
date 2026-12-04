# DTO Projection

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-dto-projection

*DTO Projection returns a real Java class instance built through a JPQL constructor expression instead of a proxy backed interface.*

![DTO projection real class not an interface constructor expression in query](../images/spring-boot-microservices-a-to-z-dto-projection/1787574737930-447781180.png)

---

## 1. What is a DTO Projection?

A DTO projection uses a plain Java class with a constructor matching the fields selected in a query.

JPQL supports this directly through the new keyword inside a SELECT clause.

Unlike an interface projection this produces a instantiated object rather than a runtime generated proxy.

> 💡 **Definition**
> 
> A DTO Projection is a real class instantiated through a JPQL constructor expression selecting specific entity fields.

---

## 2. Why DTO Projection Matters

Sometimes a projection needs actual logic or a concrete type beyond what a simple interface can express.

### What DTO Projection gives you

- A real concrete object rather than a proxy backed interface
- Full control over constructor logic and additional methods
- Straightforward compatibility with serialization frameworks
- Explicit clear field selection through the constructor expression
- A natural fit whenever custom transformation logic is needed

---

## 3. Analogy: The Custom Order Form

Think of a DTO projection like a custom order form. Its fields are defined in advance and filled in exactly as designed.

> 💡 **Analogy**
> 
> A generic form leaves guessing room for what gets filled in. A custom designed form leaves no ambiguity at all.

![Custom order form fields defined in advance filled in exactly as designed](../images/spring-boot-microservices-a-to-z-dto-projection/1787574738574-410499595.png)

---

## 4. Core Concepts

A handful of ideas describe how a DTO projection is declared.

- A plain Java class serving as the projection target
- A constructor whose parameters match the selected fields
- The new keyword used directly inside a JPQL SELECT
- The fully qualified class name referenced in the query

![Plain java class constructor matching fields new keyword inside jpql](../images/spring-boot-microservices-a-to-z-dto-projection/1787574738726-202140111.png)

---

## 5. How It Works

A JPQL query uses SELECT new followed by the fully qualified class name and constructor arguments.

At execution time the provider calls that constructor directly with the selected values and returns real object instances.

![Jpql select new class name constructor called with fields real object instance returned](../images/spring-boot-microservices-a-to-z-dto-projection/1787574738845-108983547.png)

---

## 6. Architecture & Components

DTO projections skip the proxy generation step interface projections rely on.

- The DTO class with its matching constructor
- The JPQL constructor expression inside the query
- The provider calling that constructor directly per row
- No proxy layer involved anywhere in the process

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A DTO class paired with a constructor expression query.

**java**

```java
public class UserSummaryDto { private final String name; private final String email; public UserSummaryDto(String name, String email) { this.name = name; this.email = email; }
} @Query("SELECT new com.example.UserSummaryDto(u.name, u.email) FROM User u")
List<UserSummaryDto> findAllSummaries();
```

---

## 9. Advanced Concepts

Because a DTO projection is a genuine class it can contain additional methods computed fields or validation logic beyond simple getters.

Interface projections are proxy backed and cannot carry that same level of custom behavior inside them.

![Full control over fields and logic no proxy involved unlike interfaces](../images/spring-boot-microservices-a-to-z-dto-projection/1787574738945-26813290.png)

---

## 10. Practical / Real-World Usage

A UserSummaryDto built through SELECT new UserSummaryDto with name and email fields returning real objects directly is a common real world usage.

![UserSummaryDto constructor select new inside jpql real object returned directly](../images/spring-boot-microservices-a-to-z-dto-projection/1787574739044-202722094.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Constructor not found exception at startup | Query select order does not match the constructor parameters exactly | Align constructor parameter order with the select clause exactly |
| Wrong package name error | Fully qualified class name misspelled in the constructor expression | Correct the exact fully qualified class name in the query |
| DTO fields end up null | Selected entity field values themselves are null | Verify the underlying data rather than the projection code |
| Ambiguous constructor error | Multiple constructors matching the same parameter count | Keep a single unambiguous constructor for the projection |

> **Note**
> 
> Only the fully qualified class name works inside a JPQL constructor expression. An unqualified simple name will not resolve.

---

## 12. Testing, Performance & Security

### Testing

Test DTO projections confirming every constructor parameter maps correctly to its intended source field.

### Performance

DTO projections benefit from the same reduced column selection performance advantage as any other projection style.

### Security

A DTO projection naturally excludes any field not explicitly selected keeping accidental exposure less likely.

---

## 13. Best Practices

- Use DTO projections when custom logic or a concrete type is needed
- Keep constructor parameter order matched precisely to the query
- Reference the fully qualified class name in every constructor expression
- Prefer interface projections for the simplest flat field cases
- Add validation or computed logic inside the DTO when it helps

### Key Takeaway

1. DTO projections return real class instances not proxies
2. They are built through a JPQL constructor expression
3. They support custom logic interface projections cannot express
4. Constructor parameter order must match the query select order

