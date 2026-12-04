# Retry

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-retry-m22

*RabbitMQ retry here uses its own distinct mechanics based on nack with requeue or dlx based retries rather than the error handler approach Kafka retry used.*

![Kafka retry used an error handler approach with RabbitMq retry here using its own distinct mechanics through nack with requeue or dlx based retries](../images/spring-boot-microservices-a-to-z-retry-m22/1788158609480-572578870.png)

---

## 1. What is Retry in RabbitMQ?

Retry in RabbitMQ means reattempting a failed message's processing either through immediate requeue or a delayed round trip through a dlx.

A basicNack with requeue true sends a message back to its queue immediately for another attempt.

A ttl plus dlx combination instead creates a delayed retry giving a failing dependency time to recover.

> 💡 **Definition**
> 
> Retry in RabbitMQ is the practice of reattempting a failed message's processing either through an immediate nack requeue or a delayed round trip using ttl and a dead letter exchange.

---

## 2. Why Retry Matters

Many processing failures are transient caused by a brief network blip or a temporarily struggling dependency.

RabbitMQ's retry mechanics recover from those transient failures without permanently losing a message.

### What Retry Provides

- Automatic recovery from transient processing failures
- A choice between immediate and delayed retry strategies
- A manually tracked retry count header for bounding attempts
- A clear handoff to a dead letter exchange once retrying is exhausted

---

## 3. Analogy: A Customer Service Call Bounced Back

Picture a customer service call bounced back to the queue end where the caller tries again after waiting their turn once more and is eventually escalated if the issue never gets resolved.

> 💡 **Analogy**
> 
> A customer service call bounced back to the queue end lets the caller try again after waiting their turn once more. It is eventually escalated if the issue never gets resolved after several attempts. RabbitMQ retry follows that exact same pattern.

![A customer service call bounced back to the queue end with caller trying again after waiting their turn once more and eventually escalated if the issue never gets resolved](../images/spring-boot-microservices-a-to-z-retry-m22/1788158610072-559891449.png)

---

## 4. Core Concepts

A few core ideas define exactly how RabbitMQ retry behaves.

### 4.1 Basic Nack With Requeue

A basicNack with requeue true sends a message back immediately for another attempt.

### 4.2 TTL Plus DLX Creates Delayed Retry

A ttl plus dlx combination creates a delayed retry giving a failing dependency time to recover.

### 4.3 Retry Count Tracked Manually

A retry count is tracked manually via a header since RabbitMQ has no built in attempt counter.

![Core RabbitMq retry ideas including basic nack with requeue true sends it back immediately ttl plus dlx creates a delayed retry and retry count tracked manually via a header](../images/spring-boot-microservices-a-to-z-retry-m22/1788158610660-363835723.png)

---

## 5. How It Works

A dedicated retry queue with a ttl introduces the delay before a message dead letters back to the main queue.

1. A listener throws an exception during processing
2. The message is nacked and routed to a retry queue with a ttl
3. After the ttl expires it dead letters back to the main queue
4. A retry count header is incremented on each attempt

![Listener throwing an exception during processing with message nacked and routed to a retry queue with a ttl after the ttl expires it dead letters back to the main queue and retry count header incremented on each attempt](../images/spring-boot-microservices-a-to-z-retry-m22/1788158611277-714758.png)

---

## 6. Architecture & Components

RabbitMQ retry composes several features from earlier in this module.

- Retry queue as the temporary holding area with a ttl
- Dead letter exchange as what routes an expired message back
- x-death header as what RabbitMQ automatically tracks for dead lettering history
- Max retries check as application logic reading the x-death count

| Retry Strategy | Tradeoff |
|---|---|
| Immediate requeue | Retries right away with no delay but can spin tightly against a still failing dependency |
| Delayed retry via ttl and dlx instead | Gives the failing dependency time to recover first |

---

## 7. Setup & Configuration

A retry queue is declared with a message ttl and dead letters back to the original exchange.

