# Daily Sales with Empty Days

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #142

Source: https://algorithmxlr8.io/solve-sql/daily-sales-with-zero-days

## Task

The `Sales` table stores every sale with its date. Some days have no sales at all.

Report the total sales for every day from the first sale date to the last sale date. Days without sales must appear with a total of 0.

Return `day` and `total`, sorted by day.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_date | date |
| amount | int |

- This table has no primary key. A day can have many sales.

## Example 1

**Input**

**Sales**

| sale_date | amount |
|---|---|
| 2024-03-01 | 100 |
| 2024-03-01 | 50 |
| 2024-03-03 | 70 |
| 2024-03-05 | 30 |

**Expected output**

**Result**

| day | total |
|---|---|
| 2024-03-01 | 150 |
| 2024-03-02 | 0 |
| 2024-03-03 | 70 |
| 2024-03-04 | 0 |
| 2024-03-05 | 30 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build a calendar of days with a recursive CTE and date(day, '+1 day').

</details>

<details><summary>Hint 2</summary>

LEFT JOIN the sales onto the calendar and turn NULL totals into 0.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

