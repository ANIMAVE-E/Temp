# Consecutive Numbers

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #163

Source: https://algorithmxlr8.io/solve-sql/consecutive-numbers

## Task

The `Logs` table stores numbers with ids that increase by 1 from row to row.

Find every number that appears at least three times in a row when the rows are read by id.

Return `num`, listing each number once. The rows can be in any order.

## Tables

**Logs**

| Column | Type |
|---|---|
| id (PK) | int |
| num | int |

## Example 1

**Input**

**Logs**

| id | num |
|---|---|
| 1 | 1 |
| 2 | 1 |
| 3 | 1 |
| 4 | 2 |
| 5 | 1 |
| 6 | 2 |
| 7 | 2 |

**Expected output**

**Result**

| num |
|---|
| 1 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

LAG(num, 1) and LAG(num, 2) give the two previous values.

</details>

<details><summary>Hint 2</summary>

Use DISTINCT so a number is listed once.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

