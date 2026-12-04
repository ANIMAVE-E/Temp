# Index Tradeoffs

*DBMS & SQL › Indexing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/index-tradeoffs

The last several topics covered different index types in detail. This topic pulls together the actual cost side of that equation, index tradeoffs, since every index you add is a deliberate tradeoff, not a purely free performance win.

Understanding this tradeoff clearly is what separates thoughtful, deliberate indexing from simply adding an index to every column and hoping for the best.

![Faster reads on one side, slower writes and more storage on the other, the core index tradeoff](../images/index-tradeoffs/1786040554510-253152809.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team, worried about read performance, added an index on nearly every column of a heavily written orders table, ten indexes in total. Within a few weeks, they noticed order creation, a simple INSERT, had become noticeably slower, since every single one of those ten indexes had to be updated on every new order. After reviewing actual query patterns and removing the seven indexes that were rarely, if ever, actually used by a real query, write performance improved significantly, with no real loss to read performance anywhere.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Adding indexes without genuinely considering their cost, extra storage and slower writes, can quietly hurt overall performance, especially on tables that are written to frequently.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding the real tradeoff, faster reads against slower writes and more storage, lets you index deliberately, based on actual query patterns, instead of by habit or guesswork.

---

## 2. Core Concepts

### 2.1 The core tradeoff

Every index speeds up reads that match it, but costs some write overhead and extra storage, since the index itself has to be built, maintained, and stored alongside the table.

### 2.2 Write overhead

Every INSERT, UPDATE, or DELETE on a table has to update every single index defined on that table too, not just the underlying data, so more indexes genuinely mean more work per write.

### 2.3 Storage cost

Each index takes up real, additional disk space, on top of the table data itself, and a covering index with several included columns, covered earlier in this module, can use even more.

### 2.4 Diminishing returns

Adding more and more indexes does not keep giving you proportional read benefit, past a certain point, an index that is rarely or never actually used purely adds cost, with no meaningful benefit.

### 2.5 The deliberate approach

The right approach is to index specific, genuinely frequent query patterns deliberately, and to review and remove indexes that turn out to be rarely used in practice.

| Factor | More Indexes |
|---|---|
| Read performance | Improves, for queries matching an index |
| Write performance | Degrades, every index needs updating too |
| Storage usage | Increases, each index takes real disk space |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, deciding whether to add an index**
> 
> - Identify a genuinely frequent, real query pattern that is currently slow.
> - Confirm with EXPLAIN that the query is doing a full table scan or an inefficient plan.
> - Add an index matching that specific pattern, and re-check with EXPLAIN.
> - Monitor write performance and storage usage on that table afterward.
> - Periodically review index usage, and remove any that turn out to be rarely or never used.

![An INSERT, UPDATE, or DELETE requiring every index on that table to also be updated, meaning more indexes create more work per write](../images/index-tradeoffs/1786040556494-161713049.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Each index adds real, additional disk space on top of the table data itself, a cost that grows with both the number of indexes and the size of the indexed columns.

![Table data plus every index built on top of it, using real, additional disk space](../images/index-tradeoffs/1786040558219-668360205.png)

A table with many rarely used indexes pays the write and storage cost repeatedly, for very little actual read benefit in return.

![A table with ten rarely used indexes, resulting in slow writes for little real read benefit](../images/index-tradeoffs/1786040559784-823251643.png)

Indexing deliberately, based on actual, real query patterns, strikes the right balance, fast reads exactly where they matter, without unnecessary write cost elsewhere.

![Indexing deliberately based on real query patterns, achieving fast reads where they matter without unnecessary write cost](../images/index-tradeoffs/1786040561430-943406884.png)

---

## 5. Examples

### 5.1 A simple example

A rarely written reference table, like a list of countries, can afford several indexes freely, since write cost is not a real concern there.

### 5.2 A slightly bigger example

A heavily written orders table needs a more careful, deliberate selection of indexes, since every extra index adds real cost to every single order created.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A high traffic e-commerce platform regularly audits index usage across its busiest, most heavily written tables, specifically looking for indexes that are rarely or never actually used by real queries. Removing unused indexes on tables like orders, which are written to constantly, has measurably improved their write throughput, without any real, noticeable loss to read performance anywhere.

---

## 6. Code Implementation

Checking real index usage statistics to identify candidates for removal.

```sql
-- PostgreSQL: check how often each index is actually used.
SELECT indexrelname AS index_name, idx_scan AS times_used
FROM pg_stat_user_indexes
WHERE relname = 'orders'
ORDER BY idx_scan ASC;

-- An index with idx_scan close to zero, on a heavily written table,
-- is a strong candidate for review and possible removal.
DROP INDEX idx_orders_rarely_used;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL pg_stat_user_indexes, a built in view showing real index usage statistics.
- MySQL performance_schema, offering similar index usage insight.
- Database monitoring and query performance tools, often surfacing unused index recommendations automatically.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Thinking about this tradeoff deliberately leads to a genuinely well tuned, balanced schema.
- Regularly reviewing index usage catches and removes waste before it becomes a real problem.
- Understanding this tradeoff prevents both under indexing, slow reads, and over indexing, slow writes.

### 8.2 Limitations

- Index usage statistics need to be reviewed periodically, they are not a one time check.
- Removing an index that turns out to still be occasionally needed can cause an unexpected regression.
- The right balance genuinely depends on your specific table read versus write ratio, there is no universal number.

### 8.3 Alternatives to consider

For a table that is read far more often than written, leaning toward more indexes is usually the right call, the opposite is true for a heavily written table.

---

## 9. Best Practices

- Add indexes deliberately, based on real, measured query patterns, not guesswork.
- Review index usage statistics periodically, especially on heavily written tables.
- Remove indexes that are consistently unused, after confirming they are genuinely safe to drop.

---

## 10. Real Company Usage

High traffic platforms regularly audit index usage across their busiest tables as a standard performance practice.

Database administrators balance read and write performance deliberately, tailoring index strategy per table.

Companies with heavily written tables, like orders or events, are especially careful about which indexes they genuinely keep.

---

## 11. Hands-on Project

Practice measuring and reasoning about the index tradeoff directly.

1. Create a table and insert a large number of rows without any extra indexes, and time a bulk insert.
2. Add several indexes to the same table, and time the same bulk insert again.
3. Compare the difference, and note how it scales with the number of indexes.
4. Check index usage statistics and identify which of your added indexes were not actually used by your test queries.

---

## 12. Production Tips & Debugging

- If writes to a specific table are unexpectedly slow, check how many indexes that table actually has.
- Use real index usage statistics, not assumptions, when deciding whether to remove an index.
- Be especially deliberate about indexing on your most heavily written, highest traffic tables.

> **Common mistake**
> 
> Adding an index for every column that might conceivably be queried someday, without checking real usage, and only noticing the resulting write performance cost much later, once it has already been quietly accumulating in production.

---

## 13. Summary

Every index trades faster reads for some write overhead and extra storage, and indexing deliberately, based on real query patterns, is what keeps that tradeoff genuinely worth it.

- Review index usage periodically, especially on heavily written tables, and remove what is not genuinely earning its cost.
- The right amount of indexing depends on your specific table read versus write ratio.
- The next and final topic in this module covers query optimization basics, using indexes and other techniques together to make real queries fast.

