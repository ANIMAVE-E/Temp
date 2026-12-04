# Share of Total

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #98

Source: https://algorithmxlr8.io/solve-sql/share-of-total

## Task

The `Orders` table stores the amount of each order.

Show each order with its share of the total of all orders in percent, rounded to 2 decimal places.

Return `order_id`, `amount` and `pct_of_total`, sorted by order_id.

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
| 1 | 200 |
| 2 | 300 |
| 3 | 500 |

**Expected output**

**Result**

| order_id | amount | pct_of_total |
|---|---|---|
| 1 | 200 | 20 |
| 2 | 300 | 30 |
| 3 | 500 | 50 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A subquery in the SELECT list can return the grand total.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

