# Query Optimization Techniques

*DBMS & SQL › SQL Optimization*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/query-optimization-techniques

The previous topic covered a structured process for diagnosing a slow query. This topic covers the actual, specific fixes, a practical toolkit of query optimization techniques you can reach for once you know the real, underlying cause.

These techniques pull together and reinforce ideas from across this entire course, indexing, joins, and query structure, into a concrete, actionable set of fixes.

![The main query optimization techniques, selecting only needed columns, indexing the right columns, rewriting subqueries, and filtering early](../images/query-optimization-techniques/1786042869304-526767728.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A report joining three large tables together was genuinely slow, and after diagnosis, revealed two separate, real problems, a missing index on one join column, and a WHERE filter applied after an expensive join instead of before it. Fixing both, adding the missing index, and rewriting the query to filter rows early, before the join, rather than after, brought the report time down from several seconds to well under one, a combination of two specific, well understood techniques.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Knowing a query is slow is only half the work, actually applying the right, specific fix, out of several possible ones, is what genuinely resolves the problem.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A concrete toolkit of specific, well understood techniques, filtering early, selecting only needed columns, proper indexing, and rewriting subqueries, gives you real, actionable fixes once a root cause is identified.

---

## 2. Core Concepts

### 2.1 Select only needed columns

Avoiding SELECT star, covered in an earlier module, reduces data transferred and can enable a covering index, covered in the indexing module, to avoid an extra lookup entirely.

### 2.2 Filter early

Applying a WHERE filter as early as possible, before an expensive join or aggregation, reduces how much data later steps actually need to process.

### 2.3 Index the right columns

Indexing columns actually used in WHERE, JOIN, and ORDER BY, covered throughout the indexing module, is often the single most impactful optimization available.

### 2.4 Avoid functions on indexed columns

As covered in an earlier topic in this module, wrapping an indexed column in a function generally blocks that index from being used, avoid this pattern where possible.

### 2.5 Rewrite subqueries as joins where it helps

Some subqueries, especially correlated ones covered in an earlier module, can sometimes be rewritten as an equivalent join, which may perform better, worth comparing with EXPLAIN.

| Technique | What It Improves |
|---|---|
| Select only needed columns | Less data transferred, possible covering index |
| Filter early | Less data flowing into later, more expensive steps |
| Index the right columns | Faster row lookups, avoiding full scans |
| Avoid functions on indexed columns | Keeps existing indexes usable |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, applying query optimization techniques**
> 
> - Confirm, using EXPLAIN, the diagnosed root cause from the previous topic slow query analysis process.
> - Apply the specific, matching technique, an index, a rewritten filter, or reduced column selection.
> - Re-measure with EXPLAIN ANALYZE, confirming the specific change genuinely helped.
> - Repeat for any remaining, separate issues found during diagnosis.

![Filtering rows first with WHERE, then joining or aggregating only the smaller, remaining set](../images/query-optimization-techniques/1786042872513-469055634.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Comparing a column directly against a raw value uses an existing index efficiently, while wrapping that same column in a function generally blocks the index, exactly the pattern covered in the previous topic.

![A function applied to a column in WHERE blocking the index, a raw column comparison using it efficiently](../images/query-optimization-techniques/1786042874214-171406368.png)

Combining ORDER BY with LIMIT, covered in the SQL Fundamentals module, avoids sorting or returning far more rows than genuinely needed when only a specific top N result is required.

![Only the top N results genuinely needed, achieved efficiently using ORDER BY combined with LIMIT](../images/query-optimization-techniques/1786042877100-415986922.png)

---

## 5. Examples

### 5.1 A simple example

Rewriting SELECT star FROM orders to SELECT id, total, status FROM orders, fetching only the columns a dashboard actually displays.

### 5.2 A slightly bigger example

Moving a WHERE filter on order_date to apply before a join with order_items, rather than filtering the entire, already joined result afterward.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A reporting query originally joined orders, customers, and order_items together across the entire table, then filtered by date afterward. Rewriting it to filter orders by date first, using a CTE, covered in an earlier module, before joining the smaller, already filtered result against the other tables, reduced the total amount of data the join actually had to process, directly cutting the real, measured query time.

---

## 6. Code Implementation

A before and after example, applying several optimization techniques together.

```sql
-- Before: SELECT star, filter applied after a large join.
SELECT *
FROM orders o
JOIN customers c ON o.customer_id = c.id
JOIN order_items oi ON oi.order_id = o.id
WHERE o.order_date >= '2026-01-01';

-- After: filter early using a CTE, select only needed columns.
WITH recent_orders AS (
    SELECT id, customer_id, order_date
    FROM orders
    WHERE order_date >= '2026-01-01'
)
SELECT ro.id, c.name, oi.quantity
FROM recent_orders ro
JOIN customers c ON ro.customer_id = c.id
JOIN order_items oi ON oi.order_id = ro.id;
```

---

## 7. Libraries & Ecosystem

- EXPLAIN and EXPLAIN ANALYZE, essential for confirming each technique actually helps a specific, real query.
- Query linters and formatters, sometimes flagging SELECT star or other common, avoidable patterns automatically.
- CTEs, covered in an earlier module, often useful for restructuring a query to filter early and improve readability together.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- These techniques are well understood, broadly applicable, and directly build on concepts covered throughout this course.
- Applying the right, specific technique to a diagnosed cause reliably improves real, measured performance.
- Many of these changes also improve query readability, a genuine bonus alongside the performance benefit.

### 8.2 Limitations

- Applying a technique without first diagnosing the real cause, covered in the previous topic, can waste effort on the wrong fix.
- Some rewrites, like converting a correlated subquery to a join, are not always a clear, guaranteed improvement, worth testing directly.
- Over-optimizing a query that is not genuinely a real performance problem adds unnecessary complexity for no real benefit.

### 8.3 Alternatives to consider

For a query that is not genuinely slow or frequently run, spending significant optimization effort is usually not worth it, focus that effort on your actual, measured worst offenders instead.

---

## 9. Best Practices

- Always diagnose the real cause first, using the process covered in the previous topic, before applying a specific technique.
- Apply one technique at a time, and re-measure, confirming it genuinely helped.
- Prioritize your effort on genuinely slow, frequently run queries, not every query in the codebase.

---

## 10. Real Company Usage

Performance engineering teams maintain a shared, well understood toolkit of these exact techniques for tackling slow queries.

Code review standards at many companies flag common, avoidable patterns, like unnecessary SELECT star, automatically.

Companies at scale invest real, ongoing effort in query optimization as a standard, recurring engineering practice.

---

## 11. Hands-on Project

Practice applying several optimization techniques to a real query.

1. Write a query joining two tables, using SELECT star and filtering after the join.
2. Measure its baseline timing with EXPLAIN ANALYZE.
3. Rewrite it to filter early, using a CTE, and select only needed columns.
4. Re-measure and confirm the actual, real improvement.

---

## 12. Production Tips & Debugging

- Apply these techniques specifically to your genuinely diagnosed, real slow queries, not preemptively everywhere.
- Re-measure after every single change, confirming it genuinely helped rather than assuming it did.
- Keep a shared, documented list of these techniques for your team, so fixes are applied consistently.

> **Common mistake**
> 
> Applying every optimization technique available at once to a query, without measuring which specific change actually made the real, meaningful difference, making it hard to learn from or repeat the genuinely effective fix later.

---

## 13. Summary

A practical toolkit of query optimization techniques, filtering early, selecting only needed columns, proper indexing, and avoiding patterns that block an index, gives you concrete, actionable fixes once a root cause is diagnosed.

- Apply the specific technique matching your diagnosed cause, and re-measure to confirm real improvement.
- These techniques directly build on indexing, joins, and query structure concepts covered throughout this course.
- The final topic in this module covers SQL performance interview questions, tying this entire module together.

