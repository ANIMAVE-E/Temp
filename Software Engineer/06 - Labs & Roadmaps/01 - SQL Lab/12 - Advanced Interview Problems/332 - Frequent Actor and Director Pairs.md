# Frequent Actor and Director Pairs

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #332

Source: https://algorithmxlr8.io/solve-sql/frequent-actor-director-pairs

## Task

Each row of `ActorDirector` is one film an actor made with a director.

Find every actor and director pair that worked together at least 3 times.

Return `actor_id` and `director_id`, sorted by actor_id and then director_id.

## Tables

**ActorDirector**

| Column | Type |
|---|---|
| film_id (PK) | int |
| actor_id | int |
| director_id | int |

## Example 1

**Input**

**ActorDirector**

| film_id | actor_id | director_id |
|---|---|---|
| 1 | 1 | 1 |
| 2 | 1 | 1 |
| 3 | 1 | 1 |
| 4 | 1 | 2 |
| 5 | 1 | 2 |
| 6 | 2 | 1 |
| 7 | 2 | 1 |
| 8 | 2 | 1 |
| 9 | 2 | 1 |

**Expected output**

**Result**

| actor_id | director_id |
|---|---|
| 1 | 1 |
| 2 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Group by both columns to count each pair.

</details>

<details><summary>Hint 2</summary>

HAVING filters the groups.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

