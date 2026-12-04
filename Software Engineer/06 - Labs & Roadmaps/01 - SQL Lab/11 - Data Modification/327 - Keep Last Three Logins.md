# Keep Last Three Logins

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #327

Source: https://algorithmxlr8.io/solve-sql/keep-last-three-logins

## Task

Keep only the three most recent logins of each user and delete the rest. When two logins have the same time, the one with the larger `login_id` counts as more recent.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Logins**

| Column | Type |
|---|---|
| login_id (PK) | int |
| user_id | int |
| login_at | datetime |

## Example 1

**Input**

**Logins**

| login_id | user_id | login_at |
|---|---|---|
| 1 | 1 | 2024-01-01 09:00 |
| 2 | 1 | 2024-01-02 09:00 |
| 3 | 1 | 2024-01-03 09:00 |
| 4 | 1 | 2024-01-04 09:00 |
| 5 | 1 | 2024-01-04 09:00 |
| 6 | 2 | 2024-02-01 10:00 |
| 7 | 2 | 2024-01-15 10:00 |
| 8 | 3 | 2024-03-01 08:00 |
| 9 | 3 | 2024-03-05 08:00 |
| 10 | 3 | 2024-02-01 08:00 |
| 11 | 3 | 2024-03-02 08:00 |

**Expected output**

**Result**

| login_id | user_id | login_at |
|---|---|---|
| 3 | 1 | 2024-01-03 09:00 |
| 4 | 1 | 2024-01-04 09:00 |
| 5 | 1 | 2024-01-04 09:00 |
| 6 | 2 | 2024-02-01 10:00 |
| 7 | 2 | 2024-01-15 10:00 |
| 8 | 3 | 2024-03-01 08:00 |
| 9 | 3 | 2024-03-05 08:00 |
| 11 | 3 | 2024-03-02 08:00 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Number each user's logins from newest to oldest with ROW_NUMBER().

</details>

<details><summary>Hint 2</summary>

Delete the logins whose number is above 3.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT login_id, user_id, login_at FROM Logins ORDER BY login_id;

