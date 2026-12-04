# Consumer Recovery

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-consumer-recovery

*Consumer recovery is how a consumer group detects a dead or stalled consumer and resumes processing from the last committed offset.*

![A consumer crashing and the group coordinator detecting a missed heartbeat then triggering a rebalance so processing resumes from the last committed offset](../images/spring-boot-microservices-a-to-z-consumer-recovery/1788432188416-31077757.png)

---

## 1. What is Consumer Recovery?

Consumer recovery is the process a Kafka consumer group uses to notice a failed consumer and hand its partitions to a healthy one.

Recovery does not fix the failed consumer instance itself. It moves the work forward without losing track of progress.

The committed offset is what tells the new owner of a partition exactly where processing should continue.

> 💡 **Definition**
> 
> Consumer recovery is the process a consumer group uses to notice a failed consumer and hand its partitions to a healthy one. The group coordinator detects the failure once heartbeats stop arriving. The new owner of each affected partition resumes from the last committed offset.

---

## 2. Why Consumer Recovery Matters

Consumer instances crash from out of memory errors bad deploys and node failures on a regular basis in any real cluster.

Without automatic recovery a single dead consumer would silently stop processing its partitions until someone noticed and restarted it manually.

### What Recovery Prevents

- Partitions sitting unprocessed after one consumer instance dies unnoticed
- A slow rolling deploy leaving gaps in processing during pod replacement
- Manual intervention every time a single consumer instance fails
- Lost progress that would force a full replay just to catch back up

---

## 3. Analogy: A Bookmark In A Book

A reader closes a book in the middle of a chapter and leaves a bookmark on the page. Returning later the reader picks up exactly from that marked page.

> 💡 **Analogy**
> 
> A reader closes a book mid chapter and marks the page with a bookmark before walking away. Returning later the reader does not start the book over from page one. The bookmark shows exactly where to continue reading. A consumer's committed offset works as that same bookmark after a crash.

![A reader closing a book and marking the page with a bookmark then returning later and continuing reading from that exact page](../images/spring-boot-microservices-a-to-z-consumer-recovery/1788432190465-718491870.png)

---

## 4. Core Concepts

A handful of timing settings decide how quickly a consumer group notices and reacts to a failed consumer.

### 4.1 Heartbeat Interval

The heartbeat interval controls how often a consumer signals the group coordinator that it is still alive.

### 4.2 Session Timeout

The session timeout is how long the coordinator waits without a heartbeat before declaring a consumer dead.

### 4.3 Max Poll Interval

Max poll interval caps how long a consumer can spend between poll calls before it gets treated as stuck even while heartbeats keep arriving on a background thread.

![A heartbeat interval and session timeout and max poll interval feeding a committed offset that marks the restart point after a failure](../images/spring-boot-microservices-a-to-z-consumer-recovery/1788432191490-218760673.png)

---

## 5. How It Works

A consumer's death is only visible to the rest of the group once its heartbeats stop arriving.

1. A consumer instance crashes or becomes unreachable
2. Its heartbeats stop reaching the group coordinator
3. The session timeout expires and the coordinator revokes its partitions
4. The coordinator reassigns those partitions to a live consumer that seeks to the last committed offset

![A crashed consumer whose heartbeats stop arriving leading to partition revocation and reassignment to a live consumer that resumes from the committed offset](../images/spring-boot-microservices-a-to-z-consumer-recovery/1788432192286-263275361.png)

---

## 6. Architecture & Components

Recovery is coordinated entirely by the Kafka broker acting as group coordinator rather than by any single consumer instance.

- The group coordinator broker tracking heartbeats and partition ownership
- session.timeout.ms controlling how long a missing consumer is tolerated
- heartbeat.interval.ms controlling how often a live consumer checks in
- A ConsumerRebalanceListener hook that reacts to partitions being revoked or assigned

| Setting | Effect |
|---|---|
| session.timeout.ms | How long the coordinator waits before declaring a consumer dead |
| heartbeat.interval.ms | How often a live consumer sends a heartbeat |
| max.poll.interval.ms | Maximum time allowed between poll calls before eviction |

---

## 7. Setup & Configuration

Reasonable defaults exist but production workloads often tune these settings for their processing latency profile.

