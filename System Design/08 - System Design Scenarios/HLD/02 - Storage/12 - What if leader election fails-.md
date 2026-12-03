# What if leader election fails?

*HLD › Storage*

Difficulty: **Hard** · Read: 12 min · Tags: raft, leader-election, fencing-token

> Raft consensus, ZooKeeper-based election, fencing tokens, split-brain detection, and manual override procedures.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-leader-election-fails

#### **Interviewer:**

What if leader election fails?

#### **Himanshu:**

If leader election fails, then distributed systems may not know which node should act as the main coordinator or leader.

This can create serious problems because many distributed systems depend on a leader node to manage coordination, writes, scheduling, or decision-making.

Without a proper leader:

- requests may stop processing
- multiple nodes may behave like leaders
- data consistency issues may happen
- the system may become unstable

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a distributed database cluster.

Normally, one server acts as the leader and handles write operations.

Other servers follow the leader and replicate data.

Now suppose the leader crashes.

The cluster starts leader election to choose a new leader.

But because of network issues or communication failures, election does not complete properly.

Now different servers may become confused about who the real leader is.

Some nodes may stop accepting writes, while others may incorrectly think they are the leader.

This can create inconsistent data and service disruption.

#### **Interviewer:**

What is the biggest danger if leader election fails?

#### **Himanshu:**

One major danger is split-brain.

Split-brain happens when two different nodes both believe they are the leader at the same time.

Now both leaders may accept writes independently.

As a result:

- conflicting updates may happen
- replicas may diverge
- data consistency becomes difficult

This is one of the most dangerous situations in distributed systems.

#### **Interviewer:**

Why can leader election fail in real systems?

#### **Himanshu:**

There are many reasons.

For example:

- network partitions
- slow communication
- node crashes
- timeout misconfiguration
- delayed heartbeats

Sometimes nodes cannot communicate properly, so they cannot agree on who should become the leader.

And because distributed systems are spread across networks, such failures are very common.

#### **Interviewer:**

So how do systems handle leader election safely?

#### **Himanshu:**

Distributed systems usually use consensus algorithms like:

- Raft
- Paxos
- ZooKeeper-based coordination

These algorithms help nodes agree on a single leader safely even during failures.

They use concepts like:

- majority voting
- heartbeats
- quorum

to reduce conflicts and avoid split-brain situations.

#### **Interviewer:**

What role does quorum play here?

#### **Himanshu:**

Quorum means a majority of nodes must agree before leadership is accepted.

For example, in a 5-node cluster, at least 3 nodes may be required to elect a leader.

This helps prevent multiple leaders from getting elected during network failures.

#### **Interviewer:**

What happens during the time no leader exists?

#### **Himanshu:**

Some systems temporarily stop write operations until a new leader is elected safely.

This helps maintain consistency.

During this period:

- writes may fail temporarily
- some requests may timeout
- system availability may reduce briefly

But this is usually safer than allowing inconsistent writes.

#### **Interviewer:**

Have you seen anything similar in real projects?

#### **Himanshu:**

Yes.

While working with distributed job scheduling systems, we used leader election to ensure only one node executed critical scheduled tasks.

We had situations where temporary network issues delayed heartbeat communication, causing unnecessary re-elections.

We solved it by tuning timeout settings carefully and improving monitoring around leader changes.

That made the system much more stable.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Leader election is one of the most important coordination mechanisms in distributed systems.

Failures during election can create instability, split-brain, and consistency problems.

So systems should always use reliable consensus mechanisms and carefully handle network failures, timeouts, and recovery scenarios to ensure only one valid leader exists at a time.
