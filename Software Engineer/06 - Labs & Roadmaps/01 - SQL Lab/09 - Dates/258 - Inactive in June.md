# Inactive in June

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #258

Source: https://algorithmxlr8.io/solve-sql/inactive-in-june

## Task

The `Users` table lists users and the `Logins` table stores their login dates.

Find the users who did not log in at all in June 2024, from 2024-06-01 to 2024-06-30. Users who never logged in also count.

Return `name`, sorted alphabetically.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| name | varchar |

**Logins**

| Column | Type |
|---|---|
| login_id (PK) | int |
| user_id | int |
| login_date | date |

## Example 1

**Input**

**Users**

| user_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |
| 4 | Dev |

**Logins**

| login_id | user_id | login_date |
|---|---|---|
| 1 | 1 | 2024-06-10 |
| 2 | 2 | 2024-05-31 |
| 3 | 2 | 2024-07-01 |
| 4 | 3 | 2024-06-30 |

**Expected output**

**Result**

| name |
|---|
| Bilal |
| Dev |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Check for the absence of a June login with NOT EXISTS.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

