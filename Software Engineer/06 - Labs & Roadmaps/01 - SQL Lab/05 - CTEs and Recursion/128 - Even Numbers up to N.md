# Even Numbers up to N

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #128

Source: https://algorithmxlr8.io/solve-sql/even-numbers-up-to-n

## Task

The `Config` table has exactly one row with a number `n` that is at least 2.

Return every even number from 2 up to n.

Return `num`, sorted from smallest to largest.

## Tables

**Config**

| Column | Type |
|---|---|
| n | int |

- The table has exactly one row and n is at least 2.

## Example 1

**Input**

**Config**

| n |
|---|
| 9 |

**Expected output**

**Result**

| num |
|---|
| 2 |
| 4 |
| 6 |
| 8 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start at 2 and add 2 in each step.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

