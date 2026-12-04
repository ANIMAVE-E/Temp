# Biggest Single Number

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #334

Source: https://algorithmxlr8.io/solve-sql/biggest-single-number

## Task

A single number is a number that appears exactly once in `MyNumbers`.

Return the largest single number as `num`. If there is no single number, return one row with NULL.

## Tables

**MyNumbers**

| Column | Type |
|---|---|
| num | int |

- Numbers can repeat.

## Example 1

**Input**

**MyNumbers**

| num |
|---|
| 8 |
| 8 |
| 3 |
| 3 |
| 1 |
| 4 |
| 5 |
| 6 |

**Expected output**

**Result**

| num |
|---|
| 6 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Find the single numbers with GROUP BY and HAVING COUNT(*) = 1.

</details>

<details><summary>Hint 2</summary>

Wrap the query in a scalar subquery so an empty result becomes a NULL row.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

