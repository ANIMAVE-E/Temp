# Missing Employee Info

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #72

Source: https://algorithmxlr8.io/solve-sql/employees-with-missing-info

## Task

The `Employees` table stores names and the `Salaries` table stores salaries, both keyed by employee_id. Some employees appear in only one of the two tables.

Find the ids of employees whose information is missing: either the name is missing or the salary is missing.

Return `employee_id`, sorted by employee_id.

## Tables

**Employees**

| Column | Type |
|---|---|
| employee_id (PK) | int |
| name | varchar |

**Salaries**

| Column | Type |
|---|---|
| employee_id (PK) | int |
| salary | int |

## Example 1

**Input**

**Employees**

| employee_id | name |
|---|---|
| 2 | Kiran |
| 4 | Hema |
| 5 | Kartik |

**Salaries**

| employee_id | salary |
|---|---|
| 1 | 22517 |
| 4 | 63539 |
| 5 | 76071 |

**Expected output**

**Result**

| employee_id |
|---|
| 1 |
| 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

This is a FULL OUTER JOIN problem. SQLite supports FULL OUTER JOIN.

</details>

<details><summary>Hint 2</summary>

You can also combine two anti joins with UNION.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

