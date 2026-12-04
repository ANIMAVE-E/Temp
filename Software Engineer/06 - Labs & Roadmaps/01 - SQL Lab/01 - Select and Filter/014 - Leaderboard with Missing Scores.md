# Leaderboard with Missing Scores

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #14

Source: https://algorithmxlr8.io/solve-sql/leaderboard-with-missing-scores

## Task

The `Players` table stores each player's score. Players who have not played yet have a NULL score.

Show every player sorted by score from highest to lowest. Players without a score come last. Players with the same score, including the ones without a score, are sorted by name.

Return `name` and `score` in that order.

## Tables

**Players**

| Column | Type |
|---|---|
| player_id (PK) | int |
| name | varchar |
| score | int |

- score can be NULL.

## Example 1

**Input**

**Players**

| player_id | name | score |
|---|---|---|
| 1 | Tara | 80 |
| 2 | Dev | NULL |
| 3 | Aisha | 95 |
| 4 | Bhanu | NULL |
| 5 | Kunal | 80 |

**Expected output**

**Result**

| name | score |
|---|---|
| Aisha | 95 |
| Kunal | 80 |
| Tara | 80 |
| Bhanu | NULL |
| Dev | NULL |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

`score IS NULL` is 0 or 1, so sorting by it puts NULL scores last.

</details>

<details><summary>Hint 2</summary>

SQLite also supports NULLS LAST.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

