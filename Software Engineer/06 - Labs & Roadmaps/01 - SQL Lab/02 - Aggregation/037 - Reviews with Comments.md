# Reviews with Comments

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #37

Source: https://algorithmxlr8.io/solve-sql/reviews-with-comments

## Task

The `Reviews` table stores product reviews. A NULL comment means the reviewer only gave a rating.

For each product, report how many reviews it has and how many of them include a comment.

Return `product_id`, `total_reviews` and `with_comment`, sorted by product_id.

## Tables

**Reviews**

| Column | Type |
|---|---|
| review_id (PK) | int |
| product_id | int |
| rating | int |
| comment | varchar |

- comment can be NULL.

## Example 1

**Input**

**Reviews**

| review_id | product_id | rating | comment |
|---|---|---|---|
| 1 | 10 | 5 | Great |
| 2 | 10 | 4 | NULL |
| 3 | 20 | 3 | NULL |
| 4 | 10 | 2 | Broke soon |
| 5 | 30 | 5 | Nice |

**Expected output**

**Result**

| product_id | total_reviews | with_comment |
|---|---|---|
| 10 | 3 | 2 |
| 20 | 1 | 0 |
| 30 | 1 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

COUNT(*) counts rows and COUNT(column) skips NULL values.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

