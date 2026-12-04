# Orders in Office Hours

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #17

Source: https://algorithmxlr8.io/solve-sql/orders-in-office-hours

## Task

The `Orders` table stores the time each order was placed in the format `YYYY-MM-DD HH:MM`.

Find the orders placed during office hours, from 09:00 to 17:59 including both, on any day.

Return `order_id`. The rows can be in any order.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| placed_at | datetime |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | placed_at | amount |
|---|---|---|
| 1 | 2024-05-01 08:59 | 100 |
| 2 | 2024-05-01 09:00 | 200 |
| 3 | 2024-05-02 13:30 | 300 |
| 4 | 2024-05-02 18:00 | 400 |
| 5 | 2024-05-03 17:59 | 500 |

**Expected output**

**Result**

| order_id |
|---|
| 2 |
| 3 |
| 5 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

The time part starts at character 12.

</details>

<details><summary>Hint 2</summary>

Times in HH:MM compare correctly as text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

