# Sending with key

*Kafka A to Z › Spring Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-13-spring-kafka-producer/kafka-a-to-z-sending-with-key

Sending with key means passing a record key into send so Kafka can decide which partition that record actually belongs on. What does the key actually control. It drives a hash function that routes every record with the same key to the exact same partition every single time.

Sending messages already touched on keyless sends briefly and mentioned that a key changes how partitioning works. This topic is the full explanation of exactly how and why that happens.

This is the third topic in Module 13. Sending to specific partition comes right after this one and covers the rarer case of bypassing the key based hash entirely.

---

## 1. How A Key Decides The Partition

Default partitioner already covered this hashing behavior for the plain Kafka client. Spring Kafka's KafkaTemplate relies on the exact same underlying logic with no changes at all.

![A record key passed through a hash function producing a partition number where the same key always lands on the same partition](../images/kafka-a-to-z-sending-with-key/1789802662065-371537594.png)

*This hash is deterministic. The same key string always produces the same partition number as long as the topic's partition count stays unchanged.*

Message ordering already explained why this matters. Kafka only guarantees order within a single partition and grouping related records onto the same partition through a shared key is what actually preserves their relative order.

---

## 2. Watching A Keyed Send End To End

Following one send call with a key attached shows exactly where that key gets used along the way from application code to the broker.

![OrderService calling send with orders topic order id key and value then KafkaTemplate hashing the order id to a partition then every event for that order id landing on the same partition before an acknowledgement returns](../images/kafka-a-to-z-sending-with-key/1789802662749-996655973.png)

*The hashing step happens entirely inside the client before any network call is even made. The broker never has to decide which partition a keyed record belongs on since that decision already happened on the sending side.*

---

## 3. Keyed Versus Keyless Sends

A record with a key uses the hash based partitioning this topic describes. A record with no key falls back to the round robin style spreading Sending messages already briefly mentioned.

![A key present branch leading to hash based partitioning where the same key always lands on the same partition and a key absent branch leading to round robin partitioning where ordering is not guaranteed](../images/kafka-a-to-z-sending-with-key/1789802662963-853384909.png)

*Neither approach is universally better. A keyless send spreads load more evenly across partitions while a keyed send sacrifices some of that evenness in exchange for a real ordering guarantee.*

> 💡 **Think**
> 
> A topic has six partitions and every single record sent uses the exact same key. How many of those six partitions actually receive any data.

Just one. Every record with the same key always hashes to the same single partition so the other five partitions stay completely empty no matter how much data gets sent.

---

## 4. Choosing What To Use As A Key

A key should represent whatever entity needs its events kept in order relative to each other and different applications reasonably pick different fields depending on what that entity actually is.

![Three key choices: order id grouping all order events together and customer id grouping all customer events together and a composite key grouping by more than one field at once](../images/kafka-a-to-z-sending-with-key/1789802663063-654134334.png)

*Order id is the natural choice for an order processing pipeline since every event about one specific order needs to stay in the exact sequence it happened.*

Customer id can make more sense for a different kind of pipeline such as one tracking a customer's overall activity across many different orders rather than the details of any single order.

---

## 5. Using An Enum Or Constant As A Key

A key drawn from a small fixed set of values such as a region name works fine as long as a team accepts that only as many partitions as there are distinct values will ever receive traffic.

---

## 6. Building A Composite Key

A key does not have to be a single simple value. Concatenating two fields together such as a region code and a customer id produces a composite key that groups records by both dimensions at once.

A team reaching for a composite key should keep its format consistent and well documented since a typo in how it gets built silently breaks the grouping without ever throwing an error.

---

## 7. What Happens When The Partition Count Changes

Adding partitions to an existing topic changes the hash-to-partition mapping for every key going forward. Records for the same key sent before and after that change can land on different partitions.

This is exactly why Partition count already warned against changing partition counts casually on a topic where key based ordering actually matters to downstream consumers.

---

## 8. A Realistic Order Event Example

Picking the order event example back up every event about order 42 including created and updated and shipped uses order 42's id as the key and lands consistently on the exact same partition.

![Order 42 created and order 42 updated and order 42 shipped all landing on partition 2 while order 99 created lands on a different partition 0](../images/kafka-a-to-z-sending-with-key/1789802663210-654491049.png)

*A consumer reading partition 2 sees order 42's full event history in the exact order it happened. Order 99's events stay entirely separate on their own partition.*

---

## 9. A Note On Key Serialization

A key needs a matching key serializer configured the same way a value needs a value serializer. Most everyday keys are plain strings so StringSerializer is the common choice for the key side.

---

## 10. Testing A Keyed Send

The embedded broker testing support Spring Kafka introduction described lets a test send several records with the same key and verify they all land on the same partition as expected.

