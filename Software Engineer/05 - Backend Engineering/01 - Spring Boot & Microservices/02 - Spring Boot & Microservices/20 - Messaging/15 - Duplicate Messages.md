# Duplicate Messages

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-duplicate-messages

*Duplicate messages are the direct expected consequence of at least once delivery where the same logical message gets delivered and processed more than once.*

![At least once delivery chosen deliberately with duplicates an accepted trade off rather than a bug handled at the consumer layer](../images/spring-boot-microservices-a-to-z-duplicate-messages/1788113475169-509917088.png)

---

## 1. What are Duplicate Messages?

A duplicate message is the exact same logical message delivered and processed more than once by a consumer.

This is the direct consequence already flagged repeatedly in the message delivery and retry topics earlier in this module of deliberately choosing at least once delivery.

It typically happens either because an acknowledgment is lost or delayed or because a retry fires for what was only a transient blip rather than a genuine processing failure.

This is not a bug to be fixed at the messaging layer but an accepted trade off that must be planned for which idempotency covered in the very next topic directly addresses.

> 💡 **Definition**
> 
> A duplicate message is the same logical message delivered and processed more than once an expected consequence of at least once delivery rather than a bug.

---

## 2. Why Duplicate Messages Matter

A consumer that assumes every message arrives exactly once can silently perform an action twice such as reserving stock or charging a payment redundantly.

Understanding exactly why duplicates happen is the first step toward planning for them deliberately rather than being surprised by them in production.

### What Understanding Duplicate Messages Provides

- Clarity on why at least once delivery cannot promise exactly once behavior alone
- Recognition that duplicates are expected rather than an unusual edge case
- Awareness that the real fix belongs at the consumer layer not the messaging layer
- The direct motivation for idempotency covered as the very next topic

---

## 3. Analogy: A Dead Confirmation Scanner

Think of a duplicate message like a courier delivering a package and knocking successfully but their confirmation scanner having a dead battery so dispatch never learns it arrived and sends it out again leaving the recipient with two copies of the same package through no individual mistake.

> 💡 **Analogy**
> 
> The delivery itself succeeded but the confirmation loop failed independently of that success. Dispatch has no way to know the difference between a genuine failure and a confirmation gap so it reasonably resends. Duplicate messages arise from that exact same kind of gap in the acknowledgment loop.

![A courier delivering a package successfully but the confirmation scanner having a dead battery causing dispatch to resend leaving two copies](../images/spring-boot-microservices-a-to-z-duplicate-messages/1788113475766-249664924.png)

---

## 4. Core Concepts

A few core ideas define exactly why duplicates happen.

### 4.1 Lost Or Delayed Acknowledgment

An acknowledgment lost or delayed in transit leaves the broker unaware that processing succeeded triggering an unnecessary redelivery.

### 4.2 Retry On A Transient Blip

A retry can fire for what was only a brief transient network blip rather than a genuine processing failure producing a duplicate delivery.

### 4.3 Not A Bug But An Expected Trade Off

Duplicates are an accepted trade off of at least once delivery rather than something to eliminate entirely at the messaging layer.

![Core duplicate message ideas including lost or delayed acknowledgment triggering redelivery retry on a transient blip and not a bug but an expected trade off](../images/spring-boot-microservices-a-to-z-duplicate-messages/1788113476331-599093454.png)

---

## 5. How It Works

A duplicate arises from a genuine gap between successful processing and the broker learning about it.

1. A consumer processes a message successfully
2. Its acknowledgment is lost somewhere in transit
3. The broker never learns that processing succeeded
4. The broker redelivers the exact same message believing it was never handled

![A consumer processing a message successfully with the acknowledgment lost in transit so the broker never learns it succeeded and redelivers the same message](../images/spring-boot-microservices-a-to-z-duplicate-messages/1788113476916-720055833.png)

---

## 6. Architecture & Components

Duplicate messages sit at the exact intersection of acknowledgment delivery and retry.

- Message acknowledgement whose loss directly causes redelivery
- At least once delivery as the guarantee accepting this trade off deliberately
- Retry as another mechanism that can produce a duplicate
- Idempotency covered in the very next topic as the actual solution at the consumer layer

