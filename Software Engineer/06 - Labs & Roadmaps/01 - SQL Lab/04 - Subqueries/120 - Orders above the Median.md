# Orders above the Median

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #120

Source: https://algorithmxlr8.io/solve-sql/orders-above-the-median

## Task

The `Orders` table stores the amount of each order.

Find the orders whose amount is above the median order amount. When the number of orders is even, the median is the average of the two middle amounts.

Return `order_id`, sorted from smallest to largest.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | amount |
|---|---|
| 1 | 100 |
| 2 | 500 |
| 3 | 300 |
| 4 | 200 |
| 5 | 900 |

**Expected output**

**Result**

| order_id |
|---|
| 2 |
| 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Sort the amounts and skip (n - 1) / 2 rows.

</details>

<details><summary>Hint 2</summary>

Take 1 row when n is odd and 2 rows when n is even, then average them.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

