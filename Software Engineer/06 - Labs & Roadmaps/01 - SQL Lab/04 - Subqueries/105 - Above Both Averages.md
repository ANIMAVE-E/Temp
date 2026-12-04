# Above Both Averages

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #105

Source: https://algorithmxlr8.io/solve-sql/above-both-averages

## Task

The `Employees` table stores each employee's department and salary.

Find the employees who earn more than the company average and also more than the average of their own department.

Return `name`, sorted alphabetically.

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
| 2 | Bilal | Eng | 70000 |
| 3 | Charu | Sales | 60000 |
| 4 | Dev | Sales | 40000 |
| 5 | Esha | Eng | 110000 |
| 6 | Farah | HR | 50000 |
| 7 | Gopal | Sales | 100000 |

**Expected output**

**Result**

| name |
|---|
| Esha |
| Gopal |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

One plain subquery gives the company average.

</details>

<details><summary>Hint 2</summary>

A correlated subquery gives the department average of the current row.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

