# Persistent Messages

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-persistent-messages

*Persistent messages protect the actual content too going beyond what durable queue protects which is only the definition giving both together genuine end to end durability.*

![Durable queue protects only the definition with persistent messages protecting the actual content too so both together give genuine end to end durability](../images/spring-boot-microservices-a-to-z-persistent-messages/1788158442870-123383220.png)

---

## 1. What are Persistent Messages?

A persistent message is one whose delivery mode instructs the broker to write it to disk before considering it safely stored.

The delivery mode is set per message not per queue giving producers granular control.

It adds measurable write latency compared to transient messages which stay purely in memory.

> 💡 **Definition**
> 
> A persistent message is a message whose delivery mode is set to persistent instructing the broker to write it to disk before acknowledging safe storage protecting it against a broker crash.

---

## 2. Why Persistent Messages Matter

A durable queue alone protects only the queue's own definition leaving its actual message content vulnerable to loss on a crash.

Persistent messages close that gap giving genuine end to end durability when combined with a durable queue.

### What Persistent Messages Provide

- Disk backed protection for actual message content
- Survival across a broker crash or restart
- Per message control over delivery mode
- The missing half of true durability alongside a durable queue

---

## 3. Analogy: A Filing Cabinet Versus Its Papers

Picture a filing cabinet that survives a fire versus its papers where the cabinet alone surviving means nothing without fireproof folders and both the cabinet and its contents must be protected.

> 💡 **Analogy**
> 
> A filing cabinet that survives a fire versus its papers shows that the cabinet alone surviving means nothing without fireproof folders. Both the cabinet and its contents must be protected together for anything useful to remain. Persistent messages are exactly those fireproof folders.

![A filing cabinet that survives a fire versus its papers with cabinet alone surviving meaning nothing without fireproof folders and both the cabinet and its contents needing protection](../images/spring-boot-microservices-a-to-z-persistent-messages/1788158443475-300947042.png)

---

## 4. Core Concepts

A few core ideas define exactly how persistent messages behave.

### 4.1 Delivery Mode Set Per Message

Delivery mode is set per message not per queue giving producers fine grained control.

### 4.2 Written To Disk Before Safe

A persistent message is written to disk before being considered safely stored by the broker.

### 4.3 Adds Write Latency

Persistent messages add measurable write latency compared to transient messages staying purely in memory.

![Core persistent messages ideas including delivery mode set per message not per queue written to disk before being considered safely stored and adds write latency compared to transient messages](../images/spring-boot-microservices-a-to-z-persistent-messages/1788158444063-495247385.png)

---

## 5. How It Works

The broker writes a persistent message to disk immediately upon arrival before any delivery attempt.

1. A producer sets delivery mode to persistent
2. The broker writes the message to disk on arrival
3. The message survives even if the broker crashes before delivery
4. On restart it is reloaded from disk and redelivered

![Producer setting delivery mode to persistent with broker writing the message to disk on arrival message surviving even if the broker crashes before delivery and on restart being reloaded from disk and redelivered](../images/spring-boot-microservices-a-to-z-persistent-messages/1788158444656-298052370.png)

---

## 6. Architecture & Components

Persistent messages rely on the broker's disk backed storage layer beneath the in memory queue structure.

- Delivery mode header as the per message persistence switch
- Broker disk storage as where persistent content is written
- Durable queue as the companion feature completing full protection
- Message converter as what sets delivery mode during serialization

| Delivery Mode | Tradeoff |
|---|---|
| Transient messages | Live only in memory being faster but lost entirely on a crash |
| Persistent messages | Slower but survive a crash or restart |

---

## 7. Setup & Configuration

Delivery mode is configured on the message properties before publishing.

**java**

```java
MessageProperties properties = MessagePropertiesBuilder.newInstance().setDeliveryMode(MessageDeliveryMode.PERSISTENT).build();
Message message = MessageBuilder.withBody(payload).andProperties(properties).build();
rabbitTemplate.send("payment.exchange", "charge.requested", message);
```

This exact call marks the message persistent ensuring the broker writes it to disk before acknowledging it as stored.

---

## 8. Basic Implementation

RabbitTemplate's default message converter can be configured to mark every message persistent automatically.

**java**

```java
rabbitTemplate.convertAndSend("payment.exchange", "charge.requested", chargeRequestedMessage, messagePostProcessor -> { messagePostProcessor.getMessageProperties().setDeliveryMode(MessageDeliveryMode.PERSISTENT); return messagePostProcessor;
});
```

This exact call uses a message post processor to explicitly set persistent delivery mode on every published message.

---

## 9. Advanced Concepts

Choosing transient versus persistent delivery mode depends entirely on how critical a given message is.

### 9.1 Transient Messages

Transient messages live only in memory being faster but lost entirely on a crash.

### 9.2 Persistent Messages

Persistent messages instead are slower but survive a crash or restart reliably.

![Transient messages living only in memory being faster but lost entirely on a crash compared to persistent messages instead being slower but surviving a crash or restart](../images/spring-boot-microservices-a-to-z-persistent-messages/1788158445261-812987552.png)

---

## 10. Practical / Real-World Usage

Payment charge messages needing to never be lost shows exactly why persistent messages matter for critical workloads.

- Payment charge messages must never be lost
- They are marked persistent and sent to a durable queue
- They survive any broker crash until successfully processed
- The combination gives full end to end durability for the payment flow

![Payment charge messages must never be lost marked persistent and sent to a durable queue so they survive any broker crash until successfully processed](../images/spring-boot-microservices-a-to-z-persistent-messages/1788158445822-680611395.png)

---

## 11. Error Handling & Troubleshooting

Most persistent message related issues trace back to a delivery mode that was never set.

| Problem | Likely Cause | Fix |
|---|---|---|
| Messages lost after a broker crash despite a durable queue | Delivery mode was never set to persistent on the message | Explicitly set persistent delivery mode on every critical message |
| Publishing throughput drops noticeably | Every message marked persistent even for low stakes traffic | Reserve persistent delivery mode for critical messages |
| A persistent message still gets lost on a non durable queue | The queue itself was declared transient | Ensure the target queue is also declared durable |
| Inconsistent delivery mode across producers | No shared convention for which message types are marked persistent | Document and enforce a consistent persistence policy across producers |

> **Note**
> 
> Persistent messages only deliver their protection when paired with a durable queue neither alone is sufficient.

---

## 12. Testing Performance & Security

### Testing

Verify a persistent message on a durable queue survives a simulated broker crash.

### Performance

Persistent messages' disk write overhead makes them noticeably slower than transient messages so reserve them for critical traffic.

### Security

Persistent messages introduce no new security surface beyond the standard broker access controls.

---

## 13. Best Practices

- Mark only critical messages as persistent
- Always pair persistent messages with a durable queue
- Document a consistent persistence policy across every producer
- Accept the throughput tradeoff deliberately rather than marking everything persistent by default
- Test crash recovery explicitly for anything relying on persistence

### Key Takeaway

1. Persistent messages are written to disk before being considered safely stored
2. They add write latency compared to transient messages
3. They only deliver true protection when paired with a durable queue
4. Reserve persistence for critical message traffic

