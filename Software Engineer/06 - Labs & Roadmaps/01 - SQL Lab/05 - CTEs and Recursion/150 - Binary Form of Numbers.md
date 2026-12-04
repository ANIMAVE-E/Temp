# Binary Form of Numbers

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #150

Source: https://algorithmxlr8.io/solve-sql/binary-form-of-numbers

## Task

The `Numbers` table stores positive whole numbers.

Write each number in binary, for example 6 becomes `110`.

Return `n` and `binary`, sorted by n.

## Tables

**Numbers**

| Column | Type |
|---|---|
| n (PK) | int |

- Every n is at least 1.

## Example 1

**Input**

**Numbers**

| n |
|---|
| 1 |
| 2 |
| 5 |
| 6 |
| 13 |

**Expected output**

**Result**

| n | binary |
|---|---|
| 1 | 1 |
| 2 | 10 |
| 5 | 101 |
| 6 | 110 |
| 13 | 1101 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Repeatedly divide by 2 and keep the remainder.

</details>

<details><summary>Hint 2</summary>

Put each new remainder in front of the bits built so far.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

