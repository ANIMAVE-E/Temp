# Commit

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-commit

*Commit finalizes every change a transaction made turning it into a permanent durable part of the database.*

![A successful transaction reaching the transaction manager which calls commit making changes permanent and visible to others](../images/spring-boot-microservices-a-to-z-commit/1787981548972-764846264.png)

---

## 1. What is Commit?

Commit finalizes every change a transaction made turning it into a permanent durable part of the database.

At the JDBC level it is a single call to Connection commit made once every statement in the transaction succeeded.

Spring's transaction manager calls that same method automatically once a transactional method completes without triggering a rollback.

Once committed a transaction's changes become visible to every other transaction and survive even a crash immediately afterward.

> 💡 **Definition**
> 
> Commit is the database operation that makes every change a transaction made permanent and visible to other transactions.

---

## 2. Why Commit Matters

A transaction's changes stay invisible to everyone else and reversible right up until the moment it commits.

Commit is the exact point where that uncertainty ends and the changes become a permanent fact of the database.

### What Commit Guarantees

- Every change inside the transaction becomes permanently visible together
- Committed changes survive even an immediate crash right afterward
- Other transactions can now see rows that were previously hidden mid transaction
- The transaction's work is finished and cannot be rolled back afterward

---

## 3. Analogy: Sealing And Mailing A Letter

Think of commit like sealing an envelope and dropping a letter into a mailbox.

> 💡 **Analogy**
> 
> Right up until the envelope is sealed and mailed the letter can still be rewritten or thrown away entirely. The moment it drops into the mailbox that version becomes final and is on its way. Commit finalizes a transaction's changes the exact same way.

![A letter writer sealing an envelope and dropping it into a mailbox making the letter final](../images/spring-boot-microservices-a-to-z-commit/1787981550320-571263341.png)

---

## 4. Core Concepts

A few specific behaviors define exactly what commit means and when it happens.

### 4.1 The Commit Call

A commit call tells the database engine to make every change in the current transaction permanent.

### 4.2 Automatic Commit In Spring

Spring's transaction manager calls commit automatically once a Transactional method returns normally without triggering rollback.

### 4.3 Commit And Durability

The database's transaction log guarantees a committed change survives even a crash occurring immediately after commit.

### 4.4 Commit Failures

A commit call can itself fail for reasons like a lost connection turning what looked like a success into an unresolved outcome.

| Scenario | What Happens |
|---|---|
| Successful commit | Every change becomes permanent and visible |
| Failed commit | The transaction's final state becomes uncertain and must be checked |
| Auto commit mode | Each statement commits immediately on its own |

![Successful commit failed commit and auto commit mode all resulting in some outcome for the database state](../images/spring-boot-microservices-a-to-z-commit/1787981551253-488789222.png)

---

## 5. How It Works

Commit is the natural conclusion of a transaction that executed every statement successfully.

Spring's proxy simply calls it the moment a transactional method finishes without anything having marked it for rollback.

1. Every statement in the transaction executes successfully against the connection
2. The transactional method returns normally without triggering any rollback rule
3. The transaction manager calls commit on the underlying connection
4. The database makes every change permanent and visible to other transactions

![Statements executing a method returning normally the manager calling commit and changes becoming permanent](../images/spring-boot-microservices-a-to-z-commit/1787981552127-756074927.png)

---

## 6. Architecture & Components

Commit rests on the exact same small set of pieces for rollback with the opposite outcome.

The database's own transaction log is what turns a commit call into a durable guarantee.

- The Connection whose commit method finalizes the changes
- The PlatformTransactionManager deciding when to call that method
- The database engine's transaction log guaranteeing durability after commit
- The connection pool receiving the connection back once commit completes

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA or JDBC starter already in use.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

No special configuration is required beyond the standard transaction manager already in place.

---

## 8. Basic Implementation

A Transactional method that commits automatically once it completes successfully.

**java**

```java
@Transactional
public void placeOrder(Order order) { orderRepository.save(order); inventoryRepository.reserveStock(order.getItems());
}
```

The exact same operation expressed through raw JDBC with an explicit commit call.

**java**

```java
connection.setAutoCommit(false);
try { connection.createStatement().executeUpdate("INSERT INTO orders (id, status) VALUES (1, 'PLACED')"); connection.commit();
} catch (SQLException e) { connection.rollback(); throw new RuntimeException(e);
}
```

---

## 9. Advanced Concepts

A single Connection commit call is simple because only one database is involved.

Coordinating a commit across two separate databases at once is a harder problem covered later in this course.

### 9.1 Commit In Distributed Transactions

Coordinating a commit across two separate databases needs a two phase commit protocol far more complex than a single connection's commit call.

![A transaction coordinator having two databases prepare before confirming both prepared and performing a two phase commit](../images/spring-boot-microservices-a-to-z-commit/1787981552929-67415318.png)

### 9.2 What Happens After A Failed Commit

A commit call that fails partway through leaves the transaction's actual outcome uncertain until the application checks it.

---

## 10. Practical / Real-World Usage

Commit happens silently behind the scenes for the overwhelming majority of everyday transactional methods.

- Every successful Transactional method relying on automatic commit
- Batch jobs committing periodically rather than once at the very end
- Raw JDBC code explicitly calling commit after a manual transaction

![A batch job processing a chunk committing that chunk and continuing to the next chunk against the database](../images/spring-boot-microservices-a-to-z-commit/1787981553769-537424844.png)

---

## 11. Error Handling & Troubleshooting

Commit related bugs often hide behind an assumption that the operation always succeeds silently.

| Problem | Likely Cause | Fix |
|---|---|---|
| A commit call itself throws an exception | The connection was lost right at the moment of commit | Detect the failure and verify the transaction's actual final state |
| Changes never appear despite no exception | Auto commit was left on so nothing was ever explicitly committed | Disable auto commit or let Spring's transaction manager handle it |
| Very slow commits under heavy load | A large uncommitted transaction is holding many locks until commit | Commit smaller batches more frequently |
| Application assumes success after a failed commit | A commit exception was caught and quietly ignored | Never swallow an exception thrown from commit |

> **Note**
> 
> An exception thrown during commit itself must never be silently swallowed. It leaves the transaction's true final state unknown.

---

## 12. Testing Performance & Security

### Testing

Verify data is visible to a completely separate connection only after commit and not before.

### Performance

Committing too large a batch at once can hold locks for a long time before the eventual commit finally releases them.

### Security

Commit is the exact boundary controlling when sensitive changes become visible to the rest of the system.

---

## 13. Best Practices

- Let Spring's transaction manager call commit automatically rather than doing it manually
- Never swallow an exception thrown from a commit call
- Commit smaller batches more frequently in long running batch work
- Keep transactions short so locks held before commit are released quickly
- Verify the transaction's final state whenever a commit call fails

### Key Takeaway

1. Commit makes a transaction's changes permanent and visible to others
2. Spring calls it automatically once a transactional method finishes successfully
3. A committed change is guaranteed durable even against an immediate crash
4. A failed commit call must always be checked rather than assumed to have succeeded

