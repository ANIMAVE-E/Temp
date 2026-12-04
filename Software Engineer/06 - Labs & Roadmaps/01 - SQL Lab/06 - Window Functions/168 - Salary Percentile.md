# Salary Percentile

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #168

Source: https://algorithmxlr8.io/solve-sql/salary-percentile

## Task

The `Employees` table stores the salary of every employee.

The percentile of an employee is (rank minus 1) divided by (number of employees minus 1), times 100, where rank orders salaries from lowest to highest and ties share a rank. With only one employee the percentile is 0. Round to 2 decimal places.

Return `name`, `salary` and `percentile`, sorted by salary and then by name.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| salary | int |

## Example 1

**Input**

**Employees**

| emp_id | name | salary |
|---|---|---|
| 1 | Asha | 30000 |
| 2 | Bilal | 50000 |
| 3 | Charu | 50000 |
| 4 | Dev | 80000 |
| 5 | Esha | 40000 |

**Expected output**

**Result**

| name | salary | percentile |
|---|---|---|
| Asha | 30000 | 0 |
| Esha | 40000 | 25 |
| Bilal | 50000 | 50 |
| Charu | 50000 | 50 |
| Dev | 80000 | 100 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

PERCENT_RANK() computes exactly this ratio.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

