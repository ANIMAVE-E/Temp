# Transaction Synchronization

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-transaction-synchronization

*Transaction synchronization lets code register a callback that runs at a specific point in a transaction's lifecycle rather than inside the transaction itself.*

![A transactional method registering a synchronization callback that fires only after the transaction commits](../images/spring-boot-microservices-a-to-z-transaction-synchronization/1787981767924-773648504.png)

---

## 1. What is Transaction Synchronization?

Transaction synchronization lets code register a callback that runs at a specific point in a transaction's lifecycle rather than inside the transaction itself.

TransactionSynchronizationManager is the class exposing that registration mechanism directly.

Spring's application events through TransactionalEventListener are built on top of this exact same mechanism.

It solves the common need for a side effect that must only happen once a transaction has committed successfully.

> 💡 **Definition**
> 
> Transaction synchronization is a mechanism that lets code register a callback to run at a specific point in a transaction's lifecycle such as after it commits.

---

## 2. Why Transaction Synchronization Matters

Some side effects like sending a message or evicting a cache entry must only happen once a transaction's changes are durable.

Running that side effect inside the transaction itself risks it firing even if the transaction later rolls back.

### What Synchronization Solves

- Side effects that must only run after a transaction commits
- Cleanup work that must run regardless of whether a transaction committed or rolled back
- Decoupling a side effect from the exact transactional method that triggered it
- Avoiding a message being sent for a change nobody persisted

---

## 3. Analogy: A Guard Who Only Unlocks The Vault After Final Confirmation Arrives

Think of transaction synchronization like a guard who only unlocks a vault once a separate final confirmation signal arrives.

> 💡 **Analogy**
> 
> The guard does not unlock the vault the moment paperwork starts. They wait for the specific confirmation signal that the deal is truly final. A synchronization callback waits for that exact same commit signal before it runs.

![A vault guard waiting for a confirmation signal to arrive before unlocking the vault](../images/spring-boot-microservices-a-to-z-transaction-synchronization/1787981769085-205079778.png)

---

## 4. Core Concepts

A small set of lifecycle hooks cover the moments a synchronization callback can attach to.

### 4.1 TransactionSynchronization Interface

TransactionSynchronization exposes hook methods including beforeCommit afterCommit and afterCompletion.

### 4.2 TransactionSynchronizationManager

TransactionSynchronizationManager is where a synchronization callback gets registered against the currently active transaction.

### 4.3 afterCommit Versus afterCompletion

afterCommit only runs on a successful commit while afterCompletion runs regardless of whether the transaction committed or rolled back.

### 4.4 TransactionalEventListener

TransactionalEventListener offers that same afterCommit style behavior through Spring's regular application event mechanism.

| Hook | When It Runs |
|---|---|
| beforeCommit | Just before the transaction commits |
| afterCommit | Only after a successful commit |
| afterCompletion | After commit or rollback either way |

![beforeCommit afterCommit and afterCompletion all being points on the same transaction lifecycle](../images/spring-boot-microservices-a-to-z-transaction-synchronization/1787981769867-287491170.png)

---

## 5. How It Works

A registered synchronization is simply tracked alongside the transaction until that transaction finishes one way or another.

Once it does the transaction manager invokes whichever hooks match the actual outcome.

1. Code registers a synchronization callback against the currently active transaction
2. The transaction manager tracks that callback alongside the transaction itself
3. The transaction either commits or rolls back as usual
4. The manager invokes the matching registered callback at the right lifecycle point

![A registered callback tracked by the manager then invoked at the matching lifecycle point after commit or rollback](../images/spring-boot-microservices-a-to-z-transaction-synchronization/1787981770686-614942655.png)

---

## 6. Architecture & Components

TransactionalEventListener is just a friendlier layer sitting on top of the same underlying synchronization mechanism.

Both approaches ultimately rely on the exact same transaction manager to invoke their callbacks at the right moment.

