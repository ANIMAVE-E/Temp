# Compensating Transactions

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-compensating-transactions

*A compensating transaction is the specific action that undoes one of a sagas steps since unlike a database rollback it must actively reverse an already committed change.*

![Orchestration and choreography covered coordinating a sagas steps while a compensating transaction is the specific action that undoes one of those steps since unlike a database rollback it must actively reverse an already committed change](../images/spring-boot-microservices-a-to-z-compensating-transactions/1788417378656-699036761.png)

---

## 1. What is a Compensating Transaction?

A compensating action applies an opposite change rather than erasing history.

Compensations must be safe to run even if triggered more than once.

Some steps such as sending an email cannot be truly undone only followed up.

> 💡 **Definition**
> 
> A compensating transaction is an action where a compensating action applies an opposite change rather than erasing history compensations must be safe to run even if triggered more than once and some steps such as sending an email cannot be truly undone only followed up.

---

## 2. Why Compensating Transactions Matter

Writing a compensating action that assumes it will only ever run once breaks data when a retry or duplicate trigger runs it a second time.

Writing every compensating action to be idempotent instead keeps data correct no matter how many times the compensation fires.

### What Idempotent Compensation Provides

- Safety against retries and duplicate triggers firing the same compensation
- Correct data even when compensation logic runs more than once
- Confidence that unwinding a saga will not introduce a new bug
- A resilient design that tolerates realistic distributed system behavior

---

## 3. Analogy: A Store Issuing A Refund

Picture a store issuing a refund rather than erasing the original sale from the register where the original sale still happened and stays on record somewhere and the refund is a new action that cancels out the effect of the original sale.

> 💡 **Analogy**
> 
> A store issuing a refund rather than erasing the original sale from the register has the original sale still happen and stay on record somewhere. The refund is a new action that cancels out the effect of the original sale without pretending it never happened. A compensating transaction plays that same refund role for a saga step.

![A store issuing a refund rather than erasing the original sale from the register where the original sale still happened and stays on record somewhere and the refund is a new action that cancels out the effect of the original sale](../images/spring-boot-microservices-a-to-z-compensating-transactions/1788417379243-275964509.png)

---

## 4. Core Concepts

A few core ideas define exactly how a compensating transaction behaves.

### 4.1 Opposite Not Erased

A compensating action applies an opposite change rather than erasing history.

### 4.2 Idempotent By Design

Compensations must be safe to run even if triggered more than once.

### 4.3 Some Actions Cannot Be Undone

Some steps such as sending an email cannot be truly undone only followed up.

![Core compensation ideas including a compensating action applies an opposite change rather than erasing history compensations must be safe to run even if triggered more than once and some steps such as sending an email cannot be truly undone only followed up](../images/spring-boot-microservices-a-to-z-compensating-transactions/1788417379842-440673413.png)

---

## 5. How It Works

A later unrelated failure triggers a compensating action that reverses the effect of an earlier already committed step.

1. A step debits a wallet and commits that change successfully
2. A later step in the same saga fails for an unrelated reason
3. The saga triggers the compensating action registered for the wallet step
4. The compensating action credits the wallet back restoring the original balance

![Step debiting a wallet and committing that change successfully a later step in the same saga failing for an unrelated reason the saga triggering the compensating action registered for the wallet step and the compensating action crediting the wallet back restoring the original balance](../images/spring-boot-microservices-a-to-z-compensating-transactions/1788417380448-461274177.png)

---

## 6. Architecture & Components

Compensation logic lives alongside the original action it reverses and must be tested with the same rigor.

- A compensating action paired with every forward step in a saga
- Idempotency keys ensuring repeated compensation triggers stay safe
- Special handling for steps that cannot be technically undone
- Logging that records every compensation triggered and its outcome

| Compensation Design Choice | Tradeoff |
|---|---|
| Writing a compensating action that assumes it will only ever run once | Breaks data when a retry or duplicate trigger runs it a second time |
| Writing every compensating action to be idempotent instead | Keeps data correct no matter how many times the compensation fires |

