# CASE Statements

*DBMS & SQL › Advanced SQL*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/case-statements

The previous topic covered ranking functions. This topic covers CASE statements, which bring conditional, if-this-then-that logic directly inside a SQL query, letting you compute a different result based on a condition, without needing separate queries or application code.

CASE is genuinely versatile, showing up inside SELECT for computed columns, inside aggregate functions for conditional counting, and even inside ORDER BY for custom sort logic.

![A column value being evaluated by CASE WHEN conditions, producing a different, computed result per condition](../images/case-statements/1786042550306-336810489.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A dashboard needed to label every order as Small, Medium, or Large based on its total amount, a label that did not exist anywhere in the actual data, it needed to be computed based on a condition. Instead of fetching raw totals and computing labels in application code afterward, a CASE statement directly inside the SELECT, CASE WHEN total less than 100 THEN Small WHEN total less than 500 THEN Medium ELSE Large END, computed the label directly in the database itself.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some real values genuinely need to be computed based on a condition, not stored directly, and doing that computation in application code after fetching raw data adds unnecessary extra work and complexity.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> CASE lets you express conditional, if-this-then-that logic directly inside a query, computing a labeled or transformed value based on a condition, right where the rest of your query logic already lives.

---

## 2. Core Concepts

### 2.1 The basic CASE structure

A CASE statement starts with CASE, followed by one or more WHEN condition THEN result pairs, an optional ELSE default result, and ends with END.

### 2.2 CASE inside SELECT

The most common use places CASE inside SELECT, creating a new, computed, labeled column based on a condition evaluated for each row.

### 2.3 CASE inside aggregate functions

CASE can be nested inside an aggregate function, like SUM, enabling conditional counting or totaling, like summing only orders matching a specific status.

### 2.4 CASE inside ORDER BY

CASE can also appear inside ORDER BY, enabling custom, non alphabetical or non numerical sort logic, like a specific, deliberate priority order.

### 2.5 ELSE is optional but recommended

If no WHEN condition matches and there is no ELSE, the result is NULL, covered in an earlier module, so including an explicit ELSE is generally good, deliberate practice.

| Location | What CASE Does There |
|---|---|
| Inside SELECT | Creates a computed, labeled column |
| Inside an aggregate function | Enables conditional counting or totaling |
| Inside ORDER BY | Enables custom, non-standard sort logic |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a CASE statement**
> 
> - Identify the condition based logic you need, like categorizing a value into labeled ranges.
> - Write CASE, followed by one or more WHEN condition THEN result pairs, checked in order.
> - Add an ELSE default result, for any row that matches none of the conditions.
> - Close with END, and give the whole expression a clear alias if used in SELECT.

![CASE, followed by WHEN condition THEN result, an ELSE default, and closing with END](../images/case-statements/1786042552377-159296890.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Placing a CASE statement inside SELECT creates a brand new, computed column in the result, labeled clearly with an alias, exactly like the order size example.

![A CASE statement placed inside SELECT, creating a computed, labeled column in the result](../images/case-statements/1786042553905-310698532.png)

Nesting CASE inside an aggregate function like SUM enables conditional totaling, summing only the specific rows matching a chosen condition, per category or group.

![CASE nested inside SUM, enabling conditional counting or totaling, calculated per category](../images/case-statements/1786042555443-92202954.png)

---

## 5. Examples

### 5.1 A simple example

SELECT name, CASE WHEN age less than 18 THEN Minor ELSE Adult END AS age_group FROM users, labeling users based on age.

### 5.2 A slightly bigger example

SELECT SUM CASE WHEN status equals completed THEN total ELSE 0 END AS completed_revenue FROM orders, conditionally totaling only completed orders.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer segmentation dashboard uses a CASE statement to label every customer as New, Regular, or VIP, based directly on their total historical spend, computing this label freshly on every query rather than storing and manually maintaining a separate, potentially stale label column, keeping the segmentation logic always accurate and centralized in one place.

---

## 6. Code Implementation

CASE used in SELECT, inside an aggregate, and inside ORDER BY.

```sql
-- CASE inside SELECT: labeling orders by size.
SELECT id, total,
  CASE
    WHEN total < 100 THEN 'Small'
    WHEN total < 500 THEN 'Medium'
    ELSE 'Large'
  END AS order_size
FROM orders;

-- CASE inside an aggregate: conditional totaling.
SELECT
  SUM(CASE WHEN status = 'completed' THEN total ELSE 0 END) AS completed_revenue,
  SUM(CASE WHEN status = 'cancelled' THEN total ELSE 0 END) AS cancelled_revenue
FROM orders;

-- CASE inside ORDER BY: custom priority sort.
SELECT * FROM tickets
ORDER BY
  CASE priority
    WHEN 'urgent' THEN 1
    WHEN 'high' THEN 2
    ELSE 3
  END;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting standard CASE WHEN syntax.
- ORMs, providing a conditional expression helper that maps to an actual SQL CASE statement.
- Reporting and dashboard tools, commonly relying on CASE for labeling and conditional segmentation.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- CASE lets you compute conditional, labeled values directly in the database, without extra application code.
- It works flexibly across SELECT, aggregate functions, and ORDER BY.
- It centralizes conditional logic in one place, the query itself, rather than scattering it across application code.

### 8.2 Limitations

- A CASE statement with many conditions can become long and harder to read within a larger query.
- Complex, deeply nested CASE logic may genuinely be clearer expressed in application code instead.
- Forgetting ELSE can silently produce NULL for unmatched rows, worth being deliberate about.

### 8.3 Alternatives to consider

For genuinely complex, multi step business logic, computing it in application code after a simpler query, rather than a very long CASE statement, can sometimes be clearer and easier to maintain.

---

## 9. Best Practices

- Include an explicit ELSE, to avoid unexpectedly producing NULL for unmatched rows.
- Keep CASE conditions ordered deliberately, since the first matching WHEN wins.
- Give a CASE expression a clear, descriptive alias when used in SELECT.

---

## 10. Real Company Usage

Customer segmentation and labeling features commonly compute categories directly using CASE.

Financial reports use CASE inside aggregate functions for conditional totals, like revenue by status.

Ticketing and support systems use CASE inside ORDER BY for custom, deliberate priority based sorting.

---

## 11. Hands-on Project

Practice writing CASE statements in different contexts.

1. Create an orders table with total and status columns, and insert sample rows.
2. Write a query labeling orders as Small, Medium, or Large using CASE in SELECT.
3. Write a query calculating separate totals for completed and cancelled orders using CASE inside SUM.
4. Write a query with a custom sort order using CASE inside ORDER BY.

---

## 12. Production Tips & Debugging

- If a computed column unexpectedly shows NULL, check whether an ELSE clause is missing from the CASE statement.
- Order WHEN conditions carefully, remembering the first matching one wins, even if a later one would also technically match.
- Keep individual CASE statements focused and readable, splitting genuinely complex logic into a CTE step if needed.

> **Common mistake**
> 
> Writing a CASE statement without an ELSE clause, and being confused later when rows that do not match any WHEN condition silently return NULL instead of an expected default value.

---

## 13. Summary

CASE brings conditional, if-this-then-that logic directly into a SQL query, computing a labeled or transformed value based on a condition, usable inside SELECT, aggregate functions, and ORDER BY.

- Always include an explicit ELSE, to avoid unexpectedly producing NULL.
- It centralizes conditional logic directly in the query, avoiding unnecessary extra application code.
- The final topic in this module covers views, saving a query definition for easy, repeated reuse.

