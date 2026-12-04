# Department Pay vs Company Pay

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #354

Source: https://algorithmxlr8.io/solve-sql/department-pay-vs-company-pay

## Task

For each month and each department, compare the department's average pay that month with the whole company's average pay that month. Report `higher`, `lower` or `same`.

Return `pay_month` (as YYYY-MM), `department_id` and `comparison`, sorted by pay_month and then department_id.

## Tables

**Salary**

| Column | Type |
|---|---|
| id (PK) | int |
| employee_id | int |
| amount | int |
| pay_date | date |

**Employee**

| Column | Type |
|---|---|
| employee_id (PK) | int |
| department_id | int |

## Example 1

**Input**

**Salary**

| id | employee_id | amount | pay_date |
|---|---|---|---|
| 1 | 1 | 9000 | 2024-03-31 |
| 2 | 2 | 6000 | 2024-03-31 |
| 3 | 3 | 10000 | 2024-03-31 |
| 4 | 1 | 7000 | 2024-02-28 |
| 5 | 2 | 6000 | 2024-02-28 |
| 6 | 3 | 8000 | 2024-02-28 |

**Employee**

| employee_id | department_id |
|---|---|
| 1 | 1 |
| 2 | 2 |
| 3 | 2 |

**Expected output**

**Result**

| pay_month | department_id | comparison |
|---|---|---|
| 2024-02 | 1 | same |
| 2024-02 | 2 | same |
| 2024-03 | 1 | higher |
| 2024-03 | 2 | lower |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Compute the department averages and the company averages per month in two CTEs.

</details>

<details><summary>Hint 2</summary>

Join them on the month and compare with CASE.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

