# Native Queries

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-native-queries

*Native Queries let a repository method run raw SQL directly against the actual database tables bypassing JPQL entirely.*

![Native query raw sql against real tables bypasses jpql entirely](../images/spring-boot-microservices-a-to-z-native-queries/1787293518481-710318864.png)

---

## 1. What is a Native Query?

A native query is written in the actual SQL dialect of the target database rather than JPQL.

It is enabled by setting nativeQuery to true on an @Query annotation.

This gives full access to database specific syntax and functions that JPQL simply does not support.

> 💡 **Definition**
> 
> A Native Query is a raw SQL statement executed directly against the database. It bypasses JPQL translation entirely.

---

## 2. Why Native Queries Matter

Some database features have no equivalent expression in JPQL at all.

### What native queries give you

- Access to database specific functions and syntax
- Support for advanced SQL features JPQL cannot express
- A way to leverage existing hand tuned SQL directly
- Full control over exactly what the database executes
- An escape hatch when JPQL cannot express a need

---

## 3. Analogy: Speaking The Local Dialect Directly

Think of a native query like speaking a local dialect directly with no translation layer in between.

> 💡 **Analogy**
> 
> Speaking directly gives access to the full native vocabulary. A translation layer sometimes cannot express certain local expressions at all.

![Speaking local dialect directly no translation layer full native vocabulary](../images/spring-boot-microservices-a-to-z-native-queries/1787293518844-569561137.png)

---

## 4. Core Concepts

A handful of ideas define what makes a query native rather than JPQL.

- The nativeQuery flag enabling raw SQL execution
- Real table and column names used instead of entity names
- Database specific functions and syntax fully available
- Provider translation being skipped entirely for this query

![Native query true flag real table and column names database specific functions allowed](../images/spring-boot-microservices-a-to-z-native-queries/1787293518960-554009517.png)

---

## 5. How It Works

When a query is marked native the provider skips JPQL parsing entirely.

The raw SQL text is sent directly to the database exactly as written after parameter binding is applied.

![Query marked native provider skips jpql parsing sql sent directly to database](../images/spring-boot-microservices-a-to-z-native-queries/1787293519052-466515710.png)

---

## 6. Architecture & Components

Native queries bypass the entity mapping layer that JPQL normally goes through.

- The raw SQL string supplied on the Query annotation
- The nativeQuery flag signaling no JPQL translation
- The JDBC layer executing the SQL directly
- An optional result mapping back to an entity or projection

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

A native query referencing real table and column names.

**java**

```java
public interface UserRepository extends JpaRepository<User, Long> { @Query(value = "SELECT * FROM users WHERE email =:email", nativeQuery = true) Optional<User> findByEmailNative(@Param("email") String email);
}
```

---

## 9. Advanced Concepts

A native query written for one database's SQL dialect loses portability to a different database engine.

It stays tied to that one specific dialect and needs rewriting entirely if the underlying database is ever swapped out.

![Loses database portability tied to one specific dialect](../images/spring-boot-microservices-a-to-z-native-queries/1787293519110-685398499.png)

---

## 10. Practical / Real-World Usage

A vendor specific window function not expressible in JPQL written directly as native SQL is a common real world reason to reach for this feature.

![Vendor specific window function not expressible in jpql written as native sql](../images/spring-boot-microservices-a-to-z-native-queries/1787293519172-55771928.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Native query fails against a different environment | Database dialect specific syntax not supported everywhere | Confirm the target database matches the syntax used |
| Result mapping error on a native query | Selected columns do not match the target entity fields | Use a projection interface or explicit column aliasing |
| SQL injection risk in a native query | Query built through string concatenation instead of binding | Always bind parameters through Param rather than concatenation |
| Native pagination not applying correctly | Count query not automatically derivable for a native query | Provide an explicit countQuery alongside the native query |

> **Note**
> 
> Pagination with native queries sometimes requires an explicit countQuery since automatic count derivation does not always work.

---

## 12. Testing, Performance & Security

### Testing

Test native queries against the actual target database rather than a different database used only for other tests.

### Performance

Native queries can leverage database specific optimizations JPQL cannot express. This sometimes improves performance meaningfully.

### Security

Always bind parameters through Param binding since native SQL is just as vulnerable to injection as any raw SQL string.

---

## 13. Best Practices

- Reserve native queries for database specific needs
- Always bind parameters rather than concatenating query strings
- Document why a native query was chosen over JPQL
- Provide an explicit count query when paginating native results
- Prefer JPQL first and fall back to native only when necessary

### Key Takeaway

1. Native queries run raw SQL directly against the database
2. They bypass JPQL translation entirely for full SQL access
3. They sacrifice database portability for database specific power
4. They should stay reserved for cases JPQL cannot cover

