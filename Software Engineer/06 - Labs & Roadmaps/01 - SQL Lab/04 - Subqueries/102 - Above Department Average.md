# Above Department Average

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #102

Source: https://algorithmxlr8.io/solve-sql/above-department-average

## Task

The `Employee` table stores each employee, their department and their salary.

Write a query to find the employees who earn more than the average salary of their own department.

Return `name`, `department` and `salary`. The rows can be in any order.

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
| 1 | Ankit | Engineering | 90000 |
| 2 | Bina | Engineering | 70000 |
| 3 | Charu | Sales | 50000 |
| 4 | Dinesh | Sales | 40000 |
| 5 | Esha | Sales | 60000 |
| 6 | Farhan | HR | 45000 |

**Expected output**

**Result**

| name | department | salary |
|---|---|---|
| Ankit | Engineering | 90000 |
| Esha | Sales | 60000 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A correlated subquery can compute the average for the current row's department.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

