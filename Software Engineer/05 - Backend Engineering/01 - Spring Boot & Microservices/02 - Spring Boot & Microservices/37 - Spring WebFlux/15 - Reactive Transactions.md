# Reactive Transactions

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-reactive-transactions

*Reactive transactions guarantee that multiple chained R2DBC operations either all commit together or all roll back together despite running through a non blocking pipeline.*

![A transactional reactive method bound to Reactor context rather than thread local with multiple R2DBC operations chained committing together or rolling back together](../images/spring-boot-microservices-a-to-z-reactive-transactions/1788503411643-535885306.png)

---

## 1. What are Reactive Transactions?

Reactive transactions extend Spring's transaction management to work correctly across a non blocking reactive pipeline.

Traditional transaction management relies on thread local state which breaks the moment work hops between threads in a reactive pipeline.

Reactive transaction support instead binds transaction state to Reactor's Context which travels correctly through an entire operator chain.

> 💡 **Definition**
> 
> Reactive transactions are Spring's mechanism for keeping multiple chained R2DBC operations atomic despite running through a non blocking pipeline. Transaction state is carried through Reactor's Context instead of a thread local variable since reactive execution frequently switches threads. Both a declarative Transactional annotation and a programmatic TransactionalOperator support this model.

---

## 2. Why Reactive Transactions Matter

Many real operations such as placing an order need two or more database writes to succeed or fail together as one atomic unit.

Without reactive aware transaction support a partial failure could leave the database in an inconsistent state such as a decremented stock count with no matching order.

### What Reactive Transactions Prevent

- Partial writes leaving the database in an inconsistent state after a mid pipeline failure
- Silent data corruption caused by thread local transaction state breaking across reactive threads
- Manual compensation logic that a proper transaction would otherwise make unnecessary
- Confusing bugs that only appear under real concurrent reactive execution

---

## 3. Analogy: The Moving Crew

A moving crew loads every box onto one truck under an all or none rule. There is no half moved household.

> 💡 **Analogy**
> 
> A moving crew does not deliver half a household's belongings and leave the rest behind. Either every box goes onto the truck and arrives at the new home or the move does not count as complete. A reactive transaction enforces that same all or nothing guarantee across multiple database operations chained together in one pipeline.

![A moving crew loading every box onto one truck under an all or none rule with no half moved household](../images/spring-boot-microservices-a-to-z-reactive-transactions/1788503412647-834487070.png)

---

## 4. Core Concepts

The fundamental problem reactive transactions solve is how transaction state travels through an execution that switches threads.

### 4.1 Thread Local Transaction State

Traditional JDBC transaction management relies on binding state to the current thread which breaks the moment execution moves to a different thread.

### 4.2 Reactor Context Based State

R2DBC transaction management instead binds state to Reactor's Context which survives correctly across the entire operator chain regardless of which thread runs each step.

![A transaction context carrier split between thread local breaking across threads in traditional JDBC and Reactor context surviving across the whole operator chain in R2DBC](../images/spring-boot-microservices-a-to-z-reactive-transactions/1788503413376-172848992.png)

---

## 5. How It Works

A transactional reactive method wraps its underlying Publisher so the transaction lifecycle follows the subscription itself.

1. A transactional method is called and TransactionalOperator wraps its returned Publisher
2. The transaction begins the moment a subscriber subscribes
3. Every chained R2DBC operation inside that pipeline runs within the same transaction
4. The transaction commits if every operation succeeds or rolls back if any operation fails

![A transactional method wrapped by TransactionalOperator beginning a transaction on subscribe running chained operations and either committing or rolling back based on the outcome](../images/spring-boot-microservices-a-to-z-reactive-transactions/1788503414127-56249376.png)

---

## 6. Architecture & Components

Reactive transaction support mirrors Spring's traditional transaction infrastructure adapted for non blocking execution.

- ReactiveTransactionManager as the reactive equivalent of PlatformTransactionManager
- The Transactional annotation working declaratively on reactive methods
- TransactionalOperator for wrapping a Publisher programmatically
- Reactor Context carrying transaction state through the operator chain

| Blocking Equivalent | Reactive Equivalent |
|---|---|
| PlatformTransactionManager | ReactiveTransactionManager |
| Thread local transaction state | Reactor Context based transaction state |

---

## 7. Setup & Configuration

