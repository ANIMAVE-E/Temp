# Transactions

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-transactions

*A Transaction groups several database operations into a single unit of work that either fully succeeds or fully fails together.*

![Transaction a unit of work all or nothing outcome](../images/spring-boot-microservices-a-to-z-transactions/1787580248301-247696398.png)

---

## 1. What is a Transaction?

A transaction wraps a set of database operations into a single logical unit of work.

Either every operation inside it succeeds and gets committed or every operation fails and gets rolled back together.

There is never a partial outcome where some operations succeed while others silently fail.

> 💡 **Definition**
> 
> A Transaction is a unit of work where all contained operations succeed together or fail together with no partial outcome.

---

## 2. Why Transactions Matter

Real operations often span multiple related database changes that must stay consistent with each other.

### What Transactions give you

- Guaranteed all or nothing outcomes across multiple operations
- Protection against leaving data in a partially updated state
- A clear boundary defining what belongs together as one unit
- Automatic rollback when something inside the unit fails
- A foundation for reliable data consistency in real applications

---

## 3. Analogy: The Bank Transfer Between Accounts

Think of a transaction like a bank transfer between accounts. Both steps happen or neither does and it is never left half done.

> 💡 **Analogy**
> 
> Debiting one account without crediting the other would be a disaster. A transaction guarantees that never happens.

![Bank transfer between accounts both steps or neither never left half done](../images/spring-boot-microservices-a-to-z-transactions/1787580248729-817598707.png)

---

## 4. Core Concepts

A handful of ideas cover how transactions behave.

- Begin, commit, and rollback as the three fundamental operations
- The ACID properties guaranteeing reliable transactional behavior
- A clear boundary defining exactly what the unit of work includes
- Automatic rollback triggered by an unhandled exception

![Begin commit rollback acid properties boundary defines the unit](../images/spring-boot-microservices-a-to-z-transactions/1787580248828-182457298.png)

---

## 5. How It Works

A transaction begins marking the start of a new unit of work.

Every operation executed within that boundary either commits together as one successful outcome or rolls back together as one failed outcome.

![Transaction started operations executed within it committed or rolled back as one](../images/spring-boot-microservices-a-to-z-transactions/1787580248917-997524977.png)

---

## 6. Architecture & Components

Transactions rely on coordination between the application code and the underlying database engine.

- The transaction boundary marking start and end
- Every database operation executed within that boundary
- The commit operation finalizing all changes together
- The rollback operation undoing all changes together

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

A transactional method spanning two related operations.

**java**

```java
@Transactional
public void placeOrder(Order order) { orderRepository.save(order); inventoryService.reserveStock(order.getItems()); // both succeed together or both roll back together
}
```

---

## 9. Advanced Concepts

Calling one transactional method from another raises questions about whether they share the same transaction or start a new one.

Propagation rules answer that question and not every database engine supports true nested transactions the same way.

![Nested transactions need propagation rules not all databases support true nesting](../images/spring-boot-microservices-a-to-z-transactions/1787580249010-330818715.png)

---

## 10. Practical / Real-World Usage

Placing an order that spans inserts across several related tables where all inserts succeed or all roll back together is a very common real world transaction pattern.

![Order placement spanning tables all inserts succeed or all roll back consistent data guaranteed](../images/spring-boot-microservices-a-to-z-transactions/1787580249108-321892020.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Changes not rolled back on failure | Exception caught internally preventing the rollback trigger | Let the exception propagate or manually trigger a rollback |
| Partial data left after a failure | Operations spread across multiple separate transactions | Wrap all related operations inside a single transactional boundary |
| Unexpected new transaction started | Propagation setting requiring a fresh transaction unintentionally | Review and adjust the propagation setting to the intended behavior |
| Deadlock or long wait under load | Transaction scope kept open far longer than necessary | Narrow the transaction boundary to the minimum required work |

> **Note**
> 
> Only unchecked exceptions trigger an automatic rollback by default. Checked exceptions require explicit rollback configuration.

---

## 12. Testing, Performance & Security

### Testing

Test that a failure partway through a transactional method correctly rolls back every related change made so far.

### Performance

Keep transaction boundaries as short as possible since longer transactions hold resources and locks for longer periods.

### Security

Transactions help ensure sensitive multi step operations like financial transfers never leave data in an inconsistent state.

---

## 13. Best Practices

- Keep transaction boundaries as narrow as the actual work requires
- Let exceptions propagate naturally to trigger automatic rollback
- Group related operations inside the same transaction
- Understand propagation behavior before nesting transactional methods
- Test failure scenarios explicitly confirming correct rollback behavior

### Key Takeaway

1. A transaction groups operations into an all or nothing unit of work
2. It either commits everything together or rolls back everything together
3. The ACID properties define what makes transactions reliable
4. Propagation rules govern how nested transactional calls behave

