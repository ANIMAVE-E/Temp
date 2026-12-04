# Active Subscribers in June

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #21

Source: https://algorithmxlr8.io/solve-sql/active-subscribers

## Task

The `Users` table stores each user's plan, trial end date, ban flag and last login date. Dates use the format `YYYY-MM-DD`.

A user is an active subscriber on 2024-06-30 when all of these are true:

- the plan is `pro` or `team`, or the plan is `free` and trial_end is on or after 2024-06-30
- the user is not banned. `banned` is 1 for banned users and 0 for others. NULL means it was never set, which also means not banned
- last_login is in June 2024. NULL means the user never logged in

Return `user_id`, sorted by user_id.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| plan | varchar |
| trial_end | date |
| banned | int |
| last_login | date |

- trial_end, banned and last_login can be NULL.

## Example 1

**Input**

**Users**

| user_id | plan | trial_end | banned | last_login |
|---|---|---|---|---|
| 1 | pro | NULL | 0 | 2024-06-15 |
| 2 | free | 2024-07-10 | NULL | 2024-06-02 |
| 3 | free | 2024-06-29 | 0 | 2024-06-20 |
| 4 | team | NULL | 1 | 2024-06-10 |
| 5 | pro | NULL | NULL | NULL |
| 6 | team | NULL | NULL | 2024-05-31 |
| 7 | free | NULL | 0 | 2024-06-05 |

**Expected output**

**Result**

| user_id |
|---|
| 1 |
| 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Wrap the plan conditions in brackets so OR does not swallow the rest.

</details>

<details><summary>Hint 2</summary>

COALESCE(banned, 0) turns NULL into 0.

</details>

<details><summary>Hint 3</summary>

Any comparison with NULL is not true, so NULL dates fail on their own.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