A ReactiveTransactionManager bean is required for the Transactional annotation to work with R2DBC.

**java**

```java
@Bean
public ReactiveTransactionManager transactionManager(ConnectionFactory connectionFactory) {
    return new R2dbcTransactionManager(connectionFactory);
}
```

This bean is auto configured automatically in most Spring Boot applications once an R2DBC ConnectionFactory is present.

---

## 8. Basic Implementation

The Transactional annotation works declaratively on a reactive service method exactly as it would in a blocking one.

**java**

```java
@Transactional
public Mono<Void> placeOrder(Order order) {
    return orderRepository.save(order)
        .then(inventoryRepository.decrementStock(order.getSku(), order.getQuantity()));
}
```

TransactionalOperator offers the same guarantee programmatically for cases needing more explicit control.

**java**

```java
public Mono<Void> placeOrder(Order order, TransactionalOperator txOperator) {
    Mono<Void> pipeline = orderRepository.save(order)
        .then(inventoryRepository.decrementStock(order.getSku(), order.getQuantity()));
    return txOperator.transactional(pipeline);
}
```

---

## 9. Advanced Concepts

Both the declarative and programmatic styles achieve the same guarantee with different tradeoffs in flexibility.

### 9.1 Declarative Versus Programmatic

The Transactional annotation is concise and familiar while TransactionalOperator gives finer control for cases needing conditional transaction boundaries.

### 9.2 Propagation And Isolation

Reactive transaction management supports the same propagation and isolation concepts as traditional Spring transactions though with a narrower set of supported combinations depending on the database driver.

![The Transactional annotation automatically wrapping a method and TransactionalOperator explicitly wrapping a publisher both achieving the same transaction guarantee](../images/spring-boot-microservices-a-to-z-reactive-transactions/1788503414826-855733153.png)

---

## 10. Practical / Real-World Usage

Placing an order shows a reactive transaction keeping two related writes consistent with each other.

- A place order request saves the order row through R2DBC
- The same pipeline decrements the stock row in the same transaction
- If both operations succeed they commit together permanently
- If either operation fails both roll back together leaving no partial state

![A place order request saving an order row and decrementing stock with both operations committing together or rolling back together](../images/spring-boot-microservices-a-to-z-reactive-transactions/1788503415510-265775868.png)

---

## 11. Error Handling & Troubleshooting

Reactive transaction bugs usually come from a missing manager bean or a subscription that never happens at all.

| Problem | Likely Cause | Fix |
|---|---|---|
| Transactional annotation appears to have no effect | No ReactiveTransactionManager bean exists for the application to use | Define or verify auto configuration provided an R2dbcTransactionManager bean |
| A partial write persists despite a later failure | The failing operation is not chained into the same reactive pipeline | Ensure every operation that must be atomic is chained within the same Publisher |
| Transaction never begins even though the method is annotated | The returned Publisher is never subscribed to by the caller | Confirm something subscribes such as returning the Mono from a controller |
| Mixing blocking JDBC and reactive R2DBC in one transaction fails | The two access styles use fundamentally incompatible transaction mechanisms | Keep a single transactional operation fully on either JDBC or R2DBC not both |

> **Note**
> 
> A reactive transaction only begins once its Publisher is subscribed to. Building the pipeline without subscribing means the transaction never starts at all.

---

## 12. Testing Performance & Security

### Testing

Force a failure partway through a multi step reactive transaction in a test and assert every prior write rolled back correctly.

### Performance

Reactive transactions add the same fundamental commit overhead as traditional ones but avoid tying up a blocking thread while the transaction is open.

### Security

Keep transaction boundaries as narrow as practical to limit how long database locks are held under concurrent reactive load.

---

## 13. Best Practices

- Chain every operation that must be atomic within the same reactive pipeline
- Prefer the declarative Transactional annotation for straightforward cases
- Reach for TransactionalOperator only when conditional transaction boundaries are truly needed
- Never mix blocking JDBC and reactive R2DBC operations within one logical transaction
- Test rollback behavior explicitly by forcing a failure partway through a pipeline

### Key Takeaway

1. Reactive transactions keep multiple chained R2DBC operations atomic despite non blocking execution
2. Transaction state travels through Reactor Context instead of thread local variables
3. Both the Transactional annotation and TransactionalOperator achieve the same guarantee
4. A transaction only begins once its underlying Publisher has a real subscriber

