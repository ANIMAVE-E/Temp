# First Product Each Customer Bought

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #160

Source: https://algorithmxlr8.io/solve-sql/first-product-each-customer-bought

## Task

The `Orders` table stores each order's date and product. A customer can place several orders on the same day.

For each customer, find the product of their first order: the one with the earliest date, and the smallest order_id on that date.

Return `customer_id` and `first_product`, sorted by customer_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| order_date | date |
| product | varchar |

## Example 1

**Input**

**Orders**

| order_id | customer_id | order_date | product |
|---|---|---|---|
| 1 | 1 | 2024-01-05 | Pen |
| 2 | 1 | 2024-01-03 | Ink |
| 3 | 2 | 2024-01-04 | Bag |
| 4 | 2 | 2024-01-04 | Cap |
| 5 | 1 | 2024-01-03 | Pad |

**Expected output**

**Result**

| customer_id | first_product |
|---|---|
| 1 | Ink |
| 2 | Bag |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

FIRST_VALUE gives the value from the first row of the window.

</details>

<details><summary>Hint 2</summary>

Every row of a customer gets the same answer, so remove duplicates.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

