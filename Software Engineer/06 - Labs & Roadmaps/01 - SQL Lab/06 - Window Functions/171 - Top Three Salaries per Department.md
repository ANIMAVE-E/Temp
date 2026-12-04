# Top Three Salaries per Department

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #171

Source: https://algorithmxlr8.io/solve-sql/top-three-salaries-per-department

## Task

The `Employee` table stores each employee, their salary and their department. The `Department` table stores the name of each department.

A high earner is an employee whose salary is among the top three distinct salaries of their department.

Return `department`, `employee` and `salary` for every high earner. The rows can be in any order.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| salary | int |
| department_id | int |

**Department**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |

## Example 1

**Input**

**Employee**

| id | name | salary | department_id |
|---|---|---|---|
| 1 | Joel | 85000 | 1 |
| 2 | Hari | 80000 | 2 |
| 3 | Sara | 60000 | 2 |
| 4 | Maya | 90000 | 1 |
| 5 | Jan | 69000 | 1 |
| 6 | Raj | 85000 | 1 |
| 7 | Wil | 70000 | 1 |

**Department**

| id | name |
|---|---|
| 1 | IT |
| 2 | Sales |

**Expected output**

**Result**

| department | employee | salary |
|---|---|---|
| IT | Maya | 90000 |
| IT | Joel | 85000 |
| IT | Raj | 85000 |
| IT | Wil | 70000 |
| Sales | Hari | 80000 |
| Sales | Sara | 60000 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

DENSE_RANK per department handles equal salaries.

</details>

<details><summary>Hint 2</summary>

Keep rows whose rank is 3 or less.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

