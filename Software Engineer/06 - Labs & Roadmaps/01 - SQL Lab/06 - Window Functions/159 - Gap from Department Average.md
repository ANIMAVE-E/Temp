# Gap from Department Average

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #159

Source: https://algorithmxlr8.io/solve-sql/gap-from-department-average

## Task

The `Employees` table stores each employee's department and salary.

For every employee, show how far their salary is above or below the average salary of their department, rounded to 2 decimal places. A salary below the average gives a negative number.

Return `name`, `dept`, `salary` and `diff`, sorted by emp_id.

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
| 1 | Asha | Eng | 90000 |
| 2 | Bilal | Eng | 60000 |
| 3 | Charu | Sales | 50000 |
| 4 | Dev | Eng | 75000 |

**Expected output**

**Result**

| name | dept | salary | diff |
|---|---|---|---|
| Asha | Eng | 90000 | 15000 |
| Bilal | Eng | 60000 | -15000 |
| Charu | Sales | 50000 | 0 |
| Dev | Eng | 75000 | 0 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

AVG(salary) OVER (PARTITION BY dept) puts the department average on every row.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

