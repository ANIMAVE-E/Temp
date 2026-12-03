# Kafka for System Design

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/kafka-for-system-design

An auto rickshaw booking company in Durgapur runs about 2 lakh rides a day across West Bengal. When a ride ended the trip service called billing and driver payouts and analytics and the fraud check one after another. Each call was a direct HTTP request.

The system worked until the first big festival. Traffic tripled during Durga Puja. Analytics slowed down and every ride end waited for it. When the payout service went down for an hour the trip service could not reach it so those payouts were simply lost. Adding a new consumer meant changing the trip service code. Replaying yesterday's rides into a new fraud model was impossible because nothing stored them in order.

The team put **Apache Kafka** in the middle. The trip service now writes each event to a Kafka topic and moves on. Billing and payouts and analytics each read the topic at their own pace. When payouts went down again events waited safely in Kafka and were processed when it came back. The new fraud model replayed the last 7 days of rides in an afternoon.

![The trip service produces to a topic named trip-events with 6 partitions on 3 brokers and three consumer groups named billing and driver payouts and analytics each read the topic independently](../images/kafka-for-system-design/overview.png)

*One topic feeds many independent consumer groups*

This topic explains **Kafka for system design**. You will learn how Kafka stores data as a log and how topics and partitions and offsets work. You will also learn how consumer groups share work and how replication keeps data safe. Finally you will see how to choose partition counts and keys and when Kafka is the wrong choice.

---

## 1. What Is Kafka?

Kafka is a distributed log. Producers append records to the end of a log and consumers read from any position they choose. Records are not deleted when read. They stay for a configured retention period such as 7 days.

LinkedIn built Kafka in 2010 to move activity data between systems and gave it to the Apache Software Foundation in 2011. Today it is one of the most common backbones for event driven systems. It differs from a classic queue in one key way. A queue hands each message to one consumer and then forgets it. Kafka keeps the log and lets many readers each keep their own place.

> 💡 **Think of a Newspaper Archive**
> 
> A library keeps every day's newspaper in order on a long shelf. Anyone can walk in and start reading from any date. One reader is on last Monday. Another is on today. A researcher starts from last year.
> 
> Reading a paper does not remove it from the shelf. The library only clears papers older than a set number of years. Each reader keeps a bookmark showing where they stopped.
> 
> **Kafka is that archive. The shelf is the log and each reader's bookmark is an offset.**

---

## 2. Core Concepts

A handful of terms explain nearly everything Kafka does.

| Term | Meaning | Durgapur Example |
|---|---|---|
| Broker | A Kafka server that stores data | 3 brokers in the cluster |
| Topic | A named stream of records | trip-events |
| Partition | An ordered log that holds part of a topic | 6 partitions |
| Offset | The position of a record in a partition | Record 120 in partition 0 |
| Producer | Writes records to topics | Trip service |
| Consumer | Reads records from topics | Billing service |
| Consumer group | Consumers that share the work of reading a topic | Billing has 3 instances in one group |
| Key | A value that decides the partition | Trip id or driver id |

### 2.1 Records

Each record has a key and a value and a timestamp and optional headers. The value is usually JSON or Avro or Protobuf. Kafka does not care what is inside. It treats the value as bytes. The **Schema Registry and Schema Evolution** topic explains how teams agree on the shape.

---

## 3. Partitions and Offsets

A topic is split into partitions so that it can grow beyond one machine and be read in parallel. Each partition is an ordered list of records. New records go to the end. Each record gets the next offset number.

### 3.1 How the Partition Is Chosen

- **With a key:** Kafka hashes the key and picks a partition. The same key always goes to the same partition.
- **Without a key:** records are spread across partitions in batches for balance.
- **Custom partitioner:** code can choose a partition by any rule.

Order is guaranteed only within one partition. All events for trip 77 use key trip 77 so they land in one partition and arrive in order. Events for different trips may be read in any order relative to each other. The **Message Ordering** topic goes deeper into ordering.

### 3.2 Offsets and Commits

A consumer tracks the offset it has finished in each partition and saves it in a special Kafka topic. This is called **committing** the offset. After a crash the consumer resumes from the last committed offset. It can also rewind to replay old records or jump to the latest to skip them.

---

## 4. Consumer Groups

Consumers that share a group id split the partitions of a topic between them. Each partition goes to exactly one consumer in the group. Different groups read the same topic independently.

![Six partitions of different lengths are shared among three consumers in one group where consumer 1 reads partitions 0 and 1 and consumer 2 reads partitions 2 and 3 and consumer 3 reads partitions 4 and 5](../images/kafka-for-system-design/partitions.png)

*Each partition is read by one consumer in the group*

