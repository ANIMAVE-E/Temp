# Calls between Two People

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #350

Source: https://algorithmxlr8.io/solve-sql/calls-between-two-people

## Task

Each row of `Calls` is one call from `from_id` to `to_id`. A call from 2 to 1 counts for the same pair as a call from 1 to 2.

For every pair of people, report the number of calls and their total duration, with the smaller id as `person1`.

Return `person1`, `person2`, `call_count` and `total_duration`, sorted by person1 and then person2.

## Tables

**Calls**

| Column | Type |
|---|---|
| from_id | int |
| to_id | int |
| duration | int |

- from_id and to_id are never equal.

## Example 1

**Input**

**Calls**

| from_id | to_id | duration |
|---|---|---|
| 1 | 2 | 59 |
| 2 | 1 | 11 |
| 1 | 3 | 20 |
| 3 | 4 | 100 |
| 3 | 4 | 200 |
| 3 | 4 | 200 |
| 4 | 3 | 499 |

**Expected output**

**Result**

| person1 | person2 | call_count | total_duration |
|---|---|---|---|
| 1 | 2 | 2 | 70 |
| 1 | 3 | 1 | 20 |
| 3 | 4 | 4 | 999 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

MIN(a, b) and MAX(a, b) with two arguments put each pair in the same order.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

