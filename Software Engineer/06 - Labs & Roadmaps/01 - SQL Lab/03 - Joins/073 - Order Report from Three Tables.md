# Order Report from Three Tables

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #73

Source: https://algorithmxlr8.io/solve-sql/order-report-three-tables

## Task

The `Orders` table stores the customer, the product and the quantity of each order. Names live in `Customers` and prices in `Products`.

For every order, report the customer name, the product name, the quantity and the order total, which is quantity times price.

Return `order_id`, `customer`, `product`, `qty` and `total`, sorted by order_id.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| product_id | int |
| qty | int |

## Example 1

**Input**

**Customers**

| customer_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |

**Products**

| product_id | name | price |
|---|---|---|
| 10 | Mouse | 500 |
| 11 | Cable | 150 |

**Orders**

| order_id | customer_id | product_id | qty |
|---|---|---|---|
| 1 | 2 | 11 | 4 |
| 2 | 1 | 11 | 1 |
| 3 | 1 | 10 | 2 |

**Expected output**

**Result**

| order_id | customer | product | qty | total |
|---|---|---|---|---|
| 1 | Bilal | Cable | 4 | 600 |
| 2 | Asha | Cable | 1 | 150 |
| 3 | Asha | Mouse | 2 | 1000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join Orders to both other tables.

</details>

<details><summary>Hint 2</summary>

Two tables have a name column, so alias them.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

