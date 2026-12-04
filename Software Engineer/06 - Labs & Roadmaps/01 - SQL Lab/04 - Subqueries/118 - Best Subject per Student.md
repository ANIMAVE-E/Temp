# Best Subject per Student

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #118

Source: https://algorithmxlr8.io/solve-sql/best-subject-per-student

## Task

The `Marks` table stores each student's marks per subject.

For each student, find the subject with their highest marks. If several subjects tie, pick the one that comes first alphabetically.

Return `student_id`, `subject` and `marks`, sorted by student_id.

## Tables

**Marks**

| Column | Type |
|---|---|
| student_id (PK) | int |
| subject (PK) | varchar |
| marks | int |

## Example 1

**Input**

**Marks**

| student_id | subject | marks |
|---|---|---|
| 1 | Maths | 90 |
| 1 | Science | 95 |
| 1 | English | 80 |
| 2 | Maths | 70 |
| 2 | English | 70 |
| 3 | Hindi | 60 |

**Expected output**

**Result**

| student_id | subject | marks |
|---|---|---|
| 1 | Science | 95 |
| 2 | English | 70 |
| 3 | Hindi | 60 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

MAX(marks) alone keeps every tied subject.

</details>

<details><summary>Hint 2</summary>

A correlated subquery with ORDER BY marks DESC, subject LIMIT 1 picks one subject.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

