# Class Leaderboard

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Problem #4

Source: https://algorithmxlr8.io/solve-sql/leaderboard-order

## Task

The `Students` table stores the score of every student in a test.

Write a query that returns `name` and `score` of every student, sorted by score from highest to lowest. Students with the same score are sorted by name in alphabetical order.

The row order matters for this problem.

## Tables

**Students**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| score | int |

## Example 1

**Input**

**Students**

| id | name | score |
|---|---|---|
| 1 | Tara | 88 |
| 2 | Dev | 92 |
| 3 | Aisha | 88 |
| 4 | Kunal | 75 |

**Expected output**

**Result**

| name | score |
|---|---|
| Dev | 92 |
| Aisha | 88 |
| Tara | 88 |
| Kunal | 75 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

ORDER BY can take more than one column.

</details>

<details><summary>Hint 2</summary>

Sort by score descending first and then by name ascending.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

