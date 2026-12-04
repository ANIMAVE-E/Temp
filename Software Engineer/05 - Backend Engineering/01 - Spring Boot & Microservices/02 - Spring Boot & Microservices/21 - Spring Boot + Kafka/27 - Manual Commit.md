# Manual Commit

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-manual-commit

*Manual commit instead gives back the precise control that auto commit trades away letting an application decide exactly when a processed record's offset is committed.*

![Auto commit trades precision for simplicity with manual commit instead giving back control so the application decides exactly when to commit](../images/spring-boot-microservices-a-to-z-manual-commit/1788155086561-20500464.png)

---

## 1. What is Manual Commit?

Manual commit is a consumer mode where application code explicitly calls a commit method rather than relying on a background timer.

It can be performed synchronously blocking until acknowledged or asynchronously requiring a failure callback.

This gives precise control over exactly what counts as processed before an offset ever advances.

> 💡 **Definition**
> 
> Manual commit is a consumer configuration where application code explicitly triggers each offset commit rather than relying on a background auto commit interval.

---

## 2. Why Manual Commit Matters

Some workloads cannot tolerate the imprecision that auto commit accepts.

Manual commit ensures a record's offset only advances after processing has completed successfully.

### What Manual Commit Provides

- Precise control over exactly when an offset advances
- A choice between synchronous and asynchronous commit calls
- Stronger delivery guarantees than auto commit
- The ability to commit per record or per batch

---

## 3. Analogy: Saving Your Game Yourself

Picture saving your game yourself right after a milestone so nothing is ever lost between saves but you must remember to press save.

> 💡 **Analogy**
> 
> Saving your game yourself right after a milestone means nothing is ever lost between saves. But you must remember to press save or that guarantee falls apart entirely. Manual commit plays that exact same deliberate saving role.

![Saving your game yourself right after a milestone so nothing is ever lost between saves but you must remember to press save](../images/spring-boot-microservices-a-to-z-manual-commit/1788155087120-141503525.png)

---

## 4. Core Concepts

A few core ideas define exactly how manual commit behaves.

### 4.1 Committed Explicitly By Application Code

Every commit call is triggered explicitly by application code rather than a background timer.

### 4.2 Synchronous Or Asynchronous Commit Options

A commit call can either block until acknowledged synchronously or return immediately using an asynchronous callback.

### 4.3 Precise Control Over What Counts As Processed

Manual commit gives precise control over exactly which records are considered fully processed before their offset advances.

![Core manual commit ideas including committed explicitly by application code synchronous or asynchronous commit options and precise control over what counts as processed](../images/spring-boot-microservices-a-to-z-manual-commit/1788155087686-991552694.png)

---

## 5. How It Works

Processing always completes fully before a manual commit call is ever issued.

1. A consumer polls a record
2. The application fully processes it first
3. Commit is called explicitly only after success
4. The offset advances only for truly processed records

![Consumer polling a record with application fully processing it first commit called explicitly only after success and offset advancing only for truly processed records](../images/spring-boot-microservices-a-to-z-manual-commit/1788155088271-336258359.png)

---

## 6. Architecture & Components

Manual commit relies on the exact same underlying internal offsets topic as auto commit.

- AckMode configuration as what enables manual commit mode
- Acknowledgment handle passed into a listener method
- Synchronous commit as the simpler blocking option
- Asynchronous commit as the higher throughput option needing a callback

| Commit Style | Tradeoff |
|---|---|
| Synchronous commit | Simpler but slower throughput since it blocks until acknowledged |
| Asynchronous commit | Faster but needs a failure callback to handle a rejected commit |

---

## 7. Setup & Configuration

Manual commit is enabled by disabling auto commit and choosing an acknowledgment mode.

**yaml**

```yaml
spring: kafka: consumer: group-id: payment-service-group enable-auto-commit: false listener: ack-mode: manual
```

This exact configuration disables auto commit and requires application code to acknowledge every record explicitly.

---

## 8. Basic Implementation

A listener method accepts an Acknowledgment parameter and calls acknowledge only after processing succeeds.

**java**

```java
@KafkaListener(topics = "payment.charges", groupId = "payment-service-group")
public void onChargeEvent(ChargeRequestedMessage message, Acknowledgment ack) { paymentService.chargeCustomer(message.getOrderId()); ack.acknowledge();
}
```

This exact listener only commits a record's offset after the charge itself has succeeded.

---

## 9. Advanced Concepts

Choosing between synchronous and asynchronous commit depends entirely on how much throughput a workload needs.

### 9.1 Synchronous Commit

Synchronous commit blocks until acknowledged which is simpler but gives slower throughput than the asynchronous alternative.

### 9.2 Asynchronous Commit

Asynchronous commit instead is faster but needs a failure callback to handle a rejected commit gracefully.

![Synchronous commit blocking until acknowledged being simpler but slower throughput compared to asynchronous commit instead being faster but needing a failure callback](../images/spring-boot-microservices-a-to-z-manual-commit/1788155088871-805469322.png)

---

## 10. Practical / Real-World Usage

The payment service consuming charge events shows exactly why manual commit matters for sensitive workloads.

- The payment service consumes charge events
- Manual commit happens only after a charge succeeds
- No charge is ever silently skipped or lost
- A failed charge naturally leaves its offset uncommitted for retry

![Payment service consuming charge events with manual commit only after charge succeeds so no charge is ever silently skipped or lost](../images/spring-boot-microservices-a-to-z-manual-commit/1788155089421-347175330.png)

---

## 11. Error Handling & Troubleshooting

Most manual commit related issues trace back to a missing or misplaced acknowledge call.

| Problem | Likely Cause | Fix |
|---|---|---|
| A record is reprocessed repeatedly on every restart | Acknowledge was never called | Verify every success path in the listener calls acknowledge |
| A record is acknowledged before it finishes processing | Acknowledge placed too early in the method | Move the acknowledge call to strictly after processing completes |
| Throughput drops sharply after switching to manual commit | Synchronous commit used where asynchronous would suffice | Switch to asynchronous commit with a proper failure callback |
| Commit failures go unnoticed | An asynchronous callback that silently swallows failures | Log and handle every asynchronous commit failure explicitly |

> **Note**
> 
> Manual commit only delivers its stronger guarantee when acknowledge is called strictly after processing succeeds.

---

## 12. Testing Performance & Security

### Testing

Verify a manual commit listener never advances its offset for a record whose processing failed.

### Performance

Synchronous commit's blocking nature makes it noticeably slower than asynchronous commit under high throughput.

### Security

Manual commit introduces no new security surface beyond the standard offset storage elsewhere in this module.

---

## 13. Best Practices

- Call acknowledge strictly after processing succeeds
- Prefer asynchronous commit for high throughput workloads with a proper callback
- Reserve manual commit for workloads that truly need its stronger guarantee
- Log every commit failure rather than silently ignoring it
- Test crash scenarios explicitly to confirm the expected retry behavior

### Key Takeaway

1. Manual commit gives an application precise control over exactly when an offset advances
2. It can be performed synchronously or asynchronously with different tradeoffs
3. It only delivers its guarantee when acknowledge happens strictly after success
4. It suits workloads where auto commit's imprecision is unacceptable

