# RFM Customer Segments

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #298

Source: https://algorithmxlr8.io/solve-sql/rfm-customer-segments

## Task

Score every customer on 2024-12-31 from their orders:

- Recency `r`: 3 when the last order was at most 30 days before, 2 when at most 90 days before, 1 otherwise
- Frequency `f`: 3 for 5 or more orders, 2 for 2 to 4 orders, 1 for one order
- Monetary `m`: 3 when the total is at least 10000, 2 when at least 3000, 1 otherwise

Then pick a segment, checking the rules in this order: `Champion` when all three scores are 3, `Loyal` when f is 3, `At risk` when r is 1 and either f or m is at least 2, `New` when f is 1 and r is 3, and `Regular` otherwise.

Return `customer_id`, `r`, `f`, `m` and `segment`, sorted by customer_id.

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
| 1 | 1 | 2024-10-01 | 2000 |
| 2 | 1 | 2024-11-01 | 2000 |
| 3 | 1 | 2024-11-15 | 3000 |
| 4 | 1 | 2024-12-01 | 2500 |
| 5 | 1 | 2024-12-20 | 2500 |
| 6 | 2 | 2024-01-01 | 200 |
| 7 | 2 | 2024-02-01 | 200 |
| 8 | 2 | 2024-03-01 | 200 |
| 9 | 2 | 2024-04-01 | 200 |
| 10 | 2 | 2024-05-01 | 200 |
| 11 | 2 | 2024-06-01 | 200 |
| 12 | 3 | 2024-02-01 | 2000 |
| 13 | 3 | 2024-03-10 | 3000 |
| 14 | 4 | 2024-12-25 | 500 |
| 15 | 5 | 2024-09-01 | 500 |
| 16 | 5 | 2024-10-10 | 700 |
| 17 | 5 | 2024-11-15 | 800 |
| 18 | 6 | 2024-01-05 | 20000 |

**Expected output**

**Result**

| customer_id | r | f | m | segment |
|---|---|---|---|---|
| 1 | 3 | 3 | 3 | Champion |
| 2 | 1 | 3 | 1 | Loyal |
| 3 | 1 | 2 | 2 | At risk |
| 4 | 3 | 1 | 1 | New |
| 5 | 2 | 2 | 1 | Regular |
| 6 | 1 | 1 | 3 | At risk |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Compute the three scores per customer in a CTE.

</details>

<details><summary>Hint 2</summary>

julianday('2024-12-31') - julianday(MAX(order_date)) is the number of days since the last order.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

