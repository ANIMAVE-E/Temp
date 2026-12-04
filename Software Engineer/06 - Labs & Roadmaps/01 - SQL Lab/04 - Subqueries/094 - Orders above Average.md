# Orders above Average

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #94

Source: https://algorithmxlr8.io/solve-sql/orders-above-average

## Task

The `Orders` table stores the amount of each order.

Find the orders whose amount is above the average order amount.

Return `order_id` and `amount`, sorted by order_id.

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
| 1 | 1 | 100 |
| 2 | 2 | 400 |
| 3 | 1 | 250 |
| 4 | 3 | 50 |

**Expected output**

**Result**

| order_id | amount |
|---|---|
| 2 | 400 |
| 3 | 250 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Compare each amount with a subquery that returns the average.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

