# Employee Departments

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #61

Source: https://algorithmxlr8.io/solve-sql/employee-department-names

## Task

The `Employee` table stores each employee and the id of their department. The `Department` table stores the name of each department.

Report every employee with the name of their department. Employees with no department, or whose department id does not exist in `Department`, must still appear with `department` set to NULL.

Return `employee` and `department`. The rows can be in any order.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| dept_id | int |

- dept_id can be NULL.

**Department**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |

## Example 1

**Input**

**Employee**

| id | name | dept_id |
|---|---|---|
| 1 | Asha | 1 |
| 2 | Brij | 2 |
| 3 | Chirag | NULL |
| 4 | Dia | 3 |

**Department**

| id | name |
|---|---|
| 1 | Engineering |
| 2 | Design |

**Expected output**

**Result**

| employee | department |
|---|---|
| Asha | Engineering |
| Brij | Design |
| Chirag | NULL |
| Dia | NULL |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

An INNER JOIN drops employees without a match.

</details>

<details><summary>Hint 2</summary>

Use LEFT JOIN so every employee stays.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

