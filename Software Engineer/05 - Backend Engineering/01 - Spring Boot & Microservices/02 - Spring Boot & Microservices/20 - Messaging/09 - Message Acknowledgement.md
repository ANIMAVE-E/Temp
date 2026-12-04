# Message Acknowledgement

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-message-acknowledgement

*Message acknowledgement is the explicit confirmation signal already referenced repeatedly throughout this module that a consumer sends back to the broker once processing succeeds.*

![A consumer finishing processing with an acknowledgement sent back to the broker which considers it safe to remove](../images/spring-boot-microservices-a-to-z-message-acknowledgement/1788112820936-724574760.png)

---

## 1. What is Message Acknowledgement?

Message acknowledgement is the explicit signal a consumer sends back to the broker confirming a message was successfully processed.

This was already referenced repeatedly in both the producer and consumer topics earlier in this module and now gets its own dedicated deep dive.

Whether a broker considers a message safely delivered as soon as it hands it off or only after receiving explicit confirmation is a genuine design choice with real consequences.

This mechanism directly determines the delivery guarantee explored fully in the message delivery topic right after this one.

> 💡 **Definition**
> 
> Message acknowledgement is the explicit confirmation a consumer sends back to the broker signaling successful processing of a message.

---

## 2. Why Message Acknowledgement Matters

A broker needs a reliable way to know whether a message was handled or needs to be redelivered.

Without deliberate acknowledgement a consumer crash could either lose a message entirely or leave it stuck unnecessarily.

### What Message Acknowledgement Provides

- A reliable signal the broker can act on for redelivery decisions
- Protection against message loss when a consumer crashes mid processing
- A negative acknowledgment path for explicit failure signaling
- The mechanism directly determining the delivery guarantee covered in the next topic

---

## 3. Analogy: Signature Required Delivery

Think of manual acknowledgement like a courier requiring a signature before marking a package delivered versus auto acknowledgement being like a courier simply leaving the package at the door and considering it delivered regardless of whether anyone is home to receive it.

> 💡 **Analogy**
> 
> Leaving a package at the door risks it being lost or stolen with the courier already having marked it as successfully delivered. Requiring an actual signature only confirms delivery once someone receives it. Message acknowledgement plays that exact same confirming role for a message.

![A courier delivering a package either requiring a signature for manual confirmation or leaving it at the door considered delivered regardless](../images/spring-boot-microservices-a-to-z-message-acknowledgement/1788112821502-927155381.png)

---

## 4. Core Concepts

A few core ideas define the different styles of acknowledgement.

### 4.1 Auto Acknowledgment Is Risky

Auto acknowledgment confirms a message as soon as it is handed to the consumer regardless of whether processing succeeds afterward.

### 4.2 Manual Acknowledgment Is Safer

Manual acknowledgment confirms a message only after the consumer's business logic finishes successfully.

### 4.3 Negative Acknowledgment For Failure

A negative acknowledgment explicitly signals failure enabling the retry and dead letter queue patterns covered later in this module.

![Core acknowledgement ideas including auto acknowledgment being risky manual acknowledgment being safer and negative acknowledgment for explicit failure](../images/spring-boot-microservices-a-to-z-message-acknowledgement/1788112822069-319764259.png)

---

## 5. How It Works

A consumer's business logic outcome determines exactly which kind of acknowledgement gets sent back.

1. A consumer receives a message
2. Its business logic runs first before any acknowledgment decision is made
3. A successful outcome sends a positive acknowledgment
4. A failed outcome sends a negative acknowledgment instead

![A consumer receiving a message with business logic running first then sending a positive acknowledgment on success or a negative acknowledgment on failure](../images/spring-boot-microservices-a-to-z-message-acknowledgement/1788112822634-530028609.png)

---

## 6. Architecture & Components

Acknowledgement is the mechanism connecting producer consumer and broker into a reliable exchange.

- The broker as what receives and acts on acknowledgment signals
- Consumer as what sends the acknowledgment after processing
- Message delivery covered in the next topic as the guarantee this mechanism shapes
- Retry and dead letter queue covered later in this module as what happens after a negative acknowledgment

