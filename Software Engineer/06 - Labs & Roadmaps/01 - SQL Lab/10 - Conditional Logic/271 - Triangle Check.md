# Triangle Check

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #271

Source: https://algorithmxlr8.io/solve-sql/triangle-check

## Task

Each row of the `Triangle` table stores three lengths.

Three lengths form a triangle when the sum of any two of them is greater than the third one.

Return `x`, `y`, `z` and `triangle`, where `triangle` is `Yes` or `No`. The rows can be in any order.

## Tables

**Triangle**

| Column | Type |
|---|---|
| x (PK) | int |
| y (PK) | int |
| z (PK) | int |

## Example 1

**Input**

**Triangle**

| x | y | z |
|---|---|---|
| 13 | 15 | 30 |
| 10 | 20 | 15 |

**Expected output**

**Result**

| x | y | z | triangle |
|---|---|---|---|
| 13 | 15 | 30 | No |
| 10 | 20 | 15 | Yes |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

CASE WHEN condition THEN 'Yes' ELSE 'No' END.

</details>

<details><summary>Hint 2</summary>

Check all three pairs.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

