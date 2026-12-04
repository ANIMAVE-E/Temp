# Fibonacci Numbers

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #135

Source: https://algorithmxlr8.io/solve-sql/fibonacci-numbers

## Task

The `Config` table has exactly one row with a positive number `n`.

Return the first n Fibonacci numbers. The sequence starts with 0 and 1, and every next number is the sum of the two before it.

Return `position` (starting at 1) and `value`, sorted by position.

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
| 7 |

**Expected output**

**Result**

| position | value |
|---|---|
| 1 | 0 |
| 2 | 1 |
| 3 | 1 |
| 4 | 2 |
| 5 | 3 |
| 6 | 5 |
| 7 | 8 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Carry two numbers in each row: the current value and the next one.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

