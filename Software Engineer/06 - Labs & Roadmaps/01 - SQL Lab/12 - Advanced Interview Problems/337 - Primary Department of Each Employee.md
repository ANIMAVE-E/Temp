# Primary Department of Each Employee

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #337

Source: https://algorithmxlr8.io/solve-sql/primary-department

## Task

An employee can belong to several departments. Their primary department is marked with `primary_flag` = `Y`. An employee who belongs to only one department has the flag `N`, and that department is their primary one.

Return `employee_id` and `department_id` of each employee's primary department, sorted by employee_id.

## Tables

**EmployeeDept**

| Column | Type |
|---|---|
| employee_id (PK) | int |
| department_id (PK) | int |
| primary_flag | varchar |

## Example 1

**Input**

**EmployeeDept**

| employee_id | department_id | primary_flag |
|---|---|---|
| 1 | 1 | N |
| 2 | 1 | Y |
| 2 | 2 | N |
| 3 | 3 | N |
| 4 | 2 | N |
| 4 | 3 | Y |
| 4 | 4 | N |

**Expected output**

**Result**

| employee_id | department_id |
|---|---|
| 1 | 1 |
| 2 | 1 |
| 3 | 3 |
| 4 | 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

There are two cases: a row with flag Y, or an employee with exactly one row.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

