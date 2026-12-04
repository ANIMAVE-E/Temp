# Earns More than a Manager

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #119

Source: https://algorithmxlr8.io/solve-sql/earns-more-than-a-manager

## Task

The `Employees` table stores each employee's salary and manager. A manager is anyone who has at least one direct report.

Find the employees who are not managers themselves but earn more than at least one manager.

Return `name`, sorted alphabetically.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| salary | int |
| manager_id | int |

- manager_id can be NULL.

## Example 1

**Input**

**Employees**

| emp_id | name | salary | manager_id |
|---|---|---|---|
| 1 | Meera | 200 | NULL |
| 2 | Arjun | 120 | 1 |
| 3 | Kavya | 130 | 2 |
| 4 | Rohit | 110 | 2 |
| 5 | Sneha | 125 | 1 |

**Expected output**

**Result**

| name |
|---|
| Kavya |
| Sneha |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Someone is a manager when another row points to them.

</details>

<details><summary>Hint 2</summary>

Combine NOT EXISTS for the employee with EXISTS over the managers.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

