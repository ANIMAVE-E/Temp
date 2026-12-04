# Fetch Types

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-fetch-types

*Fetch Types control exactly when related data gets loaded from the database. Loading happens either immediately or only when accessed.*

![Fetch type enum eager or lazy loading controls when data loads](../images/spring-boot-microservices-a-to-z-fetch-types/1787577655666-911219066.png)

---

## 1. What are Fetch Types?

FetchType is an enum with exactly two values defining that timing choice. Those values are EAGER and LAZY.

EAGER loads a related entity or collection immediately alongside its parent.

LAZY defers loading until the related data is accessed for the first time.

> 💡 **Definition**
> 
> Fetch Types control whether related data loads immediately with the parent or only when it is accessed.

---

## 2. Why Fetch Types Matter

The wrong fetch type choice is one of the most common sources of real world JPA performance problems.

### What understanding fetch types gives you

- Control over exactly when related data loads
- The ability to avoid unnecessary data transfer for unused relations
- Awareness of default fetch behavior differing across relationship types
- Confidence diagnosing unexpected extra queries in real applications
- A foundation for tuning real world query performance

---

## 3. Analogy: Ordering Everything At Once

Think of fetch types like ordering everything at once versus ordering items as they are needed.

> 💡 **Analogy**
> 
> Ordering everything upfront wastes effort on items never used. Ordering as needed avoids that waste entirely.

![Ordering everything at once versus ordering as you go different loading strategy](../images/spring-boot-microservices-a-to-z-fetch-types/1787577656258-462552051.png)

---

## 4. Core Concepts

Two values cover the entire FetchType enum.

- EAGER loading the related data immediately with the parent
- LAZY loading the related data only when accessed
- Different default fetch types depending on the relationship annotation
- Explicit override always available on any relationship annotation

![Eager loads immediately lazy loads on access defaults differ per relationship](../images/spring-boot-microservices-a-to-z-fetch-types/1787577656350-510607972.png)

---

## 5. How It Works

The fetch attribute is set directly on the relationship annotation for a given field.

For LAZY relationships the provider returns a proxy object that only triggers an actual database query the first time it is accessed.

![Fetch type set on annotation provider decides load timing proxy used for lazy fields](../images/spring-boot-microservices-a-to-z-fetch-types/1787577656439-854020140.png)

---

## 6. Architecture & Components

Fetch behavior interacts closely with the persistence context and the active session boundary.

- The fetch attribute declared on the relationship annotation
- The lazy proxy object standing in for unloaded data
- The active persistence context needed to resolve a lazy proxy
- The extra query triggered on first genuine access to lazy data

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

An explicitly configured lazy relationship.

**java**

```java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "department_id")
private Department department;
```

---

## 9. Advanced Concepts

Loading many parent rows each lazily accessing their own related data individually triggers the classic N plus one query problem.

Deliberate fetch joins in JPQL solve this by loading the parent and its related data together in a single combined query.

![N plus one problem from naive access fetch joins solve it deliberately](../images/spring-boot-microservices-a-to-z-fetch-types/1787577656565-485587971.png)

---

## 10. Practical / Real-World Usage

A large collection set to LAZY so it loads only when iterated avoids unnecessary data transfer for the majority of requests that never touch it.

![Large collection set to lazy loaded only when iterated avoids unnecessary data transfer](../images/spring-boot-microservices-a-to-z-fetch-types/1787577656650-734453810.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| LazyInitializationException thrown | Lazy data accessed outside an active session | Fetch the needed data before the session closes |
| N plus one queries observed in logs | Multiple parents each lazily triggering their own separate query | Use a fetch join or batch fetching to consolidate queries |
| Every query loads unnecessary related data | fetch left at EAGER for data rarely needed | Switch fetch to LAZY where eager loading is unnecessary |
| Unexpected extra query on a simple read | EAGER default on ManyToOne triggering an implicit join | Switch to LAZY and use a fetch join only where needed |

> **Note**
> 
> ManyToOne and OneToOne default to EAGER while OneToMany and ManyToMany default to LAZY.

---

## 12. Testing, Performance & Security

### Testing

Test both eager and lazy paths confirming related data loads correctly at the expected point in each case.

### Performance

Prefer LAZY by default and use deliberate fetch joins for the specific cases where eager loading helps.

### Security

Avoid exposing eagerly loaded sensitive related data directly through API responses without careful field selection.

---

## 13. Best Practices

- Default to LAZY fetch for most relationships as a general habit
- Use fetch joins deliberately for cases needing eager loading
- Watch application logs closely for signs of the N plus one problem
- Fetch needed lazy data before the session or transaction closes
- Profile real query counts rather than guessing at fetch behavior

### Key Takeaway

1. FetchType controls whether related data loads eagerly or lazily
2. Default fetch behavior differs across relationship annotation types
3. Naive lazy access across many rows causes the N plus one problem
4. Fetch joins solve that problem through deliberate combined queries

