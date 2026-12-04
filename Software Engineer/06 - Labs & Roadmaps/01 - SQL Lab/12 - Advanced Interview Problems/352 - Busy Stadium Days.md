# Busy Stadium Days

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #352

Source: https://algorithmxlr8.io/solve-sql/stadium-busy-streaks

## Task

The `Stadium` table stores how many people visited a stadium on each recorded day. A larger id always means a later visit_date.

Find every row that belongs to a run of three or more consecutive ids where every row has 100 or more people.

Return `id`, `visit_date` and `people`, sorted by visit_date.

## Tables

**Stadium**

| Column | Type |
|---|---|
| id (PK) | int |
| visit_date | date |
| people | int |

## Example 1

**Input**

**Stadium**

| id | visit_date | people |
|---|---|---|
| 1 | 2024-01-01 | 10 |
| 2 | 2024-01-02 | 109 |
| 3 | 2024-01-03 | 150 |
| 4 | 2024-01-04 | 99 |
| 5 | 2024-01-05 | 145 |
| 6 | 2024-01-06 | 1455 |
| 7 | 2024-01-07 | 199 |
| 8 | 2024-01-09 | 188 |

**Expected output**

**Result**

| id | visit_date | people |
|---|---|---|
| 5 | 2024-01-05 | 145 |
| 6 | 2024-01-06 | 1455 |
| 7 | 2024-01-07 | 199 |
| 8 | 2024-01-09 | 188 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Keep only busy rows first.

</details>

<details><summary>Hint 2</summary>

id minus ROW_NUMBER() is the same for every row in one unbroken run.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

