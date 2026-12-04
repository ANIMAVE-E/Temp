# Immediate First Orders

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #55

Source: https://algorithmxlr8.io/solve-sql/immediate-first-orders

## Task

The `Delivery` table stores food orders. An order is immediate when the customer's preferred delivery date is the same as the order date. The first order of a customer is the one with the earliest order date, and every customer has exactly one first order.

Find the percentage of customers whose first order was immediate, rounded to 2 decimal places.

Return a single column `immediate_percentage`.

## Tables

**Delivery**

| Column | Type |
|---|---|
| delivery_id (PK) | int |
| customer_id | int |
| order_date | date |
| customer_pref_delivery_date | date |

## Example 1

**Input**

**Delivery**

| delivery_id | customer_id | order_date | customer_pref_delivery_date |
|---|---|---|---|
| 1 | 1 | 2024-08-01 | 2024-08-02 |
| 2 | 2 | 2024-08-02 | 2024-08-02 |
| 3 | 1 | 2024-08-11 | 2024-08-12 |
| 4 | 3 | 2024-08-24 | 2024-08-24 |
| 5 | 3 | 2024-08-21 | 2024-08-22 |
| 6 | 2 | 2024-08-11 | 2024-08-13 |
| 7 | 4 | 2024-08-09 | 2024-08-09 |

**Expected output**

**Result**

| immediate_percentage |
|---|
| 50 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Keep only each customer's first order.

</details>

<details><summary>Hint 2</summary>

Then count how many of those are immediate.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

