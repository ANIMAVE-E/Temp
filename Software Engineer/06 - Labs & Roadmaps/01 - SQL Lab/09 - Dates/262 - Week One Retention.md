# Week One Retention

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #262

Source: https://algorithmxlr8.io/solve-sql/week-one-retention

## Task

The `Users` table stores each user's signup date and the `Logins` table stores their login dates.

A user is retained when they logged in on any of the 7 days after their signup day. A login on the signup day itself does not count.

Return a single column `retention_pct` with the percentage of retained users, rounded to 2 decimal places.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| signup_date | date |

**Logins**

| Column | Type |
|---|---|
| login_id (PK) | int |
| user_id | int |
| login_date | date |

## Example 1

**Input**

**Users**

| user_id | signup_date |
|---|---|
| 1 | 2024-06-01 |
| 2 | 2024-06-01 |
| 3 | 2024-06-10 |
| 4 | 2024-06-20 |

**Logins**

| login_id | user_id | login_date |
|---|---|---|
| 1 | 1 | 2024-06-01 |
| 2 | 1 | 2024-06-08 |
| 3 | 2 | 2024-06-09 |
| 4 | 3 | 2024-06-11 |
| 5 | 4 | 2024-06-20 |

**Expected output**

**Result**

| retention_pct |
|---|
| 50 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

For each user, check for a login after the signup day and on or before signup + 7 days.

</details>

<details><summary>Hint 2</summary>

Turn that check into 1 or 0 and average it over users.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

