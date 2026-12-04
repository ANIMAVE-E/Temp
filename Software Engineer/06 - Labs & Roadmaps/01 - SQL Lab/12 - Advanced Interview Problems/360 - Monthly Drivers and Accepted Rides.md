# Monthly Drivers and Accepted Rides

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #360

Source: https://algorithmxlr8.io/solve-sql/monthly-drivers-and-rides

## Task

For every month of 2024, from 1 to 12, report:

- `active_drivers`: the drivers who joined on or before the last day of that month
- `accepted_rides`: the rides requested in that month that a driver accepted

Every month appears, even when both numbers are 0.

Return `month`, `active_drivers` and `accepted_rides`, sorted by month.

## Tables

**Drivers**

| Column | Type |
|---|---|
| driver_id (PK) | int |
| join_date | date |

**Rides**

| Column | Type |
|---|---|
| ride_id (PK) | int |
| user_id | int |
| requested_at | date |

**AcceptedRides**

| Column | Type |
|---|---|
| ride_id (PK) | int |
| driver_id | int |
| ride_distance | int |

## Example 1

**Input**

**Drivers**

| driver_id | join_date |
|---|---|
| 1 | 2024-10-24 |
| 4 | 2024-05-17 |
| 5 | 2024-02-16 |
| 6 | 2025-01-05 |
| 7 | 2024-03-08 |
| 8 | 2024-01-13 |
| 10 | 2023-12-10 |

**Rides**

| ride_id | user_id | requested_at |
|---|---|---|
| 1 | 54 | 2024-02-09 |
| 2 | 42 | 2024-12-09 |
| 3 | 41 | 2024-06-03 |
| 5 | 57 | 2024-11-09 |
| 6 | 75 | 2023-12-09 |
| 7 | 69 | 2024-07-16 |
| 10 | 63 | 2024-03-04 |
| 11 | 68 | 2025-01-11 |
| 13 | 52 | 2024-06-22 |
| 15 | 32 | 2025-01-17 |
| 17 | 70 | 2024-08-25 |
| 19 | 39 | 2024-04-06 |
| 20 | 81 | 2024-11-02 |

**AcceptedRides**

| ride_id | driver_id | ride_distance |
|---|---|---|
| 2 | 4 | 6 |
| 5 | 7 | 42 |
| 7 | 8 | 100 |
| 10 | 10 | 63 |
| 11 | 8 | 37 |
| 13 | 10 | 73 |
| 15 | 8 | 108 |
| 17 | 7 | 119 |
| 20 | 1 | 121 |

**Expected output**

**Result**

| month | active_drivers | accepted_rides |
|---|---|---|
| 1 | 2 | 0 |
| 2 | 3 | 0 |
| 3 | 4 | 1 |
| 4 | 4 | 0 |
| 5 | 5 | 0 |
| 6 | 5 | 1 |
| 7 | 5 | 1 |
| 8 | 5 | 1 |
| 9 | 5 | 0 |
| 10 | 6 | 0 |
| 11 | 6 | 2 |
| 12 | 6 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Generate the months 1 to 12 with a recursive CTE.

</details>

<details><summary>Hint 2</summary>

A driver is active in a month when they joined before the first day of the next month.

</details>

<details><summary>Hint 3</summary>

Count each month's numbers with correlated subqueries.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

