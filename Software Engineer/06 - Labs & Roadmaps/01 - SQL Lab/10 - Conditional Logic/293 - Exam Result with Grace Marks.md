# Exam Result with Grace Marks

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #293

Source: https://algorithmxlr8.io/solve-sql/exam-result-with-grace-marks

## Task

The `Marks` table stores each student's marks in every subject. A student who was absent has NULL marks for that subject, which count as 0.

The pass mark is 35 in every subject. A student who fails exactly one subject but scored at least 30 in it passes with grace marks.

Return `student` and `result` (`Pass`, `Pass with grace` or `Fail`), sorted by student.

## Tables

**Marks**

| Column | Type |
|---|---|
| student (PK) | varchar |
| subject (PK) | varchar |
| marks | int |

- marks is NULL when the student was absent.

## Example 1

**Input**

**Marks**

| student | subject | marks |
|---|---|---|
| Asha | Maths | 40 |
| Asha | Science | 50 |
| Asha | English | 60 |
| Bilal | Maths | 32 |
| Bilal | Science | 70 |
| Bilal | English | 80 |
| Charu | Maths | 29 |
| Charu | Science | 70 |
| Charu | English | 80 |
| Dev | Maths | 30 |
| Dev | Science | 33 |
| Dev | English | 90 |
| Esha | Maths | NULL |
| Esha | Science | 90 |
| Esha | English | 90 |
| Farah | Maths | 35 |
| Farah | Science | 35 |
| Farah | English | 35 |

**Expected output**

**Result**

| student | result |
|---|---|
| Asha | Pass |
| Bilal | Pass with grace |
| Charu | Fail |
| Dev | Fail |
| Esha | Fail |
| Farah | Pass |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Turn NULL into 0 with COALESCE before comparing.

</details>

<details><summary>Hint 2</summary>

When exactly one subject is below 35, it is also the lowest mark.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

