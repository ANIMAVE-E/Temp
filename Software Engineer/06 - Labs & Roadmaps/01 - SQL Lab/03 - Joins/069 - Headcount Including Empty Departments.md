# Headcount Including Empty Departments

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #69

Source: https://algorithmxlr8.io/solve-sql/department-headcount-with-empty

## Task

The `Departments` table lists every department and the `Employees` table stores the department of each employee. Some employees point to departments that do not exist.

Report every department with its number of employees. Departments without employees show 0.

Return `department` and `employees`, sorted by department.

## Tables

**Departments**

| Column | Type |
|---|---|
| dept_id (PK) | int |
| name | varchar |

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| dept_id | int |

## Example 1

**Input**

**Departments**

| dept_id | name |
|---|---|
| 1 | Engineering |
| 2 | Sales |
| 3 | Legal |

**Employees**

| emp_id | name | dept_id |
|---|---|---|
| 1 | Asha | 1 |
| 2 | Bilal | 1 |
| 3 | Charu | 2 |
| 4 | Dev | 5 |

**Expected output**

**Result**

| department | employees |
|---|---|
| Engineering | 2 |
| Legal | 0 |
| Sales | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start from Departments and LEFT JOIN Employees.

</details>

<details><summary>Hint 2</summary>

COUNT(e.emp_id) is 0 when no employee matched.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

