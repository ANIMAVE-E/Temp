# Signups by Hour

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #248

Source: https://algorithmxlr8.io/solve-sql/signups-by-hour

## Task

The `Signups` table stores the time each user signed up, in the format `YYYY-MM-DD HH:MM`.

Count the signups in each hour of the day (0 to 23), adding up all days. Show only hours that have signups.

Return `hour` as a number and `signups`, sorted by hour.

## Tables

**Signups**

| Column | Type |
|---|---|
| user_id (PK) | int |
| signed_up_at | datetime |

## Example 1

**Input**

**Signups**

| user_id | signed_up_at |
|---|---|
| 1 | 2024-05-01 09:15 |
| 2 | 2024-05-01 09:59 |
| 3 | 2024-05-02 18:00 |
| 4 | 2024-05-03 00:30 |
| 5 | 2024-05-03 09:00 |

**Expected output**

**Result**

| hour | signups |
|---|---|
| 0 | 1 |
| 9 | 3 |
| 18 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

strftime('%H', t) gives the hour as two digit text.

</details>

<details><summary>Hint 2</summary>

CAST it to a number.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

