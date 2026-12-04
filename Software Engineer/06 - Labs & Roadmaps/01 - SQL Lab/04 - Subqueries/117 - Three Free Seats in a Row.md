# Three Free Seats in a Row

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #117

Source: https://algorithmxlr8.io/solve-sql/three-free-seats-in-a-row

## Task

The `Cinema` table stores the seats of one row. Seat ids are consecutive and `free` is 1 for an empty seat and 0 for a booked one.

A family needs at least 3 seats next to each other. Find every free seat that is part of a block of at least 3 free seats in a row.

Return `seat_id`, sorted from smallest to largest.

## Tables

**Cinema**

| Column | Type |
|---|---|
| seat_id (PK) | int |
| free | int |

## Example 1

**Input**

**Cinema**

| seat_id | free |
|---|---|
| 1 | 1 |
| 2 | 1 |
| 3 | 0 |
| 4 | 1 |
| 5 | 1 |
| 6 | 1 |
| 7 | 0 |
| 8 | 1 |
| 9 | 1 |
| 10 | 1 |
| 11 | 1 |

**Expected output**

**Result**

| seat_id |
|---|
| 4 |
| 5 |
| 6 |
| 8 |
| 9 |
| 10 |
| 11 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A seat is in a block of 3 if it is the first, middle or last seat of three free seats.

</details>

<details><summary>Hint 2</summary>

Check each of those three cases with EXISTS.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

