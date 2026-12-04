# EntityManager

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-entitymanager

*EntityManager is the core JPA interface that owns the persistence context and exposes every low level persistence operation.*

![EntityManager interface core JPA API owns the persistence context](../images/spring-boot-microservices-a-to-z-entitymanager/1787292469997-259014022.png)

---

## 1. What is EntityManager?

EntityManager is the central JPA interface every higher level abstraction like Spring Data JPA is ultimately built on.

It exposes the fundamental operations for creating reading updating and deleting entities directly.

Spring Data repositories exist specifically to reduce how often application code needs to touch EntityManager directly.

> 💡 **Definition**
> 
> EntityManager is the core JPA interface exposing persistence operations and owning the current persistence context.

---

## 2. Why EntityManager Matters

Repository methods eventually reduce down to EntityManager calls making it the foundation worth understanding.

### What understanding EntityManager gives you

- A clear picture of what repositories do underneath
- The ability to write custom queries beyond derived methods
- Direct control when a repository abstraction is not enough
- Deeper insight into persistence context and flush timing
- A path into advanced JPQL and criteria based queries

---

## 3. Analogy: The Front Desk Receptionist

Think of EntityManager like a front desk receptionist. Every request passes through them even when other staff handle the actual work.

> 💡 **Analogy**
> 
> Visitors rarely see everything happening behind the desk. They just know every request gets routed correctly from that single point.

![Front desk receptionist handles every request routes work behind the scenes](../images/spring-boot-microservices-a-to-z-entitymanager/1787292470390-188164013.png)

---

## 4. Core Concepts

A handful of methods on EntityManager cover most direct persistence needs.

- persist for saving a new transient entity
- find for loading an entity by its primary key
- merge for reattaching a detached entity
- remove for deleting a managed entity

![Persist method find method merge and remove methods](../images/spring-boot-microservices-a-to-z-entitymanager/1787292470483-578346121.png)

---

## 5. How It Works

Spring injects an EntityManager instance backed by the underlying persistence provider session.

Every operation called on it whether direct or through a repository ultimately flows through this same underlying session.

![Injected into a component wraps provider session every operation goes through it](../images/spring-boot-microservices-a-to-z-entitymanager/1787292470539-309923758.png)

---

## 6. Architecture & Components

EntityManager sits between application code and the actual JDBC layer talking to the database.

- The EntityManager interface itself exposing persistence methods
- The persistence context it owns and manages internally
- The underlying provider session doing the real database work
- Higher level abstractions like repositories built on top

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard JPA API already available through Spring Data JPA.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

Injecting EntityManager directly and running a JPQL query with it.

**java**

```java
@Repository
public class CustomUserQueries { @PersistenceContext private EntityManager entityManager; public List<User> findActiveUsers() { return entityManager.createQuery("SELECT u FROM User u WHERE u.active = true", User.class).getResultList(); }
}
```

---

## 9. Advanced Concepts

Spring Data JPA repositories are effectively generated wrapper implementations sitting directly on top of EntityManager.

Every derived query method and every JpaRepository CRUD method ultimately delegates down to EntityManager calls internally.

![Repositories built on top spring data jpa wraps it](../images/spring-boot-microservices-a-to-z-entitymanager/1787292470678-304436277.png)

---

## 10. Practical / Real-World Usage

Reaching for EntityManager directly and calling createQuery when a need goes beyond what a repository interface can express is a common real world escape hatch.

![Custom query needs entity manager create query called directly beyond what repository offers](../images/spring-boot-microservices-a-to-z-entitymanager/1787292470762-658074339.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| IllegalStateException using EntityManager | Called outside an active transaction or persistence context | Wrap the call inside a proper Transactional method |
| Detached entity error on persist | persist called on an entity that already has an id | Use merge instead for entities that may already exist |
| Query returns stale cached results | Same persistence context returning an already loaded instance | Refresh the entity or start a fresh transaction if needed |
| NoResultException thrown unexpectedly | getSingleResult called when zero rows match | Use getResultList or handle the exception explicitly |

> **Note**
> 
> Most application code should prefer repositories over EntityManager and reach for it directly only when necessary.

---

## 12. Testing, Performance & Security

### Testing

Test custom EntityManager based queries the same way as repository methods against a real or embedded database.

### Performance

Direct EntityManager usage carries no inherent performance cost since repositories delegate to it anyway underneath.

### Security

Building JPQL strings through concatenation with EntityManager is just as vulnerable to injection as raw SQL and should use parameters instead.

---

## 13. Best Practices

- Prefer repository interfaces for standard CRUD and simple queries
- Reach for EntityManager directly only for custom needs
- Always use parameter binding rather than string concatenation
- Keep custom EntityManager code inside a dedicated repository class
- Understand that repositories are convenience wrappers rather than a replacement

### Key Takeaway

1. EntityManager is the core interface behind all JPA persistence
2. It owns the persistence context for the current unit of work
3. Spring Data repositories are built as wrappers around it
4. Direct usage remains valuable for advanced custom queries

