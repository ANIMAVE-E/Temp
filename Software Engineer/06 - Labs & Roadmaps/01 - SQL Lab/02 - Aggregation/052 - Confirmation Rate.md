# Confirmation Rate

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #52

Source: https://algorithmxlr8.io/solve-sql/confirmation-rate

## Task

The `Signups` table lists every user. Each row of `Confirmations` is a confirmation message a user asked for, with `action` set to `confirmed` or `timeout`.

The confirmation rate of a user is the number of confirmed messages divided by the number of messages they asked for. A user who never asked for a message has a rate of 0.

Report every user in Signups. Return `user_id` and `confirmation_rate` rounded to 2 decimal places. The rows can be in any order.

## Tables

**Signups**

| Column | Type |
|---|---|
| user_id (PK) | int |
| signed_up_on | datetime |

**Confirmations**

| Column | Type |
|---|---|
| user_id (PK) | int |
| requested_at (PK) | datetime |
| action | varchar |

## Example 1

**Input**

**Signups**

| user_id | signed_up_on |
|---|---|
| 2 | 2024-07-29 23:09 |
| 3 | 2024-03-21 10:16 |
| 6 | 2024-12-09 10:39 |
| 7 | 2024-01-04 13:57 |

**Confirmations**

| user_id | requested_at | action |
|---|---|---|
| 3 | 2024-01-06 03:30 | timeout |
| 3 | 2024-07-14 14:00 | timeout |
| 7 | 2024-06-12 11:57 | confirmed |
| 7 | 2024-06-13 12:58 | confirmed |
| 7 | 2024-06-14 13:59 | confirmed |
| 2 | 2024-01-22 00:00 | confirmed |
| 2 | 2024-02-28 23:59 | timeout |

**Expected output**

**Result**

| user_id | confirmation_rate |
|---|---|
| 2 | 0.5 |
| 3 | 0 |
| 6 | 0 |
| 7 | 1 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

LEFT JOIN keeps users with no messages.

</details>

<details><summary>Hint 2</summary>

COUNT(c.user_id) is 0 for them, so guard the division and turn the result into 0.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

