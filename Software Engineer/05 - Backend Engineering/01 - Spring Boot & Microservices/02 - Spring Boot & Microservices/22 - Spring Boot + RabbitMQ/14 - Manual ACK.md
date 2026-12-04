# Manual ACK

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-manual-ack

*Manual ack goes deeper into explicit control beyond what message acknowledgement introduced as a concept letting application code decide exactly when to confirm.*

![Message acknowledgement introduced the concept with manual ack going deeper into explicit control so application code decides exactly when to confirm](../images/spring-boot-microservices-a-to-z-manual-ack/1788158078300-492399319.png)

---

## 1. What is Manual ACK?

Manual ack is the explicit basicAck call application code issues confirming a specific delivered message.

A delivery tag identifies exactly which message is being confirmed.

A multiple flag can acknowledge a batch of prior undelivered messages at once rather than confirming each individually.

> 💡 **Definition**
> 
> Manual ack is the explicit basicAck call an application issues identifying a specific delivery tag and optionally batching acknowledgement across every prior undelivered message using a multiple flag.

---

## 2. Why Manual ACK Matters

Explicit control over exactly when acknowledgement happens is essential for anything requiring processing correctness.

Understanding the multiple flag also unlocks meaningful efficiency gains for high throughput batch style processing.

### What Manual ACK Provides

- Precise control over exactly when a message is confirmed processed
- A delivery tag based identification of specific messages
- Batch acknowledgement through the multiple flag
- A foundation for correctness sensitive processing workflows

---

## 3. Analogy: A Quality Inspector Signing Off Units

Picture a quality inspector signing off each unit individually where the inspector checks the work before stamping approved and nothing is approved until the inspector acts explicitly.

> 💡 **Analogy**
> 
> A quality inspector signing off each unit individually checks the work before stamping approved. Nothing is approved until the inspector acts explicitly rather than automatically. Manual ack requires that exact same explicit confirmation step.

![A quality inspector signing off each unit individually with inspector checking the work before stamping approved and nothing approved until the inspector acts explicitly](../images/spring-boot-microservices-a-to-z-manual-ack/1788158078909-399217214.png)

---

## 4. Core Concepts

A few core ideas define exactly how manual ack behaves.

### 4.1 Delivery Tag Identifies The Message

A delivery tag identifies exactly which message is being acknowledged on a given channel.

### 4.2 Multiple Flag Batches Acknowledgement

A multiple flag can acknowledge a batch of prior undelivered messages at once for efficiency.

### 4.3 Channel Stays Open Until Acked

A channel stays open until every pending ack is sent before it can safely close.

![Core manual ack ideas including delivery tag identifies exactly which message multiple flag can acknowledge a batch at once and channel stays open until every pending ack is sent](../images/spring-boot-microservices-a-to-z-manual-ack/1788158079492-767501695.png)

---

## 5. How It Works

Every listener chooses explicitly between calling basicAck on success or basicNack on failure.

1. A listener receives a message with its delivery tag
2. Application code executes its full processing logic
3. On success basicAck is called explicitly with the tag
4. On failure basicNack is called with a requeue decision

![Listener receiving a message with its delivery tag with application code executing its full processing logic on success basic ack called explicitly with the tag and on failure basic nack called with a requeue decision](../images/spring-boot-microservices-a-to-z-manual-ack/1788158080178-305381051.png)

---

## 6. Architecture & Components

Manual ack relies directly on the underlying AMQP protocol methods rather than any Spring specific abstraction alone.

- Channel as what issues basicAck and basicNack calls
- Delivery tag as the AMQP header identifying a specific delivery
- Multiple flag as what enables batch acknowledgement
- Requeue flag as what basicNack uses to decide on redelivery

| Acknowledgement Style | Tradeoff |
|---|---|
| Acking one message at a time | The plain default with simple per message confirmation overhead |
| Multiple flag true instead | Acknowledges every prior undelivered message at once for efficiency |

