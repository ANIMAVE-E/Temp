# Session Numbers

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #178

Source: https://algorithmxlr8.io/solve-sql/session-numbers

## Task

The `Clicks` table logs clicks on a website, with the time in the format `YYYY-MM-DD HH:MM`. No user clicks twice at the same time.

A new session starts with a user's first click, and again whenever more than 30 minutes have passed since that user's previous click. Number each user's sessions 1, 2, 3 and so on in time order.

Return `user_id`, `click_time` and `session_no`, sorted by user_id and then click_time.

## Tables

**Clicks**

| Column | Type |
|---|---|
| click_id (PK) | int |
| user_id | int |
| click_time | datetime |

## Example 1

**Input**

**Clicks**

| click_id | user_id | click_time |
|---|---|---|
| 1 | 1 | 2024-05-01 10:00 |
| 2 | 1 | 2024-05-01 10:20 |
| 3 | 1 | 2024-05-01 10:50 |
| 4 | 1 | 2024-05-01 11:21 |
| 5 | 1 | 2024-05-01 11:30 |
| 6 | 2 | 2024-05-01 09:00 |
| 7 | 2 | 2024-05-01 12:00 |

**Expected output**

**Result**

| user_id | click_time | session_no |
|---|---|---|
| 1 | 2024-05-01 10:00 | 1 |
| 1 | 2024-05-01 10:20 | 1 |
| 1 | 2024-05-01 10:50 | 1 |
| 1 | 2024-05-01 11:21 | 2 |
| 1 | 2024-05-01 11:30 | 2 |
| 2 | 2024-05-01 09:00 | 1 |
| 2 | 2024-05-01 12:00 | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Mark each click with 1 when it starts a new session and 0 otherwise.

</details>

<details><summary>Hint 2</summary>

A running SUM of those marks numbers the sessions.

</details>

<details><summary>Hint 3</summary>

strftime('%s', t) turns a time into seconds.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

