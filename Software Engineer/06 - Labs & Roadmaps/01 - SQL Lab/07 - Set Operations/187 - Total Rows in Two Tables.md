# Total Rows in Two Tables

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #187

Source: https://algorithmxlr8.io/solve-sql/total-rows-in-two-tables

## Task

`JanOrders` and `FebOrders` store the orders of two months. Each month numbers its own orders, so the same order_id can appear in both tables.

Count all orders of both months together.

Return a single column `total_rows`.

## Tables

**JanOrders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| amount | int |

**FebOrders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| amount | int |

## Example 1

**Input**

**JanOrders**

| order_id | amount |
|---|---|
| 1 | 100 |
| 2 | 200 |
| 3 | 300 |

**FebOrders**

| order_id | amount |
|---|---|
| 1 | 100 |
| 4 | 50 |

**Expected output**

**Result**

| total_rows |
|---|
| 5 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

UNION would drop rows that look the same in both tables.

</details>

<details><summary>Hint 2</summary>

Count over a UNION ALL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

