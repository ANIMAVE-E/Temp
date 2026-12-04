# Long Hindi Movies

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Full Access · Problem #10

Source: https://algorithmxlr8.io/solve-sql/long-hindi-movies

## Task

The `Movies` table stores the length in minutes and the language of each movie.

Find the Hindi movies that are longer than 120 minutes.

Return `title` and `minutes`, sorted by minutes from longest to shortest and then by title.

## Tables

**Movies**

| Column | Type |
|---|---|
| movie_id (PK) | int |
| title | varchar |
| minutes | int |
| language | varchar |

## Example 1

**Input**

**Movies**

| movie_id | title | minutes | language |
|---|---|---|---|
| 1 | Lagaan | 224 | Hindi |
| 2 | Andhadhun | 139 | Hindi |
| 3 | Kantara | 150 | Kannada |
| 4 | Queen | 146 | Hindi |
| 5 | Stree | 120 | Hindi |

**Expected output**

**Result**

| title | minutes |
|---|---|
| Lagaan | 224 |
| Queen | 146 |
| Andhadhun | 139 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Combine the two conditions with AND.

</details>

<details><summary>Hint 2</summary>

Sort by two columns, the first one descending.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

