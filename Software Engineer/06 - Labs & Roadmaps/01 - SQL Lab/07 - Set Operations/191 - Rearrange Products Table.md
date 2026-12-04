# Rearrange Products Table

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #191

Source: https://algorithmxlr8.io/solve-sql/rearrange-products-table

## Task

Each row of `Products` stores a product's price in three stores. NULL means the store does not sell the product.

Rearrange the table so that every row is one product in one store. Skip the stores that do not sell the product. `store` is `store1`, `store2` or `store3`.

Return `product_id`, `store` and `price`. The rows can be in any order.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| store1 | int |
| store2 | int |
| store3 | int |

- store1, store2 and store3 can be NULL.

## Example 1

**Input**

**Products**

| product_id | store1 | store2 | store3 |
|---|---|---|---|
| 0 | 95 | 100 | 105 |
| 1 | 70 | NULL | 80 |

**Expected output**

**Result**

| product_id | store | price |
|---|---|---|
| 0 | store1 | 95 |
| 1 | store1 | 70 |
| 0 | store2 | 100 |
| 0 | store3 | 105 |
| 1 | store3 | 80 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Write one SELECT per store column.

</details>

<details><summary>Hint 2</summary>

Stack them with UNION ALL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

