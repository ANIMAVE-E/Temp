# Employees in Pune Offices

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #95

Source: https://algorithmxlr8.io/solve-sql/employees-in-pune-offices

## Task

The `Offices` table stores the city of each office and the `Employees` table stores the office of each employee. A city can have more than one office.

Find the employees who work in an office in Pune.

Return `name`, sorted alphabetically.

## Tables

**Offices**

| Column | Type |
|---|---|
| office_id (PK) | int |
| city | varchar |

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| office_id | int |

## Example 1

**Input**

**Offices**

| office_id | city |
|---|---|
| 1 | Pune |
| 2 | Mumbai |
| 3 | Pune |

**Employees**

| emp_id | name | office_id |
|---|---|---|
| 1 | Asha | 1 |
| 2 | Bilal | 2 |
| 3 | Charu | 3 |
| 4 | Dev | 4 |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Charu |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Use IN with a subquery that lists the Pune office ids.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

