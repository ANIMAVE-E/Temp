# What if split-brain problem occurs?

*HLD › Storage*

Difficulty: **Hard** · Read: 12 min · Tags: split-brain, quorum, stonith

> Network partition handling, quorum-based writes, fencing tokens, STONITH, and tie-breaking mechanisms.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-split-brain

#### **Interviewer:**

What if a split-brain problem occurs?

#### **Himanshu:**

A split-brain problem happens when two different nodes or servers in a distributed system both believe they are the primary leader at the same time.

As a result, both nodes may start processing requests independently.

This is a very dangerous situation because it can create conflicting updates and data inconsistency across the system.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a distributed database cluster with one primary server and multiple replicas.

Normally:

- the primary handles writes
- replicas follow the primary

Now suppose a network partition happens.

The replicas temporarily lose communication with the primary server.

Because communication is broken, another node may assume:  
“The primary is down, so I should become the new leader.”

At the same time, the original primary is still alive and also thinks it is the leader.

Now two leaders exist simultaneously.

Both may start accepting writes independently.

This creates conflicting versions of data.

#### **Interviewer:**

Why is split-brain considered so dangerous?

#### **Himanshu:**

Because both leaders may process different updates at the same time.

For example:

- one leader updates account balance to one value
- another leader updates it differently

Now when the network recovers, the system may not know which version is correct.

This can create:

- inconsistent data
- duplicate operations
- corruption of business state

And recovering from such conflicts can become very difficult.

#### **Interviewer:**

What usually causes split-brain problems?

#### **Himanshu:**

The most common cause is network partition.

But it can also happen because of:

- delayed heartbeats
- slow communication
- timeout misconfiguration
- node failures

In distributed systems, temporary communication failures are very common, so systems must always be designed assuming such situations can happen.

#### **Interviewer:**

So how do distributed systems prevent split-brain?

#### **Himanshu:**

Distributed systems usually use consensus mechanisms like:

- Raft
- Paxos
- ZooKeeper

These systems ensure that only one valid leader can exist at a time.

They use concepts like quorum and majority voting before electing a leader.

For example, a node may become leader only if the majority of servers agree.

#### **Interviewer:**

What is quorum here?

#### **Himanshu:**

Quorum means a minimum majority of nodes must agree before leadership is accepted.

For example, in a 5-node cluster, at least 3 nodes may be required to elect a leader.

This prevents isolated nodes from incorrectly becoming leaders during network failures.

#### **Interviewer:**

Can systems sacrifice availability to avoid split-brain?

#### **Himanshu:**

Yes.

Many systems temporarily stop accepting writes during uncertainty to maintain consistency.

For example, if a node cannot confirm majority agreement, it may refuse to act as leader.

This may reduce availability for a short time, but it helps avoid dangerous data inconsistency.

#### **Interviewer:**

Have you seen something similar in real projects?

#### **Himanshu:**

Yes.

While working with distributed scheduling systems, we used leader election to ensure only one node executed critical jobs.

During temporary communication issues, there were situations where unnecessary re-elections happened.

We solved it by improving heartbeat handling, timeout tuning, and monitoring around leader transitions.

This reduced instability significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, communication failures are unavoidable.

So systems should never assume network communication is always reliable.

Strong leader election, quorum-based decisions, and proper consensus mechanisms are extremely important to prevent split-brain situations and maintain data consistency.
