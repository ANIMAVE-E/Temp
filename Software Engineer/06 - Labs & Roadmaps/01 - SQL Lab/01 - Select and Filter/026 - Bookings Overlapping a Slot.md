# Bookings Overlapping a Slot

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #26

Source: https://algorithmxlr8.io/solve-sql/bookings-overlapping-a-slot

## Task

The `Bookings` table stores meeting room bookings for one day. Times use the format `HH:MM`.

Find the bookings of room `R1` that overlap the slot from 10:00 to 11:00. A booking overlaps when it starts before the slot ends and ends after the slot starts. A booking that ends exactly at 10:00 or starts exactly at 11:00 does not overlap.

Return `booking_id`, sorted from smallest to largest.

## Tables

**Bookings**

| Column | Type |
|---|---|
| booking_id (PK) | int |
| room | varchar |
| start_time | varchar |
| end_time | varchar |

## Example 1

**Input**

**Bookings**

| booking_id | room | start_time | end_time |
|---|---|---|---|
| 1 | R1 | 09:00 | 10:00 |
| 2 | R1 | 09:30 | 10:30 |
| 3 | R1 | 10:15 | 10:45 |
| 4 | R1 | 11:00 | 12:00 |
| 5 | R2 | 10:00 | 11:00 |
| 6 | R1 | 08:00 | 12:00 |

**Expected output**

**Result**

| booking_id |
|---|
| 2 |
| 3 |
| 6 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Two ranges overlap when each one starts before the other one ends.

</details>

<details><summary>Hint 2</summary>

A booking that fully covers the slot also overlaps.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

