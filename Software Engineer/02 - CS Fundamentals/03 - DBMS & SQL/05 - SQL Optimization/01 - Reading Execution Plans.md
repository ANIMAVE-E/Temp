# Reading Execution Plans

*DBMS & SQL › SQL Optimization*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/reading-execution-plans

The last few modules covered writing correct, expressive SQL. This module moves into SQL optimization, making queries genuinely fast, starting with reading execution plans, the actual, real record of what a database does to run a specific query.

EXPLAIN has come up briefly throughout this course already, this topic goes deep into it directly, since reading a plan confidently is the single most important skill for optimizing any real query.

![A SQL query passed through EXPLAIN, revealing the actual plan the database chose to run it](../images/reading-execution-plans/1786042680019-166543221.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer assumed a slow query was caused by a missing index, and spent time adding one, without checking first. The query stayed exactly as slow as before. Running EXPLAIN ANALYZE revealed the real cause immediately, the query was actually doing a Seq Scan on a completely different, much larger table than they had assumed, one that genuinely was missing an index. Reading the plan directly, rather than guessing, pointed straight at the real, actual problem.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Guessing at why a query is slow, without actually reading the real execution plan, often leads to fixing the wrong thing, wasting real time while the genuine, underlying problem remains untouched.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> EXPLAIN reveals exactly what a database actually plans to do to run a specific query, giving you the real, factual information needed to optimize it correctly, instead of guessing.

---

## 2. Core Concepts

### 2.1 What EXPLAIN shows

EXPLAIN shows the plan a database intends to use to run a query, including which tables are scanned, whether indexes are used, and how tables are joined together.

### 2.2 Seq Scan versus Index Scan

A Seq Scan, or full table scan, reads every row one by one. An Index Scan uses an index, covered in an earlier module, to jump directly to matching rows, generally much faster.

### 2.3 EXPLAIN versus EXPLAIN ANALYZE

Plain EXPLAIN shows the planned steps without actually running the query. EXPLAIN ANALYZE actually runs the query, showing real, measured timing alongside the plan.

### 2.4 Reading a plan from the inside out

A plan is often structured as nested steps, and reading from the innermost, deepest step outward generally matches the actual order operations genuinely happen in.

### 2.5 Cost estimates

EXPLAIN shows estimated cost values for each step, a relative, internal number the database optimizer uses to compare different possible plans, not a direct measure of actual seconds.

| Plan Element | Meaning |
|---|---|
| Seq Scan | A full table scan, reading every row |
| Index Scan | Using an index to jump directly to matching rows |
| Cost | A relative, internal estimate used to compare plans |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, reading an execution plan**
> 
> - Run EXPLAIN ANALYZE on the actual, specific slow query.
> - Look for Seq Scan on a large table, a common sign of a missing, helpful index.
> - Read the plan from the innermost step outward, following how each step feeds into the next.
> - Compare estimated cost against actual measured time, from EXPLAIN ANALYZE, to spot where reality differs from the optimizer expectation.

![A Seq Scan reading every row one by one, an Index Scan jumping directly to matching rows](../images/reading-execution-plans/1786042681941-846545656.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

EXPLAIN shows only the planned steps without running anything, while EXPLAIN ANALYZE actually executes the query, providing real, measured timing alongside the plan itself.

![EXPLAIN showing planned steps without running the query, EXPLAIN ANALYZE actually running it and showing real, measured timing](../images/reading-execution-plans/1786042683540-276163066.png)

A plan is generally read from the innermost, deepest step outward, since that innermost step genuinely runs first, feeding its result into the next step up, and so on to the final result.

![The innermost plan step read first, feeding into the next step up, ending at the final, overall query result](../images/reading-execution-plans/1786042685282-182706081.png)

---

## 5. Examples

### 5.1 A simple example

EXPLAIN SELECT star FROM customers WHERE email equals a specific value, revealing whether an index on email is actually being used.

### 5.2 A slightly bigger example

EXPLAIN ANALYZE on a query joining three tables, revealing the actual join order and timing the optimizer chose for each step.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A platform team investigating a slow dashboard runs EXPLAIN ANALYZE first, every single time, before touching any code, treating it as their standard, non negotiable first step. This habit, reading the actual plan rather than guessing, consistently leads them to the real, root cause faster than any other approach they have tried.

---

## 6. Code Implementation

EXPLAIN and EXPLAIN ANALYZE compared directly.

```sql
-- Plain EXPLAIN: shows the plan, without running the query.
EXPLAIN SELECT * FROM orders WHERE status = 'pending';

-- EXPLAIN ANALYZE: actually runs the query, showing real timing too.
EXPLAIN ANALYZE SELECT * FROM orders WHERE status = 'pending';

-- Example plan output (simplified):
-- Seq Scan on orders  (cost=0.00..1834.00 rows=500 width=44)
--   (actual time=0.012..12.450 rows=498 loops=1)
--   Filter: (status = 'pending'::text)
-- A Seq Scan here, on a large orders table, is a strong signal
-- an index on the status column could genuinely help.
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both providing EXPLAIN and EXPLAIN ANALYZE, though with some differences in output format.
- Visual EXPLAIN tools, like those built into pgAdmin or DBeaver, rendering a plan graphically for easier reading.
- Query performance monitoring tools, often surfacing EXPLAIN output automatically for identified slow queries.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- EXPLAIN reveals the actual, factual cause of slowness, rather than requiring a guess.
- EXPLAIN ANALYZE provides real, measured timing, not just an estimate.
- Reading plans confidently is a genuinely transferable skill across almost any relational database.

### 8.2 Limitations

- EXPLAIN ANALYZE actually runs the query, which means it can be risky to run directly against production for a genuinely slow, heavy query.
- Reading a complex plan, with many nested steps, takes real practice to get comfortable with.
- Plan output format and terminology differ somewhat between different database systems.

### 8.3 Alternatives to consider

For a genuinely heavy query you are hesitant to run directly against production, test EXPLAIN ANALYZE against a staging environment or a representative copy of the data first.

---

## 9. Best Practices

- Always run EXPLAIN, or EXPLAIN ANALYZE, before assuming you know why a query is slow.
- Watch specifically for Seq Scan on large, frequently filtered tables.
- Practice reading plans regularly, on both fast and slow queries, to build genuine, comfortable fluency.

---

## 10. Real Company Usage

Performance engineering teams treat EXPLAIN as their first, standard step for any reported slow query.

Database administrators review EXPLAIN output during code review for any genuinely complex, new query.

Query performance monitoring dashboards at many companies surface EXPLAIN plans automatically for slow queries.

---

## 11. Hands-on Project

Practice reading execution plans directly.

1. Create a table with a reasonably large number of sample rows.
2. Run EXPLAIN on a query filtering an unindexed column, and note the Seq Scan.
3. Add an index on that column, and run EXPLAIN ANALYZE again, comparing the plan and actual timing.
4. Run EXPLAIN ANALYZE on a query joining two tables, and read the plan from the innermost step outward.

---

## 12. Production Tips & Debugging

- Make EXPLAIN your genuine first step for any reported slow query, before touching code or schema.
- Be cautious running EXPLAIN ANALYZE directly against production for a genuinely heavy, unknown query, test against staging first if possible.
- Practice reading plans on queries you already understand well, to build confidence before tackling a genuinely confusing one.

> **Common mistake**
> 
> Assuming a query is slow due to a missing index without ever actually running EXPLAIN to confirm it, and spending real effort on the wrong fix while the actual, real bottleneck, revealed clearly in the plan, remains completely untouched.

---

## 13. Summary

EXPLAIN and EXPLAIN ANALYZE reveal the actual plan a database uses to run a query, showing whether it uses an index, how tables are joined, and, with ANALYZE, real measured timing.

- A Seq Scan on a large, frequently filtered table is a strong signal a helpful index might be missing.
- Reading a plan from the innermost step outward generally matches how operations actually happen.
- The next topic covers how indexes affect queries directly, connecting execution plans back to the indexing module covered earlier in this course.

