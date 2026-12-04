# Event Replay

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-event-replay

*Event replay reads events that were already stored on a topic again from an earlier point instead of only ever moving forward.*

![A consumer resetting its offset on a Kafka topic and reprocessing old events to rebuild its state](../images/spring-boot-microservices-a-to-z-event-replay/1788432053342-788490124.png)

---

## 1. What is Event Replay?

Event replay is the act of reading a range of previously stored events again by moving a consumer back to an earlier offset.

Kafka retains events for a configured window rather than deleting them the instant a consumer reads them.

That retained history is exactly what makes replay possible in the first place.

> 💡 **Definition**
> 
> Event replay is the act of reading previously stored events again by moving a consumer back to an earlier offset. It relies on Kafka retaining events for a configured window instead of deleting them once read. Replay can rebuild state fix a bug retroactively or feed a brand new service with full history.

---

## 2. Why Event Replay Matters

A consumer bug can silently corrupt derived state for days before anyone notices the wrong numbers.

Replay is the only way to correct that derived state without asking every upstream producer to resend anything.

### What Event Replay Enables

- Rebuilding a corrupted read model from the original event history
- Backfilling a brand new consumer with every event it missed before it existed
- Reprocessing history after fixing a bug to correct derived data retroactively
- Testing a new consumer implementation against real historical traffic

---

## 3. Analogy: Rewinding A Recording

A viewer missed an earlier part of a recorded broadcast. Rewinding the recording plays that same footage again from an earlier point.

> 💡 **Analogy**
> 
> A viewer rewinds a recorded broadcast to watch an earlier scene again. The broadcast itself is not re-aired live. The recording simply gets played back from an earlier point in time. Event replay reads a topic's stored history the exact same way.

![A viewer rewinding a recording to watch earlier footage again instead of the broadcast being aired a second time](../images/spring-boot-microservices-a-to-z-event-replay/1788432055071-505493049.png)

---

## 4. Core Concepts

Replay depends entirely on two properties of a Kafka topic working together.

### 4.1 Retention Window

The retention window decides how far back in time a topic keeps events available for replay before deleting them.

### 4.2 Offset Seeking

Offset seeking moves a consumer's read position to any earlier point still inside the retention window.

### 4.3 New Consumer Group Isolation

A replay usually runs under a brand new consumer group id so it does not disturb the offset of the live production consumer.

![A topic retention window feeding an append only log with an offset position that can be seeked backward to rebuild derived state](../images/spring-boot-microservices-a-to-z-event-replay/1788432055869-216848194.png)

---

## 5. How It Works

A typical replay starts a fresh consumer and points it at the earliest offset still retained on the topic.

1. A new consumer group is created so the live consumer's offset stays untouched
2. The new consumer calls seekToBeginning or seeks to a specific historical offset
3. The broker serves every retained event from that position forward
4. The consumer reprocesses each event until it catches up to the latest offset

![A new consumer group seeking to the beginning of a topic then reprocessing retained events one by one until it catches up to the latest offset](../images/spring-boot-microservices-a-to-z-event-replay/1788432056854-397050837.png)

---

## 6. Architecture & Components

Spring Kafka exposes replay through the same consumer APIs used for normal processing rather than a separate mechanism.

- A KafkaConsumer or listener container configured with a fresh group id
- ConsumerSeekAware for programmatic control over the starting offset
- auto.offset.reset set to earliest so a brand new group starts from the oldest retained event
- A sufficiently long topic retention window covering the desired replay range

| Approach | Use Case |
|---|---|
| seekToBeginning on assignment | Replay the entire retained history from the very start |
| Seek to a specific offset or timestamp | Replay only the range affected by a known bug |
| auto.offset.reset earliest with a new group | Backfill a brand new consumer with full history |

---

## 7. Setup & Configuration

ConsumerSeekAware gives a listener direct control over where its consumer starts reading.

**java**

```java
@KafkaListener(topics = "order-events", groupId = "order-replay-2026")
public class OrderReplayListener implements ConsumerSeekAware {
    @Override
    public void onPartitionsAssigned(Map<TopicPartition, Long> assignments, ConsumerSeekCallback callback) {
        assignments.keySet().forEach(tp -> callback.seekToBeginning(tp.topic(), tp.partition()));
    }
}
```

This exact listener seeks every assigned partition to its earliest retained offset the moment partitions are assigned.

---

## 8. Basic Implementation

A simple replay consumer can reuse the same handler logic as the live consumer with only a different group id.

**yaml**

```yaml
spring:
  kafka:
    consumer:
      group-id: order-replay-2026
      auto-offset-reset: earliest
```

This configuration alone is enough to make a freshly started consumer group begin at the oldest retained event on the topic.

---

## 9. Advanced Concepts

Real replay work usually goes beyond a full rewind to targeted verification of a fix.

### 9.1 Bug Fix Verification Through Replay

After fixing a consumer bug a replay of the affected time range confirms the fixed logic now produces the correct output for events that were mishandled before.

### 9.2 Timestamp Based Seeking

offsetsForTimes lets a consumer seek to the offset closest to a specific point in time instead of guessing an offset number directly.

![A fixed consumer replaying events from an earlier offset and comparing old output against new output to confirm the fix is correct](../images/spring-boot-microservices-a-to-z-event-replay/1788432057770-86730989.png)

---

## 10. Practical / Real-World Usage

A brand new analytics service backfilling its history from an existing topic is a common real use of replay.

- A new analytics service is deployed with an empty aggregate store
- The service starts a fresh consumer group against the order events topic
- auto.offset.reset earliest replays every retained order event from the start
- The dashboard shows complete historical numbers once the replay catches up

![A new analytics service replaying the order events topic from the start to rebuild aggregates and populate its dashboard](../images/spring-boot-microservices-a-to-z-event-replay/1788432058502-40860352.png)

---

## 11. Error Handling & Troubleshooting

Replay problems are usually caused by a retention window that already expired or a replay accidentally touching the live consumer group.

| Problem | Likely Cause | Fix |
|---|---|---|
| Replay finds no old events | The topic retention window already expired the needed history | Extend retention ahead of time or replay from a durable event store instead |
| Live consumer offset gets disturbed | The replay consumer reused the production group id | Always run a replay under a dedicated new group id |
| Downstream systems see duplicate side effects | The replay consumer writes to the same output as the live consumer | Route replay output to a separate destination until it is verified |
| Replay never catches up to latest | Replay consumer throughput is far slower than the live production rate | Scale replay consumer parallelism or reduce processing work per event |

> **Note**
> 
> A replay should never write to the same downstream system as the live consumer until its output has been verified against the original.

---

## 12. Testing Performance & Security

### Testing

Run a replay against a test topic populated with known events and assert the rebuilt state matches an expected snapshot.

### Performance

Replaying a large retention window can take significant time so consider parallel partitions or a narrower time range where possible.

### Security

A replay consumer needs the same read permissions and access controls as any other consumer of a sensitive topic.

---

## 13. Best Practices

- Always run replay under a dedicated consumer group id separate from production
- Route replay output somewhere isolated until it is verified against expectations
- Size topic retention with future replay needs in mind not just live processing
- Prefer timestamp based seeking over guessing raw offset numbers
- Document every replay run including its reason and the offset range covered

### Key Takeaway

1. Event replay reads previously stored events again by seeking a consumer backward
2. Retention window and offset seeking together make replay possible
3. A dedicated consumer group keeps replay isolated from live production traffic
4. Replay can rebuild state verify a fix or backfill a brand new consumer

