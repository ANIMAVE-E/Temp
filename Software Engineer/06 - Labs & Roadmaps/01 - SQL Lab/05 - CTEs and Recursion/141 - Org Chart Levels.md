# Org Chart Levels

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #141

Source: https://algorithmxlr8.io/solve-sql/org-chart-levels

## Task

The `Employees` table stores each employee and their manager. Exactly one employee, the CEO, has no manager.

The CEO is at level 1, people who report directly to the CEO are at level 2, and so on.

Return `employee_id`, `name` and `level`, sorted by level and then by employee_id.

## Tables

**Employees**

| Column | Type |
|---|---|
| employee_id (PK) | int |
| name | varchar |
| manager_id | int |

- manager_id is NULL only for the CEO.

## Example 1

**Input**

**Employees**

| employee_id | name | manager_id |
|---|---|---|
| 1 | Meera | NULL |
| 2 | Arjun | 1 |
| 3 | Kavya | 1 |
| 4 | Rohit | 2 |
| 5 | Sneha | 2 |
| 6 | Tara | 4 |

**Expected output**

**Result**

| employee_id | name | level |
|---|---|---|
| 1 | Meera | 1 |
| 2 | Arjun | 2 |
| 3 | Kavya | 2 |
| 4 | Rohit | 3 |
| 5 | Sneha | 3 |
| 6 | Tara | 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start the recursion from the CEO.

</details>

<details><summary>Hint 2</summary>

Each step joins Employees whose manager is already in the result and adds 1 to the level.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

