# Count Passes and Fails

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #279

Source: https://algorithmxlr8.io/solve-sql/count-passes-and-fails

## Task

The `Results` table stores each student's marks. A student passes with at least 35 marks.

Count the students who passed and the students who failed.

Return one row with `passed` and `failed`.

## Tables

**Results**

| Column | Type |
|---|---|
| student_id (PK) | int |
| marks | int |

## Example 1

**Input**

**Results**

| student_id | marks |
|---|---|
| 1 | 80 |
| 2 | 35 |
| 3 | 34 |
| 4 | 10 |

**Expected output**

**Result**

| passed | failed |
|---|---|
| 2 | 2 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

SUM a CASE that gives 1 or 0.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

