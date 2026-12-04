# Last Day of the Month

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #249

Source: https://algorithmxlr8.io/solve-sql/last-day-of-the-month

## Task

The `Bills` table stores the date of each bill. Every bill must be paid by the last day of its month.

Return `bill_id` and `last_day`, sorted by bill_id.

## Tables

**Bills**

| Column | Type |
|---|---|
| bill_id (PK) | int |
| bill_date | date |

## Example 1

**Input**

**Bills**

| bill_id | bill_date |
|---|---|
| 1 | 2024-02-10 |
| 2 | 2023-02-10 |
| 3 | 2024-04-30 |
| 4 | 2024-12-05 |

**Expected output**

**Result**

| bill_id | last_day |
|---|---|
| 1 | 2024-02-29 |
| 2 | 2023-02-28 |
| 3 | 2024-04-30 |
| 4 | 2024-12-31 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Go to the start of the month, add a month, then step back one day.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

