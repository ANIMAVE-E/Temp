# SQL Cheat Sheet

*DBMS & SQL › SQL Interview Patterns*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-cheat-sheet

This entire course has walked through relational databases from the ground up, why databases exist, how to design and normalize a schema, transactions and concurrency, indexing, scaling, and every layer of SQL itself, from a basic SELECT through advanced interview patterns. This final topic pulls every module into one single, practical cheat sheet.

Treat this topic as your genuine, go-to quick reference, not a replacement for the deeper understanding built up across every earlier topic in this course.

![The whole course summarized, fundamentals and design, transactions and indexing, and SQL from SELECT through advanced patterns](../images/sql-cheat-sheet/1786043453053-996366318.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer preparing for a final round interview, after working through this entire course module by module, found themselves wanting one single, condensed page to review the night before, rather than flipping back through every individual topic again. Pulling the core syntax, the SQL execution order, the join family, and the named interview patterns into one place gave them exactly that, a genuinely fast, effective final review covering everything this course has built up together.

### 1.2 The business problem

> 💡 **The business problem**
> 
> After learning a large amount of genuinely connected material across many topics, having no single, condensed summary makes a final, quick review before a real interview or a real task noticeably harder than it needs to be.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A single, well organized cheat sheet, pulling together the essential syntax and patterns from every module in this course, gives you a genuinely fast, reliable way to review or double check anything covered.

---

## 2. Core Concepts

### 2.1 Fundamentals and design, recap

A database exists to manage structured, concurrent, and durable data. ACID properties, atomicity, consistency, isolation, durability, are the guarantees a transaction provides. Normalization, 1NF through BCNF, removes redundant data by ensuring each fact lives in exactly one place.

### 2.2 Transactions, indexing, and scaling, recap

BEGIN, COMMIT, and ROLLBACK control a transaction. Isolation levels, Read Committed through Serializable, control which concurrency problems, dirty reads, non-repeatable reads, phantom reads, are prevented. Indexes, B-Tree by default, speed up matching reads at the cost of write overhead. Read replicas, sharding, and partitioning scale a database beyond a single server.

### 2.3 Core SQL syntax, recap

SELECT chooses columns, WHERE filters rows, ORDER BY sorts, LIMIT restricts row count, GROUP BY forms groups, and HAVING filters those groups, using aggregate functions like COUNT, SUM, AVG, MIN, and MAX.

### 2.4 Joins and advanced SQL, recap

INNER JOIN returns matched rows only, LEFT JOIN keeps every row from one side, FULL JOIN keeps every row from both. Subqueries, CTEs, and window functions, OVER, PARTITION BY, and ranking functions, express genuinely complex, multi step logic.

### 2.5 Interview patterns, recap

Top-N and Nth highest use LIMIT or DENSE_RANK. Running totals use SUM OVER ordered by a sequence column. Consecutive records and gaps and islands use the row number subtraction trick. Duplicate detection uses GROUP BY, HAVING, and ROW_NUMBER together.

| Module Theme | Core Tools |
|---|---|
| Fundamentals and design | ACID, normalization, keys, relationships |
| Transactions and concurrency | BEGIN, COMMIT, ROLLBACK, isolation levels |
| Indexing and scaling | B-Tree indexes, read replicas, sharding |
| SQL fundamentals and filtering | SELECT, WHERE, GROUP BY, HAVING, aggregates |
| Joins and advanced SQL | JOIN types, subqueries, CTEs, window functions |
| Interview patterns | Top-N, running totals, gaps and islands, duplicates |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using this cheat sheet effectively**
> 
> - Identify which part of a problem you are working on, schema design, a transaction, or a query.
> - Recall the relevant module theme from the summary table above.
> - Reference the specific syntax or named pattern that matches.
> - If genuinely unsure, revisit the full, original topic in this course for the deeper explanation and reasoning behind it.

![The full SQL execution order, FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY, and LIMIT](../images/sql-cheat-sheet/1786043455135-539045209.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The join family, covered across an entire module, reduces to four core behaviors, INNER for matched rows only, LEFT for every row on one side, FULL for every row on both sides, and CROSS for every possible combination.

![The join family recap, INNER matched only, LEFT every left row, FULL every row on both sides, CROSS every combination](../images/sql-cheat-sheet/1786043456763-563726413.png)

The interview patterns covered in this final module reduce to four genuinely reusable techniques, Top-N and Nth highest, running totals, consecutive records and gaps and islands, and duplicate detection.

![The interview patterns recap, Top-N and Nth highest, running totals, consecutive records and gaps and islands, and duplicate detection](../images/sql-cheat-sheet/1786043458400-83599693.png)

---

## 5. Examples

### 5.1 A simple example

A quick syntax check, SELECT column FROM table WHERE condition ORDER BY column LIMIT n, the core shape covered across the SQL Fundamentals module.

### 5.2 A slightly bigger example

A quick pattern check, WITH ranked AS SELECT star, RANK OVER PARTITION BY group ORDER BY value DESC FROM table, then SELECT star FROM ranked WHERE rank less than or equal to N, the Top-N per group pattern.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An engineer keeps a personal, well organized cheat sheet exactly like this one pinned in their notes, referencing it during real, everyday work whenever writing a query that needs a pattern they have not used in a while, treating it as a genuinely practical tool for real production work, not just interview preparation.

---

## 6. Code Implementation

A condensed, single reference covering the most essential syntax from across this entire course.

```sql
-- Core query shape.
SELECT DISTINCT col1, col2 FROM table_name
WHERE condition
GROUP BY col1
HAVING COUNT(*) > 1
ORDER BY col1 DESC
LIMIT 10;

-- Joins.
SELECT * FROM a JOIN b ON a.id = b.a_id;          -- INNER
SELECT * FROM a LEFT JOIN b ON a.id = b.a_id;      -- LEFT

-- Transactions.
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;

-- Window functions.
SELECT *, SUM(total) OVER (PARTITION BY customer_id ORDER BY order_date) AS running_total,
       RANK() OVER (PARTITION BY customer_id ORDER BY total DESC) AS rnk
FROM orders;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, the two relational databases every example throughout this course has been grounded in.
- EXPLAIN and EXPLAIN ANALYZE, covered in the SQL Optimization module, your first step for any real performance question.
- This entire course, organized module by module, as the deeper reference behind every entry in this cheat sheet.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A single, condensed reference makes final review before an interview or a real task genuinely fast.
- It reinforces the connections between modules, showing how earlier concepts feed directly into later ones.
- It is organized by real, practical theme, matching how questions and problems actually show up in practice.

### 8.2 Limitations

- A cheat sheet alone cannot replace the deeper reasoning and understanding built up across every full topic in this course.
- It necessarily compresses genuinely important nuance, like isolation level tradeoffs or index selectivity, covered in full elsewhere.
- It should be used as a memory aid and quick reference, not as the primary way to learn this material for the first time.

### 8.3 Alternatives to consider

For genuinely deep understanding of any specific topic summarized here, always revisit that topic full, original content, rather than relying on this condensed summary alone.

---

## 9. Best Practices

- Use this cheat sheet as a quick reminder, not a substitute for genuinely understanding the reasoning behind each pattern.
- Revisit the full, original topic whenever a quick reminder here is not quite enough to solve the actual problem in front of you.
- Practice writing these patterns from memory regularly, rather than only ever reading this summary passively.

---

## 10. Real Company Usage

Engineers across every kind of company maintain personal cheat sheets exactly like this one for genuinely everyday reference.

Interview preparation courses and bootcamps commonly close with a consolidated summary, exactly this kind of capstone review.

This condensed reference reflects the real, practical skill set expected of anyone working seriously with relational databases and SQL.

---

## 11. Hands-on Project

Practice using this cheat sheet as a genuine final review of the entire course.

1. Without looking anything up, write the full SQL execution order from memory.
2. Without looking anything up, write the Top-N per group pattern using RANK and a CTE from memory.
3. Pick any three topics from this course at random, and explain each one out loud in under a minute, using only this cheat sheet as a prompt.
4. Identify any area that still feels shaky, and revisit that specific, full topic for a deeper review.

---

## 12. Production Tips & Debugging

- Keep a personal version of this cheat sheet updated with your own notes and examples as you gain more real, hands-on experience.
- When stuck on a real problem, use this cheat sheet to identify which module and pattern is actually relevant, then dig into that full topic.
- Revisit this cheat sheet periodically, even after you feel confident, real fluency comes from consistent, ongoing practice.

> **Common mistake**
> 
> Treating a cheat sheet as a genuine substitute for real understanding, memorizing the syntax shown here without ever practicing the reasoning behind it, and then struggling the moment a real question varies even slightly from the exact pattern shown.

---

## 13. Summary

This cheat sheet condenses the entire RDBMS and SQL course into one practical reference, fundamentals and design, transactions and indexing, core SQL syntax, joins and advanced SQL, and the named interview patterns covered in this final module.

- Use it as a genuinely fast review tool, not a replacement for the deeper understanding built up across every earlier topic.
- Every pattern summarized here traces back to a full, detailed topic covered somewhere earlier in this course.
- This closes out the entire RDBMS and SQL course, congratulations on working through every module, from why databases exist to advanced interview patterns.