- The TransactionSynchronization interface defining the available lifecycle hooks
- TransactionSynchronizationManager tracking active transactions and their registered callbacks
- The PlatformTransactionManager invoking those callbacks at commit or rollback time
- TransactionalEventListener building a simpler event based API on top of the same mechanism

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA or JDBC starter already configured for transactions.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

No extra configuration is required beyond the standard transaction manager that is already set up.

---

## 8. Basic Implementation

Registering a synchronization callback directly to send a notification only after commit.

**java**

```java
@Transactional
public void placeOrder(Order order) { orderRepository.save(order); TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() { @Override public void afterCommit() { notificationService.sendOrderConfirmation(order); } });
}
```

The same behavior expressed through the simpler TransactionalEventListener style instead.

**java**

```java
@Transactional
public void placeOrder(Order order) { orderRepository.save(order); eventPublisher.publishEvent(new OrderPlacedEvent(order));
} @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
public void onOrderPlaced(OrderPlacedEvent event) { notificationService.sendOrderConfirmation(event.getOrder());
}
```

---

## 9. Advanced Concepts

More than one synchronization can be registered against a single transaction at the same time.

How those multiple callbacks run relative to each other follows a predictable and controllable order.

### 9.1 Ordering Multiple Synchronizations

Multiple registered synchronizations run in the order they were registered unless an explicit order is set.

![A transaction commit triggering a first and second registered callback that run in their registration order](../images/spring-boot-microservices-a-to-z-transaction-synchronization/1787981771417-858346589.png)

### 9.2 Synchronization Without An Active Transaction

Registering a synchronization outside any active transaction throws an exception since there is no commit for it to wait on.

---

## 10. Practical / Real-World Usage

This exact pattern appears wherever a side effect must wait for a transaction's changes to become truly permanent first.

- Sending a confirmation message only after an order's transaction commits
- Evicting a cache entry only after the underlying row change is durable
- Releasing an external lock only once a transaction's changes are guaranteed to persist

![An order placed and saved with a transaction commit triggering both a confirmation send and a cache eviction](../images/spring-boot-microservices-a-to-z-transaction-synchronization/1787981772138-13805302.png)

---

## 11. Error Handling & Troubleshooting

Most synchronization problems trace back to picking the wrong hook or registering outside an active transaction.

| Problem | Likely Cause | Fix |
|---|---|---|
| registerSynchronization throws an IllegalStateException | No transaction was active on the thread when it was called | Only register a synchronization from inside a transactional method |
| A side effect fires even though the transaction rolled back | afterCompletion was used instead of afterCommit | Switch to afterCommit for success only behavior |
| Cleanup never runs on a failed transaction | afterCommit was used where afterCompletion was needed | Switch to afterCompletion so it always runs |
| A TransactionalEventListener never fires | The publishing method itself was not transactional | Wrap the publishing method in Transactional |

> **Note**
> 
> An afterCommit callback that itself fails cannot roll back the transaction that already committed. Handle failures inside that callback separately.

---

## 12. Testing Performance & Security

### Testing

Assert a registered callback only fires after a real commit and never after a rollback.

### Performance

Keep synchronization callbacks lightweight since they run inline as part of transaction completion.

### Security

Ensure a security sensitive side effect only fires after data is durably committed rather than optimistically beforehand.

---

## 13. Best Practices

- Prefer TransactionalEventListener for most afterCommit style side effects
- Reach for TransactionSynchronizationManager directly only when the event model does not fit
- Choose afterCommit or afterCompletion deliberately based on whether rollback should still run the callback
- Keep every registered callback small and fast
- Handle failures inside a callback separately since they cannot undo an already committed transaction

### Key Takeaway

1. Transaction synchronization runs a callback at a specific transaction lifecycle point
2. afterCommit fires only on success while afterCompletion fires either way
3. TransactionalEventListener offers the same behavior through Spring's event system
4. It is the standard way to defer a side effect until a transaction's changes are durable

