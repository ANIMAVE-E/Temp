# Correlated Subqueries

*DBMS & SQL › Advanced SQL*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/correlated-subqueries

The previous topic covered subqueries that run independently, once, before the outer query. This topic covers correlated subqueries, a genuinely different pattern, where the inner subquery references a column from the outer query, and effectively re-runs for every single outer row.

Correlated subqueries are more powerful, but also come with a real performance consideration worth understanding clearly.

![An outer query processing row by row, with an inner correlated subquery re-running for each row, referencing a column from the outer query](../images/correlated-subqueries/1786042323519-202159758.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed to find every customer whose most recent order was above a certain amount, a genuinely different threshold check for each individual customer, not one single, overall average. A plain, independent subquery could not express this, since the comparison genuinely depends on each specific customer own most recent order. A correlated subquery, referencing the outer customer id from within the inner query, solved this directly, checking each customer own, specific most recent order.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some real questions genuinely need a different, row specific comparison for each outer row, not one single, shared value calculated independently ahead of time.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A correlated subquery references a column from the outer query, letting the inner subquery calculation genuinely depend on, and change for, each specific outer row.

---

## 2. Core Concepts

### 2.1 What a correlated subquery is

A correlated subquery references a column from the outer query within its own condition, meaning it cannot run independently on its own, it genuinely depends on each specific outer row.

### 2.2 Runs once per outer row

Conceptually, a correlated subquery runs once for every single row the outer query processes, using that specific row values each time.

### 2.3 EXISTS with a correlated subquery

EXISTS is commonly paired with a correlated subquery, checking whether at least one matching row exists for the current outer row, without needing to return or count the actual matching data.

### 2.4 Correlated versus plain subqueries

A plain subquery, covered in the previous topic, runs once, completely independent of the outer query. A correlated subquery genuinely depends on, and re-evaluates for, each outer row.

### 2.5 Performance consideration

Because a correlated subquery can conceptually run once per outer row, it can be genuinely slower than an equivalent join on a large table, and is worth checking with EXPLAIN.

| Subquery Type | Depends on Outer Row | Runs |
|---|---|---|
| Plain subquery | No | Once, independently |
| Correlated subquery | Yes | Conceptually once per outer row |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a correlated subquery**
> 
> - Identify a comparison that genuinely needs to be different for each outer row, not one shared value.
> - Write the inner subquery, referencing a column from the outer query directly inside its own WHERE condition.
> - Place the correlated subquery inside the outer query WHERE clause, often with EXISTS or a direct comparison.
> - Check performance with EXPLAIN, especially on a larger table.

![A plain subquery running once, independent of the outer query, a correlated subquery running once per outer row, referencing it directly](../images/correlated-subqueries/1786042325792-130262207.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

EXISTS combined with a correlated subquery checks, for each outer row, whether at least one matching related row exists, keeping the row if a match is found, excluding it otherwise.

![An outer row checked with EXISTS and a correlated subquery, kept if a match is found, excluded if not](../images/correlated-subqueries/1786042327373-978885997.png)

Because a correlated subquery conceptually runs once per outer row, it can genuinely be slower than an equivalent join on a large table, worth checking carefully with EXPLAIN.

![A correlated subquery potentially running once per outer row, genuinely slower than an equivalent join on a large table](../images/correlated-subqueries/1786042328917-986999411.png)

---

## 5. Examples

### 5.1 A simple example

SELECT star FROM customers c WHERE EXISTS, a correlated subquery checking SELECT 1 FROM orders o WHERE o.customer_id equals c.id, finding customers who have placed at least one order.

### 5.2 A slightly bigger example

Finding products priced above the average price within their own specific category, using a correlated subquery referencing the outer product category.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A recommendation system finding customers who have spent more than their own region average, not one single overall average, uses a correlated subquery referencing the outer customer region, recalculating the comparison threshold specifically for each customer own region, exactly the kind of row specific comparison a plain, independent subquery cannot express.

---

## 6. Code Implementation

Correlated subqueries used with EXISTS and with a direct, row specific comparison.

```sql
-- EXISTS with a correlated subquery: customers who have ordered at least once.
SELECT * FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.id
);

-- A correlated subquery comparing against a per-category average.
SELECT p.name, p.price, p.category
FROM products p
WHERE p.price > (
    SELECT AVG(p2.price)
    FROM products p2
    WHERE p2.category = p.category
);
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting correlated subqueries and EXISTS.
- EXPLAIN, essential for understanding the real performance characteristics of a correlated subquery.
- Query optimizers, in most modern databases, often able to rewrite a correlated subquery into an equivalent, more efficient join internally.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Correlated subqueries express row specific comparisons that a plain, independent subquery genuinely cannot.
- EXISTS combined with a correlated subquery is an efficient, direct way to check for related row existence.
- They handle genuinely complex, per row logic cleanly within a single query.

### 8.2 Limitations

- They can be genuinely slower than an equivalent join, especially on a large table, without careful checking.
- They can be harder to read and reason about than a plain, independent subquery.
- Not every correlated subquery has a simple, equivalent join rewrite, some genuinely need this exact pattern.

### 8.3 Alternatives to consider

For simply checking whether a related row exists, an equivalent INNER JOIN or LEFT JOIN, covered in the previous module, is often just as clear and can sometimes perform better, worth comparing with EXPLAIN.

---

## 9. Best Practices

- Use a correlated subquery specifically when the comparison genuinely needs to differ per outer row.
- Prefer EXISTS over IN with a correlated subquery when simply checking for related row existence.
- Check EXPLAIN on any correlated subquery running against a large table, comparing it against an equivalent join.

---

## 10. Real Company Usage

Recommendation and personalization systems use correlated subqueries for row specific, individualized comparisons.

Data quality checks use EXISTS with a correlated subquery to efficiently verify related row existence.

Performance conscious teams routinely compare a correlated subquery against an equivalent join using EXPLAIN.

---

## 11. Hands-on Project

Practice writing and comparing correlated subqueries.

1. Create customers and orders tables, and insert sample rows, including a customer with no orders.
2. Write a query using EXISTS with a correlated subquery to find customers with at least one order.
3. Rewrite the same query using an INNER JOIN instead, and compare the results.
4. Write a query finding products priced above their own category average, using a correlated subquery.

---

## 12. Production Tips & Debugging

- If a query using a correlated subquery is slow, compare it against an equivalent join using EXPLAIN.
- Prefer EXISTS over IN for a correlated subquery specifically checking for related row existence.
- Test the correlated subquery logic against a few individual outer rows manually, to confirm it behaves as expected.

> **Common mistake**
> 
> Using a correlated subquery where a simple, equivalent join would have worked just as well and performed better, adding unnecessary per row overhead for a question that did not genuinely need row specific, correlated logic.

---

## 13. Summary

A correlated subquery references a column from the outer query, letting its calculation genuinely depend on, and differ for, each specific outer row, unlike a plain, independent subquery.

- EXISTS combined with a correlated subquery is a common, efficient pattern for checking related row existence.
- Correlated subqueries can be slower than an equivalent join, worth checking with EXPLAIN on larger tables.
- The next topic covers CTEs, Common Table Expressions, a genuinely readable way to structure complex, multi step queries.

