# Price on the Order Date

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #78

Source: https://algorithmxlr8.io/solve-sql/price-on-the-order-date

## Task

A product's price changes over time. Each row of `Prices` is valid from start_date to end_date, both included, and the periods of one product never overlap. Every order falls inside exactly one period.

Report each order with the price that was valid on its order date and the order total, which is quantity times price.

Return `order_id`, `price` and `total`, sorted by order_id.

## Tables

**Prices**

| Column | Type |
|---|---|
| product_id (PK) | int |
| start_date (PK) | date |
| end_date | date |
| price | int |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| product_id | int |
| order_date | date |
| qty | int |

## Example 1

**Input**

**Prices**

| product_id | start_date | end_date | price |
|---|---|---|---|
| 1 | 2024-01-01 | 2024-01-31 | 100 |
| 1 | 2024-02-01 | 2024-12-31 | 120 |
| 2 | 2024-01-01 | 2024-12-31 | 50 |

**Orders**

| order_id | product_id | order_date | qty |
|---|---|---|---|
| 1 | 1 | 2024-01-31 | 2 |
| 2 | 1 | 2024-02-01 | 1 |
| 3 | 2 | 2024-06-15 | 3 |

**Expected output**

**Result**

| order_id | price | total |
|---|---|---|
| 1 | 100 | 200 |
| 2 | 120 | 120 |
| 3 | 50 | 150 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Match on the product and on the date range in the same ON clause.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

