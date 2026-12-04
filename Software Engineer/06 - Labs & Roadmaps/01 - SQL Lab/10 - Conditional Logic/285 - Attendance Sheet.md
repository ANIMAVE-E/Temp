# Attendance Sheet

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #285

Source: https://algorithmxlr8.io/solve-sql/attendance-sheet

## Task

The `Attendance` table stores whether each student was present on a weekday. `day` is `Mon`, `Tue`, `Wed`, `Thu` or `Fri` and `present` is 1 or 0. A day can be missing for a student.

Show one row per student with a column per weekday: `P` when present, `A` when absent and `-` when there is no record for that day.

Return `student`, `mon`, `tue`, `wed`, `thu` and `fri`, sorted by student.

## Tables

**Attendance**

| Column | Type |
|---|---|
| student (PK) | varchar |
| day (PK) | varchar |
| present | int |

## Example 1

**Input**

**Attendance**

| student | day | present |
|---|---|---|
| Asha | Mon | 1 |
| Asha | Tue | 0 |
| Asha | Wed | 1 |
| Bilal | Mon | 1 |
| Bilal | Fri | 1 |
| Charu | Thu | 0 |

**Expected output**

**Result**

| student | mon | tue | wed | thu | fri |
|---|---|---|---|---|---|
| Asha | P | A | P | - | - |
| Bilal | P | - | - | - | P |
| Charu | - | - | - | A | - |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Group by student and pick each day's value with MAX(CASE WHEN day = ... THEN ... END).

</details>

<details><summary>Hint 2</summary>

COALESCE turns a missing day into '-'.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

