# Managers with Three Reports

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #131

Source: https://algorithmxlr8.io/solve-sql/managers-with-three-reports

## Task

The `Employee` table stores each employee and the id of their manager. `manager_id` is NULL for the top manager.

Find the managers who have at least three direct reports.

Return `name`. The rows can be in any order.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| department | varchar |
| manager_id | int |

- manager_id can be NULL.

## Example 1

**Input**

**Employee**

| id | name | department | manager_id |
|---|---|---|---|
| 101 | Jatin | A | NULL |
| 102 | Dinesh | A | 101 |
| 103 | Jaya | A | 101 |
| 104 | Amrita | A | 101 |
| 105 | Anand | A | 101 |
| 106 | Rohan | B | 101 |
| 107 | Ravi | B | 102 |
| 108 | Seema | B | 102 |

**Expected output**

**Result**

| name |
|---|
| Jatin |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Count reports per manager_id in a CTE.

</details>

<details><summary>Hint 2</summary>

Join the counts back to Employee to get the manager's name.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

