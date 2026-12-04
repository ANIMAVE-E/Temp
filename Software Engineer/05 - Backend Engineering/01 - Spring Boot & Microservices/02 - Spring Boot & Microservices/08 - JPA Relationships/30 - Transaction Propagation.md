# Transaction Propagation

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-transaction-propagation

*Transaction propagation decides whether a transactional method joins the caller's existing transaction or starts a brand new one.*

![A transactional method call checked for an existing transaction joining it when present or starting a new one when absent](../images/spring-boot-microservices-a-to-z-transaction-propagation/1787942580682-492263423.png)

---

## 1. What is Transaction Propagation?

Transaction propagation is the rule that decides what a transactional method does when it is called from inside another transaction.

Every Transactional method carries a propagation setting even when that setting is never written explicitly.

Spring reads this setting through the same proxy that already starts commits and rolls back every transactional call.

REQUIRED is the default propagation value applied whenever no other value is chosen.

> 💡 **Definition**
> 
> Transaction propagation decides whether a transactional method joins an already running transaction or starts a completely new one.

---

## 2. Why Transaction Propagation Matters

Without propagation rules Spring would have no way to decide what a nested transactional call should do.

Different features need different behaviour so a single fixed rule for every case would break real applications.

### What Propagation Prevents

- Two nested calls accidentally sharing one transaction when they should stay independent
- An inner call silently running outside any transaction at all
- A rollback in one part of a flow wiping out work that must survive independently
- Confusing bugs that only appear once methods start calling other transactional methods

---

## 3. Analogy: A Manager Joining Or Starting A Meeting

Think of a transactional method like an employee walking toward a meeting room.

> 💡 **Analogy**
> 
> An employee checks whether a meeting is already running in the room. A running meeting gets joined directly. An empty room means a brand new meeting gets started instead. Transaction propagation makes this exact same decision every time one transactional method calls another.

![An employee checking whether a meeting is already running and either joining it or starting a new one](../images/spring-boot-microservices-a-to-z-transaction-propagation/1787942582059-157658460.png)

---

## 4. Core Concepts

Seven propagation values exist though only a small handful get used regularly in real projects.

### 4.1 REQUIRED

REQUIRED joins an already running transaction and only starts a new one when none exists yet.

### 4.2 REQUIRES_NEW

REQUIRES_NEW always suspends any running transaction and starts a completely separate one in its place.

### 4.3 NESTED

NESTED runs inside the existing transaction through a savepoint that only the nested part can roll back to.

### 4.4 The Remaining Propagation Types

| Value | Behaviour |
|---|---|
| SUPPORTS | Joins a running transaction if one exists otherwise runs without any transaction at all |
| NOT_SUPPORTED | Suspends any running transaction and executes the method without one |
| MANDATORY | Joins a running transaction and throws an exception when none exists |
| NEVER | Throws an exception immediately if a transaction is already running |

![Propagation types grouped with REQUIRED REQUIRES_NEW and NESTED as the commonly used values and SUPPORTS MANDATORY NEVER as the remaining values](../images/spring-boot-microservices-a-to-z-transaction-propagation/1787942584155-142161542.png)

---

## 5. How It Works

Every transactional call passes through the same Spring generated proxy for Transactional itself.

That proxy checks the chosen propagation value the moment the method call arrives before any business logic runs.

1. The proxy reads the propagation value configured on the method
2. It checks whether a transaction is already active on the current thread
3. It joins suspends creates fresh or throws depending on that specific value
4. The wrapped method body finally runs once this decision is made

![A proxy reading the propagation value on an incoming call and deciding to create join or suspend based on whether a transaction already exists](../images/spring-boot-microservices-a-to-z-transaction-propagation/1787942585109-724073971.png)

---

## 6. Architecture & Components

Two separate ideas sit behind every propagation decision though both usually stay invisible to application code.

A physical transaction is the actual database level transaction while a logical transaction is Spring's own bookkeeping around it.

- The physical transaction managed directly by the underlying database
- The logical transaction Spring tracks around every Transactional call
- TransactionSynchronizationManager holding the current transaction's state on the thread
- A savepoint marking a point NESTED can roll back to without touching the outer transaction

---

