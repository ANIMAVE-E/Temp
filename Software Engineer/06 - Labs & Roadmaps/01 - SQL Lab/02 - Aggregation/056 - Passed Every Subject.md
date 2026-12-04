# Passed Every Subject

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #56

Source: https://algorithmxlr8.io/solve-sql/passed-every-subject

## Task

The `Subjects` table lists the subjects of a course. The `Marks` table stores the marks students scored. Students can also have marks in subjects that are not part of the course.

A student passes the course when they have marks in every subject of the course and scored at least 60 in each of them.

Return `student_id` of every passing student, sorted from smallest to largest.

## Tables

**Subjects**

| Column | Type |
|---|---|
| subject (PK) | varchar |

**Marks**

| Column | Type |
|---|---|
| student_id (PK) | int |
| subject (PK) | varchar |
| marks | int |

## Example 1

**Input**

**Subjects**

| subject |
|---|
| Maths |
| Science |
| English |

**Marks**

| student_id | subject | marks |
|---|---|---|
| 1 | Maths | 80 |
| 1 | Science | 70 |
| 1 | English | 60 |
| 2 | Maths | 90 |
| 2 | Science | 95 |
| 3 | Maths | 59 |
| 3 | Science | 100 |
| 3 | English | 100 |
| 4 | Maths | 61 |
| 4 | Science | 62 |
| 4 | English | 63 |
| 4 | Art | 10 |

**Expected output**

**Result**

| student_id |
|---|
| 1 |
| 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Ignore marks of subjects outside the course.

</details>

<details><summary>Hint 2</summary>

A student must cover every subject and their lowest mark must be at least 60.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

