# Daily Active Users

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #252

Source: https://algorithmxlr8.io/solve-sql/daily-active-users

## Task

The `Activity` table logs everything users do on a website. A user is active on a day if they have at least one activity on that day.

Report the number of distinct active users for each day in the 30 days that end on 2024-07-27, including that day. Only include days with at least one active user.

Return `day` and `active_users`. The rows can be in any order.

## Tables

**Activity**

| Column | Type |
|---|---|
| user_id | int |
| session_id | int |
| activity_date | date |
| activity_type | varchar |

- This table has no primary key and can contain duplicate rows.

## Example 1

**Input**

**Activity**

| user_id | session_id | activity_date | activity_type |
|---|---|---|---|
| 1 | 1 | 2024-07-20 | open_session |
| 1 | 1 | 2024-07-20 | scroll_down |
| 1 | 1 | 2024-07-20 | end_session |
| 2 | 4 | 2024-07-20 | open_session |
| 2 | 4 | 2024-07-21 | send_message |
| 2 | 4 | 2024-07-21 | end_session |
| 3 | 2 | 2024-07-21 | open_session |
| 3 | 2 | 2024-07-21 | send_message |
| 3 | 2 | 2024-07-21 | end_session |
| 4 | 3 | 2024-06-25 | open_session |
| 4 | 3 | 2024-06-25 | end_session |

**Expected output**

**Result**

| day | active_users |
|---|---|
| 2024-07-20 | 2 |
| 2024-07-21 | 2 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

The 30 days start on 2024-06-28.

</details>

<details><summary>Hint 2</summary>

COUNT(DISTINCT user_id) counts each user once per day.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

