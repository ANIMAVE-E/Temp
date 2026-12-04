# Department Headcount

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #33

Source: https://algorithmxlr8.io/solve-sql/department-headcount

## Task

The `Employee` table stores each employee and their department.

Write a query to find every department that has at least 2 employees.

Return `department` and `headcount`. The rows can be in any order.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| department | varchar |

## Example 1

**Input**

**Employee**

| id | name | department |
|---|---|---|
| 1 | Ira | Engineering |
| 2 | Om | Sales |
| 3 | Jay | Engineering |
| 4 | Lia | HR |
| 5 | Sam | Engineering |
| 6 | Zoe | Sales |

**Expected output**

**Result**

| department | headcount |
|---|---|
| Engineering | 3 |
| Sales | 2 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Count employees per department with GROUP BY.

</details>

<details><summary>Hint 2</summary>

Keep only groups with HAVING COUNT(*) >= 2.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

