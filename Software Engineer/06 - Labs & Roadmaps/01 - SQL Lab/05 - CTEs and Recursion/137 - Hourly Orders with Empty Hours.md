# Hourly Orders with Empty Hours

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #137

Source: https://algorithmxlr8.io/solve-sql/hourly-orders-with-empty-hours

## Task

The `Orders` table stores the time of every order placed on one day, in the format `YYYY-MM-DD HH:MM`.

Report the number of orders in every hour of the day from 0 to 23, including the hours without orders.

Return `hour` and `orders`, sorted by hour.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| placed_at | datetime |

## Example 1

**Input**

**Orders**

| order_id | placed_at |
|---|---|
| 1 | 2024-05-01 09:15 |
| 2 | 2024-05-01 09:45 |
| 3 | 2024-05-01 13:00 |
| 4 | 2024-05-01 00:05 |
| 5 | 2024-05-01 23:59 |

**Expected output**

**Result**

| hour | orders |
|---|---|
| 0 | 1 |
| 1 | 0 |
| 2 | 0 |
| 3 | 0 |
| 4 | 0 |
| 5 | 0 |
| 6 | 0 |
| 7 | 0 |
| 8 | 0 |
| 9 | 2 |
| 10 | 0 |
| 11 | 0 |
| 12 | 0 |
| 13 | 1 |
| 14 | 0 |
| 15 | 0 |
| 16 | 0 |
| 17 | 0 |
| 18 | 0 |
| 19 | 0 |
| 20 | 0 |
| 21 | 0 |
| 22 | 0 |
| 23 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Generate the 24 hours with a recursive CTE.

</details>

<details><summary>Hint 2</summary>

LEFT JOIN the orders onto the hours and count.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

