# Chain of Managers

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #134

Source: https://algorithmxlr8.io/solve-sql/chain-of-managers

## Task

The `Employees` table stores each employee and their manager. `manager_id` is NULL at the top.

Show the chain of managers above the employee with emp_id 7, starting from their direct manager and going up to the top. `step` is 1 for the direct manager, 2 for the manager above, and so on.

Return `step`, `emp_id` and `name`, sorted by step.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| manager_id | int |

- manager_id can be NULL. There are no cycles.

## Example 1

**Input**

**Employees**

| emp_id | name | manager_id |
|---|---|---|
| 1 | Meera | NULL |
| 2 | Arjun | 1 |
| 3 | Kavya | 1 |
| 4 | Rohit | 2 |
| 5 | Sneha | 2 |
| 6 | Tara | 4 |
| 7 | Uday | 6 |
| 8 | Vani | 3 |

**Expected output**

**Result**

| step | emp_id | name |
|---|---|---|
| 1 | 6 | Tara |
| 2 | 4 | Rohit |
| 3 | 2 | Arjun |
| 4 | 1 | Meera |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start from the manager of employee 7.

</details>

<details><summary>Hint 2</summary>

Each step moves to the manager of the previous row and adds 1 to step.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

