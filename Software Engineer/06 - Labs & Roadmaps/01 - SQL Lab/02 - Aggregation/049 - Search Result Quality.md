# Search Result Quality

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #49

Source: https://algorithmxlr8.io/solve-sql/search-result-quality

## Task

The `Queries` table stores search results. `position` is where the result appeared (1 is the top) and `rating` goes from 1 to 5.

The quality of a query is the average of rating divided by position over all its results. A result is poor when its rating is below 3.

For each query, report the quality and the percentage of poor results, both rounded to 2 decimal places. Return `query_name`, `quality` and `poor_query_percentage`. The rows can be in any order.

## Tables

**Queries**

| Column | Type |
|---|---|
| query_name | varchar |
| result | varchar |
| position | int |
| rating | int |

- This table has no primary key.

## Example 1

**Input**

**Queries**

| query_name | result | position | rating |
|---|---|---|---|
| biryani | Paradise | 1 | 5 |
| biryani | Behrouz | 2 | 5 |
| biryani | Random Cafe | 200 | 1 |
| laptop | Store A | 5 | 2 |
| laptop | Store B | 3 | 3 |
| laptop | Store C | 7 | 4 |

**Expected output**

**Result**

| query_name | quality | poor_query_percentage |
|---|---|---|
| biryani | 2.5 | 33.33 |
| laptop | 0.66 | 33.33 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Multiply by 1.0 before dividing so SQLite keeps decimals.

</details>

<details><summary>Hint 2</summary>

Count poor results with SUM(CASE ...).

</details>

## Starter query

```sql
-- Write your SQLite query below
```

