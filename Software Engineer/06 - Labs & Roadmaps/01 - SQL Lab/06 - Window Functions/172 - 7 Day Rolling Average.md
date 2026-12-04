# 7 Day Rolling Average

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #172

Source: https://algorithmxlr8.io/solve-sql/seven-day-rolling-average

## Task

The `Customer` table stores what customers paid at a restaurant. Every day has at least one row, and a day can have many rows.

For each day starting from the 7th day, report the total amount paid over the last 7 days (that day and the 6 days before it) and the average amount per day over those 7 days, rounded to 2 decimal places.

Return `visited_on`, `amount` and `average_amount`, sorted by visited_on.

## Tables

**Customer**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| visited_on (PK) | date |
| amount | int |

## Example 1

**Input**

**Customer**

| customer_id | name | visited_on | amount |
|---|---|---|---|
| 1 | Jai | 2024-01-01 | 100 |
| 2 | Diya | 2024-01-02 | 110 |
| 3 | Jaya | 2024-01-03 | 120 |
| 4 | Kabir | 2024-01-04 | 130 |
| 5 | Vinay | 2024-01-05 | 110 |
| 6 | Esha | 2024-01-06 | 140 |
| 7 | Anya | 2024-01-07 | 150 |
| 8 | Mira | 2024-01-08 | 80 |
| 9 | Jasmeet | 2024-01-09 | 110 |
| 1 | Jai | 2024-01-10 | 130 |
| 3 | Jaya | 2024-01-10 | 150 |

**Expected output**

**Result**

| visited_on | amount | average_amount |
|---|---|---|
| 2024-01-07 | 860 | 122.86 |
| 2024-01-08 | 840 | 120 |
| 2024-01-09 | 840 | 120 |
| 2024-01-10 | 1000 | 142.86 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Total each day first, because a day can have many rows.

</details>

<details><summary>Hint 2</summary>

A window frame of ROWS BETWEEN 6 PRECEDING AND CURRENT ROW covers 7 days.

</details>

<details><summary>Hint 3</summary>

Skip the first 6 days.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

