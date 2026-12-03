# How would you set up high availability for a stateful Linux service

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-would-you-set-up-high-availability-for-a-stateful-linux-service

#### **Interviewer:**

How would you set up high availability for a stateful service on Linux?

#### **Himanshu:**

Stateful services are much harder than stateless ones since you cannot just spin up an identical replacement. The data has to be replicated or shared.

The approach depends heavily on what kind of state. A database. A file store. Or something else.

#### **Interviewer:**

What are the main patterns for making a stateful service highly available?

#### **Himanshu:**

- Primary replica replication where a primary handles writes and replicas stay in sync
- Shared storage with failover where both nodes can access the same storage but only one is active
- Distributed consensus based clustering where the data itself is replicated across nodes

Each has different tradeoffs around consistency failover speed and operational complexity.

#### **Interviewer:**

How would you handle the actual failover? Detecting that the primary is down and promoting a replica?

#### **Himanshu:**

A cluster manager or a tool like Pacemaker with Corosync handles failure detection through heartbeats between nodes.

When the primary stops responding to heartbeats the cluster manager triggers failover promoting a replica and moving any needed virtual IP.

The tricky part is avoiding split brain where a network partition makes both nodes think they should be primary at the same time.

#### **Interviewer:**

How do you avoid split brain in that scenario?

#### **Himanshu:**

Fencing is the standard answer. Forcibly powering off or isolating the old primary before the new one takes over writes.

A quorum based approach requiring a majority of nodes to agree before a promotion happens is the other common technique.

Without one of these safeguards a network partition can cause two nodes to both accept writes which leads to data divergence.

#### **Interviewer:**

Have you built or operated a highly available stateful service and what surprised you about it?

#### **Himanshu:**

Yes a Postgres primary replica setup with automated failover.

What surprised me was how much of the real difficulty was not the replication itself but the failover automation and testing it under realistic failure conditions.

Killing the primary mid transaction. Simulating network partitions. Not just clean shutdowns.
