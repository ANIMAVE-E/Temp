# Prefetch

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-prefetch

*Prefetch limits how many unacked messages can be in flight preventing unbounded delivery from ever overwhelming a slow consumer since the broker stops pushing once the limit is reached.*

![Unbounded delivery could overwhelm a slow consumer with prefetch limiting how many unacked messages in flight so broker stops pushing once the limit is reached](../images/spring-boot-microservices-a-to-z-prefetch/1788158279564-308308304.png)

---

## 1. What is Prefetch?

Prefetch is a per consumer limit on how many unacknowledged messages the broker will have in flight at once.

It counts unacknowledged messages not total throughput over time.

A low prefetch value gives even distribution across consumers while a high value favors raw throughput over fairness.

> 💡 **Definition**
> 
> Prefetch is a consumer configured limit on the number of unacknowledged messages the broker will deliver before pausing further delivery until an acknowledgement frees up a slot.

---

## 2. Why Prefetch Matters

Without a prefetch limit a broker could flood a slow consumer with far more messages than it can process at once.

Tuning prefetch lets a team balance fairness across multiple consumers against raw per consumer throughput.

### What Prefetch Provides

- A cap on unacknowledged messages per consumer
- Protection against overwhelming a slow consumer
- A lever for balancing fairness against raw throughput
- Backpressure that naturally shapes delivery to actual processing capacity

---

## 3. Analogy: A Waiter Limiting Orders

Picture a waiter only taking three orders at a time where the kitchen never gets flooded beyond what it can handle and new orders wait until a previous one is served.

> 💡 **Analogy**
> 
> A waiter only taking three orders at a time ensures the kitchen never gets flooded beyond what it can handle. New orders wait until a previous one is served rather than piling up chaotically. Prefetch limits message delivery the exact same way.

![A waiter only taking three orders at a time with kitchen never getting flooded beyond what it can handle and new orders waiting until a previous one is served](../images/spring-boot-microservices-a-to-z-prefetch/1788158280302-950558139.png)

---

## 4. Core Concepts

A few core ideas define exactly how prefetch behaves.

### 4.1 Counts Unacknowledged Messages

Prefetch counts unacknowledged messages not total throughput over time.

### 4.2 Low Prefetch Gives Even Distribution

A low prefetch value gives even distribution across consumers since each one only holds a small batch at once.

### 4.3 High Prefetch Favors Throughput

A high prefetch value favors raw throughput over fairness by letting one consumer hold many messages at once.

![Core prefetch ideas including counts unacknowledged messages not total throughput low prefetch gives even distribution across consumers and high prefetch favors raw throughput over fairness](../images/spring-boot-microservices-a-to-z-prefetch/1788158281355-292850610.png)

---

## 5. How It Works

Delivery pauses and resumes automatically as acknowledgements free up prefetch slots.

1. A consumer declares its prefetch limit
2. The broker tracks unacknowledged deliveries per consumer
3. Delivery pauses once the limit is reached
4. Delivery resumes as acknowledgement arrives freeing slots

![Consumer declaring its prefetch limit with broker tracking unacknowledged deliveries per consumer delivery pausing once the limit is reached and delivery resuming as acknowledgement arrives freeing slots](../images/spring-boot-microservices-a-to-z-prefetch/1788158282299-208238667.png)

---

## 6. Architecture & Components

Prefetch ties directly into the acknowledgement mechanics elsewhere in this module.

- Basic.Qos as the AMQP protocol method setting the prefetch value
- Listener container as what applies the configured prefetch per consumer
- Unacknowledged delivery count as what the broker tracks against the limit
- Acknowledgement as what frees up prefetch slots

| Prefetch Value | Tradeoff |
|---|---|
| Prefetch of one | Processes strictly one at a time being maximally fair but lower raw throughput |
| Higher prefetch instead | Better throughput but risks uneven distribution across consumers |

---

## 7. Setup & Configuration

Prefetch is set through the listener container factory's configuration.

**yaml**

```yaml
spring: rabbitmq: listener: simple: prefetch: 1 acknowledge-mode: manual
```

This exact configuration limits this consumer to a single unacknowledged message at a time.

---

## 8. Basic Implementation

No listener code changes are needed since prefetch is purely a container level setting.

**java**

```java
@RabbitListener(queues = "image.processing.queue")
public void onImageJob(ImageProcessingMessage message, Channel channel, @Header(AmqpHeaders.DELIVERY_TAG) long tag) throws IOException { imageProcessor.process(message); channel.basicAck(tag, false);
}
```

This exact listener automatically respects whatever prefetch limit is configured for its container.

---

## 9. Advanced Concepts

Choosing a prefetch value shapes exactly how fairness and throughput trade off against each other.

### 9.1 Prefetch Of One

A prefetch of one processes strictly one message at a time being maximally fair but giving lower raw throughput.

### 9.2 Higher Prefetch

Higher prefetch instead gives better throughput but risks uneven distribution across consumers.

![Prefetch of one processing strictly one at a time being maximally fair but lower raw throughput compared to higher prefetch instead giving better throughput but risking uneven distribution](../images/spring-boot-microservices-a-to-z-prefetch/1788158283000-837506969.png)

---

## 10. Practical / Real-World Usage

A slow image processing consumer setting prefetch to one shows exactly why this tuning matters.

- The slow image processing consumer sets prefetch to one
- It is never overwhelmed by a burst of incoming jobs
- Other idle consumers pick up the remaining backlog
- Work distributes fairly rather than piling up on the slowest instance

![Slow image processing consumer setting prefetch to one never overwhelmed by a burst of incoming jobs with other idle consumers picking up the remaining backlog](../images/spring-boot-microservices-a-to-z-prefetch/1788158283901-471696211.png)

---

## 11. Error Handling & Troubleshooting

Most prefetch related issues trace back to a mismatch between the configured value and actual processing time.

| Problem | Likely Cause | Fix |
|---|---|---|
| One consumer gets overwhelmed while others sit idle | A prefetch value set too high for a slow consumer | Lower the prefetch value for that consumer |
| Throughput lower than expected despite scaling consumers | A prefetch value set too low limiting overall parallel work | Increase prefetch where fairness is less critical than raw throughput |
| Delivery stalls entirely despite messages waiting | Unacknowledged messages stuck due to a missing ack call | Verify every listener path eventually acknowledges its messages |
| Uneven memory usage across consumer instances | A very high prefetch value holding too many messages in memory | Reduce prefetch to bound per consumer memory usage |

> **Note**
> 
> Prefetch only limits unacknowledged messages it never limits how many messages a consumer can process over time.

---

## 12. Testing Performance & Security

### Testing

Verify actual message distribution across multiple consumers under a range of prefetch values.

### Performance

Prefetch tuning is one of the most impactful levers for balancing throughput against fairness in a RabbitMQ workload.

### Security

Prefetch introduces no new security surface beyond the standard consumer access controls.

---

## 13. Best Practices

- Set prefetch based on actual processing time per message not an arbitrary default
- Use a low prefetch for slow or unpredictable processing workloads
- Use a higher prefetch for fast lightweight processing needing raw throughput
- Monitor unacknowledged message counts per consumer to validate tuning
- Reassess prefetch whenever processing time characteristics change

### Key Takeaway

1. Prefetch caps unacknowledged messages per consumer
2. A low value favors fairness while a high value favors raw throughput
3. Delivery automatically pauses and resumes as acknowledgements free up slots
4. Correct tuning depends on a consumer's actual processing characteristics

