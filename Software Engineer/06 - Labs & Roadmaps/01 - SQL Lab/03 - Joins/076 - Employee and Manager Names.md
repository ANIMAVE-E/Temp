# Employee and Manager Names

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #76

Source: https://algorithmxlr8.io/solve-sql/employee-and-manager-names

## Task

The `Employee` table stores each employee and the id of their manager.

Report every employee with their manager's name. If an employee has no manager, or their manager id does not exist, show `No manager`.

Return `employee` and `manager`, sorted by emp_id.

## Tables

**Employee**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| manager_id | int |

- manager_id can be NULL.

## Example 1

**Input**

**Employee**

| emp_id | name | manager_id |
|---|---|---|
| 1 | Meera | NULL |
| 2 | Arjun | 1 |
| 3 | Kavya | 1 |
| 4 | Rohit | 2 |
| 5 | Sneha | 9 |

**Expected output**

**Result**

| employee | manager |
|---|---|
| Meera | No manager |
| Arjun | Meera |
| Kavya | Meera |
| Rohit | Arjun |
| Sneha | No manager |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LEFT JOIN the table with itself, matching manager_id to emp_id.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

