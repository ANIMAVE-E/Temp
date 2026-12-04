# Subqueries

*DBMS & SQL › Advanced SQL*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/subqueries

The last two modules covered filtering, aggregation, and joins. This module moves into advanced SQL, starting with subqueries, a query nested inside another query, letting you use the result of one query as input to another.

Subqueries open up a genuinely powerful, flexible way to express questions that a single, flat query cannot answer on its own.

![An inner query running first, with its result used by the outer query](../images/subqueries/1786042269445-160042544.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed to find every product priced above the average price across the entire catalog. There was no way to write WHERE price greater than AVG price directly in a single, flat query, since AVG needs to be calculated first, separately, before it can be compared against. Using a subquery, WHERE price greater than the result of a separate SELECT AVG price FROM products, solved this directly, calculating the average first, then using that single value to filter the outer query.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some real questions genuinely need one calculation to happen first, and then be used as input to a second, separate calculation, something a single, flat query cannot express directly on its own.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A subquery lets you nest one query inside another, using the inner query result, a single value, a list, or even a whole temporary table, as input to the outer query.

---

## 2. Core Concepts

### 2.1 What a subquery is

A subquery is a complete SELECT query nested inside another query, wrapped in parentheses, whose result is used by the surrounding, outer query.

### 2.2 Scalar subqueries

A scalar subquery returns exactly one single value, and can be used anywhere a single value is expected, like in a comparison.

### 2.3 Subqueries returning a list, with IN

A subquery can return a list of values, commonly used with IN, checking whether a column value appears anywhere in that returned list.

### 2.4 Subqueries in FROM

A subquery can also appear in the FROM clause itself, treated as a temporary, derived table that the outer query can then select from and filter further.

### 2.5 Execution order, inner runs first

The inner, nested subquery genuinely runs first, and its result is then used by the outer query, the reverse of how the query might read visually from top to bottom.

| Subquery Type | Returns | Common Use |
|---|---|---|
| Scalar | One single value | Direct comparison, like greater than |
| List | Multiple values | Used with IN |
| Derived table | A whole result set | Used in FROM, as a temporary table |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a subquery**
> 
> - Identify the calculation that needs to happen first, before the main, outer query can run.
> - Write that calculation as its own complete SELECT query.
> - Wrap it in parentheses, and place it wherever the outer query needs its result, in WHERE, SELECT, or FROM.
> - Confirm the outer query correctly uses the subquery result, a single value, a list, or a derived table.

![A subquery returning a list of ids, used with WHERE id IN that list, filtering the outer query](../images/subqueries/1786042271412-619730657.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A scalar subquery, returning exactly one value, can be used directly in place of a value anywhere in the outer query, like in a comparison against a column.

![A scalar subquery returning a single value, used directly in place of a value in a comparison](../images/subqueries/1786042273178-426615102.png)

A subquery placed inside FROM is treated as a temporary, derived table, which the outer query can then select from, filter, or join against, exactly like a real table.

![A subquery placed inside FROM being treated as a temporary, derived table for the outer query to use](../images/subqueries/1786042274800-640848439.png)

---

## 5. Examples

### 5.1 A simple example

SELECT star FROM products WHERE price greater than the result of SELECT AVG price FROM products, a scalar subquery.

### 5.2 A slightly bigger example

SELECT star FROM customers WHERE id IN the result of SELECT customer_id FROM orders WHERE total greater than 5000, a subquery returning a list.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A finance report identifying above average performing regions runs a query comparing each region revenue against a subquery calculating the overall average revenue across every region, SELECT region, revenue FROM region_sales WHERE revenue greater than the result of SELECT AVG revenue FROM region_sales, calculating the baseline and the comparison in a single, self contained query.

---

## 6. Code Implementation

Three kinds of subqueries, scalar, list based with IN, and one used as a derived table.

```sql
-- Scalar subquery: products priced above the overall average.
SELECT * FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- List based subquery: customers who placed a large order.
SELECT * FROM customers
WHERE id IN (SELECT customer_id FROM orders WHERE total > 5000);

-- Subquery as a derived table in FROM.
SELECT category, avg_price
FROM (
    SELECT category, AVG(price) AS avg_price
    FROM products
    GROUP BY category
) AS category_averages
WHERE avg_price > 100;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting scalar, list, and derived table subqueries.
- EXPLAIN, useful for understanding how a database actually plans to execute a subquery.
- CTEs, covered in the next topic, often a more readable alternative to a subquery placed inside FROM.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Subqueries let you express genuinely complex, multi step questions in a single, self contained query.
- They work naturally with WHERE, SELECT, and FROM, covering a wide range of real needs.
- They avoid the need to manually run a separate query first and hardcode its result into a second one.

### 8.2 Limitations

- Deeply nested subqueries can become genuinely hard to read and maintain.
- Some subqueries, especially correlated ones, covered in the next topic, can be less efficient than an equivalent join.
- A subquery inside FROM adds a layer of indirection that can make debugging a query more work.

### 8.3 Alternatives to consider

For a subquery placed inside FROM specifically, a CTE, covered in the next topic, is often a clearer, more readable alternative expressing the exact same logic.

---

## 9. Best Practices

- Use a subquery when a calculation genuinely needs to happen first, before the outer query can filter or compare against it.
- Keep subqueries as simple and shallow as possible, avoiding unnecessary, deep nesting.
- Consider a CTE, covered in the next topic, for genuinely improved readability over a deeply nested subquery.

---

## 10. Real Company Usage

Finance and reporting teams use scalar subqueries constantly for above or below average comparisons.

E-commerce platforms use list based subqueries to filter customers or products based on related activity.

Analytics queries commonly use a subquery as a derived table, calculating an intermediate result before further filtering.

---

## 11. Hands-on Project

Practice writing all three kinds of subqueries.

1. Create a products table with price and category columns, and insert sample rows.
2. Write a query finding products priced above the overall average, using a scalar subquery.
3. Write a query finding customers who placed a large order, using a list based subquery with IN.
4. Write a query using a subquery in FROM to calculate and then filter category averages.

---

## 12. Production Tips & Debugging

- If a query with a subquery is slow, check with EXPLAIN exactly how the subquery is being executed.
- Keep subqueries readable, breaking a deeply nested one into a CTE, covered next, if it improves clarity.
- Test the inner subquery on its own first, confirming it returns exactly the expected result before combining it with the outer query.

> **Common mistake**
> 
> Writing a deeply nested subquery inside a subquery inside another subquery, producing a query that technically works but is genuinely difficult for anyone, including the original author later, to read and maintain.

---

## 13. Summary

A subquery nests one complete query inside another, using its result, a single value, a list, or a whole derived table, as input to the outer, surrounding query.

- The inner subquery genuinely runs first, its result then feeds into the outer query.
- Scalar, list based, and derived table subqueries each serve a genuinely different, common purpose.
- The next topic covers correlated subqueries, a related but distinct pattern where the inner query depends on the outer query.

