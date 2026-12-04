# HAVING

*DBMS & SQL › SQL Filtering & Aggregation*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-having

The previous topic covered GROUP BY, forming groups of rows. This topic covers HAVING, filtering those groups themselves, after they have already been formed, something WHERE genuinely cannot do since it runs before grouping happens.

HAVING is a common source of confusion at first, since it looks similar to WHERE, but understanding the execution order topic from the previous module makes the real difference completely clear.

![Groups formed by GROUP BY being filtered by a HAVING condition, keeping only the groups that match](../images/sql-having/1786041546092-738506986.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A sales manager wanted to see only customers who had spent more than ten thousand rupees in total, not every customer. Writing WHERE SUM total greater than 10000 alongside GROUP BY failed immediately with an error, since WHERE runs before grouping and aggregation even happen, it genuinely cannot see a SUM result yet. Switching to HAVING SUM total greater than 10000 fixed it directly, since HAVING runs after groups and their aggregates already exist.

### 1.2 The business problem

> 💡 **The business problem**
> 
> WHERE filters individual rows before any grouping happens, so it genuinely cannot filter based on an aggregate result, like a group total, that does not exist yet at that point in execution.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> HAVING filters groups after GROUP BY and its aggregates have already been calculated, letting you filter based on an aggregate result, exactly what WHERE cannot do.

---

## 2. Core Concepts

### 2.1 The basic HAVING structure

HAVING comes after GROUP BY, and names a condition that each group, not each individual row, must satisfy, like HAVING COUNT star greater than 5.

### 2.2 WHERE filters rows, HAVING filters groups

WHERE filters individual rows before grouping happens. HAVING filters entire groups after grouping and aggregation have already happened.

### 2.3 HAVING can use aggregate functions

Because HAVING runs after aggregation, it can directly reference aggregate function results, like SUM or COUNT, something WHERE genuinely cannot do.

### 2.4 Using both WHERE and HAVING together

A single query can use WHERE to filter rows first, and HAVING to filter the resulting groups afterward, each doing the specific job it is actually meant for.

### 2.5 HAVING without an aggregate

HAVING can technically filter on a non aggregated, grouped column too, though WHERE is generally the more efficient, correct choice for that specific case, since it filters rows earlier, before grouping.

| Clause | Filters | Runs |
|---|---|---|
| WHERE | Individual rows | Before GROUP BY |
| HAVING | Entire groups | After GROUP BY |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using WHERE and HAVING together**
> 
> - Use WHERE first, to filter out individual rows you do not need at all, before any grouping happens.
> - Use GROUP BY to form groups from the remaining, filtered rows.
> - Calculate whatever aggregate values you need within each group.
> - Use HAVING to filter out entire groups based on those aggregate results.

![WHERE filtering individual rows before grouping, HAVING filtering the groups themselves after grouping](../images/sql-having/1786041548093-208284453.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Connecting back to execution order, covered in the previous module, HAVING sits right after GROUP BY, and before SELECT, in the actual sequence a database processes a query.

![The execution order, FROM, WHERE, GROUP BY, HAVING, then SELECT, showing exactly where HAVING fits](../images/sql-having/1786041549781-52818122.png)

Because HAVING runs after aggregation, it can directly filter based on an aggregate result, like keeping only groups whose total spend exceeds a specific amount.

![HAVING SUM total greater than 10000, keeping only groups whose total spend exceeds that amount](../images/sql-having/1786041551370-768336771.png)

---

## 5. Examples

### 5.1 A simple example

SELECT category, COUNT star FROM products GROUP BY category HAVING COUNT star greater than 10, returning only categories with more than ten products.

### 5.2 A slightly bigger example

SELECT customer_id, SUM total FROM orders GROUP BY customer_id HAVING SUM total greater than 10000, returning only high value customers.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A loyalty program identifying its top spending customers runs a query combining WHERE to filter recent orders within the last year, GROUP BY customer_id to group them, and HAVING SUM total greater than a specific threshold to keep only genuinely high value customers, using each clause for exactly the job it is actually meant for.

---

## 6. Code Implementation

WHERE and HAVING used together, each filtering at the correct stage.

```sql
-- WHERE filters rows first, GROUP BY groups them,
-- HAVING then filters the resulting groups.
SELECT customer_id, SUM(total) AS total_spent
FROM orders
WHERE order_date >= '2026-01-01'
GROUP BY customer_id
HAVING SUM(total) > 10000
ORDER BY total_spent DESC;

-- This would FAIL: WHERE cannot reference an aggregate result.
-- SELECT customer_id, SUM(total) AS total_spent
-- FROM orders
-- WHERE SUM(total) > 10000
-- GROUP BY customer_id;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both using this same standard HAVING syntax and behavior.
- ORMs, translating a .having() method call into an actual SQL HAVING clause.
- Reporting tools, commonly generating HAVING clauses automatically for threshold based filters, like top spenders.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- HAVING lets you filter based on an aggregate result, something WHERE genuinely cannot do.
- Combined with WHERE, it lets you filter at exactly the right stage, rows first, then groups.
- It directly supports common, real business questions, like finding customers above a spending threshold.

### 8.2 Limitations

- Using HAVING for a condition that WHERE could handle instead is less efficient, since WHERE filters rows earlier, before grouping.
- HAVING syntax looks similar to WHERE, which can cause genuine confusion about which one to use.
- Complex HAVING conditions can become harder to read, similar to complex WHERE conditions.

### 8.3 Alternatives to consider

Whenever a condition can be expressed on a raw, ungrouped column, prefer WHERE over HAVING, since it filters earlier and is generally more efficient.

---

## 9. Best Practices

- Use WHERE to filter individual rows before grouping, whenever possible.
- Reserve HAVING specifically for conditions on an aggregate result, like a SUM or COUNT.
- Use both together deliberately, WHERE first, then GROUP BY, then HAVING, matching the actual execution order.

---

## 10. Real Company Usage

Loyalty and rewards programs use HAVING constantly to identify customers crossing a specific spending threshold.

Inventory reports use HAVING to find categories with unusually low or high product counts.

Analytics dashboards rely on HAVING for any threshold based, per group filtering need.

---

## 11. Hands-on Project

Practice combining WHERE, GROUP BY, and HAVING correctly.

1. Create an orders table with customer_id, total, and order_date columns, and insert sample rows.
2. Write a query grouping by customer_id and filtering with HAVING for total spend above a threshold.
3. Add a WHERE clause filtering by a recent order_date range, combined with the same GROUP BY and HAVING.
4. Try writing the aggregate condition in WHERE instead, and observe the resulting error.

---

## 12. Production Tips & Debugging

- If a query using an aggregate condition in WHERE fails, switch that specific condition to HAVING instead.
- Use WHERE for any condition that does not depend on an aggregate result, for better performance.
- Review HAVING clauses for genuinely necessary aggregate conditions, moving anything else back to WHERE.

> **Common mistake**
> 
> Using HAVING for a simple, non aggregate condition that WHERE could have handled instead, filtering rows unnecessarily late, after the more expensive grouping and aggregation work has already happened.

---

## 13. Summary

HAVING filters entire groups after GROUP BY and aggregation have already run, letting you filter based on an aggregate result, exactly what WHERE cannot do.

- WHERE filters rows before grouping, HAVING filters groups after grouping, each has its own specific, correct job.
- Prefer WHERE whenever a condition does not depend on an aggregate result, for better performance.
- The next topic covers aggregate functions directly, the SUM, COUNT, AVG, MIN, and MAX functions used throughout this module.

