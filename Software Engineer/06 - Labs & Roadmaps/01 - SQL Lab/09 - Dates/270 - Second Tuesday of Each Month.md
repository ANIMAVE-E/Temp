# Second Tuesday of Each Month

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #270

Source: https://algorithmxlr8.io/solve-sql/second-tuesday-of-each-month

## Task

A team holds its monthly review on the second Tuesday of every month. The `Config` table has one row with a year.

Find the date of the second Tuesday of every month of that year.

Return `month` as a number from 1 to 12 and `second_tuesday`, sorted by month.

## Tables

**Config**

| Column | Type |
|---|---|
| year | int |

- The table has exactly one row.

## Example 1

**Input**

**Config**

| year |
|---|
| 2024 |

**Expected output**

**Result**

| month | second_tuesday |
|---|---|
| 1 | 2024-01-09 |
| 2 | 2024-02-13 |
| 3 | 2024-03-12 |
| 4 | 2024-04-09 |
| 5 | 2024-05-14 |
| 6 | 2024-06-11 |
| 7 | 2024-07-09 |
| 8 | 2024-08-13 |
| 9 | 2024-09-10 |
| 10 | 2024-10-08 |
| 11 | 2024-11-12 |
| 12 | 2024-12-10 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build the first day of each month, for example with printf('%04d-%02d-01', year, month).

</details>

<details><summary>Hint 2</summary>

'weekday 2' moves to the first Tuesday on or after a date.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

