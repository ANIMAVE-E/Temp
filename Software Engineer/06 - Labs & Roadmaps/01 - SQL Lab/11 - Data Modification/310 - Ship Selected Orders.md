# Ship Selected Orders

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #310

Source: https://algorithmxlr8.io/solve-sql/ship-selected-orders

## Task

Orders 3, 5 and 8 left the warehouse on 2024-06-10. Set their status to `shipped` and their `shipped_on` to `2024-06-10`, but only if they are still `packed`. Every other order stays unchanged.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| status | varchar |
| shipped_on | date |

- shipped_on can be NULL.

## Example 1

**Input**

**Orders**

| order_id | status | shipped_on |
|---|---|---|
| 1 | packed | NULL |
| 3 | packed | NULL |
| 5 | cancelled | NULL |
| 8 | packed | NULL |
| 9 | packed | NULL |

**Expected output**

**Result**

| order_id | status | shipped_on |
|---|---|---|
| 1 | packed | NULL |
| 3 | shipped | 2024-06-10 |
| 5 | cancelled | NULL |
| 8 | shipped | 2024-06-10 |
| 9 | packed | NULL |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

SET can change several columns, separated by commas.

</details>

<details><summary>Hint 2</summary>

order_id IN (3, 5, 8) matches any of the three ids.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT order_id, status, shipped_on FROM Orders ORDER BY order_id;

