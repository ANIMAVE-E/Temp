# Even or Odd

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #276

Source: https://algorithmxlr8.io/solve-sql/even-or-odd

## Task

The `Numbers` table stores whole numbers.

Label each number `even` or `odd`.

Return `n` and `parity`, sorted by n.

## Tables

**Numbers**

| Column | Type |
|---|---|
| n (PK) | int |

## Example 1

**Input**

**Numbers**

| n |
|---|
| 0 |
| 1 |
| 2 |
| 7 |
| 10 |

**Expected output**

**Result**

| n | parity |
|---|---|
| 0 | even |
| 1 | odd |
| 2 | even |
| 7 | odd |
| 10 | even |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

n % 2 is the remainder after dividing by 2.

</details>

<details><summary>Hint 2</summary>

For negative odd numbers the remainder is -1, so test for 0.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

