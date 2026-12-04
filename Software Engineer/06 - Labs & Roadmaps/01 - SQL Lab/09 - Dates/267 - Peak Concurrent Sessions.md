# Peak Concurrent Sessions

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #267

Source: https://algorithmxlr8.io/solve-sql/peak-concurrent-sessions

## Task

The `Sessions` table stores when each user session started and ended. A session runs from start_time up to but not including end_time, so a session ending at 10:00 and another starting at 10:00 do not overlap.

Find the largest number of sessions running at the same moment.

Return a single column `peak`.

## Tables

**Sessions**

| Column | Type |
|---|---|
| session_id (PK) | int |
| start_time | datetime |
| end_time | datetime |

## Example 1

**Input**

**Sessions**

| session_id | start_time | end_time |
|---|---|---|
| 1 | 2024-05-01 09:00 | 2024-05-01 10:00 |
| 2 | 2024-05-01 09:30 | 2024-05-01 11:00 |
| 3 | 2024-05-01 10:00 | 2024-05-01 10:30 |
| 4 | 2024-05-01 09:45 | 2024-05-01 09:50 |

**Expected output**

**Result**

| peak |
|---|
| 3 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Turn every session into a +1 event at its start and a -1 event at its end.

</details>

<details><summary>Hint 2</summary>

A running sum over the events in time order is the number of live sessions.

</details>

<details><summary>Hint 3</summary>

When times are equal, process the -1 before the +1.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

