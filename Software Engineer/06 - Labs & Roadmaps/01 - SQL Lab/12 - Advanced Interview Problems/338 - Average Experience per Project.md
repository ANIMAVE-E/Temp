# Average Experience per Project

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #338

Source: https://algorithmxlr8.io/solve-sql/average-project-experience

## Task

Report the average years of experience of the employees on each project, rounded to 2 decimal places.

Return `project_id` and `average_years`, sorted by project_id.

## Tables

**Project**

| Column | Type |
|---|---|
| project_id (PK) | int |
| employee_id (PK) | int |

**Employee**

| Column | Type |
|---|---|
| employee_id (PK) | int |
| name | varchar |
| experience_years | int |

## Example 1

**Input**

**Project**

| project_id | employee_id |
|---|---|
| 1 | 1 |
| 1 | 2 |
| 1 | 3 |
| 2 | 1 |
| 2 | 4 |

**Employee**

| employee_id | name | experience_years |
|---|---|---|
| 1 | Asha | 3 |
| 2 | Bilal | 2 |
| 3 | Charu | 1 |
| 4 | Dev | 2 |

**Expected output**

**Result**

| project_id | average_years |
|---|---|
| 1 | 2 |
| 2 | 2.5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join the two tables, then group by project.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

