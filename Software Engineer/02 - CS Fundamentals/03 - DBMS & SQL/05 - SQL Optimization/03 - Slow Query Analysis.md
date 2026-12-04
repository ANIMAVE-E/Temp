# Slow Query Analysis

*DBMS & SQL › SQL Optimization*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/slow-query-analysis

The last two topics covered reading execution plans and how indexes affect queries individually. This topic pulls both together into a structured, practical approach for actually diagnosing a real, reported slow query, from start to finish.

Having a repeatable, structured process to follow removes the guesswork, and consistently leads to finding the genuine, real root cause faster.

![A reported slow query being run through a structured analysis process, arriving at the actual, real root cause](../images/slow-query-analysis/1786042808031-438004125.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team received a vague report, the dashboard feels slow, with no specific query identified at all. Rather than guessing, they checked their slow query log, sorted by total accumulated time, and immediately found one specific query responsible for the vast majority of that total time, run thousands of times a day. Running EXPLAIN ANALYZE on just that one query revealed a missing index, and fixing it resolved the entire dashboard slowness complaint directly.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A vague performance complaint, without a structured way to actually find the specific, real, offending query, can lead to wasted time investigating the wrong thing entirely.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A structured, repeatable process, finding the real candidate queries, then applying the specific checks covered in this module, consistently leads to the genuine root cause faster than guessing.

---

## 2. Core Concepts

### 2.1 Finding candidate queries

Start with your database slow query log, or a monitoring tool, sorted by total accumulated time or frequency, to find the queries genuinely worth investigating first.

### 2.2 Establishing a baseline

Before changing anything, measure the specific query current actual timing with EXPLAIN ANALYZE, giving you a real baseline to compare against later.

### 2.3 Running through the checklist

Check for a full table scan, unnecessary SELECT star, a function or wildcard blocking an index, and join order, each covered in earlier topics in this module.

### 2.4 Applying one fix at a time

Apply a single, targeted fix, then re-measure, confirming that specific change actually helped before considering any further changes.

### 2.5 Confirming the fix in context

After a fix, confirm it improves the real, actual reported problem, not just the isolated query timing, since the original complaint was the actual thing that needed fixing.

| Step | Purpose |
|---|---|
| Find candidates | Identify which queries are actually worth investigating |
| Establish a baseline | Measure current, real performance before any change |
| Run the checklist | Check for common, known causes of slowness |
| Apply and re-measure | Confirm each fix genuinely helped |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a full slow query analysis pass**
> 
> - Find the specific, actual offending query using slow query logs or a monitoring tool.
> - Establish a baseline timing using EXPLAIN ANALYZE.
> - Run through the checklist, full scan, SELECT star, index blocking patterns, join order.
> - Apply one targeted fix at a time, re-measuring after each.
> - Confirm the fix resolves the original, real, reported problem.

![Slow query logs sorted by total time or frequency, finding the genuinely worst offenders first](../images/slow-query-analysis/1786042810795-762492508.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A practical slow query checklist pulls together every specific check covered so far in this module, full table scans, SELECT star, index blocking patterns, and join conditions.

![A slow query checklist covering full table scans, SELECT star, function or wildcard blocking an index, and join order](../images/slow-query-analysis/1786042812530-527519489.png)

Measuring a real baseline first, applying one targeted fix, and re-measuring afterward confirms each specific change genuinely helped, rather than assuming it did.

![A baseline timing measured first, one targeted fix applied, then re-measured to confirm actual, real improvement](../images/slow-query-analysis/1786042814326-184669664.png)

---

## 5. Examples

### 5.1 A simple example

Finding a query with a Seq Scan in EXPLAIN, adding an appropriate index, and confirming with EXPLAIN ANALYZE that it now uses an Index Scan instead.

### 5.2 A slightly bigger example

Finding a dashboard query using SELECT star unnecessarily, rewriting it to select only needed columns, and measuring the real reduction in data transferred and query time.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A platform team investigating a reported slowdown works through this exact checklist systematically, slow query log, baseline, checklist, one fix at a time, and consistently finds and resolves the real, root cause faster than teams who jump straight to guessing at a fix without ever actually measuring anything first.

---

## 6. Code Implementation

Finding slow query candidates in PostgreSQL, then analyzing one directly.

```sql
-- Find queries by total accumulated time (requires pg_stat_statements).
SELECT query, calls, total_exec_time, mean_exec_time
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 10;

-- Establish a baseline for the worst offender found above.
EXPLAIN ANALYZE
SELECT * FROM orders WHERE status = 'pending' ORDER BY created_at DESC;

-- After applying a fix, like adding an index, re-measure the same query.
CREATE INDEX idx_orders_status_created ON orders(status, created_at);
EXPLAIN ANALYZE
SELECT * FROM orders WHERE status = 'pending' ORDER BY created_at DESC;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL pg_stat_statements, tracking accumulated query statistics for finding real candidates.
- MySQL slow query log, serving the same purpose for identifying genuinely slow, frequent queries.
- Application performance monitoring tools, often surfacing slow query candidates automatically with less manual setup.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A structured process consistently finds the real, root cause faster than guessing.
- Establishing a baseline and re-measuring confirms every fix genuinely helped.
- This process directly reuses everything covered earlier in this module, EXPLAIN, indexing, and query patterns.

### 8.2 Limitations

- Setting up proper slow query logging or monitoring takes some real, upfront effort.
- Some genuinely slow queries have a deeper cause, like a fundamentally inefficient design, needing a larger rework.
- A fix that helps one query timing in isolation does not always resolve the broader, original complaint automatically.

### 8.3 Alternatives to consider

For a genuinely small application without much real traffic yet, extensive slow query monitoring infrastructure may be more than currently needed, focus that effort once real, measured performance issues actually appear.

---

## 9. Best Practices

- Set up slow query logging or monitoring before you genuinely need it, not only after a crisis.
- Always establish a baseline measurement before applying any fix.
- Apply and confirm one fix at a time, rather than changing several things at once and guessing which one helped.

---

## 10. Real Company Usage

Platform and database teams maintain slow query monitoring as a standard, ongoing operational practice.

Performance incidents at real companies typically follow this exact structured process, finding candidates, then diagnosing systematically.

Companies that scale successfully treat slow query analysis as a routine, recurring practice, not a one time firefight.

---

## 11. Hands-on Project

Practice a complete slow query analysis pass.

1. Create a table with a reasonably large number of sample rows, and write a deliberately slow query against it.
2. Establish a baseline timing using EXPLAIN ANALYZE.
3. Run through the checklist, checking for a full scan, unnecessary columns, and index blocking patterns.
4. Apply one fix, and re-measure, confirming the actual, real improvement.

---

## 12. Production Tips & Debugging

- Start any slow query investigation with real data, slow query logs or a monitoring tool, not a guess.
- Always establish a baseline before changing anything, so you can genuinely confirm improvement afterward.
- Work through the checklist systematically, rather than jumping randomly between possible causes.

> **Common mistake**
> 
> Investigating a vague slowness complaint by guessing which query might be responsible, rather than checking slow query logs directly to find the actual, real offending query first.

---

## 13. Summary

A structured slow query analysis process, finding real candidates, establishing a baseline, running a systematic checklist, and confirming each fix, consistently finds the genuine root cause faster than guessing.

- This process directly reuses EXPLAIN, indexing, and query pattern concepts covered earlier in this module.
- Always measure before and after any change, to confirm it genuinely helped.
- The next topic covers query optimization techniques directly, a practical toolkit of specific, actionable fixes.

