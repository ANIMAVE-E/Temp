# CAP Theorem Basics

*DBMS & SQL › Database Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/cap-theorem-basics

The previous topic covered ACID properties, the correctness guarantees a single database gives you. Once a database is spread across multiple servers, a different and important idea comes into play, the CAP theorem.

This topic explains the CAP theorem at a basic level, consistency, availability, and partition tolerance, and why a distributed database cannot have all three at once during a network problem.

![The CAP theorem, consistency, availability, and partition tolerance, with only two available during a partition](../images/cap-theorem-basics/1786026292674-691273053.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a database copied across two data centers, in two different cities, for reliability. One day the network link between the two cities goes down completely. Each data center is still up and can serve requests on its own, but they can no longer talk to each other to stay in sync. The system now has to decide, keep answering requests on both sides and risk giving different answers, or stop answering on one side to guarantee everyone sees the same, correct data.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a network problem splits a distributed system into pieces that cannot talk to each other, you cannot have perfectly consistent data and full availability at the same time, some choice has to be made.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The CAP theorem gives you a clear, honest way to reason about this tradeoff, so a distributed system design makes a deliberate choice instead of an accidental one.

---

## 2. Core Concepts

### 2.1 Consistency

In the CAP theorem, consistency means every server involved returns the same, most recent data for every read.

### 2.2 Availability

Availability means every request gets a response, even if some servers cannot currently reach each other.

### 2.3 Partition tolerance

Partition tolerance means the system keeps working even when the network between some of its servers breaks. Since real networks do fail sometimes, partition tolerance is generally treated as required.

### 2.4 Pick two, during a partition

When a real partition happens, a distributed system must choose between staying fully consistent or staying fully available, it genuinely cannot guarantee both at that moment.

### 2.5 CP and AP systems

A CP system chooses consistency over availability during a partition, rejecting some requests to stay correct. An AP system chooses availability, continuing to answer even if some answers might be slightly stale.

| Choice | Behavior During a Partition |
|---|---|
| CP | Rejects some requests, stays fully correct |
| AP | Keeps answering, may return slightly stale data |

![The network link between two servers breaking, a partition](../images/cap-theorem-basics/1786026294774-88384083.png)

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, reasoning through a partition**
> 
> - A network partition occurs, and some servers can no longer reach each other.
> - The system has to decide, for requests during the partition, whether to stay fully consistent or fully available.
> - A CP-leaning system rejects or delays some requests to avoid giving out incorrect data.
> - An AP-leaning system keeps answering, accepting that some answers might be briefly out of date.
> - Once the partition heals, the system reconciles and returns to normal operation.

![A single server with no possible network partition, able to give both consistency and availability](../images/cap-theorem-basics/1786026299752-170137180.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A system that chooses consistency during a partition will reject some requests rather than risk giving out incorrect, inconsistent data.

![A system choosing consistency during a partition, rejecting some requests to stay correct](../images/cap-theorem-basics/1786026296420-832401091.png)

A system that chooses availability instead keeps answering every request, accepting the risk of returning slightly stale data until the partition heals.

![A system choosing availability during a partition, continuing to answer with possibly stale data](../images/cap-theorem-basics/1786026298079-892305870.png)

This tradeoff connects directly back to the RDBMS versus NoSQL topic, many traditional relational setups lean CP, while many NoSQL systems are built to lean AP.

---

## 5. Examples

### 5.1 A simple example

A single database server with no replicas has no partition to worry about, so CAP does not really apply to it.

### 5.2 A slightly bigger example

A database replicated across two regions must decide its CAP behavior for the case where those regions lose connectivity to each other.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A banking system generally leans toward consistency, it would rather briefly reject a transaction during a rare network partition than risk showing an incorrect balance. A social media like counter, on the other hand, generally leans toward availability, it is fine if the count is briefly a little stale, but the app should never simply stop responding.

---

## 6. Code Implementation

CAP theorem is a design level tradeoff rather than a single SQL feature, but replication settings reflect this choice.

```sql
-- A synchronous replica waits for confirmation, leaning toward consistency.
-- An asynchronous replica does not wait, leaning toward availability.
-- Example: PostgreSQL synchronous replication setting.
ALTER SYSTEM SET synchronous_standby_names = 'replica_1';

-- With this set, a write waits for the replica to confirm before
-- returning success, favoring consistency over raw availability.
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, typically configured to lean CP, favoring consistency.
- Cassandra and DynamoDB, typically leaning AP, favoring availability at scale.
- MongoDB, tunable between the two depending on configuration.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The CAP theorem gives a clear, simple framework for reasoning about distributed system tradeoffs.
- It helps teams make a deliberate, informed choice instead of an accidental one.
- It explains real behavior differences between systems like PostgreSQL and Cassandra.

### 8.2 Limitations

- CAP theorem is a simplified model, real systems often behave with more nuance than a strict two-out-of-three choice.
- It only really applies during an actual network partition, which may be rare in practice.
- It does not tell you how to build the system, only what tradeoff you are facing.

### 8.3 Alternatives to consider

For a genuinely single-server system with no replication, the CAP tradeoff simply does not apply, since there is nothing to partition.

---

## 9. Best Practices

- Decide deliberately whether your system should lean CP or AP, based on what a wrong or missing answer would cost.
- Use a CP-leaning choice for data where correctness matters more than uptime, like money.
- Use an AP-leaning choice for data where availability matters more than perfect freshness, like a view counter.

---

## 10. Real Company Usage

Financial systems generally lean CP, preferring to briefly reject requests over risking incorrect balances.

Large scale social platforms often lean AP for less critical counters and feeds, favoring uptime.

Companies running multi region databases explicitly choose CP or AP behavior as part of their system design.

---

## 11. Hands-on Project

Practice reasoning through CAP tradeoffs for different kinds of data.

1. List three different pieces of data from an app you use, like account balance, like counts, and search results.
2. For each, decide whether it should lean CP or AP, and explain why.
3. Consider what would actually go wrong if that data were briefly stale versus briefly unavailable.

---

## 12. Production Tips & Debugging

- If you see intermittent, briefly stale reads across regions, check your replication and consistency settings first.
- If you see requests failing during a network blip, check whether your system is leaning CP by design.
- Document which CAP choice each part of your system makes, so the tradeoff is explicit, not accidental.

> **Common mistake**
> 
> Assuming a distributed system can be both perfectly consistent and always available, without realizing a real network partition forces a choice between the two.

---

## 13. Summary

The CAP theorem explains a fundamental tradeoff in distributed databases, during a network partition, you can have consistency or availability, but not both fully.

- Consistency means every read reflects the latest write, everywhere.
- Availability means every request gets a response, even during a partition.
- The next topic looks at OLTP versus OLAP, a different but related way of thinking about database workloads.

