# Idempotency

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-idempotency

*Idempotency is the actual solution to duplicate messages making an operation produce the exact same result no matter how many times it is applied.*

![A duplicate message arriving again handled safely by an idempotent operation producing an identical end state either way](../images/spring-boot-microservices-a-to-z-idempotency/1788113564629-127610809.png)

---

## 1. What is Idempotency?

Idempotency means an operation produces the exact same end result whether it runs once or many times for the same input.

This is the actual solution already promised in the previous topic to the duplicate messages that at least once delivery inherently produces.

Achieving it typically means tracking processed message ids designing the operation itself to naturally tolerate repetition or using a database unique constraint to reject a duplicate atomically.

Together at least once delivery plus idempotency is exactly what produces the effectively once outcome already introduced in the message delivery topic.

> 💡 **Definition**
> 
> Idempotency means an operation produces the exact same result whether applied once or many times letting a system safely tolerate the duplicate messages that at least once delivery produces.

---

## 2. Why Idempotency Matters

Duplicate messages are an accepted expected reality under at least once delivery rather than something the messaging layer can eliminate.

Idempotency is what lets a consumer tolerate that reality safely without any risk of a duplicate side effect.

### What Idempotency Provides

- Safety against the duplicate messages inherent to at least once delivery
- A concrete practical solution rather than a theoretical hope of avoiding duplicates entirely
- Several concrete techniques ranging from a seen set to database constraints
- The exact mechanism that turns at least once delivery into an effectively once outcome

---

## 3. Analogy: A Processed Ledger For Tracking Numbers

Think of idempotency like stamping a processed ledger entry the moment mail with a specific tracking number is opened so if that exact same tracking number shows up again as a duplicate you check the ledger see it was already handled and simply set it aside without redoing the work.

> 💡 **Analogy**
> 
> A courier redelivering the same package due to a lost confirmation is expected. A processed ledger checked before acting on it means the second copy is recognized and set aside rather than causing the work to happen twice. Idempotency plays that exact same protective ledger role for a message.

![Mail with a tracking number opened and stamped in a processed ledger so the same tracking number seen again is checked and simply set aside](../images/spring-boot-microservices-a-to-z-idempotency/1788113565214-679639113.png)

---

## 4. Core Concepts

A few concrete techniques cover most real world idempotency implementations.

### 4.1 Tracking Processed Message Ids

Maintaining a seen set or table keyed by the message id lets a consumer check before processing and skip anything already handled.

### 4.2 Naturally Idempotent Operation Design

Designing the operation itself to be naturally idempotent avoids needing any separate tracking mechanism at all.

### 4.3 Database Unique Constraint

A unique constraint on a message id column lets the database itself atomically reject a duplicate insert without any application level tracking.

![Core idempotency ideas including tracking processed message ids naturally idempotent operation design and database unique constraint approach](../images/spring-boot-microservices-a-to-z-idempotency/1788113565779-485785835.png)

---

## 5. How It Works

A seen set check before processing is the most common concrete implementation of idempotency.

1. A message arrives carrying its own unique id
2. A seen set or table is checked first for that id
3. If already seen processing is skipped entirely
4. If not seen before it is processed normally and the id is recorded

![A message arriving with its own id with a seen set checked first skipping already seen ids and processing and recording ones not seen before](../images/spring-boot-microservices-a-to-z-idempotency/1788113566351-177762745.png)

---

## 6. Architecture & Components

Idempotency closes the loop opened by the message delivery and duplicate messages topics earlier in this module.

- Duplicate messages as the exact problem this topic solves
- At least once delivery which idempotency combines with to reach effectively once
- The message id from the message headers as the natural key for tracking
- A database table or unique constraint as the common concrete implementation

| Operation Example | Idempotent |
|---|---|
| Set balance to a specific value | Yes same result every time |
| Add an amount to the current balance | No each repetition changes the result |

---

## 7. Setup & Configuration

A dedicated table tracks which message ids have been processed.

**sql**

```sql
CREATE TABLE processed_messages ( message_id VARCHAR(64) PRIMARY KEY
);
```

The primary key constraint as a database unique constraint approach ensures the database itself rejects an attempt to insert the same message id twice.

---

## 8. Basic Implementation

A consumer checks the seen table before processing and records the id only after genuine success.

**java**

```java
public void onOrderPlaced(OrderPlacedMessage message, Acknowledgment ack) { if (processedMessageRepository.exists(message.getId())) { ack.acknowledge(); return; } inventoryService.reserveStock(message.getOrderId()); processedMessageRepository.save(message.getId()); ack.acknowledge();
}
```

This checks the seen set first skipping any message id already recorded before reserving stock a second unnecessary time.

---

## 9. Advanced Concepts

Choosing an operation design that is naturally idempotent avoids needing any separate tracking mechanism at all.

### 9.1 Set Balance To X Is Idempotent

Setting a balance to a specific absolute value produces the exact same end result whether applied once or several times.

### 9.2 Add X To Balance Is Not Idempotent

Adding an amount to the current balance instead produces a different result every single time it repeats making it unsafe under duplicate delivery.

![Set balance to X being idempotent with the same result every time compared to add X to balance not being idempotent since each repetition changes the result](../images/spring-boot-microservices-a-to-z-idempotency/1788113566914-726546157.png)

---

## 10. Practical / Real-World Usage

A duplicate inventory reservation message shows idempotency preventing exactly the double reservation risk already flagged in the previous topic.

- A duplicate inventory reservation message arrives due to a lost acknowledgment
- Its message id is found already present in the processed table
- The second reservation attempt is skipped safely
- Stock ends up reserved exactly once regardless of how many times the message was delivered

![A duplicate inventory reservation message with its message id already found in the processed table so the second reservation is skipped safely](../images/spring-boot-microservices-a-to-z-idempotency/1788113567474-538983716.png)

---

## 11. Error Handling & Troubleshooting

Most idempotency related problems come from a missing check or an operation that was never designed to tolerate repetition.

| Problem | Likely Cause | Fix |
|---|---|---|
| An action still happens twice despite idempotency being intended | The seen check was never implemented for that specific consumer | Add a seen check as shown in the basic implementation |
| A race condition lets two duplicate messages both pass the seen check | The check and the record step were not atomic together | Use a database unique constraint for an atomic guarantee |
| An operation is inherently unsafe to repeat | It was designed as add rather than set as covered in the advanced section | Redesign the operation to be naturally idempotent where possible |
| The processed table grows without bound over time | No retention or cleanup policy exists for old processed message ids | Apply a reasonable retention policy for entries no longer needed |

> **Note**
> 
> A seen check and the actual recording of that id must happen atomically together. A race condition between the two can let a duplicate slip through despite idempotency being intended.

---

## 12. Testing Performance & Security

### Testing

Deliberately deliver the exact same message twice in a test scenario to verify the end result is identical either way.

### Performance

A seen check adds a small lookup cost per message but this is generally negligible compared to the safety it provides.

### Security

Idempotency is especially critical for financial operations where a duplicate charge as an example could have genuine real world consequences.

---

## 13. Best Practices

- Design operations to be naturally idempotent wherever possible
- Use a database unique constraint for an atomic seen check and record together
- Never assume a message will only ever be delivered exactly once
- Apply a reasonable retention policy for a growing processed message table
- Prioritize idempotency for financially or otherwise consequential operations

### Key Takeaway

1. Idempotency makes an operation produce the same result regardless of repetition
2. It is the actual concrete solution to the duplicate messages
3. Common techniques include a seen set naturally idempotent design and database constraints
4. At least once delivery combined with idempotency produces an effectively once outcome

