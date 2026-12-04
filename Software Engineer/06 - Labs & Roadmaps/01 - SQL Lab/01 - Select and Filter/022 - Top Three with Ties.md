# Top Three with Ties

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #22

Source: https://algorithmxlr8.io/solve-sql/top-three-with-ties

## Task

The `Scores` table stores the score of every student.

Show the top 3 students by score. If the third place is tied, include every student tied with it. If there are fewer than 3 students, show all of them.

Return `name` and `score`, sorted by score from highest to lowest and then by name.

## Tables

**Scores**

| Column | Type |
|---|---|
| student_id (PK) | int |
| name | varchar |
| score | int |

## Example 1

**Input**

**Scores**

| student_id | name | score |
|---|---|---|
| 1 | Asha | 90 |
| 2 | Bilal | 85 |
| 3 | Charu | 85 |
| 4 | Dev | 80 |
| 5 | Esha | 85 |
| 6 | Farah | 70 |

**Expected output**

**Result**

| name | score |
|---|---|
| Asha | 90 |
| Bilal | 85 |
| Charu | 85 |
| Esha | 85 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LIMIT 3 alone cuts a tie in half.

</details>

<details><summary>Hint 2</summary>

Find the third highest score with OFFSET 2 and keep everyone at or above it.

</details>

<details><summary>Hint 3</summary>

When there is no third row, that subquery returns NULL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

