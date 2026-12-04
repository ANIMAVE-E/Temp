# Products Never Ordered

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #111

Source: https://algorithmxlr8.io/solve-sql/products-never-ordered

## Task

The `Products` table lists every product. Each row of `OrderItems` is one item in an order. Custom items have a NULL `product_id`.

Find the products that were never ordered.

Return `name`. The rows can be in any order.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |

**OrderItems**

| Column | Type |
|---|---|
| item_id (PK) | int |
| order_id | int |
| product_id | int |

- product_id is NULL for custom items.

## Example 1

**Input**

**Products**

| product_id | name |
|---|---|
| 1 | Pen |
| 2 | Ink |
| 3 | Pad |
| 4 | Clip |

**OrderItems**

| item_id | order_id | product_id |
|---|---|---|
| 1 | 100 | 1 |
| 2 | 100 | NULL |
| 3 | 101 | 3 |

**Expected output**

**Result**

| name |
|---|
| Ink |
| Clip |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

`x NOT IN (list)` is never true when the list contains a NULL.

</details>

<details><summary>Hint 2</summary>

NOT EXISTS does not have that problem.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

