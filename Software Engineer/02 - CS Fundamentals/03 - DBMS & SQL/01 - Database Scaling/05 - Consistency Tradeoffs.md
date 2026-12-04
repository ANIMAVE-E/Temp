# Consistency Tradeoffs

*DBMS & SQL › Database Scaling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/consistency-tradeoffs

The last several topics covered replication, read replicas, sharding, and partitioning, the main techniques for scaling a database. This topic connects them all back to a concept from earlier in this course, the CAP theorem, looking specifically at the consistency tradeoffs each scaling technique actually introduces.

Every scaling technique covered in this module trades away some amount of strict consistency for real, practical performance and scale benefits, and understanding exactly where and how much matters for making good, deliberate design decisions.

![Scaling techniques like replicas and sharding raising a genuine question, how fresh must every read actually be](../images/consistency-tradeoffs/1786040918230-61643260.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A user updated their profile picture, and immediately refreshed the page, only to briefly see their old picture still showing. This happened because their read request landed on a read replica that had not yet caught up with the very recent write to the primary, exactly the replication lag covered in the read replicas topic. The team fixed this specific, jarring experience by routing a user own immediate reads, right after their own write, back to the primary temporarily, a pattern called read your own writes consistency.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Scaling techniques like read replicas and sharding genuinely trade away some strict consistency guarantees for real performance and scale, and not accounting for this tradeoff deliberately can create confusing, jarring experiences for real users.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding exactly which consistency guarantees each scaling technique keeps, and which it relaxes, lets you design around the specific gaps deliberately, rather than being surprised by them in production.

---

## 2. Core Concepts

### 2.1 Strong consistency

Strong consistency guarantees every read reflects the absolute latest confirmed write, immediately, exactly what reading directly from the primary database provides.

### 2.2 Eventual consistency

Eventual consistency means a read might briefly return slightly stale data, but is guaranteed to catch up and reflect the latest write shortly after, exactly the tradeoff asynchronous read replicas make.

### 2.3 Read your own writes consistency

Read your own writes consistency guarantees that a specific user always sees their own recent change immediately, even if other users might briefly see a slightly stale version through a lagging replica.

### 2.4 Consistency tradeoffs in sharding

Sharding, covered in an earlier topic, can make certain cross shard consistency guarantees, like a transaction spanning two shards, genuinely harder to achieve than on a single, unsharded database.

### 2.5 Connecting back to CAP theorem

This entire discussion connects directly back to the CAP theorem, covered in an earlier module, every scaling technique here makes a deliberate, specific choice somewhere along that same consistency versus availability spectrum.

| Technique | Consistency Tradeoff |
|---|---|
| Synchronous replication | Strong consistency, at the cost of write latency |
| Asynchronous read replicas | Eventual consistency, small risk of brief staleness |
| Sharding | Cross shard operations need deliberate, extra handling |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, reasoning about consistency in a scaled system**
> 
> - Identify which specific reads in your application genuinely need the absolute latest data.
> - Route those specific reads to the primary, or use synchronous replication, accepting the extra cost.
> - Allow reads that can tolerate a small amount of staleness to use read replicas freely.
> - For sharded data, design cross shard operations deliberately, since they cannot rely on the same guarantees a single database provides.

![A user writing their own data, guaranteed to always see their own change immediately, through read your own writes consistency](../images/consistency-tradeoffs/1786040921714-651740726.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Strong consistency guarantees every read reflects the latest write immediately, while eventual consistency accepts a brief, temporary staleness in exchange for better scale and performance.

![Strong consistency guaranteeing every read reflects the latest write immediately, eventual consistency accepting brief staleness for better scale](../images/consistency-tradeoffs/1786040920135-869512157.png)

Each scaling technique covered in this module forces its own specific consistency tradeoff, read replicas risk brief staleness, sharding requires deliberate handling of anything spanning more than one shard.

![Read replicas accepting some staleness risk for read scale, sharding needing deliberate handling of cross shard consistency](../images/consistency-tradeoffs/1786040923350-427561531.png)

---

## 5. Examples

### 5.1 A simple example

A user immediately seeing their own newly posted comment, through read your own writes consistency, even while other users might see it appear a moment later.

### 5.2 A slightly bigger example

A financial dashboard reading account balances directly from the primary database, accepting the extra load, since strong consistency is genuinely required there.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Large social media platforms deliberately accept eventual consistency for most content, like counts, feeds, since a brief delay there is genuinely unnoticeable to most users, while enforcing strong consistency for account critical actions, like changing a password, where correctness matters far more than raw scale. This deliberate, mixed approach is exactly the practical strategy this topic recommends.

---

## 6. Code Implementation

Implementing a simple read your own writes pattern.

```javascript
// After a user's own write, route their immediate follow up
// read back to the primary, avoiding replica lag confusion.
async function updateProfile(userId, changes) {
    await primaryDb.query('UPDATE users SET ... WHERE id = $1', [userId]);
    markUserJustWrote(userId); // e.g. a short-lived flag, cache, or cookie
}

async function getProfile(userId) {
    if (userJustWrote(userId)) {
        return primaryDb.query('SELECT * FROM users WHERE id = $1', [userId]);
    }
    return replicaDb.query('SELECT * FROM users WHERE id = $1', [userId]);
}
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both offering configurable replication and consistency behavior discussed throughout this module.
- Distributed systems literature, covering consistency models in far more depth for genuinely large scale systems.
- Caching and session tools, sometimes used to implement patterns like read your own writes consistency in practice.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding these tradeoffs lets you design deliberately, choosing where strong consistency genuinely matters.
- Accepting eventual consistency where appropriate unlocks real, significant scale benefits.
- Patterns like read your own writes solve the most jarring, common user facing consistency issues directly.

### 8.2 Limitations

- Reasoning about consistency correctly across a scaled system takes real, deliberate design effort.
- Mixing consistency guarantees across different parts of an application adds some genuine complexity.
- Getting this wrong can create confusing, hard to reproduce bugs that only show up under real, specific timing.

### 8.3 Alternatives to consider

For a small application without heavy scale needs, staying on a single, unscaled database avoids these tradeoffs entirely, and is often the simplest, most correct starting point.

---

## 9. Best Practices

- Identify specifically which reads in your application genuinely need strong consistency, and route those deliberately.
- Accept eventual consistency for reads that can genuinely tolerate a small amount of staleness.
- Document your application consistency guarantees clearly, so future engineers understand the deliberate tradeoffs made.

---

## 10. Real Company Usage

Financial systems and account critical flows lean toward strong consistency, even at some scale cost.

Social media and content platforms accept eventual consistency broadly, favoring scale for most everyday interactions.

Well designed platforms mix these approaches deliberately, matching each specific piece of data to its actual consistency need.

---

## 11. Hands-on Project

Practice reasoning through consistency tradeoffs for a real scenario.

1. List five different pieces of data from an application you use daily.
2. For each, decide whether it genuinely needs strong consistency, or can tolerate eventual consistency.
3. Explain your reasoning for each choice, in terms of real user impact.
4. Design a simple read your own writes solution for one of the eventual consistency cases.

---

## 12. Production Tips & Debugging

- If users report briefly seeing stale data right after their own action, check whether reads are hitting a lagging replica.
- Document explicitly which parts of your system rely on eventual versus strong consistency.
- Consider a read your own writes pattern specifically for user facing actions where staleness would be jarring.

> **Common mistake**
> 
> Assuming a scaled system, using read replicas or sharding, behaves with exactly the same consistency guarantees as a single, unscaled database, and being surprised when a user briefly sees stale data right after their own write.

---

## 13. Summary

Every scaling technique covered in this module, replication, read replicas, and sharding, trades away some strict consistency for real performance and scale, connecting directly back to the CAP theorem covered earlier in this course.

- Understanding exactly where and how much consistency is relaxed lets you design around it deliberately.
- Patterns like read your own writes solve the most common, jarring consistency issues users actually notice.
- The next topic covers database bottlenecks, recognizing when and where a database is genuinely struggling to keep up.

