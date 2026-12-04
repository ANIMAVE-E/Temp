# 3 Day Moving Average

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #167

Source: https://algorithmxlr8.io/solve-sql/three-day-moving-average

## Task

The `DailySales` table stores the sales of every day with no missing days.

For each day, compute the average of that day and the two days before it. The first two days use only the days that exist. Round to 2 decimal places.

Return `day` and `moving_avg`, sorted by day.

## Tables

**DailySales**

| Column | Type |
|---|---|
| day (PK) | date |
| amount | int |

## Example 1

**Input**

**DailySales**

| day | amount |
|---|---|
| 2024-04-01 | 100 |
| 2024-04-02 | 200 |
| 2024-04-03 | 300 |
| 2024-04-04 | 100 |
| 2024-04-05 | 400 |

**Expected output**

**Result**

| day | moving_avg |
|---|---|
| 2024-04-01 | 100 |
| 2024-04-02 | 150 |
| 2024-04-03 | 200 |
| 2024-04-04 | 200 |
| 2024-04-05 | 266.67 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

ROWS BETWEEN 2 PRECEDING AND CURRENT ROW is a window of up to three rows.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

