# Customer Lifetime in Days

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #259

Source: https://algorithmxlr8.io/solve-sql/customer-lifetime-in-days

## Task

The `Orders` table stores the date of each order.

For every customer, report the number of days between their first and their last order. A customer with only one order day has 0.

Return `customer_id` and `lifetime_days`, sorted by customer_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| order_date | date |

## Example 1

**Input**

**Orders**

| order_id | customer_id | order_date |
|---|---|---|
| 1 | 1 | 2024-01-01 |
| 2 | 1 | 2024-03-01 |
| 3 | 2 | 2024-02-10 |
| 4 | 1 | 2024-02-01 |
| 5 | 3 | 2023-12-31 |
| 6 | 3 | 2024-01-01 |

**Expected output**

**Result**

| customer_id | lifetime_days |
|---|---|
| 1 | 60 |
| 2 | 0 |
| 3 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

MIN and MAX give the first and last order dates of each customer.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

