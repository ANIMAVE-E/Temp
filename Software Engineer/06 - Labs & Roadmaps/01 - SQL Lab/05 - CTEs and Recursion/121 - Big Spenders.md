# Big Spenders

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #121

Source: https://algorithmxlr8.io/solve-sql/big-spenders-with-cte

## Task

The `Orders` table stores every order with its customer and amount.

Find the customers whose total order amount is more than 1000. A common table expression (WITH) keeps this query easy to read.

Return `customer_id` and `total_amount`. The rows can be in any order.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | customer_id | amount |
|---|---|---|
| 1 | 1 | 600 |
| 2 | 1 | 500 |
| 3 | 2 | 900 |
| 4 | 3 | 1200 |
| 5 | 2 | 100 |

**Expected output**

**Result**

| customer_id | total_amount |
|---|---|
| 1 | 1100 |
| 3 | 1200 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

WITH totals AS (...) names a result you can select from.

</details>

<details><summary>Hint 2</summary>

HAVING works too.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

