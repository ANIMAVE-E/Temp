# Top Three Scorers with Ties

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #174

Source: https://algorithmxlr8.io/solve-sql/top-three-scorers-with-ties

## Task

The `Scores` table stores each student's marks per subject.

For each subject, find the students whose position is 3 or better. Position works like a race: equal marks share a position and the next position skips, for example 1, 1, 3.

Return `subject`, `student`, `marks` and `position`, sorted by subject, then position and then student.

## Tables

**Scores**

| Column | Type |
|---|---|
| student (PK) | varchar |
| subject (PK) | varchar |
| marks | int |

## Example 1

**Input**

**Scores**

| student | subject | marks |
|---|---|---|
| Asha | Maths | 95 |
| Bilal | Maths | 95 |
| Charu | Maths | 90 |
| Dev | Maths | 85 |
| Asha | Science | 70 |
| Esha | Science | 88 |
| Farah | Science | 88 |
| Gopal | Science | 88 |
| Hema | Science | 60 |

**Expected output**

**Result**

| subject | student | marks | position |
|---|---|---|---|
| Maths | Asha | 95 | 1 |
| Maths | Bilal | 95 | 1 |
| Maths | Charu | 90 | 3 |
| Science | Esha | 88 | 1 |
| Science | Farah | 88 | 1 |
| Science | Gopal | 88 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

RANK() gives race style positions.

</details>

<details><summary>Hint 2</summary>

Filter the ranked rows in an outer query.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

