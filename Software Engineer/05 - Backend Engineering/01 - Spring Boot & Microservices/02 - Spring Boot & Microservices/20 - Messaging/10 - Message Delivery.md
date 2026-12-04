# Message Delivery

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-message-delivery

*Message delivery synthesizes the acknowledgment styles into three classic delivery guarantee categories each with its own trade off between losing and duplicating a message.*

![The acknowledgement style determining the overall delivery guarantee across three classic categories](../images/spring-boot-microservices-a-to-z-message-delivery/1788112912545-12554364.png)

---

## 1. What is Message Delivery?

Message delivery describes the overall guarantee a messaging system offers about whether a message is ever lost or ever duplicated.

This directly follows from the acknowledgement style since that choice is exactly what determines the resulting guarantee.

The three classic categories are at most once at least once and exactly once each representing a different trade off.

Exactly once is explored fully here and sets up both the duplicate messages and idempotency topics covered later in this module.

> 💡 **Definition**
> 
> Message delivery is the overall guarantee about whether a message can be lost or duplicated categorized as at most once at least once or exactly once.

---

## 2. Why Message Delivery Matters

Different kinds of data tolerate different levels of risk around losing or duplicating a message.

Understanding the three categories lets a team deliberately choose the right guarantee for each specific use case.

### What Understanding Message Delivery Provides

- A clear vocabulary for discussing exactly what happens if something goes wrong
- Awareness of the trade off between potentially losing and potentially duplicating a message
- Clarity on why exactly once is the hardest guarantee to achieve
- The foundation for duplicate messages and idempotency covered later in this module

---

## 3. Analogy: Three Courier Delivery Philosophies

Think of at most once like a courier who does not retry if delivery status is ever unsure at least once like a courier who keeps reattempting until confirmed and exactly once like the theoretical perfect courier system that never duplicates and never loses anything.

> 💡 **Analogy**
> 
> A courier who never retries risks quietly losing a package if the first attempt fails silently. A courier who keeps reattempting until confirmed never loses a package but might occasionally deliver it twice. A perfect courier that always gets it exactly right once is the theoretical ideal hard to build in practice.

![A courier system either not retrying if unsure keeping reattempting until confirmed or the theoretical perfect courier never duplicating or losing](../images/spring-boot-microservices-a-to-z-message-delivery/1788112913098-568914330.png)

---

## 4. Core Concepts

A few core ideas define exactly what each delivery guarantee promises.

### 4.1 At Most Once

At most once already tied to auto acknowledgment can lose a message under failure but never delivers it more than once.

### 4.2 At Least Once

At least once already tied to manual acknowledgment never silently loses a message but can occasionally deliver it more than once.

### 4.3 Exactly Once Is The Hardest

Exactly once is the hardest guarantee to achieve end to end and is often effectively once achieved through at least once combined with idempotency covered later in this module.

![Core delivery guarantee ideas including at most once can lose a message at least once can duplicate and exactly once being the hardest to achieve](../images/spring-boot-microservices-a-to-z-message-delivery/1788112913668-872475541.png)

---

## 5. How It Works

The acknowledgment style directly determines which delivery guarantee results.

1. An acknowledgment style is chosen for a given consumer
2. Auto acknowledgment leads directly to at most once delivery
3. Manual acknowledgment leads directly to at least once delivery
4. Achieving exactly once requires combining at least once with idempotency covered later in this module

![An acknowledgment style chosen with auto acknowledgment leading to at most once and manual acknowledgment leading to at least once](../images/spring-boot-microservices-a-to-z-message-delivery/1788112914251-620033123.png)

---

## 6. Architecture & Components

Message delivery ties directly back to acknowledgement and forward to the remaining reliability topics of this module.

- Message acknowledgement as the mechanism determining the guarantee
- Retry and dead letter queue covered next as what happens when processing fails
- Duplicate messages covered later in this module as the direct consequence of at least once delivery
- Idempotency covered later in this module as the practical way to handle those duplicates safely

