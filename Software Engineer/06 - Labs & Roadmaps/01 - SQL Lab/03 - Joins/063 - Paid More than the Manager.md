# Paid More than the Manager

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #63

Source: https://algorithmxlr8.io/solve-sql/earning-more-than-manager

## Task

The `Employee` table stores each employee, their salary and the id of their direct manager. `manager_id` is NULL for employees with no manager.

Write a query to find the employees who earn more than their direct manager.

Return `employee` with the employee's name. The rows can be in any order.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| salary | int |
| manager_id | int |

- manager_id can be NULL.

## Example 1

**Input**

**Employee**

| id | name | salary | manager_id |
|---|---|---|---|
| 1 | Nikhil | 70000 | 3 |
| 2 | Isha | 80000 | 4 |
| 3 | Rajat | 60000 | NULL |
| 4 | Simran | 90000 | NULL |

**Expected output**

**Result**

| employee |
|---|
| Nikhil |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Join the table with itself.

</details>

<details><summary>Hint 2</summary>

One copy is the employee and the other copy is the manager.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

