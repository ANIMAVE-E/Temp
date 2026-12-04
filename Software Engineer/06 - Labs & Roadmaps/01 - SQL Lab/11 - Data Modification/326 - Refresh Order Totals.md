# Refresh Order Totals

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #326

Source: https://algorithmxlr8.io/solve-sql/refresh-order-totals

## Task

The `total` column of `Orders` is out of date.

Set every order's total to the sum of quantity times price over its items, minus the order's discount percent, rounded to 2 decimal places. An order with no items has a total of 0.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer | varchar |
| discount_pct | int |
| total | decimal |

**OrderItems**

| Column | Type |
|---|---|
| item_id (PK) | int |
| order_id | int |
| product_id | int |
| qty | int |

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| price | decimal |

## Example 1

**Input**

**Orders**

| order_id | customer | discount_pct | total |
|---|---|---|---|
| 1 | Asha | 0 | 0 |
| 2 | Bilal | 10 | 999 |
| 3 | Charu | 15 | NULL |
| 4 | Dev | 0 | 500 |

**OrderItems**

| item_id | order_id | product_id | qty |
|---|---|---|---|
| 1 | 1 | 1 | 2 |
| 2 | 1 | 3 | 5 |
| 3 | 2 | 2 | 4 |
| 4 | 3 | 1 | 1 |
| 5 | 3 | 2 | 1 |
| 6 | 3 | 3 | 10 |

**Products**

| product_id | price |
|---|---|
| 1 | 100 |
| 2 | 250.4 |
| 3 | 40 |

**Expected output**

**Result**

| order_id | customer | total |
|---|---|---|
| 1 | Asha | 400 |
| 2 | Bilal | 901.44 |
| 3 | Charu | 637.84 |
| 4 | Dev | 0 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A correlated subquery can join OrderItems with Products for one order.

</details>

<details><summary>Hint 2</summary>

SUM over no rows is NULL, so wrap it in COALESCE.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT order_id, customer, total FROM Orders ORDER BY order_id;

