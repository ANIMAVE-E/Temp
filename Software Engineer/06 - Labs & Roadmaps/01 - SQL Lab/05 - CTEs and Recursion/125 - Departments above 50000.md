# Departments above 50000

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #125

Source: https://algorithmxlr8.io/solve-sql/departments-above-50000

## Task

The `Employees` table stores each employee's department and salary.

Find the departments whose average salary is above 50000.

Return `dept` and `avg_salary` rounded to 2 decimal places, sorted by dept.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| dept | varchar |
| salary | int |

## Example 1

**Input**

**Employees**

| emp_id | name | dept | salary |
|---|---|---|---|
| 1 | Asha | Eng | 60000 |
| 2 | Bilal | Eng | 45000 |
| 3 | Charu | Sales | 40000 |
| 4 | Dev | HR | 50001 |
| 5 | Esha | Sales | 55000 |

**Expected output**

**Result**

| dept | avg_salary |
|---|---|
| Eng | 52500 |
| HR | 50001 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Compute the averages in a CTE, then filter them in the main query.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

