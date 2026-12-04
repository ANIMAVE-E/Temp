# New vs Returning Users

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #265

Source: https://algorithmxlr8.io/solve-sql/new-vs-returning-users

## Task

The `Logins` table stores every login of every user.

For each month with logins, count the new users, whose first ever login is in that month, and the returning users, who logged in that month but first logged in during an earlier month. Count each user once per month.

Return `month` (as `YYYY-MM`), `new_users` and `returning_users`, sorted by month.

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
| 1 | 1 | 2024-01-05 |
| 2 | 1 | 2024-01-20 |
| 3 | 2 | 2024-01-10 |
| 4 | 1 | 2024-02-02 |
| 5 | 3 | 2024-02-15 |
| 6 | 2 | 2024-03-01 |
| 7 | 3 | 2024-03-05 |
| 8 | 4 | 2024-03-09 |

**Expected output**

**Result**

| month | new_users | returning_users |
|---|---|---|
| 2024-01 | 2 | 0 |
| 2024-02 | 1 | 1 |
| 2024-03 | 1 | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Find each user's first month.

</details>

<details><summary>Hint 2</summary>

Make one row per user per active month, then compare each month with the first month.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

