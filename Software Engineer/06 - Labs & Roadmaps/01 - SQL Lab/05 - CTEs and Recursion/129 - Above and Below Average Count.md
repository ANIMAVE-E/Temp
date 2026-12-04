# Above and Below Average Count

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #129

Source: https://algorithmxlr8.io/solve-sql/above-and-below-average-count

## Task

The `Orders` table stores the amount of each order.

Count how many orders are above the average amount and how many are below it. Orders equal to the average are not counted.

Return one row with `above_avg` and `below_avg`.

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
| 2 | 200 |
| 3 | 300 |
| 4 | 600 |

**Expected output**

**Result**

| above_avg | below_avg |
|---|---|
| 1 | 2 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Compute the average once in a CTE and use it twice.

</details>

<details><summary>Hint 2</summary>

SUM(CASE ...) over the orders also works.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

