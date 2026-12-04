# Sending to specific partition

*Kafka A to Z › Spring Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-13-spring-kafka-producer/kafka-a-to-z-sending-to-specific-partition

Sending to specific partition means naming an exact partition number by hand rather than letting a key based hash decide where a record lands. What replaces the hash step in that case. Nothing does since the partition number gets used directly with no calculation at all.

Sending with key already covered the normal case where a key drives partition selection automatically. This topic covers the rarer case of bypassing that entire mechanism.

This is the fourth topic in Module 13. Async callbacks comes right after this one and shifts focus toward handling the result of a send rather than where it lands.

---

## 1. How An Explicit Partition Bypasses Hashing

A full ProducerRecord accepts a partition number as one of its constructor arguments and setting it skips the hash step entirely no matter what key is also present.

![A ProducerRecord with an explicit partition number skipping the hash step entirely and going straight to that partition](../images/kafka-a-to-z-sending-to-specific-partition/1789803153201-274638066.png)

*A key if one is also set still travels with the record and still gets stored but it plays no role in choosing where the record actually goes once a partition is named directly.*

This is a deliberate override of the exact behavior Default partitioner already described. A team reaching for this feature is explicitly opting out of the normal automatic routing.

---

## 2. Watching An Explicit Send End To End

Following one send call with a named partition shows exactly how the broker skips its usual routing decision entirely.

![Application code sending a ProducerRecord with partition 2 explicitly set then KafkaTemplate delivering it directly to partition 2 with no hashing performed then an acknowledgement returning afterward](../images/kafka-a-to-z-sending-to-specific-partition/1789803153614-262574450.png)

*The broker never runs its own partitioning logic here. It simply appends the record to whichever partition number the client already decided on before the request was even sent.*

> 💡 **Think**
> 
> A ProducerRecord sets both a key and an explicit partition number at the same time. Which one actually decides where the record lands.

The explicit partition wins completely. The key still travels along with the record but has zero influence on placement once a partition number is set directly.

---

## 3. When This Feature Actually Makes Sense

A handful of situations genuinely call for naming a partition by hand rather than letting the usual hash based routing decide.

