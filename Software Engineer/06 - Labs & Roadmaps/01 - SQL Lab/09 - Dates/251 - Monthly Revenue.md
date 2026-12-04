# Monthly Revenue

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #251

Source: https://algorithmxlr8.io/solve-sql/monthly-revenue

## Task

The `Orders` table stores each order with its date in the format `YYYY-MM-DD` and its amount.

Report the total revenue for every month that has at least one order.

Return `month` in the format `YYYY-MM` and `revenue`, sorted by month.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| order_date | date |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | order_date | amount |
|---|---|---|
| 1 | 2024-01-05 | 300 |
| 2 | 2024-01-20 | 200 |
| 3 | 2024-02-11 | 700 |
| 4 | 2024-03-01 | 100 |
| 5 | 2024-03-31 | 50 |

**Expected output**

**Result**

| month | revenue |
|---|---|
| 2024-01 | 500 |
| 2024-02 | 700 |
| 2024-03 | 150 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

In SQLite, strftime('%Y-%m', order_date) gives the month part.

</details>

<details><summary>Hint 2</summary>

SUBSTR(order_date, 1, 7) works too.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

