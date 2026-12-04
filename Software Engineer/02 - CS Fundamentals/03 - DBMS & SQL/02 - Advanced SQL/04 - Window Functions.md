# Window Functions

*DBMS & SQL › Advanced SQL*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/window-functions

The previous topic covered CTEs, structuring complex queries readably. This topic covers window functions, one of the most powerful SQL features, letting you calculate something across related rows while still keeping every individual row in the result, unlike GROUP BY, which collapses rows into one per group.

Window functions unlock genuinely important patterns, running totals, rankings, and moving averages, that GROUP BY alone simply cannot express.

![Every individual row kept, with a window function adding a calculated value based on related rows](../images/window-functions/1786042436634-726104053.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A finance team needed to see every individual transaction, alongside a running total of spending up to that point, both the individual transaction and the cumulative total together, in the same row. GROUP BY could only give them one collapsed row per group, losing the individual transaction detail entirely. A window function, SUM total OVER, ordered by date, calculated the running total while keeping every individual transaction row fully intact.

### 1.2 The business problem

> 💡 **The business problem**
> 
> GROUP BY collapses multiple rows into one row per group, which is genuinely useful for a summary, but loses the individual row detail entirely, something many real reports actually still need alongside the calculation.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A window function calculates a value across a set of related rows, a window, while keeping every individual row in the result, giving you both the detail and the calculation together.

---

## 2. Core Concepts

### 2.1 The OVER clause

A window function is marked by the OVER clause, immediately following an aggregate or ranking function, like SUM total OVER, defining the window of related rows it calculates across.

### 2.2 PARTITION BY

PARTITION BY divides rows into groups for the window calculation, similar in spirit to GROUP BY, but without collapsing the individual rows, the calculation simply resets for each partition.

### 2.3 ORDER BY within OVER

An ORDER BY inside the OVER clause defines the order rows are processed in for the window calculation, essential for something like a running total, which genuinely depends on row order.

### 2.4 Window functions versus GROUP BY

GROUP BY collapses many rows into one row per group. A window function keeps every individual row, simply adding a calculated column alongside it.

### 2.5 Common window function uses

Running totals, moving averages, and rankings, covered in the next topic, are among the most common, practical uses of window functions.

| Clause | Purpose |
|---|---|
| OVER() | Marks a function as a window function |
| PARTITION BY | Resets the calculation for each group, without collapsing rows |
| ORDER BY (inside OVER) | Defines row order for the window calculation |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a window function**
> 
> - Decide which aggregate calculation you need, like SUM or AVG, while still keeping every individual row.
> - Add OVER right after that function.
> - Add PARTITION BY inside OVER if the calculation should reset per group, like per customer.
> - Add ORDER BY inside OVER if the calculation depends on row order, like a running total.

![GROUP BY collapsing rows into one row per group, a window function keeping every row while adding a calculated column](../images/window-functions/1786042438606-885168201.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

PARTITION BY resets the window calculation for each distinct group, like department, so the calculation genuinely restarts fresh within each partition, without collapsing any individual rows.

![OVER PARTITION BY department, causing the calculation to reset for each individual department](../images/window-functions/1786042440236-176013048.png)

A running total is a classic window function pattern, each row calculation builds on the sum of every row before it, in the order defined by ORDER BY inside OVER.

![A running total, row 1 starting at 100, row 2 adding 150 to reach 250, row 3 adding 200 to reach 450](../images/window-functions/1786042441912-931740299.png)

---

## 5. Examples

### 5.1 A simple example

SELECT order_id, total, SUM total OVER, ordered by order_date, calculating a running total across all orders.

### 5.2 A slightly bigger example

SELECT employee_id, department, salary, AVG salary OVER PARTITION BY department, showing each employee salary alongside their own department average.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A sales dashboard shows each individual transaction alongside a running total for that day, calculated using SUM total OVER, ordered by transaction time, partitioned by day, giving stakeholders both the granular, individual transaction detail and the cumulative running context together in a single, unified view.

---

## 6. Code Implementation

A running total, and a per department average, both using window functions.

```sql
-- Running total of order amounts, ordered by date.
SELECT order_id, order_date, total,
       SUM(total) OVER (ORDER BY order_date) AS running_total
FROM orders;

-- Each employee's salary alongside their own department average,
-- every individual row kept, unlike GROUP BY.
SELECT employee_id, department, salary,
       AVG(salary) OVER (PARTITION BY department) AS dept_avg_salary
FROM employees;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL (recent versions), both fully supporting window functions with OVER, PARTITION BY, and ORDER BY.
- Ranking functions, covered in the next topic, built directly on top of this same window function mechanism.
- Reporting and analytics tools, relying heavily on window functions for running totals and comparisons.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Window functions calculate across related rows while keeping every individual row in the result.
- They enable genuinely powerful patterns, running totals and moving averages, that GROUP BY cannot express.
- PARTITION BY lets a calculation reset per group without losing individual row detail.

### 8.2 Limitations

- Window functions can be genuinely more expensive than a simple aggregate, especially over a large, unindexed dataset.
- The OVER, PARTITION BY, and ORDER BY combination takes real practice to get comfortable writing correctly.
- They cannot be used directly in a WHERE clause, due to SQL execution order, covered in an earlier module, needing a subquery or CTE workaround instead.

### 8.3 Alternatives to consider

If you genuinely only need one summary value per group, without keeping individual row detail, GROUP BY, covered in an earlier module, is the simpler, more direct tool.

---

## 9. Best Practices

- Use a window function specifically when you need both individual row detail and a related calculation together.
- Use PARTITION BY deliberately, to reset a calculation per group without collapsing rows.
- Combine window functions with a CTE, covered in the previous topic, for genuinely complex, multi step calculations.

---

## 10. Real Company Usage

Financial dashboards rely on window functions for running totals and period over period comparisons.

HR and analytics platforms use window functions to compare an individual value against a group average, without losing row detail.

Sales and revenue reports depend on window functions for exactly this kind of detailed, contextualized calculation.

---

## 11. Hands-on Project

Practice writing window functions for common, real patterns.

1. Create an orders table with order_date and total columns, and insert sample rows across several dates.
2. Write a query calculating a running total using SUM total OVER ordered by date.
3. Add a department column to an employees table, and calculate each employee salary alongside their department average using PARTITION BY.
4. Compare the window function result against what an equivalent GROUP BY query would have returned.

---

## 12. Production Tips & Debugging

- If a window function result looks wrong, check the ORDER BY inside OVER, row order genuinely affects calculations like running totals.
- Use PARTITION BY carefully, confirming it matches the actual grouping your calculation genuinely needs to reset on.
- Wrap a window function result in a subquery or CTE if you need to filter on it in WHERE, due to SQL execution order.

> **Common mistake**
> 
> Trying to filter directly on a window function result in WHERE, not realizing WHERE runs before window functions are calculated, exactly the same execution order issue covered for aggregate functions in an earlier module, requiring a subquery or CTE wrapper instead.

---

## 13. Summary

Window functions calculate a value across a set of related rows, using OVER, PARTITION BY, and ORDER BY, while keeping every individual row in the result, unlike GROUP BY.

- PARTITION BY resets a calculation per group without collapsing individual rows.
- They enable powerful patterns, like running totals and group comparisons, GROUP BY alone cannot express.
- The next topic covers ranking functions specifically, a genuinely common, specialized category of window function.

