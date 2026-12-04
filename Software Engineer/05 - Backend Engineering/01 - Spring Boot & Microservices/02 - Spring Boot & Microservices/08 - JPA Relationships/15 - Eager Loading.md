# Eager Loading

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-eager-loading

*Eager Loading fetches related data immediately alongside the parent entity. It returns a fully populated object with no proxy involved.*

![Eager loading data fetched immediately no proxy no deferred query](../images/spring-boot-microservices-a-to-z-eager-loading/1787577992356-409501522.png)

---

## 1. What is Eager Loading?

Eager loading is the mechanism behind FetchType.EAGER that fetches related data at the same time as the parent.

No proxy is involved at all. The returned object is fully populated and ready to use immediately.

It is the default fetch behavior for both ManyToOne and OneToOne relationships.

> 💡 **Definition**
> 
> Eager Loading fetches related data immediately with the parent entity. It returns a fully populated real object with no proxy.

---

## 2. Why Eager Loading Matters

Some relationships are needed so consistently that deferring their load provides no real benefit.

### What understanding eager loading gives you

- A clear picture of when data is safe to use immediately
- Freedom from session boundary concerns for that specific data
- Awareness of its real cost on rarely used relationships
- A tool for always needed small reference data
- Confidence choosing between eager and lazy deliberately

---

## 3. Analogy: Downloading The Whole File First

Think of eager loading like downloading the whole file first. Everything is ready immediately with no waiting later.

> 💡 **Analogy**
> 
> A fully downloaded file plays instantly with zero interruption. Eager loading provides that same immediate readiness for related data.

![Downloading the whole file first everything ready immediately no waiting later](../images/spring-boot-microservices-a-to-z-eager-loading/1787577992929-718144699.png)

---

## 4. Core Concepts

A handful of ideas describe the actual mechanics behind eager loading.

- A real fully populated object returned, never a proxy
- An extra join or separate select executed at load time
- Its status as the default for ManyToOne and OneToOne
- No session boundary concerns for that loaded data afterward

![Real object not a proxy join or extra select at load time default for many to one one to one](../images/spring-boot-microservices-a-to-z-eager-loading/1787577993163-756298199.png)

---

## 5. How It Works

When a query executes for an entity with an eager relationship the provider either joins the related table in the same query or issues a separate select immediately.

Either way the returned object arrives fully populated with the related data already present.

![Parent query executed related data joined immediately fully populated object returned](../images/spring-boot-microservices-a-to-z-eager-loading/1787577993253-822992282.png)

---

## 6. Architecture & Components

Eager loading resolves entirely at query time with no deferred proxy resolution step involved.

- The parent query being executed
- The join or additional select fetching related data
- The fully populated object returned to the caller
- No proxy or session dependency for that data afterward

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

An explicitly eager relationship for a small always needed reference entity.

**java**

```java
@ManyToOne(fetch = FetchType.EAGER)
@JoinColumn(name = "currency_id")
private Currency currency;
```

---

## 9. Advanced Concepts

Overusing eager loading across a deep object graph silently pulls in far more data than most operations need.

That hidden cost grows worse as relationships nest deeper. Each eager level potentially triggering its own additional join or select.

![Overusing eager loads too much data cost grows with graph depth](../images/spring-boot-microservices-a-to-z-eager-loading/1787577993337-952534542.png)

---

## 10. Practical / Real-World Usage

Keeping fetch EAGER deliberately for small always needed reference data avoids a separate round trip that a lazy load would otherwise require.

![Small always needed reference data fetch eager kept deliberately avoids a separate round trip](../images/spring-boot-microservices-a-to-z-eager-loading/1787577993433-911018584.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Every query loads unnecessary related data | EAGER left at the default for a rarely used relationship | Switch fetch to LAZY where eager loading is unnecessary |
| Deep object graph loaded on a simple query | Multiple nested eager relationships compounding the cost | Switch some relationships to LAZY to reduce the loaded graph |
| Slow response despite a simple looking query | Hidden eager joins expanding the actual executed query | Review fetch types across the full entity relationship graph |
| Unexpected duplicate rows in results | Eager join across a collection producing a cartesian style result | Use a fetch join with distinct or switch to LAZY for that collection |

> **Note**
> 
> EAGER is the correct choice for small always needed data. LAZY is the safer default for everything else.

---

## 12. Testing, Performance & Security

### Testing

Test that eagerly loaded data arrives fully populated immediately without requiring an active session afterward.

### Performance

Audit eager relationships across deep object graphs since their cost compounds quickly at nested levels.

### Security

Avoid eagerly loading sensitive related data that then gets accidentally exposed through a broad API response.

---

## 13. Best Practices

- Reserve EAGER for small always needed relationships
- Default to LAZY for everything else as a general habit
- Audit eager relationships periodically across the full entity graph
- Use a fetch join deliberately rather than relying on default EAGER everywhere
- Profile actual query output to confirm eager loading is worth its cost

### Key Takeaway

1. Eager loading fetches related data immediately with no proxy
2. It is the default for ManyToOne and OneToOne relationships
3. Its cost compounds across deep nested relationship graphs
4. It fits small always needed reference data best

