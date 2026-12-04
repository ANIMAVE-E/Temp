# Database Architecture

*DBMS & SQL › Database Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/database-architecture

The last two topics compared different kinds of databases at a high level. This topic goes one level deeper, looking inside a relational database at the actual components that make it work, the query processor, the transaction manager, and the storage manager.

Understanding this internal architecture makes later topics on indexing, transactions, and query optimization much easier to reason about.

![A client talking to a query processor, then a transaction manager, then a storage manager holding the data](../images/database-architecture/1786026168655-940750723.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer once could not understand why a query that looked correct kept returning stale, out of date results right after an update. Once they learned about the buffer cache, the in memory layer that sits between a query and the actual data files, the behavior made sense immediately, the update had not yet been reflected in a cached read path they were using. Understanding the internal architecture turned a confusing mystery into an obvious, explainable behavior.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Treating a database as a total black box makes it hard to reason about performance issues, unexpected behavior, or crash recovery, since the actual cause is often inside one of these internal components.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the query processor, transaction manager, and storage manager, and roughly what each one does, gives you the mental model needed to understand performance, correctness, and recovery topics later in this course.

---

## 2. Core Concepts

### 2.1 The query processor

The query processor takes an incoming SQL query, checks its syntax, decides how to run it efficiently, and executes that plan. It contains a parser, an optimizer, and an execution engine.

### 2.2 The transaction manager

The transaction manager keeps concurrent operations safe and consistent, covered in depth in a later module on transactions and concurrency.

### 2.3 The storage manager

The storage manager handles how data actually gets read from and written to disk, including data files, index files, and an in memory buffer cache.

### 2.4 The buffer cache

The buffer cache keeps recently used data in memory, so repeated reads do not have to hit slower disk storage every time.

### 2.5 The write ahead log

Most relational databases write every change to a write ahead log first, before applying it to the actual data files, so a crash can be recovered from safely using that log.

| Component | Responsibility |
|---|---|
| Query processor | Parses, optimizes, and executes queries |
| Transaction manager | Keeps concurrent operations safe and consistent |
| Storage manager | Reads and writes data, indexes, and cache |

![A SQL query being parsed, optimized, and then executed by the query processor](../images/database-architecture/1786026170677-304547713.png)

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a query moving through a database internal architecture**
> 
> - A client sends a SQL query to the database server.
> - The query processor parses and validates the query.
> - The optimizer picks an efficient plan to run it.
> - The transaction manager wraps the operation safely.
> - The storage manager reads or writes the actual data, using the buffer cache where possible.

![Multiple clients connecting to a single database server, which manages access to shared data](../images/database-architecture/1786026177294-591619392.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The storage manager itself has multiple parts, the actual data files and index files on disk, and a buffer cache in memory that speeds up repeated access.

![The storage manager managing data files, index files, and an in memory buffer cache](../images/database-architecture/1786026172504-81344445.png)

A read request first checks the buffer cache. A cache hit is served fast from memory, while a cache miss has to go to slower disk and gets cached for next time.

![A read request checking the buffer cache first, falling back to disk only on a miss](../images/database-architecture/1786026174119-702023377.png)

Writes are typically logged to a write ahead log first, then applied to the actual data files, which is what makes crash recovery possible.

![A write request being logged first to the write ahead log, then applied to the actual data files](../images/database-architecture/1786026175689-62292654.png)

---

## 5. Examples

### 5.1 A simple example

A single query hitting the buffer cache returns instantly, without touching disk at all.

### 5.2 A slightly bigger example

A database recovering after an unexpected crash replays its write ahead log to restore any changes that had been confirmed but not yet fully applied to the data files.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Production databases are tuned by adjusting how much memory the buffer cache gets, since a larger cache means more reads are served from fast memory instead of slower disk. This single internal architecture detail directly explains why increasing available memory for a database server often improves performance noticeably.

---

## 6. Code Implementation

You cannot directly control the internal architecture with SQL, but you can observe its effects, like how a plan is chosen.

```sql
-- EXPLAIN shows the plan the query processor chose to run this query.
EXPLAIN SELECT * FROM orders WHERE customer_id = 42;

-- Real database systems log write ahead activity automatically,
-- this is enabled by default and used for crash recovery.
```

---

## 7. Libraries & Ecosystem

- PostgreSQL, whose internal write ahead log is called the WAL, well documented and widely studied.
- MySQL with the InnoDB storage engine, which has its own buffer pool and redo log, following the same underlying ideas.
- EXPLAIN and EXPLAIN ANALYZE, the tools most relational databases give you to see the query processor decisions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding this architecture makes performance tuning and debugging far more effective.
- The buffer cache and write ahead log together give both speed and crash safety.
- This mental model applies across almost every relational database, not just one specific system.

### 8.2 Limitations

- You usually cannot control these internals directly, only tune settings around them.
- Different database systems implement these ideas slightly differently under the hood.
- A misconfigured buffer cache size can still hurt performance even with a correct architecture.

### 8.3 Alternatives to consider

For most application development, you do not need to think about this architecture daily, it matters most when debugging performance or crash recovery issues.

---

## 9. Best Practices

- Use EXPLAIN to see what the query processor actually decided to do.
- Give the database server enough memory for an effective buffer cache.
- Trust the write ahead log for crash recovery, rather than trying to work around it.

---

## 10. Real Company Usage

Database administrators at large companies routinely tune buffer cache size based on observed workload.

Platform teams rely on the write ahead log for reliable, automatic crash recovery in production systems.

Performance engineers use EXPLAIN plans daily to understand and fix slow queries.

---

## 11. Hands-on Project

Practice observing a database internal architecture in action.

1. Run EXPLAIN on a simple query and read through the plan it shows.
2. Run the same query twice and notice the second run is often faster, a sign of the buffer cache at work.
3. Look up how your database system exposes its write ahead log or equivalent mechanism.

---

## 12. Production Tips & Debugging

- If read performance suddenly gets consistently slower, check whether the buffer cache is undersized for the current workload.
- Use EXPLAIN ANALYZE, not just EXPLAIN, to see actual execution time, not just the planned one.
- Never disable or bypass the write ahead log in production, it is what protects you from data loss on a crash.

> **Common mistake**
> 
> Assuming a database is a single, simple black box, and missing that the buffer cache, query processor, and storage manager each behave and can be tuned differently.

---

## 13. Summary

A relational database is built from a few core components working together, the query processor, transaction manager, and storage manager.

- The buffer cache keeps recently used data in memory for speed.
- The write ahead log protects against data loss on a crash.
- The next topic looks at ACID properties, the correctness guarantees this architecture is built to provide.

