# @TransactionalEventListener

*Spring Boot & Microservices › Spring Application Events*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-19-spring-application-events/spring-boot-microservices-a-to-z-transactionaleventlistener

*TransactionalEventListener is the concrete annotation that ties a listener's execution to a specific transaction phase directly solving the phantom reaction problem already flagged in the previous topic.*

![The phantom reaction problem already flagged solved by TransactionalEventListener tying execution to a transaction phase so the reaction only happens after the genuine outcome](../images/spring-boot-microservices-a-to-z-transactionaleventlistener/1788111692552-685473657.png)

---

## 1. What is @TransactionalEventListener?

TransactionalEventListener is an annotation that ties a listener's execution to a specific phase of the surrounding transaction rather than firing immediately like a regular EventListener.

By default it uses the AFTER_COMMIT phase meaning the listener only runs once the transaction has committed successfully.

This directly resolves the phantom confirmation risk already flagged in the transactional events topic earlier in this module.

It requires being published from within an actual active transaction or the event is discarded entirely unless explicitly configured otherwise.

> 💡 **Definition**
> 
> TransactionalEventListener is the annotation that ties a listener's execution to a specific transaction phase such as after a genuine commit rather than firing immediately.

---

## 2. Why @TransactionalEventListener Matters

The phantom reaction problem already flagged in the previous topic is a genuine risk anywhere a listener triggers an external side effect tied to a database write.

TransactionalEventListener solves that risk directly by only ever reacting once the transaction's genuine outcome is known.

### What @TransactionalEventListener Provides

- Guaranteed execution only after the surrounding transaction commits by default
- An AFTER_ROLLBACK phase for compensating actions when a transaction fails
- Protection against the phantom reaction problem already flagged in the previous topic
- Explicit control over exactly when a listener runs relative to the transaction

---

## 3. Analogy: Waiting For The Payment Terminal To Confirm

Think of TransactionalEventListener like a store waiting for the payment terminal to confirm a charge went through before announcing sale completed rather than announcing it the instant the register rings up as's problem.

> 💡 **Analogy**
> 
> Announcing a sale before the payment clears risks an awkward retraction. Waiting for the payment terminal to confirm the charge before announcing anything avoids that risk entirely. TransactionalEventListener plays that exact same waiting role tied to the transaction's genuine outcome.

![A store register ringing up a sale with the store waiting for payment terminal confirmation before announcing completion or sending a compensating alert on decline](../images/spring-boot-microservices-a-to-z-transactionaleventlistener/1788111693122-840267247.png)

---

## 4. Core Concepts

A few core ideas define exactly how TransactionalEventListener behaves.

### 4.1 AFTER_COMMIT As The Default Phase

By default the listener only runs after the surrounding transaction has committed successfully.

### 4.2 AFTER_ROLLBACK For Compensating Actions

The AFTER_ROLLBACK phase runs a listener only when the transaction fails useful for compensating actions or cleanup work.

### 4.3 Requires An Active Transaction

This listener style needs an actual active transaction in progress when the event is published or it behaves according to its fallback configuration.

![Core TransactionalEventListener ideas including AFTER_COMMIT as the default phase AFTER_ROLLBACK for compensating actions and requires an active transaction to fire](../images/spring-boot-microservices-a-to-z-transactionaleventlistener/1788111693685-754482713.png)

---

## 5. How It Works

Execution is deliberately held back until the transaction reaches its configured phase.

1. An event is published inside an active transaction
2. Listener execution is held back until the configured phase
3. The transaction commits successfully
4. The listener finally runs only after that genuine commit

![An event published inside a transaction with listener execution held back until the transaction commits successfully before the listener finally runs](../images/spring-boot-microservices-a-to-z-transactionaleventlistener/1788111694270-278976240.png)

---

## 6. Architecture & Components

TransactionalEventListener builds directly on top of EventListener while adding transaction awareness.

- EventListener as the base mechanism this annotation extends
- Database transactions earlier in this course providing the phase boundaries
- The four available phases including AFTER_COMMIT and AFTER_ROLLBACK
- Event ordering covered in the next topic for controlling multiple listeners on the same phase

