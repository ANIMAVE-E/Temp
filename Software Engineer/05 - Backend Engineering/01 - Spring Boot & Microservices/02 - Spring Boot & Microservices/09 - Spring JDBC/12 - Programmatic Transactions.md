# Programmatic Transactions

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-programmatic-transactions

*Programmatic transactions let code control exactly when a transaction begins commits or rolls back through explicit calls rather than an annotation.*

![Application code running a TransactionTemplate callback that commits or rolls back based on the callback outcome](../images/spring-boot-microservices-a-to-z-programmatic-transactions/1787980922103-663858095.png)

---

## 1. What is Programmatic Transactions?

A programmatic transaction is one controlled by explicit code rather than by the Transactional annotation.

Spring provides TransactionTemplate as the standard way to write this kind of transaction.

The developer decides exactly which lines of code fall inside the transaction rather than an entire method boundary.

It offers far more precise control at the cost of more code compared to the declarative Transactional annotation.

> 💡 **Definition**
> 
> A programmatic transaction is a transaction whose boundaries and outcome are controlled directly through code rather than through the Transactional annotation.

---

## 2. Why Programmatic Transactions Matter

The Transactional annotation ties a transaction boundary to an entire method which is not always the right fit.

Programmatic transactions let a boundary wrap just a few specific lines inside a much larger method.

### What Programmatic Transactions Enable

- A transaction boundary scoped to part of a method rather than the whole method
- Different transaction settings chosen dynamically at runtime
- Fine grained control over commit and rollback decisions in code
- Transactions inside code paths where annotations cannot reasonably apply

---

## 3. Analogy: Driving A Manual Gearbox Instead Of An Automatic

Think of programmatic transactions like driving a manual gearbox instead of letting an automatic one shift for you.

> 💡 **Analogy**
> 
> A manual gearbox gives a driver exact control over every gear change at the cost of extra effort. An automatic gearbox handles it with far less thought required. Programmatic and declarative transactions offer that exact same tradeoff.

![A driver choosing between shifting every gear manually or relying on an automatic gearbox](../images/spring-boot-microservices-a-to-z-programmatic-transactions/1787980923353-470593380.png)

---

## 4. Core Concepts

Spring offers two main ways to write a transaction programmatically.

### 4.1 TransactionTemplate

TransactionTemplate wraps a callback in a transaction and handles commit and rollback automatically based on the callback's outcome.

### 4.2 PlatformTransactionManager Directly

Calling PlatformTransactionManager directly gives full manual control over beginning committing and rolling back a transaction.

### 4.3 TransactionCallback And TransactionCallbackWithoutResult

These callback interfaces define the code that runs inside a TransactionTemplate managed transaction.

### 4.4 Choosing Between The Two Styles

TransactionTemplate suits most cases while direct PlatformTransactionManager use suits rare situations needing full manual control.

| Approach | Control Level |
|---|---|
| TransactionTemplate | Automatic commit and rollback around a callback |
| PlatformTransactionManager directly | Full manual control over every step |

![TransactionTemplate and direct PlatformTransactionManager use both producing controlled transaction behavior](../images/spring-boot-microservices-a-to-z-programmatic-transactions/1787980924320-311409428.png)

---

## 5. How It Works

TransactionTemplate follows almost the exact same lifecycle as the proxy behind the Transactional annotation.

The key difference is that the developer writes that lifecycle explicitly instead of letting a proxy generate it.

1. TransactionTemplate begins a new transaction before running the callback
2. The callback executes the exact code the developer chose to wrap
3. If the callback throws an exception the transaction is rolled back
4. If the callback completes normally the transaction is committed

![An execute call beginning a transaction running callback logic then committing or rolling back based on the outcome](../images/spring-boot-microservices-a-to-z-programmatic-transactions/1787980925154-442508969.png)

---

## 6. Architecture & Components

Programmatic and declarative transactions ultimately share the exact same underlying transaction manager.

Only the layer that decides when to begin and end the transaction differs.

- The TransactionTemplate wrapping a callback in a managed transaction
- The TransactionCallback defining the code that runs inside that transaction
- The PlatformTransactionManager performing the actual begin commit and rollback
- The TransactionStatus object tracking the current transaction's state

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter already used for transactions.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

