# Countdown

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #130

Source: https://algorithmxlr8.io/solve-sql/countdown

## Task

The `Config` table has exactly one row with a positive number `n`.

Return the numbers from n down to 1.

Return `num`, sorted from largest to smallest.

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
| 5 |
| 4 |
| 3 |
| 2 |
| 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start from n and subtract 1 in each step.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