| Consumers in Group | With 6 Partitions |
|---|---|
| 1 | One consumer reads all 6 |
| 3 | Each reads 2 |
| 6 | Each reads 1 |
| 8 | 6 work and 2 sit idle |

The partition count sets the maximum parallelism of a group. Plan it with future growth in mind. When a consumer joins or leaves Kafka moves partitions between consumers. This is a **rebalance**. Older rebalances paused the whole group. Cooperative rebalancing in newer versions moves only the partitions that need to move.

### 4.1 Consumer Lag

**Lag** is the gap between the newest offset in a partition and the offset a group has committed. Rising lag means consumers cannot keep up. It is the single most important Kafka metric to watch. Fix it by adding consumers up to the partition count or by making processing faster.

---

## 5. Durability and Replication

Each partition is copied to several brokers. One copy is the **leader** and handles reads and writes. The others are **followers** that copy the leader. Copies that are fully caught up form the **in sync replica** set or ISR.

![The producer sends trip 77 ended to the leader on broker 1 with acks all and the leader replicates the record to the follower on broker 2 which stores it and once both replicas are in sync the write is committed and the producer is acknowledged at offset 120](../images/kafka-for-system-design/replication.png)

*A write is safe once all in sync replicas have it*

### 5.1 Producer Acknowledgements

| acks Setting | Producer Waits For | Risk |
|---|---|---|
| 0 | Nothing | Records lost silently |
| 1 | The leader only | Lost if the leader dies before followers copy |
| all | All in sync replicas | Safest with a small latency cost |

A common safe setup is replication factor 3 with min.insync.replicas set to 2 and acks set to all. A write then survives the loss of any one broker. If two brokers are down the topic refuses writes rather than risk losing data. The **Data Durability and Replication** topic explains these trade offs.

### 5.2 Leader Election

If a leader broker fails a follower from the ISR becomes the new leader. Clients learn about the change and carry on. Older Kafka used ZooKeeper for this coordination. Kafka 3.3 and later use **KRaft** where Kafka runs its own Raft based controller. Kafka 4.0 removed ZooKeeper completely. The **Leader Election** topic covers the general idea.

---

## 6. Why Kafka Is Fast

Kafka handles millions of records a second on modest hardware. A few design choices explain the speed.

- **Sequential writes:** appending to a log is far faster than random disk writes.
- **Page cache:** Kafka lets the operating system cache recent data in memory.
- **Zero copy:** data moves from disk to network without passing through application memory.
- **Batching:** producers and consumers move many records per request.
- **Compression:** whole batches are compressed with lz4 or zstd.

Batching is a dial between latency and throughput. A producer that waits 10 ms to fill a batch sends far fewer requests. The **Message Batching** topic explains how to tune it.

---

## 7. Delivery Guarantees

Kafka supports all three delivery levels depending on settings.

| Guarantee | How | Typical Use |
|---|---|---|
| At most once | Commit the offset before processing | Metrics where loss is acceptable |
| At least once | Commit after processing | The common default |
| Exactly once | Idempotent producer plus transactions | Kafka to Kafka stream processing |

Exactly once inside Kafka relies on an **idempotent producer** that numbers its batches so brokers drop duplicates and on **transactions** that write output and commit offsets together. Effects outside Kafka such as charging a card still need idempotent consumers. The **Message Delivery Semantics** and **Exactly-Once Processing Semantics** topics explain why.

---

## 8. Retention and Compaction

Kafka keeps data based on rules and not on whether it was read.

| Policy | How It Works | Good For |
|---|---|---|
| Time | Delete segments older than a set time such as 7 days | Event streams |
| Size | Delete oldest data when a partition passes a size | Bounded disk use |
| Compaction | Keep only the latest record for each key | Current state such as driver locations |
| Tiered storage | Move old segments to object storage | Long history at low cost |

Compacted topics act like a table of latest values. A new service can read the whole topic to build its current state. The **Message Retention** topic covers these options in detail.

---

## 9. Designing With Kafka

A few choices made early shape how well Kafka serves you.

### 9.1 Choosing Keys

- Pick a key whose events must stay in order such as trip id or account id.
- Avoid keys with very uneven traffic. One giant customer as a key makes one hot partition.
- Avoid null keys if order matters.

### 9.2 Choosing Partition Counts

A simple rule is to take the target throughput and divide by what one consumer can handle. If you need 30 MB a second and one consumer handles 5 MB then you need at least 6 partitions. Add room for growth because adding partitions later changes which partition each key maps to and breaks ordering for keys during the change.

### 9.3 Topic Design

- **One topic per event type or entity:** trip-events and payment-events.
- **Name clearly:** domain then entity then version such as mobility.trip.v1.
- **Plan for errors:** a dead letter topic for records that fail again and again. The **Dead Letter Queues** topic explains how.

