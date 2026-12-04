# Third Highest Price

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #104

Source: https://algorithmxlr8.io/solve-sql/third-highest-price

## Task

The `Products` table stores the price of every product. Several products can share a price.

Find the third highest distinct price. If there are fewer than three distinct prices, return NULL.

Return a single column `third_highest_price`.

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
| 1 | Watch | 500 |
| 2 | Bag | 300 |
| 3 | Shoes | 500 |
| 4 | Belt | 200 |
| 5 | Cap | 100 |

**Expected output**

**Result**

| third_highest_price |
|---|
| 200 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

DISTINCT, ORDER BY and OFFSET 2 pick the third value.

</details>

<details><summary>Hint 2</summary>

Wrap it in an outer SELECT so an empty result becomes NULL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

