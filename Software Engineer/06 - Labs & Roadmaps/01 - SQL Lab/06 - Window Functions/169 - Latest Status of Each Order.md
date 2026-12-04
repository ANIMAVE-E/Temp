# Latest Status of Each Order

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #169

Source: https://algorithmxlr8.io/solve-sql/latest-status-of-each-order

## Task

The `OrderEvents` table logs every status change of an order. No two events of the same order share a time.

Find the latest status of every order.

Return `order_id` and `latest_status`, sorted by order_id.

## Tables

**OrderEvents**

| Column | Type |
|---|---|
| event_id (PK) | int |
| order_id | int |
| status | varchar |
| event_time | datetime |

## Example 1

**Input**

**OrderEvents**

| event_id | order_id | status | event_time |
|---|---|---|---|
| 1 | 100 | placed | 2024-05-01 10:00 |
| 2 | 100 | packed | 2024-05-01 12:00 |
| 3 | 101 | placed | 2024-05-01 11:00 |
| 4 | 100 | shipped | 2024-05-02 09:00 |
| 5 | 101 | cancelled | 2024-05-01 11:30 |
| 6 | 102 | placed | 2024-05-03 08:00 |

**Expected output**

**Result**

| order_id | latest_status |
|---|---|
| 100 | shipped |
| 101 | cancelled |
| 102 | placed |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Number each order's events from newest to oldest and keep number 1.

</details>

<details><summary>Hint 2</summary>

LAST_VALUE also works with the frame ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