---

## 10. The Kafka Ecosystem

Kafka is more than the broker.

| Tool | Purpose |
|---|---|
| Kafka Connect | Ready made connectors to and from databases and S3 and search |
| Debezium | Change data capture from databases into Kafka |
| Kafka Streams | A Java library for stream processing |
| ksqlDB | Stream processing written in SQL |
| Schema Registry | Stores and checks Avro and Protobuf schemas |
| MirrorMaker 2 | Copies topics between clusters and regions |

Managed services such as Confluent Cloud and Amazon MSK and Aiven remove most of the work of running brokers. The **Streaming Engines** topic compares stream processors.

---

## 11. When Kafka Is the Wrong Choice

Kafka is powerful but not always the right tool.

| Need | Better Fit |
|---|---|
| Simple task queue with few messages | SQS or RabbitMQ |
| Per message delays and priorities | RabbitMQ or a scheduler |
| Request and reply with low latency | Direct HTTP or gRPC |
| Millions of tiny topics | Pulsar or a database |
| Small team with no ops capacity | A managed queue |

The **RabbitMQ vs SQS vs SNS vs Pulsar** topic compares brokers side by side.

---

## 12. A Worked Example

Here is the Durgapur system in numbers.

> 💡 **Dry Run**
> 
> - **Load:** 2 lakh rides a day with about 10 events each is 20 lakh events a day.
> - **Peak:** festival evenings reach about 300 events a second.
> - **Size:** about 1 KB per event so about 2 GB a day.
> - **Retention:** 7 days times 2 GB times 3 replicas is about 42 GB of disk.
> - **Partitions:** 6 partitions keyed by trip id so each trip stays in order.
> - **Consumers:** billing runs 3 instances and each reads 2 partitions.
> - **Durability:** replication factor 3 and min in sync replicas 2 and acks all.
> - **Outage test:** payouts stopped for 1 hour and lag rose to about 80,000 events. It caught up in about 6 minutes after restart.
> - **Replay:** the new fraud model read 7 days or about 1.4 crore events in about 3 hours.

| Measure | Direct HTTP Calls | Kafka |
|---|---|---|
| Ride end waits for consumers | Yes | No |
| Events lost during payout outage | About 8,000 | None |
| Adding a consumer | Change the trip service | Start a new group |
| Replay history | Not possible | 7 days available |
| New thing to run | Nothing | A 3 broker cluster |

---

## 13. Real World Examples

Kafka runs at very large scale.

| Company | Use |
|---|---|
| LinkedIn | Created Kafka and processes trillions of messages a day |
| Uber | Trip and pricing events across many services |
| Netflix | Keystone pipeline for event data |
| Zomato and Swiggy | Order and delivery event streams |
| Goldman Sachs and many banks | Trade and payment events |

---

## 14. Common Mistakes

These mistakes cause most Kafka trouble.

- **Too few partitions:** consumers cannot scale past the partition count.
- **Hot keys:** one busy key overloads one partition.
- **acks set to 1 for critical data:** records vanish when a leader dies.
- **Committing before processing:** a crash skips records.
- **Ignoring lag:** consumers fall days behind unnoticed.
- **Huge messages:** big payloads slow everyone. Use the **Claim Check Pattern**.
- **Adding partitions casually:** key to partition mapping changes.
- **Using Kafka as a request and reply bus:** it adds latency and complexity.

---

## 15. Questions Interviewers Ask

Kafka appears in most event driven designs.

- **What is Kafka?** A distributed and replicated log for streams of records.
- **How is it different from a queue?** Records stay after reading and many groups read independently.
- **What is a partition?** An ordered log that holds part of a topic and allows parallel reads.
- **How is order guaranteed?** Only within a partition so use a key for related events.
- **What is a consumer group?** Consumers that split partitions so each is read by one member.
- **What is lag?** How far a group is behind the newest record.
- **How do you avoid losing data?** Replication factor 3 and min in sync replicas 2 and acks all.
- **How many partitions should a topic have?** Target throughput divided by one consumer's throughput plus room to grow.

> **Golden Rule**
> 
> Think of Kafka as a durable shared log. Pick keys for order and partitions for parallelism and watch lag more closely than any other number.

---

## 16. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Kafka | Distributed and replicated log |
| Topic | Named stream split into partitions |
| Partition | Ordered log and unit of parallelism |
| Offset | Position in a partition |
| Key | Same key goes to the same partition |
| Consumer group | Each partition to one member |
| Lag | Most important metric |
| Replication | Leader and followers and ISR |
| Safe writes | acks all with min ISR 2 of 3 |
| Coordination | KRaft replaces ZooKeeper |
| Retention | Time or size or compaction |
| Wrong fit | Small task queues and request reply |
