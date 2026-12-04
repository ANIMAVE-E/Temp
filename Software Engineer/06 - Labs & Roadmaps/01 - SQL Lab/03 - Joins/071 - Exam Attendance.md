# Exam Attendance

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #71

Source: https://algorithmxlr8.io/solve-sql/exam-attendance

## Task

The `Students` table stores every student, the `Subjects` table stores every subject, and every row of `Examinations` means a student attended one exam of a subject.

Report how many exams each student attended for each subject. Every student and subject pair must appear, even when the count is 0.

Return `student_id`, `student_name`, `subject_name` and `attended_exams`, sorted by student_id and then by subject_name.

## Tables

**Students**

| Column | Type |
|---|---|
| student_id (PK) | int |
| student_name | varchar |

**Subjects**

| Column | Type |
|---|---|
| subject_name (PK) | varchar |

**Examinations**

| Column | Type |
|---|---|
| student_id | int |
| subject_name | varchar |

- This table has no primary key and can contain duplicate rows.

## Example 1

**Input**

**Students**

| student_id | student_name |
|---|---|
| 1 | Alia |
| 2 | Bhavesh |
| 3 | Chitra |

**Subjects**

| subject_name |
|---|
| Maths |
| Physics |
| Programming |

**Examinations**

| student_id | subject_name |
|---|---|
| 1 | Maths |
| 1 | Physics |
| 1 | Programming |
| 2 | Programming |
| 1 | Physics |
| 1 | Maths |
| 3 | Maths |
| 3 | Programming |
| 1 | Maths |

**Expected output**

**Result**

| student_id | student_name | subject_name | attended_exams |
|---|---|---|---|
| 1 | Alia | Maths | 3 |
| 1 | Alia | Physics | 2 |
| 1 | Alia | Programming | 1 |
| 2 | Bhavesh | Maths | 0 |
| 2 | Bhavesh | Physics | 0 |
| 2 | Bhavesh | Programming | 1 |
| 3 | Chitra | Maths | 1 |
| 3 | Chitra | Physics | 0 |
| 3 | Chitra | Programming | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

CROSS JOIN Students and Subjects to get every pair.

</details>

<details><summary>Hint 2</summary>

LEFT JOIN Examinations and count a column from Examinations so missing exams count as 0.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

