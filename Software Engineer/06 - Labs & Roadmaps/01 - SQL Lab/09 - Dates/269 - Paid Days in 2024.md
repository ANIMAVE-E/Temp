# Paid Days in 2024

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #269

Source: https://algorithmxlr8.io/solve-sql/paid-days-in-2024

## Task

The `Subscriptions` table stores paid subscriptions. A subscription is active from start_date to end_date, both included, and a NULL end_date means it is still active. A user's subscriptions never overlap.

Count each user's active days that fall inside the year 2024. Users with no active day in 2024 are not reported.

Return `user_id` and `paid_days`, sorted by user_id.

## Tables

**Subscriptions**

| Column | Type |
|---|---|
| sub_id (PK) | int |
| user_id | int |
| start_date | date |
| end_date | date |

- end_date can be NULL.

## Example 1

**Input**

**Subscriptions**

| sub_id | user_id | start_date | end_date |
|---|---|---|---|
| 1 | 1 | 2023-12-01 | 2024-01-10 |
| 2 | 1 | 2024-03-01 | 2024-03-31 |
| 3 | 2 | 2024-12-20 | NULL |
| 4 | 3 | 2023-01-01 | 2023-12-31 |
| 5 | 4 | 2024-01-01 | NULL |

**Expected output**

**Result**

| user_id | paid_days |
|---|---|
| 1 | 41 |
| 2 | 12 |
| 4 | 366 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Clip each subscription to the 2024 window: the later of the start dates and the earlier of the end dates.

</details>

<details><summary>Hint 2</summary>

Skip subscriptions that do not touch 2024 at all.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

