# What if DB replication lag increases?

*HLD › Storage*

Difficulty: **Medium** · Read: 8 min · Tags: replication, lag, routing

> Monitoring replication lag, routing reads to primary when lag exceeds threshold, parallel replication tuning.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-replication-lag

#### **Interviewer:**

What if database replication lag increases?

#### **Himanshu:**

Replication lag is the delay between a write being committed on the primary and that same write appearing on the replicas. When the lag increases, replicas fall further behind, so reads served from them return older data, and failover becomes riskier.

When lag grows we usually see:

- reads from replicas return stale data for longer
- users notice that their changes appear late
- if the primary fails, a lagging replica is promoted and recent writes can be lost
- the system slowly drifts toward inconsistency

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a head office that makes decisions and several branch offices that copy those decisions into their own records. If a branch is busy and copies updates slowly, its records stay out of date, and anyone reading from that branch gets old information until it catches up.

The primary is the head office and the replicas are the branches. Replication lag is simply how far behind the branches are.

#### **Interviewer:**

What causes replication lag to increase?

#### **Himanshu:**

- a sudden burst of writes on the primary that replicas cannot apply fast enough
- replicas running on weaker hardware or competing with heavy read traffic
- long running transactions or large batch updates
- network latency or saturation between the primary and the replicas
- single threaded replication that applies changes slower than they arrive

#### **Interviewer:**

How do you reduce or handle replication lag?

#### **Himanshu:**

- give replicas enough resources so they can apply changes faster
- smooth write bursts by batching or queuing instead of sending sharp spikes
- route reads that need fresh data to the primary, and only lag tolerant reads to replicas
- use parallel replication so changes apply on multiple threads
- shard the data so each primary handles a smaller share of writes
- monitor lag and stop sending reads to a replica once its lag crosses a threshold

#### **Interviewer:**

How does replication lag affect failover?

#### **Himanshu:**

This is the dangerous part. If the primary crashes and we promote a replica that was behind, every write that had not replicated yet is lost. To protect against this we can use semi synchronous replication, where the primary waits for at least one replica to confirm a write before treating it as committed. That bounds how much data we can lose, at the cost of slightly slower writes.

#### **Interviewer:**

How do you detect it?

#### **Himanshu:**

- track the replication lag metric for every replica
- alert when lag crosses a safe threshold
- watch write throughput on the primary for spikes
- automatically remove a lagging replica from the read pool

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Replication lag is the delay before writes reach the replicas. When it grows, reads get staler and failover can lose data.

To handle it I would:

- give replicas enough resources and use parallel replication
- smooth write bursts and shard heavy write load
- send fresh reads to the primary and lag tolerant reads to replicas
- use semi synchronous replication to bound data loss on failover
- monitor lag and pull lagging replicas out of rotation

The aim is to keep lag small and predictable, so replicas stay useful for reads and safe for failover.
