# Top Rater and Top Movie

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #345

Source: https://algorithmxlr8.io/solve-sql/top-rater-and-top-movie

## Task

Return two rows in one column named `results`:

- the name of the user who rated the most movies. On a tie, take the alphabetically smaller name.
- the title of the movie with the highest average rating in February 2024. On a tie, take the alphabetically smaller title.

## Tables

**Movies**

| Column | Type |
|---|---|
| movie_id (PK) | int |
| title | varchar |

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| name | varchar |

**MovieRating**

| Column | Type |
|---|---|
| movie_id (PK) | int |
| user_id (PK) | int |
| rating | int |
| created_at | date |

## Example 1

**Input**

**Movies**

| movie_id | title |
|---|---|
| 1 | Lagaan |
| 2 | Swades |
| 3 | Dangal |

**Users**

| user_id | name |
|---|---|
| 1 | Dev |
| 2 | Asha |
| 3 | Charu |
| 4 | Bilal |

**MovieRating**

| movie_id | user_id | rating | created_at |
|---|---|---|---|
| 1 | 1 | 3 | 2024-01-12 |
| 1 | 2 | 4 | 2024-02-11 |
| 1 | 3 | 2 | 2024-02-12 |
| 1 | 4 | 1 | 2024-01-01 |
| 2 | 1 | 5 | 2024-02-17 |
| 2 | 2 | 2 | 2024-02-01 |
| 2 | 3 | 2 | 2024-03-01 |
| 3 | 1 | 3 | 2024-02-22 |
| 3 | 2 | 4 | 2024-02-25 |

**Expected output**

**Result**

| results |
|---|
| Asha |
| Dangal |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Solve each part with ORDER BY ... LIMIT 1 in its own subquery.

</details>

<details><summary>Hint 2</summary>

Use UNION ALL, because a user's name can be the same as a movie title.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

