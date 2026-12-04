# Second Order Amount

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #180

Source: https://algorithmxlr8.io/solve-sql/second-order-amount

## Task

The `Orders` table stores each order with its date. A customer can place several orders on the same day.

For each customer, find the amount of their second order, ordering by date and then by order_id. Customers with only one order show NULL.

Return `customer_id` and `second_amount`, sorted by customer_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| order_date | date |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | customer_id | order_date | amount |
|---|---|---|---|
| 1 | 1 | 2024-01-05 | 500 |
| 2 | 1 | 2024-01-03 | 200 |
| 3 | 2 | 2024-01-04 | 300 |
| 4 | 1 | 2024-01-03 | 250 |
| 5 | 3 | 2024-02-01 | 90 |
| 6 | 3 | 2024-02-02 | 95 |

**Expected output**

**Result**

| customer_id | second_amount |
|---|---|
| 1 | 250 |
| 2 | NULL |
| 3 | 95 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Number each customer's orders.

</details>

<details><summary>Hint 2</summary>

Grouping per customer and picking the row numbered 2 keeps customers with one order as NULL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

