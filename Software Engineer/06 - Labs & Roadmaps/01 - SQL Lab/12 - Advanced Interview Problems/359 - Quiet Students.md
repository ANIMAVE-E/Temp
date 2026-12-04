# Quiet Students

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #359

Source: https://algorithmxlr8.io/solve-sql/quiet-students

## Task

A student is quiet if they took at least one exam and never had the highest or the lowest score in any exam they took. A tie for the highest or lowest score still counts as highest or lowest.

Return `student_id` and `student_name` of every quiet student, sorted by student_id.

## Tables

**Student**

| Column | Type |
|---|---|
| student_id (PK) | int |
| student_name | varchar |

**Exam**

| Column | Type |
|---|---|
| exam_id (PK) | int |
| student_id (PK) | int |
| score | int |

## Example 1

**Input**

**Student**

| student_id | student_name |
|---|---|
| 1 | Dev |
| 2 | Jai |
| 3 | Charu |
| 4 | Bilal |
| 5 | Esha |

**Exam**

| exam_id | student_id | score |
|---|---|---|
| 10 | 1 | 70 |
| 10 | 2 | 80 |
| 10 | 3 | 90 |
| 20 | 1 | 80 |
| 30 | 1 | 70 |
| 30 | 3 | 80 |
| 30 | 4 | 90 |
| 40 | 1 | 60 |
| 40 | 2 | 70 |
| 40 | 4 | 80 |

**Expected output**

**Result**

| student_id | student_name |
|---|---|
| 2 | Jai |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

MAX and MIN as window functions give each row its exam's top and bottom score.

</details>

<details><summary>Hint 2</summary>

A student is quiet when none of their rows hits either one.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

