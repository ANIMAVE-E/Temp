# Clean Up Carts

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #309

Source: https://algorithmxlr8.io/solve-sql/clean-up-carts

## Task

User 7 just placed an order, so every item with `user_id` 7 must be removed. Also remove every cart item with a `qty` of 0, for any user.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**CartItems**

| Column | Type |
|---|---|
| item_id (PK) | int |
| user_id | int |
| product | varchar |
| qty | int |

## Example 1

**Input**

**CartItems**

| item_id | user_id | product | qty |
|---|---|---|---|
| 1 | 7 | Pen | 2 |
| 2 | 7 | Ink | 1 |
| 3 | 8 | Pad | 0 |
| 4 | 8 | Clip | 3 |
| 5 | 9 | Tape | 1 |
| 6 | 7 | Glue | 0 |

**Expected output**

**Result**

| item_id | user_id | product | qty |
|---|---|---|---|
| 4 | 8 | Clip | 3 |
| 5 | 9 | Tape | 1 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A row is deleted when either condition is true, so join them with OR.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT item_id, user_id, product, qty FROM CartItems ORDER BY item_id;

