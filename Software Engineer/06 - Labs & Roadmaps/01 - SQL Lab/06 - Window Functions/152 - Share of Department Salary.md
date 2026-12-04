# Share of Department Salary

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #152

Source: https://algorithmxlr8.io/solve-sql/salary-share-of-department

## Task

The `Employee` table stores each employee's department and salary.

For each employee, report their salary as a percentage of their department's total salary, rounded to 2 decimal places.

Return `name`, `department` and `salary_pct`. The rows can be in any order.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| department | varchar |
| salary | int |

## Example 1

**Input**

**Employee**

| id | name | department | salary |
|---|---|---|---|
| 1 | Ira | Eng | 60000 |
| 2 | Jay | Eng | 40000 |
| 3 | Kiran | Sales | 30000 |

**Expected output**

**Result**

| name | department | salary_pct |
|---|---|---|
| Ira | Eng | 60 |
| Jay | Eng | 40 |
| Kiran | Sales | 100 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

SUM(salary) OVER (PARTITION BY department) gives the department total on every row.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

