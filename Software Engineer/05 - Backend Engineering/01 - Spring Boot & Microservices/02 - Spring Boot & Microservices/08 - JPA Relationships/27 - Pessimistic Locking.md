# Pessimistic Locking

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-pessimistic-locking

*Pessimistic Locking assumes concurrent conflicts are likely and locks a row immediately rather than checking for conflicts later.*

![Pessimistic locking assumes conflicts are likely locks the row immediately](../images/spring-boot-microservices-a-to-z-pessimistic-locking/1787580082450-783058447.png)

---

## 1. What is Pessimistic Locking?

Pessimistic locking is a concurrency control strategy that acquires a database lock on a row before allowing it to be modified.

That lock prevents other transactions from modifying or sometimes even reading the same row until the lock is released.

It sits at the opposite end of the concurrency spectrum from optimistic locking.

> 💡 **Definition**
> 
> Pessimistic Locking acquires a real database lock on a row upfront. Other transactions are blocked until it is released.

---

## 2. Why Pessimistic Locking Matters

Some operations need certainty that no other transaction can interfere while they run.

### What Pessimistic Locking gives you

- Guaranteed exclusive access to a row for the lock duration
- No retry logic needed since conflicts are prevented upfront
- A safer choice for high contention critical sections
- Predictable behavior for operations that cannot tolerate conflicts
- Direct control over exactly how strict the lock is

---

## 3. Analogy: Reserving A Meeting Room

Think of pessimistic locking like reserving a meeting room. Nobody else can book it and it stays locked for the full duration.

> 💡 **Analogy**
> 
> A reserved room removes any chance of a scheduling conflict entirely. Pessimistic locking removes the chance of a data conflict the same way.

![Reserving a meeting room nobody else can book it locked for the full duration](../images/spring-boot-microservices-a-to-z-pessimistic-locking/1787580083197-461801670.png)

---

## 4. Core Concepts

A handful of ideas define how pessimistic locking is applied in JPA.

- LockModeType.PESSIMISTIC_READ preventing concurrent writes
- LockModeType.PESSIMISTIC_WRITE preventing both reads and writes
- The lock held for the duration of the enclosing transaction
- Lock acquisition requested explicitly on a specific query

![Pessimistic read pessimistic write held until transaction ends](../images/spring-boot-microservices-a-to-z-pessimistic-locking/1787580083440-945433295.png)

---

## 5. How It Works

A query requests a specific lock mode when fetching an entity.

The database then issues an actual row level lock. Other transactions attempting to touch that row either wait or fail depending on the database and mode.

![Query requests a lock mode database issues a row lock other transactions wait or fail](../images/spring-boot-microservices-a-to-z-pessimistic-locking/1787580083563-7867995.png)

---

## 6. Architecture & Components

Pessimistic locking depends directly on the underlying database's own row locking mechanism.

- The requested LockModeType on the query
- The database's native row lock mechanism underneath
- The enclosing transaction boundary the lock is tied to
- Other transactions blocked or rejected while the lock holds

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

A repository method requesting a pessimistic write lock.

**java**

```java
public interface AccountRepository extends JpaRepository<Account, Long> { @Lock(LockModeType.PESSIMISTIC_WRITE) @Query("SELECT a FROM Account a WHERE a.id =:id") Optional<Account> findByIdForUpdate(@Param("id") Long id);
}
```

---

## 9. Advanced Concepts

Heavy use of pessimistic locking introduces a real risk of deadlocks when transactions acquire locks in inconsistent orders.

Configuring a lock timeout helps mitigate that risk by failing fast rather than waiting indefinitely for a lock that may never release.

![Risk of deadlocks under heavy use timeout configuration helps mitigate it](../images/spring-boot-microservices-a-to-z-pessimistic-locking/1787580083668-585435557.png)

---

## 10. Practical / Real-World Usage

Locking a bank account row during a balance transfer to prevent a double spend style conflict is a classic real world use of pessimistic locking.

![Bank account balance update row locked during the transfer prevents a double spend conflict](../images/spring-boot-microservices-a-to-z-pessimistic-locking/1787580083755-993573238.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Query hangs waiting indefinitely | No lock timeout configured for a contended row | Configure an explicit lock timeout to fail fast instead |
| Deadlock detected exception | Transactions acquiring locks on multiple rows in inconsistent order | Establish a consistent lock acquisition order across the codebase |
| Poor throughput under load | Overly broad or long held locks limiting concurrency | Narrow the lock scope and shorten the transaction duration |
| PessimisticLockException thrown | Lock could not be acquired within the timeout window | Retry the operation or investigate the source of contention |

> **Note**
> 
> Reserve pessimistic locking for high contention critical sections. It is not a safe default for every write operation.

---

## 12. Testing, Performance & Security

### Testing

Test concurrent access scenarios confirming the lock blocks conflicting transactions as intended.

### Performance

Pessimistic locking reduces concurrency by design so its use should be limited to necessary critical sections.

### Security

Pessimistic locking helps prevent race condition style vulnerabilities in operations involving sensitive balances or limited resources.

---

## 13. Best Practices

- Reserve pessimistic locking for high contention operations
- Keep the locked transaction scope as short as possible
- Configure explicit lock timeouts to avoid indefinite waiting
- Establish a consistent lock acquisition order to avoid deadlocks
- Default to optimistic locking unless a real need justifies pessimistic

### Key Takeaway

1. Pessimistic locking acquires a real database lock upfront
2. It blocks or delays other transactions until the lock releases
3. It fits high contention critical sections best
4. Heavy use carries a real risk of deadlocks without careful design

