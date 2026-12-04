# High Earners

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Problem #1

Source: https://algorithmxlr8.io/solve-sql/high-earners

## Task

The `Employee` table stores every employee with their monthly salary.

Write a query to find the names of employees who earn more than 50000.

Return a single column `name`. The rows can be in any order.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| salary | int |

## Example 1

**Input**

**Employee**

| id | name | salary |
|---|---|---|
| 1 | Aarav | 62000 |
| 2 | Diya | 48000 |
| 3 | Kabir | 50000 |
| 4 | Meera | 75000 |

**Expected output**

**Result**

| name |
|---|
| Aarav |
| Meera |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Filter rows with a WHERE clause.

</details>

<details><summary>Hint 2</summary>

Use a strict greater than so that a salary of exactly 50000 is left out.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