A narrower unit test can also call the partitioner logic directly to confirm a specific key maps to the partition a team expects without needing a running broker at all.

---

## 11. Keys And Consumer Group Scaling

Consumer scaling already explained that a partition can only be read by one consumer within a group at a time. Since a key locks a record to one partition it also indirectly determines which single consumer instance ever sees that key's records.

A heavily skewed key distribution where a handful of keys carry most of the traffic can leave some consumer instances doing far more work than others even with a healthy number of partitions overall.

---

## 12. Keys And Compaction

A compacted topic relies entirely on the key to decide which records to keep and which to discard since Message replay's own compaction coverage explained that only the latest record per key survives.

> 💡 **Think**
> 
> A compacted topic receives two records with the exact same key but different values one right after the other. Does compaction keep both.

No. Compaction eventually keeps only the newest record for that key and discards the older one. This is exactly why choosing the right key matters even more on a compacted topic than an ordinary one.

---

## 13. Keys And Log Compaction Tombstones

A record with a real key but a null value acts as a tombstone on a compacted topic and marks that key for eventual removal rather than storing an actual value for it.

---

## 14. Debugging A Suspected Partitioning Problem

A command line tool that prints the partition and offset for each consumed record is the fastest way to confirm whether records for a given key are actually landing where expected.

Comparing the observed partition against a manual hash calculation for that same key quickly reveals whether the problem is the key itself or something else entirely in the pipeline.

---

## 15. Sending With A Key Through The Full ProducerRecord Overload

A key can also be set through the full ProducerRecord constructor alongside a specific partition and headers and a timestamp all at once for cases needing that much combined control.

Most everyday sends never need this level of combined control and stick with the simpler topic plus key plus value overload this topic has focused on throughout.

---

## 16. Common Mistakes When Sending With A Key

Using an inconsistent key format such as sometimes including leading zeros and sometimes not silently breaks grouping since two logically identical keys hash differently as strings.

Assuming a key guarantees global ordering across the whole topic rather than only within its own partition is a common misunderstanding worth correcting early.

Choosing a key with too few distinct values such as a boolean flag concentrates almost all traffic onto just a couple of partitions and defeats the purpose of having many partitions at all.

---

## 17. Keys In A Multi Topic Pipeline

A pipeline moving an order through several topics such as orders and then shipments often reuses the same order id key at every stage so a consumer joining data across topics can match related records easily.

Keeping the key stable across topics also makes future stream processing joins dramatically simpler since a join operation typically relies on matching keys directly.

---

## 18. Revisiting The Partitioner Interface

Custom partitioner already showed how to override the default hash based strategy entirely with custom logic. Sending with a key still works the same way under a custom partitioner since the key simply becomes an input to whatever custom logic replaces the default hash.

Most teams never need this level of customization and stick with the default hash based partitioner this topic has focused on throughout.

---

## 19. Keys And Retention

A key has no direct effect on how long a record is retained on an ordinary time or size based retention topic. Retention policy applies uniformly across every record regardless of its key.

Only a compacted topic treats the key specially for retention purposes by keeping just the newest record per key rather than applying a uniform time or size limit.

---

## 20. A Quick Recap

Sending with key routes every record through a hash function that consistently maps the same key to the same partition and that consistency is exactly what preserves relative ordering for related records. Choosing the right field as a key depends entirely on which entity's events actually need to stay in order.

Sending to specific partition comes up next and covers the less common case of skipping this hash entirely and naming an exact partition by hand.

---

## 21. Common Questions

#### 1. Does A Null Key Behave The Same As An Empty String Key

No. A null key triggers round robin partitioning the same way no key at all does while an empty string is still a real key value and hashes consistently like any other.

#### 2. Can Two Different Keys Ever Hash To The Same Partition

Yes this is completely normal and expected. Many distinct keys can share one partition and each one individually keeps its own relative order within it.

#### 3. Does Sending With A Key Slow Down A Send Call

No the hash calculation is extremely fast and adds no meaningful overhead compared to a keyless send.

#### 4. Can The Key Be A Complex Object Instead Of A Simple String

Yes as long as a matching key serializer is configured. Most teams stick with simple string or numeric keys since they are easier to reason about and debug.

#### 5. Is It Possible To Change A Record's Key After It Has Already Been Sent

No a record is immutable once sent. A correction requires sending a brand new record rather than modifying the original one in place.

#### 6. Does A Key Get Stored Alongside The Value On Disk At The Broker

Yes. The key is stored as part of the record just like the value and headers and remains available to any consumer that later reads that record back.

---

Sending with key is the mechanism behind almost every ordering guarantee a real application actually relies on. Sending to specific partition covers the rarer situation where even this is not enough control.

