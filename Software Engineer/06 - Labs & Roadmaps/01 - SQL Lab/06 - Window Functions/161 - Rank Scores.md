# Rank Scores

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #161

Source: https://algorithmxlr8.io/solve-sql/rank-scores

## Task

The `Scores` table stores the score of every game.

Rank the scores from highest to lowest. Equal scores share the same rank, and the next rank is the next consecutive number with no gaps.

Return `score` and `rank`, sorted by score from highest to lowest.

## Tables

**Scores**

| Column | Type |
|---|---|
| id (PK) | int |
| score | decimal |

## Example 1

**Input**

**Scores**

| id | score |
|---|---|
| 1 | 3.5 |
| 2 | 3.65 |
| 3 | 4 |
| 4 | 3.85 |
| 5 | 4 |
| 6 | 3.65 |

**Expected output**

**Result**

| score | rank |
|---|---|
| 4 | 1 |
| 4 | 1 |
| 3.85 | 2 |
| 3.65 | 3 |
| 3.65 | 3 |
| 3.5 | 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

RANK leaves gaps after ties and DENSE_RANK does not.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