---

## 7. Setup & Configuration

Manual ack mode must be enabled at the listener container factory level before any explicit ack call takes effect.

**yaml**

```yaml
spring: rabbitmq: listener: simple: acknowledge-mode: manual prefetch: 10
```

This exact configuration pairs manual acknowledgement with a prefetch of ten enabling efficient batch acknowledgement.

---

## 8. Basic Implementation

The multiple flag lets a batch processor acknowledge every message up through the current one in a single call.

**java**

```java
@RabbitListener(queues = "inventory.updates.queue")
public void onBatchLastMessage(InventoryUpdateMessage message, Channel channel, @Header(AmqpHeaders.DELIVERY_TAG) long tag) throws IOException { inventoryService.applyBatch(); channel.basicAck(tag, true);
}
```

This exact call acknowledges the current message and every prior undelivered message on the channel at once by passing true as the multiple flag.

---

## 9. Advanced Concepts

Choosing between individual and batch acknowledgement depends on how throughput sensitive a workload is.

### 9.1 Individual Acknowledgement

Acking one message at a time is the plain default with simple per message confirmation overhead.

### 9.2 Batch Acknowledgement

A multiple flag true instead acknowledges every prior undelivered message at once significantly reducing acknowledgement traffic.

![Acking one message at a time being the plain default with simple per message confirmation overhead compared to multiple flag true instead acknowledging every prior undelivered message at once](../images/spring-boot-microservices-a-to-z-manual-ack/1788158080845-649932643.png)

---

## 10. Practical / Real-World Usage

The inventory service processing batches of ten shows exactly how batch acknowledgement pays off.

- The inventory service processes batches of ten
- A single multiple ack is sent after the whole batch succeeds
- Far less acknowledgement traffic than per message acks accumulates
- Any failure mid batch can still nack the entire pending group

![Inventory service processing batches of ten with single multiple ack sent after the whole batch succeeds so far less acknowledgement traffic than per message acks](../images/spring-boot-microservices-a-to-z-manual-ack/1788158081442-558736253.png)

---

## 11. Error Handling & Troubleshooting

Most manual ack related issues trace back to a mismatched delivery tag or an unintended multiple flag.

| Problem | Likely Cause | Fix |
|---|---|---|
| An ack call throws an unknown delivery tag error | The tag no longer belongs to the current channel session | Ensure the delivery tag used matches the exact channel it arrived on |
| Far more messages acknowledged than intended | The multiple flag was set to true unintentionally | Set the multiple flag to false for individual message acknowledgement |
| Messages pile up as unacknowledged despite processing completing | A missing basicAck call somewhere in the success path | Verify every success path explicitly calls basicAck |
| Requeued messages loop endlessly | basicNack always requeuing without a max retry bound | Pair manual nack with a dead letter exchange for exhausted attempts |

> **Note**
> 
> The multiple flag should be used carefully since setting it incorrectly can acknowledge messages that were never processed.

---

## 12. Testing Performance & Security

### Testing

Verify a batch acknowledgement call confirms exactly the messages intended and none beyond that.

### Performance

Batch acknowledgement through the multiple flag meaningfully reduces protocol overhead under high throughput workloads.

### Security

Manual ack introduces no new security surface beyond the standard consumer access controls.

---

## 13. Best Practices

- Use batch acknowledgement deliberately for high throughput workloads
- Set the multiple flag to false unless batch semantics are intended
- Always pair manual nack with a dead letter exchange for exhausted retries
- Verify every code path including error handling eventually acks or nacks
- Monitor unacknowledged message counts as a health signal

### Key Takeaway

1. Manual ack gives explicit control through basicAck and delivery tag
2. A multiple flag enables efficient batch acknowledgement
3. Individual acknowledgement is simpler while batch acknowledgement is more efficient
4. Careless multiple flag usage can acknowledge unprocessed messages

