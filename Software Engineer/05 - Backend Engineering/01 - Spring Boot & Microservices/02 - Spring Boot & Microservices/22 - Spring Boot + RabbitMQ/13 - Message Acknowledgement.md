# Message Acknowledgement

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-message-acknowledgement-m22

*Message acknowledgement confirms a message was handled after a consumer receives it from a broker which only removes it once that confirmation arrives.*

![Consumer receives a message from a broker with acknowledgement confirming it was handled so broker only removes it after confirmation](../images/spring-boot-microservices-a-to-z-message-acknowledgement-m22/1788158003186-222686022.png)

---

## 1. What is Message Acknowledgement?

Message acknowledgement is the signal a consumer sends back to the broker confirming a message was handled.

A positive ack tells the broker processing succeeded while a negative ack tells it processing failed.

Unacknowledged messages are redelivered on consumer disconnect protecting against silent message loss.

> 💡 **Definition**
> 
> Message acknowledgement is the confirmation a consumer sends back to the broker indicating whether a delivered message was processed successfully determining whether the broker removes or redelivers it.

---

## 2. Why Message Acknowledgement Matters

Without acknowledgement a broker would have no reliable way of knowing whether a delivered message was ever processed.

Acknowledgement protects against message loss when a consumer crashes or disconnects mid processing.

### What Message Acknowledgement Provides

- A reliable confirmation signal between consumer and broker
- Automatic redelivery of messages a consumer never confirmed
- A choice between positive and negative acknowledgement
- Protection against silent message loss on a consumer crash

---

## 3. Analogy: A Signature Required On Delivery

Picture a signature required on a delivered package where delivery only counts as complete once signed and an unsigned package stays marked as outstanding.

> 💡 **Analogy**
> 
> A signature required on a delivered package means delivery only counts as complete once signed. An unsigned package stays marked as outstanding until confirmation arrives. Message acknowledgement works the exact same way for RabbitMQ.

![A signature required on a delivered package with delivery only counting as complete once signed and an unsigned package staying marked as outstanding](../images/spring-boot-microservices-a-to-z-message-acknowledgement-m22/1788158003844-611987446.png)

---

## 4. Core Concepts

A few core ideas define exactly how message acknowledgement behaves.

### 4.1 Positive Ack

A positive ack tells the broker processing succeeded letting it safely remove the message.

### 4.2 Negative Ack

A negative ack tells the broker processing failed typically triggering a redelivery or dead letter routing.

### 4.3 Redelivery On Disconnect

Unacknowledged messages are redelivered on consumer disconnect protecting against silent loss.

![Core message acknowledgement ideas including positive ack tells the broker processing succeeded negative ack tells the broker processing failed and unacknowledged messages redelivered on consumer disconnect](../images/spring-boot-microservices-a-to-z-message-acknowledgement-m22/1788158004511-931021130.png)

---

## 5. How It Works

Every delivered message stays in an unacknowledged state until the consumer responds one way or the other.

1. The broker delivers a message to a consumer
2. The message is marked unacknowledged until a response
3. The consumer sends ack or nack after processing
4. The broker removes or redelivers based on that response

![Broker delivering a message to a consumer with message marked unacknowledged until a response consumer sending ack or nack after processing and broker removing or redelivering based on that response](../images/spring-boot-microservices-a-to-z-message-acknowledgement-m22/1788158005130-875054547.png)

---

## 6. Architecture & Components

Message acknowledgement sits directly between consumer processing and the broker's queue state.

- Delivery tag as the unique identifier for a specific delivered message
- Basic.Ack as the AMQP protocol acknowledgement method
- Basic.Nack as the AMQP protocol negative acknowledgement method
- Ack mode configuration controlling manual versus automatic acknowledgement

| Ack Mode | Tradeoff |
|---|---|
| Auto ack mode | Acknowledges immediately on delivery faster but risks loss if processing crashes after |
| Manual ack mode instead | Safer since ack is only sent after genuine success |

---

## 7. Setup & Configuration

Manual acknowledgement is enabled through the listener container factory's ack mode setting.

**yaml**

```yaml
spring: rabbitmq: listener: simple: acknowledge-mode: manual
```

This exact configuration requires the application to explicitly acknowledge every message rather than relying on automatic acknowledgement.

---

## 8. Basic Implementation

A listener method accepts a Channel and delivery tag to acknowledge explicitly.

**java**

```java
@RabbitListener(queues = "payment.charges.queue")
public void onChargeEvent(ChargeRequestedMessage message, Channel channel, @Header(AmqpHeaders.DELIVERY_TAG) long tag) throws IOException { paymentService.chargeCustomer(message.getOrderId()); channel.basicAck(tag, false);
}
```

This exact listener only acknowledges a message after the charge itself has succeeded.

---

## 9. Advanced Concepts

Choosing between auto ack mode and manual ack mode depends on how critical delivery correctness is.

### 9.1 Auto Ack Mode

Auto ack mode acknowledges immediately on delivery which is faster but risks loss if processing crashes after.

### 9.2 Manual Ack Mode

Manual ack mode instead is safer since an ack is only sent after genuine success.

![Auto ack mode acknowledging immediately on delivery being faster but risking loss if processing crashes after compared to manual ack mode instead being safer since ack is only sent after genuine success](../images/spring-boot-microservices-a-to-z-message-acknowledgement-m22/1788158005744-584371759.png)

---

## 10. Practical / Real-World Usage

The payment service using manual acknowledgement shows exactly why this matters for critical workloads.

- The payment service uses manual acknowledgement
- An ack is sent only after the charge succeeds
- A crash mid charge leaves the message for redelivery
- No charge event is ever silently lost

![Payment service using manual acknowledgement with ack sent only after the charge succeeds so a crash mid charge leaves the message for redelivery](../images/spring-boot-microservices-a-to-z-message-acknowledgement-m22/1788158006376-60416279.png)

---

## 11. Error Handling & Troubleshooting

Most acknowledgement related issues trace back to a missing or misplaced ack call.

| Problem | Likely Cause | Fix |
|---|---|---|
| Messages appear stuck as unacknowledged indefinitely | A listener never calls basicAck | Verify every success path calls basicAck explicitly |
| A message is acknowledged before it finishes processing | The ack call was placed too early in the method | Move the ack call to strictly after processing completes |
| Consumer crashes leave unacknowledged messages piling up | No monitoring on unacknowledged message counts | Monitor unacknowledged message metrics as a health signal |
| Duplicate charges after a redelivery | Non idempotent processing logic combined with manual ack mode | Make processing logic idempotent to safely handle redelivery |

> **Note**
> 
> Manual ack mode only delivers its safety guarantee when acknowledgement happens strictly after processing succeeds.

---

## 12. Testing Performance & Security

### Testing

Verify a simulated consumer crash mid processing results in a redelivered message rather than a lost one.

### Performance

Manual acknowledgement adds a small overhead per message compared to auto ack mode but is generally worth it for correctness.

### Security

Message acknowledgement introduces no new security surface beyond the standard consumer access controls.

---

## 13. Best Practices

- Use manual ack mode for anything requiring delivery correctness
- Call basicAck strictly after processing succeeds
- Make processing logic idempotent to safely tolerate redelivery
- Monitor unacknowledged message counts as an early health signal
- Reserve auto ack mode for low stakes workloads

### Key Takeaway

1. Message acknowledgement confirms a message was processed
2. Positive and negative acks tell the broker exactly how to proceed
3. Unacknowledged messages are redelivered protecting against loss on a crash
4. Manual ack mode is safer while auto ack mode is faster

