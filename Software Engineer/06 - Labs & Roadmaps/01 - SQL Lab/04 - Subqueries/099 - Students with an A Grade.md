# Students with an A Grade

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #99

Source: https://algorithmxlr8.io/solve-sql/students-with-an-a-grade

## Task

The `Grades` table stores the grade each student got in each subject.

Find the students who got an `A` in at least one subject.

Return `name`, sorted alphabetically.

## Tables

**Students**

| Column | Type |
|---|---|
| student_id (PK) | int |
| name | varchar |

**Grades**

| Column | Type |
|---|---|
| student_id (PK) | int |
| subject (PK) | varchar |
| grade | varchar |

## Example 1

**Input**

**Students**

| student_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |

**Grades**

| student_id | subject | grade |
|---|---|---|
| 1 | Maths | A |
| 1 | Science | B |
| 2 | Maths | C |
| 3 | English | A |
| 3 | Maths | A |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Charu |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

EXISTS is true when the subquery finds at least one row.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

