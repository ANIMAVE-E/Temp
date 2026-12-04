# Orders in the Last 7 Days

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #243

Source: https://algorithmxlr8.io/solve-sql/orders-in-the-last-7-days

## Task

The `Orders` table stores the date of each order in the format `YYYY-MM-DD`.

Today is 2024-06-30. Find the orders placed in the last 7 days, from 2024-06-24 to today, both included.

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
| 1 | 2024-06-23 |
| 2 | 2024-06-24 |
| 3 | 2024-06-30 |
| 4 | 2024-07-01 |
| 5 | 2024-06-27 |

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

date('2024-06-30', '-6 days') moves back 6 days.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

