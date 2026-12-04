# Saga Pattern

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-saga-pattern

*The saga pattern is the concrete way to coordinate a multi step business flow since each step is a local transaction with a compensating action defined for it.*

![Eventual consistency covered copies converging over time through events while the saga pattern is the concrete way to coordinate a multi step business flow since each step is a local transaction with a compensating action defined for it](../images/spring-boot-microservices-a-to-z-saga-pattern/1788417079551-115521698.png)

---

## 1. What is the Saga Pattern?

A saga is a sequence of local transactions each owned by one service.

Every step publishes an event or result that triggers the next step.

A failed step triggers compensating actions for every prior completed step.

> 💡 **Definition**
> 
> The saga pattern is a coordination model where a saga is a sequence of local transactions each owned by one service every step publishes an event or result that triggers the next step and a failed step triggers compensating actions for every prior completed step.

---

## 2. Why the Saga Pattern Matters

Leaving a saga with no defined compensation for one of its steps strands that steps changes permanently if a later step ever fails.

Defining a compensating action for every step before it goes live instead guarantees the whole saga can unwind cleanly regardless of where it fails.

### What Complete Compensation Coverage Provides

- A saga that can unwind cleanly no matter which step fails
- No orphaned or stranded changes left behind after a failure
- Predictable behavior that engineers can reason about confidently
- A pattern that scales to flows involving many independent services

---

## 3. Analogy: A Play With Undoable Scenes

Picture a play with many scenes where each scene has its own undo if needed where if a scene goes wrong the director runs the previous scenes undo in reverse order and the whole performance ends back at a neutral starting point.

> 💡 **Analogy**
> 
> A play with many scenes where each scene has its own undo if needed has if a scene goes wrong the director run the previous scenes undo in reverse order. The whole performance ends back at a neutral starting point rather than a half finished mess. A saga gives a business flow that same reliable path back to a clean state.

![A play with many scenes where each scene has its own undo if needed where if a scene goes wrong the director runs the previous scenes undo in reverse order and the whole performance ends back at a neutral starting point](../images/spring-boot-microservices-a-to-z-saga-pattern/1788417080160-643199497.png)

---

## 4. Core Concepts

A few core ideas define exactly how the saga pattern behaves.

### 4.1 A Sequence Of Local Transactions

A saga is a sequence of local transactions each owned by one service.

### 4.2 Step Triggering

Every step publishes an event or result that triggers the next step.

### 4.3 Compensation On Failure

A failed step triggers compensating actions for every prior completed step.

![Core saga ideas including a saga is a sequence of local transactions each owned by one service every step publishes an event or result that triggers the next step and a failed step triggers compensating actions for every prior completed step](../images/spring-boot-microservices-a-to-z-saga-pattern/1788417080742-380375248.png)

---

## 5. How It Works

A chain of local transactions moves forward on success and unwinds through compensation the moment any step fails.

1. An order is placed triggering the first step of the saga
2. Each service completes its step and signals the saga to continue
3. If every step succeeds the saga reaches a completed final state
4. If a step fails the saga runs compensating actions backwards through completed steps

![Order being placed triggering the first step of the saga each service completing its step and signaling the saga to continue if every step succeeds the saga reaching a completed final state and if a step fails the saga running compensating actions backwards through completed steps](../images/spring-boot-microservices-a-to-z-saga-pattern/1788417081360-605038568.png)

---

## 6. Architecture & Components

A saga needs a step sequence compensation logic and a way to track which steps have completed so far.

- A defined sequence of steps each mapped to a specific service
- A compensating action registered for every step in the sequence
- Durable saga state tracking progress through the sequence
- A trigger mechanism such as events or orchestration calls

| Compensation Coverage Choice | Tradeoff |
|---|---|
| Leaving a saga with no defined compensation for one of its steps | Strands that steps changes permanently if a later step ever fails |
| Defining a compensating action for every step before it goes live instead | Guarantees the whole saga can unwind cleanly regardless of where it fails |

---

## 7. Setup & Configuration

Modeling a saga step needs only a forward action paired with its matching compensating action in the same class.

**java**

```java
public interface SagaStep {
    void execute(SagaContext context);
    void compensate(SagaContext context);
}
```

This exact interface pairs every forward action with a compensating counterpart making unwinding a step straightforward.

---

## 8. Basic Implementation

Running steps in sequence and compensating in reverse order on failure is the core mechanic driving any saga implementation.

**java**

```java
for (SagaStep step : completedSteps.reversed()) {
    step.compensate(context);
}
```

This exact loop unwinds every previously completed step in reverse order restoring the system to a consistent state after a failure.

---

## 9. Advanced Concepts

Choosing partial compensation coverage versus complete coverage changes whether a saga can always recover cleanly from failure.

### 9.1 Missing Compensation

Leaving a saga with no defined compensation for one of its steps strands that steps changes permanently if a later step ever fails.

### 9.2 Complete Compensation Coverage

Defining a compensating action for every step before it goes live instead guarantees the whole saga can unwind cleanly regardless of where it fails.

![Leaving a saga with no defined compensation for one of its steps stranding that steps changes permanently if a later step ever fails compared to defining a compensating action for every step before it goes live instead which guarantees the whole saga can unwind cleanly regardless of where it fails](../images/spring-boot-microservices-a-to-z-saga-pattern/1788417081962-86205593.png)

---

## 10. Practical / Real-World Usage

A travel booking saga shows exactly how compensation unwinds earlier successful steps when a later step fails.

- A travel booking saga reserves a flight a hotel and a car in sequence
- The car reservation step fails due to no availability at the destination
- The saga cancels the hotel and flight reservations in reverse order
- The customer sees a clean failure with nothing left half booked

![Travel booking saga reserving a flight a hotel and a car in sequence the car reservation step failing due to no availability at the destination and the saga cancelling the hotel and flight reservations in reverse order](../images/spring-boot-microservices-a-to-z-saga-pattern/1788417082558-199655265.png)

---

## 11. Error Handling & Troubleshooting

Most saga issues trace back to a missing compensation an out of order unwind or saga state lost during a crash.

| Problem | Likely Cause | Fix |
|---|---|---|
| A saga fails and leaves earlier steps uncompensated | One step in the sequence lacks a defined compensating action | Define a compensating action for every step before deployment |
| Compensation runs in the wrong order | Steps were compensated in forward order rather than reverse | Compensate completed steps strictly in reverse order |
| A saga gets stuck after a service crash mid flow | Saga progress was never persisted durably | Persist saga progress durably after every step transition |
| Compensation runs twice for the same failure | The compensation handler is not idempotent | Make every compensating action safely idempotent |

> **Note**
> 
> A saga only delivers on its promise when every single step has a tested compensating action ready before it ever runs in production.

---

## 12. Testing Performance & Security

### Testing

Verify a forced failure at each step correctly triggers compensation for every prior completed step.

### Performance

Sagas add a coordination overhead compared to a single transaction but keep individual services fast and independent.

### Security

Protect saga state from tampering since altering it could trigger incorrect compensating actions against real data.

---

## 13. Best Practices

- Define a compensating action for every saga step before launch
- Compensate completed steps strictly in reverse order
- Persist saga progress durably rather than only in memory
- Make every compensating action safely idempotent
- Test failure at every step to confirm compensation works correctly

### Key Takeaway

1. The saga pattern coordinates a multi step flow across services
2. Each step pairs a forward action with a compensating action
3. Failure triggers reverse order compensation to restore consistency
4. The next topic covers choreography as one way to coordinate a saga

