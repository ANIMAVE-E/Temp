# Lives in the Office City

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #68

Source: https://algorithmxlr8.io/solve-sql/lives-in-office-city

## Task

The `Offices` table stores the city of each office. The `Employees` table stores each employee's home city and office.

Find the employees whose home city is the same as the city of their office.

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
| home_city | varchar |
| office_id | int |

## Example 1

**Input**

**Offices**

| office_id | city |
|---|---|
| 1 | Pune |
| 2 | Bengaluru |

**Employees**

| emp_id | name | home_city | office_id |
|---|---|---|---|
| 1 | Asha | Pune | 1 |
| 2 | Bilal | Mumbai | 1 |
| 3 | Charu | Bengaluru | 2 |
| 4 | Dev | Pune | 2 |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Charu |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join on office_id, then compare the two city columns.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

