# Cheapest Products

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #93

Source: https://algorithmxlr8.io/solve-sql/cheapest-products

## Task

The `Products` table stores the price of every product.

Find the products with the lowest price. Report all of them when several share it.

Return `name` and `price`, sorted by name.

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
| 1 | Pen | 10 |
| 2 | Eraser | 5 |
| 3 | Ruler | 5 |
| 4 | Bag | 500 |

**Expected output**

**Result**

| name | price |
|---|---|
| Eraser | 5 |
| Ruler | 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A subquery can return the lowest price as a single value.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

