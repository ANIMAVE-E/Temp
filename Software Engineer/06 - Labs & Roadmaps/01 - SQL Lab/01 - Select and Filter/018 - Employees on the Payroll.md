# Employees on the Payroll

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #18

Source: https://algorithmxlr8.io/solve-sql/current-employees

## Task

The `Employees` table stores the date each employee joined and the date they left. `exit_date` is NULL for people who have not left. An employee is not on the payroll on their exit date.

Find the employees who were on the payroll on 2024-06-30.

Return `name`. The rows can be in any order.

## Tables

**Employees**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| join_date | date |
| exit_date | date |

- exit_date can be NULL.

## Example 1

**Input**

**Employees**

| id | name | join_date | exit_date |
|---|---|---|---|
| 1 | Asha | 2022-01-10 | NULL |
| 2 | Bilal | 2024-07-01 | NULL |
| 3 | Charu | 2023-03-01 | 2024-06-30 |
| 4 | Dev | 2021-05-05 | 2024-07-15 |
| 5 | Esha | 2024-06-30 | NULL |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Dev |
| Esha |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Check the start date and the end date separately.

</details>

<details><summary>Hint 2</summary>

A NULL exit_date means the person is still working.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