![Three explicit partition use cases: testing a specific partition directly and manual load balancing across partitions and co-locating a new record with an existing partition's data](../images/kafka-a-to-z-sending-to-specific-partition/1789803153742-913709751.png)

*Testing is the most common reason. Sending a record straight to a known partition makes it trivial to verify a consumer reading that exact partition behaves correctly.*

Manual load balancing comes up when a team has deep knowledge of an uneven access pattern and wants finer grained control than the default hash provides.

---

## 4. The Risk Of Hardcoding A Partition Number

A hardcoded partition number silently assumes the topic will always have at least that many partitions. That assumption quietly breaks the moment the topic gets resized.

![A hardcoded partition 5 checked against whether the topic still has 6 or more partitions with yes succeeding normally and no failing because that partition does not exist](../images/kafka-a-to-z-sending-to-specific-partition/1789803153837-458552465.png)

*This is a much sharper failure mode than the hash based approach ever produces since a hash always maps to a valid partition automatically no matter how many partitions currently exist.*

Partition count already warned about resizing a topic casually. A hardcoded number suddenly pointing at a partition that no longer exists is one more reason that warning matters.

---

## 5. A Note On Readability

A send call with an explicit partition number reads less obviously than a plain keyed send to anyone unfamiliar with why that override exists so a short accompanying comment usually pays for itself quickly.

---

## 6. Combining An Explicit Partition With A Key

Setting both a key and a partition together is allowed and can be useful for keeping a record's key metadata intact for downstream consumers while still forcing a specific placement.

A team doing this should document clearly why the explicit partition was chosen since a future reader has no way to infer that reasoning just from looking at the send call.

---

## 7. A Realistic Order Event Example

Picking the order event example back up a small set of high priority orders could be routed to a dedicated partition reserved specifically for faster downstream handling.

![A priority order event sent through a ProducerRecord with explicit partition 0 so a dedicated priority consumer reading only partition 0 can process it faster](../images/kafka-a-to-z-sending-to-specific-partition/1789803153950-468825327.png)

*A separate consumer group reading only that one partition can give priority orders lower latency processing without touching the normal hash based flow every other order still follows.*

This pattern only makes sense when priority truly needs a dedicated processing path. Most order events stay on the normal key based routing this Module already covered.

---

## 8. Testing With An Explicit Partition

The embedded broker testing support Spring Kafka introduction described makes explicit partition sends especially convenient for a test since the exact partition to assert against is already known in advance.

A test can send several records to a known partition and then consume directly from that partition to verify ordering and content without any uncertainty about where the data actually landed.

---

## 9. Discovering A Topic's Partition Metadata First

A team wanting to send safely to a specific partition should query the topic's current partition count first rather than assuming a fixed number that might already be stale.

KafkaTemplate exposes access to the underlying partitionsFor call which returns exactly this metadata and lets a send decision be validated against reality before it ever happens.

---

## 10. An Alternative To Hardcoding: Deriving The Partition

Rather than hardcoding a fixed number a team can compute a partition dynamically such as always picking partition zero for a specific well known category while letting everything else hash normally.

> 💡 **Think**
> 
> A team wants every record for a specific VIP customer id to land on a dedicated partition while every other customer uses normal key based hashing. Is explicit partitioning or a custom partitioner the better fit.

A custom partitioner is the better fit here. Custom partitioner already showed how to branch logic based on the key itself and handles this mixed routing case far more cleanly than hardcoding one explicit partition number per send call.

---

## 11. Explicit Partitioning And Rebalancing

Consumer scaling already explained how partitions get reassigned across consumer instances during a rebalance. Explicit partitioning on the producer side has no effect on that process whatsoever.

A producer sending to a fixed partition and a consumer group rebalancing across that same partition are two entirely separate concerns that never interact directly with each other.

---

## 12. Explicit Partitioning In A Multi Producer Setup

Two different producers both explicitly targeting the same partition can interleave their records freely and Kafka makes no attempt to separate or order them based on which producer sent what.

A team relying on explicit partitioning across multiple producer instances should account for this interleaving rather than assuming one producer's records will stay grouped together.

---

## 13. Reading Back From A Known Partition

A consumer can be manually assigned to read only a specific partition using Spring Kafka's manual assignment support and pairs naturally with a producer that explicitly targets that same partition.

This manual assignment approach differs from the normal consumer group behavior covered throughout Module 8 since it skips automatic partition assignment entirely in favor of a fixed deliberately chosen partition.

---

## 14. Common Mistakes When Sending To A Specific Partition

Hardcoding a partition number without checking the topic's actual partition count is the single most common mistake and it surfaces only once a topic gets resized months later.

Using an explicit partition as a substitute for a proper key based strategy rather than for a genuinely special case often creates a maintenance burden that a plain key would have avoided entirely.

Forgetting that manual partition assignment defeats Kafka's own load balancing is another common oversight especially when every record ends up routed to the exact same hardcoded partition by mistake.

---

## 15. Documenting An Intentional Partition Override

A code comment explaining exactly why a specific partition number was chosen saves a future team member from either removing it accidentally or assuming it was a random unexplained decision.

Naming the partition through a well labeled constant rather than a bare literal number also makes the intent far clearer at every call site that uses it.

---

## 16. Explicit Partitioning During A Migration

A team migrating data from an old system sometimes uses explicit partitioning temporarily to preserve a known ordering guarantee from the old system while the new pipeline stabilizes.

Once the migration finishes and the new pipeline proves stable most teams remove this temporary override and switch back to normal key based routing.

---

## 17. Explicit Partitioning Versus Sticky Partitioning

Producer batching already covered how keyless sends benefit from a sticky partitioning strategy that briefly favors one partition to build larger batches. Explicit partitioning achieves a similar single partition effect but permanently and deliberately rather than as a temporary batching optimization.

---

## 18. A Word On Overusing This Feature

A codebase littered with explicit partition numbers scattered across many unrelated send calls is usually a sign the underlying key strategy needs rethinking rather than papering over with more manual overrides.

---

## 19. A Quick Recap

Sending to specific partition bypasses the normal hash based routing entirely by naming a partition number directly on a ProducerRecord. This is a deliberate override best reserved for testing or a genuinely special routing need rather than everyday sends.

Async callbacks comes up next and shifts attention from where a record lands to what happens after the broker actually responds.

---

## 20. Common Questions

#### 1. Does Setting An Explicit Partition Require Removing The Key

No both can be set together. The key still travels with the record even though it no longer influences where that record actually lands.

#### 2. Can An Explicit Partition Number Be Negative Or Out Of Range

No a partition number must be a valid existing partition index. An invalid number causes the send to fail rather than falling back to hash based routing.

#### 3. Does Kafka Validate The Partition Number Before Or After The Network Call

Typically before since the client already knows the topic's partition metadata and can reject an invalid partition locally without ever reaching the broker.

#### 4. Is Explicit Partitioning Common In Everyday Production Code

No most production sends rely on key based routing. Explicit partitioning stays a niche tool reserved for testing or a narrow set of special cases.

#### 5. Does Explicit Partitioning Affect Consumer Group Assignment In Any Way

No consumer group assignment works entirely independently of how a producer chose to send a record. A consumer simply reads whichever partitions it gets assigned regardless of how those partitions filled up.

#### 6. Can Explicit Partitioning Be Combined With Async Callbacks

Yes. An explicit partition number and an onSuccess or onFailure callback work together exactly the same way they would on any other send call with no special interaction between the two.

---

Sending to specific partition is a precise tool for a narrow set of situations. Async callbacks returns focus to the far more common concern of confirming a send actually succeeded.

