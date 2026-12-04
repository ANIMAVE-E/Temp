# Sold in Both Stores

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #182

Source: https://algorithmxlr8.io/solve-sql/products-in-both-stores

## Task

The `StoreA` and `StoreB` tables list the products each store sells. A product name can repeat.

Find the products that are sold in both stores, listing each one once.

Return `product_name`. The rows can be in any order.

## Tables

**StoreA**

| Column | Type |
|---|---|
| product_name | varchar |

- This table has no primary key.

**StoreB**

| Column | Type |
|---|---|
| product_name | varchar |

- This table has no primary key.

## Example 1

**Input**

**StoreA**

| product_name |
|---|
| Pen |
| Ink |
| Pad |

**StoreB**

| product_name |
|---|
| Ink |
| Clip |
| Pen |

**Expected output**

**Result**

| product_name |
|---|
| Ink |
| Pen |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

INTERSECT keeps the rows that appear in both results.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

