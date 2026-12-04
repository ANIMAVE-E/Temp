# Weekend Orders

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #242

Source: https://algorithmxlr8.io/solve-sql/weekend-orders

## Task

The `Orders` table stores each order with its date in the format `YYYY-MM-DD`.

Find the orders placed on a Saturday or a Sunday.

Return `order_id` and `order_date`. The rows can be in any order.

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
| 1 | 2024-06-01 | 100 |
| 2 | 2024-06-03 | 200 |
| 3 | 2024-06-02 | 150 |
| 4 | 2024-06-07 | 80 |
| 5 | 2024-06-08 | 60 |

**Expected output**

**Result**

| order_id | order_date |
|---|---|
| 1 | 2024-06-01 |
| 3 | 2024-06-02 |
| 5 | 2024-06-08 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

In SQLite, strftime('%w', date) gives the day of the week as text, where 0 is Sunday and 6 is Saturday.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

