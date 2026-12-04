# First Order of Each Customer

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #107

Source: https://algorithmxlr8.io/solve-sql/first-order-of-each-customer

## Task

The `Orders` table stores orders with their date. A customer can place several orders on the same day.

A customer's first order is the one with the earliest date. Among orders on that date, it is the one with the smallest order_id.

Return `customer_id`, `order_id` and `amount` of each customer's first order, sorted by customer_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| order_date | date |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | customer_id | order_date | amount |
|---|---|---|---|
| 2 | 2 | 2024-03-05 | 250 |
| 3 | 1 | 2024-03-02 | 150 |
| 4 | 2 | 2024-03-05 | 500 |
| 5 | 1 | 2024-03-02 | 300 |
| 7 | 3 | 2024-04-01 | 60 |
| 9 | 1 | 2024-03-01 | 80 |

**Expected output**

**Result**

| customer_id | order_id | amount |
|---|---|---|
| 1 | 9 | 80 |
| 2 | 2 | 250 |
| 3 | 7 | 60 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

MIN(order_date) alone can match several orders on the same day.

</details>

<details><summary>Hint 2</summary>

A correlated subquery with ORDER BY and LIMIT 1 picks exactly one order.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

