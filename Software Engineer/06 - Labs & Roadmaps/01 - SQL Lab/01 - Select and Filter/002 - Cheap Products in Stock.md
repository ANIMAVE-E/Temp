# Cheap Products in Stock

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Problem #2

Source: https://algorithmxlr8.io/solve-sql/budget-products-in-stock

## Task

The `Products` table lists every product in a store. `in_stock` is 1 when the product is available and 0 when it is not.

Write a query to find the products that are in stock and cost less than 500.

Return `product_id` and `name`. The rows can be in any order.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |
| in_stock | int |

- in_stock is either 0 or 1.

## Example 1

**Input**

**Products**

| product_id | name | price | in_stock |
|---|---|---|---|
| 1 | Notebook | 120 | 1 |
| 2 | Headphones | 1500 | 1 |
| 3 | Pen | 20 | 0 |
| 4 | Water Bottle | 350 | 1 |
| 5 | Desk Lamp | 499 | 0 |

**Expected output**

**Result**

| product_id | name |
|---|---|
| 1 | Notebook |
| 4 | Water Bottle |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Both conditions must be true, so join them with AND.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

