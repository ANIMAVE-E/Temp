# Rollback Rules

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-rollback-rules

*Rollback rules decide exactly which exceptions cause a transactional method to roll back and which ones still let it commit.*

![A method body running until an exception is thrown then either rolling back or committing based on the exception type](../images/spring-boot-microservices-a-to-z-rollback-rules/1787943285962-797733656.png)

---

## 1. What is Rollback Rules?

Rollback rules are the settings that decide whether a transaction rolls back or still commits after an exception escapes a transactional method.

Spring applies a default rule automatically even when no rule is written explicitly on the annotation.

That default rule only looks at the exception type. It never inspects the actual method logic that threw it.

rollbackFor and noRollbackFor exist specifically to override that default when the default choice is wrong for a given method.

> 💡 **Definition**
> 
> Rollback rules are the exception type based decisions Spring uses to choose between rolling back and committing a transaction once an exception is thrown.

---

## 2. Why Rollback Rules Matter

The default rollback behavior surprises many developers the first time a checked exception fails to trigger a rollback.

Getting rollback rules wrong leaves partial writes committed to the database exactly when a failure should have undone them.

### What Rollback Rules Control

- Whether a specific checked exception should still force a rollback
- Whether a specific runtime exception should be allowed to commit anyway
- How consistently failures are handled across an entire codebase
- Whether partial writes ever reach the database after a failure

---

## 3. Analogy: A Document Draft That Gets Discarded

Think of rollback rules like deciding whether a mistake in a document draft is small enough to fix or bad enough to throw the whole draft away.

> 💡 **Analogy**
> 
> A small typo gets fixed in place and the draft is kept. A corrupted file gets discarded entirely rather than saved in a broken state. Rollback rules decide which kind of mistake just happened.

![A document editor keeping a draft after a small typo but discarding it entirely after corruption](../images/spring-boot-microservices-a-to-z-rollback-rules/1787943287085-104942979.png)

---

## 4. Core Concepts

Three settings together decide the final rollback outcome for any given exception.

### 4.1 The Default Rule

By default an unchecked exception triggers a rollback while a checked exception still lets the transaction commit.

### 4.2 rollbackFor

rollbackFor names one or more exception types that must trigger a rollback even if they are checked exceptions.

### 4.3 noRollbackFor

noRollbackFor names one or more exception types that should commit anyway even if they are unchecked exceptions.

### 4.4 Rule Precedence

An explicit rollbackFor or noRollbackFor rule always overrides the default behavior for the exception types it names.

| Exception Type | Default Behavior | Overridable With |
|---|---|---|
| RuntimeException | Triggers a rollback | noRollbackFor |
| Error | Triggers a rollback | noRollbackFor |
| Checked Exception | Commits despite the failure | rollbackFor |

![Default rules for runtime and checked exceptions overridden by rollbackFor and noRollbackFor attributes](../images/spring-boot-microservices-a-to-z-rollback-rules/1787943287985-745083142.png)

---

## 5. How It Works

The transaction proxy wraps the method body inside a try block before it ever runs.

Any exception that escapes that block gets checked against the configured rollback rules before the proxy decides what to do next.

1. The proxy invokes the real method body inside a try block
2. An exception thrown inside that body propagates up to the proxy
3. The proxy checks the exception type against the rollback rules
4. It marks the transaction for rollback or lets it commit based on that check

![A proxy invoking a method catching an exception checking rollback rules then committing or rolling back](../images/spring-boot-microservices-a-to-z-rollback-rules/1787943288834-76809611.png)

---

## 6. Architecture & Components

Rollback rules live entirely inside the same proxy that already manages commit and rollback for every transactional call.

No separate configuration class or bean is required to define them.

- The rollbackFor and noRollbackFor attributes on the Transactional annotation
- The transaction proxy evaluating those attributes against the thrown exception
- The RuleBasedTransactionAttribute that Spring builds internally from those attributes
- The PlatformTransactionManager executing the final commit or rollback

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter already used for transactions.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

