# Orders from Three Cities

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #12

Source: https://algorithmxlr8.io/solve-sql/filtered-city-orders

## Task

The `Orders` table stores the city, amount and status of each order. `status` is `delivered`, `cancelled` or `returned`, and it is NULL while the order is still pending.

Find the orders that were placed in Delhi, Mumbai or Pune, have an amount from 500 to 2000 (both included), and were not cancelled. Pending orders must be included.

Return `order_id`. The rows can be in any order.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| city | varchar |
| amount | int |
| status | varchar |

- status can be NULL.

## Example 1

**Input**

**Orders**

| order_id | city | amount | status |
|---|---|---|---|
| 1 | Delhi | 700 | delivered |
| 2 | Mumbai | 2500 | delivered |
| 3 | Pune | 1200 | NULL |
| 4 | Chennai | 900 | delivered |
| 5 | Delhi | 500 | cancelled |
| 6 | Mumbai | 2000 | returned |
| 7 | Pune | 499 | NULL |

**Expected output**

**Result**

| order_id |
|---|
| 1 |
| 3 |
| 6 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

IN and BETWEEN keep the conditions short.

</details>

<details><summary>Hint 2</summary>

`status <> 'cancelled'` is not true when status is NULL, so pending orders need their own check.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

