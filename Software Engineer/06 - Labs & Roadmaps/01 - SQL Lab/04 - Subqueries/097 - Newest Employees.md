# Newest Employees

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #97

Source: https://algorithmxlr8.io/solve-sql/newest-employees

## Task

The `Employees` table stores the date each employee joined.

Find the employee or employees who joined most recently.

Return `name`, sorted alphabetically.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| join_date | date |

## Example 1

**Input**

**Employees**

| emp_id | name | join_date |
|---|---|---|
| 1 | Asha | 2023-04-01 |
| 2 | Bilal | 2024-06-10 |
| 3 | Charu | 2024-06-10 |
| 4 | Dev | 2022-01-15 |

**Expected output**

**Result**

| name |
|---|
| Bilal |
| Charu |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

MAX works on dates stored as YYYY-MM-DD text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

