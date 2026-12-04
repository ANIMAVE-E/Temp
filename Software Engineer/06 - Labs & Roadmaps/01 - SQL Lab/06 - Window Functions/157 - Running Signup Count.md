# Running Signup Count

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #157

Source: https://algorithmxlr8.io/solve-sql/running-signup-count

## Task

The `Signups` table stores the date each user signed up.

For every date with signups, show the number of signups on that day and the running total up to and including that day.

Return `signup_date`, `daily` and `running_total`, sorted by signup_date.

## Tables

**Signups**

| Column | Type |
|---|---|
| user_id (PK) | int |
| signup_date | date |

## Example 1

**Input**

**Signups**

| user_id | signup_date |
|---|---|
| 1 | 2024-01-01 |
| 2 | 2024-01-01 |
| 3 | 2024-01-03 |
| 4 | 2024-01-02 |
| 5 | 2024-01-03 |
| 6 | 2024-01-03 |

**Expected output**

**Result**

| signup_date | daily | running_total |
|---|---|---|
| 2024-01-01 | 2 | 2 |
| 2024-01-02 | 1 | 3 |
| 2024-01-03 | 3 | 6 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Group by date to get the daily count.

</details>

<details><summary>Hint 2</summary>

A window SUM over that count gives the running total.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

