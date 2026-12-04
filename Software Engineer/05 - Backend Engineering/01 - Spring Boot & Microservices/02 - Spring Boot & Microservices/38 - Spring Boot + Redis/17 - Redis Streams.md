# Redis Streams

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-redis-streams

*A Redis Stream is an append only log of entries that stays durable and can be replayed unlike a Pub/Sub message that disappears the instant it is sent.*

![A producer appending entries to a durable stream log that multiple consumers can read from](../images/spring-boot-microservices-a-to-z-redis-streams/1788506833681-194972499.png)

---

## 1. What is a Redis Stream?

A Redis Stream stores an ordered append only sequence of entries each identified by a unique ID.

Every entry carries a set of field value pairs similar to a small record.

Entries stay in the stream until explicitly trimmed which lets a consumer read history rather than only live events.

> 💡 **Definition**
> 
> A Redis Stream is a durable append only log data structure built for event style data. XADD appends a new entry and Redis assigns it a unique monotonically increasing ID. Unlike Pub/Sub every entry stays in the stream after being read so a new or restarted consumer can catch up on history.

---

## 2. Why Redis Streams Matters

Pub/Sub loses any message sent while a subscriber is disconnected which is unacceptable for many event driven workflows.

Streams keep every entry around so a consumer that restarts can resume exactly where it left off.

### What Redis Streams Enables

- Durable event storage that survives a consumer restart or outage
- Consumer groups that split incoming work across multiple workers reliably
- Explicit acknowledgment so a crashed worker's unfinished entries can be retried
- A natural fit for event sourcing and ordered processing pipelines

---

## 3. Analogy: The Delivery Log Book

A delivery log book records every delivery permanently so a driver can review past entries at any later time.

> 💡 **Analogy**
> 
> A delivery log book records every delivery with a timestamp and stays on the shelf long after each entry was written. A driver returning after a day off can flip back through the book and see everything that happened while they were away. A Redis Stream works the same way. XADD writes a permanent entry and any consumer can read forward from wherever it last stopped.

![A delivery log book with permanently appended entries that a driver can review later even after time has passed](../images/spring-boot-microservices-a-to-z-redis-streams/1788506834715-15339586.png)

---

## 4. Core Concepts

Streams support both simple direct reads and coordinated reads through consumer groups.

### 4.1 Adding And Reading Entries

XADD appends a new entry XRANGE reads entries by ID range and XREAD reads new entries as they arrive.

### 4.2 Consumer Groups

XGROUP creates a named group XREADGROUP lets group members split entries between them and XACK marks an entry as fully processed.

![Basic append and read commands alongside consumer group commands both operating on the same stream entries](../images/spring-boot-microservices-a-to-z-redis-streams/1788506835398-829186785.png)

---

## 5. How It Works

Every appended entry gets a unique ID that also encodes when it was written.

1. A client calls XADD with a stream key and a set of field value pairs
2. Redis assigns that entry a unique monotonically increasing ID
3. The entry is appended to the end of the stream permanently
4. Any consumer blocked waiting on that stream is notified that a new entry is available

![XADD assigning an entry ID appending it to the stream and notifying any consumer waiting for new entries](../images/spring-boot-microservices-a-to-z-redis-streams/1788506836115-598840393.png)

---

## 6. Architecture & Components

Consumer groups coordinate multiple workers reading from the same stream without duplicating work.

- A stream entry ID combining a millisecond timestamp with a sequence number for uniqueness
- A consumer group tracking exactly how far each member has read
- A pending entries list tracking every entry delivered but not yet acknowledged
- XTRIM to bound stream length so it does not grow without limit

| Command | Purpose |
|---|---|
| XADD | Append a new entry to the stream |
| XRANGE / XREAD | Read entries by ID range or wait for new ones |
| XGROUP / XREADGROUP | Create a consumer group and read as a group member |
| XACK | Acknowledge that an entry has been fully processed |

---

## 7. Setup & Configuration

Stream support needs no configuration beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

RedisTemplate exposes Stream operations through its opsForStream interface.

---

## 8. Basic Implementation

A producer appends order events while a simple consumer reads them back in order.

**java**

```java
@Service
public class OrderEventProducer {

    private final RedisTemplate<String, Object> redisTemplate;

    public OrderEventProducer(RedisTemplate<String, Object> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void orderCreated(String orderId) {
        Map<String, String> fields = Map.of("orderId", orderId, "status", "created");
        redisTemplate.opsForStream().add("orders-stream", fields);
    }
}
```

orderCreated appends a durable entry that stays in the stream for any consumer to read now or later.

---

## 9. Advanced Concepts

Consumer groups turn a single stream into a reliable work distribution system.

### 9.1 Splitting Work With Consumer Groups

Multiple workers in the same consumer group each receive a distinct subset of entries so the workload is spread across them.

### 9.2 Tracking Unacknowledged Entries

XPENDING lists entries delivered to a worker but never acknowledged which lets another worker claim and retry them after a crash.

![A consumer group splitting stream entries across two workers each acknowledging their own processed entries](../images/spring-boot-microservices-a-to-z-redis-streams/1788506836764-622211077.png)

---

## 10. Practical / Real-World Usage

Streams fit any workflow where durability and ordered processing both matter.

- An event sourcing log recording every state change an application makes
- An order processing pipeline where each stage reads from the same durable stream
- An activity log that a new consumer can catch up on after being offline
- A reliable notification queue where messages must not be lost during a restart

![A microservice using Redis Streams for event sourcing an order processing pipeline and an activity log](../images/spring-boot-microservices-a-to-z-redis-streams/1788506837539-748619047.png)

---

## 11. Error Handling & Troubleshooting

Most Stream bugs come from an unbounded stream or entries that never get acknowledged.

| Problem | Likely Cause | Fix |
|---|---|---|
| Stream memory usage grows without bound | Entries were never trimmed after being fully processed | Call XTRIM regularly or configure an automatic maximum length |
| A crashed worker's entries appear stuck | Those entries were delivered but never acknowledged before the crash | Use XPENDING and XCLAIM to reassign stuck entries to another worker |
| A consumer misses entries added while offline | The consumer read using the wrong starting ID after reconnecting | Resume reading from the last acknowledged ID rather than only new entries |
| Two consumers process the same entry | Both were reading directly rather than through a shared consumer group | Use a consumer group so entries are distributed rather than duplicated |

> **Note**
> 
> A stream with no configured maximum length grows forever by default. Any production use of Streams should pair XADD with an approximate maximum length trim to keep memory usage bounded.

---

## 12. Testing Performance & Security

### Testing

Test consumer group behavior including a simulated worker crash to confirm pending entries get reassigned correctly.

### Performance

Appending an entry stays fast at any stream length while reading a very long unbounded range can add real cost.

### Security

Avoid storing sensitive raw data directly in stream entries that a consumer group with broad access could read.

---

## 13. Best Practices

- Always trim a stream to a bounded length once entries are no longer needed
- Use consumer groups for any workload split across multiple worker instances
- Always acknowledge an entry only after processing has fully completed
- Monitor pending entries to catch a worker that stopped acknowledging its work
- Prefer Streams over Pub/Sub whenever durability or replay is required

### Key Takeaway

1. A Redis Stream is a durable append only log unlike a Pub/Sub message that disappears instantly
2. XADD XRANGE and XREAD cover simple append and read access to a stream
3. Consumer groups split entries across workers with explicit acknowledgment through XACK
4. Trimming and pending entry tracking keep a production stream healthy over time

