# Second Highest Salary per Department

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #116

Source: https://algorithmxlr8.io/solve-sql/second-highest-per-department

## Task

The `Employees` table stores each employee's department and salary.

For each department, find the second highest distinct salary. A department with fewer than two distinct salaries shows NULL.

Return `dept` and `second_highest`, sorted by dept.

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
| 1 | Asha | Eng | 100 |
| 2 | Bilal | Eng | 90 |
| 3 | Charu | Eng | 100 |
| 4 | Dev | Sales | 50 |
| 5 | Esha | HR | 70 |
| 6 | Farah | HR | 70 |
| 7 | Gopal | Sales | 80 |

**Expected output**

**Result**

| dept | second_highest |
|---|---|
| Eng | 90 |
| HR | NULL |
| Sales | 50 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start from the list of departments.

</details>

<details><summary>Hint 2</summary>

For each one, a correlated subquery can pick the second distinct salary with OFFSET 1.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

