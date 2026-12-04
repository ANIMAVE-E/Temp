# Optimistic Locking

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-optimistic-locking

*Optimistic Locking assumes concurrent conflicts are rare and only checks for them at the exact moment an update happens.*

![Optimistic locking assumes conflicts are rare checks version at update time](../images/spring-boot-microservices-a-to-z-optimistic-locking/1787579696485-539848601.png)

---

## 1. What is Optimistic Locking?

Optimistic locking is a concurrency control strategy that avoids holding any database lock while an entity is being edited.

Instead it verifies at update time that the row has not changed since it was originally loaded.

In JPA this is implemented through a version field tracked automatically on the entity.

> 💡 **Definition**
> 
> Optimistic Locking checks for concurrent changes only at update time using a version field. No database lock is ever held.

---

## 2. Why Optimistic Locking Matters

Holding a database lock for the entire duration a user spends editing a record does not scale well in real applications.

### What Optimistic Locking gives you

- Protection against silently overwriting a concurrent change
- No long held database locks during normal editing
- Better scalability under typical low contention workloads
- A clear exception signaling exactly when a conflict occurs
- A natural fit for typical web application editing patterns

---

## 3. Analogy: Editing A Shared Document Draft

Think of optimistic locking like editing a shared document draft. Before saving you check nobody else changed it first and reject the save if the version moved.

> 💡 **Analogy**
> 
> Nobody locks the document just to read it. The check only happens right at the moment someone tries to save their changes.

![Editing a shared document draft check nobody else changed it first reject if version moved](../images/spring-boot-microservices-a-to-z-optimistic-locking/1787579697265-77598700.png)

---

## 4. Core Concepts

A handful of ideas define how optimistic locking works in JPA.

- A dedicated version field declared on the entity class
- That version compared automatically at update time
- An OptimisticLockException thrown on a version mismatch
- The version incrementing automatically with every successful save

![Version field on the entity compared at update time optimistic lock exception on mismatch](../images/spring-boot-microservices-a-to-z-optimistic-locking/1787579697668-301267127.png)

---

## 5. How It Works

An entity gets loaded along with its current version value.

The subsequent update statement includes that version in its WHERE clause. Zero rows updated means the version had already changed and signals a conflict.

![Entity loaded with current version update includes version in where zero rows updated means conflict](../images/spring-boot-microservices-a-to-z-optimistic-locking/1787579697826-997423009.png)

---

## 6. Architecture & Components

Optimistic locking works entirely through the version column and the generated update statement's WHERE clause.

- The version field tracked on the entity
- The generated update statement checking that version
- The row count returned by the update statement
- The OptimisticLockException triggered when that count is zero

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

An entity with a version field enabling optimistic locking.

**java**

```java
@Entity
public class Product { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private String name; @Version private Long version;
}
```

---

## 9. Advanced Concepts

Because optimistic locking never holds a database lock it scales well under normal low contention workloads.

It becomes less suitable under high contention where frequent conflicts would repeatedly force users to retry their saves.

![No database locks held scales well under low contention](../images/spring-boot-microservices-a-to-z-optimistic-locking/1787579697917-618049046.png)

---

## 10. Practical / Real-World Usage

Two users editing the same record where the second save fails with a conflict is the standard everyday optimistic locking scenario. The user is then prompted to refresh and retry.

![Two users edit same record second save fails with conflict user prompted to refresh and retry](../images/spring-boot-microservices-a-to-z-optimistic-locking/1787579698007-717868190.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| OptimisticLockException thrown unexpectedly | A genuine concurrent update occurred between load and save | Reload the entity and let the user retry with fresh data |
| Version field not incrementing | Field missing the Version annotation entirely | Add the Version annotation to the intended field |
| Frequent conflicts under normal usage | High contention unsuited to optimistic locking | Consider pessimistic locking for that specific high contention path |
| Version mismatch on a legitimate first save | Stale entity instance held across an unexpectedly long period | Reload the entity closer to the actual save operation |

> **Note**
> 
> Optimistic locking fits typical low contention web application editing far better than high contention scenarios.

---

## 12. Testing, Performance & Security

### Testing

Simulate a concurrent update in tests confirming the second save correctly throws an OptimisticLockException.

### Performance

Optimistic locking avoids holding database locks making it generally more scalable than pessimistic alternatives under normal load.

### Security

Optimistic locking prevents silent data loss from lost updates which itself is a meaningful data integrity safeguard.

---

## 13. Best Practices

- Add a Version field to any entity subject to concurrent edits
- Handle OptimisticLockException gracefully with a clear retry prompt
- Reload entities close to the actual save operation to reduce staleness
- Reserve pessimistic locking for high contention scenarios
- Test concurrent update scenarios explicitly rather than assuming safety

### Key Takeaway

1. Optimistic locking checks for conflicts only at update time
2. A version field is compared automatically during every save
3. OptimisticLockException signals a genuine concurrent conflict
4. It fits typical low contention scenarios far better than high contention ones

