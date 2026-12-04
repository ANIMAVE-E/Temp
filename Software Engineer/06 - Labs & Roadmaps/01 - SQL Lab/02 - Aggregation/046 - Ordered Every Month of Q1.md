# Ordered Every Month of Q1

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #46

Source: https://algorithmxlr8.io/solve-sql/ordered-every-month-of-q1

## Task

The `Orders` table stores each order with its date in the format `YYYY-MM-DD`.

Find the customers who placed at least one order in each of January, February and March 2024.

Return `customer_id`, sorted from smallest to largest.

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
| 1 | 1 | 2024-01-05 |
| 2 | 1 | 2024-02-10 |
| 3 | 1 | 2024-03-01 |
| 4 | 2 | 2024-01-20 |
| 5 | 2 | 2024-03-15 |
| 6 | 3 | 2024-01-01 |
| 7 | 3 | 2024-02-02 |
| 8 | 3 | 2024-02-03 |
| 9 | 3 | 2024-03-31 |
| 10 | 4 | 2023-02-01 |
| 11 | 4 | 2024-01-01 |
| 12 | 4 | 2024-03-01 |

**Expected output**

**Result**

| customer_id |
|---|
| 1 |
| 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Keep only orders from the first quarter of 2024.

</details>

<details><summary>Hint 2</summary>

Count the different months per customer.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

