# Products That Were Ordered

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #70

Source: https://algorithmxlr8.io/solve-sql/products-that-were-ordered

## Task

The `Products` table lists products and the `OrderItems` table stores the products in each order.

List the products that appear in at least one order, each product once.

Return `name`, sorted alphabetically.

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
| qty | int |

## Example 1

**Input**

**Products**

| product_id | name |
|---|---|
| 1 | Pen |
| 2 | Ink |
| 3 | Pad |

**OrderItems**

| item_id | order_id | product_id | qty |
|---|---|---|---|
| 1 | 100 | 1 | 2 |
| 2 | 100 | 3 | 1 |
| 3 | 101 | 1 | 5 |

**Expected output**

**Result**

| name |
|---|
| Pad |
| Pen |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A join repeats a product once per order item.

</details>

<details><summary>Hint 2</summary>

DISTINCT keeps each product once.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