**java**

```java
@Bean
public Queue orderRetryQueue() { return QueueBuilder.durable("order.processing.retry.queue").withArgument("x-message-ttl", 5000).withArgument("x-dead-letter-exchange", "order.exchange").withArgument("x-dead-letter-routing-key", "order.created").build();
}
```

This exact bean holds a failed message for five seconds before routing it back to the original processing queue.

---

## 8. Basic Implementation

A listener checks the x-death header to decide whether to retry or dead letter permanently.

**java**

```java
@RabbitListener(queues = "order.processing.queue")
public void onOrderEvent(OrderPlacedMessage message, Channel channel, @Header(AmqpHeaders.DELIVERY_TAG) long tag) throws IOException { try { pricingClient.fetchCurrentPrice(message.getOrderId()); channel.basicAck(tag, false); } catch (Exception e) { channel.basicNack(tag, false, false); }
}
```

This exact listener nacks without requeue on failure routing the message to the configured dlx for a delayed retry.

---

## 9. Advanced Concepts

Choosing between immediate and delayed retry depends on exactly how a downstream dependency behaves under pressure.

### 9.1 Immediate Requeue

Immediate requeue retries right away with no delay but can spin tightly against a still failing dependency.

### 9.2 Delayed Retry Via TTL And DLX

A delayed retry via ttl and dlx instead gives the failing dependency time to recover first.

![Immediate requeue retrying right away with no delay but can spin tightly against a still failing dependency compared to delayed retry via ttl and dlx instead giving the failing dependency time to recover first](../images/spring-boot-microservices-a-to-z-retry-m22/1788158611906-400122313.png)

---

## 10. Practical / Real-World Usage

The inventory service calling a flaky pricing api shows exactly where delayed retry proves valuable.

- The inventory service calls a flaky pricing api
- A delayed retry queue is used with growing wait times
- Most transient failures recover within a few attempts
- Only broken records reach the dead letter exchange

![Inventory service calling a flaky pricing api with delayed retry queue used with growing wait times so most transient failures recover within a few attempts](../images/spring-boot-microservices-a-to-z-retry-m22/1788158612505-802206000.png)

---

## 11. Error Handling & Troubleshooting

Most retry related issues trace back to a missing max retries bound.

| Problem | Likely Cause | Fix |
|---|---|---|
| A permanently broken message retries forever | No max retries check reading the x-death header count | Add explicit logic checking x-death count against a configured maximum |
| Retries happen far too quickly overwhelming a struggling dependency | Immediate requeue used where a delayed retry would help more | Switch to a ttl based delayed retry instead |
| A message never retries at all | basicNack called with requeue false and no dlx configured | Configure a dlx or use requeue true |
| Retry queue accumulates unbounded backlog | The retry ttl set far too long for actual recovery time | Tune the ttl to match realistic dependency recovery time |

> **Note**
> 
> RabbitMQ has no built in max attempts concept unlike Kafka so bounding retries always requires explicit application logic reading the x-death header.

---

## 12. Testing Performance & Security

### Testing

Verify a deliberately failing message's actual retry count and eventual outcome against a controlled failing dependency.

### Performance

Excessive immediate requeue retries against a struggling dependency can worsen its condition rather than helping recovery.

### Security

Retry itself introduces no new security surface beyond the standard queue processing elsewhere in this module.

---

## 13. Best Practices

- Prefer delayed retry over immediate requeue for dependencies sensitive to load
- Always track retry count explicitly via the x-death header
- Always pair retry with a dead letter exchange for exhausted attempts
- Distinguish transient failures from permanent ones before retrying
- Monitor retry queue depth as a signal of dependency health

### Key Takeaway

1. RabbitMQ retry uses nack requeue or a ttl plus dlx combination
2. Delayed retry gives struggling dependencies time to recover
3. Retry count must be tracked manually via the x-death header
4. A dead letter exchange handles what happens once retrying is exhausted