| Phase | Runs When |
|---|---|
| AFTER_COMMIT default | Transaction commits successfully |
| AFTER_ROLLBACK | Transaction fails and rolls back |
| AFTER_COMPLETION | Either outcome regardless of success |
| BEFORE_COMMIT | Just before the commit still within the transaction |

---

## 7. Setup & Configuration

No special enabling annotation is required beyond the standard Spring transaction support earlier in this course.

**java**

```java
@TransactionalEventListener
public void sendConfirmationEmail(OrderPlacedEvent event) { emailService.send(event.getOrderId());
}
```

This uses the default AFTER_COMMIT phase ensuring the confirmation email only sends once the order commits directly solving the phantom email risk already flagged.

---

## 8. Basic Implementation

The AFTER_ROLLBACK phase supports a compensating action when a transaction fails instead.

**java**

```java
@TransactionalEventListener(phase = TransactionPhase.AFTER_ROLLBACK)
public void onOrderRolledBack(OrderPlacedEvent event) { inventoryService.releaseReservedStock(event.getOrderId());
}
```

This releases reserved stock specifically when the order transaction rolls back rather than running unconditionally like a regular listener would.

---

## 9. Advanced Concepts

Publishing outside an active transaction changes how this listener style behaves.

### 9.1 Discarded By Default With No Active Transaction

If no transaction is active when the event is published the event is discarded entirely by default rather than the listener ever running.

### 9.2 fallbackExecution For Non Transactional Contexts

Setting fallbackExecution to true makes the listener run immediately as a fallback whenever no active transaction exists.

![An event published with no active transaction discarded by default compared to fallbackExecution set to true running immediately as a fallback](../images/spring-boot-microservices-a-to-z-transactionaleventlistener/1788111694854-994429049.png)

---

## 10. Practical / Real-World Usage

An order confirmation email shows exactly why AFTER_COMMIT directly solves the risk already flagged in the previous topic.

- An order is saved within a transaction
- An AFTER_COMMIT confirmation email listener is registered for that event
- The email is sent only if the order committed successfully
- A rollback due to a constraint violation means the email never sends at all

![An order saved within a transaction with an AFTER_COMMIT email listener sending the email only if the order committed](../images/spring-boot-microservices-a-to-z-transactionaleventlistener/1788111695419-456597424.png)

---

## 11. Error Handling & Troubleshooting

Most TransactionalEventListener related problems come from missing transaction context or the wrong phase choice.

| Problem | Likely Cause | Fix |
|---|---|---|
| The listener never fires at all | No active transaction was in progress when the event was published | Verify the publishing code runs inside a genuine Transactional boundary |
| A compensating action never runs on failure | The listener uses AFTER_COMMIT rather than AFTER_ROLLBACK | Use the AFTER_ROLLBACK phase as shown in the basic implementation |
| Events published outside a transaction are silently lost | fallbackExecution was left at its default false value | Set fallbackExecution to true if that non transactional path needs a reaction |
| A listener runs before data is visible to other transactions | BEFORE_COMMIT was used where AFTER_COMMIT would fit better | Switch to AFTER_COMMIT for anything depending on committed data |

> **Note**
> 
> TransactionalEventListener discards its event entirely by default when no active transaction exists. Set fallbackExecution explicitly if a non transactional path still needs the listener to react.

---

## 12. Testing Performance & Security

### Testing

Deliberately test both commit and rollback scenarios to confirm the correct phase listener fires and the wrong one stays silent.

### Performance

Delaying execution until after commit adds negligible overhead while directly eliminating the phantom reaction risk already flagged in the previous topic.

### Security

Tying external side effects to a genuine commit reduces the risk of an unauthorized or premature action based on data that never persisted.

---

## 13. Best Practices

- Use TransactionalEventListener with AFTER_COMMIT for any listener tied to a database write
- Use AFTER_ROLLBACK deliberately for genuine compensating actions
- Set fallbackExecution explicitly when a listener also needs to react outside a transaction
- Verify publishing code runs inside an active transaction where this listener style is used
- Reserve BEFORE_COMMIT only for the rare cases needing to act before commit

### Key Takeaway

1. TransactionalEventListener ties a listener's execution to a specific transaction phase
2. AFTER_COMMIT the default directly solves the phantom reaction problem already flagged
3. AFTER_ROLLBACK supports compensating actions when a transaction fails
4. It requires an active transaction or explicit fallback configuration to run at all