| Layer | Role In Handling Duplicates |
|---|---|
| Messaging layer | Cannot reliably prevent duplicates under at least once |
| Consumer layer covered next | Where duplicates are handled safely |

---

## 7. Setup & Configuration

No configuration exists to eliminate duplicates entirely since they are an inherent property of the delivery guarantee.

**yaml**

```yaml
listener: ack-mode: manual
retry: max-attempts: 5
```

This exact same configuration producing at least once delivery is precisely what makes duplicates possible and expected rather than something this configuration can prevent.

---

## 8. Basic Implementation

A naive consumer assuming exactly once delivery is exactly the kind of code duplicates break.

**java**

```java
public void onOrderPlaced(OrderPlacedMessage message, Acknowledgment ack) { inventoryService.reserveStock(message.getOrderId()); ack.acknowledge();
}
```

If this exact method runs twice for the same order due to a duplicate stock could be reserved twice which idempotency covered in the next topic is specifically designed to prevent.

---

## 9. Advanced Concepts

Attempting to solve duplicates purely at the messaging layer runs into a fundamental limitation.

### 9.1 Why Prevention At The Messaging Layer Fails

Trying to prevent duplicates entirely at the messaging layer is generally not reliably achievable since the broker cannot distinguish a genuine failure from a lost acknowledgment.

### 9.2 The Real Solution Is At The Consumer Layer

Handling duplicates safely at the consumer layer instead is exactly what idempotency covered in the very next topic accomplishes.

![Trying to prevent duplicates entirely at the messaging layer not being reliably achievable compared to handling them safely at the consumer layer through idempotency covered next](../images/spring-boot-microservices-a-to-z-duplicate-messages/1788113477495-674221343.png)

---

## 10. Practical / Real-World Usage

An inventory reservation message shows exactly how a genuine network blip can produce an entirely accidental duplicate.

- An inventory reservation message is processed successfully
- The acknowledgment is lost due to a brief network blip
- The broker redelivers the exact same message believing it failed
- The consumer processes it a second time unless it is designed to handle this

![An inventory reservation message processed with the acknowledgment lost due to a network blip causing the same message to be redelivered and reprocessed](../images/spring-boot-microservices-a-to-z-duplicate-messages/1788113478061-775954583.png)

---

## 11. Error Handling & Troubleshooting

Most duplicate message related problems come from a consumer that was never designed to expect them.

| Problem | Likely Cause | Fix |
|---|---|---|
| An action appears to happen twice for one logical event | A duplicate message was processed without any duplicate handling | Apply idempotency as covered fully in the next topic |
| A team treats every duplicate as a genuine bug to hunt down | The expected nature of duplicates under at least once was not understood | Recognize duplicates as an accepted trade off rather than an anomaly |
| Duplicate rate increases noticeably during a network issue | Lost acknowledgments during that network issue triggered extra redeliveries | This is expected behavior under at least once delivery |
| A consumer crashes when processing the same message twice | The consumer was never designed to tolerate a repeated message | Design the consumer to be idempotent as covered in the very next topic |

> **Note**
> 
> Duplicate messages are an expected consequence of at least once delivery not a bug to eliminate. Design every consumer to tolerate them rather than assuming exactly once delivery.

---

## 12. Testing Performance & Security

### Testing

Deliberately deliver the same message twice in a test scenario to verify a consumer handles it safely rather than assuming it cannot happen.

### Performance

Occasional duplicate processing adds a small amount of redundant work which is a reasonable trade off for the reliability at least once delivery provides.

### Security

A duplicated action such as a payment charge could become a genuine security or financial concern without proper handling in the next topic.

---

## 13. Best Practices

- Accept duplicates as an expected trade off of at least once delivery
- Never assume a consumer will only ever see a message exactly once
- Design every consumer to tolerate reprocessing the same message safely
- Test deliberately with a repeated message rather than only the happy path
- Move directly to idempotency covered next as the actual solution

### Key Takeaway

1. Duplicate messages are the expected consequence of at least once delivery
2. They arise from lost acknowledgments or retries on transient blips
3. They are not a bug to be fixed at the messaging layer
4. Idempotency covered in the very next topic is the real solution at the consumer layer

