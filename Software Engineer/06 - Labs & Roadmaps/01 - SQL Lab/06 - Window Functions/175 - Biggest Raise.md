# Biggest Raise

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #175

Source: https://algorithmxlr8.io/solve-sql/biggest-raise

## Task

The `SalaryHistory` table stores every salary change of each employee with the date it took effect. A raise is the increase from an employee's previous salary to the next one.

For each employee, find their biggest raise and the date it took effect. If several raises are equally big, take the earliest one. Employees who never got a raise are not reported.

Return `emp_id`, `raise_date` and `raise_amount`, sorted by emp_id.

## Tables

**SalaryHistory**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| effective_date (PK) | date |
| salary | int |

## Example 1

**Input**

**SalaryHistory**

| emp_id | effective_date | salary |
|---|---|---|
| 1 | 2021-01-01 | 50000 |
| 1 | 2022-01-01 | 55000 |
| 1 | 2023-01-01 | 65000 |
| 1 | 2024-01-01 | 75000 |
| 2 | 2022-01-01 | 40000 |
| 2 | 2023-01-01 | 38000 |
| 3 | 2020-06-01 | 30000 |
| 4 | 2021-01-01 | 20000 |
| 4 | 2022-01-01 | 25000 |
| 4 | 2023-01-01 | 24000 |

**Expected output**

**Result**

| emp_id | raise_date | raise_amount |
|---|---|---|
| 1 | 2023-01-01 | 10000 |
| 4 | 2022-01-01 | 5000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LAG(salary) gives the previous salary of the same employee.

</details>

<details><summary>Hint 2</summary>

Keep positive changes only, then pick the biggest per employee.

</details>

<details><summary>Hint 3</summary>

RAISE is a keyword in SQLite, so pick another name for that column.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

