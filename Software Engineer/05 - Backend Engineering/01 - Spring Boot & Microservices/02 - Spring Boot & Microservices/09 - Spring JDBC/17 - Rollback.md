# Rollback

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-rollback

*Rollback undoes every change a transaction has made since it began or since its last savepoint.*

![A transaction accumulating changes getting marked for rollback then having those changes discarded at the database](../images/spring-boot-microservices-a-to-z-rollback/1787981452868-231230237.png)

---

## 1. What is Rollback?

Rollback undoes every change a transaction has made since it began or since its last savepoint.

At the JDBC level it is a single call to Connection rollback that the database executes immediately.

Spring triggers that same call automatically whenever a transactional method's rollback rule decides a failure occurred.

Rollback can also be triggered manually through setRollbackOnly without ever throwing an exception.

> 💡 **Definition**
> 
> Rollback is the database operation that discards every change a transaction made returning affected rows to their state before the transaction began.

---

## 2. Why Rollback Matters

Without rollback a failed multi step operation could leave some of its changes permanently applied while others never happened.

Rollback is what makes the atomicity guarantee behind every database transaction possible.

### What Rollback Protects

- The entire transaction returning to its pre transaction state on failure
- Partial writes never persisting when a later step fails
- A savepoint allowing just part of a transaction to be undone
- Manual control over rollback even without an exception being thrown

---

## 3. Analogy: An Undo Button Erasing Every Edit Back To The Last Save

Think of rollback like pressing undo enough times to erase every edit made since the document was last saved.

> 💡 **Analogy**
> 
> Every keystroke since the last save vanishes the moment undo is pressed enough times. The document returns exactly to where it stood before any of those edits happened. Rollback treats a transaction's changes the same way.

![An editor pressing undo enough times to erase every edit and return the document to its last saved state](../images/spring-boot-microservices-a-to-z-rollback/1787981454203-143306543.png)

---

## 4. Core Concepts

Rollback can be triggered in a few different ways depending on how much of a transaction needs undoing.

### 4.1 Full Rollback

A full rollback undoes every statement executed since the transaction began.

### 4.2 Savepoint Rollback

Rolling back to a specific savepoint undoes only the statements executed after that savepoint was created.

### 4.3 setRollbackOnly

setRollbackOnly marks the current transaction for rollback without throwing any exception at all.

### 4.4 Automatic Versus Manual Rollback

Automatic rollback happens through rollback rules while manual rollback happens through explicit code.

| Rollback Type | Trigger |
|---|---|
| Full rollback | An uncaught exception matching a rollback rule |
| Savepoint rollback | An explicit rollback to a named savepoint |
| Manual rollback | setRollbackOnly called explicitly in code |

![Full rollback savepoint rollback and manual setRollbackOnly all reaching the same underlying database](../images/spring-boot-microservices-a-to-z-rollback/1787981454987-233227747.png)

---

## 5. How It Works

A transaction quietly accumulates its changes against the connection as its statements execute.

Rollback is the single moment that entire accumulated set of changes gets discarded together.

1. The transaction accumulates changes as statements execute against the connection
2. Something marks the transaction for rollback either automatically or manually
3. The transaction manager calls rollback on the underlying connection
4. The database discards every change back to the transaction's starting point

![Statements executing a transaction getting marked for rollback the manager calling rollback and changes returning to the starting point](../images/spring-boot-microservices-a-to-z-rollback/1787981455936-397902546.png)

---

## 6. Architecture & Components

Rollback ultimately rests on a single JDBC method call regardless of how it was triggered.

Everything above that call exists purely to decide when it should happen.

- The Connection whose rollback method undoes the changes
- The PlatformTransactionManager deciding when to call that method
- The TransactionStatus object exposing setRollbackOnly to application code
- The database engine's own transaction log used to physically undo the changes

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

Manual rollback through setRollbackOnly without throwing any exception.

**java**

```java
@Transactional
public void processPayment(Payment payment) { paymentRepository.save(payment); if (!fraudCheckPasses(payment)) { TransactionAspectSupport.currentTransactionStatus().setRollbackOnly(); return; } ledgerRepository.recordEntry(payment);
}
```

A raw JDBC rollback to a savepoint undoing only part of a transaction.

**java**

```java
connection.setAutoCommit(false);
Savepoint savepoint = connection.setSavepoint("beforeRiskyUpdate");
try { connection.createStatement().executeUpdate("UPDATE account SET balance = balance - 100 WHERE id = 1");
} catch (SQLException e) { connection.rollback(savepoint);
}
connection.commit();
```

---

## 9. Advanced Concepts

A rolled back connection does not simply vanish once the changes are discarded.

It gets returned to the pool exactly like a committed connection would once the transaction finishes.

### 9.1 Rollback And Connection Pooling

A rolled back connection is returned to the pool in a clean state ready for its next borrower.

![A connection after rollback returned to the pool in a clean state ready for its next borrower](../images/spring-boot-microservices-a-to-z-rollback/1787981456795-107664260.png)

### 9.2 Rollback Failures

Calling rollback on an already closed or already committed connection throws its own SQLException that must be handled separately.

---

## 10. Practical / Real-World Usage

Rollback quietly protects nearly every transactional operation even in methods that never mention it explicitly.

- Fraud checks that must roll back a payment without throwing any exception
- Batch imports rolling back to a savepoint after one bad row
- Any Transactional method relying on automatic rollback after an unchecked exception

![A payment request failing a fraud check triggering setRollbackOnly or proceeding to record a ledger entry against the database](../images/spring-boot-microservices-a-to-z-rollback/1787981457520-635936482.png)

---

## 11. Error Handling & Troubleshooting

Rollback related bugs usually surface as data that should have been undone but was not.

| Problem | Likely Cause | Fix |
|---|---|---|
| Rollback appears to do nothing | setRollbackOnly was called after the transaction already committed | Call setRollbackOnly before the method returns or commits |
| SQLException thrown from rollback itself | Rollback was attempted on an already closed connection | Verify the connection is still open before calling rollback |
| Savepoint rollback fails with an unsupported operation error | The driver or database does not support savepoints | Fall back to a full rollback or use REQUIRES_NEW instead |
| Unexpected full rollback instead of a partial one | Rollback was called without passing the specific savepoint | Pass the savepoint explicitly to roll back to that point only |

> **Note**
> 
> Marking a transaction rollback only cannot be undone within that same transaction. Once set the entire transaction will roll back regardless of anything that happens afterward.

---

## 12. Testing Performance & Security

### Testing

Assert that a failure path triggers a rollback and that no rows from that failed attempt persist.

### Performance

Rollback itself is typically fast since the database mostly discards uncommitted work rather than reversing applied changes.

### Security

Rollback ensures a failed sensitive operation never leaves a partial write behind for another process to see.

---

## 13. Best Practices

- Prefer letting exceptions and rollback rules trigger rollback automatically
- Use setRollbackOnly only when a failure cannot be expressed as an exception
- Use savepoints when only part of a transaction needs undoing
- Handle rollback related SQLException separately from the original failure
- Never assume rollback can be reversed once a transaction is marked rollback only

### Key Takeaway

1. Rollback discards every change a transaction made since it began or its last savepoint
2. It can be triggered automatically through rollback rules or manually through code
3. Savepoints allow undoing just part of a transaction rather than all of it
4. Once marked rollback only a transaction cannot be committed within that same transaction

