# Raise Low Salaries

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #312

Source: https://algorithmxlr8.io/solve-sql/raise-low-department-salaries

## Task

The `Employee` table stores each employee's department and salary.

Give a 10 percent raise to every employee whose department's average salary is below 50000. Use the averages from before the raise. Round each new salary to the nearest whole number.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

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
| 1 | Asha | Support | 40000 |
| 2 | Ben | Support | 45000 |
| 3 | Cara | Eng | 90000 |
| 4 | Dev | Eng | 30000 |
| 5 | Esha | HR | 50000 |

**Expected output**

**Result**

| id | name | department | salary |
|---|---|---|---|
| 1 | Asha | Support | 44000 |
| 2 | Ben | Support | 49500 |
| 3 | Cara | Eng | 90000 |
| 4 | Dev | Eng | 30000 |
| 5 | Esha | HR | 50000 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A subquery with GROUP BY and HAVING finds the low paying departments.

</details>

<details><summary>Hint 2</summary>

UPDATE ... WHERE department IN (...) changes only those rows.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT id, name, department, salary FROM Employee ORDER BY id;

