# FULL JOIN

*DBMS & SQL › SQL Joins*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/full-join

The last three topics covered INNER JOIN, LEFT JOIN, and RIGHT JOIN. This topic covers FULL JOIN, which combines the behavior of both LEFT and RIGHT JOIN at once, keeping every row from both tables, matched or not.

FULL JOIN is used less frequently than the other join types, but it genuinely matters for a specific, common comparison need, finding everything that does not match on either side.

![Customers and orders combined with FULL JOIN, keeping every row from both tables, matched or not](../images/full-join/1786042033779-506790970.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A data migration team needed to compare an old customer list against a new one, finding both customers that existed in the old system but were missing from the new one, and customers that existed in the new system but were never in the old one. Neither LEFT JOIN nor RIGHT JOIN alone could answer both questions at once. FULL JOIN, combined with checking for NULL on either side, let them find every genuinely mismatched record in a single query.

### 1.2 The business problem

> 💡 **The business problem**
> 
> LEFT JOIN only finds unmatched rows from one table, and RIGHT JOIN only finds unmatched rows from the other, but some real comparison questions genuinely need to see unmatched rows from both sides at once.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FULL JOIN keeps every row from both tables, filling in NULL wherever no match exists on either side, letting you see the complete picture, matched and unmatched, from both tables at once.

---

## 2. Core Concepts

### 2.1 The basic FULL JOIN structure

FULL JOIN, sometimes written FULL OUTER JOIN, uses the same FROM and ON syntax as the other joins, but keeps every row from both tables, regardless of whether a match exists.

### 2.2 Three regions of the result

A FULL JOIN result logically contains matched rows, rows only present in the left table, and rows only present in the right table, all combined together.

### 2.3 FULL JOIN combines LEFT and RIGHT

FULL JOIN can be thought of as everything a LEFT JOIN would return, plus everything a RIGHT JOIN would additionally return, combined into one single result.

### 2.4 Finding all unmatched rows

Combining FULL JOIN with a WHERE clause checking for NULL on either side is the standard way to find every row missing a match, from either table.

### 2.5 Not every database supports FULL JOIN directly

Some database systems, notably certain versions of MySQL, do not support FULL JOIN directly, requiring it to be simulated using a LEFT JOIN combined with a RIGHT JOIN and UNION instead.

| Join Type | Includes |
|---|---|
| INNER JOIN | Matched rows only |
| LEFT JOIN | Matched rows, plus left-only rows |
| RIGHT JOIN | Matched rows, plus right-only rows |
| FULL JOIN | Matched rows, plus left-only and right-only rows |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using FULL JOIN to compare two tables**
> 
> - Identify the two tables you need a complete comparison between.
> - Write FROM the first table, then FULL JOIN the second table, with an ON condition.
> - To find every unmatched row from either side, add WHERE left_column IS NULL OR right_column IS NULL.
> - Review the result, distinguishing matched rows from left-only and right-only rows as needed.

![A FULL JOIN result containing matched rows, left-only rows with NULL on the right, and right-only rows with NULL on the left](../images/full-join/1786042035696-846126267.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

FULL JOIN can be understood as combining everything INNER JOIN, LEFT JOIN, and RIGHT JOIN would separately return, all together into one single, complete result.

![INNER JOIN matched rows, LEFT JOIN adding left-only rows, RIGHT JOIN adding right-only rows, FULL JOIN combining all of them together](../images/full-join/1786042037463-201661994.png)

Combining FULL JOIN with a check for NULL on either side is the standard pattern for finding every row that is missing a match, regardless of which table it is missing from.

![FULL JOIN combined with WHERE either side IS NULL, finding every row missing a match from either table](../images/full-join/1786042039286-665587813.png)

---

## 5. Examples

### 5.1 A simple example

SELECT star FROM customers FULL JOIN orders ON customers.id equals orders.customer_id, showing every customer and every order together, matched or not.

### 5.2 A slightly bigger example

Adding WHERE customers.id IS NULL OR orders.id IS NULL, narrowing the result to only rows missing a match on either side.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A data reconciliation process comparing two related systems, like an internal orders table and a separate payment provider transactions table, uses FULL JOIN specifically to find orders with no matching payment record, and payment records with no matching order, both genuinely important discrepancies a one directional LEFT or RIGHT JOIN alone could not surface together in a single query.

---

## 6. Code Implementation

FULL JOIN used to show everything, and to find only unmatched rows from either side.

```sql
-- Every customer and every order, matched or not.
SELECT c.name, o.id AS order_id
FROM customers AS c
FULL JOIN orders AS o ON c.id = o.customer_id;

-- Only rows missing a match on either side.
SELECT c.name, o.id AS order_id
FROM customers AS c
FULL JOIN orders AS o ON c.id = o.customer_id
WHERE c.id IS NULL OR o.id IS NULL;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL, fully supporting FULL JOIN, also written FULL OUTER JOIN, directly.
- MySQL, historically lacking direct FULL JOIN support, often requiring a LEFT JOIN and RIGHT JOIN combined with UNION instead.
- Data reconciliation and migration tools, commonly relying on this exact FULL JOIN pattern for two-way comparisons.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- FULL JOIN gives a complete, two-way comparison between tables in a single query.
- Combined with a NULL check, it finds every unmatched row from either side at once.
- It genuinely simplifies data reconciliation and migration comparison tasks.

### 8.2 Limitations

- Not every database system supports FULL JOIN directly, requiring a workaround on some systems.
- A FULL JOIN result needs careful NULL handling, since either side of the joined columns could be NULL.
- It is used less frequently than INNER or LEFT JOIN, and can be less familiar to some readers.

### 8.3 Alternatives to consider

On a database without direct FULL JOIN support, combining a LEFT JOIN and a RIGHT JOIN with UNION achieves the same, equivalent result.

---

## 9. Best Practices

- Reserve FULL JOIN specifically for genuine two-way comparison needs, not as a default join choice.
- Handle NULL values carefully on both sides of a FULL JOIN result.
- Check your specific database FULL JOIN support before relying on it, and know the LEFT JOIN plus UNION workaround if needed.

---

## 10. Real Company Usage

Data migration and reconciliation teams rely on FULL JOIN specifically for two-way comparison between related datasets.

Companies syncing data between two systems use FULL JOIN to identify records missing from either side.

FULL JOIN appears less often in everyday application queries, but is a genuinely valuable tool for these specific comparison tasks.

---

## 11. Hands-on Project

Practice using FULL JOIN for a two-way comparison.

1. Create customers and orders tables, with some customers having no orders, and some orders somehow referencing a missing customer id.
2. Write a FULL JOIN query showing every row from both tables together.
3. Add a WHERE clause finding only rows missing a match on either side.
4. If your database does not support FULL JOIN directly, try the LEFT JOIN plus RIGHT JOIN plus UNION workaround instead.

---

## 12. Production Tips & Debugging

- Check your specific database FULL JOIN support before writing a query that depends on it.
- Handle NULL carefully on both sides of a FULL JOIN result, since either side could genuinely be missing.
- Reserve FULL JOIN for genuine two-way comparison needs, using LEFT or INNER JOIN for more common, one-directional needs.

> **Common mistake**
> 
> Reaching for FULL JOIN by default for a question that only genuinely needed a one directional LEFT JOIN, adding unnecessary complexity and NULL handling for data from a side that was never actually needed.

---

## 13. Summary

FULL JOIN keeps every row from both tables, matched or not, effectively combining what LEFT JOIN and RIGHT JOIN would separately return into one complete result.

- Combined with a NULL check on either side, it finds every unmatched row from both tables at once.
- Not every database supports it directly, sometimes requiring a LEFT JOIN and RIGHT JOIN combined with UNION instead.
- The next topic covers SELF JOIN, joining a table to itself, a genuinely different but related pattern.

