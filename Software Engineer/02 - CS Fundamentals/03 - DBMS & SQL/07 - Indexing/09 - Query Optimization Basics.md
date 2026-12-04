# Query Optimization Basics

*DBMS & SQL › Indexing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/query-optimization-basics

This module has covered indexing in real depth, clustered, non-clustered, composite, covering, B-Tree, and hash indexes, along with the tradeoffs involved. This final topic pulls it all together into practical query optimization basics, the everyday habits that make real queries fast.

Good query optimization is less about memorizing tricks, and much more about forming the habit of actually measuring before making a change, exactly the approach this topic focuses on.

![A slow query being improved through query optimization into a fast, efficient one](../images/query-optimization-basics/1786040616020-466726545.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer noticed a specific page loading slowly, and immediately assumed the fix was to add more indexes everywhere on that table. Before doing that, they ran EXPLAIN on the actual slow query, and discovered the real problem was completely different, the query used SELECT star and fetched twenty columns when the page only actually displayed three, wasting real time and bandwidth on data nobody needed. Fixing the query itself, not adding a single new index, solved the problem completely.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Guessing at a performance fix, without actually measuring the real cause first, often wastes real effort and can even fail to fix the actual, underlying problem at all.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A small set of practical habits, always starting with EXPLAIN, selecting only needed columns, and indexing deliberately, based on what earlier topics in this module covered, consistently keeps real queries fast.

---

## 2. Core Concepts

### 2.1 Always start with EXPLAIN

Before changing anything, run EXPLAIN, or EXPLAIN ANALYZE, on the actual slow query, to see the real execution plan the database is using, rather than guessing at the cause.

### 2.2 Avoid SELECT star

Fetching every column with SELECT star, when only a few are actually needed, wastes bandwidth, memory, and can prevent a covering index, covered earlier in this module, from being used effectively.

### 2.3 Filter early and specifically

A WHERE clause that filters on an indexed column, matching the leftmost prefix rule for a composite index, lets the database narrow down rows efficiently instead of scanning everything.

### 2.4 Watch for full table scans

An EXPLAIN plan showing a full table scan, called a Seq Scan in PostgreSQL, on a large, frequently filtered table is a strong signal a helpful index might be missing.

### 2.5 Optimize iteratively

Apply one targeted change at a time, and measure again with EXPLAIN afterward, confirming the change actually helped before moving on to the next potential improvement.

| Habit | Why It Helps |
|---|---|
| Run EXPLAIN first | Shows the real cause, instead of a guess |
| Avoid SELECT star | Fetches only the data actually needed |
| Filter on indexed columns | Lets the database narrow rows efficiently |
| Optimize iteratively | Confirms each change genuinely helped |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a basic query optimization pass**
> 
> - Identify the specific, actually slow query, rather than optimizing broadly and blindly.
> - Run EXPLAIN ANALYZE to see the real execution plan and actual timing.
> - Check for a full table scan, missing index usage, or an unnecessary SELECT star.
> - Apply one targeted fix, like adding an index or trimming selected columns.
> - Run EXPLAIN ANALYZE again to confirm the change genuinely improved things.

![Suspecting a query is slow, running EXPLAIN first, and seeing the actual plan instead of guessing](../images/query-optimization-basics/1786040618351-431595187.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Fetching every column with SELECT star wastes bandwidth and memory on unused data, while selecting only the specific columns actually needed keeps a query lean and efficient.

![SELECT star fetching every column and wasting resources, compared with selecting only the specific columns actually needed](../images/query-optimization-basics/1786040619967-136594919.png)

An EXPLAIN plan showing a full table scan on a large, frequently filtered table is a strong, practical signal that a helpful index, covered throughout this module, is likely missing.

![An EXPLAIN plan showing a full table scan on a large, frequently filtered table, a strong signal a helpful index is missing](../images/query-optimization-basics/1786040621539-857019376.png)

Query optimization works best as a repeating cycle, measure with EXPLAIN, identify the actual bottleneck, apply a targeted fix, then measure again to confirm real improvement.

![A repeating cycle of measuring with EXPLAIN, identifying the bottleneck, applying a fix, and measuring again](../images/query-optimization-basics/1786040623264-817238469.png)

---

## 5. Examples

### 5.1 A simple example

Changing SELECT star to SELECT id, name from a users listing page, fetching only the columns actually displayed.

### 5.2 A slightly bigger example

Adding an index on a status column after EXPLAIN reveals a frequently run query is doing a full table scan filtering on exactly that column.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A platform team investigating a slow dashboard consistently starts with EXPLAIN ANALYZE on the actual, specific query, rather than guessing whether the problem is indexing, an inefficient join, covered in a later module, or simply fetching too much unnecessary data. This measurement-first habit, applied consistently, is what separates teams that fix the real, root cause quickly from teams that spend real effort chasing the wrong assumption.

---

## 6. Code Implementation

A basic before and after query optimization pass.

```sql
-- Before: fetches every column, and EXPLAIN shows a full table scan.
EXPLAIN ANALYZE
SELECT * FROM orders WHERE status = 'pending';

-- After: an index on status, and selecting only needed columns.
CREATE INDEX idx_orders_status ON orders(status);

EXPLAIN ANALYZE
SELECT id, customer_id, order_date FROM orders WHERE status = 'pending';
-- The plan should now show an index scan, or index only scan,
-- instead of a full table scan, and reduced actual execution time.
```

---

## 7. Libraries & Ecosystem

- EXPLAIN and EXPLAIN ANALYZE, the essential, built in tools for every relational database covered in this course.
- Database specific slow query logs, useful for identifying which real queries deserve optimization attention first.
- Query performance monitoring tools, often visualizing EXPLAIN plans for easier reading.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Measuring first with EXPLAIN consistently leads to fixing the actual, real problem, not a guessed one.
- These basic habits apply broadly, across almost every query you will ever write.
- They build directly on the indexing concepts covered throughout this entire module.

### 8.2 Limitations

- Reading an EXPLAIN plan well takes some practice, it is not always immediately obvious what it means.
- Some slow queries have a deeper cause, like a genuinely inefficient join, covered in a later module, not fixable through indexing alone.
- Optimization takes real, deliberate time, and should be spent where it actually matters, on genuinely slow, frequent queries.

### 8.3 Alternatives to consider

For a query that already runs comfortably fast and infrequently, spending optimization effort there is usually not worth it, focus instead on your genuinely slow, high frequency queries.

---

## 9. Best Practices

- Always run EXPLAIN before assuming you know why a query is slow.
- Select only the specific columns a query actually needs, avoiding SELECT star out of habit.
- Apply one change at a time, and re-measure, confirming each fix genuinely helped before moving to the next.

---

## 10. Real Company Usage

Performance engineering teams treat EXPLAIN as their first, standard step for any reported slow query.

Code review processes at many companies flag unnecessary SELECT star usage as a routine, easy improvement.

Database administrators regularly review slow query logs, applying this same measure-first, targeted-fix approach.

---

## 11. Hands-on Project

Practice a complete, basic query optimization pass.

1. Create a table with a reasonable number of rows and run a query using SELECT star with an unindexed filter.
2. Run EXPLAIN ANALYZE and note the plan and actual execution time.
3. Add an appropriate index, and rewrite the query to select only needed columns.
4. Run EXPLAIN ANALYZE again and confirm the measured improvement.

---

## 12. Production Tips & Debugging

- Make EXPLAIN your first step for any reported slow query, before touching any code or schema.
- Watch specifically for full table scans on large, frequently filtered tables in your EXPLAIN output.
- Re-measure after every single change, confirming it genuinely helped rather than assuming it did.

> **Common mistake**
> 
> Adding an index, or rewriting a query, based purely on a guess about what might be slow, without ever actually running EXPLAIN to confirm the real, actual cause first.

---

## 13. Summary

Query optimization basics come down to a few consistent habits, always measure first with EXPLAIN, avoid fetching unnecessary columns, and apply targeted fixes iteratively.

- These habits build directly on the indexing concepts covered throughout this module.
- A measurement-first approach consistently beats guessing at what might be slow.
- This closes out the Indexing module. The next module covers database scaling, how databases handle genuinely large, growing amounts of data and traffic.

