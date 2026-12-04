# Delete Cancelled Orders

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #302

Source: https://algorithmxlr8.io/solve-sql/delete-cancelled-orders

## Task

The `Orders` table stores each order's status. `status` is NULL while an order is still being processed.

Delete every order whose status is `cancelled`. Keep all other orders, including the ones with a NULL status.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer | varchar |
| status | varchar |

- status can be NULL.

## Example 1

**Input**

**Orders**

| order_id | customer | status |
|---|---|---|
| 1 | Asha | delivered |
| 2 | Ben | cancelled |
| 3 | Cara | NULL |
| 4 | Dev | cancelled |

**Expected output**

**Result**

| order_id | customer | status |
|---|---|---|
| 1 | Asha | delivered |
| 3 | Cara | NULL |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

DELETE FROM table WHERE condition removes only the matching rows.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT order_id, customer, status FROM Orders ORDER BY order_id;

