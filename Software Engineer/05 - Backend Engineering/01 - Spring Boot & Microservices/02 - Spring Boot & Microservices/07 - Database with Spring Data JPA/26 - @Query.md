# @Query

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-query

*@Query lets a developer write an explicit JPQL or native SQL query directly on a repository method for full control.*

![Query annotation explicit query on a method full control over logic](../images/spring-boot-microservices-a-to-z-query/1787293297256-363252253.png)

---

## 1. What is @Query?

@Query is placed directly on a repository method to supply an explicit query string.

It bypasses method name derivation entirely and uses exactly the query text provided.

This is the tool to reach for whenever a query goes beyond what a derived method name can reasonably express.

> 💡 **Definition**
> 
> @Query is the annotation for supplying an explicit JPQL or native SQL query directly on a repository method.

---

## 2. Why @Query Matters

Complex joins subqueries and aggregate logic are often impossible or awkward to express through naming alone.

### What @Query gives you

- Full control over exactly what the query does
- Support for complex joins aggregates and subqueries
- The option to drop down to native SQL when needed
- Clear readable query text instead of a long derived method name
- A natural escape hatch beyond derived query limitations

---

## 3. Analogy: The Written Recipe

Think of @Query like a written recipe instead of guessing from a dish's name. Every step is spelled out exactly.

> 💡 **Analogy**
> 
> A written recipe leaves no ambiguity about what happens. An explicit query leaves no ambiguity about what data gets returned.

![Written recipe exact steps spelled out no ambiguity left](../images/spring-boot-microservices-a-to-z-query/1787293297632-642103206.png)

---

## 4. Core Concepts

A handful of ideas cover how @Query is typically used.

- JPQL used by default referencing entity names and fields
- nativeQuery set to true for raw SQL against actual tables
- @Param binding named parameters into the query text
- Positional parameters as an alternative binding style

![JPQL by default native query true for sql param binds arguments](../images/spring-boot-microservices-a-to-z-query/1787293297729-721834213.png)

---

## 5. How It Works

When a method annotated with @Query is called the provider uses the supplied query text exactly as written.

Method parameters get bound into that query through positional or named parameter binding before execution.

![Method annotated with query provider uses that exact string executed directly as written](../images/spring-boot-microservices-a-to-z-query/1787293297789-202637933.png)

---

## 6. Architecture & Components

@Query fits into the same repository method pipeline as derived queries but skips the parsing step entirely.

- The query string supplied directly on the annotation
- The nativeQuery flag choosing JPQL or raw SQL
- Parameter binding matching method arguments to placeholders
- The normal execution pipeline running the final query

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

A JPQL query bound with a named parameter.

**java**

```java
public interface UserRepository extends JpaRepository<User, Long> { @Query("SELECT u FROM User u WHERE u.email =:email") Optional<User> findByEmailCustom(@Param("email") String email);
}
```

---

## 9. Advanced Concepts

Update and delete queries written with @Query require the additional @Modifying annotation to be recognized as data changing operations.

Without @Modifying the provider assumes the query only reads data and rejects an update or delete statement outright.

![Modifying queries need modifying update and delete statements](../images/spring-boot-microservices-a-to-z-query/1787293297884-443002579.png)

---

## 10. Practical / Real-World Usage

A complex join query pulling data across several related entities that derivation simply cannot express is a common real world reason to reach for @Query.

![Complex join query beyond what derivation expresses written explicitly with query](../images/spring-boot-microservices-a-to-z-query/1787293298030-731326219.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| QuerySyntaxException at startup | Malformed JPQL referencing wrong entity or field names | Verify entity and field names match exactly |
| Update query rejected at runtime | Missing the required Modifying annotation | Add Modifying alongside Query for update or delete statements |
| Parameter not bound correctly | Mismatch between Param name and placeholder in the query | Ensure the Param value matches the named placeholder exactly |
| Native query returns unexpected column mapping | nativeQuery result columns not matching the target type | Use an explicit projection interface or DTO constructor mapping |

> **Note**
> 
> Native queries bypass JPQL entity mapping entirely and run directly against the physical database schema.

---

## 12. Testing, Performance & Security

### Testing

Test explicit queries thoroughly since they bypass the type safety checks that method name derivation provides.

### Performance

Native queries can sometimes outperform JPQL for very specific database optimizations not otherwise expressible.

### Security

Always bind parameters through Param or positional binding rather than building query strings through concatenation.

---

## 13. Best Practices

- Prefer derived queries first and reach for Query when truly needed
- Always bind parameters rather than concatenating query strings
- Pair Modifying with any update or delete query explicitly
- Keep native queries isolated and well documented
- Test explicit queries as rigorously as any other application logic

### Key Takeaway

1. @Query supplies an explicit JPQL or native SQL query directly
2. It bypasses method name derivation entirely
3. Modifying is required alongside update and delete queries
4. It is the right tool once derivation reaches its practical limit

