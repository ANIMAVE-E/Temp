# Cab Fare with Surge

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #299

Source: https://algorithmxlr8.io/solve-sql/cab-fare-with-surge

## Task

The `Rides` table stores cab rides. The base fare depends on the vehicle: `auto` is 30 plus 12 per km, `mini` is 50 plus 15 per km and `sedan` is 80 plus 20 per km.

On Saturday and Sunday every ride costs 1.25 times the base fare. On weekdays, rides that start from 08:00 to 10:59 or from 18:00 to 20:59 cost 1.5 times the base fare. After that, the fare is raised to the vehicle's minimum fare if it is lower: 40 for auto, 70 for mini and 120 for sedan.

Return `ride_id` and `fare` rounded to 2 decimal places, sorted by ride_id.

## Tables

**Rides**

| Column | Type |
|---|---|
| ride_id (PK) | int |
| vehicle | varchar |
| km | real |
| start_time | datetime |

- start_time looks like 2024-06-03 09:15.

## Example 1

**Input**

**Rides**

| ride_id | vehicle | km | start_time |
|---|---|---|---|
| 1 | auto | 2 | 2024-06-03 09:15 |
| 2 | mini | 10 | 2024-06-03 14:00 |
| 3 | sedan | 1 | 2024-06-01 12:00 |
| 4 | auto | 0.5 | 2024-06-04 23:00 |
| 5 | sedan | 0.5 | 2024-06-04 11:00 |
| 6 | mini | 3 | 2024-06-05 20:59 |
| 7 | mini | 3 | 2024-06-05 21:00 |

**Expected output**

**Result**

| ride_id | fare |
|---|---|
| 1 | 81 |
| 2 | 200 |
| 3 | 125 |
| 4 | 40 |
| 5 | 120 |
| 6 | 142.5 |
| 7 | 95 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

strftime('%w', t) gives the weekday as text, with '0' for Sunday and '6' for Saturday.

</details>

<details><summary>Hint 2</summary>

strftime('%H', t) gives the hour. Cast it to an integer before comparing.

</details>

<details><summary>Hint 3</summary>

MAX(a, b) with two arguments applies the minimum fare.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

