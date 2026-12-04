# Average Processing Time

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #60

Source: https://algorithmxlr8.io/solve-sql/average-processing-time

## Task

The `Activity` table logs processes running on machines. Every process has one `start` row and one `end` row with a timestamp in seconds.

The processing time of a process is its end timestamp minus its start timestamp. For each machine, report the average processing time of its processes, rounded to 3 decimal places.

Return `machine_id` and `processing_time`. The rows can be in any order.

## Tables

**Activity**

| Column | Type |
|---|---|
| machine_id (PK) | int |
| process_id (PK) | int |
| activity_type (PK) | varchar |
| timestamp | decimal |

## Example 1

**Input**

**Activity**

| machine_id | process_id | activity_type | timestamp |
|---|---|---|---|
| 0 | 0 | start | 0.712 |
| 0 | 0 | end | 1.52 |
| 0 | 1 | start | 3.14 |
| 0 | 1 | end | 4.12 |
| 1 | 0 | start | 0.55 |
| 1 | 0 | end | 1.55 |
| 1 | 1 | start | 0.43 |
| 1 | 1 | end | 1.42 |
| 2 | 0 | start | 4.1 |
| 2 | 0 | end | 4.512 |
| 2 | 1 | start | 2.5 |
| 2 | 1 | end | 5 |

**Expected output**

**Result**

| machine_id | processing_time |
|---|---|
| 0 | 0.894 |
| 1 | 0.995 |
| 2 | 1.456 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Turn the start and end rows of a process into one row with conditional aggregation.

</details>

<details><summary>Hint 2</summary>

Then average per machine.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

