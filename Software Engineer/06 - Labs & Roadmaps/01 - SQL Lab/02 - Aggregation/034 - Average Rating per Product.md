# Average Rating per Product

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #34

Source: https://algorithmxlr8.io/solve-sql/average-product-rating

## Task

The `Reviews` table stores every rating a product received, from 1 to 5.

For each product, report its average rating rounded to 2 decimal places.

Return `product_id` and `avg_rating`, sorted by product_id.

## Tables

**Reviews**

| Column | Type |
|---|---|
| review_id (PK) | int |
| product_id | int |
| rating | int |

## Example 1

**Input**

**Reviews**

| review_id | product_id | rating |
|---|---|---|
| 1 | 10 | 5 |
| 2 | 10 | 4 |
| 3 | 20 | 3 |
| 4 | 10 | 4 |
| 5 | 20 | 4 |

**Expected output**

**Result**

| product_id | avg_rating |
|---|---|
| 10 | 4.33 |
| 20 | 3.5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

AVG works on each group.

</details>

<details><summary>Hint 2</summary>

Wrap it in ROUND(value, 2).

</details>

## Starter query

```sql
-- Write your SQLite query below
```

