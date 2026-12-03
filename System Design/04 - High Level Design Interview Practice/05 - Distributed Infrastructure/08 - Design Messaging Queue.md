# Design Messaging Queue

*High Level Design Interview Practice › Distributed Infrastructure*

Difficulty: **Hard** · Asked: **High** · Companies: Confluent, RabbitMQ, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-messaging-queue

## 1. Problem Statement

Design a general-purpose messaging queue, the kind of system behind Kafka or a similar log-based broker, that lets producers publish messages and lets multiple, entirely independent downstream systems each consume the same stream at their own pace. This is a genuinely different model from a traditional, destructive-read queue, where reading a message removes it, one consumer's progress here must never affect another's, and a message needs to remain available for replay long after it was first read, not vanish the instant any single consumer processes it.

![A published message is appended to its partition's durable, retained log, and multiple independent consumer groups can each read it at their own pace without affecting each other](../images/design-messaging-queue/1785230103950-90249528.png)

The technique that makes this possible is a partitioned, append-only log combined with per-consumer-group offset tracking, the broker retains every message for a configured period regardless of who has read it, and each consumer group independently remembers its own position in that log, letting entirely separate systems consume the exact same stream without any coordination between them.

---

## 2. Functional Requirements

A producer should be able to publish a message to a topic, optionally with a key determining which partition it lands in. A consumer group should be able to read messages from a topic starting from its own last committed position. Multiple, independent consumer groups should be able to consume the exact same topic at their own pace without interfering with each other. Messages within a single partition should be delivered in the exact order they were published.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the second is what most distinguishes this design from a traditional message queue.

![Strict ordering within a partition, multiple independent consumers of the same stream, durable and replayable message retention, horizontally scalable throughput, and per-topic access control](../images/design-messaging-queue/1785230105757-403075924.png)

Strict ordering within a partition means messages sharing the same key must be processed in the exact order they were originally published. Multiple independent consumers of the same stream means two entirely different downstream systems, say an analytics pipeline and a notification service, should each be able to read the same published messages at their own pace, on their own schedule. Durable, replayable retention means a message should still exist to be read again long after it was first consumed, not disappear the instant one reader happens to process it. Horizontally scalable throughput means total capacity grows by adding more partitions and more consumers, not by making one giant, single-threaded stream faster. And per-topic access control means only authorized producers and consumers should be able to write to, or read from, a given topic at all.

---

## 4. Clarifying Questions

- How long should messages be retained in a partition before being eligible for deletion, a fixed time window, or a fixed total size?
- Is exactly-once delivery semantics required, or is at-least-once delivery, with idempotent consumer processing handling any duplicates, acceptable?
- How should partition ownership be assigned and rebalanced within a consumer group as consumers join or leave?
- Should message keys be required, guaranteeing per-key ordering, or is unkeyed, round-robin partitioning acceptable for some topics?
- Is cross-partition ordering ever required for this design, or is per-partition ordering alone always sufficient?

---

## 5. Assumptions & Constraints

This design assumes at-least-once delivery, a consumer commits its offset only after successfully processing a batch, so a crash before committing safely re-reads the same messages rather than ever silently skipping them; exactly-once semantics are treated as an idempotent-consumer concern layered on top, not something the broker itself guarantees. Partitioning by message key is assumed the default, guaranteeing per-key ordering while still allowing overall parallelism across many partitions. Retention is assumed to be a configurable time window, independent of whether any particular consumer group has actually read a given message yet.

---

## 6. Capacity Estimation

A busy topic at real scale might see millions of messages published per second, split across many partitions to parallelize both writes and reads. Several entirely independent consumer groups can each read the exact same topic, each maintaining its own separate progress through it. Messages are typically retained for hours to days, enabling meaningful replay, a new consumer group can start reading from the beginning of that retention window, well after the messages were originally published.

![Millions of messages published per second across many partitions, several independent consumer groups reading the same topic, and messages retained for hours to days enabling meaningful replay](../images/design-messaging-queue/1785230107518-663660628.png)

---

## 7. High-Level Architecture

A producer publishes a message to a broker, which appends it to the correct partition's durable log based on the message's key. Each consumer group reads from that same log independently, tracking its own offset per partition in a dedicated offset store, so a consumer group's own progress never affects, or is affected by, any other group's.

![A producer publishes into a partitioned, durable log; multiple independent consumer groups each read from it, tracking their own offsets separately per partition](../images/design-messaging-queue/1785230109034-869558342.png)

### 7.1 The Partitioned, Append-Only Log

A published message is appended to the end of its partition's log and retained for a configured period, regardless of whether any consumer has actually read it yet, a fundamental departure from a traditional queue, where reading a message typically removes it.

![A published message is appended to its partition's log and retained for a configured period, whether or not any consumer has read it yet](../images/design-messaging-queue/1785396016791-937414571.png)

### 7.2 Independent Consumer Group Offsets

Each consumer group tracks its own offset into every partition it reads, entirely independently of any other group. Two different groups can be at completely different positions in the exact same log at the same time, with neither one's progress affecting the other or the underlying log itself.

![Two independent consumer groups can be at entirely different positions within the same partition log, each tracking its own offset with no effect on the other](../images/design-messaging-queue/1785230112221-102823103.png)

### 7.3 Consumer Group Rebalancing

When a consumer joins or leaves a group, that group's partitions are reassigned among its current members, preserving the invariant that exactly one consumer within that group owns each partition at any given time, which is what keeps per-partition ordering meaningful even as group membership changes.

![A consumer joining or leaving a group triggers reassigning that group's partitions among its current members, keeping exactly one owner per partition at a time](../images/design-messaging-queue/1785230113796-213355715.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Message Broker | Accepts published messages and appends them to the correct partition | The durable, ordered home every producer writes to and every consumer reads from | Scales by adding more partitions and broker nodes |
| Partition Log | An append-only, durable, retained sequence of messages | This is where actual ordering and retention guarantees live | One log per partition, distributed across broker nodes |
| Consumer Group | A set of consumers jointly reading a topic, each partition owned by exactly one member | Lets many consumer instances parallelize reading one topic together | Scales by adding more consumers, up to one per partition |
| Consumer Offset Store | Durably tracks each consumer group's own position per partition | Lets a group resume exactly where it left off after a restart or rebalance | Partitioned by group and partition, small and frequently updated |
| Rebalance Coordinator | Reassigns partition ownership within a group when membership changes | Keeps exactly one consumer owning each partition at a time, even as membership shifts | Runs per consumer group, triggered by membership changes |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /topics/:topicId/publish | POST | Publish a message, optionally with a key, to a topic |
| /topics/:topicId/poll?group= | GET | Poll for new messages since this consumer group's last committed offset |
| /topics/:topicId/commit?group= | POST | Commit a consumer group's offset after successfully processing a batch |

Commit is deliberately a separate call from poll, not an automatic side effect of reading, giving a consumer explicit control over exactly when its progress is durably recorded relative to its own processing.

---

## 10. Database Design

![Topic, Partition, Message carrying its own offset within a partition, and ConsumerOffset tracking each group's committed position per partition](../images/design-messaging-queue/1785230115326-328534540.png)

ConsumerOffset is keyed by both groupId and partitionId together, which is exactly the structure that lets many different groups each maintain their own, fully independent position within the same partition's log.

---

## 11. Data Modeling Decisions

Messages are modeled as an append-only sequence per partition, never mutated or removed on read, since retention and replay both depend on a message genuinely still being there long after it was first consumed. Consumer progress is modeled entirely separately from the messages themselves, a group's offset is just a pointer into an otherwise untouched log, which is precisely what lets multiple groups read the same messages without any of them affecting the underlying data.

---

## 12. High-Level Data Flow

### 12.1 Publish And Independent Consume Flow

![A published message is appended once, and two independent consumer groups each poll from their own separate offsets, making entirely independent progress through the same log](../images/design-messaging-queue/1785230116953-588813776.png)

### 12.2 Rebalance Flow

![A consumer crashing triggers a rebalance, reassigning its partitions to a remaining consumer in the same group, which resumes from the last committed offsets](../images/design-messaging-queue/1785230118567-189012164.png)

---

## 13. Detailed Workflows

The happy path is the publish-and-consume flow above, a message appended once and independently read by every consumer group interested in it, each at its own pace. The workflow worth walking through separately is a consumer crashing mid-processing, since it never committed an offset for the batch it was working on, that batch is safely re-read by whichever consumer picks up its partitions after the rebalance, exactly the at-least-once guarantee this design commits to, rather than silently losing in-flight work.

---

## 14. Caching Strategy

![A consumer reading recent messages is served directly from the broker's in-memory recent segment; older messages are read from the durable, on-disk log segment instead](../images/design-messaging-queue/1785230120346-836646967.png)

Because most consumers are reading close to the current end of the log rather than far back in history, keeping only the most recent segment hot in memory captures the overwhelming majority of read traffic without needing the entire retention window resident at once.

---

## 15. Message Queues & Async Processing

![A producer batches several ready messages together into one network request rather than sending each individually, substantially improving throughput](../images/design-messaging-queue/1785230121867-923591857.png)

Producer-side batching is the single biggest throughput lever available before messages even reach the broker, amortizing per-request network overhead across many messages rather than paying it individually for each one.

---

## 16. Load Balancing Strategy

![A message is routed to a partition by hashing its key, so every message sharing that key always lands in the same partition, in order](../images/design-messaging-queue/1785230123333-450837408.png)

Partitioning by key is what lets ordering and parallelism coexist at all, everything sharing a key stays strictly ordered within one partition, while different keys spread naturally across many partitions for real, horizontal throughput.

---

## 17. Scaling Strategy

![One partition or consumer group falling behind triggers adding more partitions, or more consumers to that specific group](../images/design-messaging-queue/1785396017185-700186062.png)

Because ordering is only ever guaranteed within a partition, adding more partitions is a genuine, safe way to add parallelism, and adding more consumers to a group, up to one per partition, is how that group's own read throughput scales to match.

---

## 18. Database Scaling

Partition logs are distributed across many broker nodes, each node hosting a share of the total partition count across all topics. The consumer offset store is comparatively tiny and frequently updated, easily replicated widely regardless of how large the underlying message logs themselves grow.

---

## 19. Consistency & Availability

![Message order within one partition is strictly guaranteed, exactly the order messages were published; order across different partitions is not guaranteed at all, partitions are independent by design](../images/design-messaging-queue/1785230126441-846191136.png)

This is a deliberate, well-understood trade, guaranteeing global ordering across every partition of a busy topic would require serializing all writes through one point, defeating the entire purpose of partitioning for parallel throughput in the first place.

---

## 20. Reliability & Fault Tolerance

![Committing an offset only after successfully processing a batch means a crash before committing safely re-reads the same messages, at-least-once delivery, rather than ever silently losing them](../images/design-messaging-queue/1785230128036-855799922.png)

The ordering of commit relative to processing is the single most important reliability decision in this design, committing before processing finishes would risk genuinely losing a batch on a crash, exactly the failure mode this design deliberately avoids by committing only after.

---

## 21. Security Considerations

![A produce or consume request is checked against that client's authorization for the specific topic; an unauthorized request is denied outright](../images/design-messaging-queue/1785396016792-752331993.png)

Per-topic access control is this design's defining security concern, distinct from every other category's angle in this project, since a messaging broker often sits at the center of an entire platform's internal data flow, making unauthorized read or write access to a sensitive topic a uniquely broad exposure.

---

## 22. Monitoring & Observability

Consumer lag, how far behind the log's current end a given group's offset sits, is the single most important metric in this entire system, a growing lag is the earliest, clearest signal that a consumer group cannot keep up with incoming volume. Per-partition throughput is worth watching too, an unusually hot partition relative to its peers often signals a key distribution problem worth investigating.

---

## 23. Bottlenecks & Single Points of Failure

![A single, unusually hot partition receiving far more traffic than its peers, a slow consumer group falling further behind the log's growth, and frequent, disruptive rebalances churning partition ownership within a busy group](../images/design-messaging-queue/1785230131152-189825911.png)

The first of these is often a key-distribution problem rather than a genuine infrastructure limitation, a poorly chosen partitioning key can concentrate traffic onto one partition regardless of how many total partitions the topic actually has.

---

## 24. Trade-Offs

| Approach | Multiple independent consumers | Message retention after read | Where it breaks down |
|---|---|---|---|
| Partitioned log with per group offsets | Fully supported, any number of independent groups | Retained for a configured window regardless of reads | Storage grows with retention window and message volume |
| Traditional destructive-read queue | Not supported directly, a message is gone once any one consumer reads it | None, reading removes it | A second, independent downstream system cannot see messages already consumed by the first |
| Broadcast to every consumer synchronously, no persistence | Supported only for consumers already listening at publish time | None at all | A consumer that was offline at publish time misses the message permanently |

> A partitioned, retained log with independent per-group offsets is the right default because it is the only approach that lets genuinely separate downstream systems consume the same stream on their own schedule, including one that was not even running yet when a message was originally published.

---

## 25. Cost Optimization

Producer-side batching is the largest throughput-per-cost optimization available before messages even reach the broker. Keeping only the most recent log segment hot in memory, rather than the entire retention window, captures the bulk of read traffic's latency benefit without the cost of holding everything resident at once.

---

## 26. Edge Cases

- A brand-new consumer group starts reading a topic that already has a long retention history, correctly able to replay from the beginning of that retention window rather than only seeing messages published from that point forward.
- A consumer crashes after processing a batch but before committing its offset, correctly re-reading that same batch once a new consumer takes over its partitions.
- Two different consumer groups read the same topic at wildly different paces, correctly making fully independent progress with neither one blocking or affecting the other.
- A rebalance happens while a consumer group is actively processing, correctly resuming every reassigned partition from its own last committed offset, not from the beginning or from an arbitrary point.

---

## 27. Production Considerations

A change to partitioning logic, such as how a key maps to a partition, needs extremely careful rollout, since changing it for an existing topic can silently break per-key ordering guarantees consumers were relying on. Rebalance algorithm changes deserve real caution too, an overly aggressive rebalance trigger can cause unnecessary, disruptive partition churn within an otherwise healthy, busy consumer group.

---

## 28. Future Improvements

Exactly-once processing semantics, built on top of today's at-least-once delivery via idempotent consumer-side deduplication, would remove the burden of handling occasional duplicate deliveries from every individual consumer implementation. Tiered storage for older log segments, moving them to cheaper, higher-latency storage once they age well past typical consumer lag, would reduce retention cost for very long retention windows without shortening them.

---

## 29. Follow-Up Questions

- How would you build exactly-once processing semantics on top of this design's at-least-once delivery guarantee?
- How would you detect and correct a poorly chosen partitioning key that is concentrating traffic onto one hot partition?
- How would you design tiered storage for aging log segments without shortening the topic's configured retention window?

---

## 30. Final Architecture Diagram

![The complete system: producers publish into a partitioned, durable log, and multiple independent consumer groups each read it at their own pace, tracking their own offsets, all watched by monitoring](../images/design-messaging-queue/1785230132708-680420437.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of a partitioned, retained log with independent per-consumer-group offset tracking, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating two independent consumer groups each reading the same messages at their own pace, and a group correctly resuming only from new messages after already having consumed earlier ones.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MessageQueue queue = new MessageQueue();

        // A producer publishes 3 messages to partition 0.
        queue.publish(0, "order-created");
        queue.publish(0, "order-paid");
        queue.publish(0, "order-shipped");

        // Consumer group "analytics" polls and reads all 3 messages, advancing its own offset to 3.
        System.out.println("analytics poll 1: " + queue.poll("analytics", 0, 10));

        // Consumer group "notifications" is entirely independent: it has never read partition 0 before,
        // so it also starts from offset 0 and reads the exact same 3 messages, unaffected by "analytics".
        System.out.println("notifications poll 1: " + queue.poll("notifications", 0, 10));

        // A 4th message is published.
        queue.publish(0, "order-delivered");

        // "analytics" only gets the new message, since its own offset was already at 3.
        System.out.println("analytics poll 2 (only new messages): " + queue.poll("analytics", 0, 10));

        // "notifications" also only gets the new message, since its own offset was independently at 3 too.
        System.out.println("notifications poll 2 (only new messages): " + queue.poll("notifications", 0, 10));

        // The log itself still holds all 4 messages, retained regardless of either group's consumption.
        System.out.println("Partition 0 still retains all published messages: " + queue.partitionSize(0));
    }
}

// A partitioned, append-only, retained message log with independent
// per-consumer-group offset tracking, the core Kafka-style pub/sub model:
// reading a message never removes it, and different groups can be at
// completely different positions in the same log at the same time.
class MessageQueue {
    private final Map<Integer, List<String>> partitions = new HashMap<>(); // partitionId -> retained, ordered messages
    private final Map<String, Map<Integer, Integer>> offsetsByGroup = new HashMap<>(); // groupId -> (partitionId -> next offset to read)

    void publish(int partitionId, String payload) {
        partitions.computeIfAbsent(partitionId, id -> new ArrayList<>()).add(payload); // appended, never removed on read
    }

    // Reads up to maxMessages new messages for this group from its own,
    // independently tracked offset, and advances that group's offset.
    List<String> poll(String groupId, int partitionId, int maxMessages) {
        List<String> log = partitions.getOrDefault(partitionId, Collections.emptyList());
        Map<Integer, Integer> groupOffsets = offsetsByGroup.computeIfAbsent(groupId, id -> new HashMap<>());
        int currentOffset = groupOffsets.getOrDefault(partitionId, 0); // this group's own position, independent of any other group

        List<String> result = new ArrayList<>();
        int end = Math.min(log.size(), currentOffset + maxMessages);
        for (int i = currentOffset; i < end; i++) {
            result.add(log.get(i));
        }

        groupOffsets.put(partitionId, end); // advance only this group's own offset
        return result;
    }

    int partitionSize(int partitionId) {
        return partitions.getOrDefault(partitionId, Collections.emptyList()).size();
    }
}
```

**python**

```python
class MessageQueue:
    # A partitioned, append-only, retained message log with independent
    # per-consumer-group offset tracking, the core Kafka-style pub/sub model:
    # reading a message never removes it, and different groups can be at
    # completely different positions in the same log at the same time.
    def __init__(self):
        self.partitions = {}       # partitionId -> retained, ordered messages
        self.offsets_by_group = {}  # groupId -> {partitionId: next offset to read}

    def publish(self, partition_id, payload):
        self.partitions.setdefault(partition_id, []).append(payload)  # appended, never removed on read

    def poll(self, group_id, partition_id, max_messages):
        log = self.partitions.get(partition_id, [])
        group_offsets = self.offsets_by_group.setdefault(group_id, {})
        current_offset = group_offsets.get(partition_id, 0)  # this group's own position, independent of any other group

        end = min(len(log), current_offset + max_messages)
        result = log[current_offset:end]

        group_offsets[partition_id] = end  # advance only this group's own offset
        return result

    def partition_size(self, partition_id):
        return len(self.partitions.get(partition_id, []))


def main():
    queue = MessageQueue()

    # A producer publishes 3 messages to partition 0.
    queue.publish(0, "order-created")
    queue.publish(0, "order-paid")
    queue.publish(0, "order-shipped")

    # Consumer group "analytics" polls and reads all 3 messages, advancing its own offset to 3.
    print("analytics poll 1:", queue.poll("analytics", 0, 10))

    # Consumer group "notifications" is entirely independent: it has never read partition 0 before,
    # so it also starts from offset 0 and reads the exact same 3 messages, unaffected by "analytics".
    print("notifications poll 1:", queue.poll("notifications", 0, 10))

    # A 4th message is published.
    queue.publish(0, "order-delivered")

    # "analytics" only gets the new message, since its own offset was already at 3.
    print("analytics poll 2 (only new messages):", queue.poll("analytics", 0, 10))

    # "notifications" also only gets the new message, since its own offset was independently at 3 too.
    print("notifications poll 2 (only new messages):", queue.poll("notifications", 0, 10))

    # The log itself still holds all 4 messages, retained regardless of either group's consumption.
    print("Partition 0 still retains all published messages:", queue.partition_size(0))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

// A partitioned, append-only, retained message log with independent
// per-consumer-group offset tracking, the core Kafka-style pub/sub model:
// reading a message never removes it, and different groups can be at
// completely different positions in the same log at the same time.
class MessageQueue {
public:
    void publish(int partitionId, const string& payload) {
        partitions[partitionId].push_back(payload); // appended, never removed on read
    }

    vector<string> poll(const string& groupId, int partitionId, int maxMessages) {
        vector<string>& log = partitions[partitionId];
        map<int, int>& groupOffsets = offsetsByGroup[groupId];
        int currentOffset = groupOffsets.count(partitionId) ? groupOffsets[partitionId] : 0; // this group's own position

        int end = min((int)log.size(), currentOffset + maxMessages);
        vector<string> result(log.begin() + currentOffset, log.begin() + end);

        groupOffsets[partitionId] = end; // advance only this group's own offset
        return result;
    }

    int partitionSize(int partitionId) {
        return partitions[partitionId].size();
    }

private:
    map<int, vector<string>> partitions;                 // partitionId -> retained, ordered messages
    map<string, map<int, int>> offsetsByGroup;              // groupId -> (partitionId -> next offset to read)
};

void printVector(const string& label, const vector<string>& v) {
    cout << label << ": [";
    for (size_t i = 0; i < v.size(); i++) {
        cout << v[i];
        if (i + 1 < v.size()) cout << ", ";
    }
    cout << "]" << endl;
}

int main() {
    MessageQueue queue;

    // A producer publishes 3 messages to partition 0.
    queue.publish(0, "order-created");
    queue.publish(0, "order-paid");
    queue.publish(0, "order-shipped");

    // Consumer group "analytics" polls and reads all 3 messages, advancing its own offset to 3.
    printVector("analytics poll 1", queue.poll("analytics", 0, 10));

    // Consumer group "notifications" is entirely independent: it has never read partition 0 before,
    // so it also starts from offset 0 and reads the exact same 3 messages, unaffected by "analytics".
    printVector("notifications poll 1", queue.poll("notifications", 0, 10));

    // A 4th message is published.
    queue.publish(0, "order-delivered");

    // "analytics" only gets the new message, since its own offset was already at 3.
    printVector("analytics poll 2 (only new messages)", queue.poll("analytics", 0, 10));

    // "notifications" also only gets the new message, since its own offset was independently at 3 too.
    printVector("notifications poll 2 (only new messages)", queue.poll("notifications", 0, 10));

    // The log itself still holds all 4 messages, retained regardless of either group's consumption.
    cout << "Partition 0 still retains all published messages: " << queue.partitionSize(0) << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a partitioned, durable, retained message log read independently by multiple consumer groups, each tracking its own offset, with partition ownership rebalanced within a group as membership changes.
- Capacity: millions of messages per second across many partitions, several independent consumer groups reading the same topic, and hours-to-days retention enabling replay.
- The core techniques: a partitioned append-only log and independent per-consumer-group offset tracking, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: partition logs distributed across broker nodes, alongside a small, frequently-updated, group-and-partition-keyed offset store.
- End-to-end workflows: a publish-and-independent-consume flow and a consumer rebalance flow, both traced as sequence diagrams.
- Consistency: strict ordering guaranteed within a partition, with no ordering guarantee at all across different partitions.
- Trade-offs: a partitioned retained log versus a traditional destructive-read queue versus synchronous broadcast with no persistence, compared directly on support for multiple independent consumers and message retention.
