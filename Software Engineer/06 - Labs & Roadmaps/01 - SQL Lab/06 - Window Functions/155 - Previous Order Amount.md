# Previous Order Amount

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #155

Source: https://algorithmxlr8.io/solve-sql/previous-order-amount

## Task

The `Orders` table stores orders with their date. A customer places at most one order per day.

For every order, show the amount of the same customer's previous order by date. A customer's first order shows NULL.

Return `order_id`, `amount` and `previous_amount`, sorted by order_id.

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
| 2 | 2 | 2024-01-06 | 300 |
| 3 | 1 | 2024-01-10 | 700 |
| 4 | 1 | 2024-01-08 | 200 |
| 5 | 2 | 2024-01-09 | 100 |

**Expected output**

**Result**

| order_id | amount | previous_amount |
|---|---|---|
| 1 | 500 | NULL |
| 2 | 300 | NULL |
| 3 | 700 | 200 |
| 4 | 200 | 500 |
| 5 | 100 | 300 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LAG(amount) looks one row back inside the window.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

