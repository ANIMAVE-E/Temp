# Server Uptime Periods

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #173

Source: https://algorithmxlr8.io/solve-sql/server-uptime-periods

## Task

The `Checks` table stores a health check of a server taken every minute, with no missing minutes. `state` is `up` or `down`.

Group consecutive checks with the same state into periods.

Return `state`, `start_time` and `end_time` of every period, sorted by start_time.

## Tables

**Checks**

| Column | Type |
|---|---|
| check_time (PK) | datetime |
| state | varchar |

## Example 1

**Input**

**Checks**

| check_time | state |
|---|---|
| 2024-05-01 10:00 | up |
| 2024-05-01 10:01 | up |
| 2024-05-01 10:02 | down |
| 2024-05-01 10:03 | down |
| 2024-05-01 10:04 | up |
| 2024-05-01 10:05 | down |

**Expected output**

**Result**

| state | start_time | end_time |
|---|---|---|
| up | 2024-05-01 10:00 | 2024-05-01 10:01 |
| down | 2024-05-01 10:02 | 2024-05-01 10:03 |
| up | 2024-05-01 10:04 | 2024-05-01 10:04 |
| down | 2024-05-01 10:05 | 2024-05-01 10:05 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Number all rows, and number the rows of each state separately.

</details>

<details><summary>Hint 2</summary>

Inside one unbroken period, the difference of the two numbers stays the same.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

