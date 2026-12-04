# Distributed Transactions

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-distributed-transactions

*Distributed transactions address updating several stores together since database per service split data across many stores and no single database transaction can span services.*

![Database per service split data across many stores with distributed transactions addressing updating several of them together since no single database transaction can span services](../images/spring-boot-microservices-a-to-z-distributed-transactions/1788164082083-442702390.png)

---

## 1. What are Distributed Transactions?

The saga pattern breaks a workflow into local transaction steps.

Each step has a compensating action to undo it if needed.

No global lock ever holds multiple services hostage.

> 💡 **Definition**
> 
> A distributed transaction is a workflow spanning multiple services each contributing its own local transaction step coordinated through patterns such as sagas rather than a single global lock.

---

## 2. Why Distributed Transactions Matter

Database per service means no single database transaction can span multiple services anymore.

A deliberate distributed transaction pattern is required to keep a multi service workflow consistent.

### What Distributed Transactions Provide

- A structured way to coordinate a workflow across services
- Compensating actions handling partial failure gracefully
- Avoidance of global locks that would hurt availability
- A foundation the data consistency and eventual consistency topics build on next

---

## 3. Analogy: A Relay Race

Picture a relay race where each runner completes their own leg where the baton passes forward only after each leg succeeds and a failed leg requires the team to undo what came before.

> 💡 **Analogy**
> 
> A relay race where each runner completes their own leg has the baton pass forward only after each leg succeeds. A failed leg requires the team to undo what came before rather than continuing forward blindly. A saga coordinates a distributed transaction the exact same relay way.

![A relay race where each runner completes their own leg with the baton passing forward only after each leg succeeds and a failed leg requiring the team to undo what came before](../images/spring-boot-microservices-a-to-z-distributed-transactions/1788164082720-577378411.png)

---

## 4. Core Concepts

A few core ideas define exactly how distributed transactions are coordinated.

### 4.1 Saga Pattern

The saga pattern breaks a workflow into local transaction steps.

### 4.2 Compensating Actions

Each step has a compensating action to undo it if needed.

### 4.3 No Global Lock

No global lock ever holds multiple services hostage.

![Core distributed transaction ideas including saga pattern breaks a workflow into local transaction steps each step has a compensating action to undo it if needed and no global lock ever holds multiple services hostage](../images/spring-boot-microservices-a-to-z-distributed-transactions/1788164083307-426321693.png)

---

## 5. How It Works

A saga progresses through events with either forward completion or compensating rollback.

1. The first service completes its own local transaction step
2. It publishes an event triggering the next step in the saga
3. If every step succeeds the saga completes normally
4. If a step fails compensating actions undo the prior steps

![First service completing its own local transaction step with it publishing an event triggering the next step in the saga if every step succeeds the saga completes normally and if a step fails compensating actions undo the prior steps](../images/spring-boot-microservices-a-to-z-distributed-transactions/1788164083922-394044948.png)

---

## 6. Architecture & Components

A saga relies on the exact same messaging infrastructure explored throughout this course.

- Local transaction per service as each individual step
- Compensating action as the rollback logic for each step
- Event publishing as what coordinates the saga's progression
- Saga orchestrator or choreography as the two common coordination styles

| Coordination Approach | Tradeoff |
|---|---|
| Two phase commit | Locks all participants until everyone agrees giving strong consistency but poor availability under failure |
| Saga pattern instead | No locking but requires designing compensating actions |

---

## 7. Setup & Configuration

Each service in a saga publishes events marking its own step's completion.

**yaml**

```yaml
spring: application: name: order-service kafka: bootstrap-servers: kafka-broker:9092
```

This exact configuration lets order-service publish its saga step events onto Kafka.

---

## 8. Basic Implementation

A compensating action listener undoes a prior step whenever a later step fails.

**java**

```java
@KafkaListener(topics = "payment.failed", groupId = "inventory-service-group")
public void onPaymentFailed(PaymentFailedMessage message) { inventoryService.releaseReservedStock(message.getOrderId());
}
```

This exact listener compensates for a failed payment by releasing the stock that was reserved earlier in the saga.

---

## 9. Advanced Concepts

Choosing two phase commit versus the saga pattern dramatically affects a system's availability under failure.

### 9.1 Two Phase Commit

Two phase commit locks all participants until everyone agrees giving strong consistency but poor availability under failure.

### 9.2 Saga Pattern

The saga pattern instead has no locking but requires designing compensating actions explicitly.

![Two phase commit locking all participants until everyone agrees giving strong consistency but poor availability under failure compared to saga pattern instead having no locking but requiring designing compensating actions](../images/spring-boot-microservices-a-to-z-distributed-transactions/1788164084525-354249993.png)

---

## 10. Practical / Real-World Usage

An order saga spanning order inventory and payment shows exactly how compensating actions restore consistency.

- The order saga spans order inventory and payment
- A payment failure triggers compensating stock release and order cancel
- The system ends up consistent without any global lock
- Every service stayed available throughout the entire saga

![Order saga spanning order inventory and payment with a payment failure triggering compensating stock release and order cancel so system ends up consistent without any global lock](../images/spring-boot-microservices-a-to-z-distributed-transactions/1788164085138-346313048.png)

---

## 11. Error Handling & Troubleshooting

Most distributed transaction related issues trace back to a missing or incorrect compensating action.

| Problem | Likely Cause | Fix |
|---|---|---|
| A failed step leaves the system permanently inconsistent | No compensating action was defined for that step | Design and implement a compensating action for every saga step |
| A compensating action itself fails | No retry or dead letter handling around compensating logic | Apply the exact same retry and dead letter patterns to compensating actions |
| A saga gets stuck partway through | No timeout or monitoring on saga progression | Add timeout detection and alerting for stalled sagas |
| Compensating actions run out of order | No ordering guarantee enforced across saga steps | Use message ordering techniques from Module 21 where needed |

> **Note**
> 
> A saga's compensating actions must themselves be designed carefully since they can fail just like the original steps.

---

## 12. Testing Performance & Security

### Testing

Verify a deliberately failed saga step triggers every expected compensating action.

### Performance

The saga pattern avoids the availability cost that a global lock based approach would impose.

### Security

Every saga step still needs the exact same service-to-service authentication discussed earlier in this module.

---

## 13. Best Practices

- Design an explicit compensating action for every saga step
- Prefer the saga pattern over two phase commit for availability
- Monitor saga progression for stalled or stuck workflows
- Apply retry and dead letter handling to compensating actions as well
- Test failure scenarios explicitly across every step of a saga

### Key Takeaway

1. Distributed transactions coordinate a workflow across multiple services
2. The saga pattern breaks that workflow into local steps with compensating actions
3. It avoids the availability cost of a global lock based approach
4. Compensating actions must be designed as carefully as the original steps themselves

