# Every Day of a Month

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #127

Source: https://algorithmxlr8.io/solve-sql/every-day-of-a-month

## Task

The `Config` table has one row with a month in the format `YYYY-MM`.

Return every date of that month in the format `YYYY-MM-DD`.

Return `day`, sorted from the first day to the last.

## Tables

**Config**

| Column | Type |
|---|---|
| month | varchar |

- The table has exactly one row.

## Example 1

**Input**

**Config**

| month |
|---|
| 2024-02 |

**Expected output**

**Result**

| day |
|---|
| 2024-02-01 |
| 2024-02-02 |
| 2024-02-03 |
| 2024-02-04 |
| 2024-02-05 |
| 2024-02-06 |
| 2024-02-07 |
| 2024-02-08 |
| 2024-02-09 |
| 2024-02-10 |
| 2024-02-11 |
| 2024-02-12 |
| 2024-02-13 |
| 2024-02-14 |
| 2024-02-15 |
| 2024-02-16 |
| 2024-02-17 |
| 2024-02-18 |
| 2024-02-19 |
| 2024-02-20 |
| 2024-02-21 |
| 2024-02-22 |
| 2024-02-23 |
| 2024-02-24 |
| 2024-02-25 |
| 2024-02-26 |
| 2024-02-27 |
| 2024-02-28 |
| 2024-02-29 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start from the first day of the month.

</details>

<details><summary>Hint 2</summary>

date(day, '+1 day') moves to the next day and date(first, '+1 month') is where to stop.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