---

## 7. Setup & Configuration

Writing an idempotent refund compensation needs only a check confirming the refund was not already applied before running it.

**java**

```java
public void refundWallet(String orderId, BigDecimal amount) {
    if (walletRepository.refundAlreadyApplied(orderId)) {
        return;
    }
    walletRepository.credit(orderId, amount);
}
```

This exact method checks for a prior refund before applying a new one keeping the compensation safe even if triggered twice.

---

## 8. Basic Implementation

Handling a step that cannot be truly undone needs a follow up action rather than a literal reversal.

**java**

```java
public void compensateEmailSent(String orderId) {
    emailService.sendFollowUp(orderId, "Your order was cancelled after all");
}
```

This exact method cannot undo an already sent email but sends a clarifying follow up as the best available compensation.

---

## 9. Advanced Concepts

Choosing single run compensation versus idempotent compensation changes whether data stays correct under retries.

### 9.1 Single Run Compensation

Writing a compensating action that assumes it will only ever run once breaks data when a retry or duplicate trigger runs it a second time.

### 9.2 Idempotent Compensation

Writing every compensating action to be idempotent instead keeps data correct no matter how many times the compensation fires.

![Writing a compensating action that assumes it will only ever run once breaking data when a retry or duplicate trigger runs it a second time compared to writing every compensating action to be idempotent instead which keeps data correct no matter how many times the compensation fires](../images/spring-boot-microservices-a-to-z-compensating-transactions/1788417381043-940474863.png)

---

## 10. Practical / Real-World Usage

A failed shipping step shows exactly how multiple compensations work together to fully unwind a saga.

- A shipping step fails after an order already reserved inventory and charged payment
- The saga runs a refund compensation and an inventory release compensation
- Both compensations succeed and the customer sees a clear cancelled order
- No stranded charge or reserved stock is left behind after the failure

![Shipping step failing after an order already reserved inventory and charged payment the saga running a refund compensation and an inventory release compensation and both compensations succeeding and the customer seeing a clear cancelled order](../images/spring-boot-microservices-a-to-z-compensating-transactions/1788417381675-366444094.png)

---

## 11. Error Handling & Troubleshooting

Most compensation issues trace back to a non idempotent action a missing check or an action that cannot truly be reversed.

| Problem | Likely Cause | Fix |
|---|---|---|
| A refund is applied twice for the same order | The compensation lacks a check for whether it already ran | Add an idempotency check before applying the compensation |
| A compensation itself fails and leaves data inconsistent | The compensating action was never tested for failure scenarios | Test compensation logic with the same rigor as the forward action |
| An email cannot be unsent after a compensation triggers | The step was treated as reversible when it was not | Design a realistic follow up action for non reversible steps |
| Compensation triggers but nothing visibly changes | The compensating action targets the wrong record or field | Verify the compensation targets exactly what the forward step changed |

> **Note**
> 
> A compensating transaction only restores consistency reliably when it is designed to be safely idempotent from the start.

---

## 12. Testing Performance & Security

### Testing

Verify every compensating action produces the correct result even when triggered more than once in a row.

### Performance

Compensating actions add overhead only when a saga fails keeping the successful path unaffected.

### Security

Log every compensation triggered since these actions reverse real changes and deserve the same audit trail as the original.

---

## 13. Best Practices

- Design every compensating action to be safely idempotent
- Test compensation logic as rigorously as the forward action
- Plan realistic follow up actions for non reversible steps
- Log every triggered compensation for auditability
- Verify each compensation targets exactly what its forward step changed

### Key Takeaway

1. A compensating transaction reverses the effect of a committed step
2. It applies an opposite change rather than erasing history
3. Idempotent design keeps compensation safe under retries
4. The next topic covers the transactional outbox pattern for reliable events

