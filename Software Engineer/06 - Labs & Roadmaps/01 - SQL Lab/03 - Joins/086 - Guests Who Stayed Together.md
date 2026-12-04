# Guests Who Stayed Together

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #86

Source: https://algorithmxlr8.io/solve-sql/guests-who-stayed-together

## Task

The `Stays` table stores hotel stays. A guest arrives on check_in and leaves on check_out, so the night of check_out is not part of the stay. A guest can have several stays.

Two different guests stayed together when they were in the same hotel on at least one common night, that is one stay starts before the other ends and ends after the other starts. Report each pair of guests and hotel once, with the smaller guest_id first.

Return `guest_a`, `guest_b` and `hotel`, sorted by hotel, then guest_a and then guest_b.

## Tables

**Stays**

| Column | Type |
|---|---|
| stay_id (PK) | int |
| guest_id | int |
| hotel | varchar |
| check_in | date |
| check_out | date |

## Example 1

**Input**

**Stays**

| stay_id | guest_id | hotel | check_in | check_out |
|---|---|---|---|---|
| 1 | 1 | Taj | 2024-05-01 | 2024-05-04 |
| 2 | 2 | Taj | 2024-05-03 | 2024-05-06 |
| 3 | 3 | Taj | 2024-05-04 | 2024-05-05 |
| 4 | 4 | Oberoi | 2024-05-01 | 2024-05-10 |
| 5 | 2 | Oberoi | 2024-05-09 | 2024-05-11 |
| 6 | 1 | Taj | 2024-05-20 | 2024-05-22 |
| 7 | 2 | Taj | 2024-05-21 | 2024-05-23 |

**Expected output**

**Result**

| guest_a | guest_b | hotel |
|---|---|---|
| 2 | 4 | Oberoi |
| 1 | 2 | Taj |
| 2 | 3 | Taj |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join Stays with itself on hotel.

</details>

<details><summary>Hint 2</summary>

Two ranges overlap when each starts before the other ends.

</details>

<details><summary>Hint 3</summary>

The same pair can overlap more than once, so remove duplicates.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

