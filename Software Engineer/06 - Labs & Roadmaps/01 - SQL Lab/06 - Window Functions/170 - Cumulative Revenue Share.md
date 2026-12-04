# Cumulative Revenue Share

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #170

Source: https://algorithmxlr8.io/solve-sql/cumulative-revenue-share

## Task

The `Products` table stores the revenue of every product.

Sort the products by revenue from highest to lowest, breaking ties by name. For each product, show the running share of total revenue up to and including it, in percent, rounded to 2 decimal places.

Return `name`, `revenue` and `cumulative_pct` in that order.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| revenue | int |

## Example 1

**Input**

**Products**

| product_id | name | revenue |
|---|---|---|
| 1 | Rice | 500 |
| 2 | Oil | 300 |
| 3 | Salt | 100 |
| 4 | Tea | 100 |

**Expected output**

**Result**

| name | revenue | cumulative_pct |
|---|---|---|
| Rice | 500 | 50 |
| Oil | 300 | 80 |
| Salt | 100 | 90 |
| Tea | 100 | 100 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A running SUM over the sorted rows gives the cumulative revenue.

</details>

<details><summary>Hint 2</summary>

SUM(revenue) OVER () gives the grand total on every row.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

