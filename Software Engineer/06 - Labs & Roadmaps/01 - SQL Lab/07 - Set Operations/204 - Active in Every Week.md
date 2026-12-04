# Active in Every Week

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #204

Source: https://algorithmxlr8.io/solve-sql/active-in-every-week

## Task

The `Weeks` table lists the weeks of a coding challenge. The `Logins` table stores the weeks in which each user logged in, and can contain repeats and weeks outside the challenge.

Find the users who logged in during every week listed in Weeks.

Return `user_id`, sorted from smallest to largest.

## Tables

**Weeks**

| Column | Type |
|---|---|
| week_no (PK) | int |

**Logins**

| Column | Type |
|---|---|
| user_id | int |
| week_no | int |

- This table has no primary key.

## Example 1

**Input**

**Weeks**

| week_no |
|---|
| 1 |
| 2 |
| 3 |
| 4 |

**Logins**

| user_id | week_no |
|---|---|
| 1 | 1 |
| 1 | 2 |
| 1 | 3 |
| 1 | 4 |
| 2 | 1 |
| 2 | 2 |
| 2 | 4 |
| 3 | 1 |
| 3 | 2 |
| 3 | 3 |
| 3 | 4 |
| 3 | 5 |
| 3 | 4 |

**Expected output**

**Result**

| user_id |
|---|
| 1 |
| 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

For one user, all weeks EXCEPT that user's weeks gives the weeks they missed.

</details>

<details><summary>Hint 2</summary>

A user qualifies when that result is empty.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

