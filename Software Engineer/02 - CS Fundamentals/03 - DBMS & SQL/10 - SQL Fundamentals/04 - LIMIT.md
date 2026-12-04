# LIMIT

*DBMS & SQL › SQL Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-limit

The previous topic covered ORDER BY, controlling row order. This topic covers LIMIT, controlling how many rows a query actually returns, essential for anything from a top 10 leaderboard to paginating through a long list of results.

LIMIT and ORDER BY are used together constantly in real, practical queries, and understanding that combination well is genuinely important.

![A million matching rows being narrowed down by LIMIT 10 to just the first 10 returned](../images/sql-limit/1786041265449-317251712.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A dashboard needed to show only the five most recent orders, but the underlying query, without any LIMIT, was returning every single order in the entire table, tens of thousands of rows, most of which the dashboard never even displayed. Adding ORDER BY created_at DESC LIMIT 5 fixed this directly, the database now only had to find and return exactly the five rows the dashboard actually needed, dramatically reducing wasted work.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Returning every single matching row when only a small handful are actually needed wastes real bandwidth, memory, and database effort, especially at scale.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> LIMIT restricts a query to only return a specific number of rows, letting you fetch exactly a top handful, or a specific page of results, without wasting effort on rows you will never actually use.

---

## 2. Core Concepts

### 2.1 The basic LIMIT structure

LIMIT comes at the end of a query, and names the maximum number of rows to return, like LIMIT 10.

### 2.2 LIMIT with ORDER BY

LIMIT is almost always used together with ORDER BY, since limiting an unordered result means you have no real control over which specific rows you actually get back.

### 2.3 OFFSET, for pagination

OFFSET skips a specific number of rows before starting to return results, and combined with LIMIT, is the standard way to implement pagination, page by page.

### 2.4 LIMIT without ORDER BY

Using LIMIT without ORDER BY does not guarantee which specific rows you get back, the database can return any matching rows it happens to find first, which can vary between runs.

### 2.5 Performance benefit

LIMIT, especially combined with an indexed ORDER BY column, lets the database stop searching once it has found enough matching rows, rather than processing the entire result set.

| Clause | Purpose |
|---|---|
| LIMIT n | Return at most n rows |
| OFFSET n | Skip the first n rows before returning results |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using LIMIT for pagination**
> 
> - Decide the page size, like 10 rows per page.
> - Add ORDER BY on a column that gives a consistent, meaningful order.
> - Add LIMIT with your chosen page size.
> - Add OFFSET, calculated as page size times the zero based page number, to fetch a specific page.

![ORDER BY price DESC combined with LIMIT 5, returning the 5 most expensive products](../images/sql-limit/1786041267343-183740173.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

LIMIT combined with OFFSET is the standard way to implement pagination, each page skipping a specific number of prior rows before returning the next batch.

![LIMIT 10 OFFSET 0 returning page 1, LIMIT 10 OFFSET 10 returning page 2](../images/sql-limit/1786041268878-475056652.png)

Using LIMIT without an ORDER BY leaves the specific returned rows genuinely unpredictable, since the database makes no promise about which rows come first without an explicit sort.

![LIMIT without ORDER BY leaving which specific rows come back unpredictable, and possibly inconsistent between runs](../images/sql-limit/1786041270426-60066742.png)

---

## 5. Examples

### 5.1 A simple example

SELECT star FROM products ORDER BY price DESC LIMIT 5, returning the five most expensive products.

### 5.2 A slightly bigger example

SELECT star FROM orders ORDER BY created_at DESC LIMIT 10 OFFSET 20, returning the third page of ten recent orders.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A social media feed uses LIMIT constantly to fetch only the next batch of posts as a user scrolls, rather than loading the entire feed history at once. Combined with ORDER BY on a timestamp, and often a more efficient pagination technique than plain OFFSET for very large feeds, this keeps each page load fast regardless of how much total history exists.

---

## 6. Code Implementation

LIMIT and OFFSET used together for basic pagination.

```sql
-- The 5 most recent orders.
SELECT * FROM orders ORDER BY created_at DESC LIMIT 5;

-- Page 1 of orders, 10 per page.
SELECT * FROM orders ORDER BY created_at DESC LIMIT 10 OFFSET 0;

-- Page 2 of orders, 10 per page.
SELECT * FROM orders ORDER BY created_at DESC LIMIT 10 OFFSET 10;

-- Page 3 of orders, 10 per page.
SELECT * FROM orders ORDER BY created_at DESC LIMIT 10 OFFSET 20;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both using this same standard LIMIT and OFFSET syntax.
- ORMs, translating .limit() and .offset() method calls into actual SQL LIMIT and OFFSET clauses.
- API frameworks, commonly building pagination features directly on top of this same LIMIT and OFFSET pattern.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- LIMIT reduces wasted effort by fetching only the specific number of rows actually needed.
- Combined with ORDER BY, it reliably gives you a top or bottom subset of results.
- It is the standard, well understood foundation for implementing pagination.

### 8.2 Limitations

- A large OFFSET value can still be genuinely slow, since the database often has to scan through and discard every skipped row first.
- LIMIT without ORDER BY gives no real guarantee about which specific rows are returned.
- For very deep pagination on huge tables, a different technique, like keyset pagination, often performs better than OFFSET.

### 8.3 Alternatives to consider

For very large, deeply paginated result sets, keyset pagination, filtering with WHERE on the last seen value instead of using OFFSET, generally performs significantly better.

---

## 9. Best Practices

- Always pair LIMIT with an explicit ORDER BY, to get a predictable, meaningful subset of rows.
- Watch for performance issues with a large OFFSET on very large tables, especially deep into pagination.
- Consider keyset pagination for genuinely large, deeply paginated result sets.

---

## 10. Real Company Usage

Social media feeds and content platforms rely on LIMIT constantly for infinite scroll and pagination features.

E-commerce product listings use LIMIT and OFFSET, or a more advanced pagination technique, to show results page by page.

Dashboards use LIMIT to show only a manageable top subset of results, like the top ten most recent alerts.

---

## 11. Hands-on Project

Practice implementing basic pagination using LIMIT and OFFSET.

1. Create an orders table and insert at least thirty sample rows.
2. Write a query returning the first page of ten orders, ordered by created_at descending.
3. Write queries for the second and third pages, adjusting OFFSET accordingly.
4. Confirm no rows repeat across the three pages, and every row is eventually covered.

---

## 12. Production Tips & Debugging

- If pagination becomes noticeably slower on later pages, investigate whether a large OFFSET is the cause.
- Always confirm ORDER BY is present alongside LIMIT, to get consistent, predictable results.
- Consider keyset pagination if OFFSET based pagination genuinely becomes a measured performance problem.

> **Common mistake**
> 
> Using LIMIT without an ORDER BY, and being confused when a second run of the exact same query returns a genuinely different set of rows than the first run.

---

## 13. Summary

LIMIT restricts a query to return at most a specific number of rows, and combined with ORDER BY and OFFSET, forms the standard foundation for pagination.

- Always pair LIMIT with an explicit ORDER BY for predictable, meaningful results.
- A large OFFSET can become slow on very large tables, worth watching for at real scale.
- The next topic covers DISTINCT, removing duplicate rows from a query result.

