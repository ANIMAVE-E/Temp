# Contest Signup Percentage

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #42

Source: https://algorithmxlr8.io/solve-sql/contest-registration-percentage

## Task

The `Users` table lists every user on the platform. Each row of `Register` means a user registered for a contest.

For each contest, find the percentage of all users who registered for it, rounded to 2 decimal places.

Return `contest_id` and `percentage`, sorted by percentage from highest to lowest and then by contest_id.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| user_name | varchar |

**Register**

| Column | Type |
|---|---|
| contest_id (PK) | int |
| user_id (PK) | int |

## Example 1

**Input**

**Users**

| user_id | user_name |
|---|---|
| 2 | Bhuvan |
| 6 | Alia |
| 7 | Chetna |

**Register**

| contest_id | user_id |
|---|---|
| 215 | 6 |
| 209 | 2 |
| 208 | 2 |
| 210 | 6 |
| 208 | 7 |
| 209 | 7 |
| 209 | 6 |
| 215 | 7 |
| 208 | 6 |
| 210 | 2 |
| 207 | 2 |
| 210 | 7 |

**Expected output**

**Result**

| contest_id | percentage |
|---|---|
| 208 | 100 |
| 209 | 100 |
| 210 | 100 |
| 215 | 66.67 |
| 207 | 33.33 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A scalar subquery can give the total number of users.

</details>

<details><summary>Hint 2</summary>

Multiply by 100.0 so the division is not an integer division.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

