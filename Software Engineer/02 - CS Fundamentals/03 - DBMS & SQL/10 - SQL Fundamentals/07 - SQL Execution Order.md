# SQL Execution Order

*DBMS & SQL › SQL Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-execution-order

This module has covered SELECT, WHERE, ORDER BY, LIMIT, DISTINCT, and aliases individually. This final topic ties them together by covering SQL execution order, the actual sequence a database processes these clauses in, which is genuinely different from the order you physically type them in.

Understanding execution order clearly explains a few confusing behaviors you will otherwise run into, and it is a genuinely common, important interview topic too.

![SELECT written first in a query, but the database actually executing FROM first, and SELECT much later](../images/sql-execution-order/1786041426557-103486988.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer wrote SELECT price * quantity AS total FROM orders WHERE total greater than 1000, expecting the WHERE clause to filter using that new total alias just defined in SELECT. The query failed with an error, total does not exist. This confused them until they learned SQL execution order, WHERE actually runs before SELECT, so the total alias genuinely does not exist yet at the point WHERE is evaluated, even though SELECT is physically written first in the query text.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without understanding that SQL execution order differs from the order clauses are physically written in, certain query errors, like a WHERE clause failing to find a SELECT alias, seem genuinely confusing and unpredictable.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the real execution order, FROM, WHERE, then eventually SELECT, then ORDER BY, then LIMIT, explains exactly why certain things work or fail, and lets you reason correctly about any SQL query.

---

## 2. Core Concepts

### 2.1 Written order versus execution order

The order you physically type SQL clauses in, SELECT, FROM, WHERE, ORDER BY, is genuinely different from the order the database actually processes them in internally.

### 2.2 FROM runs first

FROM is processed first, since the database needs to know which table, or tables, it is actually working with before doing anything else.

### 2.3 WHERE runs before SELECT

WHERE runs next, filtering rows down before SELECT ever gets a chance to choose which columns to actually display, which is exactly why a SELECT alias cannot be used inside WHERE.

### 2.4 SELECT runs relatively late

SELECT, despite being written first, actually runs quite late in the real sequence, after filtering, and grouping and aggregation, covered in the next module, have already happened.

### 2.5 ORDER BY and LIMIT run last

ORDER BY runs after SELECT, since it can sort by a column alias defined there, and LIMIT runs last of all, trimming down the already sorted, already selected result.

| Step | Clause | What Happens |
|---|---|---|
| 1 | FROM | Identifies the table or tables to work with |
| 2 | WHERE | Filters rows before columns are chosen |
| 3 | SELECT | Chooses and computes the actual result columns |
| 4 | ORDER BY | Sorts the selected result |
| 5 | LIMIT | Trims the sorted result to a specific number of rows |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, tracing a query through its real execution order**
> 
> - FROM identifies the table, or tables, the query will work with.
> - WHERE filters those rows down, based on the raw, actual column values, not any alias.
> - SELECT chooses and computes the actual result columns, including any aliases.
> - ORDER BY sorts the resulting rows, and can reference a SELECT alias, since SELECT has already run.
> - LIMIT trims the final, sorted result down to the requested number of rows.

![WHERE running before SELECT, meaning a column alias defined in SELECT does not exist yet when WHERE actually runs](../images/sql-execution-order/1786041430059-895433183.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The full, real execution order runs FROM, then WHERE, then, for queries covered in the next module, GROUP BY and HAVING, then finally SELECT, ORDER BY, and LIMIT.

![The full real execution order, FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY, and LIMIT](../images/sql-execution-order/1786041428529-38301682.png)

This means the order you physically write a query in is not the order it actually runs in, understanding that difference explains several behaviors that would otherwise seem confusing.

![The written order, SELECT, FROM, WHERE, ORDER BY, compared with the actual execution order, FROM, WHERE, SELECT, ORDER BY](../images/sql-execution-order/1786041431609-248118857.png)

---

## 5. Examples

### 5.1 A simple example

A query with WHERE referencing an actual column, like WHERE price greater than 100, works fine, since price genuinely exists at the point WHERE runs.

### 5.2 A slightly bigger example

A query with ORDER BY referencing a SELECT alias, like ORDER BY total, works fine, since SELECT has already run by the time ORDER BY is evaluated.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A developer debugging a confusing SQL error, column does not exist, referring to an alias used inside a WHERE clause, traced the issue directly back to execution order, WHERE simply runs before SELECT, so that alias genuinely was not available yet. Understanding this one concept explained an error that otherwise looked completely inconsistent and confusing.

---

## 6. Code Implementation

An example showing where an alias can and cannot be used, based on execution order.

```sql
-- This FAILS: WHERE runs before SELECT, so the 'total' alias
-- does not exist yet at the point WHERE is evaluated.
-- SELECT price * quantity AS total FROM order_items WHERE total > 1000;

-- Correct: repeat the actual expression in WHERE instead.
SELECT price * quantity AS total
FROM order_items
WHERE price * quantity > 1000;

-- This WORKS: ORDER BY runs after SELECT, so it CAN use the alias.
SELECT price * quantity AS total
FROM order_items
ORDER BY total DESC;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both following this same standard SQL execution order.
- EXPLAIN, showing the actual execution plan, a related but distinct concept from this logical clause execution order.
- SQL reference documentation, a good place to double check alias visibility rules for your specific database.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding execution order explains confusing alias errors clearly, rather than leaving them a mystery.
- It builds a genuinely correct mental model for reasoning about any SQL query, no matter how complex.
- It directly explains behavior you will run into constantly once GROUP BY and HAVING are covered in the next module.

### 8.2 Limitations

- This logical execution order is somewhat separate from the actual physical execution plan a database optimizer might choose, covered in an earlier module.
- Some databases offer minor extensions or exceptions to strict standard behavior, worth checking for your specific system.
- It takes a bit of practice to build genuine intuition for, beyond just memorizing the raw sequence.

### 8.3 Alternatives to consider

If an alias genuinely needs to be reused in WHERE, repeating the full underlying expression, as shown in the code example, is the standard, correct workaround.

---

## 9. Best Practices

- Remember WHERE cannot reference a SELECT alias, repeat the actual expression instead if needed.
- Remember ORDER BY, running after SELECT, can safely reference a SELECT alias.
- Keep this execution order in mind whenever a query error mentions an alias that seems like it should exist.

---

## 10. Real Company Usage

Every SQL developer eventually runs into an alias related error explained directly by this execution order.

Technical interviews commonly test this exact concept, asking why a WHERE clause cannot use a SELECT alias.

Query review and debugging at every company handling SQL regularly relies on this same underlying mental model.

---

## 11. Hands-on Project

Practice observing SQL execution order directly.

1. Create an order_items table with price and quantity columns, and insert sample rows.
2. Write a query with a SELECT alias, and try referencing it in WHERE, observing the error.
3. Fix it by repeating the actual expression in WHERE instead.
4. Confirm that same alias works fine when referenced in ORDER BY instead.

---

## 12. Production Tips & Debugging

- If you get a column or alias does not exist error in WHERE, check whether you are trying to reference a SELECT alias there.
- Remember this execution order whenever debugging an unexpected SQL error involving aliases.
- Keep this mental model in mind especially once GROUP BY and HAVING, covered in the next module, are involved.

> **Common mistake**
> 
> Assuming SQL clauses execute in the same order they are physically written, and being confused when a perfectly reasonable looking WHERE clause fails simply because it tries to reference an alias that SELECT has not actually created yet at that point in execution.

---

## 13. Summary

SQL execution order runs FROM, then WHERE, then SELECT, then ORDER BY, then LIMIT, a genuinely different sequence from the order these clauses are physically written in.

- WHERE cannot reference a SELECT alias, since it runs before SELECT.
- ORDER BY can reference a SELECT alias, since it runs after SELECT.
- This closes out the SQL Fundamentals module. The next module covers SQL filtering and aggregation, starting with GROUP BY.

