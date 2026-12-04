# Swap Seats

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #283

Source: https://algorithmxlr8.io/solve-sql/swap-seats

## Task

The `Seat` table stores the seat id of each student. Ids start at 1 and go up by 1.

Swap the seats of every two neighbouring students: 1 with 2, 3 with 4, and so on. If the number of students is odd, the last student keeps their seat.

Return `id` and `student` after the swap, sorted by id.

## Tables

**Seat**

| Column | Type |
|---|---|
| id (PK) | int |
| student | varchar |

## Example 1

**Input**

**Seat**

| id | student |
|---|---|
| 1 | Abhay |
| 2 | Divya |
| 3 | Eshan |
| 4 | Gita |
| 5 | Jeevan |

**Expected output**

**Result**

| id | student |
|---|---|
| 1 | Divya |
| 2 | Abhay |
| 3 | Gita |
| 4 | Eshan |
| 5 | Jeevan |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Odd ids move up by 1 and even ids move down by 1.

</details>

<details><summary>Hint 2</summary>

The last odd id stays where it is.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

