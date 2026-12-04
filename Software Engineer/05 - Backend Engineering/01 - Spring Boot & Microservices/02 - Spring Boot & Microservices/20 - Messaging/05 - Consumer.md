# Consumer

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-consumer

*A consumer is the service that receives a message from the broker processes it and acknowledges receipt so the broker knows the message was handled.*

![A message waiting at the broker with a consumer receiving and processing it then acknowledging receipt back to the broker](../images/spring-boot-microservices-a-to-z-consumer/1788112400433-877060945.png)

---

## 1. What is a Consumer?

A consumer is the receiving side of a messaging exchange responsible for receiving a message from the broker and processing it.

It plays a similar receiving role to EventListener from the previous module though a consumer receives across a genuine network boundary rather than staying in process.

A consumer's work is not complete until it acknowledges receipt back to the broker which is explored fully in the dedicated acknowledgement topic later in this module.

Multiple independent consumers can potentially consume from the exact same source depending on whether that source is a queue or a topic covered as the next two topics.

> 💡 **Definition**
> 
> A consumer is the receiving side of a messaging exchange receiving a message from the broker processing it and acknowledging that receipt.

---

## 2. Why Consumers Matter

A message sitting in the broker accomplishes nothing until something receives and processes it.

A consumer is exactly that concrete receiving mechanism turning a waiting message into an actual reaction.

### What A Consumer Provides

- The actual receiving and processing side of every message
- Deserialization turning raw bytes back into a usable object
- Acknowledgment letting the broker know a message was handled
- Independence to process messages at its own pace rather than the producer's pace

---

## 3. Analogy: Checking Your Own Mailbox

Think of a consumer like a person checking their own mailbox at their own pace and opening letters when ready rather than someone reading over their shoulder the instant a letter is dropped in.

> 💡 **Analogy**
> 
> A producer simply drops the letter in the mailbox and moves on. The recipient checks that mailbox on their own schedule opening each letter whenever they are ready to. A consumer plays that exact same independently paced receiving role.

![A person checking their own mailbox at their own pace opening letters when ready](../images/spring-boot-microservices-a-to-z-consumer/1788112400999-404026076.png)

---

## 4. Core Concepts

A few core ideas define exactly what a consumer's responsibility covers.

### 4.1 Deserializes The Message

A consumer first deserializes the raw bytes of a message back into a usable object.

### 4.2 Processes Its Own Business Logic

A consumer then runs whatever business logic it is responsible for in reaction to that message.

### 4.3 Acknowledges Receipt

A consumer finally acknowledges receipt back to the broker which is explored in full detail in a later dedicated topic.

![Core consumer ideas including deserializes the message processes its own business logic and acknowledges receipt covered later this module](../images/spring-boot-microservices-a-to-z-consumer/1788112401566-235435812.png)

---

## 5. How It Works

A typical consumer flow moves from raw bytes to acknowledged completion.

1. A consumer receives a message from the broker
2. That message is deserialized into a usable object
3. The consumer's own business logic processes it
4. An acknowledgment is sent back once processing succeeds

![A consumer receiving a message deserialized into a usable object processed by business logic with an acknowledgment sent back on success](../images/spring-boot-microservices-a-to-z-consumer/1788112402150-135516104.png)

---

## 6. Architecture & Components

A consumer sits at the exact receiving end of everything covered throughout this module.

- The message as what a consumer receives
- The broker as where a consumer receives every message from
- Producer as the sending counterpart to a consumer
- Message acknowledgement covered later in this module as the completion signal a consumer sends

| Role | Responsibility |
|---|---|
| Producer | Builds and sends a message |
| Consumer | Receives processes and acknowledges that message |

---

## 7. Setup & Configuration

A consumer typically subscribes to a specific destination on the broker.

**java**

```java
@Service
public class InventoryMessageConsumer { // subscription mechanics vary by broker and are covered in this module's later topics
}
```

This class represents the receiving side of an exchange with the concrete subscription details covered as this module progresses into specific broker topics.

---

## 8. Basic Implementation

A consumer method reacts to a specific message by processing it and then acknowledging.

**java**

```java
public void onOrderPlaced(OrderPlacedMessage message, Acknowledgment ack) { inventoryService.reserveStock(message.getOrderId()); ack.acknowledge();
}
```

This method processes the message's business logic and only acknowledges once that processing succeeds.

---

## 9. Advanced Concepts

Whether a consumer actively fetches messages or waits to be handed them has a real behavioral difference.

### 9.1 Pull Model

In a pull model a consumer actively polls the broker for new messages controlling its own pace.

### 9.2 Push Model

In a push model the broker delivers a message to a registered consumer as soon as it becomes ready.

![A pull model with the consumer polling the broker controlling its own pace compared to a push model where the broker delivers as soon as ready](../images/spring-boot-microservices-a-to-z-consumer/1788112402715-424219900.png)

---

## 10. Practical / Real-World Usage

An inventory service acting as a consumer shows exactly this receiving and acknowledging flow in action.

- The inventory service acts as a consumer for order related messages
- It receives the OrderPlacedMessage
- It updates stock as its own business logic reaction
- It acknowledges receipt only once that stock update succeeds

![The inventory service acting as a consumer receiving the OrderPlacedMessage updating stock and then acknowledging receipt](../images/spring-boot-microservices-a-to-z-consumer/1788112403266-473565604.png)

---

## 11. Error Handling & Troubleshooting

Most consumer related problems come from missing acknowledgment or deserialization mismatches.

| Problem | Likely Cause | Fix |
|---|---|---|
| The same message keeps getting redelivered | The consumer never acknowledges receipt after successful processing | Always acknowledge as shown in the basic implementation once processing succeeds |
| Deserialization fails immediately on receipt | The consumer's expected format does not match what the producer sent | Align serialization format as covered later in this module |
| A consumer processes messages faster than it can keep up | The pull model was not paced deliberately for the workload | Tune the consumer's polling rate for its actual processing capacity |
| A message is acknowledged before processing finishes | Acknowledgment was sent too early in the method | Acknowledge only after business logic succeeds as shown earlier |

> **Note**
> 
> Always acknowledge a message only after processing succeeds. Acknowledging too early risks losing a message if processing later fails.

---

## 12. Testing Performance & Security

### Testing

Verify a consumer correctly deserializes processes and acknowledges a message under both successful and failing conditions.

### Performance

A consumer's own processing speed directly determines how quickly it can keep up with messages arriving from a producer.

### Security

A consumer needs proper authentication to the broker to prevent unauthorized services from reading messages meant for it.

---

## 13. Best Practices

- Always acknowledge a message only once processing succeeds
- Handle deserialization failures explicitly rather than letting them crash silently
- Choose pull or push based on the specific broker and workload characteristics
- Keep a consumer's business logic focused on exactly what it is responsible for
- Secure a consumer's connection to the broker with proper authentication

### Key Takeaway

1. A consumer receives a message from the broker and processes it
2. Acknowledgment lets the broker know a message was handled
3. Pull and push models differ in whether the consumer or the broker controls the pace
4. It forms the receiving half of the exchange the producer started

