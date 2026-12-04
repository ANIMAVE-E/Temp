# Named Queries

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-named-queries

*Named Queries are JPQL queries defined once directly on an entity class and referenced elsewhere by a short name.*

![Named query annotation defined on the entity class referenced by name elsewhere](../images/spring-boot-microservices-a-to-z-named-queries/1787293644494-920104373.png)

---

## 1. What are Named Queries?

A named query is declared using @NamedQuery placed on the entity class rather than inline on a repository method.

It gets a unique name and a JPQL string. Both are registered with the persistence provider at startup.

Any code with access to an EntityManager can look up and execute it later by that name.

> 💡 **Definition**
> 
> A Named Query is a JPQL query declared on an entity class with a unique name and looked up by that name at runtime.

---

## 2. Why Named Queries Matter

Centralizing a query definition on the entity itself keeps it close to the data model it describes.

### What Named Queries give you

- A single centralized location for a reused query definition
- Early validation of query syntax at application startup
- Reuse across multiple repositories or manual EntityManager code
- A clear association between a query and its owning entity
- Predictable behavior since the query text never changes at runtime

---

## 3. Analogy: The Saved Search Preset

Think of a named query like a saved search preset. It gets defined once and then reused often through a short memorable name.

> 💡 **Analogy**
> 
> Nobody rebuilds a saved search from scratch every time. They just select the preset by name and run it directly.

![Saved search preset defined once reused often called by a short name](../images/spring-boot-microservices-a-to-z-named-queries/1787293644932-296899304.png)

---

## 4. Core Concepts

A small set of ideas covers how named queries are declared and used.

- @NamedQuery placed directly on the entity class
- The name attribute providing the lookup key
- The query attribute holding the actual JPQL text
- @NamedQueries for grouping several named queries together

![Named query on entity name and query attributes named queries for multiple](../images/spring-boot-microservices-a-to-z-named-queries/1787293645000-440615635.png)

---

## 5. How It Works

At application startup the provider scans entity classes for NamedQuery annotations.

Each one gets registered under its name. Later code looks the query up by that name and executes it exactly like any other query.

![Query registered at startup looked up by name executed same as any query](../images/spring-boot-microservices-a-to-z-named-queries/1787293645182-651354385.png)

---

## 6. Architecture & Components

Named queries sit alongside the entity definition rather than inside repository interfaces.

- The NamedQuery annotation on the entity class
- The registered name to query text mapping at startup
- The EntityManager createNamedQuery lookup mechanism
- Optional Spring Data integration recognizing the same name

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

A named query defined on the User entity and referenced through a repository method.

**java**

```java
@Entity
@NamedQuery(name = "User.findActive", query = "SELECT u FROM User u WHERE u.active = true")
public class User { // fields
} public interface UserRepository extends JpaRepository<User, Long> { List<User> findActive(); // matches User.findActive by convention
}
```

---

## 9. Advanced Concepts

Because a named query is registered at startup its JPQL syntax gets validated immediately during application boot.

This catches syntax errors early before an actual request ever triggers the query. Inline queries only get validated on first use instead.

![Validated early at startup errors caught before runtime](../images/spring-boot-microservices-a-to-z-named-queries/1787293645295-415866582.png)

---

## 10. Practical / Real-World Usage

A User.findActive named query defined once on the entity and reused across repositories is a common real world pattern.

![User find active named query defined once on entity reused across repositories](../images/spring-boot-microservices-a-to-z-named-queries/1787293645357-823301687.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Named query fails at startup | Malformed JPQL syntax caught during validation | Fix the JPQL text on the NamedQuery annotation |
| Query not found by name at runtime | Name mismatch between annotation and lookup call | Ensure the exact name string matches on both sides |
| Duplicate named query name error | Two entities registering the same query name | Use a unique name convention like EntityName.action |
| Repository method not matching the named query | Method name convention does not match the registered name | Follow the EntityName.methodName naming convention exactly |

> **Note**
> 
> Spring Data can automatically match a repository method to a named query following an EntityName.methodName naming convention.

---

## 12. Testing, Performance & Security

### Testing

Test named queries the same way as any other query confirming they return the exact expected results.

### Performance

Named queries can be precompiled by the provider offering a small performance advantage over dynamically built ones.

### Security

Named queries bind parameters the same safe way as other JPQL queries protecting against injection.

---

## 13. Best Practices

- Use a consistent EntityName.action naming convention
- Keep named queries focused and reused rather than one off
- Prefer method level Query for logic specific to one repository
- Group multiple named queries with NamedQueries when helpful
- Test named queries thoroughly since startup validation only checks syntax

### Key Takeaway

1. Named queries are JPQL defined once directly on an entity class
2. They are looked up and executed later by a unique name
3. Their syntax gets validated early during application startup
4. They promote reuse across repositories and manual query code

