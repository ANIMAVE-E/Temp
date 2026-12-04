# Free Days of Rooms

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #210

Source: https://algorithmxlr8.io/solve-sql/free-days-of-rooms

## Task

`Rooms` lists meeting rooms, `Days` lists the days of a booking window, and `Bookings` stores which room is booked on which day. Bookings can also mention rooms that are not in Rooms.

Find every day on which each room in Rooms is free, meaning it has no booking that day.

Return `room` and `free_day`, sorted by room and then by free_day.

## Tables

**Rooms**

| Column | Type |
|---|---|
| room (PK) | varchar |

**Days**

| Column | Type |
|---|---|
| day (PK) | date |

**Bookings**

| Column | Type |
|---|---|
| room (PK) | varchar |
| day (PK) | date |

## Example 1

**Input**

**Rooms**

| room |
|---|
| Conf A |
| Conf B |

**Days**

| day |
|---|
| 2024-06-03 |
| 2024-06-04 |
| 2024-06-05 |

**Bookings**

| room | day |
|---|---|
| Conf A | 2024-06-03 |
| Conf A | 2024-06-05 |
| Conf B | 2024-06-04 |
| Conf C | 2024-06-04 |

**Expected output**

**Result**

| room | free_day |
|---|---|
| Conf A | 2024-06-04 |
| Conf B | 2024-06-03 |
| Conf B | 2024-06-05 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Every room and day pair comes from a CROSS JOIN.

</details>

<details><summary>Hint 2</summary>

Remove the booked pairs with EXCEPT.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

