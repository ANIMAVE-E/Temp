# Orders Placed in March

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Full Access · Problem #9

Source: https://algorithmxlr8.io/solve-sql/orders-placed-in-march

## Task

The `Orders` table stores each order with its date in the format `YYYY-MM-DD`.

Find the orders placed in March 2024, from 2024-03-01 to 2024-03-31 including both days.

Return `order_id` and `order_date`, sorted by order_date and then by order_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| order_date | date |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | order_date | amount |
|---|---|---|
| 1 | 2024-02-29 | 500 |
| 2 | 2024-03-01 | 300 |
| 3 | 2024-03-31 | 700 |
| 4 | 2024-04-01 | 200 |
| 5 | 2024-03-15 | 100 |

**Expected output**

**Result**

| order_id | order_date |
|---|---|
| 2 | 2024-03-01 |
| 5 | 2024-03-15 |
| 3 | 2024-03-31 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Dates in YYYY-MM-DD format sort and compare correctly as text.

</details>

<details><summary>Hint 2</summary>

BETWEEN includes both ends.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

