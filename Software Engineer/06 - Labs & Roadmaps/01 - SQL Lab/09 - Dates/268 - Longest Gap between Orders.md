# Longest Gap between Orders

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #268

Source: https://algorithmxlr8.io/solve-sql/longest-gap-between-orders

## Task

The `Orders` table stores the date of each order. A customer can order more than once on the same day.

For each customer with at least two orders, find the longest gap in days between two consecutive orders.

Return `customer_id` and `longest_gap`, sorted by customer_id.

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
| 2 | 1 | 2024-01-10 |
| 3 | 1 | 2024-03-01 |
| 4 | 2 | 2024-02-01 |
| 5 | 3 | 2024-01-05 |
| 6 | 3 | 2024-01-05 |
| 7 | 3 | 2024-01-08 |

**Expected output**

**Result**

| customer_id | longest_gap |
|---|---|
| 1 | 51 |
| 3 | 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LAG gives each customer's previous order date.

</details>

<details><summary>Hint 2</summary>

The first order has no previous one, so its gap is NULL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

