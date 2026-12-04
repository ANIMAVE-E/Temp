# Database Interview Questions

*DBMS & SQL › Database Scaling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/database-interview-questions

This module has covered replication, read replicas, sharding, partitioning, consistency tradeoffs, and diagnosing bottlenecks. This final topic pulls it all together into the actual questions you are most likely to face in a real interview about database scaling.

Database scaling questions in interviews are less about reciting definitions, and much more about showing you can reason through a real, given scenario, exactly the skill this topic focuses on building.

![Database interview questions covering scaling techniques, replication and consistency, and diagnosing a slow database](../images/database-interview-questions/1786041039994-748177907.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A candidate was asked how they would scale a database handling a sudden surge in read traffic, and immediately answered sharding, without first asking any clarifying questions. A stronger candidate, asked the same question, first clarified whether the load was read heavy or write heavy, and upon learning it was read heavy, correctly recommended read replicas instead, a genuinely simpler, more appropriate fix. Asking the right clarifying question first is often what separates a strong answer from a merely correct sounding one.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Jumping to the most complex sounding solution, like sharding, without first understanding the actual, specific problem, read heavy or write heavy, large table or genuinely high write volume, often means recommending more complexity than the situation genuinely needs.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Preparing clear, structured answers, and practicing asking clarifying questions before recommending a specific scaling technique, is what actually makes the difference in a real interview conversation.

---

## 2. Core Concepts

### 2.1 How would you scale a read heavy database

Add read replicas, covered earlier in this module, spreading read traffic across multiple servers while keeping writes on a single primary, accepting a small, deliberate consistency tradeoff.

### 2.2 How would you scale a write heavy database

Consider sharding, splitting the data itself across multiple independent servers, so each one handles only a portion of the total write load, choosing a shard key that spreads load evenly.

### 2.3 What is the difference between sharding and partitioning

Partitioning splits a large table into smaller pieces within one database server, while sharding splits data across multiple, independent servers entirely, a genuinely bigger, more complex step.

### 2.4 What consistency tradeoff does replication introduce

Asynchronous replication introduces a small risk of replica lag, briefly stale reads, while synchronous replication avoids that risk at the cost of slower writes, a deliberate, explicit tradeoff to choose.

### 2.5 How would you diagnose a slow database

Check CPU, memory, disk I O, and connection metrics first, covered in the previous topic, to correctly identify the actual bottleneck before recommending any specific fix.

### 2.6 What consistency model would you choose for a shopping cart

A shopping cart can often tolerate eventual consistency for browsing, but checkout and payment operations genuinely need strong consistency, exactly the mixed, deliberate approach covered in the consistency tradeoffs topic.

| Question Type | What a Strong Answer Includes |
|---|---|
| Scaling a read heavy system | Read replicas, and why they fit this specific case |
| Scaling a write heavy system | Sharding, and a reasonable shard key choice |
| Diagnosing slowness | Measuring first, then matching the fix to the actual bottleneck |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, answering a database scaling interview question well**
> 
> - Ask a clarifying question first, read heavy or write heavy, how large is the data, what consistency guarantees are actually needed.
> - Recommend the simplest technique that genuinely fits, read replicas before sharding, partitioning before full sharding.
> - Explicitly name the tradeoff your recommendation introduces, do not present it as a free win.
> - Ground your answer in a concrete, specific example, not just abstract definitions.

![A struggling database being diagnosed as read heavy, write heavy, or a large table on a single, otherwise fine server, each pointing to a different, appropriate fix](../images/database-interview-questions/1786041041925-130901988.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A genuinely strong interview answer combines a correct, clear definition with a concrete example, exactly the combination that leaves the strongest impression.

![A correct definition combined with a concrete example, making a genuinely convincing interview answer](../images/database-interview-questions/1786041043666-998766587.png)

Every scaling technique covered in this module solves a specific, real problem, but also introduces its own specific tradeoff, and naming both clearly is what separates a strong answer from an incomplete one.

![Every scaling technique solving a specific problem while also introducing its own specific tradeoff](../images/database-interview-questions/1786041045203-351085488.png)

---

## 5. Examples

### 5.1 A simple example

If asked to design scaling for a read heavy blog, a clear answer starts with read replicas, and explains the small, acceptable staleness tradeoff involved.

### 5.2 A slightly bigger example

If asked to design scaling for a messaging platform with massive write volume, a clear answer reaches for sharding, and discusses shard key choice and cross shard query complexity.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A strong interview answer to how would you scale this system often references a real, familiar pattern, like an e-commerce platform separating read heavy browsing traffic onto read replicas while keeping checkout writes on the primary, exactly the kind of grounded, concrete reasoning covered throughout this module, rather than a purely abstract, textbook answer.

---

## 6. Code Implementation

A quick reference summarizing this module scaling techniques, useful to sketch out live during an interview.

```sql
-- Read heavy scaling: add read replicas.
-- Application routes writes to primary, reads to replicas.

-- Write heavy scaling: shard by a well chosen key.
-- e.g. sharding messages by user_id across N shards.

-- Large single-server table: partition by a commonly filtered column.
CREATE TABLE logs (
    id INT NOT NULL,
    created_at DATE NOT NULL
) PARTITION BY RANGE (created_at);

-- Consistency: synchronous for critical writes, asynchronous
-- read replicas for everything that can tolerate small staleness.
```

---

## 7. Libraries & Ecosystem

- Whiteboard or a simple text editor, most database scaling interview questions are answered by sketching an architecture directly.
- A handful of ready, concrete examples, one clean example per scaling technique, from this module.
- System design interview practice material, often covering these same scaling techniques in a broader context.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Preparing clear examples for each scaling technique makes you noticeably more convincing in an interview.
- Asking clarifying questions first demonstrates real, practical engineering judgment, not just memorized knowledge.
- These same concepts genuinely help in real, everyday system design work, not just interviews.

### 8.2 Limitations

- Some interviewers want a quick, direct answer rather than a long, clarifying question first, calibrate to the conversation.
- Over-explaining every possible scaling technique when a simpler answer was expected can sometimes work against you.
- Database scaling questions often blend into broader system design topics, so context from that wider area helps too.

### 8.3 Alternatives to consider

If an interview question is really about a single database performance issue, rather than scale, lean on the indexing and query optimization topics from the previous module instead of scaling techniques.

---

## 9. Best Practices

- Ask a clarifying question before recommending a specific scaling technique.
- Recommend the simplest technique that genuinely fits the described problem, not automatically the most complex one.
- Always name the tradeoff your recommendation introduces, showing balanced, genuine understanding.

---

## 10. Real Company Usage

Backend and database focused interviews at most companies include at least one scaling scenario question.

Interviewers commonly present a growing system and ask the candidate to reason through scaling it step by step.

Strong candidates are usually the ones who ask good clarifying questions and explain tradeoffs clearly, not just the ones who name the most techniques.

---

## 11. Hands-on Project

Practice answering database scaling interview questions out loud, as if in a real interview.

1. Explain how you would scale a read heavy news website, in under a minute.
2. Explain how you would scale a write heavy messaging platform, including a shard key choice.
3. Walk through how you would diagnose a slow production database, step by step.
4. Explain the consistency tradeoff introduced by adding read replicas, using a concrete example.

---

## 12. Production Tips & Debugging

- If you get stuck on a scaling question, start by asking whether the system is read heavy or write heavy, that single question often clarifies the right direction.
- When comparing two scaling techniques, always lead with a concrete example, not two separate abstract definitions.
- Practice sketching a simple architecture diagram live and out loud beforehand, it is a very different skill than reading about it silently.

> **Common mistake**
> 
> Jumping straight to naming the most advanced sounding technique, like sharding, for every single scaling question, without first checking whether a much simpler technique, like read replicas, would actually solve the described problem just as well.

---

## 13. Summary

This topic pulled together the most common database scaling interview questions, when to use read replicas versus sharding, consistency tradeoffs, and how to diagnose a slow database.

- Asking clarifying questions and naming tradeoffs explicitly is what separates a strong answer from a merely correct sounding one.
- Recommend the simplest technique that genuinely fits the described problem, not automatically the most complex one.
- This closes out the Database Scaling module, and the broader RDBMS Fundamentals section. The next module moves into SQL Fundamentals, starting with the SELECT statement.