A TransactionTemplate bean is built from the same PlatformTransactionManager Spring Boot already autoconfigures.

---

## 8. Basic Implementation

A TransactionTemplate wrapping a small piece of a larger method.

**java**

```java
@Service
public class OrderService { private final TransactionTemplate transactionTemplate; public OrderService(PlatformTransactionManager transactionManager) { this.transactionTemplate = new TransactionTemplate(transactionManager); } public void placeOrder(Order order) { prepareOrder(order); transactionTemplate.executeWithoutResult(status -> { orderRepository.save(order); inventoryRepository.reserveStock(order.getItems()); }); sendConfirmationEmail(order); }
}
```

Manual control using PlatformTransactionManager directly for a rare edge case.

**java**

```java
TransactionStatus status = transactionManager.getTransaction(new DefaultTransactionDefinition());
try { orderRepository.save(order); transactionManager.commit(status);
} catch (RuntimeException e) { transactionManager.rollback(status); throw e;
}
```

---

## 9. Advanced Concepts

A batch loop that commits each row independently needs a fresh transaction per iteration rather than one transaction around the whole loop.

TransactionTemplate makes that pattern straightforward by executing a new managed transaction on every call inside the loop.

### 9.1 Per Row Transactions In A Loop

Calling execute once per loop iteration lets one bad row roll back independently without affecting rows already committed.

![A batch loop running row one and row two each inside its own independently committed transaction](../images/spring-boot-microservices-a-to-z-programmatic-transactions/1787980925856-202229268.png)

### 9.2 Setting Propagation And Isolation Programmatically

TransactionTemplate exposes setPropagationBehavior and setIsolationLevel for the exact same tuning available on the Transactional annotation.

---

## 10. Practical / Real-World Usage

Programmatic transactions show up in the specific situations where a whole method boundary does not fit.

- Batch import jobs committing each processed row independently
- Methods that need non transactional setup before a transactional section
- Framework or library code that cannot rely on Spring AOP proxies at all

![An import job running a TransactionTemplate per row processing each row and continuing to the next](../images/spring-boot-microservices-a-to-z-programmatic-transactions/1787980926790-919081767.png)

---

## 11. Error Handling & Troubleshooting

Most programmatic transaction problems come from mixing manual and declarative styles inconsistently.

| Problem | Likely Cause | Fix |
|---|---|---|
| Rollback never happens after a manual failure | rollback was never called on the caught exception path | Call rollback explicitly in the catch block before rethrowing |
| Transaction commits despite an internal failure flag | The callback swallowed the exception instead of letting it propagate | Call setRollbackOnly explicitly or let the exception propagate |
| Nested TransactionTemplate calls behave unexpectedly | Propagation was not configured for the intended nested behavior | Set the propagation behavior explicitly on the template |
| Nothing outside the callback is protected | Code was left outside the TransactionTemplate execute call by mistake | Move every statement that needs protection inside the callback |

> **Note**
> 
> A TransactionCallback that catches every exception without rethrowing or calling setRollbackOnly will silently commit a failed operation.

---

## 12. Testing Performance & Security

### Testing

Test that a thrown exception inside the callback rolls back every change made during that same callback.

### Performance

TransactionTemplate adds no measurable overhead beyond the same underlying transaction manager the Transactional annotation already uses.

### Security

Precise programmatic boundaries can reduce how long sensitive rows stay locked compared to a wide method level boundary.

---

## 13. Best Practices

- Prefer the Transactional annotation for the common whole method case
- Reach for TransactionTemplate only when a boundary needs to be partial
- Let exceptions propagate out of the callback instead of swallowing them
- Keep the code inside a TransactionTemplate callback as small as correctness allows
- Avoid mixing manual PlatformTransactionManager calls with annotation based transactions in the same method

### Key Takeaway

1. Programmatic transactions give code explicit control over transaction boundaries
2. TransactionTemplate is the standard and safest way to write one
3. They suit partial method boundaries and per iteration batch commits
4. The Transactional annotation remains the right default for the common case

