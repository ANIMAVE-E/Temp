# Pass or Fail

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #273

Source: https://algorithmxlr8.io/solve-sql/pass-or-fail

## Task

The `Results` table stores each student's marks. A student passes with at least 35 marks.

Show `Pass` or `Fail` for every student.

Return `name` and `result`, sorted by student_id.

## Tables

**Results**

| Column | Type |
|---|---|
| student_id (PK) | int |
| name | varchar |
| marks | int |

## Example 1

**Input**

**Results**

| student_id | name | marks |
|---|---|---|
| 1 | Asha | 80 |
| 2 | Bilal | 35 |
| 3 | Charu | 34 |
| 4 | Dev | 0 |

**Expected output**

**Result**

| name | result |
|---|---|
| Asha | Pass |
| Bilal | Pass |
| Charu | Fail |
| Dev | Fail |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

CASE WHEN condition THEN value ELSE other END.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

