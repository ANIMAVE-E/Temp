# Paid More than Earlier Hires

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #113

Source: https://algorithmxlr8.io/solve-sql/paid-more-than-earlier-hires

## Task

The `Employees` table stores each employee's department, hire date and salary. No two people in the same department share a hire date.

Find the employees who earn more than every colleague in their department who was hired before them. The first person hired in a department always qualifies.

Return `name`, sorted by emp_id.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| dept | varchar |
| hire_date | date |
| salary | int |

## Example 1

**Input**

**Employees**

| emp_id | name | dept | hire_date | salary |
|---|---|---|---|---|
| 1 | Asha | Eng | 2020-01-01 | 50000 |
| 2 | Bilal | Eng | 2021-01-01 | 60000 |
| 3 | Charu | Eng | 2022-01-01 | 55000 |
| 4 | Dev | Eng | 2023-01-01 | 70000 |
| 5 | Esha | Sales | 2021-05-01 | 40000 |
| 6 | Farah | Sales | 2022-05-01 | 40000 |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Bilal |
| Dev |
| Esha |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

More than every earlier hire means no earlier hire earns the same or more.

</details>

<details><summary>Hint 2</summary>

NOT EXISTS also makes the first hire qualify.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

