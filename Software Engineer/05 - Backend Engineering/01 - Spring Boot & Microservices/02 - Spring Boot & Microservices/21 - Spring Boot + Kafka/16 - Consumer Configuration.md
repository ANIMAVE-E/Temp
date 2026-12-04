# Consumer Configuration

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-consumer-configuration

*Consumer configuration deliberately tunes the poll mechanics in the Kafka consumer topic through settings that govern liveness offset behavior and fetch batching.*

![Kafka consumer mechanics with deliberate tuning knobs explored here explaining two distinct liveness mechanisms clearly](../images/spring-boot-microservices-a-to-z-consumer-configuration/1788154001246-292663941.png)

---

## 1. What is Consumer Configuration?

Consumer configuration is the deliberate tuning counterpart to the poll mechanics in the Kafka consumer topic.

Auto offset reset already briefly touched on in the offset topic determines what happens when no committed offset exists yet for a consumer.

Session timeout and heartbeat interval are distinct from max poll interval since session timeout tracks a lightweight background heartbeat while poll interval tracks actual processing liveness.

Fetch min bytes and fetch max wait mirror the batching on the producer side but on the read side instead.

> 💡 **Definition**
> 
> Consumer configuration deliberately tunes offset reset behavior two distinct liveness mechanisms and fetch batching for the poll mechanics.

---

## 2. Why Consumer Configuration Matters

Understanding exactly how session timeout differs from max poll interval avoids confusing two different liveness mechanisms.

Choosing auto offset reset deliberately determines whether a new consumer group starts from historical data or only new incoming records.

### What Understanding Consumer Configuration Provides

- Clarity on the genuine distinction between session timeout and max poll interval
- Control over exactly how a new consumer group starts reading
- Throughput tuning on the read side mirroring the batching on the producer side
- A deliberate framework for tuning consumer behavior per use case

---

## 3. Analogy: A Quick Wave Versus Finishing The Stack

Continuing the reader checking the shelf think of session timeout like a quick wave every few minutes just to show they are still present separate from finishing their current stack of pages which max poll interval tracks instead.

> 💡 **Analogy**
> 
> A reader giving a quick wave shows they have not walked away entirely even while still working through a long stack of pages. Finishing that stack is a separate concern from simply proving they are still present. Session timeout and max poll interval play those exact same two distinct roles.

![A reader giving a quick wave every few minutes to show presence separate from finishing their current stack of pages](../images/spring-boot-microservices-a-to-z-consumer-configuration/1788154001842-625200331.png)

---

## 4. Core Concepts

A few core settings define exactly how a consumer can be tuned.

### 4.1 Auto Offset Reset

Auto offset reset determines whether a consumer with no committed offset starts from the earliest retained history or only the latest new records.

### 4.2 Session Timeout Versus Max Poll Interval

Session timeout tracks a lightweight background heartbeat while max poll interval separately tracks whether actual processing work is progressing.

### 4.3 Fetch Settings Batch On The Read Side

Fetch min bytes and fetch max wait mirror the batching on the producer side letting a consumer wait briefly for more data before returning a batch.

![Core consumer configuration ideas including auto offset reset handling no committed offset session timeout versus max poll interval and fetch settings batching on the read side](../images/spring-boot-microservices-a-to-z-consumer-configuration/1788154002411-13666858.png)

---

## 5. How It Works

Two entirely separate mechanisms both need to stay satisfied for a consumer to remain considered alive.

1. A background heartbeat thread runs separately from the actual processing loop
2. Session timeout tracks that heartbeat specifically
3. Max poll interval separately tracks whether actual processing is progressing
4. Both must stay satisfied for the consumer to remain considered alive

![A background heartbeat thread tracked by session timeout with max poll interval separately tracking actual processing and both needing to stay satisfied](../images/spring-boot-microservices-a-to-z-consumer-configuration/1788154002992-416616772.png)

---

## 6. Architecture & Components

Consumer configuration directly extends the poll loop and offset mechanics earlier in this module.

