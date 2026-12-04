# LEFT JOIN

*DBMS & SQL › SQL Joins*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/left-join

The previous topic covered INNER JOIN, returning only rows with a match in both tables. This topic covers LEFT JOIN, which keeps every row from the first, left table, whether or not a match exists in the second, right table.

LEFT JOIN answers a genuinely common, different kind of question, show me everything from this table, and whatever related data exists, even if there is none.

![Customers as the left table, LEFT JOIN orders, keeping every customer, with matched orders or NULL if none exist](../images/left-join/1786041912442-907477928.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A marketing team wanted to identify every customer who had never placed a single order, to send them a first purchase discount offer. Using INNER JOIN between customers and orders would have excluded exactly the customers they needed to find, since those customers have no matching order rows at all. Using LEFT JOIN instead kept every customer in the result, with NULL order columns for anyone with no orders, letting the team filter directly for those NULL rows to find their target audience.

### 1.2 The business problem

> 💡 **The business problem**
> 
> INNER JOIN silently excludes any row from the first table that has no match in the second, which is a genuine problem when you specifically need to see, or find, exactly those unmatched rows.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> LEFT JOIN keeps every row from the left table regardless of a match, filling in NULL for any right table columns when no match exists, letting you see, or specifically find, unmatched rows.

---

## 2. Core Concepts

### 2.1 The basic LEFT JOIN structure

LEFT JOIN uses the same FROM and ON syntax as INNER JOIN, but keeps every row from the left, first named table, regardless of whether a match exists.

### 2.2 Unmatched rows get NULL

When a left table row has no match in the right table, every column from the right table appears as NULL in that specific result row.

### 2.3 Left table versus right table

In FROM customers LEFT JOIN orders, customers is the left table, whose every row is guaranteed to appear, and orders is the right table, which may or may not have a match for each one.

### 2.4 Finding unmatched rows

Combining LEFT JOIN with WHERE right_table_column IS NULL, using the NULL handling covered in the previous module, is the standard pattern for finding rows in the left table with no match at all.

### 2.5 LEFT JOIN versus INNER JOIN

INNER JOIN only returns matched rows, LEFT JOIN returns every row from the left table, matched or not, a genuinely important distinction to choose deliberately based on your real question.

| Join Type | Rows Returned |
|---|---|
| INNER JOIN | Only rows with a match in both tables |
| LEFT JOIN | Every row from the left table, matched or not |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using LEFT JOIN to find unmatched rows**
> 
> - Identify the table you want every row from, regardless of a match, this becomes the left table.
> - Write FROM that table, then LEFT JOIN the related table.
> - Add ON, naming the matching condition, exactly as with INNER JOIN.
> - Add WHERE right_table_column IS NULL to filter down to only the genuinely unmatched rows, if that is your actual goal.

![A customer with no orders still being included by LEFT JOIN, with every order column appearing as NULL](../images/left-join/1786041914739-155799601.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

INNER JOIN and LEFT JOIN differ specifically in how they handle unmatched rows, INNER JOIN drops them entirely, while LEFT JOIN keeps every row from the left table regardless.

![INNER JOIN returning only matched rows, LEFT JOIN returning every row from the left table, matched or not](../images/left-join/1786041916348-23570393.png)

Combining LEFT JOIN with a WHERE clause checking for NULL on the right table is the standard, well known pattern for finding rows that have no match at all.

![LEFT JOIN combined with WHERE right table column IS NULL, finding rows in the left table with no match at all](../images/left-join/1786041918275-2659694.png)

---

## 5. Examples

### 5.1 A simple example

SELECT star FROM customers LEFT JOIN orders ON customers.id equals orders.customer_id, showing every customer, with NULL order columns for anyone with no orders.

### 5.2 A slightly bigger example

Adding WHERE orders.id IS NULL to the same query, narrowing down to only customers who have genuinely never placed a single order.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An inventory report showing every product, including ones that have never actually been ordered yet, uses LEFT JOIN from products to order_items, since an INNER JOIN would have silently hidden any product with zero historical orders, exactly the products a genuinely useful inventory report needs to surface, not hide.

---

## 6. Code Implementation

LEFT JOIN used to show all customers, and to find only unmatched ones.

```sql
-- Every customer, with matched orders or NULL if none exist.
SELECT c.name, o.id AS order_id, o.total
FROM customers AS c
LEFT JOIN orders AS o ON c.id = o.customer_id;

-- Only customers who have never placed a single order.
SELECT c.name
FROM customers AS c
LEFT JOIN orders AS o ON c.id = o.customer_id
WHERE o.id IS NULL;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both using this same standard LEFT JOIN syntax and behavior.
- ORMs, often providing a distinct method or option specifically for a left join, separate from the default inner join.
- EXPLAIN, useful for confirming a LEFT JOIN is performing efficiently on properly indexed columns.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- LEFT JOIN guarantees every row from the left table appears, regardless of a match.
- Combined with a NULL check, it directly finds rows with no matching related data at all.
- It correctly handles reports and views that should never silently hide unmatched data.

### 8.2 Limitations

- A LEFT JOIN result includes NULL values for unmatched rows, which need to be handled correctly downstream.
- Using LEFT JOIN when INNER JOIN was actually intended can silently include unwanted, unmatched rows.
- Aggregating over a LEFT JOIN result needs care, since COUNT of a right table column would correctly skip unmatched NULL rows.

### 8.3 Alternatives to consider

If you genuinely only want rows with a real match in both tables, INNER JOIN, covered in the previous topic, is the correct, simpler choice instead.

---

## 9. Best Practices

- Choose LEFT JOIN deliberately, specifically when you need every row from one table regardless of a match.
- Use WHERE right_table_column IS NULL as the standard pattern for finding unmatched rows.
- Be deliberate about NULL handling, covered in the previous module, anywhere a LEFT JOIN result is used further.

---

## 10. Real Company Usage

Marketing teams use LEFT JOIN constantly to find customers with no orders, no logins, or no engagement at all.

Inventory systems use LEFT JOIN to surface products with zero sales, rather than silently hiding them.

Reporting tools rely on LEFT JOIN whenever a report genuinely needs to show every record, matched or not.

---

## 11. Hands-on Project

Practice using LEFT JOIN to find unmatched rows.

1. Create customers and orders tables, and insert customers both with and without orders.
2. Write a LEFT JOIN query showing every customer, with NULL order columns for those with none.
3. Add a WHERE clause to narrow the result to only customers with no orders at all.
4. Compare this result against what an INNER JOIN would have returned instead.

---

## 12. Production Tips & Debugging

- If a report is silently missing expected rows, check whether it should actually be using LEFT JOIN instead of INNER JOIN.
- Handle NULL values from unmatched LEFT JOIN rows explicitly in application code or further calculations.
- Use the LEFT JOIN plus WHERE IS NULL pattern deliberately, for a clear, direct way to find unmatched rows.

> **Common mistake**
> 
> Using INNER JOIN by habit when the actual requirement was to show every row from one table regardless of a match, silently losing exactly the unmatched rows a report or feature genuinely needed to display.

---

## 13. Summary

LEFT JOIN keeps every row from the left table, whether or not a match exists in the right table, filling in NULL for any right table columns when no match is found.

- Combined with a NULL check, it is the standard way to find rows with no related match at all.
- Choosing between INNER JOIN and LEFT JOIN deliberately depends entirely on whether unmatched rows should appear or be excluded.
- The next topic covers RIGHT JOIN, the mirror image of LEFT JOIN, keeping every row from the right table instead.

