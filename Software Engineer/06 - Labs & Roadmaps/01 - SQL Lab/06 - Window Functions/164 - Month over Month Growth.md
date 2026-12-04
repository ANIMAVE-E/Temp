# Month over Month Growth

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #164

Source: https://algorithmxlr8.io/solve-sql/month-over-month-growth

## Task

The `MonthlySales` table stores the revenue of every month. Revenue is never 0.

For each month, report the growth in revenue compared with the previous month as a percentage rounded to 2 decimal places. The first month has no previous month, so its growth is NULL.

Return `month`, `revenue` and `growth_pct`, sorted by month.

## Tables

**MonthlySales**

| Column | Type |
|---|---|
| month (PK) | varchar |
| revenue | int |

- month is in the format YYYY-MM.

## Example 1

**Input**

**MonthlySales**

| month | revenue |
|---|---|
| 2024-01 | 1000 |
| 2024-02 | 1200 |
| 2024-03 | 900 |
| 2024-04 | 900 |

**Expected output**

**Result**

| month | revenue | growth_pct |
|---|---|---|
| 2024-01 | 1000 | NULL |
| 2024-02 | 1200 | 20 |
| 2024-03 | 900 | -25 |
| 2024-04 | 900 | 0 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LAG(revenue) gives the previous month's revenue.

</details>

<details><summary>Hint 2</summary>

Multiply by 100.0 so SQLite does not use integer division.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

