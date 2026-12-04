# Nested Transactions

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-nested-transactions

*A nested transaction is what happens whenever one transactional method calls another transactional method while the outer one is still running.*

![An outer transaction calling an inner call that either joins the same transaction or suspends it and opens a new one](../images/spring-boot-microservices-a-to-z-nested-transactions/1787981656472-811273989.png)

---

## 1. What is Nested Transactions?

A nested transaction is what happens whenever one transactional method calls another transactional method while the outer one is still running.

Spring resolves that nesting entirely through whichever propagation value the inner method declares.

The word nested here refers to the general situation of one transaction call sitting inside another rather than only to the specific NESTED propagation value.

How that nesting behaves changes completely depending on which propagation value the inner method chooses.

> 💡 **Definition**
> 
> A nested transaction is any transactional method call that happens while another transactional method is already running with propagation deciding exactly how the two interact.

---

## 2. Why Nested Transactions Matter

Real applications are built from many small transactional methods calling each other constantly.

Understanding exactly what happens when those calls nest is essential to predicting whether a failure rolls back everything or just part of it.

### What Nesting Affects

- Whether an inner failure rolls back the outer transaction too
- How many physical connections a deeply nested call chain consumes
- Whether an inner transaction can commit independently of the outer one
- How far a single failure propagates back up the call chain

---

## 3. Analogy: Nesting Dolls That Open Differently Depending On How They Are Sealed

Think of nested transaction calls like a set of nesting dolls that sometimes open as one solid piece and sometimes open as fully separate dolls.

> 💡 **Analogy**
> 
> Some nesting dolls are sealed together so opening the outer one always affects everything inside. Others are built to separate completely so removing the inner doll never disturbs the outer one. Nested transactions behave like either kind of doll depending entirely on the propagation value chosen.

![A set of nesting dolls either fused as one piece opening together or fully separable with the inner doll opening alone](../images/spring-boot-microservices-a-to-z-nested-transactions/1787981658463-439950601.png)

---

## 4. Core Concepts

The exact same propagation values decide how any nested call behaves.

### 4.1 REQUIRED Nesting

REQUIRED nesting joins the outer transaction completely so an inner failure always rolls back everything together.

### 4.2 REQUIRES_NEW Nesting

REQUIRES_NEW nesting suspends the outer transaction and runs the inner call fully independently on its own connection.

### 4.3 NESTED Propagation Nesting

NESTED propagation nesting uses a savepoint letting the inner call roll back on its own without necessarily undoing the outer transaction.

### 4.4 How Deep Nesting Compounds

Every additional layer of REQUIRED nesting simply extends the same outer transaction further without adding any new connections.

| Nesting Style | Inner Failure Effect On Outer |
|---|---|
| REQUIRED | Always rolls back the outer transaction too |
| REQUIRES_NEW | Never affects the outer transaction |
| NESTED | Rolls back only to its savepoint |

![REQUIRED REQUIRES_NEW and NESTED nesting styles each producing a different rollback outcome](../images/spring-boot-microservices-a-to-z-nested-transactions/1787981659416-332787265.png)

---

## 5. How It Works

Every nested call goes through the exact same propagation check regardless of how deep the call chain already is.

That single check is what decides whether the inner call joins suspends or creates a savepoint.

1. An outer transactional method begins and its transaction opens
2. It calls an inner transactional method while that outer transaction is still active
3. The proxy on the inner method checks its propagation value against the active outer transaction
4. It joins suspends or creates a savepoint based on that check before running the inner method

![An outer transaction beginning an inner method being called and propagation deciding to join suspend or create a savepoint](../images/spring-boot-microservices-a-to-z-nested-transactions/1787981660231-779196249.png)

---

## 6. Architecture & Components

Nesting relies on Spring tracking exactly which transaction is currently active on the calling thread.

Every inner call checks against that tracked state before deciding how to proceed.

