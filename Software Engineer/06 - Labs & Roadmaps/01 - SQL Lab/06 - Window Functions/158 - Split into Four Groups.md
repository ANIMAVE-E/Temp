# Split into Four Groups

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #158

Source: https://algorithmxlr8.io/solve-sql/split-into-four-groups

## Task

The `Students` table stores each student's marks.

Sort the students by marks from highest to lowest, breaking ties by student_id, and split them into 4 groups as evenly as possible. Group 1 has the top students. When the count does not divide evenly, the first groups get one extra student.

Return `name`, `marks` and `quartile`, sorted by quartile, then marks from highest to lowest and then student_id.

## Tables

**Students**

| Column | Type |
|---|---|
| student_id (PK) | int |
| name | varchar |
| marks | int |

## Example 1

**Input**

**Students**

| student_id | name | marks |
|---|---|---|
| 1 | Asha | 90 |
| 2 | Bilal | 85 |
| 3 | Charu | 85 |
| 4 | Dev | 70 |
| 5 | Esha | 60 |
| 6 | Farah | 95 |
| 7 | Gopal | 50 |
| 8 | Hema | 75 |
| 9 | Isha | 65 |

**Expected output**

**Result**

| name | marks | quartile |
|---|---|---|
| Farah | 95 | 1 |
| Asha | 90 | 1 |
| Bilal | 85 | 1 |
| Charu | 85 | 2 |
| Hema | 75 | 2 |
| Dev | 70 | 3 |
| Isha | 65 | 3 |
| Esha | 60 | 4 |
| Gopal | 50 | 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

NTILE(4) splits ordered rows into 4 buckets.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

