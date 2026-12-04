# Aggregate Functions

*DBMS & SQL › SQL Filtering & Aggregation*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/aggregate-functions

The last two topics used SUM and COUNT alongside GROUP BY and HAVING without covering them in real depth. This topic covers aggregate functions directly, COUNT, SUM, AVG, MIN, and MAX, the small set of functions that calculate one summary value from many rows.

These five functions cover the vast majority of real, everyday reporting and summary needs, and understanding each one clearly rounds out everything covered so far in this module.

![The main aggregate functions, COUNT, SUM, AVG, MIN, and MAX](../images/aggregate-functions/1786041603212-235067602.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A store manager wanted to know four things at once, how many orders were placed today, the total revenue, the average order value, and the single largest order. Instead of manually calculating each of these from raw data, a single query using COUNT, SUM, AVG, and MAX together answered all four questions directly, in one pass over the data, calculated entirely by the database itself.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Calculating summary values, like a total, an average, or a count, by hand from raw, individual rows is tedious and error prone, especially as the number of rows grows large.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Aggregate functions let the database calculate these summary values directly, efficiently, and correctly, across any number of rows, whether the entire table or a specific group.

---

## 2. Core Concepts

### 2.1 COUNT

COUNT returns how many rows match, either COUNT star for every row, or COUNT of a specific column for how many rows have a non NULL value in that column, covered in more depth in the next topic.

### 2.2 SUM

SUM adds up every value in a specific numeric column, returning the total.

### 2.3 AVG

AVG calculates the average, the sum divided by the count, of every value in a specific numeric column.

### 2.4 MIN and MAX

MIN returns the smallest value in a column, and MAX returns the largest, both work on numbers, dates, and even text, using natural ordering.

### 2.5 With and without GROUP BY

An aggregate function used without GROUP BY calculates one single value across the entire table, while used with GROUP BY, covered in an earlier topic, it calculates one value per group.

| Function | Returns |
|---|---|
| COUNT | How many matching rows |
| SUM | The total of a numeric column |
| AVG | The average of a numeric column |
| MIN | The smallest value in a column |
| MAX | The largest value in a column |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, choosing the right aggregate function**
> 
> - Ask what summary value you actually need, a count, a total, an average, or an extreme value.
> - For how many, use COUNT. For a total, use SUM. For an average, use AVG. For smallest or largest, use MIN or MAX.
> - Decide whether you need one overall value, no GROUP BY, or one value per group, with GROUP BY.
> - Combine with HAVING if you need to filter based on that aggregate result.

![SUM total with no GROUP BY, producing one single value across the entire table](../images/aggregate-functions/1786041606437-749115762.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The exact same aggregate function behaves differently depending on whether GROUP BY is present, without it, one overall value, with it, one value per group.

![SUM total combined with GROUP BY customer_id, producing one value per customer instead of one overall value](../images/aggregate-functions/1786041608037-321494558.png)

Most aggregate functions simply skip NULL values rather than treating them as zero, an important, easy to overlook detail covered in more depth in the NULL handling topic later in this module.

![A column with some NULL values, with most aggregate functions simply skipping those NULLs rather than counting them as zero](../images/aggregate-functions/1786041609633-632280862.png)

---

## 5. Examples

### 5.1 A simple example

SELECT COUNT star FROM orders, returning the total number of orders in the entire table.

### 5.2 A slightly bigger example

SELECT AVG total, MIN total, MAX total FROM orders, returning the average, smallest, and largest order value together.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An operations dashboard runs a single query, SELECT COUNT star AS order_count, SUM total AS revenue, AVG total AS avg_order_value FROM orders WHERE order_date equals CURRENT_DATE, calculating three key business metrics for today in one efficient pass, rather than three separate queries or manual calculation.

---

## 6. Code Implementation

The five main aggregate functions, used both alone and together.

```sql
-- Total number of orders.
SELECT COUNT(*) AS order_count FROM orders;

-- Total revenue.
SELECT SUM(total) AS revenue FROM orders;

-- Average order value.
SELECT AVG(total) AS avg_order_value FROM orders;

-- Smallest and largest order value.
SELECT MIN(total) AS smallest_order, MAX(total) AS largest_order FROM orders;

-- All together, in one query.
SELECT COUNT(*) AS order_count, SUM(total) AS revenue,
       AVG(total) AS avg_order_value, MAX(total) AS largest_order
FROM orders;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting all five standard aggregate functions.
- Reporting and dashboard tools, built heavily around these same five functions for key metrics.
- ORMs, providing direct .count(), .sum(), and similar helper methods mapping to these SQL functions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Aggregate functions calculate summary values efficiently, directly in the database, across any number of rows.
- They cover the vast majority of common reporting needs, count, total, average, smallest, and largest.
- They combine naturally with GROUP BY and HAVING for per group summaries and filtering.

### 8.2 Limitations

- Aggregate functions generally skip NULL values, which can be surprising if not accounted for.
- A raw, non aggregated column cannot appear alongside an aggregate in SELECT without also being in GROUP BY.
- Aggregating over a very large table without helpful indexes can be a genuinely expensive operation.

### 8.3 Alternatives to consider

For calculating a running total or rank alongside individual rows, rather than collapsing them into groups, window functions, covered in a later module, are the more appropriate tool.

---

## 9. Best Practices

- Choose the specific aggregate function that directly matches the summary value you actually need.
- Be aware that NULL values are typically skipped, not treated as zero, by most aggregate functions.
- Combine multiple aggregate functions in a single query when you need several related summary values together.

---

## 10. Real Company Usage

Operations and sales dashboards rely on these five aggregate functions constantly for key, everyday metrics.

Financial reporting depends heavily on SUM and AVG for revenue and average transaction calculations.

Inventory and catalog management use COUNT and MIN, MAX for stock levels and price range reporting.

---

## 11. Hands-on Project

Practice using each of the five aggregate functions.

1. Create an orders table with a total column, and insert sample rows, including a few with a NULL total.
2. Write queries using COUNT, SUM, AVG, MIN, and MAX individually on the total column.
3. Combine all five into a single query.
4. Observe how NULL values are handled by each function, confirming they are skipped, not treated as zero.

---

## 12. Production Tips & Debugging

- If an average or sum looks unexpectedly low, check whether NULL values are being skipped in a way that affects your specific calculation.
- Use COUNT of a specific column, rather than COUNT star, when you specifically need to count only non NULL values.
- Combine related aggregate functions into a single query, rather than running several separate queries for related metrics.

> **Common mistake**
> 
> Assuming AVG divides by the total number of rows including ones with a NULL value in that column, when in reality most databases skip NULLs entirely, both from the sum and from the count used to calculate the average.

---

## 13. Summary

COUNT, SUM, AVG, MIN, and MAX are the core aggregate functions, calculating a single summary value, either across an entire table or per group when combined with GROUP BY.

- Most aggregate functions skip NULL values rather than treating them as zero.
- Multiple aggregate functions can be combined in a single, efficient query.
- The next topic covers COUNT versus COUNT star specifically, a subtle but genuinely important distinction.