- The outer transactional method holding the currently active transaction
- The inner transactional method's proxy evaluating propagation against it
- The TransactionSynchronizationManager tracking which transaction is currently active on the thread
- The transaction manager applying whichever join suspend or savepoint behavior is chosen

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA or JDBC starter already in use.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

No special configuration is needed beyond the propagation attribute on the Transactional annotation.

---

## 8. Basic Implementation

Two levels of nesting where the inner call joins the outer transaction by default.

**java**

```java
@Transactional
public void placeOrder(Order order) { orderRepository.save(order); inventoryService.reserveStock(order);
} @Transactional
public void reserveStock(Order order) { inventoryRepository.reserve(order.getItems());
}
```

The same call chain with the inner method deliberately isolated using REQUIRES_NEW.

**java**

```java
@Transactional(propagation = Propagation.REQUIRES_NEW)
public void reserveStock(Order order) { inventoryRepository.reserve(order.getItems());
}
```

---

## 9. Advanced Concepts

Nested transaction behavior only applies correctly when the inner call passes through a Spring managed proxy.

A call made from one method to another inside the exact same class skips that proxy entirely and never nests at all.

### 9.1 Nesting Across Multiple Beans

The inner call must cross a real bean boundary for propagation to be evaluated rather than staying inside one class.

![A self invocation call bypassing the proxy with no real nesting compared to a separate bean call where the proxy applies correctly](../images/spring-boot-microservices-a-to-z-nested-transactions/1787981661113-828106196.png)

### 9.2 Very Deep Nesting Chains

A call chain nesting five or six transactional methods deep is usually a sign the transaction boundary belongs higher up rather than spread across every layer.

---

## 10. Practical / Real-World Usage

Nested transactional calls show up constantly in any service built from several smaller collaborating methods.

- Multi step checkout flows nesting several service calls under one outer transaction
- An isolated audit or notification call nested with REQUIRES_NEW inside a larger flow
- A risky nested step wrapped in NESTED so only that step can roll back independently

![A checkout flow saving an order under REQUIRED while nesting an audit log call under REQUIRES_NEW against the database](../images/spring-boot-microservices-a-to-z-nested-transactions/1787981661863-442691374.png)

---

## 11. Error Handling & Troubleshooting

Most nested transaction bugs come from an unexpected propagation choice rather than from the mechanism itself.

| Problem | Likely Cause | Fix |
|---|---|---|
| An inner failure unexpectedly rolls back the whole outer transaction | REQUIRED propagation was used where independence was needed | Switch the inner call to REQUIRES_NEW instead |
| An inner REQUIRES_NEW call never runs independently | The call was a self invocation bypassing the proxy entirely | Move the inner method to a separate bean |
| NESTED savepoint rollback throws an unsupported operation error | The underlying driver does not support savepoints | Use REQUIRES_NEW instead of NESTED for that database |
| Pool exhaustion under a deeply nested REQUIRES_NEW chain | Each nested REQUIRES_NEW call holds its own separate connection | Flatten the chain or limit how many levels use REQUIRES_NEW |

> **Note**
> 
> Nesting only behaves correctly across a real bean boundary. Self invocation between methods on the same class never nests at all.

---

## 12. Testing Performance & Security

### Testing

Test each nesting level's failure independently to confirm it rolls back exactly as intended.

### Performance

Deep REQUIRES_NEW nesting chains can consume far more pooled connections than a flat REQUIRED chain would.

### Security

Correct nesting choices stop one failed nested step from either over rolling back or under rolling back sensitive data.

---

## 13. Best Practices

- Default to REQUIRED nesting and reach for the others only with a clear reason
- Keep nested call chains as flat as reasonably possible
- Move an inner call to a separate bean whenever independent propagation is required
- Confirm driver support before relying on NESTED savepoints
- Test rollback behavior for every nesting level explicitly rather than assuming it

### Key Takeaway

1. Nested transactions are any transactional call happening inside another one
2. Propagation on the inner method decides whether it joins suspends or creates a savepoint
3. Nesting only applies correctly across a real Spring managed bean boundary
4. Deep nesting chains deserve scrutiny since each level adds real complexity and cost

