# Second Highest Salary

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #101

Source: https://algorithmxlr8.io/solve-sql/second-highest-salary

## Task

The `Employee` table stores the salary of every employee.

Write a query to find the second highest distinct salary. If there is no second highest salary, the query must return one row with NULL.

Return a single column `second_highest_salary`.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| salary | int |

## Example 1

**Input**

**Employee**

| id | salary |
|---|---|
| 1 | 100 |
| 2 | 200 |
| 3 | 300 |

**Expected output**

**Result**

| second_highest_salary |
|---|
| 200 |

## Example 2

**Input**

**Employee**

| id | salary |
|---|---|
| 1 | 100 |

**Expected output**

**Result**

| second_highest_salary |
|---|
| NULL |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

LIMIT 1 OFFSET 1 skips the highest value.

</details>

<details><summary>Hint 2</summary>

Wrapping the query in an outer SELECT turns an empty result into NULL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