**yaml**

```yaml
spring:
  kafka:
    consumer:
      properties:
        session.timeout.ms: 10000
        heartbeat.interval.ms: 3000
        max.poll.interval.ms: 300000
```

This exact configuration declares a consumer dead after ten seconds of missing heartbeats while allowing up to five minutes between poll calls for slow batches.

---

## 8. Basic Implementation

A plain Kafka listener already benefits from recovery without any extra code since Spring Kafka manages the underlying consumer group membership.

**java**

```java
@KafkaListener(topics = "order-events", groupId = "order-service")
public void onOrderEvent(OrderEvent event) {
    orderService.process(event);
}
```

If the instance running this listener crashes another instance in the same group id automatically picks up its partitions.

---

## 9. Advanced Concepts

Recovery behaviour can be tightened further with an explicit rebalance listener and careful shutdown handling.

### 9.1 Committing Before Revoke

A ConsumerRebalanceListener can commit the current offset the moment partitions are about to be revoked so no already processed work gets reprocessed by the next owner.

**java**

```java
container.getContainerProperties().setConsumerRebalanceListener(
    new ConsumerAwareRebalanceListener() {
        @Override
        public void onPartitionsRevokedBeforeCommit(Consumer<?, ?> consumer, Collection<TopicPartition> partitions) {
            consumer.commitSync();
        }
    }
);
```

### 9.2 Static Group Membership

group.instance.id enables static membership so a brief restart does not trigger a full rebalance at all as long as the instance returns within the session timeout.

![A graceful shutdown triggering a rebalance listener that commits the offset before partitions are revoked so no duplicate reprocessing happens](../images/spring-boot-microservices-a-to-z-consumer-recovery/1788432193092-748091551.png)

---

## 10. Practical / Real-World Usage

A rolling deployment is the everyday scenario where consumer recovery keeps processing continuous.

- A rolling deploy begins replacing consumer pods one at a time
- Each old pod shuts down and its partitions are revoked
- The remaining and newly started pods pick up the revoked partitions
- Processing continues throughout the deploy with only a brief pause per partition

![A rolling deploy shutting down old pods and rebalancing partitions onto new pods that resume from the committed offset without processing downtime](../images/spring-boot-microservices-a-to-z-consumer-recovery/1788432193858-876294865.png)

---

## 11. Error Handling & Troubleshooting

Most recovery related incidents trace back to timing settings that do not match the real processing behaviour of the consumer.

| Problem | Likely Cause | Fix |
|---|---|---|
| Frequent unnecessary rebalances | Session timeout too short for normal processing pauses | Increase session timeout or enable static group membership |
| Slow batch processing triggers false eviction | max.poll.interval.ms too low for the actual batch duration | Raise max.poll.interval.ms to cover the worst case batch time |
| Duplicate processing after every restart | Offsets are not committed before partitions are revoked | Commit offsets explicitly in a rebalance listener before revoke |
| Recovery takes too long after a crash | Session timeout set too high for the required recovery speed | Lower session timeout while keeping heartbeat interval proportionally shorter |

> **Note**
> 
> Session timeout and max poll interval solve two different problems. One detects a dead consumer. The other detects a consumer stuck processing too long.

---

## 12. Testing Performance & Security

### Testing

Kill a consumer instance mid test and confirm its partitions get reassigned and processing resumes from the correct offset.

### Performance

A short session timeout speeds up recovery but raises the risk of unnecessary rebalances under normal processing jitter.

### Security

Recovery itself introduces no new security surface since the same authenticated consumer group credentials apply to whichever instance owns a partition.

---

## 13. Best Practices

- Tune session timeout and heartbeat interval to match real failure detection needs
- Set max poll interval to comfortably cover the worst case batch processing time
- Commit offsets in a rebalance listener before partitions are revoked
- Use static group membership to avoid rebalances during brief restarts
- Test recovery behaviour explicitly by killing consumer instances in staging

### Key Takeaway

1. Consumer recovery hands a failed consumer's partitions to a healthy one automatically
2. Heartbeat interval and session timeout together decide how fast a failure is detected
3. The committed offset tells the new owner exactly where to resume
4. A rebalance listener that commits before revoke avoids unnecessary reprocessing