## 7. Setup & Configuration

Propagation is set through the propagation attribute directly on the Transactional annotation.

**java**

```java
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
```

No extra dependency is required beyond the standard transaction management already configured for Transactional.

---

## 8. Basic Implementation

Leaving propagation unset always falls back to REQUIRED joining whatever transaction already happens to be running.

**java**

```java
@Service
public class OrderService { @Transactional public void placeOrder(Order order) { orderRepository.save(order); paymentService.charge(order); }
}
```

paymentService.charge here simply joins the same transaction placeOrder is already running inside.

**java**

```java
@Service
public class AuditService { @Transactional(propagation = Propagation.REQUIRES_NEW) public void logAction(String action) { auditRepository.save(new AuditEntry(action)); }
}
```

---

## 9. Advanced Concepts

REQUIRES_NEW and NESTED both look similar on the surface though they behave very differently underneath.

Knowing exactly what each one suspends or preserves prevents a whole class of confusing production bugs.

### 9.1 Suspend And Resume With REQUIRES_NEW

REQUIRES_NEW fully suspends the outer physical transaction before starting a completely independent inner one.

![An outer transaction suspended while an independent inner transaction runs and commits before the outer transaction resumes](../images/spring-boot-microservices-a-to-z-transaction-propagation/1787942586088-777320547.png)

### 9.2 Savepoints With NESTED

NESTED stays inside the very same physical transaction only marking a savepoint the inner part can roll back to.

**java**

```java
@Transactional(propagation = Propagation.NESTED)
public void reserveStock(Order order) { inventoryRepository.reserve(order.getItems());
}
```

---

## 10. Practical / Real-World Usage

Audit logging is the textbook example of why REQUIRES_NEW exists at all.

- An audit log entry that must persist even when the surrounding order transaction fails
- A notification record kept independent of whatever business transaction triggered it
- A background retry counter updated regardless of the outer operation's outcome

![An order transaction calling an audit logger on a separate REQUIRES_NEW transaction so the audit record is saved regardless of whether the order later rolls back or commits](../images/spring-boot-microservices-a-to-z-transaction-propagation/1787942586840-451821333.png)

---

## 11. Error Handling & Troubleshooting

Most propagation confusion comes from assuming REQUIRES_NEW and NESTED behave the same way under a rollback.

| Problem | Likely Cause | Fix |
|---|---|---|
| Inner rollback wipes out the outer transaction too | NESTED used where REQUIRES_NEW independence was needed | Switch the inner call to REQUIRES_NEW instead |
| Audit log disappears when the order transaction fails | REQUIRED used on a call that needed independent persistence | Mark the audit call REQUIRES_NEW so it survives outer rollbacks |
| MANDATORY call throws unexpectedly | The method got called with no active transaction on the thread | Call it only from inside an already transactional method |
| NESTED throws an unsupported operation error | The transaction manager in use does not support savepoints | Switch to a JDBC based transaction manager that supports NESTED |

> **Note**
> 
> REQUIRES_NEW and NESTED are the two propagation values that most often get confused. REQUIRES_NEW is fully independent. NESTED can still be rolled back by the outer transaction failing.

---

## 12. Testing Performance & Security

### Testing

Test that a REQUIRES_NEW call still commits even when the surrounding transaction is deliberately made to fail.

### Performance

Each REQUIRES_NEW call opens a new physical transaction carrying real overhead beyond simply joining one.

### Security

Correct propagation keeps sensitive records like audit logs consistent regardless of unrelated failures elsewhere in a flow.

---

## 13. Best Practices

- Leave propagation on the REQUIRED default unless a specific reason says otherwise
- Reach for REQUIRES_NEW only when a call must survive an outer rollback
- Use NESTED sparingly since it depends on savepoint support in the underlying transaction manager
- Document any non default propagation choice directly next to the annotation
- Test rollback behaviour explicitly whenever propagation is set to anything other than REQUIRED

### Key Takeaway

1. Propagation decides whether a transactional call joins or starts a new transaction
2. REQUIRED joins an existing transaction and is the default for every Transactional method
3. REQUIRES_NEW always suspends the current transaction and runs fully independently
4. NESTED stays inside the same physical transaction through a savepoint