| Acknowledgment Style | Risk |
|---|---|
| Auto acknowledgment | Message lost if consumer crashes mid processing |
| Manual acknowledgment | Message only confirmed after genuine success |

---

## 7. Setup & Configuration

Manual acknowledgment is typically configured explicitly on the consumer rather than relying on the automatic default.

**yaml**

```yaml
listener: ack-mode: manual
```

This configuration switches the consumer to manual acknowledgment mode requiring explicit confirmation rather than trusting the risky automatic default.

---

## 8. Basic Implementation

A consumer explicitly acknowledges only after its business logic succeeds.

**java**

```java
public void onOrderPlaced(OrderPlacedMessage message, Acknowledgment ack) { inventoryService.reserveStock(message.getOrderId()); ack.acknowledge();
}
```

This mirrors the exact same manual acknowledgment pattern already shown in the consumer topic earlier in this module ensuring the broker only removes the message once stock is reserved.

---

## 9. Advanced Concepts

The auto acknowledgment risk becomes concrete once a consumer crashes.

### 9.1 The Crash Mid Processing Scenario

Under auto acknowledgment a consumer that crashes mid processing has already had its message marked as delivered leaving that work permanently lost.

### 9.2 Manual Acknowledgment Prevents This

Manual acknowledgment means an unacknowledged message from a crashed consumer gets redelivered rather than silently lost.

![Auto acknowledging the instant a message is handed off with a consumer crashing mid processing and the message already considered delivered being lost](../images/spring-boot-microservices-a-to-z-message-acknowledgement/1788112823184-214676962.png)

---

## 10. Practical / Real-World Usage

An inventory service processing an order message shows exactly why manual acknowledgment protects against data loss.

- The inventory service processes an incoming order message
- A manual acknowledgment is sent only after the stock update completes
- A crash before that acknowledgment means the broker redelivers the message
- No stock reservation is ever silently lost due to a mid processing crash

![The inventory service processing an order message with manual acknowledgment sent only after stock updates and a crash before that meaning the broker redelivers it](../images/spring-boot-microservices-a-to-z-message-acknowledgement/1788112823750-601626416.png)

---

## 11. Error Handling & Troubleshooting

Most acknowledgement related problems come from acknowledging too early or never acknowledging at all.

| Problem | Likely Cause | Fix |
|---|---|---|
| A message is lost after a consumer crashes | Auto acknowledgment confirmed it before processing finished | Switch to manual acknowledgment as shown in the setup section |
| The same message keeps being redelivered indefinitely | The consumer never sends an acknowledgment even on success | Verify acknowledge is called after successful processing as shown in the basic implementation |
| A failed message still gets acknowledged | A positive acknowledgment was sent regardless of outcome | Send a negative acknowledgment on failure as covered in the core concepts section |
| Acknowledgment happens before business logic completes | The acknowledge call was placed too early in the method | Move the acknowledgment to after business logic finishes |

> **Note**
> 
> Prefer manual acknowledgment for anything where losing a message matters. Auto acknowledgment trades safety for simplicity in a way that can silently lose work.

---

## 12. Testing Performance & Security

### Testing

Deliberately simulate a consumer crash before acknowledgment to verify the broker redelivers the message.

### Performance

Manual acknowledgment adds a small round trip compared to auto acknowledgment but this is usually negligible against the safety it provides.

### Security

Acknowledgment signals themselves need the same broker level authentication elsewhere in this module.

---

## 13. Best Practices

- Prefer manual acknowledgment over the risky automatic default
- Only acknowledge after business logic succeeds
- Send a negative acknowledgment explicitly on failure rather than staying silent
- Test crash scenarios deliberately to confirm redelivery works
- Understand acknowledgment as the mechanism shaping the delivery guarantee covered next

### Key Takeaway

1. Message acknowledgement confirms successful processing back to the broker
2. Auto acknowledgment risks losing a message if the consumer crashes mid processing
3. Manual acknowledgment only confirms once processing succeeds
4. This mechanism directly determines the delivery guarantee covered in the next topic

