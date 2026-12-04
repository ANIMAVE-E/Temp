# Third Page of Products

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #11

Source: https://algorithmxlr8.io/solve-sql/third-page-of-products

## Task

A store lists its products sorted by price from highest to lowest. Products with the same price are sorted by product_id from lowest to highest. Each page shows 2 products.

Return `product_id`, `name` and `price` of the products on page 3, in the same order as the listing. If page 3 is empty, return no rows.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |

## Example 1

**Input**

**Products**

| product_id | name | price |
|---|---|---|
| 1 | Mouse | 500 |
| 2 | Keyboard | 1500 |
| 3 | Monitor | 9000 |
| 4 | Cable | 200 |
| 5 | Webcam | 1500 |
| 6 | Stand | 800 |
| 7 | Hub | 800 |

**Expected output**

**Result**

| product_id | name | price |
|---|---|---|
| 7 | Hub | 800 |
| 1 | Mouse | 500 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Sort first, then skip the rows of pages 1 and 2.

</details>

<details><summary>Hint 2</summary>

LIMIT 2 OFFSET 4 skips 4 rows and keeps the next 2.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

