# Squares up to N

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #126

Source: https://algorithmxlr8.io/solve-sql/squares-up-to-n

## Task

The `Config` table has exactly one row with a positive number `n`.

Return every number from 1 to n together with its square.

Return `num` and `square`, sorted by num.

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
| 4 |

**Expected output**

**Result**

| num | square |
|---|---|
| 1 | 1 |
| 2 | 4 |
| 3 | 9 |
| 4 | 16 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Generate the numbers with a recursive CTE.

</details>

<details><summary>Hint 2</summary>

Compute the square in the final SELECT.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

