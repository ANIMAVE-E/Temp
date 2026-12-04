# Orders by Size

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #287

Source: https://algorithmxlr8.io/solve-sql/orders-by-size

## Task

The `Orders` table stores the amount of each order. An order is `small` below 500, `medium` from 500 to 1999, and `large` from 2000.

Report the number of orders and the revenue of each size that has orders, in the order small, medium, large.

Return `size`, `orders` and `revenue`.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | amount |
|---|---|
| 1 | 100 |
| 2 | 500 |
| 3 | 1999 |
| 4 | 2000 |
| 5 | 450 |
| 6 | 5000 |

**Expected output**

**Result**

| size | orders | revenue |
|---|---|---|
| small | 2 | 550 |
| medium | 2 | 2499 |
| large | 2 | 7000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Label each order in a subquery, then group by the label.

</details>

<details><summary>Hint 2</summary>

Use another CASE in ORDER BY for the custom order.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

