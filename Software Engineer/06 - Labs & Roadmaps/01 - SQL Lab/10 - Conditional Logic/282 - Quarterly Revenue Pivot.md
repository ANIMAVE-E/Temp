# Quarterly Revenue Pivot

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #282

Source: https://algorithmxlr8.io/solve-sql/pivot-quarterly-revenue

## Task

The `Revenue` table stores each department's revenue per quarter. `quarter` is `Q1`, `Q2`, `Q3` or `Q4`.

Turn the table so that each department is one row with a column for every quarter. A missing quarter shows NULL.

Return `department`, `q1_revenue`, `q2_revenue`, `q3_revenue` and `q4_revenue`, sorted by department.

## Tables

**Revenue**

| Column | Type |
|---|---|
| department (PK) | varchar |
| quarter (PK) | varchar |
| amount | int |

## Example 1

**Input**

**Revenue**

| department | quarter | amount |
|---|---|---|
| Sales | Q1 | 100 |
| Sales | Q2 | 150 |
| HR | Q1 | 40 |
| Sales | Q4 | 90 |
| HR | Q3 | 60 |

**Expected output**

**Result**

| department | q1_revenue | q2_revenue | q3_revenue | q4_revenue |
|---|---|---|---|---|
| HR | 40 | NULL | 60 | NULL |
| Sales | 100 | 150 | NULL | 90 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Group by department.

</details>

<details><summary>Hint 2</summary>

SUM(CASE WHEN quarter = 'Q1' THEN amount END) picks only the Q1 rows and stays NULL when there are none.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

