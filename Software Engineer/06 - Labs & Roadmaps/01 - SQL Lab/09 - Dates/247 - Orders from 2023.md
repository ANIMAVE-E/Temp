# Orders from 2023

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #247

Source: https://algorithmxlr8.io/solve-sql/orders-from-2023

## Task

The `Orders` table stores the date of each order.

Find the orders placed in the year 2023.

Return `order_id`, sorted from smallest to largest.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| order_date | date |

## Example 1

**Input**

**Orders**

| order_id | order_date |
|---|---|
| 1 | 2022-12-31 |
| 2 | 2023-01-01 |
| 3 | 2023-12-31 |
| 4 | 2024-01-01 |
| 5 | 2023-06-15 |

**Expected output**

**Result**

| order_id |
|---|
| 2 |
| 3 |
| 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

strftime('%Y', d) gives the year as text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

