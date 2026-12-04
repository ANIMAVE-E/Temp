# Transactional Events

*Spring Boot & Microservices › Spring Application Events*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-19-spring-application-events/spring-boot-microservices-a-to-z-transactional-events

*Transactional events expose a genuine problem where a regular event listener fires immediately even though the surrounding transaction publishing that event might still roll back afterward.*

![An event published inside a transaction with a regular listener firing immediately regardless while the transaction might still roll back](../images/spring-boot-microservices-a-to-z-transactional-events/1788111584200-15285530.png)

---

## 1. What is the Transactional Events Problem?

The transactional events problem arises when an event is published from within a database transaction in the earlier transactions module of this course.

A regular EventListener fires immediately regardless of whether that surrounding transaction ultimately commits or rolls back.

This means a listener can react to something that later turns out to have never happened once the transaction fails.

TransactionalEventListener covered fully in the next topic is the concrete annotation that solves this by tying listener execution to a specific transaction phase.

> 💡 **Definition**
> 
> The transactional events problem is that a regular listener fires immediately even when the surrounding transaction might still roll back afterward leaving a reaction to something that never happened.

---

## 2. Why This Problem Matters

Many events are published right after a database write that has not yet committed.

If that write later rolls back a regular listener has still reacted to a fact that never became true in the database.

### What This Problem Reveals

- Regular listeners have no awareness of the surrounding transaction outcome
- A rollback after publishing can leave a listener's reaction stranded as incorrect
- This is especially risky for external side effects like sending an email or a notification
- TransactionalEventListener covered next exists specifically to solve this exact gap

---

## 3. Analogy: Announcing A Sale Before The Card Clears

Think of this problem like a store clerk announcing sale completed over the intercom the moment a cashier rings something up before the payment has cleared meaning a declined card a moment later leaves that announcement awkwardly premature.

> 💡 **Analogy**
> 
> Announcing a sale before the payment clears risks announcing something that turns out to be false. Waiting until the payment is confirmed before announcing anything avoids that awkward retraction entirely. A regular event listener risks exactly that same premature announcement problem inside a database transaction.

![A cashier ringing up a sale with a clerk announcing it immediately before the card clears needing an awkward retraction after it gets declined](../images/spring-boot-microservices-a-to-z-transactional-events/1788111584767-61385423.png)

---

## 4. Core Concepts

A few core ideas define exactly why this problem exists.

### 4.1 Publishing Happens Before Commit

An event is typically published as part of the same code path that performed the database write which has not yet committed at that point.

### 4.2 Regular Listeners Have No Transaction Awareness

A regular EventListener has no built in awareness of whether the surrounding transaction will ultimately succeed or fail.

### 4.3 A Rollback Leaves The Reaction Stranded

If the transaction later rolls back the listener has already reacted to a fact that never became true in the database.

![Core transactional event problem ideas including publishing happens before commit regular listeners have no transaction awareness and a rollback leaves the reaction stranded](../images/spring-boot-microservices-a-to-z-transactional-events/1788111585333-525091593.png)

---

## 5. How It Works

A typical problematic flow shows exactly where the mismatch happens between publishing and the transaction's actual outcome.

1. A database write happens inside a transaction
2. An event is published before the transaction commits
3. A regular listener runs immediately in response
4. The transaction later fails and rolls back leaving the listener's reaction stranded

![A database write inside a transaction with an event published before commit running a regular listener immediately while the transaction later fails and rolls back](../images/spring-boot-microservices-a-to-z-transactional-events/1788111585917-667567508.png)

---

## 6. Architecture & Components

This problem sits at the intersection of transactions and the event mechanism covered throughout this module.

- Database transactions in the earlier transactions module of this course
- EventListener as the mechanism that fires without transaction awareness
- ApplicationEventPublisher as where the event is typically published from
- TransactionalEventListener covered in the next topic as the concrete fix

