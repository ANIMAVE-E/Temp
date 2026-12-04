# Soft Delete Inactive Users

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #319

Source: https://algorithmxlr8.io/solve-sql/soft-delete-inactive-users

## Task

Users are never removed. Instead, their `deleted_at` is set.

Soft delete every user whose last login was before 2024-01-01, or who never logged in, by setting `deleted_at` to `2024-06-30`. Users who are already deleted keep their old deleted_at.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| name | varchar |
| deleted_at | date |

- deleted_at is NULL for active users.

**Logins**

| Column | Type |
|---|---|
| login_id (PK) | int |
| user_id | int |
| login_at | datetime |

## Example 1

**Input**

**Users**

| user_id | name | deleted_at |
|---|---|---|
| 1 | Asha | NULL |
| 2 | Bilal | NULL |
| 3 | Charu | 2024-02-01 |
| 4 | Dev | NULL |

**Logins**

| login_id | user_id | login_at |
|---|---|---|
| 1 | 1 | 2024-03-01 10:00 |
| 2 | 1 | 2023-05-01 09:00 |
| 3 | 2 | 2023-12-31 22:00 |
| 4 | 3 | 2023-01-01 08:00 |

**Expected output**

**Result**

| user_id | name | deleted_at |
|---|---|---|
| 1 | Asha | NULL |
| 2 | Bilal | 2024-06-30 |
| 3 | Charu | 2024-02-01 |
| 4 | Dev | 2024-06-30 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A correlated subquery finds each user's last login.

</details>

<details><summary>Hint 2</summary>

A user with no login gets NULL from MAX, so give it a value that is always old.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT user_id, name, deleted_at FROM Users ORDER BY user_id;

