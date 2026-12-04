# Distributed Transaction

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-distributed-transaction

*A distributed transaction spans changes across multiple separate services since each service owns its own database with no shared connection between them.*

![A local transaction covered keeping changes consistent inside one database while a distributed transaction spans changes across multiple separate services since each service owns its own database with no shared connection between them](../images/spring-boot-microservices-a-to-z-distributed-transaction/1788416501821-69888667.png)

---

## 1. What is a Distributed Transaction?

Multiple services each make their own local change as part of one business operation.

No single database transaction can span across those separate services.

Coordination logic must decide how to handle partial failure across services.

> 💡 **Definition**
> 
> A distributed transaction is a business operation where multiple services each make their own local change as part of one business operation no single database transaction can span across those separate services and coordination logic must decide how to handle partial failure across services.

---

## 2. Why Distributed Transactions Matter

Trying to force one global ACID transaction across many microservices creates tight coupling and poor availability across independent services.

Accepting eventual consistency through coordinated local steps instead keeps services independent while still reaching a correct final state.

### What Coordinated Local Steps Provide

- Independent services that can scale and deploy on their own schedules
- A correct final state reached without a fragile global lock
- Resilience since one slow service does not block every other service
- A pattern that scales to many services instead of just a handful

---

## 3. Analogy: Coordinating Three Banks

Picture coordinating three different banks to complete one international transfer where no single bank can lock all three accounts at once with one operation and each bank must be contacted separately and the transfer coordinated across them.

> 💡 **Analogy**
> 
> Coordinating three different banks to complete one international transfer has no single bank lock all three accounts at once with one operation. Each bank must be contacted separately and the transfer coordinated across them step by step. A distributed transaction faces that same coordination challenge across independent services.

![Coordinating three different banks to complete one international transfer where no single bank can lock all three accounts at once with one operation and each bank must be contacted separately and the transfer coordinated across them](../images/spring-boot-microservices-a-to-z-distributed-transaction/1788416502488-339261550.png)

---

## 4. Core Concepts

A few core ideas define exactly how a distributed transaction behaves.

### 4.1 Independent Local Changes

Multiple services each make their own local change as part of one business operation.

### 4.2 No Shared Transaction

No single database transaction can span across those separate services.

### 4.3 Explicit Coordination

Coordination logic must decide how to handle partial failure across services.

![Core distributed transaction ideas including multiple services each make their own local change as part of one business operation no single database transaction can span across those separate services and coordination logic must decide how to handle partial failure across services](../images/spring-boot-microservices-a-to-z-distributed-transaction/1788416503131-869317007.png)

---

## 5. How It Works

Each service commits independently and coordination logic must react when a later step fails after earlier ones succeeded.

1. An order is placed requiring changes in order payment and inventory services
2. Each service commits its own local transaction independently
3. If one services step fails after others have already committed
4. Coordination logic must undo the earlier steps through separate compensating actions

![Order being placed requiring changes in order payment and inventory services each service committing its own local transaction independently if one services step fails after others have already committed and coordination logic having to undo the earlier steps through separate compensating actions](../images/spring-boot-microservices-a-to-z-distributed-transaction/1788416503912-257552122.png)

---

## 6. Architecture & Components

Distributed transactions rely on explicit coordination rather than any built in database guarantee spanning services.

- Independent local transactions inside each participating service
- A coordination mechanism such as a saga tracking overall progress
- Compensating actions defined for every step that might need reversal
- Observability into which step a distributed operation currently sits at

| Consistency Strategy Choice | Tradeoff |
|---|---|
| Trying to force one global acid transaction across many microservices | Creates tight coupling and poor availability across independent services |
| Accepting eventual consistency through coordinated local steps instead | Keeps services independent while still reaching a correct final state |

---

## 7. Setup & Configuration

Coordinating a distributed operation typically starts with a saga state stored alongside the business data it tracks.

**java**

```java
@Entity
public class OrderSagaState {
    private String orderId;
    private String status;
    private String currentStep;
}
```

This exact entity tracks the progress of a distributed order operation across the services it touches.

---

## 8. Basic Implementation

Reacting to a downstream failure with a compensating call is the core mechanic behind coordinating a distributed transaction.

**java**

```java
public void onInventoryReservationFailed(String orderId) {
    walletService.refund(orderId);
    orderService.markFailed(orderId);
}
```

This exact handler reverses the earlier wallet debit and marks the order failed when a later step in the chain fails.

---

## 9. Advanced Concepts

Choosing a forced global transaction versus coordinated eventual consistency changes how independent the services can remain.

### 9.1 A Forced Global Transaction

Trying to force one global acid transaction across many microservices creates tight coupling and poor availability across independent services.

### 9.2 Coordinated Eventual Consistency

Accepting eventual consistency through coordinated local steps instead keeps services independent while still reaching a correct final state.

![Trying to force one global acid transaction across many microservices creating tight coupling and poor availability across independent services compared to accepting eventual consistency through coordinated local steps instead which keeps services independent while still reaching a correct final state](../images/spring-boot-microservices-a-to-z-distributed-transaction/1788416504774-103588286.png)

---

## 10. Practical / Real-World Usage

A checkout flow spanning two services shows exactly how a compensating action restores consistency after a partial failure.

- A checkout flow debits a wallet and reserves inventory across two services
- The inventory reservation fails after the wallet debit already committed
- A compensating refund reverses the wallet debit to restore consistency
- The customer sees a clean failure rather than a silently lost payment

![Checkout flow debiting a wallet and reserving inventory across two services the inventory reservation failing after the wallet debit already committed and a compensating refund reversing the wallet debit to restore consistency](../images/spring-boot-microservices-a-to-z-distributed-transaction/1788416505606-877899377.png)

---

## 11. Error Handling & Troubleshooting

Most distributed transaction issues trace back to a missing compensating action a lost saga state or an ambiguous partial failure.

| Problem | Likely Cause | Fix |
|---|---|---|
| A failed step leaves earlier changes uncompensated | No compensating action was defined for that step | Define an explicit compensating action for every step |
| A distributed operation gets stuck in an unknown state | The saga state was never durably persisted | Persist saga state durably at every step transition |
| Compensation runs twice for the same failure | The failure handler is not idempotent against repeated triggers | Make compensating actions idempotent against repeated execution |
| Related data across services drifts out of sync silently | No monitoring exists to detect stuck or abandoned sagas | Add monitoring that flags sagas stuck past an expected duration |

> **Note**
> 
> A distributed transaction only reaches a correct final state when every step has a defined compensating action ready if it fails.

---

## 12. Testing Performance & Security

### Testing

Verify a forced failure at each step in the chain triggers the correct compensating actions for earlier steps.

### Performance

Coordinated local transactions scale better than a forced global lock since services are never blocked waiting on each other.

### Security

Protect saga state from tampering since an attacker who alters it could trigger incorrect compensating actions.

---

## 13. Best Practices

- Define a compensating action for every step that changes state
- Persist saga state durably rather than keeping it only in memory
- Make compensating actions idempotent against repeated execution
- Monitor for sagas stuck past their expected duration
- Avoid forcing a single global transaction across independent services

### Key Takeaway

1. A distributed transaction spans changes across independent services
2. Coordination and compensation replace a single database guarantee
3. Eventual consistency keeps services independent while staying correct
4. The next topic covers exactly why distributed transactions are difficult