| Listener Style | Transaction Awareness |
|---|---|
| Regular EventListener | None whatsoever |
| TransactionalEventListener covered next | Tied to a specific transaction phase |

---

## 7. Setup & Configuration

No special configuration exists for this problem itself since it is inherent to how a regular listener behaves.

**java**

```java
@Transactional
public Order placeOrder(Order order) { Order saved = orderRepository.save(order); publisher.publishEvent(new OrderPlacedEvent(saved.getId())); return saved;
}
```

This method publishes the event while still inside the Transactional boundary earlier in this course meaning the transaction has not yet committed at that point.

---

## 8. Basic Implementation

A regular listener receiving this event has no idea whether the surrounding transaction will ultimately succeed.

**java**

```java
@EventListener
public void sendConfirmationEmail(OrderPlacedEvent event) { emailService.send(event.getOrderId());
}
```

This listener runs the instant the event is published with no awareness of whether the order will end up persisted once the transaction finishes.

---

## 9. Advanced Concepts

Understanding the real consequence of this gap makes the fix covered in the next topic feel necessary.

### 9.1 The Phantom Confirmation Problem

If the listener already sent a confirmation email before the order was ever persisted a customer receives a confirmation for something that does not exist.

### 9.2 The Fix Covered Next

TransactionalEventListener covered in the very next topic solves this by tying execution to a specific transaction phase such as only after a successful commit.

![A confirmation email already sent by the listener with the order never persisted confusing the customer needing TransactionalEventListener covered next instead](../images/spring-boot-microservices-a-to-z-transactional-events/1788111586499-485356011.png)

---

## 10. Practical / Real-World Usage

An order service saving within a transaction shows exactly how this risk manifests in a real scenario.

- The order service saves an order within a Transactional boundary
- A regular listener fires before the transaction commits
- A later constraint violation causes the whole transaction to roll back
- The listener's reaction already happened for an order that never ends up saved

![An order service saving within a transaction with a regular listener firing before commit and a later constraint violation rolling back the whole transaction](../images/spring-boot-microservices-a-to-z-transactional-events/1788111587064-683446583.png)

---

## 11. Error Handling & Troubleshooting

Most problems in this specific area come from not recognizing this gap exists until it causes a real incident.

| Problem | Likely Cause | Fix |
|---|---|---|
| A customer received a confirmation for an order that does not exist | A regular listener fired before the transaction rolled back | Switch to TransactionalEventListener covered in the next topic |
| A side effect ran for data that was never persisted | The event was published and listened to before the transaction committed | Tie the listener to the after commit phase covered in the next topic |
| This risk was never noticed until a real production incident | The transactional gap was not deliberately considered during design | Review every listener that triggers an external side effect for this exact risk |
| A team assumes all listeners are automatically transaction safe | The distinction between regular and transactional listeners was not understood | Understand this gap explicitly as covered throughout this topic |

> **Note**
> 
> Any listener triggering an external side effect such as sending an email deserves careful consideration of this exact transactional gap. A regular listener offers no protection against it.

---

## 12. Testing Performance & Security

### Testing

Deliberately test a rollback scenario to confirm whether a regular listener incorrectly reacts to data that never ends up persisted.

### Performance

This problem itself carries no direct performance cost but the fix covered in the next topic changes exactly when a listener runs.

### Security

A phantom reaction to rolled back data can itself become a data integrity concern worth treating seriously in any audit sensitive workflow.

---

## 13. Best Practices

- Recognize that a regular listener has no awareness of transaction outcome
- Review every listener triggering an external side effect for this exact risk
- Test rollback scenarios deliberately to catch this gap before production
- Prefer TransactionalEventListener covered next for anything tied to a database write
- Document which listeners are transaction aware and which are not

### Key Takeaway

1. A regular listener fires immediately regardless of transaction outcome
2. This risks a reaction to data that later never ends up persisted
3. This is especially dangerous for external side effects like sending an email
4. TransactionalEventListener covered in the very next topic solves this problem directly

