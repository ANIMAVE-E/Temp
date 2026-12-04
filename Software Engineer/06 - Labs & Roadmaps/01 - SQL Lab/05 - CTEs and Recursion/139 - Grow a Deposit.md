# Grow a Deposit

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #139

Source: https://algorithmxlr8.io/solve-sql/grow-a-deposit

## Task

The `Config` table has one row with a starting `principal`, a yearly interest rate `rate_pct` in percent, and a number of `years`.

The balance grows by rate_pct percent at the end of every year. Show the balance at the end of every year from year 0, which is the starting principal, up to the given number of years, rounded to 2 decimal places.

Return `year` and `balance`, sorted by year.

## Tables

**Config**

| Column | Type |
|---|---|
| principal | int |
| rate_pct | int |
| years | int |

- The table has exactly one row.

## Example 1

**Input**

**Config**

| principal | rate_pct | years |
|---|---|---|
| 10000 | 8 | 3 |

**Expected output**

**Result**

| year | balance |
|---|---|
| 0 | 10000 |
| 1 | 10800 |
| 2 | 11664 |
| 3 | 12597.12 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Each step multiplies the previous balance by (1 + rate / 100).

</details>

<details><summary>Hint 2</summary>

Round only in the final SELECT.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