| Guarantee | Risk |
|---|---|
| At most once | Can silently lose a message |
| At least once | Can occasionally duplicate a message |
| Exactly once | Hardest to achieve without idempotency covered later |

---

## 7. Setup & Configuration

Manual acknowledgment is the concrete configuration choice that produces at least once delivery.

**yaml**

```yaml
listener: ack-mode: manual
```

This is the exact same configuration already shown in the message acknowledgement topic and is what produces the at least once guarantee described in this topic.

---

## 8. Basic Implementation

A consumer acknowledging only after genuine success is what makes at least once delivery work as intended.

**java**

```java
public void onOrderPlaced(OrderPlacedMessage message, Acknowledgment ack) { inventoryService.reserveStock(message.getOrderId()); ack.acknowledge();
}
```

If this consumer crashes after reserving stock but before acknowledging the broker redelivers the message producing exactly the at least once behavior described in this topic.

---

## 9. Advanced Concepts

The exact mechanism by which at least once produces a genuine duplicate is worth understanding precisely.

### 9.1 Acknowledgment Lost After Genuine Success

If an acknowledgment itself is lost even though processing succeeded the broker under at least once redelivers the message anyway.

### 9.2 The Resulting Duplicate Processing Risk

This introduces a genuine duplicate processing risk which idempotency covered later this module is specifically designed to handle safely.

![An acknowledgment lost even though processing succeeded with the broker redelivering anyway introducing a duplicate processing risk needing idempotency covered later](../images/spring-boot-microservices-a-to-z-message-delivery/1788112914830-591067772.png)

---

## 10. Practical / Real-World Usage

A payment processing message shows exactly why at least once is deliberately chosen over at most once for anything important.

- A payment processing message must never be silently lost
- At least once is chosen deliberately over at most once for this reason
- The system accepts the small risk of a rare duplicate in exchange for never losing a genuine payment event
- Idempotency covered later in this module handles that rare duplicate safely

![A payment processing message with at least once chosen deliberately over at most once since never silently losing a payment event matters most](../images/spring-boot-microservices-a-to-z-message-delivery/1788112915396-921193228.png)

---

## 11. Error Handling & Troubleshooting

Most delivery guarantee related problems come from choosing the wrong guarantee for a given use case.

| Problem | Likely Cause | Fix |
|---|---|---|
| A message is occasionally lost for important data | At most once was used where at least once was needed | Switch to manual acknowledgment for at least once delivery |
| A consumer processes the same message twice | At least once delivery duplicated it as expected | Apply idempotency as covered fully in the later dedicated topic |
| A team assumes exactly once is guaranteed without any extra work | The distinction between true exactly once and effectively once was not understood | Combine at least once with idempotency rather than assuming automatic exactly once |
| Different services in one system use inconsistent delivery guarantees | No deliberate decision was made per use case | Choose a guarantee deliberately for each specific interaction as covered in this topic |

> **Note**
> 
> Genuine exactly once delivery is extremely hard to achieve. In practice most systems combine at least once with idempotency covered later this module to achieve an effectively once outcome.

---

## 12. Testing Performance & Security

### Testing

Deliberately test failure scenarios to confirm a chosen delivery guarantee behaves as expected under a consumer crash.

### Performance

At most once is generally fastest since it skips the round trip of manual acknowledgment.

### Security

A lost or duplicated message can itself become a security or compliance concern for audit sensitive data worth weighing when choosing a guarantee.

---

## 13. Best Practices

- Choose a delivery guarantee deliberately based on how costly loss or duplication would be
- Default to at least once for anything where silent loss is unacceptable
- Pair at least once with idempotency covered later this module rather than assuming true exactly once
- Test crash scenarios explicitly to confirm the chosen guarantee behaves as expected
- Document which guarantee each interaction relies on for future maintainers

### Key Takeaway

1. The acknowledgment style directly determines the resulting delivery guarantee
2. At most once risks losing a message while at least once risks duplicating one
3. True exactly once is hard and often becomes effectively once through idempotency
4. This sets up duplicate messages and idempotency covered as dedicated topics later this module

