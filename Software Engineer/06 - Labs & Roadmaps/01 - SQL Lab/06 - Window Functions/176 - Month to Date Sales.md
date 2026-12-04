# Month to Date Sales

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #176

Source: https://algorithmxlr8.io/solve-sql/month-to-date-sales

## Task

The `Sales` table stores the total sales of each day. Some days are missing.

For every day, show the sales total of its month so far, from the first recorded day of that month up to and including that day. The total starts again in every month.

Return `day`, `amount` and `mtd`, sorted by day.

## Tables

**Sales**

| Column | Type |
|---|---|
| day (PK) | date |
| amount | int |

## Example 1

**Input**

**Sales**

| day | amount |
|---|---|
| 2024-01-30 | 100 |
| 2024-01-31 | 200 |
| 2024-02-01 | 50 |
| 2024-02-03 | 70 |
| 2024-03-01 | 10 |

**Expected output**

**Result**

| day | amount | mtd |
|---|---|---|
| 2024-01-30 | 100 | 100 |
| 2024-01-31 | 200 | 300 |
| 2024-02-01 | 50 | 50 |
| 2024-02-03 | 70 | 120 |
| 2024-03-01 | 10 | 10 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Partition the running total by the year and month part of the date.

</details>

<details><summary>Hint 2</summary>

Partitioning by the month number alone would mix different years.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

