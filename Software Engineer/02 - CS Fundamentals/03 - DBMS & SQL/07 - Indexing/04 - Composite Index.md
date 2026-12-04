# Composite Index

*DBMS & SQL › Indexing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/composite-index

The previous two topics covered clustered and non-clustered indexes, both built on a single column. This topic covers the composite index, an index built across more than one column together, which is genuinely common in real, practical query patterns.

Composite indexes come with one specific rule, the leftmost prefix rule, that trips up a lot of people at first, so this topic spends real time making that clear.

![An index on last_name and first_name together, forming one combined, ordered composite structure](../images/composite-index/1786040311268-28636880.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had separate single column indexes on city and age, and their most common query filtered by both city and age together. They discovered, using EXPLAIN, that the database could really only use one of these indexes efficiently at a time, and still had to filter the remaining rows manually. Replacing the two separate indexes with a single composite index on city and age together let the database satisfy that combined condition directly and efficiently, in one pass.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a query genuinely filters on more than one column together, separate single column indexes cannot combine as efficiently as one index built specifically across both columns.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A composite index lets the database satisfy a multi column filter condition efficiently in one pass, but only when you understand and respect the leftmost prefix rule governing how it can actually be used.

---

## 2. Core Concepts

### 2.1 What a composite index is

A composite index, also called a multi column index, is a single index built across two or more columns together, ordered first by the first column, then by the second, and so on.

### 2.2 The leftmost prefix rule

A composite index can be used efficiently for queries filtering on its leftmost column alone, or its leftmost columns together, in order, but generally cannot be used efficiently for a query that skips the leftmost column entirely.

### 2.3 Column order matters

The order columns are listed in when creating a composite index genuinely matters, an index on city then age is not the same as one on age then city, for the purpose of the leftmost prefix rule.

### 2.4 When to use a composite index

A composite index makes sense when your real, common queries filter on the same combination of columns together, matching that exact pattern in the index column order.

### 2.5 Composite versus separate indexes

A composite index is more efficient than two separate single column indexes specifically for queries filtering on both columns together, since the database does not need to combine two separate index results.

| Query Filters On | Index on (city, age) Usable |
|---|---|
| city alone | Yes, uses the leftmost column |
| city and age together | Yes, uses both columns in order |
| age alone | No, age is not the leftmost column |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, designing a composite index**
> 
> - Identify your real, common query patterns that filter on more than one column together.
> - Order the columns in the index starting with the one most often used alone, or used in equality filters.
> - Create the composite index in that specific column order.
> - Verify with EXPLAIN that queries matching the leftmost prefix actually use the index.

![An index on city then age, usable for a query on city alone, but not usable for a query on age alone](../images/composite-index/1786040313210-148381977.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Column order in a composite index directly determines which queries can actually use it efficiently, an index ordered city then age serves different queries than one ordered age then city.

![An index ordered city then age serving city based queries, an index ordered age then city serving age based queries](../images/composite-index/1786040314932-87480808.png)

Two separate single column indexes cannot combine as efficiently as one composite index built specifically to serve a query filtering on both columns together.

![Two separate single column indexes not combining efficiently, compared with one composite index efficiently supporting a combined filter](../images/composite-index/1786040316642-231025342.png)

---

## 5. Examples

### 5.1 A simple example

A composite index on last_name and first_name together, supporting a common search by last name, or by last name and first name together.

### 5.2 A slightly bigger example

A composite index on customer_id and order_date, efficiently supporting a query fetching a specific customer orders within a date range.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce platform frequently queries orders filtered by both status and created_at together, for a dashboard showing recent pending orders. A composite index on status and created_at, in that column order, lets this specific, frequent query run efficiently in one pass, while a single column index on either column alone would have left the database doing extra, unnecessary work to combine the results.

---

## 6. Code Implementation

Creating and using a composite index, respecting the leftmost prefix rule.

```sql
CREATE TABLE orders (
    id INT PRIMARY KEY,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

-- Composite index, ordered status first, then created_at.
CREATE INDEX idx_orders_status_created ON orders(status, created_at);

-- Uses the index efficiently, filters on the leftmost column, status.
SELECT * FROM orders WHERE status = 'pending';

-- Also uses the index efficiently, filters on both columns in order.
SELECT * FROM orders WHERE status = 'pending' AND created_at >= '2026-01-01';

-- Does NOT use this index efficiently, skips the leftmost column.
SELECT * FROM orders WHERE created_at >= '2026-01-01';
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting composite, multi column indexes.
- EXPLAIN, essential for confirming whether a query is actually respecting the leftmost prefix rule.
- Query pattern analysis tools, sometimes used to identify which column combinations genuinely deserve a composite index.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A composite index efficiently supports queries filtering on multiple columns together, in one pass.
- It can often replace several separate single column indexes, reducing overall write overhead.
- It also supports queries filtering on just its leftmost column or columns, offering some flexibility.

### 8.2 Limitations

- It cannot be used efficiently by a query that skips its leftmost column, the leftmost prefix rule is strict.
- Column order must be chosen carefully, based on real, actual query patterns, not guessed.
- A composite index across many columns can become large, adding more storage and write overhead than a smaller, single column index.

### 8.3 Alternatives to consider

If your application genuinely queries different single columns independently, and rarely together, separate single column indexes may serve better than one composite index.

---

## 9. Best Practices

- Order composite index columns to match your real, common query filter patterns, most selective or most frequently filtered alone first.
- Use EXPLAIN to confirm your composite index is actually being used as expected.
- Avoid creating an overly wide composite index across columns rarely queried together.

---

## 10. Real Company Usage

E-commerce dashboards commonly use composite indexes matching their exact, frequent multi column filter patterns.

Database administrators review query logs specifically to identify good composite index candidates.

Search heavy applications often use composite indexes combining a category style column with a sortable column, like date or price.

---

## 11. Hands-on Project

Practice designing and testing a composite index.

1. Create an orders table with status and created_at columns, and insert sample rows.
2. Add a composite index on status and created_at, in that order.
3. Run a query filtering on status alone, and confirm with EXPLAIN it uses the index.
4. Run a query filtering on created_at alone, and confirm with EXPLAIN it does not use this specific index.

---

## 12. Production Tips & Debugging

- If a query filtering on multiple columns is slow, check whether a composite index matching that exact combination and order exists.
- Use EXPLAIN specifically to check whether the leftmost prefix rule is being respected by your actual queries.
- Review composite index column order periodically as real query patterns evolve over time.

> **Common mistake**
> 
> Creating a composite index on columns A and B, and then being confused when a query filtering only on column B does not use that index at all, missing that the leftmost prefix rule requires filtering on column A first.

---

## 13. Summary

A composite index combines two or more columns into a single, ordered index, efficiently supporting queries that filter on those columns together, subject to the leftmost prefix rule.

- Column order in a composite index genuinely matters, and should match your real, common query patterns.
- A query skipping the leftmost column generally cannot use a composite index efficiently.
- The next topic covers covering indexes, a related idea that can avoid an extra lookup step entirely.

