# Project Status

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #290

Source: https://algorithmxlr8.io/solve-sql/project-status

## Task

The `Projects` table stores each project's start date and end date. `end_date` is NULL while a project has no end date.

On 2024-06-30, a project is `Not started` when it starts after that day, `Done` when its end date is on or before that day, and `In progress` otherwise.

Return `name` and `status`, sorted by project_id.

## Tables

**Projects**

| Column | Type |
|---|---|
| project_id (PK) | int |
| name | varchar |
| start_date | date |
| end_date | date |

- end_date can be NULL.

## Example 1

**Input**

**Projects**

| project_id | name | start_date | end_date |
|---|---|---|---|
| 1 | Apollo | 2024-07-01 | NULL |
| 2 | Gemini | 2024-01-01 | 2024-06-30 |
| 3 | Orion | 2024-03-01 | NULL |
| 4 | Vega | 2024-05-01 | 2024-08-01 |
| 5 | Lyra | 2024-06-30 | NULL |

**Expected output**

**Result**

| name | status |
|---|---|
| Apollo | Not started |
| Gemini | Done |
| Orion | In progress |
| Vega | In progress |
| Lyra | In progress |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Check the not started case first, then the done case.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

