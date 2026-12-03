# What if network partition happens?

*HLD › Scalability*

Difficulty: **Hard** · Read: 11 min · Tags: cap-theorem, partition-tolerance, reconciliation

> CAP theorem trade-offs, handling partition with degraded mode, offline queuing, and reconciliation after partition heals.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-network-partition

#### **Interviewer:**

What if a network partition happens?

#### **Himanshu:**

A network partition happens when different parts of a distributed system cannot communicate with each other because of a network failure.

The servers may still be running normally, but communication between them breaks.

This is a serious problem in distributed systems because services may start making decisions without knowing the state of other servers.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a distributed banking system running across multiple data centers.

Normally, all servers continuously communicate and keep data synchronized.

Now suppose a network issue happens between two regions.

Both sides are still alive, but they cannot talk to each other anymore.

Now one side may think:  
“The other servers are down.”

At the same time, the other side may think the exact same thing.

Now both partitions may start processing requests independently.

This can create different versions of the same data.

#### **Interviewer:**

Why is this dangerous?

#### **Himanshu:**

Because data consistency can break.

For example, both partitions may allow updates on the same bank account independently.

Later, when the network recovers, the system may have conflicting data and may not know which version is correct.

This can create:

- inconsistent records
- duplicate operations
- conflicting updates

So network partitions can seriously affect reliability.

#### **Interviewer:**

Is this related to the CAP theorem?

#### **Himanshu:**

Yes.

Network partition is one of the core ideas behind the CAP theorem.

CAP theorem says that during a network partition, a distributed system must choose between:

- consistency
- or availability

Because partition tolerance is unavoidable in distributed systems.

Some systems prefer consistency and temporarily reject requests.

Other systems prefer availability and continue serving requests even if temporary inconsistencies happen.

#### **Interviewer:**

Can you explain consistency vs availability in a simple way?

#### **Himanshu:**

Sure.

Suppose a banking system prioritizes consistency.

During a partition, some servers may stop processing transactions until communication is restored.

This reduces the risk of incorrect balances.

Now imagine a social media system.

It may prioritize availability instead.

Even during partition, users can continue posting or viewing content, although some data may temporarily become inconsistent.

Different systems make different trade-offs depending on business needs.

#### **Interviewer:**

So how do companies handle network partitions?

#### **Himanshu:**

There is no perfect way to completely avoid partitions because network failures are normal in distributed systems.

Instead, systems are designed to handle them safely using:

- replication
- quorum-based decisions
- retries
- leader election
- eventual consistency

The goal is to recover safely once communication returns.

#### **Interviewer:**

What is quorum in this context?

#### **Himanshu:**

Quorum means a majority of nodes must agree before an operation succeeds.

For example, if data exists on multiple replicas, a write may succeed only if most replicas confirm it.

This helps reduce inconsistencies during partitions.

#### **Interviewer:**

Can network partitions also create split-brain problems?

#### **Himanshu:**

Yes.

Split-brain happens when two isolated parts of the system both believe they are the leader.

Now both sides may process requests independently.

This can create conflicting updates and serious consistency problems.

That is why distributed systems use strong leader election and consensus mechanisms carefully.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

While working with distributed services, I saw temporary communication failures between services causing retries and inconsistent states for short durations.

We handled this by adding proper timeout handling, retries, monitoring, and idempotent processing.

This helped the system recover safely once connectivity returned.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, network failures are expected, not exceptional.

So systems should always be designed assuming communication between services can break at any time.

The real challenge is not avoiding partitions completely.

The real challenge is handling them safely while keeping the system reliable and recoverable.
