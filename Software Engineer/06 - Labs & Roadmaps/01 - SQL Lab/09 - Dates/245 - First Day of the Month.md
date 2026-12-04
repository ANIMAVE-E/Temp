# First Day of the Month

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #245

Source: https://algorithmxlr8.io/solve-sql/first-day-of-the-month

## Task

The `Payments` table stores the date of each payment.

For every payment, show the first day of the month it was paid in.

Return `payment_id` and `month_start`, sorted by payment_id.

## Tables

**Payments**

| Column | Type |
|---|---|
| payment_id (PK) | int |
| paid_on | date |

## Example 1

**Input**

**Payments**

| payment_id | paid_on |
|---|---|
| 1 | 2024-05-17 |
| 2 | 2024-02-29 |
| 3 | 2024-12-01 |

**Expected output**

**Result**

| payment_id | month_start |
|---|---|
| 1 | 2024-05-01 |
| 2 | 2024-02-01 |
| 3 | 2024-12-01 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

The 'start of month' modifier of date() does this.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

