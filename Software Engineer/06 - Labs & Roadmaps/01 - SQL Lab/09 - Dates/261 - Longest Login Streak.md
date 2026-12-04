# Longest Login Streak

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #261

Source: https://algorithmxlr8.io/solve-sql/longest-login-streak

## Task

The `Logins` table stores every login of every user. A user can log in many times on the same day.

For each user, find the longest run of consecutive calendar days with at least one login.

Return `user_id` and `longest_streak`, sorted by user_id.

## Tables

**Logins**

| Column | Type |
|---|---|
| user_id | int |
| login_date | date |

- This table has no primary key and can contain duplicate rows.

## Example 1

**Input**

**Logins**

| user_id | login_date |
|---|---|
| 1 | 2024-03-01 |
| 1 | 2024-03-02 |
| 1 | 2024-03-02 |
| 1 | 2024-03-03 |
| 1 | 2024-03-05 |
| 2 | 2024-03-10 |
| 2 | 2024-03-12 |
| 2 | 2024-03-13 |

**Expected output**

**Result**

| user_id | longest_streak |
|---|---|
| 1 | 3 |
| 2 | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Remove repeated logins on the same day first.

</details>

<details><summary>Hint 2</summary>

For consecutive days, the date minus its row number stays the same, so it can label each run.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

