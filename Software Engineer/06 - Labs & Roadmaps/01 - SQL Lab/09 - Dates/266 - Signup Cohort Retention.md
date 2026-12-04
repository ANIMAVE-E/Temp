# Signup Cohort Retention

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #266

Source: https://algorithmxlr8.io/solve-sql/signup-cohort-retention

## Task

The `Users` table stores signup dates and the `Orders` table stores orders.

Group users by the month they signed up in, called their cohort. For each cohort, report the number of users and how many of them placed at least one order in the next calendar month.

Return `cohort` (as `YYYY-MM`), `users` and `retained`, sorted by cohort.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| signup_date | date |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| user_id | int |
| order_date | date |

## Example 1

**Input**

**Users**

| user_id | signup_date |
|---|---|
| 1 | 2024-01-05 |
| 2 | 2024-01-20 |
| 3 | 2024-01-31 |
| 4 | 2024-02-10 |

**Orders**

| order_id | user_id | order_date |
|---|---|---|
| 1 | 1 | 2024-02-01 |
| 2 | 2 | 2024-01-25 |
| 3 | 3 | 2024-03-01 |
| 4 | 4 | 2024-03-15 |
| 5 | 1 | 2024-02-20 |

**Expected output**

**Result**

| cohort | users | retained |
|---|---|---|
| 2024-01 | 3 | 1 |
| 2024-02 | 1 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

The next month of a date is date(d, 'start of month', '+1 month').

</details>

<details><summary>Hint 2</summary>

December rolls into January of the next year, so compare the full YYYY-MM.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

