# Latest Order per Customer

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #103

Source: https://algorithmxlr8.io/solve-sql/latest-order-per-customer

## Task

The `Orders` table stores each order with the customer and the order date. A customer places at most one order per day.

For each customer, find their most recent order.

Return `customer_id`, `order_id` and `order_date`. The rows can be in any order.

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
| 1 | 1 | 2024-01-10 | 250 |
| 2 | 2 | 2024-01-11 | 400 |
| 3 | 1 | 2024-02-01 | 150 |
| 4 | 3 | 2024-01-15 | 90 |
| 5 | 2 | 2024-01-09 | 600 |

**Expected output**

**Result**

| customer_id | order_id | order_date |
|---|---|---|
| 2 | 2 | 2024-01-11 |
| 1 | 3 | 2024-02-01 |
| 3 | 4 | 2024-01-15 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Find the latest date per customer first.

</details>

<details><summary>Hint 2</summary>

Keep the order whose date equals that latest date.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

