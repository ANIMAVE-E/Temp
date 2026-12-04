# GROUP BY

*DBMS & SQL › SQL Filtering & Aggregation*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-group-by

The previous module covered SELECT, WHERE, ORDER BY, LIMIT, DISTINCT, and aliases, the fundamentals for retrieving and shaping rows. This module moves into filtering and aggregation, starting with GROUP BY, which groups rows together so you can calculate something per group, like a total per customer.

GROUP BY is genuinely one of the most powerful SQL clauses, and it connects directly to the aggregate functions covered later in this same module.

![Every order row being grouped by customer_id, forming one group per customer](../images/sql-group-by/1786041489175-196635117.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A finance team needed to know total revenue per product category, not per individual order. Querying individual orders alone would have meant manually adding up hundreds of rows by hand for each category, a genuinely tedious, error prone process. Using GROUP BY category, combined with SUM, covered later in this module, let the database calculate every category total in a single, direct query, instantly.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Individual rows alone cannot answer questions like total per group, or count per group, without some way to actually group related rows together first.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> GROUP BY groups rows sharing a common value together, letting you calculate an aggregate, like a sum or count, per group, exactly what most real business reporting questions actually need.

---

## 2. Core Concepts

### 2.1 The basic GROUP BY structure

GROUP BY comes after WHERE, and names the column, or columns, to group rows by, like GROUP BY category.

### 2.2 Groups and aggregation

Once rows are grouped, an aggregate function, covered later in this module, is typically applied within each group, like SUM or COUNT, producing one result value per group.

### 2.3 The SELECT rule with GROUP BY

When using GROUP BY, every column in SELECT must either be part of the GROUP BY list, or be wrapped in an aggregate function, since a raw, non grouped, non aggregated column would not have one clear value per group.

### 2.4 Grouping by multiple columns

GROUP BY can list more than one column, forming one group per unique combination of those columns together, like GROUP BY region, category.

### 2.5 GROUP BY and execution order

Connecting back to the SQL execution order topic in the previous module, GROUP BY runs after WHERE, but before SELECT, which is exactly why HAVING, covered in the next topic, is needed to filter groups themselves.

| Clause | What It Does |
|---|---|
| GROUP BY column | Groups rows sharing the same value in that column |
| Aggregate function | Calculates one result value per group |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a GROUP BY query**
> 
> - Decide which column defines your groups, like category or customer_id.
> - Decide which aggregate, like SUM or COUNT, you actually want calculated per group.
> - Write SELECT with the grouping column and the aggregate function together.
> - Add GROUP BY, naming the same grouping column.
> - Run the query, getting back one row per group, each with its calculated aggregate value.

![Rows grouped by category, with SUM applied within each group, producing one total per category](../images/sql-group-by/1786041493755-41705163.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Every column in SELECT alongside a GROUP BY must either appear in the GROUP BY list itself, or be wrapped in an aggregate function, this rule is strictly enforced by the database.

![Every column in SELECT needing to be either in GROUP BY, or wrapped in an aggregate function](../images/sql-group-by/1786041495649-566302259.png)

Grouping by more than one column creates one group per unique combination of those columns together, letting you calculate an aggregate at a more specific, layered level.

![GROUP BY region, category creating one group per unique combination of both columns together](../images/sql-group-by/1786041497270-593798042.png)

---

## 5. Examples

### 5.1 A simple example

SELECT category, COUNT star FROM products GROUP BY category, returning how many products exist in each category.

### 5.2 A slightly bigger example

SELECT customer_id, SUM total FROM orders GROUP BY customer_id, returning total spend per customer.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A sales dashboard runs a query like SELECT region, category, SUM total AS revenue FROM orders GROUP BY region, category, giving business stakeholders exactly the breakdown they need, total revenue for every unique combination of region and category, calculated directly by the database in a single, efficient query.

---

## 6. Code Implementation

GROUP BY combined with aggregate functions, on single and multiple columns.

```sql
-- Count products per category.
SELECT category, COUNT(*) AS product_count
FROM products
GROUP BY category;

-- Total spend per customer.
SELECT customer_id, SUM(total) AS total_spent
FROM orders
GROUP BY customer_id;

-- Grouping by multiple columns together.
SELECT region, category, SUM(total) AS revenue
FROM orders
GROUP BY region, category;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both using this same standard GROUP BY syntax and rules.
- Reporting and business intelligence tools, built heavily around exactly this group and aggregate pattern.
- ORMs, translating a .groupBy() method call into an actual SQL GROUP BY clause.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- GROUP BY answers per group questions, like totals and counts, directly and efficiently in the database.
- It avoids manually calculating aggregates in application code after fetching every individual row.
- It works naturally with multiple grouping columns, for more specific, layered breakdowns.

### 8.2 Limitations

- Every non aggregated column in SELECT must be part of GROUP BY, a strict rule that can feel restrictive at first.
- Filtering groups themselves, rather than individual rows, needs HAVING, covered in the next topic, not WHERE.
- GROUP BY on a very large table without helpful indexes can be a genuinely expensive operation.

### 8.3 Alternatives to consider

If you only need unique values without any aggregate calculation, DISTINCT, covered in the previous module, is simpler and more direct than GROUP BY.

---

## 9. Best Practices

- Ensure every SELECT column is either in GROUP BY or wrapped in an aggregate function.
- Use clear, descriptive aliases for aggregate result columns, like AS total_spent.
- Consider indexing on GROUP BY columns for genuinely large tables, to keep grouping fast.

---

## 10. Real Company Usage

Sales and revenue dashboards rely on GROUP BY constantly to break down totals by region, category, or time period.

Analytics platforms use GROUP BY as one of their most fundamental, everyday query patterns.

Reporting features across nearly every business application depend on GROUP BY for meaningful, per group summaries.

---

## 11. Hands-on Project

Practice writing GROUP BY queries with different aggregates.

1. Create an orders table with customer_id and total columns, and insert sample rows for a few customers.
2. Write a query grouping by customer_id, calculating total spend per customer using SUM.
3. Add a category column and write a query grouping by both customer_id and category together.
4. Confirm the SELECT rule by trying to add a non grouped, non aggregated column, and observing the error.

---

## 12. Production Tips & Debugging

- If you get a column must appear in GROUP BY error, check whether that column needs to be added to GROUP BY or wrapped in an aggregate.
- Use EXPLAIN on a GROUP BY query on a large table, checking whether an index could help performance.
- Remember WHERE filters individual rows before grouping, while HAVING, covered next, filters the groups themselves afterward.

> **Common mistake**
> 
> Trying to select a raw, non aggregated column alongside a GROUP BY without including it in the GROUP BY list itself, not realizing the database has no single, correct value to return for that column across an entire group of rows.

---

## 13. Summary

GROUP BY groups rows sharing a common value together, letting you calculate an aggregate value per group, one of the most powerful and commonly used SQL patterns.

- Every SELECT column must be either in GROUP BY or wrapped in an aggregate function.
- Grouping by multiple columns creates one group per unique combination of them.
- The next topic covers HAVING, filtering the groups themselves, after GROUP BY has already run.

