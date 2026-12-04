# Students Who Skipped Exams

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #197

Source: https://algorithmxlr8.io/solve-sql/students-who-skipped-exams

## Task

`Enrolled` lists the courses each student signed up for and `Attended` lists the exams each student actually wrote.

Find every enrollment where the student never wrote that course's exam.

Return `student` and `course`, sorted by student and then by course.

## Tables

**Enrolled**

| Column | Type |
|---|---|
| student (PK) | varchar |
| course (PK) | varchar |

**Attended**

| Column | Type |
|---|---|
| student (PK) | varchar |
| course (PK) | varchar |

## Example 1

**Input**

**Enrolled**

| student | course |
|---|---|
| Asha | SQL |
| Asha | DSA |
| Bilal | SQL |
| Charu | Java |

**Attended**

| student | course |
|---|---|
| Asha | SQL |
| Bilal | SQL |
| Bilal | DSA |

**Expected output**

**Result**

| student | course |
|---|---|
| Asha | DSA |
| Charu | Java |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

EXCEPT on two columns removes enrollments that have a matching attendance.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

