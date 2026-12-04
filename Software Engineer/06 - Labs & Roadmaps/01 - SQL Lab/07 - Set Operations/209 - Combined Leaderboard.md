# Combined Leaderboard

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #209

Source: https://algorithmxlr8.io/solve-sql/combined-leaderboard

## Task

`RoundOne` and `RoundTwo` store the scores of a quiz with two rounds. A player appears at most once per round and can skip a round.

A player's best score is the higher of their round scores, or the only one they have. Rank the players by best score, highest first. Equal scores share a position and the next position does not skip.

Return `player`, `best_score` and `position`, sorted by position and then by player.

## Tables

**RoundOne**

| Column | Type |
|---|---|
| player (PK) | varchar |
| score | int |

**RoundTwo**

| Column | Type |
|---|---|
| player (PK) | varchar |
| score | int |

## Example 1

**Input**

**RoundOne**

| player | score |
|---|---|
| asha | 80 |
| bilal | 95 |
| charu | 70 |

**RoundTwo**

| player | score |
|---|---|
| asha | 95 |
| dev | 60 |
| charu | 75 |

**Expected output**

**Result**

| player | best_score | position |
|---|---|---|
| asha | 95 | 1 |
| bilal | 95 | 1 |
| charu | 75 | 2 |
| dev | 60 | 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Stack both rounds, then take each player's MAX score.

</details>

<details><summary>Hint 2</summary>

Rank the best scores with DENSE_RANK.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

