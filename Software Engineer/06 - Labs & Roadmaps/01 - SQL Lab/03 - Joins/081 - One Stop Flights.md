# One Stop Flights

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #81

Source: https://algorithmxlr8.io/solve-sql/one-stop-flights

## Task

The `Flights` table stores flights of one day. `departure` and `arrival` are minutes after midnight.

A one stop trip uses two flights where the first flight's destination is the second flight's source, the second flight departs at least 60 minutes after the first one arrives, and the trip does not end where it started.

Return `first_flight`, `second_flight`, `origin`, `via` and `destination` for every possible one stop trip. The rows can be in any order.

## Tables

**Flights**

| Column | Type |
|---|---|
| flight_id (PK) | int |
| source | varchar |
| destination | varchar |
| departure | int |
| arrival | int |

## Example 1

**Input**

**Flights**

| flight_id | source | destination | departure | arrival |
|---|---|---|---|---|
| 1 | DEL | BOM | 360 | 480 |
| 2 | BOM | BLR | 540 | 630 |
| 3 | BOM | DEL | 500 | 620 |
| 4 | BOM | GOI | 600 | 680 |
| 5 | BLR | DEL | 700 | 850 |

**Expected output**

**Result**

| first_flight | second_flight | origin | via | destination |
|---|---|---|---|---|
| 1 | 2 | DEL | BOM | BLR |
| 1 | 4 | DEL | BOM | GOI |
| 2 | 5 | BOM | BLR | DEL |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Join Flights with itself.

</details>

<details><summary>Hint 2</summary>

Put every rule of a valid connection inside the join condition.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

