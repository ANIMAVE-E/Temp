# Active Users in May

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #124

Source: https://algorithmxlr8.io/solve-sql/active-users-in-may

## Task

The `Logins` table stores every login. A user can log in many times on the same day.

Find the users who logged in on at least 3 different days in May 2024.

Return `user_id` and `days`, sorted by user_id.

## Tables

**Logins**

| Column | Type |
|---|---|
| login_id (PK) | int |
| user_id | int |
| login_date | date |

## Example 1

**Input**

**Logins**

| login_id | user_id | login_date |
|---|---|---|
| 1 | 1 | 2024-05-01 |
| 2 | 1 | 2024-05-01 |
| 3 | 1 | 2024-05-02 |
| 4 | 1 | 2024-05-20 |
| 5 | 2 | 2024-05-03 |
| 6 | 2 | 2024-05-04 |
| 7 | 2 | 2024-06-01 |
| 8 | 3 | 2024-05-05 |
| 9 | 3 | 2024-05-06 |
| 10 | 3 | 2024-05-07 |
| 11 | 3 | 2024-05-07 |

**Expected output**

**Result**

| user_id | days |
|---|---|
| 1 | 3 |
| 3 | 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A CTE can first keep one row per user per day in May.

</details>

<details><summary>Hint 2</summary>

Then count those rows per user.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

