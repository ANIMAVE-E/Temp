# Offset Management

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-offset-management

*Offset management broadens the idea of an offset marking a read position into how that position is stored reset and manually moved through a seek operation.*

![Offset marks read position with offset management broadening the view to storage reset and seek together](../images/spring-boot-microservices-a-to-z-offset-management/1788154955371-955004245.png)

---

## 1. What is Offset Management?

Offset management is the full set of concerns around exactly how a consumer's read position is stored reset and manually moved.

Offsets are stored durably in an internal Kafka topic rather than anywhere external.

A reset policy decides where a consumer starts reading when no committed offset yet exists for it.

> 💡 **Definition**
> 
> Offset management is the combined set of mechanisms controlling where offsets are stored what happens when none exist yet and how a position can be moved manually through a seek.

---

## 2. Why Offset Management Matters

Losing track of a read position would force a consumer to guess where to resume risking either reprocessing or skipping records.

Durable offset storage combined with a sensible reset policy keeps that resumption reliable even across restarts.

### What Offset Management Provides

- Durable storage of a consumer's read position
- A configurable reset policy for when no offset exists yet
- Seek operations for manually moving the read position
- Reliable resumption across restarts without reprocessing or skipping

---

## 3. Analogy: A Bookmark Inside A Very Long Book

Picture a bookmark inside a very long book where moving it manually lets a reader jump around the book and deciding where to start covers what happens if it ever goes missing.

> 💡 **Analogy**
> 
> A bookmark inside a very long book normally just tracks the current page. Moving it manually lets a reader jump around the book deliberately and deciding where to start if it ever goes missing avoids losing their place entirely. Offset management plays that exact same tracking and recovery role.

![A bookmark inside a very long book with moving it manually to jump around the book and deciding where to start if it ever goes missing](../images/spring-boot-microservices-a-to-z-offset-management/1788154955936-766750622.png)

---

## 4. Core Concepts

A few core ideas define exactly how offset management behaves.

### 4.1 Offsets Stored In An Internal Kafka Topic

Committed offsets are stored durably inside an internal Kafka topic rather than any external database.

### 4.2 Reset Policy Decides The Starting Point When Missing

A reset policy decides exactly where a consumer begins reading when it has no prior committed offset.

### 4.3 Seek Operations Move The Position Manually

Seek operations let application code move a consumer's read position to a specific offset deliberately.

![Core offset management ideas including offsets stored in an internal kafka topic reset policy deciding the starting point when missing and seek operations moving the position manually](../images/spring-boot-microservices-a-to-z-offset-management/1788154956486-181062355.png)

---

## 5. How It Works

A consumer's committed offset survives a restart letting it resume from exactly the right position.

1. A consumer finishes processing a record
2. Its offset is committed to the internal offsets topic
3. On restart the consumer reads its last committed offset
4. Processing resumes from exactly that position

![Consumer finishing processing a record with offset committed to the internal offsets topic and on restart consumer reading its last committed offset with processing resuming from exactly that position](../images/spring-boot-microservices-a-to-z-offset-management/1788154957053-991552245.png)

---

## 6. Architecture & Components

Offset management ties together storage reset policy and manual seek capability.

- Internal offsets topic as the durable storage location itself
- Reset policy as the starting point rule for missing offsets
- Seek API as the manual override mechanism
- Group coordinator as what tracks committed offsets per group

| Reset Policy | Behavior |
|---|---|
| Earliest | Starts from the very beginning when no offset exists |
| Latest | Starts only from new incoming records |

---

## 7. Setup & Configuration

The reset policy is configured alongside the standard consumer settings.

**yaml**

```yaml
spring: kafka: consumer: group-id: inventory-service-group auto-offset-reset: earliest
```

This exact configuration opts into the earliest reset policy so a brand new consumer group reads from the very beginning.

---

## 8. Basic Implementation

A seek can be issued explicitly through a ConsumerSeekAware callback for advanced control.

**java**

```java
public class RewindableListener implements ConsumerSeekAware { @Override public void onPartitionsAssigned(Map<TopicPartition, Long> assignments, ConsumerSeekCallback callback) { assignments.forEach((partition, offset) -> callback.seekToBeginning(partition.topic(), partition.partition())); }
}
```

This exact callback seeks every newly assigned partition back to its very beginning on assignment.

---

## 9. Advanced Concepts

Choosing a reset policy depends entirely on whether missing older records is acceptable for a given consumer.

### 9.1 Earliest Reset Policy

The earliest reset policy starts from the very beginning when no offset exists ensuring no historical record is skipped.

### 9.2 Latest Reset Policy

The latest reset policy instead starts only from new incoming records ignoring anything published before the consumer first connected.

![Earliest reset policy starting from the very beginning when no offset exists compared to latest reset policy instead starting only from new incoming records](../images/spring-boot-microservices-a-to-z-offset-management/1788154957622-245014659.png)

---

## 10. Practical / Real-World Usage

The inventory service restarting after a deploy shows exactly why durable offset tracking matters.

- The inventory service restarts after a deploy
- It reads its last committed offset automatically
- No order event is ever reprocessed or skipped
- Deploys become safe without any special handling in application code

![Inventory service restarted after a deploy reading its last committed offset automatically with no order event ever reprocessed or skipped](../images/spring-boot-microservices-a-to-z-offset-management/1788154958169-824788816.png)

---

## 11. Error Handling & Troubleshooting

Most offset related issues trace back to a misconfigured reset policy or an unexpected manual seek.

| Problem | Likely Cause | Fix |
|---|---|---|
| A brand new consumer group skips existing records | The default latest reset policy | Switch to the earliest reset policy if historical records are needed |
| Records appear reprocessed after a restart | A commit lagging behind actual processing before a crash | Review commit timing relative to processing completion |
| A consumer unexpectedly jumps position | An unintended seek call in application code | Audit any ConsumerSeekAware usage for correctness |
| Offset lookups fail entirely for a group | The internal offsets topic itself is misconfigured or unavailable | Verify the internal offsets topic exists and is healthy |

> **Note**
> 
> The earliest and latest reset policies only apply when no committed offset exists yet for a group.

---

## 12. Testing Performance & Security

### Testing

Verify that a restarted consumer resumes from exactly its last committed offset without gaps or duplicates.

### Performance

Offset commit frequency directly trades off between throughput and how much reprocessing a crash could cause.

### Security

The internal offsets topic relies on the exact same broker authentication elsewhere in this module.

---

## 13. Best Practices

- Choose a reset policy deliberately rather than relying on the default
- Avoid manual seek calls unless a specific replay scenario truly needs them
- Monitor consumer lag as a signal of offset health
- Keep commit timing aligned with actual processing completion
- Document why a non default reset policy was chosen for a given consumer

### Key Takeaway

1. Offset management covers storage reset policy and manual seek together
2. Offsets are stored durably in an internal Kafka topic
3. A reset policy decides the starting point only when no offset exists yet
4. Seek operations allow deliberate manual control of a consumer's read position

