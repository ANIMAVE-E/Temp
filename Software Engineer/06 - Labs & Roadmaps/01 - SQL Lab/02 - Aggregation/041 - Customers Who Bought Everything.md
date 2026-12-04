# Customers Who Bought Everything

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #41

Source: https://algorithmxlr8.io/solve-sql/customers-who-bought-all-products

## Task

Each row of `Customer` means a customer bought a product. The same purchase can appear more than once. The `Product` table lists every product.

Find the customers who bought every product in the `Product` table.

Return `customer_id`. The rows can be in any order.

## Tables

**Customer**

| Column | Type |
|---|---|
| customer_id | int |
| product_key | int |

- This table has no primary key and can contain duplicate rows.

**Product**

| Column | Type |
|---|---|
| product_key (PK) | int |

## Example 1

**Input**

**Customer**

| customer_id | product_key |
|---|---|
| 1 | 5 |
| 2 | 6 |
| 3 | 5 |
| 3 | 6 |
| 1 | 6 |

**Product**

| product_key |
|---|
| 5 |
| 6 |

**Expected output**

**Result**

| customer_id |
|---|
| 1 |
| 3 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Count the different products each customer bought.

</details>

<details><summary>Hint 2</summary>

Compare that count with the number of rows in Product.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

