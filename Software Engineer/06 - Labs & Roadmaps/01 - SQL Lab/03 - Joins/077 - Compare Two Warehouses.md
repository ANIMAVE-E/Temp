# Compare Two Warehouses

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #77

Source: https://algorithmxlr8.io/solve-sql/compare-two-warehouses

## Task

`WarehouseA` and `WarehouseB` store the stock of products in two warehouses.

Report every product found in either warehouse with its quantity in each one. A product missing from a warehouse has 0 there.

Return `product`, `qty_a` and `qty_b`, sorted by product.

## Tables

**WarehouseA**

| Column | Type |
|---|---|
| product (PK) | varchar |
| qty | int |

**WarehouseB**

| Column | Type |
|---|---|
| product (PK) | varchar |
| qty | int |

## Example 1

**Input**

**WarehouseA**

| product | qty |
|---|---|
| Rice | 50 |
| Sugar | 20 |
| Tea | 5 |

**WarehouseB**

| product | qty |
|---|---|
| Rice | 30 |
| Salt | 40 |
| Tea | 0 |

**Expected output**

**Result**

| product | qty_a | qty_b |
|---|---|---|
| Rice | 50 | 30 |
| Salt | 0 | 40 |
| Sugar | 20 | 0 |
| Tea | 5 | 0 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

FULL OUTER JOIN keeps rows from both sides. SQLite supports it.

</details>

<details><summary>Hint 2</summary>

The product name can come from either side.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

