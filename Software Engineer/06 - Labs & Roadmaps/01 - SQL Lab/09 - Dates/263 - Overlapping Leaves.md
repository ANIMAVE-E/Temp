# Overlapping Leaves

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #263

Source: https://algorithmxlr8.io/solve-sql/overlapping-leaves

## Task

The `Leaves` table stores leave requests with a start and an end date, both included. An employee can have several leaves.

Two leaves overlap when they share at least one day. For every pair of different employees in the same team who have overlapping leaves, report the total number of shared days across all their overlapping leaves.

Return `team`, `emp_a`, `emp_b` (with emp_a smaller than emp_b) and `shared_days`, sorted by team, then emp_a and then emp_b.

## Tables

**Leaves**

| Column | Type |
|---|---|
| leave_id (PK) | int |
| emp_id | int |
| team | varchar |
| start_date | date |
| end_date | date |

## Example 1

**Input**

**Leaves**

| leave_id | emp_id | team | start_date | end_date |
|---|---|---|---|---|
| 1 | 1 | Eng | 2024-06-03 | 2024-06-07 |
| 2 | 2 | Eng | 2024-06-06 | 2024-06-10 |
| 3 | 3 | Eng | 2024-06-10 | 2024-06-12 |
| 4 | 4 | Sales | 2024-06-01 | 2024-06-30 |
| 5 | 5 | Eng | 2024-06-01 | 2024-06-02 |
| 6 | 1 | Eng | 2024-06-12 | 2024-06-12 |

**Expected output**

**Result**

| team | emp_a | emp_b | shared_days |
|---|---|---|---|
| Eng | 1 | 2 | 2 |
| Eng | 1 | 3 | 1 |
| Eng | 2 | 3 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join leaves of the same team with each other when the ranges overlap.

</details>

<details><summary>Hint 2</summary>

The shared part runs from the later start to the earlier end. MAX and MIN with two arguments pick those.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

