# Project Cost by Rate Period

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #87

Source: https://algorithmxlr8.io/solve-sql/project-cost-by-rate

## Task

The `Rates` table stores each employee's daily rate over time. A rate is valid from from_date to to_date, both included. A NULL to_date means the rate is still valid. Periods of one employee never overlap. Each row of `Work` is one day an employee worked on a project.

The cost of a work day is the employee's rate valid on that date. Report the total cost of each project.

Return `project` and `total_cost`, sorted by project.

## Tables

**Rates**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| from_date (PK) | date |
| to_date | date |
| daily_rate | int |

- to_date can be NULL.

**Work**

| Column | Type |
|---|---|
| work_id (PK) | int |
| emp_id | int |
| project | varchar |
| work_date | date |

## Example 1

**Input**

**Rates**

| emp_id | from_date | to_date | daily_rate |
|---|---|---|---|
| 1 | 2024-01-01 | 2024-03-31 | 4000 |
| 1 | 2024-04-01 | NULL | 5000 |
| 2 | 2024-01-01 | NULL | 3000 |

**Work**

| work_id | emp_id | project | work_date |
|---|---|---|---|
| 1 | 1 | Apollo | 2024-03-31 |
| 2 | 1 | Apollo | 2024-04-01 |
| 3 | 2 | Apollo | 2024-04-01 |
| 4 | 2 | Gemini | 2024-02-15 |
| 5 | 1 | Gemini | 2024-02-16 |

**Expected output**

**Result**

| project | total_cost |
|---|---|
| Apollo | 12000 |
| Gemini | 7000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Match each work day to the rate period that contains it.

</details>

<details><summary>Hint 2</summary>

Handle the open ended period with a NULL check inside the ON clause.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

