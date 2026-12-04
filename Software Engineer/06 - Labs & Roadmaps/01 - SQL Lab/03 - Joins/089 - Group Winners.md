# Group Winners

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #89

Source: https://algorithmxlr8.io/solve-sql/group-winners

## Task

Players in the same group play matches against each other. Each match row stores both players and the points each one scored.

A player's total is the sum of their points over all matches they played, as the first or the second player. Players who played no match have a total of 0. The winner of a group is the player with the highest total. If several players tie, the one with the smallest player_id wins.

Return `group_id` and `player_id` of each group's winner, sorted by group_id.

## Tables

**Players**

| Column | Type |
|---|---|
| player_id (PK) | int |
| group_id | int |

**Matches**

| Column | Type |
|---|---|
| match_id (PK) | int |
| first_player | int |
| second_player | int |
| first_score | int |
| second_score | int |

## Example 1

**Input**

**Players**

| player_id | group_id |
|---|---|
| 10 | 2 |
| 15 | 1 |
| 20 | 3 |
| 25 | 1 |
| 30 | 1 |
| 35 | 2 |
| 40 | 3 |
| 45 | 1 |
| 50 | 2 |

**Matches**

| match_id | first_player | second_player | first_score | second_score |
|---|---|---|---|---|
| 1 | 15 | 45 | 3 | 0 |
| 2 | 30 | 25 | 1 | 2 |
| 3 | 30 | 15 | 2 | 0 |
| 4 | 40 | 20 | 5 | 2 |
| 5 | 35 | 50 | 1 | 1 |

**Expected output**

**Result**

| group_id | player_id |
|---|---|
| 1 | 15 |
| 2 | 35 |
| 3 | 40 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Turn each match into two rows, one per player, with UNION ALL.

</details>

<details><summary>Hint 2</summary>

LEFT JOIN the scores to Players so players without matches get 0.

</details>

<details><summary>Hint 3</summary>

Keep the top total per group, then take the smallest id.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

