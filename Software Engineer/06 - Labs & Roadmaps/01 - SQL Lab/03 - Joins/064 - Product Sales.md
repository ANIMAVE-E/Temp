# Product Sales

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #64

Source: https://algorithmxlr8.io/solve-sql/product-sales-report

## Task

The `Sales` table stores every sale with the product, the year, the quantity and the unit price. The `Product` table stores the name of each product.

For every sale, report the product name, the year and the unit price.

Return `product_name`, `year` and `price`. The rows can be in any order.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| product_id | int |
| year | int |
| quantity | int |
| price | int |

**Product**

| Column | Type |
|---|---|
| product_id (PK) | int |
| product_name | varchar |

## Example 1

**Input**

**Sales**

| sale_id | product_id | year | quantity | price |
|---|---|---|---|---|
| 1 | 100 | 2023 | 10 | 500 |
| 2 | 100 | 2024 | 12 | 450 |
| 3 | 200 | 2024 | 15 | 900 |

**Product**

| product_id | product_name |
|---|---|
| 100 | Keyboard |
| 200 | Monitor |
| 300 | Webcam |

**Expected output**

**Result**

| product_name | year | price |
|---|---|---|
| Keyboard | 2023 | 500 |
| Keyboard | 2024 | 450 |
| Monitor | 2024 | 900 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Join Sales and Product on product_id.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

