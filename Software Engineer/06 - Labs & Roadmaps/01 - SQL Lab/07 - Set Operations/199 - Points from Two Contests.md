# Points from Two Contests

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #199

Source: https://algorithmxlr8.io/solve-sql/points-from-two-contests

## Task

`ContestA` and `ContestB` store the points each user scored in two contests. A user appears at most once per contest.

Add up each user's points from both contests. A user who played only one contest keeps those points.

Return `user_name` and `total_points`, sorted by total_points from highest to lowest and then by user_name.

## Tables

**ContestA**

| Column | Type |
|---|---|
| user_name (PK) | varchar |
| points | int |

**ContestB**

| Column | Type |
|---|---|
| user_name (PK) | varchar |
| points | int |

## Example 1

**Input**

**ContestA**

| user_name | points |
|---|---|
| asha | 50 |
| bilal | 70 |
| charu | 40 |

**ContestB**

| user_name | points |
|---|---|
| asha | 50 |
| dev | 90 |
| charu | 10 |

**Expected output**

**Result**

| user_name | total_points |
|---|---|
| asha | 100 |
| dev | 90 |
| bilal | 70 |
| charu | 50 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

UNION would merge two identical rows, for example the same user with the same points in both contests.

</details>

<details><summary>Hint 2</summary>

Use UNION ALL, then group by user.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

