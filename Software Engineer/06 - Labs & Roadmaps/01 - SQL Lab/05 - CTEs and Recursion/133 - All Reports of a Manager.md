# All Reports of a Manager

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #133

Source: https://algorithmxlr8.io/solve-sql/all-reports-of-a-manager

## Task

The `Employees` table stores each employee and their manager. `manager_id` is NULL at the top.

Find everyone who reports to the employee with emp_id 2, either directly or through other managers.

Return `emp_id` and `name`, sorted by emp_id.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| manager_id | int |

- manager_id can be NULL. There are no cycles.

## Example 1

**Input**

**Employees**

| emp_id | name | manager_id |
|---|---|---|
| 1 | Meera | NULL |
| 2 | Arjun | 1 |
| 3 | Kavya | 1 |
| 4 | Rohit | 2 |
| 5 | Sneha | 2 |
| 6 | Tara | 4 |
| 7 | Uday | 6 |
| 8 | Vani | 3 |

**Expected output**

**Result**

| emp_id | name |
|---|---|
| 4 | Rohit |
| 5 | Sneha |
| 6 | Tara |
| 7 | Uday |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start with the direct reports of employee 2.

</details>

<details><summary>Hint 2</summary>

Each step adds the people who report to someone already found.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

