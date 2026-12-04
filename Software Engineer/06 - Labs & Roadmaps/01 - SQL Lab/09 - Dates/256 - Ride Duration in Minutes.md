# Ride Duration in Minutes

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #256

Source: https://algorithmxlr8.io/solve-sql/ride-duration-in-minutes

## Task

The `Rides` table stores the start and end time of each cab ride, in the format `YYYY-MM-DD HH:MM`. Rides can cross midnight.

Report the length of every ride in whole minutes.

Return `ride_id` and `minutes`, sorted by ride_id.

## Tables

**Rides**

| Column | Type |
|---|---|
| ride_id (PK) | int |
| start_time | datetime |
| end_time | datetime |

## Example 1

**Input**

**Rides**

| ride_id | start_time | end_time |
|---|---|---|
| 1 | 2024-05-01 09:00 | 2024-05-01 09:45 |
| 2 | 2024-05-01 23:50 | 2024-05-02 00:20 |
| 3 | 2024-05-01 10:00 | 2024-05-01 12:05 |

**Expected output**

**Result**

| ride_id | minutes |
|---|---|
| 1 | 45 |
| 2 | 30 |
| 3 | 125 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

strftime('%s', t) gives seconds since 1970, which works across midnight.

</details>

<details><summary>Hint 2</summary>

Comparing only the time part breaks for rides that cross midnight.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

