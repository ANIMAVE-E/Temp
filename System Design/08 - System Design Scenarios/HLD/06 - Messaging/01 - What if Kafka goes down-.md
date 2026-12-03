# What if Kafka goes down?

*HLD › Messaging*

Difficulty: **Hard** · Read: 11 min · Tags: kafka, replication, isr

> Kafka replication, ISR, leader election, consumer lag recovery, and fallback to synchronous writes.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-kafka-goes-down

#### **Interviewer:**

What if Kafka goes down in your system?

#### **Himanshu:**

Kafka usually sits at the center of an event driven system, carrying messages between producers and consumers. If Kafka goes down, producers cannot publish new events and consumers cannot read them, so the asynchronous flows that depend on it stall. How bad this is depends a lot on how Kafka was set up and how the producers handle failure.

When Kafka is unavailable we usually see:

- producers fail to send and must buffer, retry, or drop messages
- consumers stop receiving new events and processing falls behind
- downstream work like notifications, analytics, or syncing pauses
- if producers are not careful, messages can be lost during the outage

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of Kafka as a postal system between offices. Producers are offices dropping letters into the post, and consumers are offices receiving them. If the postal system stops, letters cannot move. Senders must hold their letters and wait, and if they have nowhere to keep them, some letters get lost.

Kafka is that postal system, and the messages are the letters waiting to be delivered.

#### **Interviewer:**

How do you make the system resilient when Kafka goes down?

#### **Himanshu:**

First I make Kafka itself highly available, then I make producers and consumers tolerant of failure.

- run Kafka as a cluster of multiple brokers with replicated partitions, so losing one broker does not lose data
- set a replication factor of at least three and require acknowledgement from multiple replicas before a write counts as successful
- have producers buffer and retry with backoff so a short outage does not drop messages
- spill to a durable local store or fallback queue if the outage is long
- make consumers idempotent so replaying messages after recovery does not cause duplicates

#### **Interviewer:**

How does replication protect messages?

#### **Himanshu:**

Each Kafka partition has several copies on different brokers, one leader and several followers. Producers can require that a write is acknowledged by multiple replicas before it is treated as committed. If the leader broker dies, a follower that already has the data is promoted, so no committed message is lost. This is what keeps a single broker failure from becoming data loss.

#### **Interviewer:**

What should producers do during an outage?

#### **Himanshu:**

A producer should never assume a send always works. It should retry with backoff, and if Kafka stays down, buffer messages up to a limit and then spill to a durable local store or a fallback queue. Once Kafka recovers, it flushes the buffered messages. The key is to never silently drop an event that the business cares about.

#### **Interviewer:**

How do you detect it?

#### **Himanshu:**

- monitor broker health, under replicated partitions, and consumer lag
- alert when producers see send failures or retries spike
- track whether the cluster has lost the leader for any partition
- watch producer buffer sizes so you know when they are close to overflowing

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

If Kafka goes down, event flows stall and messages can be lost unless the system is built for it.

To stay resilient I would:

- run Kafka as a replicated cluster of brokers with a replication factor of at least three
- require acknowledgement from multiple replicas before treating a write as committed
- make producers buffer and retry, then spill to durable storage during long outages
- make consumers idempotent so replays are safe
- monitor broker health and consumer lag closely

The goal is that a broker failure causes a brief pause at worst, not lost data or a broken system.