- Offset as what auto offset reset governs when none exists yet
- Max poll interval from the Kafka consumer topic as the distinct processing liveness mechanism
- The coordination layer from Kafka architecture tracking both liveness signals
- Batching on the producer side mirrored here on the consumer read side

| Setting | Tracks |
|---|---|
| Session timeout | Lightweight background heartbeat liveness |
| Max poll interval | Actual processing progress liveness |

---

## 7. Setup & Configuration

Both liveness mechanisms and offset reset behavior are configured directly through consumer properties.

**yaml**

```yaml
spring: kafka: consumer: auto-offset-reset: earliest properties: session.timeout.ms: 10000 heartbeat.interval.ms: 3000 fetch.min.bytes: 1024 fetch.max.wait.ms: 500
```

This configures a new consumer to start from the earliest retained history alongside a reasonably tight session timeout and modest fetch batching.

---

## 8. Basic Implementation

Application code interacts with the consumer exactly the same way regardless of these tuning settings underneath.

**java**

```java
@GroupListener(topic = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This method behaves identically in code regardless of the offset reset and liveness tuning configured above with those settings entirely governing behavior at startup and under processing load.

---

## 9. Advanced Concepts

Session timeout and max poll interval detect different failure modes.

### 9.1 Session Timeout Detects A Crashed Or Hung Process

Session timeout tracks background heartbeats specifically detecting a crashed or hung consumer process.

### 9.2 Max Poll Interval Detects Slow Processing

Max poll interval instead detects a consumer that is alive but stuck processing a single batch for too long.

![Session timeout about background heartbeats detecting a crashed process compared to max poll interval about actual processing work detecting a consumer stuck too long](../images/spring-boot-microservices-a-to-z-consumer-configuration/1788154003573-36571309.png)

---

## 10. Practical / Real-World Usage

A new consumer group shows exactly how auto offset reset determines its actual starting behavior.

- A new consumer group has no committed offset yet
- Auto offset reset is set to earliest
- It processes the entire retained history from the very start
- A different group set to latest instead would only see new records from that point forward

![A new consumer group with no committed offset and auto offset reset set to earliest processing the entire retained history from the start](../images/spring-boot-microservices-a-to-z-consumer-configuration/1788154004141-878519835.png)

---

## 11. Error Handling & Troubleshooting

Most consumer configuration related problems come from confusing the two liveness mechanisms or a mismatched offset reset.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer is rebalanced away despite still being reachable | Max poll interval was exceeded due to slow processing not a crash | Reduce batch size or increase max poll interval as needed |
| A crashed consumer is not detected quickly | Session timeout was configured too generously | Reduce session timeout for faster detection of a dead consumer |
| A new consumer group skips historical data unexpectedly | Auto offset reset was set to latest rather than earliest | Set auto offset reset to earliest if replaying history is needed |
| Fetch latency feels higher than expected | Fetch min bytes is set too high for the actual data rate | Reduce fetch min bytes or fetch max wait for lower latency |

> **Note**
> 
> Session timeout and max poll interval detect two different failure modes. Confusing them can lead to tuning the wrong setting for a given problem.

---

## 12. Testing Performance & Security

### Testing

Test both a crashed consumer and a slow one to verify each liveness mechanism detects its own specific failure mode correctly.

### Performance

Fetch batching on the read side reduces the number of network round trips at the cost of a small deliberate wait for more data to accumulate.

### Security

Consumer configuration itself carries no direct security implication though the same authentication considerations elsewhere in this module still apply.

---

## 13. Best Practices

- Choose auto offset reset deliberately based on whether historical replay matters
- Tune session timeout and max poll interval separately for their distinct purposes
- Configure fetch batching appropriately for the actual data rate
- Test both crash and slow processing scenarios explicitly rather than assuming one setting covers both
- Document why specific liveness values were chosen for future maintainers

### Key Takeaway

1. Consumer configuration deliberately tunes the poll mechanics in the Kafka consumer topic
2. Auto offset reset governs where a consumer with no committed offset starts
3. Session timeout and max poll interval detect two different failure modes
4. Fetch settings batch on the read side mirroring the batching on the producer side

