# Count to N

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #122

Source: https://algorithmxlr8.io/solve-sql/count-to-n

## Task

The `Config` table has exactly one row with a positive number `n`.

Write a query that returns every number from 1 to n.

Return a single column `num`, sorted from smallest to largest.

## Tables

**Config**

| Column | Type |
|---|---|
| n | int |

- The table has exactly one row and n is at least 1.

## Example 1

**Input**

**Config**

| n |
|---|
| 5 |

**Expected output**

**Result**

| num |
|---|
| 1 |
| 2 |
| 3 |
| 4 |
| 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A recursive CTE has a starting row and a step that refers to itself.

</details>

<details><summary>Hint 2</summary>

Stop the step with a WHERE condition.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

