# Key-Value Store

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-key-value-store

*A key value store organizes every piece of data as a simple pair letting a lookup by exact key run in constant time regardless of how much data exists.*

![A client application looking up data by exact key against a hash table structure producing a constant time result](../images/spring-boot-microservices-a-to-z-key-value-store/1788504177780-866571371.png)

---

## 1. What is a Key-Value Store?

A key value store is a data storage model where every value is retrieved by an exact unique key rather than through complex relational queries.

Redis is fundamentally a key value store even though it also supports richer data types under each key.

There is no concept of joins or foreign keys since every lookup happens against one key at a time.

> 💡 **Definition**
> 
> A key value store is a data model that maps a unique key directly to a value with no relational structure between different keys. Retrieval is always by exact key lookup which a hash table style structure can answer in constant time. Redis is the most common key value store used in Spring Boot microservices.

---

## 2. Why Key-Value Stores Matter

A relational database's flexibility to join and filter across many tables comes with real query planning overhead.

A key value store trades that flexibility for extreme simplicity and speed on the one operation it needs to do well which is exact key lookup.

### What Key-Value Stores Provide

- Constant time lookups regardless of how much total data is stored
- A simple mental model with no joins or complex query planning
- Natural fit for caching session storage and simple lookup tables
- Easy horizontal partitioning since keys have no relationships to preserve

---

## 3. Analogy: The Coat Check Counter

A coat check gives a guest a numbered ticket. Returning that ticket retrieves the coat instantly by number.

> 💡 **Analogy**
> 
> A coat check attendant does not search through every coat on the rack looking for a match. A numbered ticket points directly at exactly one coat letting retrieval happen instantly. A key value store works the same way. The key points directly at its value with no searching required at all.

![A coat check counter giving a guest a numbered ticket that lets the coat be retrieved instantly by number](../images/spring-boot-microservices-a-to-z-key-value-store/1788504178823-360362968.png)

---

## 4. Core Concepts

The key value model trades relational flexibility for raw simplicity and speed.

### 4.1 Relational Model

A relational database supports rich queries across joined tables at the cost of more query planning overhead.

### 4.2 Key Value Model

A key value store supports only direct key lookups but does so with extreme simplicity and speed since no joins exist to plan.

![A relational model with joins offering rich query flexibility compared against a key value model offering extreme simplicity and speed](../images/spring-boot-microservices-a-to-z-key-value-store/1788504179590-975387510.png)

---

## 5. How It Works

Every key value operation hinges on hashing the key to find its exact storage location directly.

1. A SET command hashes the key to determine which internal bucket stores it
2. The value is stored at that bucket
3. A later GET command hashes the same key identically
4. The same bucket is looked up directly and the value is returned without scanning anything else

![A SET command hashing a key to store a value and a later GET command hashing the same key identically to look up and return that value directly](../images/spring-boot-microservices-a-to-z-key-value-store/1788504180343-659583098.png)

---

## 6. Architecture & Components

A well designed key value store depends heavily on a consistent key naming strategy.

- A hash table or similar structure mapping keys to values internally
- A consistent key naming convention organizing related data logically
- No schema enforcement across different keys unlike a relational table
- Optional TTL metadata attached to individual keys for automatic expiration

| Model | Lookup Cost |
|---|---|
| Relational table with an index | Logarithmic or better with query planning overhead |
| Key value store | Constant time direct lookup |

---

## 7. Setup & Configuration

The same Redis starter dependency used for any Redis feature enables key value operations.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

**yaml**

```yaml
spring:
  data:
    redis:
      host: localhost
      port: 6379
```

---

## 8. Basic Implementation

StringRedisTemplate exposes the simplest key value operations directly.

**java**

```java
@Service
public class SessionValidator {

    private final StringRedisTemplate redisTemplate;

    public SessionValidator(StringRedisTemplate redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public boolean isValidSession(String token) {
        return redisTemplate.hasKey("session:" + token);
    }
}
```

This single hasKey call is a direct constant time lookup with no query planning involved at all.

---

## 9. Advanced Concepts

A consistent key naming convention becomes essential once an application stores many different kinds of data in one Redis instance.

### 9.1 Key Namespacing

Prefixing keys with an entity type and separating segments with a colon such as user colon 1024 keeps related keys organized and scannable.

### 9.2 Avoiding Key Collisions

Two unrelated features using an identical key naming pattern can accidentally overwrite each other's data so namespacing needs to be planned deliberately.

![A key namespacing pattern using colon separated segments with an entity type prefix and an entity identifier suffix producing readable organized keys](../images/spring-boot-microservices-a-to-z-key-value-store/1788504181191-426823167.png)

---

## 10. Practical / Real-World Usage

Session validation shows the key value model answering a critical check almost instantly.

- A request carries a session token that needs validation
- The application builds a key such as session colon token
- Redis looks up that exact key directly
- The session is validated in under a millisecond with no query planning needed

![Validating a user session by building a session key looked up directly in Redis validating the session in under a millisecond](../images/spring-boot-microservices-a-to-z-key-value-store/1788504181840-414603434.png)

---

## 11. Error Handling & Troubleshooting

Key value store problems usually trace back to naming inconsistency or a missing key that was assumed to exist.

| Problem | Likely Cause | Fix |
|---|---|---|
| A lookup unexpectedly returns nothing | The exact key does not match due to a naming inconsistency | Standardize the key naming convention across every part of the codebase |
| Two features overwrite each other's data | Both features happen to generate identical keys | Namespace keys clearly by feature and entity type |
| Application logic assumes a key always exists | The key expired or was never set in the first place | Handle a missing key explicitly rather than assuming presence |
| Difficult to audit what keys exist in production | No consistent naming convention makes scanning keys confusing | Adopt and document a clear namespacing convention early |

> **Note**
> 
> A key value store enforces no schema across keys. Consistency comes entirely from application level discipline in how keys are named and structured.

---

## 12. Testing Performance & Security

### Testing

Test key naming logic directly to confirm generated keys match exactly what lookups later expect to find.

### Performance

Key value lookups stay constant time regardless of total data volume which is the core performance advantage over relational queries.

### Security

Never construct a key directly from unsanitized user input without validation since it could collide with an unrelated internal key.

---

## 13. Best Practices

- Adopt one consistent colon separated key naming convention across the application
- Namespace keys clearly by feature and entity type to avoid collisions
- Centralize key construction logic in one place rather than duplicating it
- Validate any user input used to build a key before using it directly
- Document the key naming convention so new team members follow it consistently

### Key Takeaway

1. A key value store maps keys directly to values with constant time lookup
2. There are no joins or relational structure between different keys
3. A consistent namespacing convention is essential for organizing many different keys
4. Constant time lookup is the core performance advantage this model provides