Rollback rules are configured per method through attributes on the same Transactional annotation used for propagation and isolation.

---

## 8. Basic Implementation

A payment method that must roll back even for a checked exception.

**java**

```java
@Service
public class PaymentService { @Transactional(rollbackFor = PaymentException.class) public void chargeCard(Order order) throws PaymentException { paymentGateway.charge(order.getTotal()); orderRepository.markPaid(order.getId()); }
}
```

A logging call that should still commit even after a runtime failure elsewhere.

**java**

```java
@Transactional(noRollbackFor = AuditWarning.class)
public void recordAuditEntry(String message) { if (message.isBlank()) { throw new AuditWarning("Empty audit message received"); } auditRepository.save(new AuditEntry(message));
}
```

---

## 9. Advanced Concepts

Rollback rules match exceptions by name against the thrown exception and its entire superclass chain.

The most specific matching rule wins whenever both a rollbackFor and a noRollbackFor rule could technically apply.

### 9.1 Matching By Exception Hierarchy

Naming a parent exception class in rollbackFor also covers every subclass of that exception automatically.

![A named PaymentException checked against a rollbackFor rule triggering rollback while unrelated exceptions commit](../images/spring-boot-microservices-a-to-z-rollback-rules/1787943289870-327111959.png)

### 9.2 Programmatic Rollback

TransactionAspectSupport currentTransactionStatus setRollbackOnly can force a rollback directly without throwing any exception at all.

---

## 10. Practical / Real-World Usage

Rollback rules show up constantly wherever a checked exception must not be allowed to leave partial writes behind.

- Payment flows that must undo an order save if a checked payment failure occurs
- Inventory reservations that must roll back together with a failed order
- Audit logging calls that should commit independent of unrelated failures

![An order save and payment charge rolled back together when the payment fails](../images/spring-boot-microservices-a-to-z-rollback-rules/1787943290850-57334221.png)

---

## 11. Error Handling & Troubleshooting

Most rollback rule problems come from assuming every exception behaves the same way by default.

| Problem | Likely Cause | Fix |
|---|---|---|
| A checked exception is thrown but the write still commits | The default rule lets checked exceptions commit unless told otherwise | Add rollbackFor naming that specific checked exception |
| An expected commit unexpectedly rolls back instead | A runtime exception was thrown and the default rule rolled it back | Add noRollbackFor if that specific exception should still commit |
| setRollbackOnly seems to have no visible effect | The transaction had already committed before the call was made | Call setRollbackOnly before the method returns or commits |
| A caught and swallowed exception still rolls back the transaction | setRollbackOnly was already marked before the exception was caught | Avoid catching an exception after the transaction is already marked |

> **Note**
> 
> A caught exception that never escapes the method will not trigger any rollback rule at all. Only exceptions that propagate out of the method get evaluated.

---

## 12. Testing Performance & Security

### Testing

Test each rollback rule directly by throwing the exact exception type it names and asserting the transaction rolled back or committed as expected.

### Performance

Rollback rule evaluation itself is negligible in cost since it only inspects the thrown exception's class hierarchy.

### Security

Correct rollback rules stop a failed payment or authorization step from leaving a partially completed sensitive write behind.

---

## 13. Best Practices

- Add rollbackFor explicitly whenever a checked exception must undo a write
- Avoid relying on the surprising default behavior for checked exceptions
- Keep noRollbackFor usage rare and always document the reason
- Prefer specific exception types over broad ones like Exception itself
- Test rollback behavior directly rather than assuming it from the code

### Key Takeaway

1. Rollback rules decide which exceptions undo a transaction
2. The default rule rolls back runtime exceptions but commits checked ones
3. rollbackFor and noRollbackFor override that default per exception type
4. Only exceptions that escape the method get evaluated at all

