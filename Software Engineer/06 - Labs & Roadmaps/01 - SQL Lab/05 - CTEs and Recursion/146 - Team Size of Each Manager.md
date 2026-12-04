# Team Size of Each Manager

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #146

Source: https://algorithmxlr8.io/solve-sql/team-size-of-each-manager

## Task

The `Employees` table stores each employee and their manager. The team of an employee is everyone below them, directly or through other managers.

Report every employee who has a team, with the size of that team.

Return `name` and `team_size`, sorted by team_size from largest to smallest and then by name.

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

| name | team_size |
|---|---|
| Meera | 7 |
| Arjun | 4 |
| Rohit | 2 |
| Kavya | 1 |
| Tara | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build pairs of (manager, someone below them) by starting from every direct report.

</details>

<details><summary>Hint 2</summary>

Each step keeps the manager and moves one level further down.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

