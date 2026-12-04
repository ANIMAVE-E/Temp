# Report Card

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #291

Source: https://algorithmxlr8.io/solve-sql/report-card-grades

## Task

Every student takes Maths, Science and English. The `Marks` table stores the marks. A NULL mark means the student was absent, and a missing row also means absent. Absent counts as 0 marks.

For each student report:

- `total`: the sum of the three marks
- `result`: `Pass` when every subject has at least 35 marks, otherwise `Fail`
- `grade`: `F` for students who failed, otherwise `A` when total is 240 or more, `B` when total is 180 or more, and `C` for everyone else

Return `name`, `total`, `result` and `grade`, sorted by total from highest to lowest and then by name.

## Tables

**Students**

| Column | Type |
|---|---|
| student_id (PK) | int |
| name | varchar |

**Marks**

| Column | Type |
|---|---|
| student_id (PK) | int |
| subject (PK) | varchar |
| marks | int |

- marks can be NULL.

## Example 1

**Input**

**Students**

| student_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |
| 4 | Dev |

**Marks**

| student_id | subject | marks |
|---|---|---|
| 1 | Maths | 90 |
| 1 | Science | 85 |
| 1 | English | 80 |
| 2 | Maths | 60 |
| 2 | Science | 70 |
| 2 | English | 55 |
| 3 | Maths | 95 |
| 3 | Science | NULL |
| 3 | English | 90 |
| 4 | Maths | 40 |
| 4 | Science | 35 |

**Expected output**

**Result**

| name | total | result | grade |
|---|---|---|---|
| Asha | 255 | Pass | A |
| Bilal | 185 | Pass | B |
| Charu | 185 | Fail | F |
| Dev | 75 | Fail | F |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LEFT JOIN keeps students with no marks at all.

</details>

<details><summary>Hint 2</summary>

Count the subjects with 35 or more marks. Pass needs that count to be 3.

</details>

<details><summary>Hint 3</summary>

Check for a failure before checking the grade cut offs.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

